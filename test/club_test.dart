// TESTES UNITÁRIOS (RC11) - modelo Club, pesquisa, filtro e ordenação (A4)

import 'package:flutter_test/flutter_test.dart';

import 'package:my_flutter_app/models/club.dart';

/// Cria um clube de teste a partir de JSON, igual ao que vem do Supabase.
/// [courts] é a lista de campos do clube (sport, price_per_hour, is_active).
Club makeClub(String name, {String city = 'Lisboa', List<Map<String, dynamic>> courts = const []}) {
  return Club.fromJson({
    'id': name,
    'name': name,
    'city': city,
    'address': 'Rua Teste',
    'is_approved': true,
    'lat': 38.7,
    'lng': -9.1,
    'courts': courts,
  });
}

void main() {
  group('Club.fromJson', () {
    test('lê os dados do clube e resume os campos ativos', () {
      final club = makeClub('Padel Lisboa', courts: [
        {'sport': 'padel', 'price_per_hour': 20, 'is_active': true},
        {'sport': 'padel', 'price_per_hour': 18.5, 'is_active': true},
        {'sport': 'tenis', 'price_per_hour': 10, 'is_active': false}, // inativo: ignorado
      ]);

      expect(club.name, 'Padel Lisboa');
      expect(club.lat, 38.7);
      expect(club.courtCount, 2); // só os ativos contam
      expect(club.minPrice, 18.5); // o mais baixo dos ativos
      expect(club.sports, {'padel'}); // ténis está inativo
    });

    test('clube sem campos fica sem preço e sem desportos', () {
      final club = makeClub('Vazio');
      expect(club.courtCount, 0);
      expect(club.minPrice, isNull);
      expect(club.sports, isEmpty);
    });
  });

  group('Pesquisa e filtro (A4)', () {
    final club = makeClub('Queluz Padel', city: 'Sintra', courts: [
      {'sport': 'padel', 'price_per_hour': 20, 'is_active': true},
    ]);

    test('matches procura no nome e na cidade, sem ligar a maiúsculas', () {
      expect(club.matches('queluz'), isTrue);
      expect(club.matches('SINTRA'), isTrue);
      expect(club.matches(''), isTrue); // pesquisa vazia mostra tudo
      expect(club.matches('Porto'), isFalse);
    });

    test('hasSport filtra pelo desporto (null = todos)', () {
      expect(club.hasSport(null), isTrue);
      expect(club.hasSport('padel'), isTrue);
      expect(club.hasSport('tenis'), isFalse);
    });
  });

  group('sortClubs (A4)', () {
    final caro = makeClub('Alpha', courts: [
      {'sport': 'padel', 'price_per_hour': 30, 'is_active': true},
    ]);
    final barato = makeClub('beta', courts: [
      {'sport': 'padel', 'price_per_hour': 10, 'is_active': true},
    ]);
    final semPreco = makeClub('Gama'); // sem campos

    test('ordena por nome sem ligar a maiúsculas', () {
      final result = sortClubs([semPreco, barato, caro], ClubSort.name);
      expect(result.map((c) => c.name), ['Alpha', 'beta', 'Gama']);
    });

    test('ordena por preço e põe os clubes sem preço no fim', () {
      final result = sortClubs([semPreco, caro, barato], ClubSort.price);
      expect(result.map((c) => c.name), ['beta', 'Alpha', 'Gama']);
    });

    test('não altera a lista original', () {
      final original = [caro, barato];
      sortClubs(original, ClubSort.price);
      expect(original.first.name, 'Alpha');
    });
  });

  test('sportLabel converte o valor da base de dados no nome legível', () {
    expect(sportLabel('tenis'), 'Ténis');
    expect(sportLabel('padel'), 'Padel');
  });
}
