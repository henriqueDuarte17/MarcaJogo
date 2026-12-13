import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';

/// Acesso à tabela `notifications` (mensagens do admin, RC6 b).
class NotificationRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Notificações que este utilizador pode ver, das mais recentes para as antigas.
  /// Não filtramos aqui por perfil: é a política RLS `notifications_select`
  /// que só devolve as dirigidas a "todos" ou ao perfil de quem pede
  /// (o admin vê todas).
  Future<List<AppNotification>> fetchNotifications() async {
    final data = await _client
        .from('notifications')
        .select()
        .order('created_at', ascending: false)
        .limit(50);
    return data.map((json) => AppNotification.fromJson(json)).toList();
  }

  /// Grava uma notificação nova (só o admin consegue: política
  /// `notifications_insert_admin`). O envio push NÃO é feito aqui:
  /// um Database Webhook do Supabase deteta esta nova linha e chama a
  /// Edge Function `send-push`, que envia para o tópico do Firebase.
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
