import 'package:flutter/material.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import '../shared/tab_placeholders.dart';
import 'manager_dashboard_tab.dart';

class ManagerHome extends StatelessWidget {
  const ManagerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      tabs: [
        NavTab(
          label: 'Painel',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard,
          page: ManagerDashboardTab(),
        ),
        NavTab(
          label: 'Campos',
          icon: Icons.stadium_outlined,
          selectedIcon: Icons.stadium,
          page: TabPlaceholder(title: 'Gerir campos', icon: Icons.stadium_outlined),
        ),
        NavTab(
          label: 'Reservas',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: TabPlaceholder(
              title: 'Reservas do clube', icon: Icons.calendar_month_outlined),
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
