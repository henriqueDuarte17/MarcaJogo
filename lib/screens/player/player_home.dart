import 'package:material_ui/material_ui.dart';

import '../shared/profile_tab.dart';
import '../shared/role_shell.dart';
import 'player_bookings_tab.dart';
import 'player_clubs_tab.dart';
import 'player_map_tab.dart';

class PlayerHome extends StatelessWidget {
  const PlayerHome({super.key, this.initialTab = 0});

  final int initialTab; // 0 Clubes, 1 Mapa, 2 Reservas, 3 Perfil

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      initialIndex: initialTab,
      tabs: const [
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
          page: PlayerMapTab(), // mapa com os clubes aprovados (RC10: localização/mapa)
        ),
        NavTab(
          label: 'Reservas',
          icon: Icons.calendar_month_outlined,
          selectedIcon: Icons.calendar_month,
          page: PlayerBookingsTab(),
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
