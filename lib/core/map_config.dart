import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

// configuração comum aos dois mapas da app (mapa do jogador e escolher localização do gestor)
class MapConfig {
  MapConfig._(); // não é para criar objetos, só usar o que é static

  // centro de portugal, usado quando ainda não há posição
  static const portugalCenter = LatLng(39.3999, -8.2245);

  // zoom que mostra portugal inteiro
  static const portugalZoom = 6.5;

  // imagens do mapa vindas do openstreetmap, o userAgent tem de ser o id da app
  static TileLayer tileLayer() => TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.my_flutter_app',
      );

  // créditos do openstreetmap no canto do mapa (é obrigatório pela licença deles)
  static Widget attribution() => SimpleAttributionLayer.singleLink(
        text: '© OpenStreetMap contributors',
        alignment: Alignment.bottomLeft,
      );
}
