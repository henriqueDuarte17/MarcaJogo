import 'package:flutter/foundation.dart';

import '../models/club.dart';
import '../models/court.dart';
import '../repositories/club_repository.dart';
import '../repositories/court_repository.dart';

/// Estado de UM ecrã (o detalhe de um clube). É criado quando se abre o ecrã
/// e descartado quando se sai, por isso não fica com dados de outro clube.
class ClubDetailProvider extends ChangeNotifier {
  ClubDetailProvider(this._clubs, this._courts, this.clubId);

  final ClubRepository _clubs;
  final CourtRepository _courts;
  final String clubId;

  Club? club;
  List<Court> courts = [];
  bool isLoading = true;
  String? error;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      club = await _clubs.fetchClub(clubId);
      courts = await _courts.fetchCourts(clubId);
    } catch (_) {
      error = 'Não foi possível carregar o clube.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteClub() async {
    await _clubs.deleteClub(clubId);
  }

  Future<void> deleteCourt(String courtId) async {
    await _courts.deleteCourt(courtId);
    // Removemos da lista local para atualizar a interface imediatamente sem precisar de ir à base de dados de novo
    courts.removeWhere((c) => c.id == courtId);
    notifyListeners();
  }
}
