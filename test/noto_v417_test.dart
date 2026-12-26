import 'package:bloco_personalizavel/noto_app.dart';
import 'package:bloco_personalizavel/noto_gallery.dart';
import 'package:bloco_personalizavel/noto_mascot.dart';
import 'package:bloco_personalizavel/noto_pet_names.dart';
import 'package:bloco_personalizavel/noto_pets.dart';
import 'package:bloco_personalizavel/noto_secrets.dart';
import 'package:bloco_personalizavel/noto_settings.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_store.dart';
import 'package:bloco_personalizavel/noto_theme.dart';
import 'package:bloco_personalizavel/noto_transitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: still, size: const Size(400, 800)),
        child: Scaffold(body: Center(child: child)),
      ),
    );

double _ratio(Color a, Color b) {
  final x = Color.alphaBlend(a, b).computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('os 21 temas novos têm tudo e moram numa categoria', () {
    final fresh = NotoSkin.all.skip(71).take(21).toList();
    expect(fresh, hasLength(21));
    for (final skin in fresh) {
      expect(notoPets[skin.name], isNotNull, reason: skin.name);
      expect(petNicknames[skin.name], isNotNull, reason: skin.name);
      expect(revealFor(skin), isNotNull, reason: skin.name);
      expect(themeGroups.values.where((g) => g.contains(skin.name)),
          hasLength(1),
          reason: skin.name);
    }
    expect(petNicknames.values.toSet(), hasLength(petNicknames.length));
  });

  test('texto de todos os temas passa do contraste mínimo', () {
    for (var i = 0; i < NotoSkin.all.length; i++) {
      for (final light in Brightness.values) {
        final cs = notoTheme(AppStore()..skin = i, light).colorScheme;
        final name = NotoSkin.all[i].name;
        expect(_ratio(cs.onSurface, cs.surface), greaterThanOrEqualTo(7),
            reason: name);
        expect(
            _ratio(cs.onSurface.withValues(alpha: .82), cs.surfaceContainerHigh),
            greaterThanOrEqualTo(4.5),
            reason: name);
        expect(_ratio(cs.primary, cs.surface), greaterThanOrEqualTo(4.5),
            reason: name);
        expect(_ratio(cs.onPrimary, cs.primary), greaterThanOrEqualTo(4.5),
            reason: name);
      }
    }
  });

  test('cada pixel do pet ocupa um número inteiro de pixels da tela', () {
    for (final ratio in [1.0, 1.5, 2.0, 2.625, 2.75, 3.0, 3.5, 4.0]) {
      for (final width in [30.0, 76.0, 92.0, 180.0]) {
        final (cells, side) = pixelGrid(width, ratio);
        final block = side * ratio / cells;
        expect(block, closeTo(block.roundToDouble(), 1e-6));
        expect(block, greaterThanOrEqualTo(2));
        expect(side, greaterThanOrEqualTo(width - 1e-6));
        expect(cells, lessThanOrEqualTo(108));
      }
    }
  });

  testWidgets('tema em uso nos Ajustes é só vitrine', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = AppStore()..loaded = true;
    await tester.pumpWidget(MaterialApp(home: SettingsPage(store: store)));
    await tester.pump(const Duration(seconds: 1));
    final banner = find.byType(ThemeBanner);
    expect(tester.widget<ThemeBanner>(banner).onTap, isNull);
    await tester.tap(banner, warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ThemeGallery), findsNothing);
    await tester.tap(find.text('Aparência'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.tap(find.text('Ver os 150 temas'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.byType(ThemeGallery), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  test('perguntas secretas e nome do pet', () {
    expect(searchSecretFor('Cara ou coroa?'), SearchSecret.coin);
    expect(searchSecretFor('  DADO '), SearchSecret.dice);
    expect(searchSecretFor('mercado'), isNull);
    expect(searchSecretFor(''), isNull);
    expect(callsPet('oi robisnelson', 'Robisnelson'), isTrue);
    expect(callsPet('Fiapo', 'Fiapo'), isTrue);
    expect(callsPet('garfiapo', 'Fiapo'), isFalse);
    expect(callsPet('Fiapo ', 'Fiapo'), isFalse);
    expect(callsPet('a', 'A'), isFalse);
  });

  testWidgets('carinho no pet, de madrugada e com movimento reduzido',
      (tester) async {
    NotoMascot.clock = () => DateTime(2026, 1, 1, 2);
    addTearDown(() => NotoMascot.clock = DateTime.now);
    for (final still in [false, true]) {
      await tester.pumpWidget(_app(
        NotoMascot(key: ValueKey(still), skin: NotoSkin.all[0], name: 'Fiapo'),
        still: still,
      ));
      for (var i = 1; i <= 8; i++) {
        await tester.tap(find.byType(NotoMascot));
        await tester.pump(const Duration(milliseconds: 80));
        final says = i == 8
            ? 'Que carinho bom!'
            : i == 3
                ? 'Ainda acordado?'
                : 'Fiapo';
        expect(find.text(says), findsOneWidget, reason: '$i $still');
      }
      expect(find.byIcon(Icons.favorite_rounded),
          still ? findsNothing : findsWidgets);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Que carinho bom!'), findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('escrever o nome chama o pet', (tester) async {
    final called = ValueNotifier(0);
    await tester.pumpWidget(_app(
        NotoMascot(skin: NotoSkin.all[0], name: 'Fiapo', called: called)));
    called.value++;
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Me chamou?'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sete toques no ícone chamam a turma', (tester) async {
    var found = 0;
    await tester.pumpWidget(_app(SecretIcon(
        onFound: () => found++, child: const SizedBox(width: 68, height: 68))));
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byType(SecretIcon));
    }
    expect(found, 0);
    await tester.tap(find.byType(SecretIcon));
    expect(found, 1);
    await tester.pumpWidget(
        MaterialApp(home: PetReunionPage(store: AppStore()..loaded = true)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Fiapo'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('textos do sistema aparecem em português', (tester) async {
    for (final name in [
      'home_widget',
      'home_widget/updates',
      'dexterous.com/flutter/local_notifications',
      'plugins.flutter.io/quick_actions_android',
      'plugins.flutter.io/quick_actions',
      'noto/share',
      'plugins.flutter.io/path_provider',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (_) async => null);
    }
    SharedPreferences.setMockInitialValues({'openingAnimation': false});
    await tester.pumpWidget(const NotoApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('pt', 'BR'));
    final delegate = app.localizationsDelegates!
        .whereType<LocalizationsDelegate<MaterialLocalizations>>()
        .first;
    final texts = await delegate.load(const Locale('pt', 'BR'));
    expect(texts.pasteButtonLabel, 'Colar');
    expect(texts.backButtonTooltip, 'Voltar');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
