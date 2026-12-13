/// Destino de uma notificação enviada pelo admin.
/// O "name" de cada valor (todos, jogadores, gestores) é igual ao enum
/// notif_target da base de dados e também ao nome do TÓPICO do Firebase
/// em que cada utilizador se regista.
enum NotifTarget {
  todos('Todos'),
  jogadores('Jogadores'),
  gestores('Gestores');

  const NotifTarget(this.label);
  final String label; // texto mostrado no ecrã
}

/// Uma linha da tabela `notifications` (mensagens enviadas pelo admin).
class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotifTarget target;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.target,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      target: NotifTarget.values.byName(json['target'] as String),
      // A BD guarda em UTC; toLocal() converte para a hora do telemóvel.
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
