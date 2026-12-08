import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../repositories/booking_repository.dart';

class ManagerBookingsProvider extends ChangeNotifier {
  ManagerBookingsProvider(this._repo);

  final BookingRepository _repo;

  List<Booking> bookings = [];
  bool isLoading = false;
  String? error;

  Future<void> loadBookingsForDate(String managerId, DateTime date) async {
    isLoading = true;
    error = null;
    notifyListeners();
    
    try {
      bookings = await _repo.fetchManagerBookingsByDate(managerId, date);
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
      final bookingIndex = bookings.indexWhere((b) => b.id == bookingId);
      if (bookingIndex != -1) {
        final oldBooking = bookings[bookingIndex];
        
        final updatedBooking = Booking(
          id: oldBooking.id,
          courtId: oldBooking.courtId,
          playerId: oldBooking.playerId,
          startTime: oldBooking.startTime,
          endTime: oldBooking.endTime,
          price: oldBooking.price,
          status: 'cancelada',
          createdAt: oldBooking.createdAt,
          clubName: oldBooking.clubName,
          courtName: oldBooking.courtName,
        );
        
        bookings[bookingIndex] = updatedBooking;
        notifyListeners();
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
