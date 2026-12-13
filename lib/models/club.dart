/// Nome legível de um desporto o valor que esta na base é so tenis ou padel.
String sportLabel(String sport) => sport == 'tenis' ? 'Ténis' : 'Padel';

/// Ordenações possíveis da lista de clubes (A4).
/// Cada opção tem o texto que aparece no menu.
enum ClubSort {
  name('Nome (A-Z)'),
  price('Preço mais baixo');

  const ClubSort(this.label);
  final String label;
}

/// Devolve uma NOVA lista ordenada (a original não é alterada).
/// Está fora do ecrã para se poder testar com testes unitários (RC11).
List<Club> sortClubs(List<Club> clubs, ClubSort sort) {
  final sorted = [...clubs]; // cópia da lista
  switch (sort) {
    case ClubSort.name:
      // toLowerCase para "alpha" e "Beta" ficarem pela ordem certa
      sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case ClubSort.price:
      sorted.sort((a, b) {
        // Clubes sem campos ativos não têm preço: vão para o fim da lista.
        if (a.minPrice == null && b.minPrice == null) return 0;
        if (a.minPrice == null) return 1;
        if (b.minPrice == null) return -1;
        return a.minPrice!.compareTo(b.minPrice!);
      });
  }
  return sorted;
}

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

  /// Filtro por desporto (A4): true se o clube tem pelo menos um campo
  /// desse desporto. [sport] null significa "todos os desportos".
  bool hasSport(String? sport) => sport == null || sports.contains(sport);

  /// Pesquisa por texto no nome ou na cidade (A4).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || city.toLowerCase().contains(q);
  }
}
