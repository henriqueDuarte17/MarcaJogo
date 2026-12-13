import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../admin/admin_home.dart';
import '../manager/manager_home.dart';
import '../player/player_home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.initialTab = 0});

  /// Separador a abrir (vem do endereço /home?tab=N).
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    // Vamos buscar o utilizador autenticado
    final user = context.watch<AuthProvider>().user;

    // Se o utilizador não estiver carregado :
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Encaminhar para o ecrã correto de acordo com a role
    switch (user.role) {
      case UserRole.player:
        return PlayerHome(initialTab: initialTab);
      case UserRole.manager:
        return ManagerHome(initialTab: initialTab);
      case UserRole.admin:
        return AdminHome(initialTab: initialTab);
    }
  }
}
