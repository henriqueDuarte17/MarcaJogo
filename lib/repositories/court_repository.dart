import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/court.dart';

/// Acesso à tabela `courts`.
class CourtRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Court>> fetchCourts(String clubId) async {
    final data = await _client
        .from('courts')
        .select()
        .eq('club_id', clubId)
        .eq('is_active', true)
        .order('name');
    return data.map((json) => Court.fromJson(json)).toList();
  }

  /// Criar um novo campo (court)
  Future<void> createCourt({
    required String clubId,
    required String name,
    required String sport,
    required bool isCovered,
    required double pricePerHour,
    required String openTime,
    required String closeTime,
    required int slotMinutes,
    String? surface,
  }) async {
    await _client.from('courts').insert({
      'club_id': clubId,
      'name': name,
      'sport': sport,
      'is_covered': isCovered,
      'price_per_hour': pricePerHour,
      'open_time': openTime,
      'close_time': closeTime,
      'slot_minutes': slotMinutes,
      'surface': surface,
      'is_active': true,
    });
  }

  /// Eliminar um campo
  Future<void> deleteCourt(String id) async {
    await _client.from('courts').delete().eq('id', id);
  }
}
