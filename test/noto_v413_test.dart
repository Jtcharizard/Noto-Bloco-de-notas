import 'dart:convert';
import 'dart:io';

import 'package:bloco_personalizavel/noto_home.dart';
import 'package:bloco_personalizavel/noto_library.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_opening.dart';
import 'package:bloco_personalizavel/noto_settings.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:bloco_personalizavel/noto_transitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _screen = Size(400, 860);

/// Quanto da tela a forma já cobre, em amostras de 12 em 12.
double _cover(NotoReveal reveal, double t) {
  final path = reveal.shape(_screen, t);
  var inside = 0, total = 0;
  for (var x = 6.0; x < _screen.width; x += 12) {
    for (var y = 6.0; y < _screen.height; y += 12) {
      total++;
      if (path.contains(Offset(x, y))) inside++;
    }
  }
  return inside / total;
}

void _mockChannels() {
  for (final name in ['home_widget', 'home_widget/updates', 'plugins.flutter.io/quick_actions_android', 'plugins.flutter.io/quick_actions', 'noto/share', 'dexterous.com/flutter/local_notifications']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(name), (_) async => null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _mockChannels();
  });
  tearDown(() => NotoAppearance.readingFamily = null);

  test('todo tema tem uma transição só dele', () {
    final names = {for (final s in NotoSkin.all) s.name};
    expect(notoReveals.keys.toSet(), names.difference({'Neutra'}));
    expect({for (final r in notoReveals.values) r.shape}, hasLength(149));
  });

  test('a transição começa vazia, só cresce e fecha a tela', () {
    for (final entry in notoReveals.entries) {
      final name = entry.key;
      expect(_cover(entry.value, .0), lessThan(.02), reason: name);
      expect(_cover(entry.value, .06), lessThan(.35), reason: name);
      expect(_cover(entry.value, .97), greaterThan(.97), reason: name);
      expect(_cover(entry.value, 1), greaterThan(.995), reason: name);
      var last = 0.0;
      for (var i = 1; i <= 20; i++) {
        final now = _cover(entry.value, i / 20);
        // A Praia recua um pouco de propósito; o Neon e a lua podem oscilar.
        expect(now, greaterThan(last - .06), reason: '$name em ${i / 20}');
        last = now;
      }
    }
  });

  Widget app(AppStore store, Widget home) => MaterialApp(
        theme: notoTheme(store, Brightness.light),
        home: home,
      );

  testWidgets('abre e fecha uma tela com a transição de cada tema',
      (tester) async {
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()..skin = i;
      await tester.pumpWidget(app(store, Scaffold(key: ValueKey(i))));
      await tester.pump(const Duration(milliseconds: 300));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const Text('segunda')),
      );
      await tester.pump();
      for (var f = 0; f < 6; f++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(tester.takeException(), isNull, reason: NotoSkin.all[i].name);
      await tester.pumpAndSettle();
      expect(find.text('segunda').hitTestable(), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.text('segunda'), findsNothing);
    }
  });

  testWidgets('menos movimento troca de tela na hora e pula a abertura',
      (tester) async {
    final store = AppStore()..reduceMotion = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: notoTheme(store, Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: NotoOpening(store: store, child: const Text('início')),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Abrindo o Noto')), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (_) => const Text('segunda')),
        );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('segunda').hitTestable(), findsOneWidget);
    expect(find.byType(NotoRevealTransition), findsNothing);
  });

  testWidgets('abertura toca em todos os temas, pula no toque e some',
      (tester) async {
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()..skin = i;
      await tester.pumpWidget(
        app(
          store,
          NotoOpening(
            key: ValueKey(i),
            store: store,
            child: const Center(child: Text('início')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('início').hitTestable(), findsNothing);
      await tester.tapAt(const Offset(200, 200));
      for (var f = 0; f < 5; f++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull, reason: NotoSkin.all[i].name);
      await tester.pumpAndSettle();
      expect(find.text('início').hitTestable(), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('acessibilidade toda ligada cabe nos Ajustes de cada tema',
      (tester) async {
    tester.view.physicalSize = const Size(360, 20000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()
        ..loaded = true
        ..skin = i
        ..readingFont = true
        ..roomyText = true
        ..highContrast = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: notoTheme(store, Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
              boldText: true,
            ),
            child: child!,
          ),
          home: SettingsPage(store: store),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: NotoSkin.all[i].name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tela inicial e menu cabem com letra enorme em todo tema',
      (tester) async {
    // Com as letras de verdade: a fonte de teste é larga demais.
    await tester.runAsync(() async {
      final fonts = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List;
      for (final font in fonts) {
        final loader = FontLoader(font['family'] as String);
        for (final asset in font['fonts'] as List) {
          loader.addFont(rootBundle.load(asset['asset'] as String));
        }
        await loader.load();
      }
    });
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < NotoSkin.all.length; i++) {
      final store = AppStore()
        ..loaded = true
        ..skin = i
        ..roomyText = i.isEven
        ..readingFont = NotoSkin.all[i].font == null
        ..headerPhrase = 'Uma frase comprida para ocupar as duas linhas';
      for (var n = 0; n < 4; n++) {
        store.notes.add(
          Note(
            id: '$n',
            title: 'Nota com título comprido $n',
            body: '- [ ] leite\n- [x] pão\n${'palavra ' * 30}',
            updatedAt: DateTime(2026, 12, 20 + n),
            checklist: n.isEven,
            tags: const ['casa', 'compras'],
          ),
        );
      }
      final name = NotoSkin.all[i].name;
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(i),
          theme: notoTheme(store, Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
              boldText: true,
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: HomeShell(store: store),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'início: $name');
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'menu: $name');
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  test('alto contraste passa de 7:1 em todos os temas', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    for (var i = 0; i < NotoSkin.all.length; i++) {
      final cs = notoTheme(
        AppStore()
          ..skin = i
          ..highContrast = true,
        Brightness.light,
      ).colorScheme;
      final name = NotoSkin.all[i].name;
      expect(ratio(cs.onSurface, cs.surface), greaterThan(18), reason: name);
      expect(ratio(cs.primary, cs.surface), greaterThanOrEqualTo(7),
          reason: name);
    }
  });

  test('ajustes de acessibilidade e movimento são lembrados', () async {
    final store = AppStore()
      ..loaded = true
      ..uiTextSize = 2
      ..readingFont = true
      ..highContrast = true
      ..haptics = false
      ..openingAnimation = false;
    await store.save();
    final again = AppStore();
    await again.load();
    expect(again.uiTextSize, 2);
    expect(again.readingFont, isTrue);
    expect(again.highContrast, isTrue);
    expect(again.haptics, isFalse);
    expect(again.openingAnimation, isFalse);
    expect(again.themeTransitions, isTrue);
  });

  test('quem usava "Letras maiores" continua com 15% a mais', () async {
    SharedPreferences.setMockInitialValues({'largeText': true});
    final store = AppStore();
    await store.load();
    expect(store.uiTextSize, 1);
  });

  test('backup leva a cor escolhida, os gestos e a acessibilidade', () async {
    final store = AppStore()
      ..accentCustom = true
      ..swipeRight = 3
      ..compactCards = true
      ..uiTextSize = 3
      ..reduceMotion = true;
    final data = jsonDecode(jsonEncode(await buildBackupData(store))) as Map;
    final settings = data['settings'] as Map;
    expect(settings['accentCustom'], isTrue);
    expect(settings['swipeRight'], 3);
    expect(settings['compactCards'], isTrue);
    expect(settings['uiTextSize'], 3);
    expect(settings['reduceMotion'], isTrue);
    // Tudo que vai no backup também precisa voltar dele.
    final source = File('lib/noto_library.dart').readAsStringSync();
    for (final key in settings.keys) {
      expect(
        RegExp("(pick(<\\w+>)?\\(\\s*|settings\\[)'$key'").hasMatch(source),
        isTrue,
        reason: 'O backup guarda "$key" mas não restaura.',
      );
    }
  });

  test('restaurar da lixeira devolve o lembrete', () async {
    final when = DateTime.now().add(const Duration(days: 2));
    final note = Note(
      id: '1',
      title: 'Médico',
      body: '',
      updatedAt: DateTime.now(),
    )
      ..reminderAt = when
      ..reminderRepeat = 1;
    final store = AppStore()..notes.add(note);
    store.delete(note);
    expect(note.deletedAt, isNotNull);
    store.restore(note);
    expect(note.reminderAt, when);
    expect(note.reminderRepeat, 1);
  });

  test('nota que venceu na lixeira não volta pelo rascunho', () async {
    SharedPreferences.setMockInitialValues({
      'notes': jsonEncode([
        {
          'id': 'velha',
          'title': 'Velha',
          'body': 'x',
          'updatedAt': '2026-01-01T10:00:00.000',
          'deletedAt': '2026-01-01T10:00:00.000',
        },
      ]),
      'editor.draft.velha': jsonEncode({
        'at': '2026-01-01T10:00:00.000',
        'snapshot': jsonEncode({'title': 'Velha', 'body': 'x'}),
      }),
    });
    final store = AppStore();
    await store.load();
    await Future<void>.delayed(Duration.zero);
    expect(store.notes, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey('editor.draft.velha'), isFalse);
  });
}
