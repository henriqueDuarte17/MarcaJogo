import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../core/map_config.dart';
import '../../providers/clubs_provider.dart';
import '../../models/club.dart';
import '../../widgets/state_views.dart';

/// Separador "Mapa" do jogador: mostra os clubes aprovados como pins num mapa.
/// Usa os mesmos dados do separador "Clubes" (o ClubsProvider), por isso
/// não faz um pedido extra ao Supabase se a lista já estiver carregada.
class PlayerMapTab extends StatefulWidget {
  const PlayerMapTab({super.key});

  @override
  State<PlayerMapTab> createState() => _PlayerMapTabState();
}

class _PlayerMapTabState extends State<PlayerMapTab> {
  /// Permite mexer na câmara do mapa a partir do código (ex.: "ver todos").
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Carregar os clubes (caso ainda não tenham sido lidos ao abrir a app)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<ClubsProvider>();
        if (!provider.hasClubs && !provider.isLoading) {
          provider.loadApproved();
        }
      }
    });
  }

  /// Só os clubes que têm coordenadas (lat/lng) preenchidas na base de dados.
  List<Club> _withLocation(List<Club> clubs) =>
      clubs.where((c) => c.lat != null && c.lng != null).toList();

  /// Enquadramento da câmara para que todos os pontos fiquem visíveis.
  /// O padding deixa margem à volta e o maxZoom evita um zoom exagerado
  /// quando só existe um clube.
  CameraFit _fitFor(List<LatLng> points) => CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(64),
        maxZoom: 15,
      );

  /// Move a câmara para mostrar todos os clubes (botão "Ver todos").
  void _showAll(List<Club> clubs) {
    final points = clubs.map((c) => LatLng(c.lat!, c.lng!)).toList();
    if (points.isNotEmpty) _mapController.fitCamera(_fitFor(points));
  }

  /// Volta a pedir os clubes ao Supabase (botão de atualizar).
  Future<void> _refresh() async {
    final provider = context.read<ClubsProvider>();
    // Se já havia clubes, o mapa continua no ecrã durante o pedido,
    // por isso no fim podemos mover a câmara com segurança.
    final mapStaysVisible = provider.hasClubs;

    await provider.loadApproved();
    if (!mounted) return;

    if (provider.error != null) {
      // Sem rede: mantemos o que já estava no mapa e avisamos.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    } else if (mapStaysVisible) {
      _showAll(_withLocation(provider.clubs));
    }
  }

  /// Bottom sheet com o resumo do clube quando se toca num pin.
  void _showClubDetails(BuildContext context, Club club) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(club.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('${club.city} • ${club.address}'),
              const SizedBox(height: 8),
              Text('${club.courtCount} campos disponíveis'),
              // Desportos (ex.: "Padel • Ténis"), só se o clube tiver campos.
              if (club.sports.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(club.sports.map(sportLabel).join(' • ')),
              ],
              // Preço mais baixo dos campos ativos.
              if (club.minPrice != null) ...[
                const SizedBox(height: 4),
                Text('Desde ${club.minPrice!.toStringAsFixed(2)} €/hora'),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx); // fecha o bottom sheet
                    context.push('/club/${club.id}'); // abre o detalhe do clube
                  },
                  child: const Text('Ver Detalhes e Horários'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubsProvider>();
    final clubsWithLocation = _withLocation(provider.clubs);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Clubes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: provider.isLoading ? null : _refresh,
          ),
        ],
      ),
      body: _buildBody(provider, clubsWithLocation),
      // Botão para voltar a enquadrar todos os clubes depois de mexer no mapa.
      floatingActionButton: clubsWithLocation.isEmpty
          ? null
          : FloatingActionButton.small(
              tooltip: 'Ver todos os clubes',
              onPressed: () => _showAll(clubsWithLocation),
              child: const Icon(Icons.zoom_out_map),
            ),
    );
  }

  /// Escolhe o que mostrar: a carregar, erro, ou o mapa (RC9).
  Widget _buildBody(ClubsProvider provider, List<Club> clubsWithLocation) {
    // 1) A carregar pela primeira vez (ainda sem dados nenhuns)
    if (provider.isLoading && !provider.hasClubs) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2) Erro sem dados para mostrar (ex.: sem rede ao abrir a app)
    if (provider.error != null && !provider.hasClubs) {
      return ErrorView(message: provider.error!, onRetry: provider.loadApproved);
    }

    // 3) Mapa
    final points = clubsWithLocation.map((c) => LatLng(c.lat!, c.lng!)).toList();

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            // Se houver clubes, a câmara começa a enquadrar todos;
            // senão mostra Portugal inteiro.
            initialCameraFit: points.isEmpty ? null : _fitFor(points),
            initialCenter: MapConfig.portugalCenter,
            initialZoom: MapConfig.portugalZoom,
          ),
          children: [
            MapConfig.tileLayer(),
            MarkerLayer(
              markers: clubsWithLocation
                  .map((club) => Marker(
                        point: LatLng(club.lat!, club.lng!),
                        width: 50,
                        height: 50,
                        // topCenter: o bico do pin fica em cima da localização real.
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onTap: () => _showClubDetails(context, club),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 45,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            MapConfig.attribution(),
          ],
        ),
        // 4) Estado vazio: há mapa mas nenhum clube com localização
        if (clubsWithLocation.isEmpty)
          const Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: EmptyView(
                icon: Icons.location_off,
                message: 'Ainda não há clubes com localização no mapa.',
              ),
            ),
          ),
      ],
    );
  }
}
