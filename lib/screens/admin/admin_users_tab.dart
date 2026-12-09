import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/admin_provider.dart';

class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AdminProvider>().loadUsers();
      }
    });
  }

  Future<void> _toggleBlock(AppUser user) async {
    final block = !user.isBlocked;
    final action = block ? 'bloquear' : 'desbloquear';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${block ? 'Bloquear' : 'Desbloquear'} Utilizador'),
        content: Text('Tem a certeza que deseja $action o utilizador "${user.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: block ? Colors.red : Colors.green,
            ),
            child: Text(block ? 'Bloquear' : 'Desbloquear'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<AdminProvider>().toggleBlock(user.id, block);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Utilizador ${block ? 'bloqueado' : 'desbloqueado'} com sucesso.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao alterar estado do utilizador.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final users = provider.users;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerir Utilizadores'),
        centerTitle: false,
      ),
      body: provider.isLoading && users.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Text(provider.error!, style: const TextStyle(color: Colors.red)))
              : users.isEmpty
                  ? const Center(child: Text('Nenhum utilizador encontrado.'))
                  : RefreshIndicator(
                      onRefresh: () => context.read<AdminProvider>().loadUsers(),
                      child: ListView.builder(
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final user = users[index];
                          final isBlocked = user.isBlocked;

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                              child: user.avatarUrl == null ? const Icon(Icons.person) : null,
                            ),
                            title: Text(user.name),
                            subtitle: Text('${user.email} • ${user.role.label}'),
                            trailing: user.role == UserRole.admin
                                ? const Chip(label: Text('Admin'))
                                : IconButton(
                                    icon: Icon(
                                      isBlocked ? Icons.lock : Icons.lock_open,
                                      color: isBlocked ? Colors.red : Colors.green,
                                    ),
                                    onPressed: () => _toggleBlock(user),
                                    tooltip: isBlocked ? 'Desbloquear utilizador' : 'Bloquear utilizador',
                                  ),
                          );
                        },
                      ),
                    ),
    );
  }
}
