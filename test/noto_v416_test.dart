import 'package:bloco_personalizavel/noto_editor.dart';
import 'package:bloco_personalizavel/noto_features.dart';
import 'package:bloco_personalizavel/noto_mascot.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_pet_names.dart';
import 'package:bloco_personalizavel/noto_settings.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_smart.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

NotoSkin _skin(String name) => NotoSkin.all.firstWhere((s) => s.name == name);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('nomes dos pets', () {
    test('todo pet tem um nome só dele, e a capivara é o Robisnelson', () {
      expect(petNicknames.keys.toSet(), {for (final s in NotoSkin.all) s.name});
      expect(petNicknames.values.toSet().length, petNicknames.length);
      expect(petNicknames.values.every((n) => n.length <= petNameLimit), isTrue);
      expect(petNicknames['Café'], 'Robisnelson');
    });

    test('trocar guarda e apagar volta ao de batismo', () async {
      final store = AppStore()..loaded = true;
      store.renamePet(_skin('Café'), '  Bigode ');
      expect(store.petNameOf(_skin('Café')), 'Bigode');
      await store.save();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('petNames'), contains('Bigode'));
      store.renamePet(_skin('Café'), '');
      expect(store.petNameOf(_skin('Café')), 'Robisnelson');
      expect(store.petNames, isEmpty);
    });

    testWidgets('tocar no pet mostra o nome por um instante', (tester) async {
      var held = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: NotoMascot(
              skin: _skin('Café'),
              name: 'Robisnelson',
              onRename: () => held++,
            ),
          ),
        ),
      ));
      expect(find.text('Robisnelson'), findsNothing);
      await tester.tap(find.byType(NotoMascot));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Robisnelson'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Robisnelson'), findsNothing);
      await tester.longPress(find.byType(NotoMascot));
      expect(held, 1);
      await tester.pumpWidget(const SizedBox());
    });
  });

  test('lembrete repetido não troca o dia quando a hora já passou', () {
    // Sexta, 25/12/2026, 10h.
    final now = DateTime(2026, 12, 25, 10);
    final at = DateTime(2026, 12, 25, 9);
    expect(firstReminder(at, 0, now), at);
    expect(firstReminder(at, 1, now), DateTime(2026, 12, 26, 9));
    expect(firstReminder(at, 2, now), DateTime(2026, 12, 28, 9));
    expect(firstReminder(at, 3, now), DateTime(2027, 1, 1, 9));
    expect(firstReminder(at, 4, now), DateTime(2027, 1, 25, 9));
    final later = DateTime(2026, 12, 25, 18);
    expect(firstReminder(later, 3, now), later);
    // Dia 31: fevereiro não tem, então espera março.
    expect(
      firstReminder(DateTime(2027, 1, 31, 9), 4, DateTime(2027, 1, 31, 10)),
      DateTime(2027, 3, 31, 9),
    );
  });

  testWidgets('Ajustes: a busca acha o item e cada assunto abre', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore()..loaded = true;
    await tester.pumpWidget(MaterialApp(
      theme: notoTheme(store, Brightness.light),
      home: SettingsPage(store: store),
    ));
    final field = find.byType(TextField);
    await tester.enterText(field, 'vibracao');
    await tester.pump();
    expect(find.text('Vibração ao tocar'), findsOneWidget);
    await tester.tap(find.text('Vibração ao tocar'));
    await tester.pump();
    expect(store.haptics, isFalse);
    await tester.enterText(field, 'zzzz');
    await tester.pump();
    expect(find.text('Nada com esse nome'), findsOneWidget);
    await tester.enterText(field, '');
    await tester.pumpAndSettle();
    for (final group in SettingsPage(store: store).groups) {
      await tester.tap(find.text(group.title));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsGroupPage), findsOneWidget, reason: group.title);
      expect(tester.takeException(), isNull, reason: group.title);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('restaurar uma versão traz as fotos e dá para desfazer',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore()..loaded = true;
    final note = Note(
      id: 'a',
      title: 'Viagem',
      body: 'texto novo',
      updatedAt: DateTime.now(),
    );
    store.notes.add(note);
    store.histories['a'] = [
      NoteRevision(
        title: 'Viagem antiga',
        body: 'antes $notoPhotoMarker depois',
        savedAt: DateTime.now(),
        editor: const {'photos': ['/tmp/foto-que-nao-existe.jpg'], 'align': 0},
      ),
    ];
    await tester.pumpWidget(MaterialApp(
      theme: notoTheme(store, Brightness.light),
      home: EditorPage(store: store, note: note, isNew: false),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.ensureVisible(find.text('Versões antigas'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Versões antigas'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byTooltip('Restaurar esta versão'));
    for (var i = 0; i < 12; i++) {
      // Gravar passa pelo mundo real: dá tempo de verdade para terminar.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Viagem antiga'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
    expect(note.body, contains('antes'));
    expect(note.editor['photos'], ['/tmp/foto-que-nao-existe.jpg']);
    // Espera o aviso sair de cima da barra.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byTooltip('Desfazer'));
    await tester.pump(const Duration(seconds: 2));
    expect(note.body, 'texto novo');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
