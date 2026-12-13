import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/map_config.dart';

// ecrã onde o gestor toca no mapa para escolher a localização do clube e devolve-a ao formulário
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  final LatLng? initial; // posição que o clube já tinha (quando está a editar)

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  LatLng? _picked; // ponto escolhido pelo gestor

  @override
  void initState() {
    super.initState();
    _picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final hasInitial = widget.initial != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Localização do clube')),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              // se já havia posição abre perto dela, senão mostra portugal
              initialCenter: widget.initial ?? MapConfig.portugalCenter,
              initialZoom: hasInitial ? 16 : MapConfig.portugalZoom,
              // cada toque no mapa dá a latitude/longitude desse ponto
              onTap: (tapPosition, point) => setState(() => _picked = point),
            ),
            children: [
              MapConfig.tileLayer(),
              // só mostra o pin depois de escolher um ponto
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 50,
                      height: 50,
                      alignment: Alignment.topCenter, // o bico do pin fica no ponto tocado
                      child: const Icon(Icons.location_on, color: Colors.red, size: 45),
                    ),
                  ],
                ),
              MapConfig.attribution(),
            ],
          ),
          // instrução por cima do mapa
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _picked == null
                      ? 'Toca no mapa para marcar onde fica o clube. Usa dois dedos para fazer zoom.'
                      : 'Podes tocar noutro sítio para mudar a posição.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            // botão desativado enquanto não houver ponto, o pop devolve a posição ao formulário
            onPressed: _picked == null ? null : () => context.pop(_picked),
            icon: const Icon(Icons.check),
            label: const Text('Confirmar localização'),
          ),
        ),
      ),
    );
  }
}
