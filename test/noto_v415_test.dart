import 'dart:convert';
import 'dart:math' as math;

import 'package:bloco_personalizavel/noto_gallery.dart';
import 'package:bloco_personalizavel/noto_library.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_rhythm.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_smart.dart';
import 'package:bloco_personalizavel/noto_speech.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_study.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Note _note(String id, DateTime at, {String body = 'x', DateTime? edited}) =>
    Note(id: id, title: id, body: body, createdAt: at, updatedAt: edited ?? at);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final now = DateTime(2026, 12, 25, 10);

  group('estudar', () {
    test('acha os cartões e ignora código e repetidos', () {
      final cards = studyCards(
        '- [ ] H2O :: água\n# Título\nCapital do Ceará :: Fortaleza\n'
        'std::string nome\nh2o :: outra\n* Sol :: estrela :: mesmo',
      );
      expect([for (final c in cards) '${c.front}=${c.back}'],
          ['H2O=água', 'Capital do Ceará=Fortaleza', 'Sol=estrela :: mesmo']);
    });

    test('o que a pessoa menos sabe vem primeiro', () {
      const a = StudyCard('a', '1'), b = StudyCard('b', '2'), c = StudyCard('c', '3');
      final order = studyOrder([a, b, c], {'a': 4, 'b': 2}, math.Random(1));
      expect(order, [c, b, a]);
      expect(nextStudyLevel(4, true), 4);
      expect(nextStudyLevel(3, false), 0);
    });

    testWidgets('errar devolve o cartão e acertar termina a rodada', (tester) async {
      Map<String, int>? saved;
      await tester.pumpWidget(MaterialApp(
        home: StudyPage(
          title: 'Prova',
          cards: const [StudyCard('H2O', 'água')],
          levels: const {'H2O': 2},
          onLevels: (value) => saved = value,
        ),
      ));
      await tester.tap(find.text('Ver a resposta'));
      await tester.pumpAndSettle();
      expect(find.text('água'), findsOneWidget);
      await tester.tap(find.text('Errei'));
      await tester.pumpAndSettle();
      expect(saved, {'H2O': 0});
      expect(find.text('H2O'), findsOneWidget);
      await tester.tap(find.text('Ver a resposta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Acertei'));
      await tester.pumpAndSettle();
      expect(find.text('0 de 1 de primeira'), findsOneWidget);
      expect(saved, {'H2O': 0});
    });
  });

  group('ler em voz alta', () {
    test('divide em frases, sem marcações nem pedaços vazios', () {
      expect(
        speechParts('Lista', '- [x] pão\n- [ ] leite 3.5\n\n---\n# Oi! Tudo **bem**?\n[[Nota]]'),
        ['Lista', 'Feito: pão', 'leite 3.5', 'Oi!', 'Tudo bem?', 'Nota'],
      );
      expect(speechParts('', 'palavra ' * 200).every((p) => p.length <= 400), isTrue);
    });

    testWidgets('lê uma frase depois da outra e avisa quando não há voz', (tester) async {
      final spoken = <String>[];
      var works = true;
      String? last;
      final messenger = tester.binding.defaultBinaryMessenger;
      const channel = MethodChannel('noto/speech');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'speak') return null;
        spoken.add((call.arguments as Map)['text'] as String);
        last = (call.arguments as Map)['id'] as String;
        return works;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      Future<void> done(String id) => messenger.handlePlatformMessage(
            'noto/speech',
            const StandardMethodCodec().encodeMethodCall(MethodCall('done', id)),
            (_) {},
          );
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ReadAloudSheet(parts: ['um', 'dois', 'três'])),
      ));
      await tester.pumpAndSettle();
      final first = last!;
      await done(first);
      await tester.pumpAndSettle();
      // Aviso repetido da frase antiga não pula nada.
      await done(first);
      await tester.pumpAndSettle();
      expect(spoken, ['um', 'dois']);
      works = false;
      await tester.tap(find.byTooltip('Próximo trecho'));
      await tester.pumpAndSettle();
      expect(find.textContaining('sem voz instalada'), findsOneWidget);
    });
  });

  group('ritmo', () {
    test('a sequência aguenta até o fim do dia e o recorde fica', () {
      String d(int back) => dayKey(DateTime(2026, 12, 25 - back));
      expect(currentStreak({d(0), d(1), d(2), d(4)}, now), 3);
      expect(currentStreak({d(1), d(2)}, now), 2);
      expect(currentStreak({d(2), d(3)}, now), 0);
      expect(bestStreak({d(0), d(5), d(6), d(7), d(8)}), 4);
      expect(bestStreak(const {}), 0);
    });

    test('lembranças caem no mesmo dia e o cofre fica de fora', () {
      final locked = _note('segredo', DateTime(2025, 12, 25))..locked = true;
      final found = memoriesFor([
        _note('ano', DateTime(2025, 12, 25, 23)),
        _note('semana', DateTime(2026, 12, 18)),
        _note('ontem', DateTime(2026, 12, 24)),
        locked,
      ], now);
      expect([for (final (label, note) in found) '$label/${note.id}'],
          ['Há uma semana/semana', 'Há um ano/ano']);
      // Dia 31 não vira 1º ou 3 do mês seguinte.
      expect(memoriesFor([_note('x', DateTime(2027, 3, 3))], DateTime(2027, 3, 31)), isEmpty);
      expect(randomMemory([locked], now, math.Random()), isNull);
    });

    test('conta palavras novas, guarda e vai no backup', () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppStore()..loaded = true;
      final note = _note('a', DateTime.now(), body: 'uma nota nova');
      store.notes.add(note);
      await store.save();
      final today = dayKey(DateTime.now());
      expect(store.activity[today], 3);
      note.body = 'uma nota nova com mais texto';
      await store.save();
      expect(store.activity[today], 6);
      note.body = 'uma';
      await store.save();
      expect(store.activity[today], 6);
      store
        ..dailyGoal = 100
        ..saveSearch({'name': 'Trabalho', 'query': '#job'})
        ..saveSearch({'name': 'Trabalho', 'query': '#trampo'});
      await store.save();
      final settings = jsonDecode(jsonEncode(await buildBackupData(store)))['settings'] as Map;
      expect(settings['dailyGoal'], 100);
      final other = AppStore()
        ..readActivity(settings['activity'])
        ..readActivity({'lixo': 1, today: 'x'})
        ..readSavedSearches(settings['savedSearches']);
      expect(other.activity, {today: 6});
      expect(other.savedSearches.single['query'], '#trampo');
    });
  });

  group('galeria', () {
    test('todo tema está em um grupo só', () {
      final listed = [for (final names in themeGroups.values) ...names];
      expect(listed.toSet().length, listed.length);
      expect(listed.toSet(), {for (final skin in NotoSkin.all) skin.name});
    });

    test('a busca acha por nome sem acento e pelo pet', () {
      List<String> names(String q) =>
          [for (final i in themesFor(query: q)) NotoSkin.all[i].name];
      expect(names('jurassico'), ['Jurássico']);
      expect(names('axolote'), ['Laboratório']);
      expect(names('gat'), contains('Gatinhos'));
      expect(names('zzz'), isEmpty);
    });

    testWidgets('abre, filtra e escolhe, também com letra grande', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = AppStore()..loaded = true;
      int? picked;
      await tester.pumpWidget(MaterialApp(
        theme: notoTheme(store, Brightness.light),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                picked = await showThemeGallery(context, current: 0),
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'gatinho laranja');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gatinhos'));
      await tester.pumpAndSettle();
      expect(NotoSkin.all[picked!].name, 'Gatinhos');
      expect(tester.takeException(), isNull);
    });
  });
}
