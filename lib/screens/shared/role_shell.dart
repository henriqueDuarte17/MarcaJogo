import 'package:material_ui/material_ui.dart';

class NavTab {
  const NavTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

class RoleShell extends StatefulWidget {
  const RoleShell({super.key, required this.tabs, this.initialIndex = 0});
  final List<NavTab> tabs;

  /// Separador aberto ao entrar (ex.: 2 = Reservas, quando se toca numa notificação).
  final int initialIndex;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  // clamp garante um índice válido, mesmo que venha um número errado no endereço.
  late int _currentIndex = widget.initialIndex.clamp(0, widget.tabs.length - 1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.tabs[_currentIndex].page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: widget.tabs
            .map((tab) => NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ))
            .toList(),
      ),
    );
  }
}
