import 'package:bloco_personalizavel/noto_settings.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:bloco_personalizavel/noto_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Todos os assuntos dos Ajustes numa página só, para medir de uma vez.
Widget _settings(AppStore store, {double scale = 1}) => MaterialApp(
      theme: notoTheme(store, Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: Builder(
        builder: (context) {
          final page =
              SettingsPage(store: store, sortOrder: 0, onSortPicked: (_) {});
          return SettingsGroupPage(
            store: store,
            group: SettingsGroup('Todos', '', Icons.tune, (context) => [
              for (final group in page.groups) ...group.items(context),
            ]),
          );
        },
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('itens dos Ajustes têm a mesma margem em todos os temas',
      (tester) async {
    tester.view.physicalSize = const Size(400, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()
        ..loaded = true
        ..skin = i;
      await tester.pumpWidget(_settings(store));
      await tester.pump(const Duration(milliseconds: 300));
      final name = NotoSkin.all[i].name;
      expect(tester.takeException(), isNull, reason: name);
      final tiles = find.byType(NotoListTile);
      expect(tiles, findsAtLeastNWidgets(35), reason: name);
      for (final tile in tiles.evaluate()) {
        final self = find.byElementPredicate((e) => e == tile);
        // Mesma largura, e ícone sempre a 14 da borda do cartão.
        expect(tester.getRect(self).left, 16, reason: name);
        expect(tester.getRect(self).right, 384, reason: name);
        final icon = find.descendant(of: self, matching: find.byType(NotoIconBox));
        expect(tester.getRect(icon.first).left, 30, reason: name);
        expect(tester.getSize(self).height, greaterThanOrEqualTo(62));
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Ajustes cabem em tela estreita com letra grande',
      (tester) async {
    tester.view.physicalSize = const Size(320, 14000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()
        ..loaded = true
        ..skin = i;
      await tester.pumpWidget(_settings(store, scale: 1.5));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: NotoSkin.all[i].name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a linha inteira do interruptor liga e desliga', (tester) async {
    var value = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => Column(
              children: [
                NotoSwitchTile(
                  title: const Text('Opção'),
                  value: value,
                  onChanged: (next) => setState(() => value = next),
                ),
                const NotoSwitchTile(
                  title: Text('Parada'),
                  value: false,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Opção'));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(value, isFalse);
    await tester.tap(find.text('Parada'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
