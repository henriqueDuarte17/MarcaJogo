// para quem vai a notificação (os nomes são iguais aos da bd e aos tópicos do firebase)
enum NotifTarget {
  todos('Todos'),
  jogadores('Jogadores'),
  gestores('Gestores');

  const NotifTarget(this.label);
  final String label; // texto mostrado no ecrã
}

// notificação enviada pelo admin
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
      // passa a hora da bd (utc) para a hora do telemóvel
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}
