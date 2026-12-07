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

  /// Criar um novo clube
  Future<void> createClub({
    required String managerId,
    required String name,
    required String city,
    required String address,
    String? phone,
  }) async {
    await _client.from('clubs').insert({
      'manager_id': managerId,
      'name': name,
      'city': city,
      'address': address,
      'phone': phone,
      'is_approved': true, //  CLUBES SÃO APROVADOS POR DEFEITO
    });
  }

  /// Eliminar um clube
  Future<void> deleteClub(String id) async {
    await _client.from('clubs').delete().eq('id', id);
  }
}
