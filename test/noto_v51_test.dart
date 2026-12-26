import 'package:bloco_personalizavel/noto_settings.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('opção aposentada volta ao padrão e as outras ficam', () async {
    SharedPreferences.setMockInitialValues({
      'pureBlack': true,
      'cardStyle': 2,
      'plusAction': 2,
      'askNoteFont': true,
      'editorLineHeight': 2.0,
      'previewLines': 6,
      'userName': 'Bia',
    });
    final store = AppStore();
    await store.load();
    expect(store.pureBlack, isFalse);
    expect(store.cardStyle, 0);
    expect(store.plusAction, 0);
    expect(store.askNoteFont, isFalse);
    expect(store.editorLineHeight, 1.6);
    expect(store.previewLines, 6);
    expect(store.userName, 'Bia');
  });

  testWidgets('ajustes enxutos: opções juntas valem para as duas de antes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view
      ..physicalSize = const Size(400, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore()..loaded = true;
    await tester.pumpWidget(MaterialApp(
      theme: notoTheme(store, Brightness.light),
      home: SettingsPage(store: store),
    ));
    expect(SettingsPage(store: store).groups, hasLength(5));

    Future<void> open(String group) async {
      await tester.tap(find.text(group));
      await tester.pumpAndSettle();
    }

    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await open('Aparência');
    await tap('Animações do tema');
    expect([store.themeTransitions, store.openingAnimation], [false, false]);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await open('Tela inicial');
    await tap('Deslizar os cartões');
    expect([store.swipeRight, store.swipeLeft], [4, 4]);
    await tap('Deslizar os cartões');
    expect([store.swipeRight, store.swipeLeft], [0, 1]);
    await tap('Visualização das notas');
    await tap('Lista');
    expect(store.layoutMode, 1);
    await tap('Visualização das notas');
    await tap('Grade com 3 colunas');
    expect([store.layoutMode, store.gridColumns], [0, 3]);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await open('Escrita e leitura');
    await tap('Efeitos ao escrever');
    expect([store.livingBackground, store.writingFx], [false, false]);
    await tap('Leitura facilitada');
    expect([store.readingFont, store.roomyText], [true, true]);
    expect(tester.takeException(), isNull);
  });
}
