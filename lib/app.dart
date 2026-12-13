import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'services/notification_service.dart';

class MarcaJogoApp extends StatefulWidget {
  const MarcaJogoApp({super.key});

  @override
  State<MarcaJogoApp> createState() => _MarcaJogoAppState();
}

class _MarcaJogoAppState extends State<MarcaJogoApp> {
  late final GoRouter _router;
  late final AuthProvider _auth;

  /// Permite mostrar SnackBars sem ter um BuildContext de um ecrã
  /// (usado quando chega uma notificação com a app aberta).
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Rota de uma notificação tocada, à espera de haver sessão para a abrir.
  String? _pendingRoute;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    _router = createRouter(_auth);

    // Notificações push (RC6)
    final notifications = NotificationService.instance;
    notifications.onOpenRoute = (route) {
      _pendingRoute = route;
      _openPendingRoute();
    };
    notifications.onForegroundMessage = _showForegroundMessage;
    // Se a app abriu ao tocar numa notificação, o login ainda está a carregar:
    // quando o AuthProvider avisar que há sessão, abrimos a rota guardada.
    _auth.addListener(_openPendingRoute);
    notifications.listen();
  }

  @override
  void dispose() {
    _auth.removeListener(_openPendingRoute);
    super.dispose();
  }

  /// Abre a rota da notificação, mas só quando o utilizador tem sessão
  /// (sem sessão o router mandava-o para o login e a rota perdia-se).
  void _openPendingRoute() {
    final route = _pendingRoute;
    if (route == null || !_auth.isLoggedIn) return;
    _pendingRoute = null;
    _navigateTo(route);
  }

  void _navigateTo(String route) {
    if (route.startsWith('/home')) {
      // Ex.: '/home?tab=2' abre o separador Reservas.
      // O "t" (hora atual) torna o endereço sempre diferente, para o separador
      // ser aberto mesmo que já estejamos no /home.
      final separator = route.contains('?') ? '&' : '?';
      _router.go('$route${separator}t=${DateTime.now().millisecondsSinceEpoch}');
    } else {
      // Outros ecrãs (ex.: '/notifications') abrem por cima da home,
      // para o botão "voltar" funcionar.
      _router.go('/home');
      _router.push(route);
    }
  }

  /// Notificação recebida com a app aberta: mostra uma SnackBar com "Ver".
  void _showForegroundMessage(String title, String body, String? route) {
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(body.isEmpty ? title : '$title\n$body'),
        duration: const Duration(seconds: 6),
        action: route == null
            ? null
            : SnackBarAction(label: 'Ver', onPressed: () => _navigateTo(route)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MarcaJogo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scaffoldMessengerKey: _messengerKey,
      routerConfig: _router,
    );
  }
}
