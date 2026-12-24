import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bloco_personalizavel/noto_mascot.dart';
import 'package:bloco_personalizavel/noto_pets.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_typing_fx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

NotoSkin _skin(String name) => NotoSkin.all.firstWhere((s) => s.name == name);

Future<List<int>> _pixels(NotoPet pet, double action, double time) async {
  final recorder = ui.PictureRecorder();
  paintPet(
    Canvas(recorder),
    const Size(64, 64),
    pet: pet,
    pixel: false,
    time: time,
    energy: 0,
    bounce: 0,
    action: action,
    sleep: 0,
    dark: true,
  );
  final image = await recorder.endRecording().toImage(64, 64);
  final data = await image.toByteData();
  return data!.buffer.asUint8List();
}

void main() {
  test('todo tema tem um pet só dele', () {
    final names = {for (final skin in NotoSkin.all) skin.name};
    expect(notoPets.keys.toSet(), names);
    expect(
        {for (final pet in notoPets.values) pet.play}, hasLength(names.length));
    expect(petFor(_skin('Café')).name, 'Capivara');
    expect(petFor(_skin('Pântano')).name, 'Sapinho');
  });

  testWidgets('a brincadeira de cada pet mexe o desenho', (tester) async {
    await tester.runAsync(() async {
      for (final entry in notoPets.entries) {
        final still = await _pixels(entry.value, -1, 1);
        // Vários momentos: em alguns o pet passa pela pose de repouso.
        var most = 0;
        for (final action in [.2, .4, .6, .8]) {
          final playing = await _pixels(entry.value, action, 1);
          var changed = 0;
          for (var i = 0; i < still.length; i++) {
            if (still[i] != playing[i]) changed++;
          }
          most = math.max(most, changed);
        }
        expect(most, greaterThan(600), reason: entry.key);
      }
    });
  });

  testWidgets('pinta todos os pets, nos dois estilos, em toda a brincadeira',
      (tester) async {
    for (final pet in notoPets.values) {
      for (final pixel in [false, true]) {
        for (var i = -1; i <= 10; i++) {
          final recorder = ui.PictureRecorder();
          paintPet(
            Canvas(recorder),
            const Size(76, 76),
            pet: pet,
            pixel: pixel,
            time: i * .7 + 1,
            energy: i.isEven ? 1 : 0,
            bounce: i.isEven ? .5 : 0,
            action: i / 10,
            sleep: i == 3 ? 1 : 0,
            dark: i.isEven,
          );
          recorder.endRecording().dispose();
        }
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('pet reage à escrita, dorme e para o relógio sozinho',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final typing = TypingFxController();
    addTearDown(typing.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NotoMascot(
              key: const ValueKey('pet'),
              skin: _skin('Chuva'),
              typing: typing,
            ),
          ),
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp('Patinho, pet do tema Chuva')),
      findsOneWidget,
    );
    // Parado ao abrir a nota: nenhum relógio rodando.
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    for (var i = 0; i < 5; i++) {
      typing.pulse();
    }
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    // pumpAndSettle só termina se o relógio parar de verdade.
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    // Toque acorda e brinca; dois toques seguidos não quebram.
    await tester.tap(find.byKey(const ValueKey('pet')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.tap(find.byKey(const ValueKey('pet')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('com movimento reduzido o pet fica parado', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: NotoMascot(
              key: const ValueKey('pet'),
              skin: _skin('Cidade'),
              style: 1,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('pet')));
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });
}
