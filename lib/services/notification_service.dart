import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';

// tudo o que tem a ver com as notificações push
class NotificationService {
  NotificationService._(); // só existe um objeto desta classe
  static final NotificationService instance = NotificationService._();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  SupabaseClient get _client => Supabase.instance.client;

  // é chamado quando se toca numa notificação (recebe a rota para abrir)
  void Function(String route)? onOpenRoute;

  // é chamado quando chega uma notificação com a app aberta
  void Function(String title, String body, String? route)? onForegroundMessage;

  StreamSubscription<String>? _tokenRefreshSub;
  bool _listening = false;

  // começa a ouvir as notificações (só uma vez quando a app arranca)
  Future<void> listen() async {
    if (_listening) return;
    _listening = true;

    // app em segundo plano e tocou na notificação
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened);

    // app aberta e chegou uma notificação
    FirebaseMessaging.onMessage.listen((message) {
      onForegroundMessage?.call(
        message.notification?.title ?? '',
        message.notification?.body ?? '',
        message.data['route'] as String?,
      );
    });

    // app estava fechada e abriu ao tocar na notificação
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _handleOpened(initial);
  }

  void _handleOpened(RemoteMessage message) {
    final route = message.data['route'] as String?;
    if (route != null) onOpenRoute?.call(route);
  }

  // regista o telemóvel para o utilizador que fez login
  Future<void> registerUser(AppUser user) async {
    try {
      // pede permissão para mostrar notificações
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // guarda o token do telemóvel no perfil
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(user.id, token);

      // se o firebase trocar o token guarda o novo
      await _tokenRefreshSub?.cancel();
      // ignore: deprecated_member_use
      _tokenRefreshSub = _messaging.onTokenRefresh.listen((t) => _saveToken(user.id, t));

      // subscreve o tópico todos e o do seu perfil
      await _messaging.subscribeToTopic(NotifTarget.todos.name);
      if (user.role == UserRole.player) {
        await _messaging.subscribeToTopic(NotifTarget.jogadores.name);
        await _messaging.unsubscribeFromTopic(NotifTarget.gestores.name);
      } else if (user.role == UserRole.manager) {
        await _messaging.subscribeToTopic(NotifTarget.gestores.name);
        await _messaging.unsubscribeFromTopic(NotifTarget.jogadores.name);
      }
    } catch (e) {
      // se falhar não impede o login
      debugPrint('NotificationService.registerUser falhou: $e');
    }
  }

  // apaga o token e sai dos tópicos (tem de ser antes do signOut)
  Future<void> unregisterUser(String userId) async {
    try {
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = null;
      await _client.from('profiles').update({'fcm_token': null}).eq('id', userId);
      for (final topic in NotifTarget.values) {
        await _messaging.unsubscribeFromTopic(topic.name);
      }
    } catch (e) {
      debugPrint('NotificationService.unregisterUser falhou: $e');
    }
  }

  Future<void> _saveToken(String userId, String token) async {
    await _client.from('profiles').update({'fcm_token': token}).eq('id', userId);
  }
}
