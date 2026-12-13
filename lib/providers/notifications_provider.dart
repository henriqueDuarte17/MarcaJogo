import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../repositories/notification_repository.dart';

/// Estado do ecrã "Notificações" e do envio pelo admin.
class NotificationsProvider extends ChangeNotifier {
  NotificationsProvider(this._repo);

  final NotificationRepository _repo;

  List<AppNotification> items = [];
  bool isLoading = false;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.fetchNotifications();
    } catch (e) {
      debugPrint('Erro NotificationsProvider.load(): $e');
      error = 'Não foi possível carregar as notificações. Verifica a ligação.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Envia uma notificação (admin). Se falhar, o erro segue para o ecrã.
  Future<void> send({
    required String title,
    required String body,
    required NotifTarget target,
    required String sentBy,
  }) async {
    await _repo.sendNotification(
      title: title,
      body: body,
      target: target,
      sentBy: sentBy,
    );
  }
}
