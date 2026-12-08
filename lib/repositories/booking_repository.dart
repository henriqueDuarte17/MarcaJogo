import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking.dart';

class BookingRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Retorna os horários já reservados num dado campo (visão pública de ocupação).
  /// [date] para filtrar as reservas que ocorrem nesse dia.
  Future<List<BookedSlot>> fetchBookedSlots(String courtId, DateTime date) async {
    // Definir início e fim do dia em formato ISO para o Supabase (UTC ou local dependendo da BD)
    final startOfDay = DateTime(date.year, date.month, date.day).toIso8601String();
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();

    final data = await _client
        .from('booked_slots')
        .select()
        .eq('court_id', courtId)
        .gte('start_time', startOfDay)
        .lte('start_time', endOfDay);

    return data.map((json) => BookedSlot.fromJson(json)).toList();
  }

  /// Cria uma reserva na tabela `bookings`.
  Future<void> createBooking({
    required String courtId,
    required String playerId,
    required DateTime startTime,
    required DateTime endTime,
    required double price,
  }) async {
    await _client.from('bookings').insert({
      'court_id': courtId,
      'player_id': playerId,
      'start_time': startTime.toUtc().toIso8601String(),
      'end_time': endTime.toUtc().toIso8601String(),
      'price': price,
      'status': 'confirmada',
    });
  }

  /// Histórico e próximas reservas do jogador.
  Future<List<Booking>> fetchMyBookings(String playerId) async {
    final data = await _client
        .from('bookings')
        .select('*, courts(name, clubs(name))')
        .eq('player_id', playerId)
        .order('start_time', ascending: true);

    return data.map((json) => Booking.fromJson(json)).toList();
  }

  /// Obter reservas dos clubes geridos pelo manager_id para um dia em específico.
  Future<List<Booking>> fetchManagerBookingsByDate(String managerId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day).toIso8601String();
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).toIso8601String();

    final data = await _client
        .from('bookings')
        // Junta bookings -> courts -> clubs e filtra pelo manager_id lá na ponta
        .select('*, courts!inner(name, club_id, clubs!inner(name, manager_id))')
        .eq('courts.clubs.manager_id', managerId)
        .gte('start_time', startOfDay)
        .lte('start_time', endOfDay)
        .order('start_time', ascending: true);

    return data.map((json) => Booking.fromJson(json)).toList();
  }

  /// Cancelar reserva
  Future<void> cancelBooking(String bookingId) async {
    await _client
        .from('bookings')
        .update({'status': 'cancelada'})
        .eq('id', bookingId);
  }
}
