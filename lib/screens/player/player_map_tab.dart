import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/clubs_provider.dart';
import '../../models/club.dart';

class PlayerMapTab extends StatefulWidget {
  const PlayerMapTab({super.key});

  @override
  State<PlayerMapTab> createState() => _PlayerMapTabState();
}

class _PlayerMapTabState extends State<PlayerMapTab> {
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push('/club/${club.id}');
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

    // Filtrar apenas os clubes que tenham de facto coordenadas associadas na Base de Dados
    final clubsWithLocation = provider.clubs.where((c) => c.lat != null && c.lng != null).toList();

    // Centro do mapa em Portugal por defeito
    final initialCenter = clubsWithLocation.isNotEmpty
        ? LatLng(clubsWithLocation.first.lat!, clubsWithLocation.first.lng!)
        : const LatLng(39.3999, -8.2245);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Clubes'),
      ),
      body: provider.isLoading && clubsWithLocation.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: 6.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.my_flutter_app',
                ),
                MarkerLayer(
                  markers: clubsWithLocation.map((club) => Marker(
                    point: LatLng(club.lat!, club.lng!),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () => _showClubDetails(context, club),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 45,
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ),
    );
  }
}
