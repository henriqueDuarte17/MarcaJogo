import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../repositories/booking_repository.dart';

class PlayerBookingsProvider extends ChangeNotifier {
  PlayerBookingsProvider(this._repo);

  final BookingRepository _repo;

  List<Booking> upcomingBookings = [];
  List<Booking> pastBookings = [];
  bool isLoading = false;
  String? error;

  Future<void> loadMyBookings(String playerId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final allBookings = await _repo.fetchMyBookings(playerId);
      final now = DateTime.now();

      upcomingBookings = allBookings.where((b) => b.startTime.isAfter(now) && b.status != 'cancelada').toList();
      pastBookings = allBookings.where((b) => b.startTime.isBefore(now) || b.status == 'cancelada').toList();

      // Ordenar histórico do mais recente para o mais antigo
      pastBookings.sort((a, b) => b.startTime.compareTo(a.startTime));

    } catch (_) {
      error = 'Não foi possível carregar as reservas.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelBooking(String bookingId) async {
    try {
      await _repo.cancelBooking(bookingId);

      // Atualizar localmente
      final bookingIndex = upcomingBookings.indexWhere((b) => b.id == bookingId);
      if (bookingIndex != -1) {
        final canceledBooking = upcomingBookings.removeAt(bookingIndex);

        // Cópia para forçar alteração e notificar interface corretamente
        final updatedBooking = Booking(
          id: canceledBooking.id,
          courtId: canceledBooking.courtId,
          playerId: canceledBooking.playerId,
          startTime: canceledBooking.startTime,
          endTime: canceledBooking.endTime,
          price: canceledBooking.price,
          status: 'cancelada',
          createdAt: canceledBooking.createdAt,
          clubName: canceledBooking.clubName,
          courtName: canceledBooking.courtName,
        );

        pastBookings.insert(0, updatedBooking);
        notifyListeners();
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
