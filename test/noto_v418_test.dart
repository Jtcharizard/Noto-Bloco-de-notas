import 'dart:convert';

import 'package:bloco_personalizavel/noto_audio.dart';
import 'package:bloco_personalizavel/noto_editor.dart';
import 'package:bloco_personalizavel/noto_evolution.dart';
import 'package:bloco_personalizavel/noto_evolution_page.dart';
import 'package:bloco_personalizavel/noto_habit.dart';
import 'package:bloco_personalizavel/noto_habits.dart';
import 'package:bloco_personalizavel/noto_join.dart';
import 'package:bloco_personalizavel/noto_library.dart';
import 'package:bloco_personalizavel/noto_mascot.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_pets.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_smart.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_vault.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _p = notoPhotoMarker;

Note _note(String id, String title, String body, [Map<String, dynamic>? editor]) => Note(
      id: id,
      title: title,
      body: body,
      createdAt: DateTime(2026, 1, int.parse(id)),
      updatedAt: DateTime(2026, 2),
      editor: editor ?? {},
    );

void _mock(String channel, Object? Function(MethodCall call) answer) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(channel), (call) async => answer(call));

Future<void> _settle(WidgetTester tester, [int frames = 20]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

void _phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(400, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _mock('noto/share', (_) => null);
  });

  group('juntar', () {
    test('leva estilos, fotos, tabelas, áudios e desenhos sem trocar nada', () {
      final a = _note('2', 'Compras', '\n\nleite $_p pão\n', {
        'styles': [
          {'start': 2, 'end': 7, 'key': 'bold', 'value': true},
        ],
        'photos': ['a.jpg'],
        'tables': [
          {'id': 't1', 'cells': []},
        ],
        'drawing': 'd1.png',
        'audios': [
          {'path': 'x.m4a', 'ms': 1000, 'name': ''},
        ],
      })
        ..tags = ['Casa'];
      final b = _note('1', 'Viagem', 'praia\n$_p', {
        'styles': [
          {'start': 0, 'end': 5, 'key': 'italic', 'value': true},
        ],
        'photos': ['b.jpg'],
        'tables': [
          {'id': 't1', 'cells': []},
        ],
        'drawing': 'd2.png',
      })
        ..tags = ['casa', 'Praia']
        ..color = 3;
      final out = joinNotes(
        JoinPlan(notes: [a, b], title: 'Tudo', headings: true, trashOriginals: true),
        id: '9',
        now: DateTime(2026, 3),
      );
      expect(out.body, '## Compras\nleite $_p pão\n\n## Viagem\npraia\n$_p\n$_p');
      String marked(String key) {
        final m = (out.editor['styles'] as List).firstWhere((m) => m['key'] == key) as Map;
        return out.body.substring(m['start'] as int, m['end'] as int);
      }

      expect(marked('bold'), 'leite');
      expect(marked('italic'), 'praia');
      // Um caminho para cada marcador, na mesma ordem.
      expect(out.editor['photos'], ['a.jpg', 'b.jpg', 'd2.png']);
      expect(out.editor['drawing'], 'd1.png');
      expect({for (final t in out.editor['tables'] as List) t['id']}, hasLength(2));
      expect(out.editor['audios'], hasLength(1));
      expect(out.tags, ['Casa', 'Praia']);
      expect(out.color, a.color);
      expect(out.createdAt, b.createdAt);
      // As originais continuam iguais.
      expect(a.editor['photos'], ['a.jpg']);
      expect(b.body, 'praia\n$_p');
    });

    test('juntar não conta como palavra escrita hoje', () async {
      final store = AppStore()..loaded = true;
      final words = _note('1', 'A', 'uma duas três');
      store.addFromExisting(words);
      await store.save();
      expect(store.activity, isEmpty);
      expect(store.petPoints, isEmpty);
      words.body = 'uma duas três quatro';
      await store.save();
      expect(store.petPointsOf(NotoSkin.all[store.skin]), 1);
    });

    testWidgets('a janela deixa mudar a ordem e o título', (tester) async {
      _phone(tester);
      JoinPlan? plan;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => plan =
                await askJoin(context, [_note('1', 'Um', 'a'), _note('2', 'Dois', 'b')]),
            child: const Text('ir'),
          ),
        ),
      ));
      await tester.tap(find.text('ir'));
      await _settle(tester);
      await tester.tap(find.byTooltip('Subir Dois'));
      await _settle(tester);
      expect(find.widgetWithText(TextField, 'Dois'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Juntar'));
      await _settle(tester);
      expect([for (final n in plan!.notes) n.title], ['Dois', 'Um']);
      expect(plan!.title, 'Dois');
      expect(tester.takeException(), isNull);
    });
  });

  group('dividir', () {
    test('primeira linha vira título e leva só as fotos do trecho', () {
      const text = 'antes $_p\n\n## Receita\nbolo $_p\nfim';
      final start = text.indexOf('##'), end = text.indexOf('\nfim');
      final slice = sliceNote(text, [
        {'start': text.indexOf('bolo'), 'end': text.indexOf('bolo') + 4, 'key': 'bold', 'value': true},
      ], ['1.jpg', '2.jpg'], start, end)!;
      expect(slice.title, 'Receita');
      expect(slice.body, 'bolo $_p');
      expect(slice.photos, ['2.jpg']);
      expect(slice.marks.single['start'], 0);
      expect(slice.marks.single['end'], 4);
      expect(sliceNote('a \n b', const [], const [], 1, 3), isNull);
    });

    test('título repetido ganha número', () {
      expect(freeTitle('Bolo', [_note('1', 'bolo', '')]), 'Bolo (2)');
      expect(freeTitle('Bolo', const []), 'Bolo');
    });

    testWidgets('no editor deixa a ligação no lugar', (tester) async {
      _phone(tester);
      final note = _note('1', 'Ideias', 'começo\nBolo\nfarinha\nfim');
      final store = AppStore()
        ..loaded = true
        ..mascotEnabled = false
        ..notes.add(note);
      await tester.pumpWidget(MaterialApp(home: EditorPage(store: store, note: note, isNew: false)));
      await _settle(tester);
      final field = tester
          .widgetList<TextField>(find.byType(TextField))
          .firstWhere((f) => f.controller!.text.contains('farinha'));
      field.controller!.selection = const TextSelection(baseOffset: 7, extentOffset: 19);
      await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
      await _settle(tester);
      await tester.scrollUntilVisible(find.text('Dividir nota'), 120, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Dividir nota'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await _settle(tester);
      expect(store.notes, hasLength(2));
      expect(store.notes.last.title, 'Bolo');
      expect(store.notes.last.body, 'farinha');
      expect(note.body, 'começo\n[[Bolo]]\nfim');
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 40);
    });
  });

  group('evolução', () {
    test('três evoluções nos pontos certos, em todos os pets', () {
      expect([0, 199, 200, 999, 1000, 2999, 3000, 99999].map(petStageFor), [0, 0, 1, 1, 2, 2, 3, 3]);
      for (final skin in NotoSkin.all) {
        expect(hasPetTop(skin.name), isTrue, reason: skin.name);
        final form = petFormOf(skin, 3);
        expect(form.top.dy, inInclusiveRange(-4, 34), reason: skin.name);
      }
    });

    test('escolher uma forma antiga e voltar', () async {
      final store = AppStore()..loaded = true;
      final skin = NotoSkin.all[0];
      store.addPetPoints(skin.name, 1200);
      expect(store.petStageOf(skin), 2);
      store.pickPetForm(skin, 1);
      expect(store.petStageOf(skin), 1);
      store.pickPetForm(skin, 2);
      store.addPetPoints(skin.name, 5000);
      expect(store.petStageOf(skin), 3);
      store.addPetPoints(skin.name, -99999);
      expect(store.petPointsOf(skin), 0);
      // Espera o que ficou salvando: não pode cair no teste seguinte.
      await store.save();
    });

    test('quem já escrevia não começa do zero', () async {
      SharedPreferences.setMockInitialValues({
        'activity': jsonEncode({'2026-01-01': 150, '2026-01-02': 90}),
      });
      final store = AppStore();
      await store.load();
      expect(store.petStageOf(NotoSkin.all[store.skin]), 1);
    });

    testWidgets('o pet avisa quando evolui e a tela mostra as formas', (tester) async {
      _phone(tester);
      Widget pet(int stage) =>
          MaterialApp(home: Center(child: NotoMascot(skin: NotoSkin.all[0], name: 'Fiapo', stage: stage)));
      await tester.pumpWidget(pet(0));
      await tester.pumpWidget(pet(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Evoluí!'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      final store = AppStore()
        ..loaded = true
        ..addPetPoints(NotoSkin.all[0].name, 300)
        ..addPetPoints(NotoSkin.all[5].name, 10);
      for (final scale in [1.0, 2.0]) {
        await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(400, 900), textScaler: TextScaler.linear(scale)),
            child: EvolutionPage(store: store, skin: NotoSkin.all[0]),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Faltam 700 pontos para Radiante.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('hábitos', () {
    test('sequência pula a folga e não quebra antes do dia acabar', () {
      final habit = Habit(id: '1', name: 'Ler', weekdays: {1, 2, 3, 4, 5});
      final monday = DateTime(2026, 12, 28);
      for (final d in [23, 24, 25]) {
        habit.toggle(DateTime(2026, 12, d));
      }
      expect(habit.streak(monday), 3);
      expect(habitsLeft([habit], monday), 1);
      habit.toggle(monday);
      expect(habit.streak(monday), 4);
      expect(habit.streak(DateTime(2026, 12, 30)), 0);
      final copy = Habit.tryParse(jsonDecode(jsonEncode(habit.toJson())))!;
      expect(copy.done, habit.done);
      expect(copy.weekdays, habit.weekdays);
      expect(Habit.tryParse({'id': 1}), isNull);
      expect(Habit(id: '2', name: 'Vazio').streak(monday), 0);
    });

    testWidgets('cria, marca e o pet ganha pontos', (tester) async {
      _phone(tester);
      final store = AppStore()
        ..loaded = true
        ..reduceMotion = true;
      await tester.pumpWidget(MaterialApp(home: HabitsPage(store: store)));
      await tester.tap(find.text('Novo hábito'));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'Beber água');
      await tester.pump();
      await tester.tap(find.text('Salvar'));
      await _settle(tester);
      await tester.tap(find.byTooltip('Marcar Beber água hoje'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(store.habits.single.isDone(DateTime.now()), isTrue);
      expect(store.petPointsOf(NotoSkin.current), habitPoints);
      await tester.tap(find.byTooltip('Desmarcar Beber água hoje'));
      expect(store.petPointsOf(NotoSkin.current), 0);
      await tester.tap(find.text('Beber água'));
      await _settle(tester);
      expect(find.text('Apagar'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('áudio', () {
    test('tempo legível', () {
      expect(audioTime(65000), '1:05');
      expect(audioTime(3723000), '1:02:03');
      expect(audioTimeSpoken(61000), '1 minuto e 1 segundo');
    });

    testWidgets('sem permissão explica o que fazer', (tester) async {
      _mock('plugins.flutter.io/path_provider', (_) => '/tmp/noto-teste');
      _mock('noto/audio', (call) => call.method == 'record' ? 'denied' : null);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(onPressed: () => recordAudio(context), child: const Text('ir')),
        ),
      ));
      await tester.tap(find.text('ir'));
      await _settle(tester);
      expect(find.textContaining('Sem o microfone'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await _settle(tester);
    });

    testWidgets('grava, toca e guarda na nota', (tester) async {
      _phone(tester);
      final calls = <String>[];
      _mock('plugins.flutter.io/path_provider', (_) => '/tmp/noto-teste');
      _mock('noto/audio', (call) {
        calls.add(call.method);
        return switch (call.method) { 'record' => 'ok', 'level' => 9000, 'stop' => 4200, 'position' => 100, _ => null };
      });
      final note = _note('1', 'Aula', '');
      final store = AppStore()
        ..loaded = true
        ..mascotEnabled = false
        ..notes.add(note);
      await tester.pumpWidget(MaterialApp(home: EditorPage(store: store, note: note, isNew: false)));
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
      await _settle(tester);
      await tester.scrollUntilVisible(find.text('Gravar áudio'), 120, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Gravar áudio'));
      await _settle(tester);
      expect(calls, contains('record'));
      await tester.tap(find.text('Pronto'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
      await _settle(tester);
      expect(NoteAudio.listFrom(note.editor['audios']).single.ms, 4200);
      expect(find.byType(AudioCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await _settle(tester, 40);
    });
  });

  test('backup leva hábitos, evolução e deixa a digital de fora', () async {
    final store = AppStore()
      ..loaded = true
      ..vaultBiometric = true
      ..habits.add(Habit(id: '1', name: 'Ler'))
      ..addPetPoints('Café', 40);
    final settings = (await buildBackupData(store))['settings'] as Map;
    expect(settings['habits'], hasLength(1));
    expect(settings['petPoints'], {'Café': 40});
    expect(settings.keys.where((k) => '$k'.toLowerCase().contains('biometric')), isEmpty);
    final other = AppStore()
      ..readHabits(jsonDecode(jsonEncode(settings['habits'])))
      ..readHabits(settings['habits']);
    expect(other.habits, hasLength(1));
  });

  testWidgets('cofre com a digital: abre, e cai na senha quando falha', (tester) async {
    var answer = 'ok';
    _mock('noto/biometric', (call) => call.method == 'ask' ? answer : true);
    final store = AppStore()
      ..loaded = true
      ..vaultPinHash = 'x'
      ..vaultBiometric = true;
    bool? opened;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => opened = await unlockVault(context, store),
            child: const Text('ir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('ir'));
    await _settle(tester);
    expect(opened, isTrue);
    answer = 'pin';
    opened = null;
    await tester.tap(find.text('ir'));
    await _settle(tester);
    expect(opened, isNull);
    expect(find.text('Digite a senha do cofre.'), findsOneWidget);
  });

  test('foto de uma nota junta não some do aparelho com a outra', () {
    final a = _note('1', 'A', _p, {'photos': ['f.jpg']}), b = _note('2', 'B', _p, {'photos': ['f.jpg']});
    final store = AppStore()..notes.addAll([a, b]);
    expect(store.fileInUse('f.jpg', except: a), isTrue);
    store.notes.remove(b);
    expect(store.fileInUse('f.jpg', except: a), isFalse);
    expect(dayKey(DateTime(2026, 1, 2)), '2026-01-02');
  });
}
