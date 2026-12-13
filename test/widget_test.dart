// TESTES DE WIDGET
// Um teste de widget desenha um widget num ecrã "virtual" (sem emulador)
// e verifica o que aparece e o que acontece quando se toca.
// Correr com: flutter test

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_flutter_app/models/club.dart';
import 'package:my_flutter_app/widgets/club_card.dart';
import 'package:my_flutter_app/widgets/state_views.dart';

/// Os widgets precisam de um MaterialApp à volta (tema, textos, etc.).
/// Esta função evita repetir isso em todos os testes.
Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('ErrorView mostra a mensagem e chama onRetry ao tocar no botão',
      (WidgetTester tester) async {
    var retried = false; // passa a true quando o botão é tocado

    await tester.pumpWidget(wrap(
      ErrorView(message: 'Sem ligação', onRetry: () => retried = true),
    ));

    // A mensagem e o botão aparecem no ecrã
    expect(find.text('Sem ligação'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);

    // Tocar no botão chama a função onRetry
    await tester.tap(find.text('Tentar de novo'));
    await tester.pump(); // desenha o próximo frame
    expect(retried, isTrue);
  });

  testWidgets('EmptyView mostra o ícone e a mensagem', (WidgetTester tester) async {
    await tester.pumpWidget(wrap(
      const EmptyView(icon: Icons.search_off, message: 'Sem resultados'),
    ));

    expect(find.text('Sem resultados'), findsOneWidget);
    expect(find.byIcon(Icons.search_off), findsOneWidget);
  });

  testWidgets('ClubCard mostra nome, cidade, desportos e preço e responde ao toque',
      (WidgetTester tester) async {
    var tapped = false;

    // Clube criado a partir de JSON igual ao que vem do Supabase
    final club = Club.fromJson({
      'id': '1',
      'name': 'Clube Teste',
      'city': 'Lisboa',
      'address': 'Rua A',
      'is_approved': true,
      'courts': [
        {'sport': 'padel', 'price_per_hour': 20, 'is_active': true},
        {'sport': 'tenis', 'price_per_hour': 15, 'is_active': true},
      ],
    });

    await tester.pumpWidget(wrap(ClubCard(club: club, onTap: () => tapped = true)));

    expect(find.text('Clube Teste'), findsOneWidget);
    expect(find.text('Lisboa'), findsOneWidget);
    expect(find.text('Padel'), findsOneWidget);
    expect(find.text('Ténis'), findsOneWidget);
    expect(find.text('desde 15 €/h'), findsOneWidget); // preço mais baixo

    await tester.tap(find.byType(ClubCard));
    expect(tapped, isTrue);
  });
}
