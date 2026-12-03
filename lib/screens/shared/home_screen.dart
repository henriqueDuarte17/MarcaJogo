import 'package:flutter/material.dart';

/// Um separador da barra de navegação inferior.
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

/// Estrutura comum às 3 homes: corpo com o separador atual + barra inferior.
/// Cada perfil só muda a lista de separadores.
class RoleShell extends StatefulWidget {
  const RoleShell({super.key, required this.tabs});

  final List<NavTab> tabs;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int _index = 0; // separador selecionado (como o `index` da aula 6)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack mantém os separadores vivos (não perdem o estado)
      body: IndexedStack(
        index: _index,
        children: [for (final tab in widget.tabs) tab.page],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final tab in widget.tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
