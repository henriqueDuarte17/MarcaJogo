import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../manager/manager_home.dart';
import '../player/player_home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Vamos buscar o utilizador autenticado
    final user = context.watch<AuthProvider>().user;

    // Se o utilizador não estiver carregado (impossível se passou na rota, mas por segurança):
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
        // Se ainda não tiver o AdminHome criado, mostramos um placeholder
        return Scaffold(
          appBar: AppBar(
            title: const Text('Admin'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => context.read<AuthProvider>().signOut(),
              ),
            ],
          ),
          body: const Center(child: Text('Painel de Administração')),
        );
    }
  }
}
