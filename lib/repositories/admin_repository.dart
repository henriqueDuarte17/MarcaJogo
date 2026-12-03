import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_stats.dart';

class AdminRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Chama a função admin_stats() da base de dados (rpc = remote procedure call).
  /// O servidor recusa o pedido se quem chama não for administrador.
  Future<AdminStats> fetchStats() async {
    final data = await _client.rpc('admin_stats');
    return AdminStats.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
