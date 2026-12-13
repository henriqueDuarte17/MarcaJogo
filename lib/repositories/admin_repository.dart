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
    await _updateProfile(userId, {'is_blocked': isBlocked});
  }

  /// Muda o perfil de um utilizador (ex.: de Jogador para Gestor).
  /// role.name dá o texto do enum ('player' ou 'manager'), igual ao da BD.
  Future<void> changeUserRole(String userId, UserRole role) async {
    await _updateProfile(userId, {'role': role.name});
  }

  /// Faz o update na tabela profiles e confirma que alguma linha mudou.
  /// Segurança no servidor (RC3):
  /// - a política RLS `profiles_update` só deixa o admin alterar outros perfis;
  /// - o trigger `protect_profile_columns` impede quem não é admin de mudar
  ///   role, is_blocked ou email (mesmo no próprio perfil).
  /// Se o RLS bloquear, o Supabase não dá erro, apenas não altera nada.
  /// Por isso pedimos as linhas alteradas com .select('id') e verificamos.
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
