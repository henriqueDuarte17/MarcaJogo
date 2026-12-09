import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../admin/admin_home.dart';
import '../manager/manager_home.dart';
import '../player/player_home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
        return const PlayerHome();
      case UserRole.manager:
        return const ManagerHome();
      case UserRole.admin:
        return const AdminHome();
    }
  }
}
