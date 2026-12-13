import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/club.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

// opções do filtro dos clubes
enum _ClubFilter {
  all('Todos'),
  pending('Pendentes'),
  approved('Aprovados');

  const _ClubFilter(this.label);
  final String label;
}

// tab onde o admin aprova ou suspende clubes
class AdminClubsTab extends StatefulWidget {
  const AdminClubsTab({super.key});

  @override
  State<AdminClubsTab> createState() => _AdminClubsTabState();
}

class _AdminClubsTabState extends State<AdminClubsTab> {
  _ClubFilter _filter = _ClubFilter.all;

  @override
  void initState() {
    super.initState();
    // carrega os clubes quando abre a tab
    Future.microtask(() {
      if (mounted) context.read<AdminProvider>().loadClubs();
    });
  }

  // aplica o filtro escolhido
  List<Club> _filtered(List<Club> clubs) {
    switch (_filter) {
      case _ClubFilter.all:
        return clubs;
      case _ClubFilter.pending:
        return clubs.where((c) => !c.isApproved).toList();
      case _ClubFilter.approved:
        return clubs.where((c) => c.isApproved).toList();
    }
  }

  // pede confirmação e aprova ou suspende o clube
  Future<void> _setApproved(Club club, bool approve) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approve ? 'Aprovar Clube' : 'Suspender Clube'),
        content: Text(
          approve
              ? 'O clube "${club.name}" passa a estar visível para todos os jogadores.'
              : 'O clube "${club.name}" deixa de aparecer aos jogadores e não aceita novas reservas. '
                  'As reservas já feitas mantêm-se.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: approve ? Colors.green : Colors.red,
            ),
            child: Text(approve ? 'Aprovar' : 'Suspender'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<AdminProvider>().setClubApproved(club.id, approve);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Clube ${approve ? 'aprovado' : 'suspenso'} com sucesso.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao alterar o estado do clube.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final pendingCount = provider.clubs.where((c) => !c.isApproved).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerir Clubes'),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // botões do filtro (nos pendentes mostra quantos há)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<_ClubFilter>(
              segments: _ClubFilter.values
                  .map((f) => ButtonSegment(
                        value: f,
                        label: Text(f == _ClubFilter.pending && pendingCount > 0
                            ? '${f.label} ($pendingCount)'
                            : f.label),
                      ))
                  .toList(),
              selected: {_filter},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => setState(() => _filter = selection.first),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.loadClubs,
              child: _buildList(provider),
            ),
          ),
        ],
      ),
    );
  }

  // mostra a carregar, erro, vazio ou a lista
  Widget _buildList(AdminProvider provider) {
    // a carregar
    if (provider.clubsLoading && provider.clubs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // erro (dentro de uma listview para dar para puxar e atualizar)
    if (provider.clubsError != null && provider.clubs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: ErrorView(message: provider.clubsError!, onRetry: provider.loadClubs),
          ),
        ],
      );
    }

    final clubs = _filtered(provider.clubs);

    // lista vazia
    if (clubs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.store_outlined,
              message: _filter == _ClubFilter.pending
                  ? 'Não há clubes à espera de aprovação.'
                  : 'Não há clubes para mostrar.',
            ),
          ),
        ],
      );
    }

    // lista dos clubes
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: clubs.length,
      itemBuilder: (context, index) => _buildClubCard(clubs[index]),
    );
  }

  Widget _buildClubCard(Club club) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              club.name,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text('${club.city} • ${club.address}'),
            Text('${club.courtCount} campos ativos', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            // wrap para o botão passar para baixo se não couber
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChip(approved: club.isApproved),
                // se está aprovado mostra suspender, senão mostra aprovar
                club.isApproved
                    ? OutlinedButton.icon(
                        onPressed: () => _setApproved(club, false),
                        icon: const Icon(Icons.block, color: Colors.red),
                        label: const Text('Suspender'),
                      )
                    : FilledButton.icon(
                        onPressed: () => _setApproved(club, true),
                        icon: const Icon(Icons.check),
                        label: const Text('Aprovar'),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
