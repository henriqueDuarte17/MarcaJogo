import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../core/map_config.dart';
import '../../providers/clubs_provider.dart';
import '../../models/club.dart';
import '../../widgets/state_views.dart';

// separador mapa do jogador, mostra os clubes aprovados como pins (usa os mesmos dados da lista de clubes)
class PlayerMapTab extends StatefulWidget {
  const PlayerMapTab({super.key});

  @override
  State<PlayerMapTab> createState() => _PlayerMapTabState();
}

class _PlayerMapTabState extends State<PlayerMapTab> {
  final MapController _mapController = MapController(); // serve para mexer na câmara do mapa pelo código

  @override
  void initState() {
    super.initState();
    // carregar os clubes caso ainda não tenham sido carregados
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<ClubsProvider>();
        if (!provider.hasClubs && !provider.isLoading) {
          provider.loadApproved();
        }
      }
    });
  }

  // devolve só os clubes que têm lat e lng preenchidos
  List<Club> _withLocation(List<Club> clubs) =>
      clubs.where((c) => c.lat != null && c.lng != null).toList();

  // enquadra a câmara para todos os pontos ficarem visíveis (maxZoom evita zoom exagerado com 1 clube)
  CameraFit _fitFor(List<LatLng> points) => CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(64),
        maxZoom: 15,
      );

  // move a câmara para mostrar todos os clubes
  void _showAll(List<Club> clubs) {
    final points = clubs.map((c) => LatLng(c.lat!, c.lng!)).toList();
    if (points.isNotEmpty) _mapController.fitCamera(_fitFor(points));
  }

  // volta a pedir os clubes à supabase
  Future<void> _refresh() async {
    final provider = context.read<ClubsProvider>();
    final mapStaysVisible = provider.hasClubs; // se já havia clubes o mapa continua no ecrã durante o pedido

    await provider.loadApproved();
    if (!mounted) return;

    if (provider.error != null) {
      // sem rede: mantém o que estava e avisa
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error!)),
      );
    } else if (mapStaysVisible) {
      _showAll(_withLocation(provider.clubs));
    }
  }

  // bottom sheet com o resumo do clube quando se toca num pin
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
              // desportos do clube, só se tiver campos
              if (club.sports.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(club.sports.map(sportLabel).join(' • ')),
              ],
              // preço mais baixo dos campos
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
      // botão para voltar a ver todos os clubes depois de mexer no mapa
      floatingActionButton: clubsWithLocation.isEmpty
          ? null
          : FloatingActionButton.small(
              tooltip: 'Ver todos os clubes',
              onPressed: () => _showAll(clubsWithLocation),
              child: const Icon(Icons.zoom_out_map),
            ),
    );
  }

  // escolhe o que mostrar: a carregar, erro ou o mapa
  Widget _buildBody(ClubsProvider provider, List<Club> clubsWithLocation) {
    // a carregar pela primeira vez
    if (provider.isLoading && !provider.hasClubs) {
      return const Center(child: CircularProgressIndicator());
    }

    // erro sem dados para mostrar (ex: sem rede)
    if (provider.error != null && !provider.hasClubs) {
      return ErrorView(message: provider.error!, onRetry: provider.loadApproved);
    }

    final points = clubsWithLocation.map((c) => LatLng(c.lat!, c.lng!)).toList();

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            // se houver clubes começa a mostrar todos, senão mostra portugal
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
                        alignment: Alignment.topCenter, // o bico do pin fica na localização certa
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
        // aviso quando nenhum clube tem localização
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
