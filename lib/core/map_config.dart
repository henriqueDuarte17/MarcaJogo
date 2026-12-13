import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Configuração partilhada pelos mapas da app:
/// - o mapa de clubes do jogador (PlayerMapTab)
/// - o ecrã onde o gestor escolhe a localização do clube (LocationPickerScreen)
/// Assim, se for preciso mudar o fornecedor de mapas, muda-se só aqui.
class MapConfig {
  MapConfig._(); // não é para criar objetos desta classe, só usar o que é static

  /// Centro de Portugal continental, usado quando ainda não há posição.
  static const portugalCenter = LatLng(39.3999, -8.2245);

  /// Zoom que mostra Portugal inteiro no ecrã.
  static const portugalZoom = 6.5;

  /// Camada com as "imagens" do mapa (tiles), vindas do OpenStreetMap (gratuito).
  /// O userAgentPackageName identifica a app perante o OpenStreetMap
  /// (é uma regra de utilização deles) e tem de ser o applicationId do Android.
  static TileLayer tileLayer() => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.my_flutter_app',
      );

  /// Créditos "© OpenStreetMap contributors" no canto do mapa.
  /// A licença do OpenStreetMap obriga a mostrar isto sempre que se usa o mapa.
  /// Fica em baixo à esquerda para não ficar tapado pelos botões flutuantes.
  static Widget attribution() => SimpleAttributionLayer.singleLink(
        text: '© OpenStreetMap contributors',
        alignment: Alignment.bottomLeft,
      );
}
