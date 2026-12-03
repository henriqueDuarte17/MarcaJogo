import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/club.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../widgets/club_card.dart';
import '../../widgets/state_views.dart';

/// Home do jogador: lista de clubes com pesquisa e pull-to-refresh.
class PlayerClubsTab extends StatefulWidget {
  const PlayerClubsTab({super.key});

  @override
  State<PlayerClubsTab> createState() => _PlayerClubsTabState();
}

class _PlayerClubsTabState extends State<PlayerClubsTab> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Só depois de o primeiro frame estar desenhado, para não chamar
    // notifyListeners() a meio da construção do widget.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ClubsProvider>().loadApproved();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<ClubsProvider>();
    final fullName = context.watch<AuthProvider>().user?.name ?? '';
    final firstName = fullName.split(' ').first;
    final filtered = provider.clubs.where((c) => c.matches(_query)).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firstName.isEmpty ? 'Olá!' : 'Olá, $firstName',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Onde queres jogar hoje?',
                    style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: SearchBar(
              hintText: 'Pesquisar clube ou cidade',
              leading: const Icon(Icons.search),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.loadApproved,
              child: _buildList(provider, filtered),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ClubsProvider provider, List<Club> filtered) {
    // 1) A carregar pela primeira vez
    if (provider.isLoading && !provider.hasClubs) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2) Erro
    if (provider.error != null && !provider.hasClubs) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: ErrorView(
              message: provider.error!,
              onRetry: provider.loadApproved,
            ),
          ),
        ],
      );
    }

    // 3) Vazio (sem clubes, ou a pesquisa não encontrou nada)
    if (filtered.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 320,
            child: EmptyView(
              icon: Icons.search_off,
              message: _query.isEmpty
                  ? 'Ainda não há clubes disponíveis.'
                  : 'Sem resultados para “$_query”.',
            ),
          ),
        ],
      );
    }

    // 4) Lista
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      itemCount: filtered.length,
      itemBuilder: (context, index) => ClubCard(
        club: filtered[index],
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Detalhe do clube em breve')),
        ),
      ),
    );
  }
}
