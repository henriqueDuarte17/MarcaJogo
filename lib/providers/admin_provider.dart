import 'package:flutter/foundation.dart';

import '../models/admin_stats.dart';
import '../repositories/admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repo);

  final AdminRepository _repo;

  AdminStats? stats;
  bool isLoading = false;
  String? error;

  Future<void> loadStats() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      stats = await _repo.fetchStats();
    } catch (_) {
      error = 'Não foi possível carregar os indicadores.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
