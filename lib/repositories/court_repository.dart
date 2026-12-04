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
}
