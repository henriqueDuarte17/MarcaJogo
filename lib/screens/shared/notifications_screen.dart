import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/app_notification.dart';
import '../../providers/notifications_provider.dart';
import '../../widgets/state_views.dart';

/// Ecrã "Notificações": lista as mensagens enviadas pelo admin.
/// É para aqui que a app vem quando se toca numa notificação do admin (RC6).
/// Cada utilizador só vê as dirigidas a ele (filtro feito pelo RLS no servidor).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Carrega sempre ao abrir, para mostrar a notificação que acabou de chegar.
    Future.microtask(() {
      if (mounted) context.read<NotificationsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: RefreshIndicator(
        onRefresh: provider.load,
        child: _buildBody(provider),
      ),
    );
  }

  /// Estados: a carregar, erro, vazio ou lista (RC9).
  Widget _buildBody(NotificationsProvider provider) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Erro e vazio ficam dentro de uma ListView para o pull-to-refresh funcionar.
    if (provider.error != null && provider.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: ErrorView(message: provider.error!, onRetry: provider.load),
          ),
        ],
      );
    }

    if (provider.items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.notifications_none,
              message: 'Ainda não recebeste notificações.',
            ),
          ),
        ],
      );
    }

    final dateFormat = DateFormat("d MMM yyyy 'às' HH:mm", 'pt_PT');

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: provider.items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final AppNotification n = provider.items[index];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.campaign_outlined)),
          title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(n.body),
              const SizedBox(height: 4),
              Text(
                '${dateFormat.format(n.createdAt)} • Para: ${n.target.label}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
