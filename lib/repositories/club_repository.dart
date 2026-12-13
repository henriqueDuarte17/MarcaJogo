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

  /// Todos os clubes, aprovados e pendentes (painel de admin).
  /// Só o admin recebe tudo: a política `clubs_select` deixa ver um clube se
  /// estiver aprovado, se for do próprio gestor, ou se quem pede for admin.
  Future<List<Club>> fetchAllClubs() async {
    final data = await _client
        .from('clubs')
        .select(_select)
        .order('is_approved') // false vem primeiro: os pendentes ficam no topo
        .order('name');
    return data.map((json) => Club.fromJson(json)).toList();
  }

  /// Aprovar (true) ou suspender (false) um clube. Só o admin consegue:
  /// a política `clubs_update_admin` e o trigger `protect_club_columns`
  /// impedem um gestor de mudar o is_approved.
  Future<void> setApproved(String clubId, bool approved) async {
    final rows = await _client
        .from('clubs')
        .update({'is_approved': approved})
        .eq('id', clubId)
        .select('id'); // para sabermos se alguma linha foi mesmo alterada

    if (rows.isEmpty) {
      throw Exception('Sem permissão para alterar este clube.');
    }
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
      // Não enviamos is_approved: na BD o valor por defeito é false, por isso
      // o clube fica pendente até o admin o aprovar. A política de INSERT
      // também recusa um clube criado já como aprovado.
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
