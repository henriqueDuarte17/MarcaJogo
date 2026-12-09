import 'package:material_ui/material_ui.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import 'admin_dashboard_tab.dart';
import 'admin_users_tab.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      tabs: [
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
          label: 'Perfil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          page: ProfileTab(),
        ),
      ],
    );
  }
}
