import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_notification.dart';
import '../models/app_user.dart';

/// Tudo o que a app faz com as notificações push (RC6), num só sítio.

class NotificationService {
  NotificationService._(); // só existe um objeto desta classe
  static final NotificationService instance = NotificationService._();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  SupabaseClient get _client => Supabase.instance.client;

  /// Chamado quando o utilizador toca numa notificação. Recebe a rota a abrir.
  void Function(String route)? onOpenRoute;

  /// Chamado quando chega uma notificação com a app aberta no ecrã
  /// (nesse caso o Android não a mostra sozinho, por isso mostramos nós).
  void Function(String title, String body, String? route)? onForegroundMessage;

  StreamSubscription<String>? _tokenRefreshSub;
  bool _listening = false;

  /// Liga os "ouvintes" das notificações. Chamar uma vez, ao arrancar a app.
  Future<void> listen() async {
    if (_listening) return;
    _listening = true;

    // App em segundo plano + utilizador toca na notificação
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened);

    // App aberta no ecrã + chega uma notificação
    FirebaseMessaging.onMessage.listen((message) {
      onForegroundMessage?.call(
        message.notification?.title ?? '',
        message.notification?.body ?? '',
        message.data['route'] as String?,
      );
    });

    // App estava FECHADA e foi aberta ao tocar na notificação
    final initial = await _messaging.getInitialMessage();
    if (initial != null) _handleOpened(initial);
  }

  void _handleOpened(RemoteMessage message) {
    final route = message.data['route'] as String?;
    if (route != null) onOpenRoute?.call(route);
  }

  /// Regista este telemóvel para o utilizador que acabou de entrar.
  Future<void> registerUser(AppUser user) async {
    try {
      // Android 13+ mostra a janela "Permitir notificações?"
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // 1) Guardar o token no perfil (política RLS: cada um altera o seu perfil)
      // getToken está marcado como "deprecated" no firebase_messaging 17, mas é o
      // token clássico que a API de envio do FCM (HTTP v1) aceita com certeza.
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(user.id, token);

      // O Firebase pode trocar o token; quando isso acontece guardamos o novo.
      await _tokenRefreshSub?.cancel();
      // ignore: deprecated_member_use
      _tokenRefreshSub = _messaging.onTokenRefresh.listen((t) => _saveToken(user.id, t));

      // 2) Tópicos: todos recebem "todos"; depois só o grupo do seu perfil.
      await _messaging.subscribeToTopic(NotifTarget.todos.name);
      if (user.role == UserRole.player) {
        await _messaging.subscribeToTopic(NotifTarget.jogadores.name);
        await _messaging.unsubscribeFromTopic(NotifTarget.gestores.name);
      } else if (user.role == UserRole.manager) {
        await _messaging.subscribeToTopic(NotifTarget.gestores.name);
        await _messaging.unsubscribeFromTopic(NotifTarget.jogadores.name);
      }
    } catch (e) {
      // As notificações nunca devem impedir o login (ex.: emulador sem Google Play)
      debugPrint('NotificationService.registerUser falhou: $e');
    }
  }

  /// Desliga este telemóvel do utilizador que vai sair (logout).
  /// Tem de correr ANTES do signOut, porque ainda precisa da sessão para
  /// apagar o token na base de dados.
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
