import 'dart:ui' as ui;

import 'package:bloco_personalizavel/noto_gallery.dart';
import 'package:bloco_personalizavel/noto_models.dart';
import 'package:bloco_personalizavel/noto_pet_names.dart';
import 'package:bloco_personalizavel/noto_pets.dart';
import 'package:bloco_personalizavel/noto_scenes.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:bloco_personalizavel/noto_transitions.dart';
import 'package:bloco_personalizavel/noto_typing_fx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final fresh = NotoSkin.all.skip(92).toList();

  test('150 temas sem nada repetido', () {
    final all = NotoSkin.all;
    expect(all, hasLength(150));
    expect({for (final s in all) s.name}, hasLength(150));
    expect({for (final s in all) s.description}, hasLength(150));
    expect({for (final s in all) petNicknames[s.name]}, hasLength(150));
    expect({for (final s in fresh) s.background.scene}, hasLength(58));
    expect({for (final s in fresh) petFor(s).draw}, hasLength(58));
    expect({for (final s in fresh) petFor(s).name}, hasLength(58));
    final old = {for (final s in all.take(92)) petFor(s).name};
    for (final s in fresh) {
      expect(old, isNot(contains(petFor(s).name)), reason: s.name);
      expect(s.background.scene, isNot(SkinScene.calm), reason: s.name);
      expect(hasPetTop(s.name), isTrue, reason: s.name);
    }
    expect({
      for (final s in fresh) writingFxStyleFor(s, const ColorScheme.light()).glyph,
    }, hasLength(58));
  });

  test('cenas, pets e transições desenham em qualquer tela', () {
    for (final s in fresh) {
      final p = s.palette!;
      for (final size in const [
        Size(360, 780), Size(800, 360), Size(120, 120), Size(1, 1), Size.zero, //
      ]) {
        for (final t in const [0.0, .37, .99]) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          SkinScenePainter(
            scene: s.background.scene,
            t: t,
            accent: p.accent,
            text: p.text,
            surface: p.surface,
            raised: p.raised,
            muted: p.muted,
            energy: t,
          ).paint(canvas, size);
          final reveal = revealFor(s)!;
          reveal.shape(size, t);
          if (size.width > 1) reveal.front?.call(canvas, size, t);
          recorder.endRecording().dispose();
        }
      }
      for (var i = -1; i <= 20; i++) {
        final recorder = ui.PictureRecorder();
        paintPet(
          Canvas(recorder),
          const Size(64, 64),
          pet: petFor(s),
          pixel: false,
          time: i * .7 + 1,
          energy: .5,
          bounce: .3,
          action: i / 20,
          sleep: 0,
          dark: p.dark,
        );
        recorder.endRecording().dispose();
      }
    }
  });

  test('nota colorida em tema escuro tem letra escura', () {
    double ratio(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    final papers = NotoAppearance.noteColors
        .skip(1)
        .where((c) => c.computeLuminance() > .45);
    for (final strong in [false, true]) {
      final store = AppStore()..highContrast = strong;
      for (var i = 0; i < NotoSkin.all.length; i++) {
        for (final paper in papers) {
          final cs = notoTheme(store, Brightness.light, skinIndex: i, paper: paper)
              .colorScheme;
          expect(cs.surface, paper);
          expect(ratio(cs.onSurface, paper), greaterThan(7));
          expect(ratio(cs.primary, paper), greaterThan(4.4));
        }
      }
    }
  });

  testWidgets('categorias abrem e fecham como acordeão', (tester) async {
    tester.view
      ..physicalSize = const Size(380, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore()..loaded = true;
    int? picked;
    final breu = NotoSkin.all.indexWhere((s) => s.name == 'Breu');
    await tester.pumpWidget(MaterialApp(
      theme: notoTheme(store, Brightness.light),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked = await showThemeGallery(context,
              current: NotoSkin.all.indexWhere((s) => s.name == 'Pelúcia')),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    // Só a categoria do tema em uso começa aberta.
    expect(find.text('10 temas · em uso'), findsOneWidget);
    expect(find.text('Gatinhos'), findsOneWidget);
    await tester.tap(find.text('Fofos'));
    await tester.pumpAndSettle();
    expect(find.text('Gatinhos'), findsNothing);
    expect(find.text('Comidinhas'), findsOneWidget);
    final list = find
        .descendant(
            of: find.byType(CustomScrollView), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(find.text('Simples'), 200, scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simples'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(ValueKey(breu)), 200,
        scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey(breu)));
    await tester.pumpAndSettle();
    expect(picked, breu);
  });
}
