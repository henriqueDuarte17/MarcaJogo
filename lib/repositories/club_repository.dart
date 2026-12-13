import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/club.dart';

// acesso à tabela clubs (o jogador só vê os aprovados, o gestor vê também os seus)
class ClubRepository {
  final SupabaseClient _client = Supabase.instance.client;

  // '*' = todas as colunas do clube; courts(...) = junta os campos de cada clube
  static const _select = '*, courts(sport, price_per_hour, is_active)';

  Future<List<Club>> fetchApprovedClubs() async {
    final data = await _client
        .from('clubs')
        .select(_select)
        .eq('is_approved', true)
        .order('name');
    return data.map((json) => Club.fromJson(json)).toList();
  }

  Future<List<Club>> fetchMyClubs(String managerId) async {
    final data = await _client
        .from('clubs')
        .select(_select)
        .eq('manager_id', managerId)
        .order('name');
    return data.map((json) => Club.fromJson(json)).toList();
  }

  // todos os clubes aprovados e pendentes, só o admin recebe todos por causa do rls
  Future<List<Club>> fetchAllClubs() async {
    final data = await _client
        .from('clubs')
        .select(_select)
        .order('is_approved') // os pendentes (false) ficam primeiro
        .order('name');
    return data.map((json) => Club.fromJson(json)).toList();
  }

  // aprovar (true) ou suspender (false) um clube, só o admin consegue
  Future<void> setApproved(String clubId, bool approved) async {
    final rows = await _client
        .from('clubs')
        .update({'is_approved': approved})
        .eq('id', clubId)
        .select('id'); // devolve as linhas alteradas, se vier vazio o rls bloqueou

    if (rows.isEmpty) {
      throw Exception('Sem permissão para alterar este clube.');
    }
  }

  // vai buscar um clube pelo id
  Future<Club> fetchClub(String id) async {
    final data = await _client.from('clubs').select(_select).eq('id', id).single();
    return Club.fromJson(data);
  }

  // criar um clube novo, lat e lng são a posição escolhida no mapa
  Future<void> createClub({
    required String managerId,
    required String name,
    required String city,
    required String address,
    required double lat,
    required double lng,
    String? phone,
  }) async {
    await _client.from('clubs').insert({
      'manager_id': managerId,
      'name': name,
      'city': city,
      'address': address,
      'phone': phone,
      'lat': lat,
      'lng': lng,
      // não mandamos is_approved, na bd é false por defeito e fica pendente até o admin aprovar
    });
  }

  // editar os dados de um clube, o rls só deixa o próprio gestor alterar
  Future<void> updateClub({
    required String id,
    required String name,
    required String city,
    required String address,
    required double lat,
    required double lng,
    String? phone,
  }) async {
    // se o rls bloquear o update não dá erro, por isso vemos se veio alguma linha no select
    final rows = await _client
        .from('clubs')
        .update({
          'name': name,
          'city': city,
          'address': address,
          'phone': phone,
          'lat': lat,
          'lng': lng,
        })
        .eq('id', id)
        .select('id');

    if (rows.isEmpty) {
      throw Exception('Não tens permissão para editar este clube.');
    }
  }

  // eliminar um clube
  Future<void> deleteClub(String id) async {
    await _client.from('clubs').delete().eq('id', id);
  }
}
