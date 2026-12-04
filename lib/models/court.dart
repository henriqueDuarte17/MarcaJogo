/// Formata um preço: 24 -> '24 €', 18.5 -> '18.50 €'.
String formatPrice(double price) =>
    '${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)} €';

/// Uma linha da tabela `courts`.
class Court {
  final String id;
  final String clubId;
  final String name;
  final String sport; // 'padel' ou 'tenis'
  final String? surface;
  final bool isCovered;
  final double pricePerHour;
  final String openTime; // 'HH:MM'
  final String closeTime; // 'HH:MM'
  final int slotMinutes; // 60 ou 90

  const Court({
    required this.id,
    required this.clubId,
    required this.name,
    required this.sport,
    required this.isCovered,
    required this.pricePerHour,
    required this.openTime,
    required this.closeTime,
    required this.slotMinutes,
    this.surface,
  });

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      id: json['id'] as String,
      clubId: json['club_id'] as String,
      name: json['name'] as String,
      sport: json['sport'] as String,
      surface: json['surface'] as String?,
      isCovered: json['is_covered'] as bool,
      pricePerHour: (json['price_per_hour'] as num).toDouble(),
      openTime: _hhmm(json['open_time'] as String),
      closeTime: _hhmm(json['close_time'] as String),
      slotMinutes: json['slot_minutes'] as int,
    );
  }

  // corrige o que a base de dados devolve passa por exemplo '09:00:00'para '09:00'.
  static String _hhmm(String time) =>
      time.length >= 5 ? time.substring(0, 5) : time;
}
