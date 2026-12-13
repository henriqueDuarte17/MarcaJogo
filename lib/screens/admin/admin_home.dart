import 'package:material_ui/material_ui.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import 'admin_clubs_tab.dart';
import 'admin_dashboard_tab.dart';
import 'admin_users_tab.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key, this.initialTab = 0});

  final int initialTab; // 0 Painel, 1 Utilizadores, 2 Clubes, 3 Perfil

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      initialIndex: initialTab,
      tabs: const [
        NavTab(
          label: 'Painel',
          icon: Icons.analytics_outlined,
          selectedIcon: Icons.analytics,
          page: AdminDashboardTab(),
        ),
        NavTab(
          label: 'Utilizadores',
          icon: Icons.people_outline,
          selectedIcon: Icons.people,
          page: AdminUsersTab(),
        ),
        NavTab(
          label: 'Clubes',
          icon: Icons.store_outlined,
          selectedIcon: Icons.store,
          page: AdminClubsTab(), // aprovar / suspender clubes
        ),
        NavTab(
          label: 'Perfil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          page: ProfileTab(),
        ),
      ],
    );
  }
}
