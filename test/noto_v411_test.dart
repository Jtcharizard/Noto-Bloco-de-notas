import 'package:bloco_personalizavel/noto_editor.dart';
import 'package:bloco_personalizavel/noto_mascot.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_typing_fx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cartão de foto não tem teto de 360: foto vertical ocupa a largura', () {
    // Foto 9:16 numa largura de 320: altura 568.89, maior que o teto antigo.
    const width = 320.0;
    final height = notoPhotoCardHeight(width, 9 / 16);
    expect(height, closeTo(width * 16 / 9, .01));
    expect(height, greaterThan(360));
    // Foto panorâmica e quadrada também seguem o formato.
    expect(notoPhotoCardHeight(width, 2), closeTo(160, .01));
    expect(notoPhotoCardHeight(width, 1), closeTo(320, .01));
    // Sem formato conhecido: altura padrão, nunca zero ou infinito.
    expect(notoPhotoCardHeight(width, null), 200);
    expect(notoPhotoCardHeight(width, 0), 200);
  });

  test('cada tema tem um brinquedo para o mascotinho', () {
    expect(mascotLookFor(NotoSkin.all.firstWhere((s) => s.name == 'Chuva')).toy,
        MascotToyShape.drop);
    expect(mascotLookFor(NotoSkin.all.firstWhere((s) => s.name == 'Oceano')).toy,
        MascotToyShape.fish);
    expect(mascotLookFor(NotoSkin.all.firstWhere((s) => s.name == 'Outono')).toy,
        MascotToyShape.leaf);
    expect(mascotLookFor(NotoSkin.all.firstWhere((s) => s.name == 'Espaço')).toy,
        MascotToyShape.star);
    // Toda skin tem um brinquedo válido e um nome para leitura em voz alta.
    for (final skin in NotoSkin.all) {
      final look = mascotLookFor(skin);
      expect(look.toyName, isNotEmpty, reason: skin.name);
    }
  });

  testWidgets('mascotinho aparece, reage à escrita e para sozinho quando quieto',
      (tester) async {
    final store = AppStore()..loaded = true;
    expect(store.mascotEnabled, isTrue);
    expect(store.mascotStyle, 0);
    final semantics = tester.ensureSemantics();
    final typing = TypingFxController();
    addTearDown(typing.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: NotoMascot(
              key: const ValueKey('mascote-teste'),
              skin: NotoSkin.all.firstWhere((s) => s.name == 'Chuva'),
              typing: typing,
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('mascote-teste')), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Mascote do Noto brincando com pingo')),
      findsOneWidget,
    );
    // Digitar acende a animação; ela para sozinha depois de alguns segundos.
    typing.pulse();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Tocar faz o mascotinho pular e brincar, sem erro.
    await tester.tap(find.byKey(const ValueKey('mascote-teste')));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('mascotinho na versão pixelada e com movimento reduzido',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: NotoMascot(
              key: const ValueKey('mascote-pixel'),
              skin: NotoSkin.all.firstWhere((s) => s.name == 'Cidade'),
              style: 1,
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('mascote-pixel')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mascote-pixel')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
