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

  // tab que abre primeiro
  final int initialIndex;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  // o clamp garante que o número da tab existe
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
