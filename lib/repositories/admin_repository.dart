import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_stats.dart';
import '../models/app_user.dart';

class AdminRepository {
  final SupabaseClient _client = Supabase.instance.client;

  // chama a função admin_stats da bd (só funciona se for admin)
  Future<AdminStats> fetchStats() async {
    final data = await _client.rpc('admin_stats');
    return AdminStats.fromJson(Map<String, dynamic>.from(data as Map));
  }

  // vai buscar todos os utilizadores
  Future<List<AppUser>> fetchUsers() async {
    final data = await _client.from('profiles').select().order('name');
    return (data as List).map((json) => AppUser.fromJson(json)).toList();
  }

  // bloqueia ou desbloqueia um utilizador
  Future<void> toggleUserBlock(String userId, bool isBlocked) async {
    await _updateProfile(userId, {'is_blocked': isBlocked});
  }

  // muda o perfil do utilizador (jogador <-> gestor)
  Future<void> changeUserRole(String userId, UserRole role) async {
    await _updateProfile(userId, {'role': role.name});
  }

  // faz o update e verifica se mudou alguma linha (se o rls bloquear não dá erro)
  Future<void> _updateProfile(String userId, Map<String, dynamic> values) async {
    final rows = await _client
        .from('profiles')
        .update(values)
        .eq('id', userId)
        .select('id');

    if (rows.isEmpty) {
      throw Exception('Sem permissão para alterar este utilizador.');
    }
  }
}
