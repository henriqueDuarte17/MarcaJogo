import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/club.dart';
import '../models/court.dart';
import '../providers/auth_provider.dart';
import '../providers/club_detail_provider.dart';
import '../repositories/club_repository.dart';
import '../repositories/court_repository.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/send_notification_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/manager/create_club_screen.dart';
import '../screens/manager/create_court_screen.dart';
import '../screens/manager/location_picker_screen.dart';
import '../screens/manager/manager_club_detail_screen.dart';
import '../screens/player/club_detail_screen.dart';
import '../screens/player/court_booking_screen.dart';
import '../screens/shared/home_screen.dart';
import '../screens/shared/notifications_screen.dart';
import '../screens/shared/settings_screen.dart';
import '../screens/shared/profile_tab.dart'; // O PlaceholderScreen foi movido para dentro do profile_tab.dart
import '../screens/shared/splash_screen.dart';

const _publicRoutes = ['/login', '/register', '/forgot-password'];

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    // Sempre que o AuthProvider chama notifyListeners(), o router volta a
    // correr o redirect. É isto que faz o login/logout navegar sozinho.
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;

      // 1) Ainda a verificar se há sessão guardada
      if (auth.isLoading) return location == '/splash' ? null : '/splash';

      // 2) Sem sessão: só pode ver as rotas públicas
      if (!auth.isLoggedIn) {
        return _publicRoutes.contains(location) ? null : '/login';
      }

      // 3) Com sessão: não volta ao login/registo/splash
      if (_publicRoutes.contains(location) || location == '/splash') {
        return '/home';
      }

      // 4) Proteção por perfil
      final role = auth.user!.role;
      if (location.startsWith('/admin') && role != UserRole.admin) {
        return '/home';
      }
      if (location.startsWith('/manager') && role != UserRole.manager) {
        return '/home';
      }

      return null; // sem redirecionamento
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) {
          // ?tab=N escolhe o separador inicial (ex.: uma notificação de reserva
          // abre /home?tab=2, que é o separador "Reservas").
          final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
          // A key muda quando o endereço muda, para o ecrã abrir no separador pedido.
          return HomeScreen(key: ValueKey(state.uri.query), initialTab: tab);
        },
      ),
      // Definições (qualquer perfil com sessão).
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      // Lista de notificações recebidas (qualquer perfil com sessão).
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      // Enviar notificação: começa por /admin, por isso só o admin lá chega (RC7).
      GoRoute(
        path: '/admin/send-notification',
        builder: (context, state) => const SendNotificationScreen(),
      ),
      GoRoute(
        path: '/club/:id',
        // O provider é criado aqui, só para este ecrã, já com o id do clube
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => ClubDetailProvider(
            ClubRepository(),
            CourtRepository(),
            state.pathParameters['id']!,
          )..load(),
          child: const ClubDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/club/:id/book',
        builder: (context, state) => CourtBookingScreen(court: state.extra as Court),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) =>
        const PlaceholderScreen(title: 'Painel de administração'),
      ),
      GoRoute(
        path: '/manager',
        builder: (context, state) =>
        const PlaceholderScreen(title: 'Gerir o meu clube'),
      ),
      GoRoute(
        path: '/manager/create-club',
        builder: (context, state) => const CreateClubScreen(),
      ),
      GoRoute(
        path: '/manager/club/:id',
        builder: (context, state) => ChangeNotifierProvider(
          create: (_) => ClubDetailProvider(
            ClubRepository(),
            CourtRepository(),
            state.pathParameters['id']!,
          )..load(),
          child: const ManagerClubDetailScreen(),
        ),
      ),
      GoRoute(
        path: '/manager/club/:id/create-court',
        builder: (context, state) => CreateCourtScreen(clubId: state.pathParameters['id']!),
      ),
      // Editar campo: reutiliza o formulário de criação, que recebe o campo no "extra".
      GoRoute(
        path: '/manager/club/:id/edit-court',
        builder: (context, state) => CreateCourtScreen(
          clubId: state.pathParameters['id']!,
          court: state.extra as Court,
        ),
      ),
      // Editar clube: reutiliza o formulário de criação, que recebe o clube no "extra".
      GoRoute(
        path: '/manager/club/:id/edit',
        builder: (context, state) => CreateClubScreen(club: state.extra as Club),
      ),
      // Escolher a localização no mapa. Como começa por /manager, o redirect
      // acima já garante que só um gestor lá chega (proteção por perfil, RC7).
      GoRoute(
        path: '/manager/pick-location',
        builder: (context, state) => LocationPickerScreen(initial: state.extra as LatLng?),
      ),
    ],
  );
}
