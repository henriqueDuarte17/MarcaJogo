import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/club.dart';

/// Acesso à tabela `clubs`.
/// um jogador só recebe clubes aprovados, um gestor recebe também os seus.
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

  /// Um clube pelo id. Se o RLS não deixar ver, devolve erro.
  Future<Club> fetchClub(String id) async {
    final data = await _client.from('clubs').select(_select).eq('id', id).single();
    return Club.fromJson(data);
  }

  /// Criar um novo clube.
  /// [lat] e [lng] são a posição escolhida no mapa pelo gestor
  /// (é o que faz o clube aparecer no mapa dos jogadores).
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
      'is_approved': true, //  CLUBES SÃO APROVADOS POR DEFEITO
    });
  }

  /// Editar os dados de um clube existente (incluindo a localização).
  /// No servidor, a política RLS `clubs_update_manager` só deixa o próprio
  /// gestor alterar o clube, e o trigger `protect_club_columns` impede-o de
  /// mudar o `is_approved` ou o `manager_id`.
  Future<void> updateClub({
    required String id,
    required String name,
    required String city,
    required String address,
    required double lat,
    required double lng,
    String? phone,
  }) async {
    // O .select('id') no fim pede ao Supabase as linhas que foram alteradas.
    // Se o RLS bloquear, o update não dá erro: simplesmente não altera nada.
    // Por isso verificamos se veio alguma linha para avisar o utilizador.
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

  /// Eliminar um clube
  Future<void> deleteClub(String id) async {
    await _client.from('clubs').delete().eq('id', id);
  }
}
