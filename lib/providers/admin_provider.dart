import 'package:flutter/foundation.dart';

import '../models/admin_stats.dart';
import '../models/app_user.dart';
import '../models/club.dart';
import '../repositories/admin_repository.dart';
import '../repositories/club_repository.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repo, this._clubRepo);

  final AdminRepository _repo;
  final ClubRepository _clubRepo;

  AdminStats? stats;
  List<AppUser> users = [];
  bool isLoading = false;
  String? error;

  // estado da tab dos clubes (separado do dos utilizadores)
  List<Club> clubs = [];
  bool clubsLoading = false;
  String? clubsError;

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
      // atualiza a lista local sem ir outra vez à bd
      _replaceUser(userId, (u) => u.copyWith(isBlocked: block));
    } catch (e) {
      debugPrint('Erro ao bloquear utilizador: $e');
      rethrow; // o ecrã apanha o erro e mostra a mensagem
    }
  }

  // muda o perfil do utilizador (jogador <-> gestor)
  Future<void> changeRole(String userId, UserRole role) async {
    try {
      await _repo.changeUserRole(userId, role);
      _replaceUser(userId, (u) => u.copyWith(role: role));
    } catch (e) {
      debugPrint('Erro ao alterar perfil: $e');
      rethrow;
    }
  }

  // troca o utilizador na lista pela versão alterada
  void _replaceUser(String userId, AppUser Function(AppUser) change) {
    final index = users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      users[index] = change(users[index]);
      notifyListeners();
    }
  }

  // carrega todos os clubes (aprovados e pendentes)
  Future<void> loadClubs() async {
    clubsLoading = true;
    clubsError = null;
    notifyListeners();
    try {
      clubs = await _clubRepo.fetchAllClubs();
    } catch (e) {
      debugPrint('Erro admin_provider loadClubs(): $e');
      clubsError = 'Não foi possível carregar os clubes. Verifica a ligação.';
    } finally {
      clubsLoading = false;
      notifyListeners();
    }
  }

  // aprova ou suspende o clube e recarrega a lista
  Future<void> setClubApproved(String clubId, bool approved) async {
    await _clubRepo.setApproved(clubId, approved);
    await loadClubs();
  }
}
