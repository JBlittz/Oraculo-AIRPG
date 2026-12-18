import 'package:airpg/app/theme.dart';
import 'package:airpg/presentation/chat/roll_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('descreve teste, ataque e habilidade', () {
    final t = RollCard.describe('TESTE|Percepção|15');
    expect(t.title, 'Teste de Percepção');
    expect(t.detail, 'd20 · CD 15');
    expect(RollCard.describe('ATAQUE|Lobo').detail, 'Lobo');
    expect(RollCard.describe('HABILIDADE|Bola de fogo|Lobo').title,
        'Bola de fogo');
  });

  testWidgets('Rolar troca o número e só então executa a rolagem',
      (tester) async {
    var rolled = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: RollCard(
            operation: 'TESTE|Percepção|15',
            onRoll: () async => rolled++,
          ),
        ),
      ),
    );
    expect(find.text('Rolar'), findsOneWidget);

    await tester.tap(find.text('Rolar'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rolando…'), findsOneWidget);
    expect(rolled, 0);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(rolled, 1);
  });
}
