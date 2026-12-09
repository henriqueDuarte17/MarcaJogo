import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_stats.dart';
import '../models/app_user.dart';

class AdminRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Chama a função admin_stats() da base de dados (rpc = remote procedure call).
  /// O servidor recusa o pedido se quem chama não for administrador.
  Future<AdminStats> fetchStats() async {
    final data = await _client.rpc('admin_stats');
    return AdminStats.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Vai buscar todos os utilizadores (jogadores, gestores e admins)
  Future<List<AppUser>> fetchUsers() async {
    final data = await _client.from('profiles').select().order('name');
    return (data as List).map((json) => AppUser.fromJson(json)).toList();
  }

  /// Bloqueia ou desbloqueia um utilizador
  Future<void> toggleUserBlock(String userId, bool isBlocked) async {
    await _client.from('profiles').update({'is_blocked': isBlocked}).eq('id', userId);
  }
}
