import 'dart:convert';
import 'dart:io';

import 'package:bloco_personalizavel/noto_app.dart';
import 'package:bloco_personalizavel/noto_extras.dart';
import 'package:bloco_personalizavel/noto_home.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_smart.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('notas popup', () {
    Note note(String id, {DateTime? at, bool locked = false}) => Note(
      id: id,
      title: 'Mercado',
      body: '- [ ] leite',
      updatedAt: at ?? DateTime(2026, 12, 1, 10),
      locked: locked,
      editor: {'styles': [1, 2]},
    );

    test('texto escrito na janela volta para a nota', () {
      final notes = [note('a'), note('b')];
      final changed = applyPopupEditsTo(notes, {
        'a': {
          'title': 'Mercado do mês',
          'body': '- [x] leite\n- [ ] café',
          'at': DateTime(2026, 12, 1, 11).millisecondsSinceEpoch,
        },
      });
      expect(changed, ['a']);
      expect(notes[0].title, 'Mercado do mês');
      expect(notes[0].body, '- [x] leite\n- [ ] café');
      expect(notes[0].updatedAt, DateTime(2026, 12, 1, 11));
      expect(notes[0].editor.containsKey('styles'), isFalse);
      expect(notes[1].body, '- [ ] leite');
    });

    test('edição mais velha que a nota, cofre e lixeira ficam de fora', () {
      final old = note('a', at: DateTime(2026, 12, 2));
      final vault = note('b', locked: true);
      final trash = note('c')..deletedAt = DateTime(2026, 12, 1);
      final edit = {
        'title': 'x',
        'body': 'y',
        'at': DateTime(2026, 12, 1, 12).millisecondsSinceEpoch,
      };
      final changed = applyPopupEditsTo(
        [old, vault, trash],
        {'a': edit, 'b': edit, 'c': edit},
      );
      expect(changed, isEmpty);
      expect(old.title, 'Mercado');
      expect(vault.title, 'Mercado');
    });

    test('foto no meio do texto volta no mesmo ponto depois do popup', () {
      final n = Note(
        id: 'p',
        title: 'Viagem',
        body: 'Antes\n$notoPhotoMarker\nDepois',
        updatedAt: DateTime(2026, 12, 1, 10),
        editor: {
          'photos': ['/tmp/a.jpg'],
        },
      );
      final shown = popupDisplayBody(n.body);
      expect(shown, 'Antes\n[foto]\nDepois');
      expect(shown.contains(notoPhotoMarker), isFalse);
      final changed = applyPopupEditsTo([n], {
        'p': {
          'title': 'Viagem',
          'body': 'Antes\n[foto]\nDepois\nFim',
          'at': DateTime(2026, 12, 1, 11).millisecondsSinceEpoch,
        },
      });
      expect(changed, ['p']);
      expect(n.body, 'Antes\n$notoPhotoMarker\nDepois\nFim');
      expect(n.editor['photos'], ['/tmp/a.jpg']);
    });

    test('apagar "[foto]" no popup tira a foto da lista', () {
      final n = Note(
        id: 'p',
        title: 'Viagem',
        body: '$notoPhotoMarker\nMeio\n$notoPhotoMarker',
        updatedAt: DateTime(2026, 12, 1, 10),
        editor: {
          'photos': ['/tmp/a.jpg', '/tmp/b.jpg'],
        },
      );
      applyPopupEditsTo([n], {
        'p': {
          'title': 'Viagem',
          'body': '$notoPhotoPlaceholder\nMeio',
          'at': DateTime(2026, 12, 1, 11).millisecondsSinceEpoch,
        },
      });
      expect(n.body, '$notoPhotoMarker\nMeio');
      expect(n.editor['photos'], ['/tmp/a.jpg']);
    });

    test('tabela, código e cofre não viram popup', () {
      expect(canBePopup(note('a')), isTrue);
      expect(canBePopup(note('a', locked: true)), isFalse);
      expect(
        canBePopup(
          Note(
            id: 't',
            title: '',
            body: '',
            updatedAt: DateTime(2026),
            editor: {
              'tables': [{}],
            },
          ),
        ),
        isFalse,
      );
    });
  });

  group('skins', () {
    test('pixelada deixa tudo quadrado', () {
      NotoSkin.current = NotoSkin.all[1];
      expect(skinRadius(12), BorderRadius.zero);
      expect(skinShadow(Colors.black, Colors.red).single.blurRadius, 0);
      NotoSkin.current = NotoSkin.all.first;
      expect(skinRadius(12), BorderRadius.circular(12));
      expect(skinShadow(Colors.black, Colors.red), isEmpty);
    });

    test('cada skin tem nome e fonte instalada', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final names = <String>{};
      for (final skin in NotoSkin.all) {
        expect(names.add(skin.name), isTrue, reason: skin.name);
        if (skin.font != null) {
          expect(pubspec, contains('family: ${skin.font}'), reason: skin.name);
        }
      }
    });

    test('skin da nota vence a do app; sem ela, segue o app', () {
      // Índice 1 = Pixelada (cantos quadrados), 0 = Padrão.
      expect(NotoSkin.skinForNote(1, 0), NotoSkin.all[1]);
      expect(NotoSkin.skinForNote(null, 1), NotoSkin.all[1]);
      // Índice guardado inválido não quebra: cai na Padrão.
      expect(NotoSkin.skinForNote(999, 0), NotoSkin.all[0]);
      expect(NotoSkin.skinForNote(-1, 0), NotoSkin.all[0]);
    });

    test('cantos e sombra seguem a skin passada, sem tocar na do app', () {
      NotoSkin.current = NotoSkin.all.first;
      final pixel = NotoSkin.all[1];
      expect(skinRadiusFor(pixel, 12), BorderRadius.zero);
      expect(skinShadowFor(pixel, Colors.black, Colors.red).single.blurRadius, 0);
      expect(skinRadiusFor(NotoSkin.all.first, 12), BorderRadius.circular(12));
      // A skin do app não mudou por causa do teste.
      expect(NotoSkin.current, NotoSkin.all.first);
    });

    test('nota guarda a skin e nota antiga abre sem ela', () {
      final note = Note(
        id: 'x',
        title: 'T',
        body: 'B',
        updatedAt: DateTime(2026, 12, 1),
        skin: 1,
      );
      final saved = jsonDecode(jsonEncode(note.toJson())) as Map<String, dynamic>;
      expect(Note.fromJson(saved).skin, 1);
      // Nota antiga, sem a chave 'skin': abre normal e segue o app.
      saved.remove('skin');
      expect(Note.fromJson(saved).skin, isNull);
    });
  });

  group('fonte padrão das notas novas', () {
    test('sem ajuste salvo, começa seguindo a fonte do aplicativo', () async {
      SharedPreferences.setMockInitialValues({'font': 5});
      final store = AppStore();
      await store.load();
      expect(store.font, 5);
      // Migração: quem já usava o app não perde o que tinha.
      expect(store.defaultNoteFont, 5);
    });

    test('ajuste salvo vale sozinho e o modelo usa o padrão', () async {
      SharedPreferences.setMockInitialValues({
        'font': 2,
        'defaultNoteFont': 7,
      });
      final store = AppStore();
      await store.load();
      expect(store.font, 2);
      expect(store.defaultNoteFont, 7);
      final note = store.noteFromTemplate(starterTemplates.first);
      expect(note.font, 7);
    });

    test('cada skin tem uma cena de fundo própria', () {
      final scenes = <SkinScene>{};
      for (final skin in NotoSkin.all) {
        final bg = skin.background;
        expect(bg.seconds, greaterThan(0), reason: skin.name);
        if (skin.name == 'Neutra') {
          // A skin do preto puro não tem cena: nada pinta por cima.
          expect(bg.scene, SkinScene.none);
          continue;
        }
        expect(bg.scene, isNot(SkinScene.none), reason: skin.name);
        expect(scenes.add(bg.scene), isTrue, reason: 'repetida: ${skin.name}');
      }
      expect(
        NotoSkin.all.where((s) => s.staticBackground).map((s) => s.name),
        ['Brutalista', 'Caderno', 'Neutra'],
      );
    });

    test('o brilho do tema segue a paleta da skin', () {
      // Desde a 4.6.2 as 33 skins têm paleta: o notoTheme deriva o
      // claro/escuro de pal.dark, e o ajuste antigo de tema não vale
      // mais nada — o que o usuário pediu não muda o resultado.
      final store = AppStore();
      for (var i = 0; i < NotoSkin.all.length; i++) {
        store.skin = i;
        final theme = notoTheme(store, Brightness.light);
        final dark = NotoSkin.all[i].palette!.dark;
        expect(
          theme.brightness,
          dark ? Brightness.dark : Brightness.light,
          reason: NotoSkin.all[i].name,
        );
      }
    });

    test('toda skin tem as cores da prévia (porte 4.6.2)', () {
      // As 150 skins, com as cores de cada uma: nenhuma fica sem paleta
      // própria (antes Padrão, Pixelada, Brutalista e Bolha usavam só o
      // tema padrão) e a Batata continua fora do app.
      expect(NotoSkin.all.length, 150);
      expect(
        NotoSkin.all.map((s) => s.name),
        isNot(contains('Batata')),
      );
      for (final skin in NotoSkin.all) {
        expect(skin.palette, isNotNull, reason: skin.name);
      }
      NotoSkin skin(String name) =>
          NotoSkin.all.firstWhere((s) => s.name == name);
      // Vulcão da prévia: fundo escuro, destaque laranja, fonte Cinzel.
      expect(skin('Vulcão').palette!.accent, const Color(0xFFFF6B35));
      expect(skin('Vulcão').font, 'Cinzel');
      // Pôr do Sol da prévia é escuro, não creme claro como era antes.
      expect(skin('Pôr do Sol').palette!.dark, isTrue);
      // Neon da prévia tem destaque rosa, não ciano.
      expect(skin('Neon').palette!.accent, const Color(0xFFFF2FB3));
    });
  });

  test('fontes novas estão no pubspec e no script de download', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final script = File('tools/baixar_fontes.sh').readAsStringSync();
    final families = <String>{};
    for (final font in NotoAppearance.fonts) {
      final family = font.family;
      if (family == null || family == 'serif' || family == 'monospace') {
        continue;
      }
      expect(families.add(family), isTrue, reason: 'repetida: $family');
      expect(pubspec, contains('family: $family\n'), reason: family);
    }
    expect(families.length, greaterThanOrEqualTo(75));
    for (final family in ['VT323', 'Silkscreen', 'PixelifySans', 'Jersey10']) {
      expect(script, contains('assets/fonts/$family.ttf'));
    }
  });

  group('widgets', () {
    test('estilo claro tem texto escuro; pixel é quadrado', () {
      final light = widgetColorsFor(style: 2, skinIndex: 0, accentIndex: 0);
      expect(int.parse(light['widget_text']!), 0xFF1A1A1F);
      expect(light['widget_square'], '0');
      final pixel = widgetColorsFor(style: 5, skinIndex: 0, accentIndex: 0);
      expect(pixel['widget_square'], '1');
    });

    test('"Igual ao app" segue as cores da skin', () {
      final gameBoy = widgetColorsFor(style: 0, skinIndex: 2, accentIndex: 0);
      expect(gameBoy['widget_square'], '1');
      expect(
        int.parse(gameBoy['widget_text']!),
        NotoSkin.all[2].palette!.text.toARGB32(),
      );
      for (final key in [
        'widget_bg',
        'widget_text',
        'widget_text_soft',
        'widget_button',
        'widget_on_button',
        'widget_glow',
        'widget_edge',
      ]) {
        expect(int.tryParse(gameBoy[key]!), isNotNull, reason: key);
      }
    });
  });

  testWidgets('o app abre em todas as skins e traz o texto da nota popup', (
    tester,
  ) async {
    for (var skin = 0; skin < NotoSkin.all.length; skin++) {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      for (final name in [
        'home_widget',
        'home_widget/updates',
        'dexterous.com/flutter/local_notifications',
        'plugins.flutter.io/quick_actions_android',
        'plugins.flutter.io/quick_actions',
        'plugins.flutter.io/path_provider',
        'plugin.csdcorp.com/speech_to_text',
      ]) {
        messenger.setMockMethodCallHandler(
          MethodChannel(name),
          (_) async => null,
        );
      }
      // O Android entrega o que foi escrito na janela flutuante.
      messenger.setMockMethodCallHandler(const MethodChannel('noto/share'), (
        call,
      ) async {
        if (call.method == 'takePopupEdits') {
          return jsonEncode({
            '1': {
              'title': 'Escrito na popup',
              'body': '- [ ] leite',
              'at': DateTime(2026, 12, 4).millisecondsSinceEpoch,
            },
          });
        }
        return null;
      });
      SharedPreferences.setMockInitialValues({
        'onboardingDone': true,
        'notoVioletBrandMigrated': true,
        'skin': skin,
        'notes': jsonEncode([
          {
            'id': '1',
            'title': 'Mercado',
            'body': '- [ ] leite\n- [x] pão',
            'updatedAt': '2026-10-10T10:00:00.000',
            'checklist': true,
          },
        ]),
      });
      await tester.pumpWidget(const NotoApp());
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byType(HomeShell).evaluate().isNotEmpty &&
            find.text('Escrito na popup').evaluate().isNotEmpty) {
          break;
        }
      }
      expect(tester.takeException(), isNull, reason: NotoSkin.all[skin].name);
      expect(find.byType(HomeShell), findsOneWidget);
      expect(
        find.text('Escrito na popup'),
        findsOneWidget,
        reason: NotoSkin.all[skin].name,
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
    NotoSkin.current = NotoSkin.all.first;
  });
}
