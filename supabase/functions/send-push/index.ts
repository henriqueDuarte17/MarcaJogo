
import { createClient } from "npm:@supabase/supabase-js@2";

// Formato do pedido que o Database Webhook envia
type WebhookPayload = {
  type: "INSERT" | "UPDATE" | "DELETE";
  table: string;
  record: Record<string, unknown>;
  old_record: Record<string, unknown> | null;
};

// Cliente com a chave de serviço: pode ler o fcm_token do gestor
// (só corre no servidor, nunca na app).
const supabase = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

Deno.serve(async (req) => {
  // 1) Só aceitamos pedidos dos nossos webhooks
  if (req.headers.get("x-webhook-secret") !== Deno.env.get("WEBHOOK_SECRET")) {
    return new Response("Não autorizado", { status: 401 });
  }

  try {
    const payload = (await req.json()) as WebhookPayload;

    if (payload.type === "INSERT" && payload.table === "bookings") {
      await notifyManagerOfNewBooking(payload.record);
    } else if (payload.type === "INSERT" && payload.table === "notifications") {
      await sendAdminNotification(payload.record);
    }

    return new Response("ok");
  } catch (e) {
    console.error(e);
    return new Response(String(e), { status: 500 });
  }
});

// (a) Notificação automática: nova reserva -> gestor do clube
async function notifyManagerOfNewBooking(booking: Record<string, unknown>) {
  // Campo -> clube -> perfil do gestor (para obter o fcm_token)
  const { data: court, error } = await supabase
    .from("courts")
    .select("name, clubs(name, profiles(fcm_token))")
    .eq("id", booking.court_id)
    .single();
  if (error) throw error;

  // deno-lint-ignore no-explicit-any
  const club = (court as any).clubs;
  const token = club?.profiles?.fcm_token as string | null;
  if (!token) return; // o gestor não tem a app com sessão iniciada

  // Data/hora da reserva na hora de Portugal, ex.: "14/12, 18:30"
  const when = new Date(booking.start_time as string).toLocaleString("pt-PT", {
    timeZone: "Europe/Lisbon",
    day: "2-digit",
    month: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  });

  await sendFcm({
    token,
    notification: {
      title: "Nova reserva",
      body: `${court.name} (${club.name}) - ${when}`,
    },
    // "route" diz à app que ecrã abrir: separador Reservas do gestor
    data: { route: "/home?tab=2" },
  });
}

// (b) Notificação do admin -> tópico escolhido
async function sendAdminNotification(n: Record<string, unknown>) {
  await sendFcm({
    topic: n.target as string, // "todos" | "jogadores" | "gestores"
    notification: { title: n.title as string, body: n.body as string },
    data: { route: "/notifications" },
  });
}

// ---------------------------------------------------------------------------
// Envio pelo Firebase Cloud Messaging (API HTTP v1)
// ---------------------------------------------------------------------------

type FcmMessage = {
  token?: string;
  topic?: string;
  notification: { title: string; body: string };
  data: Record<string, string>;
};

async function sendFcm(message: FcmMessage) {
  const serviceAccount = JSON.parse(Deno.env.get("FCM_SERVICE_ACCOUNT")!);
  const accessToken = await getGoogleAccessToken(serviceAccount);

  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: { ...message, android: { priority: "high" } },
      }),
    },
  );

  if (!res.ok) {
    // Ex.: token antigo (app desinstalada). Registamos e seguimos.
    console.error("Erro FCM:", res.status, await res.text());
  }
}

// O Firebase pede um "access token" do Google. Obtém-se assinando um JWT
// com a chave privada da conta de serviço e trocando-o no servidor do Google.
async function getGoogleAccessToken(sa: {
  client_email: string;
  private_key: string;
}): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: "RS256", typ: "JWT" };
  const claims = {
    iss: sa.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  };
  const unsigned = `${base64url(JSON.stringify(header))}.${base64url(JSON.stringify(claims))}`;

  // Converter a chave PEM ("-----BEGIN PRIVATE KEY-----...") para o formato do WebCrypto
  const pem = sa.private_key.replace(/-----[^-]+-----/g, "").replace(/\s+/g, "");
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsigned),
  );
  const jwt = `${unsigned}.${base64url(signature)}`;

  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });
  const json = await res.json();
  if (!res.ok) throw new Error(`Erro ao obter token Google: ${JSON.stringify(json)}`);
  return json.access_token as string;
}

function base64url(data: string | ArrayBuffer): string {
  const bytes = typeof data === "string" ? new TextEncoder().encode(data) : new Uint8Array(data);
  let binary = "";
  bytes.forEach((b) => (binary += String.fromCharCode(b)));
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
