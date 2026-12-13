# MarcaJogo

Aplicação móvel (Flutter, Android) para **reservar campos de padel e ténis**.
Os jogadores procuram clubes (lista, filtros e mapa), consultam os horários livres de cada campo e reservam.
Os gestores registam o clube e os campos, definem horários e preços e acompanham as reservas recebidas.
Um administrador aprova clubes, gere utilizadores, envia notificações e acompanha indicadores da plataforma.

- **Grupo 12:** Henrique Duarte (n.º 130967)
- **Vertente:** A (Aplicação)
- **Plataforma:** Android
- **Backend:** Supabase (PostgreSQL, Auth, Storage, Edge Functions) + Firebase Cloud Messaging (só notificações push)
- **Repositório:** https://github.com/henriqueDuarte17/MarcaJogo

---

## Índice
1. [Perfis de utilizador](#1-perfis-de-utilizador)
2. [Contas de teste](#2-contas-de-teste)
3. [Instalação e configuração](#3-instalação-e-configuração)
4. [Arquitetura e estrutura de pastas](#4-arquitetura-e-estrutura-de-pastas)
5. [Packages usados](#5-packages-usados)
6. [Cumprimento dos requisitos](#6-cumprimento-dos-requisitos)
7. [Screenshots](#7-screenshots)
8. [Código de terceiros](#8-código-de-terceiros)
9. [Utilização de IA](#9-utilização-de-ia)

---

## 1. Perfis de utilizador

| Perfil | O que pode fazer |
|---|---|
| **Jogador** | Pesquisar clubes (texto, filtro por desporto, ordenação por nome/preço), ver clubes no mapa, ver horários livres de cada campo, reservar, cancelar as suas reservas (até 24 h antes), ver próximas reservas e histórico, editar perfil e foto, ver notificações. |
| **Gestor de clube** | Criar, editar e apagar os seus clubes (com localização escolhida no mapa), criar/editar/apagar campos (desporto, piso, coberto, preço, horário, duração do slot), ver as reservas dos seus campos por dia, cancelar reservas, receber notificação de nova reserva. |
| **Administrador** | Ver indicadores, listar utilizadores, alterar o perfil (Jogador ↔ Gestor), bloquear/desbloquear contas, aprovar/suspender clubes, enviar notificações push a todos ou a um grupo. |

- O **Administrador não se regista na app** (é criado diretamente no Supabase).
- No registo escolhe-se **Jogador** ou **Gestor**; só o Administrador pode mudar o perfil depois.
- Um clube novo fica **pendente** e só aparece aos jogadores depois de **aprovado pelo Administrador**.

---

## 2. Contas de teste

Todas as contas já têm dados de exemplo (clubes aprovados com localização, campos, reservas e notificações).

| Perfil | Email | Password |
|---|---|---|
| Administrador | `admin@marcajogo.pt` | `123456` |
| Gestor de clube | `gestor@marcajogo.pt` | `123456` |
| Jogador | `jogador@marcajogo.pt` | `123456` |

Dados carregados:
- Gestor: "Clube de tenis do porto" (5 campos) e "clube de padel" (3 campos), aprovados; "clube teste por aprovar" (pendente, para demonstrar a aprovação pelo admin).
- Jogador: reservas futuras em ambos os clubes e foto de perfil.
- Admin: notificações enviadas no histórico.

---

## 3. Instalação e configuração

### 3.1 Requisitos
- Flutter 3.50 (stable) / Dart 3.13
- Android Studio com um emulador **com Google Play** (necessário para as notificações push) ou um telemóvel Android

### 3.2 Correr a app
As chaves do Supabase **não estão no código** (RC12). São passadas na compilação com `--dart-define`:

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://<projeto>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<chave-publica-anon>
```
Os valores de `SUPABASE_URL` e `SUPABASE_ANON_KEY` são entregues no Moodle juntamente com o APK.
No Android Studio: *Run → Edit Configurations → Additional run args* com os dois `--dart-define`.

APK de release:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://<projeto>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<chave-publica-anon>
```
O APK fica em `build/app/outputs/flutter-apk/app-release.apk`.

Testes e análise:
```bash
flutter test      # 21 testes (unitários + widget)
flutter analyze   # sem avisos
```

### 3.3 Backend — Supabase
**Tabelas** (schema `public`, todas com RLS ativo):

| Tabela | Conteúdo |
|---|---|
| `profiles` | Perfil de cada utilizador (nome, email, `role` admin/player/manager, `is_blocked`, `avatar_url`, `fcm_token`) |
| `clubs` | Clubes (gestor, nome, cidade, morada, `lat`/`lng`, telefone, `is_approved`) |
| `courts` | Campos de cada clube (desporto, piso, coberto, preço/hora, abertura/fecho, `slot_minutes` 60/90, `is_active`) |
| `bookings` | Reservas (campo, jogador, início/fim, preço, estado confirmada/cancelada) |
| `booked_slots` | Horários ocupados, legíveis por todos, para mostrar a disponibilidade **sem expor quem reservou** |
| `notifications` | Notificações enviadas pelo admin (título, texto, destino todos/jogadores/gestores) |

**Regras no servidor (RC3):**
- **Funções auxiliares** (`security definer`): `is_admin()`, `auth_role()`, `is_active_user()`, `manages_club()`, `manages_court()`, `club_is_approved()`.
- **Políticas RLS:** cada utilizador só altera o seu perfil (o admin altera todos); só gestores criam clubes e só como pendentes; só o gestor do clube (ou o admin) mexe nos campos; o jogador só vê as suas reservas e o gestor as dos seus campos; só o admin envia notificações; utilizadores bloqueados não conseguem escrever.
- **Triggers:**
    - `handle_new_user` cria o perfil no registo;
    - `protect_profile_columns` / `protect_club_columns` impedem quem não é admin de mudar `role`, `is_blocked`, `is_approved`, etc.;
    - `bookings_before_insert` valida o horário de funcionamento, a duração do slot e reservas no passado, e **calcula o preço no servidor**;
    - `bookings_before_update` aplica a regra de cancelamento até 24 h antes;
    - `sync_booked_slots` mantém a tabela `booked_slots`.
- **Constraint** `no_overlap` (exclusão GiST) impede duas reservas sobrepostas no mesmo campo.
- **Função** `admin_stats()` devolve os indicadores do painel (só para admin).

**Storage:** buckets públicos `avatars` (fotos de perfil) e `club-photos`.

### 3.4 Notificações push — Firebase + Edge Function
1. **Firebase** (plano Spark, gratuito): projeto com a app Android `com.example.my_flutter_app`; o ficheiro `android/app/google-services.json` está no repositório (não é secreto).
2. **Edge Function** `supabase/functions/send-push/index.ts` publicada no Supabase com **Verify JWT desligado**.
3. **Secrets** da Edge Function (nunca no repositório):
    - `FCM_SERVICE_ACCOUNT` — JSON da conta de serviço do Firebase;
    - `WEBHOOK_SECRET` — texto secreto partilhado com os webhooks.
4. **Database Webhooks** (Integrations → Database Webhooks), ambos `POST` para `https://<projeto>.supabase.co/functions/v1/send-push` com os headers `Content-Type: application/json` e `x-webhook-secret: <WEBHOOK_SECRET>`:
    - `push_nova_reserva` — tabela `bookings`, evento **Insert**;
    - `push_admin` — tabela `notifications`, evento **Insert**.

Fluxo:
```
Jogador reserva ──insert──▶ bookings ──webhook──▶ send-push ──FCM──▶ telemóvel do gestor ("Nova reserva")
Admin envia     ──insert──▶ notifications ──webhook──▶ send-push ──FCM──▶ tópico todos/jogadores/gestores
Tocar na notificação → abre o separador Reservas (gestor) ou o ecrã Notificações
```

---

## 4. Arquitetura e estrutura de pastas

Arquitetura em camadas: **UI (screens/widgets) → estado (providers) → acesso a dados (repositories) → Supabase**.
Os ecrãs nunca chamam o Supabase diretamente; pedem ao provider, que usa o repositório.

```
lib/
├── main.dart                  # Inicializa Supabase, Firebase e regista os providers
├── app.dart                   # MaterialApp.router + abertura de notificações
├── core/
│   ├── app_router.dart        # go_router: rotas e proteção por sessão e por perfil (RC7)
│   ├── app_theme.dart         # Tema Material 3
│   ├── map_config.dart        # Configuração comum dos mapas (OpenStreetMap)
│   └── validators.dart        # Validação de formulários (RC9)
├── models/                    # Classes de dados + fromJson (Club, Court, Booking, AppUser, ...)
├── repositories/              # Acesso ao Supabase (uma classe por tabela/área)
├── providers/                 # Estado da app com Provider/ChangeNotifier (RC8)
├── services/
│   └── notification_service.dart  # Firebase Messaging: token, tópicos, abrir notificação
├── screens/
│   ├── auth/                  # Login, registo, recuperar password
│   ├── player/                # Clubes, mapa, detalhe do clube, reservar, minhas reservas
│   ├── manager/               # Painel, clubes, formulários de clube/campo, mapa de localização, reservas
│   ├── admin/                 # Painel, utilizadores, clubes, enviar notificação
│   └── shared/                # Home por perfil, perfil, definições, notificações
└── widgets/                   # Componentes reutilizáveis (ClubCard, CourtCard, ErrorView, EmptyView, ...)
supabase/functions/send-push/  # Edge Function das notificações push
test/                          # Testes unitários e de widget (RC11)
```

### Gestão de estado — porquê Provider (RC8)
Usamos **apenas Provider** (`ChangeNotifier` + `context.watch`/`context.read`) em toda a app:
- é a solução recomendada na documentação do Flutter para apps deste tamanho e tem pouca "cerimónia";
- encaixa bem na separação em camadas: cada provider recebe o seu repositório no construtor (fácil de trocar/testar);
- os estados de carregamento, erro e vazio (RC9) ficam no provider (`isLoading`, `error`) e os ecrãs só os desenham;
- providers globais (auth, clubes, reservas, admin, notificações) são registados no `main.dart`; o detalhe de um clube usa um provider criado só para esse ecrã (na rota).

---

## 5. Packages usados

| Package | Para quê |
|---|---|
| `supabase_flutter` | Autenticação, base de dados, storage |
| `go_router` | Navegação declarativa com redirect por sessão/perfil |
| `provider` | Gestão de estado |
| `firebase_core`, `firebase_messaging` | Notificações push (FCM) |
| `flutter_map`, `latlong2` | Mapa de clubes e escolha de localização (OpenStreetMap) |
| `image_picker` | Escolher foto de perfil da galeria |
| `intl` | Formatação de datas em português |
| `material_ui` | Widgets Material |
| `flutter_test`, `flutter_lints` | Testes e regras de análise |

---

## 6. Cumprimento dos requisitos

### Requisitos comuns

| ID | Requisito | Onde está implementado |
|---|---|---|
| RC1 | Autenticação (registo, login, logout, recuperação) | `screens/auth/login_screen.dart`, `register_screen.dart`, `forgot_password_screen.dart`; `providers/auth_provider.dart`; `repositories/auth_repository.dart` |
| RC2 | Perfis (Admin + outros) com ecrãs diferentes | `models/app_user.dart` (`UserRole`); `screens/shared/home_screen.dart` escolhe `PlayerHome` / `ManagerHome` / `AdminHome` |
| RC3 | Permissões no servidor | RLS, triggers e constraints no Supabase (secção 3.3); a app deteta updates recusados (`.select('id')` em `admin_repository.dart`, `club_repository.dart`, `court_repository.dart`) |
| RC4 | Painel de administração | `screens/admin/`: `admin_dashboard_tab.dart` (5 indicadores via `admin_stats()`), `admin_users_tab.dart` (listar, alterar perfil, bloquear/desbloquear), `admin_clubs_tab.dart` (aprovar/suspender clubes), `send_notification_screen.dart` |
| RC5 | Dados remotos partilhados + lista atualizável | Todos os dados no Supabase; pull-to-refresh em `player_clubs_tab.dart`, `admin_users_tab.dart`, `admin_clubs_tab.dart`, `notifications_screen.dart`, entre outros |
| RC6 | Notificações push (automática + admin) e abrir no ecrã certo | `services/notification_service.dart`; `app.dart` (`_navigateTo`); `supabase/functions/send-push/index.ts`; automática: **nova reserva → gestor**; admin: `send_notification_screen.dart` → tópicos |
| RC7 | Navegação declarativa protegida | `core/app_router.dart` (`redirect`: sem sessão → login; `/admin*` só admin; `/manager*` só gestor) |
| RC8 | Gestão de estado única | Provider em `lib/providers/` (ver secção 4) |
| RC9 | Robustez | Validação: `core/validators.dart` + formulários; estados de loading/vazio/erro: `widgets/state_views.dart` (`ErrorView` com "Tentar de novo", `EmptyView`); sem rede → mensagem clara e botão de repetir |
| RC10 | Recurso nativo | **Galeria** (`image_picker` em `profile_tab.dart`) e **mapa/localização** (`player_map_tab.dart`, `location_picker_screen.dart`); **notificações push** |
| RC11 | ≥ 5 testes unitários + 2 de widget | `test/validators_test.dart`, `test/club_test.dart`, `test/app_user_test.dart` (unitários); `test/widget_test.dart` (3 testes de widget) — **21 testes a passar** |
| RC12 | Repositório Git sem segredos | Chaves do Supabase por `--dart-define`; chave do Firebase só como secret no Supabase |

### Vertente A

| ID | Requisito | Onde está implementado |
|---|---|---|
| A1 | ≥ 12 ecrãs (login, registo, recuperação, home, lista, detalhe, formulário, perfil, definições, 2 de admin) | Login, Registo, Recuperar password, Clubes (home/lista do jogador), Mapa, Detalhe do clube, Reservar campo, Minhas reservas, Painel do gestor, Clubes do gestor, Formulário de clube, Escolher localização, Detalhe do clube (gestor), Formulário de campo, Reservas do gestor, Perfil, **Definições** (`settings_screen.dart`), Notificações, Admin: Painel, Utilizadores, Clubes, Enviar notificação |
| A2 | ≥ 3 perfis | Administrador, Jogador, Gestor de clube |
| A3 | CRUD completo em ≥ 2 entidades relacionadas | **Clubes** (criar/ver/editar/apagar: `create_club_screen.dart`, `manager_club_detail_screen.dart`) e **Campos** (criar/ver/editar/apagar: `create_court_screen.dart`); **Reservas** ligadas aos campos (criar, ver, cancelar) |
| A4 | Pesquisa por texto + filtro/ordenação | `player_clubs_tab.dart`: pesquisa por nome/cidade, filtro por desporto, ordenação por nome/preço (lógica em `models/club.dart`: `matches`, `hasSport`, `sortClubs`) |
| A5 | Ação de um utilizador afeta outro | Reserva do jogador aparece ao gestor (e gera notificação); gestor cancela reserva do jogador; admin aprova clubes, bloqueia contas e envia notificações |
| A6 | Upload e apresentação de imagens | Foto de perfil: galeria → bucket `avatars` → mostrada no perfil e na lista de utilizadores do admin |

### Valorizações (secção 6 do enunciado)
- Integração com API externa de **mapas** (OpenStreetMap via `flutter_map`)
- Funcionalidade em tempo real entre utilizadores: **notificações push**

---

## 7. Screenshots

| Login | Clubes (jogador) | Mapa | Reservar |
|---|---|---|---|
| ![](docs/screenshots/login.png) | ![](docs/screenshots/clubes.png) | ![](docs/screenshots/mapa.png) | ![](docs/screenshots/reservar.png) |

| Gestor: clube | Gestor: reservas | Admin: painel | Admin: utilizadores |
|---|---|---|---|
| ![](docs/screenshots/gestor_clube.png) | ![](docs/screenshots/gestor_reservas.png) | ![](docs/screenshots/admin_painel.png) | ![](docs/screenshots/admin_utilizadores.png) |

---

## 8. Código de terceiros

- **Assinatura do JWT da conta de serviço Google** em `supabase/functions/send-push/index.ts` (`getGoogleAccessToken`): escrito com base na documentação oficial
  ["Using OAuth 2.0 for Server to Server Applications"](https://developers.google.com/identity/protocols/oauth2/service-account) e na
  [API HTTP v1 do FCM](https://firebase.google.com/docs/cloud-messaging/send/v1-api).
- Mapas: tiles do **OpenStreetMap** (© OpenStreetMap contributors), mostrados com atribuição no mapa.

---

## 9. Utilização de IA

| Ferramenta | Para quê |
|---|---|
| Gemini | Ajuda na criação da base de dados e na ligação da mesma com a aplicação |
| Gemini | Criação do primeiro ecrã para servir como exemplo para os restantes |
| Gemini | Resolução de erros ao longo de todo o desenvolvimento do proejeto |
| Claude (Claude Code, no Android Studio) | Análise do projeto e da base de dados (comparação código ↔ Supabase), deteção de falhas de segurança nas políticas RLS |
| Claude (Claude Code) | Mapa do jogador e escolha de localização do clube no mapa;|
| Claude (Claude Code) | Testes unitários e de widget | `test/` |
| Claude (Claude Code) | Notificações push (FCM, Edge Function, webhooks) | 


