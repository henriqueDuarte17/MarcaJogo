// nome do desporto para mostrar (na bd é só tenis ou padel)
String sportLabel(String sport) => sport == 'tenis' ? 'Ténis' : 'Padel';

// opções para ordenar a lista de clubes
enum ClubSort {
  name('Nome (A-Z)'),
  price('Preço mais baixo');

  const ClubSort(this.label);
  final String label;
}

// devolve uma cópia da lista ordenada (está aqui para dar para testar)
List<Club> sortClubs(List<Club> clubs, ClubSort sort) {
  final sorted = [...clubs]; // cópia da lista
  switch (sort) {
    case ClubSort.name:
      // ordena pelo nome sem ligar a maiúsculas
      sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case ClubSort.price:
      sorted.sort((a, b) {
        // clubes sem preço vão para o fim
        if (a.minPrice == null && b.minPrice == null) return 0;
        if (a.minPrice == null) return 1;
        if (b.minPrice == null) return -1;
        return a.minPrice!.compareTo(b.minPrice!);
      });
  }
  return sorted;
}

// clube da tabela clubs com um resumo dos campos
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

  // converte o json do clube (que traz a lista dos campos em 'courts')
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

  // true se o clube tem esse desporto (null = todos)
  bool hasSport(String? sport) => sport == null || sports.contains(sport);

  // pesquisa pelo nome ou pela cidade
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || city.toLowerCase().contains(q);
  }
}
