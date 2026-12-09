import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../providers/manager_bookings_provider.dart';
import '../../widgets/club_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

/// ficheiro que mostra a Home do gestor: resumo e os seus clubes (lidos do Supabase).
class ManagerDashboardTab extends StatefulWidget {
  const ManagerDashboardTab({super.key});

  @override
  State<ManagerDashboardTab> createState() => _ManagerDashboardTabState();
}

class _ManagerDashboardTabState extends State<ManagerDashboardTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        context.read<ClubsProvider>().loadMine(user.id);
        context.read<ManagerBookingsProvider>().loadBookingsForDate(user.id, DateTime.now());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    final provider = context.watch<ClubsProvider>();
    final myClubs = provider.myClubs;
    final totalCourts = myClubs.fold<int>(0, (sum, c) => sum + c.courtCount);
    final firstName = user.name.split(' ').first;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => provider.loadMine(user.id),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          children: [
            Text('Olá, $firstName',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Resumo do teu clube', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            if (provider.isLoading && myClubs.isEmpty)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.error != null && myClubs.isEmpty)
              SizedBox(
                height: 320,
                child: ErrorView(
                  message: provider.error!,
                  onRetry: () => provider.loadMine(user.id),
                ),
              )
            else if (myClubs.isEmpty)
                const SizedBox(
                  height: 320,
                  child: EmptyView(
                    icon: Icons.storefront_outlined,
                    message: 'Ainda não tens nenhum clube registado.',
                  ),
                )
              else ...[
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                            value: '$totalCourts', label: 'Campos', highlighted: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        // O 'watch' aqui garante que as "reservas de hoje" vao ser atualizadas!
                        child: StatCard(
                          value: '${context.watch<ManagerBookingsProvider>().bookings.where((b) => b.status != 'cancelada').length}', 
                          label: 'Reservas hoje'
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Os meus clubes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  for (final club in myClubs)
                    ClubCard(
                      club: club,
                      badge: StatusChip(approved: club.isApproved),
                    ),
                ],
          ],
        ),
      ),
    );
  }
}
