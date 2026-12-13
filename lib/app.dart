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

  // serve para mostrar snackbars sem ter o context de um ecrã
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  // rota da notificação que fica à espera do login
  String? _pendingRoute;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    _router = createRouter(_auth);

    // notificações push
    final notifications = NotificationService.instance;
    notifications.onOpenRoute = (route) {
      _pendingRoute = route;
      _openPendingRoute();
    };
    notifications.onForegroundMessage = _showForegroundMessage;
    // quando o login acabar de carregar abre a rota que ficou guardada
    _auth.addListener(_openPendingRoute);
    notifications.listen();
  }

  @override
  void dispose() {
    _auth.removeListener(_openPendingRoute);
    super.dispose();
  }

  // abre a rota da notificação só se já tiver sessão
  void _openPendingRoute() {
    final route = _pendingRoute;
    if (route == null || !_auth.isLoggedIn) return;
    _pendingRoute = null;
    _navigateTo(route);
  }

  void _navigateTo(String route) {
    if (route.startsWith('/home')) {
      // o t= faz o endereço ser sempre diferente para abrir a tab mesmo já estando na home
      final separator = route.contains('?') ? '&' : '?';
      _router.go('$route${separator}t=${DateTime.now().millisecondsSinceEpoch}');
    } else {
      // os outros ecrãs abrem por cima da home para dar para voltar
      _router.go('/home');
      _router.push(route);
    }
  }

  // mostra uma snackbar quando chega notificação com a app aberta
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
