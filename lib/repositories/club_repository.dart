import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/club.dart';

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
}
