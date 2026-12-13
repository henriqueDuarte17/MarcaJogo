import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/map_config.dart';

/// Ecrã onde o gestor escolhe a localização do clube tocando no mapa.
///
/// Como funciona:
/// 1. O formulário do clube abre este ecrã com `context.push<LatLng>(...)`.
/// 2. O gestor toca no mapa e aparece um pin nesse sítio.
/// 3. Ao carregar em "Confirmar", fazemos context.pop(posicao) e a posição
///    é devolvida ao formulário (é o resultado do await do push).
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// Posição que o clube já tinha (quando se está a editar). Pode ser null.
  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  /// Ponto escolhido pelo gestor. Começa com a posição antiga (se existir).
  LatLng? _picked;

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
              // Se o clube já tinha posição, abre perto dela; senão mostra Portugal.
              initialCenter: widget.initial ?? MapConfig.portugalCenter,
              initialZoom: hasInitial ? 16 : MapConfig.portugalZoom,
              // Cada toque no mapa dá-nos a latitude/longitude desse ponto.
              onTap: (tapPosition, point) => setState(() => _picked = point),
            ),
            children: [
              MapConfig.tileLayer(),
              // Só desenhamos o pin depois de haver um ponto escolhido.
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _picked!,
                      width: 50,
                      height: 50,
                      // topCenter: o bico do pin fica exatamente no ponto tocado.
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_on, color: Colors.red, size: 45),
                    ),
                  ],
                ),
              MapConfig.attribution(),
            ],
          ),
          // Pequena instrução por cima do mapa.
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
            // Botão desativado (null) enquanto não houver ponto escolhido.
            onPressed: _picked == null ? null : () => context.pop(_picked),
            icon: const Icon(Icons.check),
            label: const Text('Confirmar localização'),
          ),
        ),
      ),
    );
  }
}
