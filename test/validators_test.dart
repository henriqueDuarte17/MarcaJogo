// TESTES UNITÁRIOS (RC11) - validação dos formulários (RC9)
// Um teste unitário chama uma função e verifica se o resultado é o esperado.
// Nos Validators: null = campo válido; texto = mensagem de erro.

import 'package:flutter_test/flutter_test.dart';

import 'package:my_flutter_app/core/validators.dart';

void main() {
  // group junta testes relacionados (aparecem agrupados no resultado)
  group('Validators.notEmpty', () {
    test('dá erro com texto vazio ou só com espaços', () {
      expect(Validators.notEmpty(null), isNotNull);
      expect(Validators.notEmpty(''), isNotNull);
      expect(Validators.notEmpty('   '), isNotNull);
    });

    test('usa o nome do campo na mensagem e aceita texto preenchido', () {
      expect(Validators.notEmpty('', field: 'Cidade'), 'Cidade é obrigatório');
      expect(Validators.notEmpty('Lisboa'), isNull);
    });
  });

  group('Validators.email', () {
    test('aceita um email válido', () {
      expect(Validators.email('jogador@marcajogo.pt'), isNull);
    });

    test('recusa emails mal formatados', () {
      expect(Validators.email('abc'), 'Email inválido');
      expect(Validators.email('abc@'), 'Email inválido');
      expect(Validators.email('abc@dominio'), 'Email inválido');
    });

    test('recusa email vazio', () {
      expect(Validators.email(''), isNotNull);
    });
  });

  group('Validators.password e confirmPassword', () {
    test('password vazia dá erro', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('segredo'), isNull);
    });

    test('a confirmação tem de ser igual à password', () {
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
      expect(Validators.confirmPassword('abc124', 'abc123'), 'As passwords não coincidem');
    });
  });
}
