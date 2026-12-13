import 'package:material_ui/material_ui.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import 'manager_bookings_tab.dart';
import 'manager_clubs_tab.dart';
import 'manager_dashboard_tab.dart';

class ManagerHome extends StatelessWidget {
  const ManagerHome({super.key, this.initialTab = 0});

  final int initialTab; // 0 Painel, 1 Campos, 2 Reservas, 3 Perfil

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      initialIndex: initialTab,
      tabs: const [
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
          page: ManagerClubsTab(),
        ),
        NavTab(
          label: 'Reservas',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: ManagerBookingsTab(),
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
