import 'package:bloco_personalizavel/noto_rich_editor.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('período do dia', () {
    expect(dayPeriod(DateTime(2026, 12, 10, 5)), 0);
    expect(dayPeriod(DateTime(2026, 12, 10, 11, 59)), 0);
    expect(dayPeriod(DateTime(2026, 12, 10, 12)), 1);
    expect(dayPeriod(DateTime(2026, 12, 10, 17, 59)), 1);
    expect(dayPeriod(DateTime(2026, 12, 10, 18)), 2);
    expect(dayPeriod(DateTime(2026, 12, 10, 3)), 2);
  });

  test('temas por horário: vale a skin do período atual', () {
    final store = AppStore();
    store.chosenSkin = 4;
    expect(store.skin, 4);
    store.scheduledSkins = [1, 2, 3];
    store.skinSchedule = true;
    expect(store.skin, store.scheduledSkins[dayPeriod(DateTime.now())]);
    // Escolher uma skin com o horário ligado troca só a do período atual.
    store.skin = 9;
    expect(store.scheduledSkins[dayPeriod(DateTime.now())], 9);
    expect(store.chosenSkin, 4);
    store.skinSchedule = false;
    expect(store.skin, 4);
  });

  test('temas reprovados saíram e os novos entraram', () {
    final names = NotoSkin.all.map((s) => s.name).toSet();
    for (final gone in ['Quadrinhos', 'Cereja', 'Abóbora', 'Uva', 'Vinho']) {
      expect(names.contains(gone), isFalse, reason: gone);
    }
    for (final added in ['Espaço', 'Cidade', 'Chuva', 'Outono', 'Balões']) {
      expect(names.contains(added), isTrue, reason: added);
    }
    expect(NotoSkin.all.length, 150);
  });

  testWidgets('"---" sozinho na linha vira separador de verdade', (tester) async {
    final controller = NotoRichController(text: 'a\n---\nb --- c')
      ..dividerWidth = 300;
    late TextSpan span;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            span = controller.buildTextSpan(
              context: context,
              style: const TextStyle(fontSize: 16),
              withComposing: false,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    final lines = span.children!
        .cast<TextSpan>()
        .where((s) => s.style?.decoration == TextDecoration.lineThrough)
        .toList();
    expect(lines.length, 1);
    expect(lines.single.text, '---');
    expect(lines.single.style!.letterSpacing, greaterThan(50));
    expect(controller.text, 'a\n---\nb --- c');
  });
}
