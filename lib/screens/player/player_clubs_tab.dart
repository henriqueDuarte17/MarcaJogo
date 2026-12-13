import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/club.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../widgets/club_card.dart';
import '../../widgets/state_views.dart';

/// Home do jogador: lista de clubes com pesquisa, filtro por desporto,
/// ordenação (A4) e pull-to-refresh (RC5).
class PlayerClubsTab extends StatefulWidget {
  const PlayerClubsTab({super.key});

  @override
  State<PlayerClubsTab> createState() => _PlayerClubsTabState();
}

class _PlayerClubsTabState extends State<PlayerClubsTab> {
  String _query = '';

  /// Desporto escolhido nos chips: null = todos, 'padel' ou 'tenis'
  /// (os mesmos valores do enum sport_type da base de dados).
  String? _sport;

  /// Ordenação escolhida no menu.
  ClubSort _sort = ClubSort.name;

  /// Há algum filtro ativo? Serve para escolher a mensagem do estado vazio.
  bool get _hasFilters => _query.trim().isNotEmpty || _sport != null;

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
    // 1) filtra por texto e por desporto, 2) ordena o resultado.
    // Tudo feito na app com os clubes já carregados (sem novo pedido ao servidor).
    final filtered = sortClubs(
      provider.clubs.where((c) => c.matches(_query) && c.hasSport(_sport)).toList(),
      _sort,
    );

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
          _buildFilters(),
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

  /// Linha com os chips de desporto (à esquerda) e o menu de ordenação (à direita).
  Widget _buildFilters() {
    // Opções dos chips: valor guardado em _sport -> texto mostrado.
    const sportOptions = <String?, String>{
      null: 'Todos',
      'padel': 'Padel',
      'tenis': 'Ténis',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
      child: Row(
        children: [
          // Os chips fazem scroll na horizontal se não couberem no ecrã.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final option in sportOptions.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(option.value),
                        selected: _sport == option.key,
                        onSelected: (_) => setState(() => _sport = option.key),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Menu de ordenação: mostra a opção atual e abre a lista ao tocar.
          PopupMenuButton<ClubSort>(
            tooltip: 'Ordenar',
            initialValue: _sort,
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (_) => [
              for (final sort in ClubSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 20),
                  const SizedBox(width: 4),
                  Text(_sort == ClubSort.name ? 'Nome' : 'Preço'),
                ],
              ),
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

    // 2) Erro (sem rede, por exemplo)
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
              message: _hasFilters
                  ? 'Nenhum clube corresponde à pesquisa ou aos filtros.'
                  : 'Ainda não há clubes disponíveis.',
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
        onTap: () => context.push('/club/${filtered[index].id}'),
      ),
    );
  }
}
