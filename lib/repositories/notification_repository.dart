import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';

// acesso à tabela das notificações
class NotificationRepository {
  final SupabaseClient _client = Supabase.instance.client;

  // vai buscar as notificações (o rls já só devolve as do perfil do utilizador)
  Future<List<AppNotification>> fetchNotifications() async {
    final data = await _client
        .from('notifications')
        .select()
        .order('created_at', ascending: false)
        .limit(50);
    return data.map((json) => AppNotification.fromJson(json)).toList();
  }

  // grava a notificação na bd e o webhook do supabase é que envia o push
  Future<void> sendNotification({
    required String title,
    required String body,
    required NotifTarget target,
    required String sentBy,
  }) async {
    await _client.from('notifications').insert({
      'title': title,
      'body': body,
      'target': target.name, // 'todos', 'jogadores' ou 'gestores'
      'sent_by': sentBy,
    });
  }
}
