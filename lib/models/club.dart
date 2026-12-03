/// Nome legível de um desporto o valor que esta na base é so tenis ou padel.
String sportLabel(String sport) => sport == 'tenis' ? 'Ténis' : 'Padel';

/// Uma linha da tabela `clubs`, já com um resumo dos campos.
class Club {
  final String id;
  final String name;
  final String city;
  final String address;
  final String? phone;
  final String? photoUrl;
  final double? lat;
  final double? lng;
  final bool isApproved;
  final int courtCount; // campos ativos
  final double? minPrice; // preço/hora mais baixo
  final Set<String> sports; // {'padel', 'tenis'}

  const Club({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.isApproved,
    required this.courtCount,
    required this.sports,
    this.phone,
    this.photoUrl,
    this.lat,
    this.lng,
    this.minPrice,
  });

  /// O JSON vem de: select('*, courts(sport, price_per_hour, is_active)')
  /// ou seja, cada clube traz a lista dos seus campos dentro de 'courts'.
  factory Club.fromJson(Map<String, dynamic> json) {
    final courts = (json['courts'] as List<dynamic>? ?? [])
        .map((c) => c as Map<String, dynamic>)
        .where((c) => c['is_active'] as bool)
        .toList();
    final prices =
    courts.map((c) => (c['price_per_hour'] as num).toDouble()).toList();

    return Club(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String?,
      photoUrl: json['photo_url'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      isApproved: json['is_approved'] as bool,
      courtCount: courts.length,
      minPrice: prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b),
      sports: courts.map((c) => c['sport'] as String).toSet(),
    );
  }

  /// Pesquisa por texto no nome ou na cidade (A4).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || city.toLowerCase().contains(q);
  }
}
