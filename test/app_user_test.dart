// TESTES UNITÁRIOS (RC11) - modelo AppUser (perfis de utilizador, RC2)

import 'package:flutter_test/flutter_test.dart';

import 'package:my_flutter_app/models/app_user.dart';

void main() {
  group('AppUser.fromJson', () {
    test('lê um perfil completo da tabela profiles', () {
      final user = AppUser.fromJson({
        'id': 'u1',
        'name': 'Vitor',
        'email': 'vitor@teste.pt',
        'role': 'manager',
        'is_blocked': true,
        'avatar_url': 'https://exemplo/foto.png',
      });

      expect(user.name, 'Vitor');
      expect(user.role, UserRole.manager);
      expect(user.role.label, 'Gestor de clube');
      expect(user.isBlocked, isTrue);
      expect(user.avatarUrl, isNotNull);
    });

    test('usa valores por defeito quando faltam dados ou o role é desconhecido', () {
      final user = AppUser.fromJson({'id': 'u2', 'role': 'qualquer_coisa'});

      expect(user.name, 'Sem Nome');
      expect(user.role, UserRole.player); // role inválido -> jogador
      expect(user.isBlocked, isFalse);
      expect(user.avatarUrl, isNull);
    });
  });

  test('copyWith muda só os campos indicados', () {
    const user = AppUser(
      id: 'u3',
      name: 'Ana',
      email: 'ana@teste.pt',
      role: UserRole.player,
      isBlocked: false,
    );

    final blocked = user.copyWith(isBlocked: true);

    expect(blocked.isBlocked, isTrue);
    expect(blocked.role, UserRole.player); // não mudou
    expect(blocked.name, 'Ana'); // não mudou
    expect(user.isBlocked, isFalse); // o original fica igual
  });
}
