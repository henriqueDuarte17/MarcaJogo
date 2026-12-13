import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/admin_provider.dart';
import '../../widgets/stat_card.dart';

class AdminDashboardTab extends StatefulWidget {
  const AdminDashboardTab({super.key});

  @override
  State<AdminDashboardTab> createState() => _AdminDashboardTabState();
}

class _AdminDashboardTabState extends State<AdminDashboardTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AdminProvider>().loadStats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final stats = provider.stats;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel de Administração'),
        centerTitle: false,
      ),
      // Enviar uma notificação push a todos ou a um grupo (RC6 b)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/send-notification'),
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Enviar notificação'),
      ),
      body: provider.isLoading && stats == null
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Text(provider.error!, style: const TextStyle(color: Colors.red)))
              : stats == null
                  ? const Center(child: Text('Nenhuns dados disponíveis.'))
                  : RefreshIndicator(
                      onRefresh: () => context.read<AdminProvider>().loadStats(),
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Text(
                            'Visão Global da Plataforma',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 1.5,
                            children: [
                              StatCard(
                                label: 'Total Utilizadores',
                                value: stats.users.toString(),
                              ),
                              StatCard(
                                label: 'Novos Utiliz. (7d)',
                                value: stats.newUsers7d.toString(),
                              ),
                              StatCard(
                                label: 'Total Clubes',
                                value: stats.clubs.toString(),
                              ),

                              StatCard(
                                label: 'Clubes Pendentes',
                                value: stats.pendingClubs.toString(),
                              ),
                              StatCard(
                                label: 'Reservas (7d)',
                                value: stats.bookings7d.toString(),
                                highlighted: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
    );
  }
}
