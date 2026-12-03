import 'package:flutter/foundation.dart';

import '../models/club.dart';
import '../repositories/club_repository.dart';

class ClubsProvider extends ChangeNotifier {
  ClubsProvider(this._repo);

  final ClubRepository _repo;

  List<Club> clubs = []; // clubes aprovados (jogador)
  List<Club> myClubs = []; // clubes do gestor autenticado
  bool isLoading = false;
  String? error;

  bool get hasClubs => clubs.isNotEmpty;

  Future<void> loadApproved() async {
    await _load(() async => clubs = await _repo.fetchApprovedClubs());
  }

  Future<void> loadMine(String managerId) async {
    await _load(() async => myClubs = await _repo.fetchMyClubs(managerId));
  }

  Future<void> _load(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      error = 'Não foi possível carregar os dados. Verifica a ligação.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
