import 'package:flutter/foundation.dart';

import '../models/admin_stats.dart';
import '../models/app_user.dart';
import '../repositories/admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repo);

  final AdminRepository _repo;

  AdminStats? stats;
  List<AppUser> users = [];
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

  Future<void> loadUsers() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      users = await _repo.fetchUsers();
    } catch (e) {
      debugPrint('Erro admin_provider loadUsers(): $e');
      error = 'Não foi possível carregar os utilizadores.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleBlock(String userId, bool block) async {
    try {
      await _repo.toggleUserBlock(userId, block);
      // Atualiza a lista local em vez de fazer refetch
      final index = users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        final u = users[index];
        users[index] = AppUser(
          id: u.id,
          name: u.name,
          email: u.email,
          role: u.role,
          isBlocked: block,
          avatarUrl: u.avatarUrl,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erro ao bloquear utilizador: $e');
      rethrow;
    }
  }
}
