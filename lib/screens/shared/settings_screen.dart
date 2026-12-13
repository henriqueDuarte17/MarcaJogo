import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

/// Ecrã "Definições" (A1), igual para todos os perfis:
/// - Conta: pedir email para alterar a password e terminar sessão;
/// - Notificações: abrir a lista de notificações recebidas;
/// - Sobre: informação da app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// Envia o email de recuperação para o próprio utilizador
  /// (o mesmo mecanismo do "Esqueci-me da password", RC1).
  Future<void> _changePassword(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final email = auth.user!.email;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alterar password'),
        content: Text('Vamos enviar um email para $email com um link para definires uma nova password.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Enviar')),
        ],
      ),
    );
    if (confirm != true) return;

    final ok = await auth.resetPassword(email);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Email enviado para $email.'
            : auth.error ?? 'Não foi possível enviar o email.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Título de cada secção
    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Definições')),
      body: ListView(
        children: [
          section('Notificações'),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notificações recebidas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/notifications'),
          ),
          section('Conta'),
          ListTile(
            leading: const Icon(Icons.lock_reset),
            title: const Text('Alterar password'),
            subtitle: const Text('Recebes um email com um link'),
            onTap: () => _changePassword(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Terminar sessão'),
            onTap: () async {
              // Fecha este ecrã primeiro; depois o router leva para o login.
              context.pop();
              await context.read<AuthProvider>().signOut();
            },
          ),
          section('Sobre'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('MarcaJogo'),
            subtitle: Text('Reserva de campos de padel e ténis\nVersão 1.0.0 · Grupo 12'),
            isThreeLine: true,
          ),
        ],
      ),
    );
  }
}
