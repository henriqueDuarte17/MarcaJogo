import 'package:flutter/material.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import '../shared/tab_placeholders.dart';
import 'player_clubs_tab.dart';

class PlayerHome extends StatelessWidget {
  const PlayerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      tabs: [
        NavTab(
          label: 'Clubes',
          icon: Icons.sports_tennis_outlined,
          selectedIcon: Icons.sports_tennis,
          page: PlayerClubsTab(),
        ),
        NavTab(
          label: 'Mapa',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
          page: TabPlaceholder(title: 'Mapa de clubes', icon: Icons.map_outlined),
        ),
        NavTab(
          label: 'Reservas',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: TabPlaceholder(
              title: 'As minhas reservas', icon: Icons.calendar_month_outlined),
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
