import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_provider/path_provider.dart';

import 'noto_art.dart';
import 'noto_skins.dart';
import 'noto_tiles.dart';

part 'noto_scenes_extra.dart';
part 'noto_scenes_world.dart';

/// Família de cena, para o fundo reagir à escrita do jeito certo:
/// água abre ondas, céu acende, chão pulsa.
enum _SceneMood { water, light, ground }

/// Cenas de fundo das skins (4.7.1): cada skin tem uma cena própria que
/// preenche a tela inteira, com cores fixas do tema (não usa a cor de
/// destaque, para o limão ser amarelo e a floresta ser verde sempre).
/// `t` vai de 0 a 1 e todo movimento fecha o ciclo sem pulo.
class SkinScenePainter extends CustomPainter {
  SkinScenePainter({
    required this.scene,
    required this.t,
    required this.accent,
    required this.text,
    required this.surface,
    required this.raised,
    required this.muted,
    this.energy = 0,
    this.focus,
    int? period,
  }) : period = period ?? dayPeriod(DateTime.now());

  final SkinScene scene;
  final double t;
  final Color accent;
  final Color text;
  final Color surface;
  final Color raised;
  final Color muted;

  /// Faísca da escrita (0 a 1): 1 no instante da letra, cai sozinho
  /// depois. A cena responde com um anel de energia no ponto do cursor,
  /// como se o fundo sentisse a caneta.
  final double energy;

  /// Onde a pessoa está escrevendo, nas coordenadas da cena.
  final Offset? focus;

  /// 0 = manhã, 1 = tarde, 2 = noite: a Pixelada e a Floresta mudam
  /// de arte conforme a hora do dia.
  final int period;

  static const _tau = math.pi * 2;

  // Número "aleatório" fixo para o item i (0 a 1), sem sorteio por quadro.
  double _r(int i, int salt) {
    final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  /// Itens a mais que a escrita acrescenta à cena (até [frac] de acréscimo).
  /// Na chuva isso vira chuva mais forte, no inverno mais flocos.
  int _extra(int base, [double frac = 1]) => (base * frac * energy).round();

  /// Ritmo fixo de um movimento da cena. A escrita não muda a velocidade:
  /// como o tempo é multiplicado na hora do desenho, mudar o ritmo no
  /// meio do ciclo jogava o desenho para outro ponto (teleporte). Quem
  /// reage à escrita soma desenho (mais chuva, mais brilho), nunca tempo.
  double _faster(double base, [double frac = .7]) => base;

  Color _a(int hex, [double alpha = 1]) =>
      Color(hex).withValues(alpha: alpha);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Fundo em gradiente vertical, tela inteira.
  void _bg(Canvas c, Size s, List<int> colors) {
    final r = Offset.zero & s;
    c.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final v in colors) Color(v)],
        ).createShader(r),
    );
  }

  void _glow(Canvas c, Offset center, double r, Color color) {
    if (r <= 0) return;
    // A escrita acende a cena um pouco: todo brilho cresce com a faísca.
    final rr = r * (1 + energy * .35);
    final lit = color.withValues(
      alpha: (color.a * (1 + energy * .5)).clamp(0.0, 1.0),
    );
    c.drawCircle(
      center,
      rr,
      Paint()
        ..shader = RadialGradient(
          colors: [lit, lit.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: rr)),
    );
  }

  /// Como o fundo sente a escrita: água abre ondas, céu acende, chão pulsa.
  _SceneMood get _mood {
    switch (scene) {
      case SkinScene.sea:
      case SkinScene.beach:
      case SkinScene.rain:
      case SkinScene.swamp:
      case SkinScene.frost:
      case SkinScene.submarine:
      case SkinScene.pirate:
      case SkinScene.atlantis:
      case SkinScene.iceberg:
      case SkinScene.surf:
      case SkinScene.venice:
      case SkinScene.greece:
      case SkinScene.rio:
      case SkinScene.laundry:
      case SkinScene.mermaid:
      case SkinScene.watercolor:
        return _SceneMood.water;
      case SkinScene.calm:
      case SkinScene.pixelSky:
      case SkinScene.lcd:
      case SkinScene.neonSign:
      case SkinScene.soap:
      case SkinScene.synthwave:
      case SkinScene.space:
      case SkinScene.starryNight:
      case SkinScene.moonClouds:
      case SkinScene.aurora:
      case SkinScene.balloons:
      case SkinScene.christmas:
      case SkinScene.juneFest:
      case SkinScene.mushrooms:
      case SkinScene.vinyl:
      case SkinScene.library:
      case SkinScene.lab:
      case SkinScene.cinema:
      case SkinScene.camp:
      case SkinScene.cassette:
      case SkinScene.carnival:
      case SkinScene.eclipse:
      case SkinScene.meteors:
      case SkinScene.arcade:
      case SkinScene.tubeTv:
      case SkinScene.circuit:
      case SkinScene.lanterns:
      case SkinScene.newYear:
      case SkinScene.museum:
      case SkinScene.sleepy:
      case SkinScene.burger:
      case SkinScene.barbecue:
      case SkinScene.cave:
      case SkinScene.dawn:
      case SkinScene.kites:
      case SkinScene.mars:
      case SkinScene.saturn:
      case SkinScene.blackHole:
      case SkinScene.constellations:
      case SkinScene.morocco:
      case SkinScene.tokyo:
      case SkinScene.subway:
      case SkinScene.airport:
      case SkinScene.fairies:
      case SkinScene.magic:
      case SkinScene.skyIslands:
      case SkinScene.piano:
      case SkinScene.rock:
      case SkinScene.stainedGlass:
      case SkinScene.circus:
      case SkinScene.retrowave:
      case SkinScene.polaroid:
      case SkinScene.pitch:
        return _SceneMood.light;
      case SkinScene.waterfall:
      case SkinScene.reef:
      case SkinScene.abyss:
      case SkinScene.lighthouse:
        return _SceneMood.water;
      default:
        return _SceneMood.ground;
    }
  }

  /// Anéis de energia no ponto onde a pessoa escreveu. Cada família de
  /// cena responde do seu jeito, mas sempre com a cor do tema.
  void _reaction(Canvas c, Size s) {
    final e = energy.clamp(0.0, 1.0);
    if (e <= .01) return;
    final at = focus ?? Offset(s.width * .5, s.height * .55);
    final mood = _mood;
    final tone = mood == _SceneMood.light ? text : accent;
    _glow(c, at, s.width * .32 * (.5 + e), tone.withValues(alpha: .16 * e));
    final rings = mood == _SceneMood.water ? 3 : 2;
    for (var i = 0; i < rings; i++) {
      final k = (e - i * .12).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final r = s.width * (.1 + (1 - e) * .24) * (1 + i * .55);
      final paint = _stroke(
        tone.withValues(alpha: .38 * e * (1 - i * .22)),
        1.6,
      );
      switch (mood) {
        case _SceneMood.water:
          c.drawOval(
            Rect.fromCenter(center: at, width: r * 2, height: r * .8),
            paint,
          );
        case _SceneMood.light:
          c.drawCircle(at, r * .62, paint);
        case _SceneMood.ground:
          c.drawRect(
            Rect.fromCenter(center: at, width: r * 1.5, height: r * .95),
            paint,
          );
      }
    }
  }

  /// Faixa ondulada preenchida até o fim da tela (mar, dunas, morros).
  Path _wave(
    Size s,
    double base,
    double amp,
    double waves,
    double phase, {
    double amp2 = 0,
  }) {
    final p = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width + 8; x += 8) {
      final k = x / s.width * _tau * waves;
      p.lineTo(
        x,
        base + math.sin(k + phase) * amp + math.sin(k * 2.3 - phase) * amp2,
      );
    }
    return p
      ..lineTo(s.width, s.height)
      ..close();
  }

  void _stars(Canvas c, Size s, int n, double frac, Color color, {double twinkle = 2}) {
    for (var i = 0; i < n; i++) {
      final tw =
          .35 +
          .65 *
              (.5 + .5 * math.sin(t * _tau * _faster(twinkle, .8) + i * 1.9));
      c.drawCircle(
        Offset(_r(i, 11) * s.width, _r(i, 12) * s.height * frac),
        .8 + _r(i, 13) * 1.6,
        _fill(color.withValues(alpha: color.a * tw)),
      );
    }
  }

  void _cloud(Canvas c, Offset o, double scale, Color color) {
    final p = _fill(color);
    c.drawOval(Rect.fromCenter(center: o, width: 110 * scale, height: 34 * scale), p);
    c.drawCircle(o.translate(-22 * scale, -12 * scale), 22 * scale, p);
    c.drawCircle(o.translate(14 * scale, -18 * scale), 28 * scale, p);
  }

  /// Fileira de pinheiros com base em baseY.
  void _pines(Canvas c, Size s, double baseY, double w, int seed, Color color) {
    final p = Path();
    for (var i = -1; i * w * .7 < s.width + w; i++) {
      final x = i * w * .7 + seed * 13.0;
      final h = w * (1.8 + _r(i + seed * 30, 1) * 1.2);
      for (var tier = 0; tier < 3; tier++) {
        final ty = baseY - h * (tier / 3) * .8;
        final tw = w * (1 - tier * .25);
        p
          ..moveTo(x + w / 2 - tw / 2, ty)
          ..lineTo(x + w / 2, ty - h * .5)
          ..lineTo(x + w / 2 + tw / 2, ty)
          ..close();
      }
    }
    c.drawPath(p, _fill(color));
    c.drawRect(Rect.fromLTWH(0, baseY - 1, s.width, s.height - baseY + 1), _fill(color));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    switch (scene) {
      case SkinScene.none:
        break;
      case SkinScene.calm:
        _calm(canvas, size);
      case SkinScene.pixelSky:
        _pixelSky(canvas, size);
      case SkinScene.lcd:
        _lcd(canvas, size);
      case SkinScene.codeRain:
        _codeRain(canvas, size);
      case SkinScene.neonSign:
        _neon(canvas, size);
      case SkinScene.blocks:
        _blocks(canvas, size);
      case SkinScene.paper:
        _paper(canvas, size);
      case SkinScene.soap:
        _soap(canvas, size);
      case SkinScene.sea:
        _sea(canvas, size);
      case SkinScene.synthwave:
        _synthwave(canvas, size);
      case SkinScene.forest:
        _forest(canvas, size);
      case SkinScene.space:
        _space(canvas, size);
      case SkinScene.starryNight:
        _starryNight(canvas, size);
      case SkinScene.moonClouds:
        _moonClouds(canvas, size);
      case SkinScene.gum:
        _gum(canvas, size);
      case SkinScene.editor:
        _editor(canvas, size);
      case SkinScene.lavender:
        _lavender(canvas, size);
      case SkinScene.coffee:
        _coffee(canvas, size);
      case SkinScene.mint:
        _mint(canvas, size);
      case SkinScene.city:
        _city(canvas, size);
      case SkinScene.frost:
        _frost(canvas, size);
      case SkinScene.blueprint:
        _blueprint(canvas, size);
      case SkinScene.citrus:
        _citrus(canvas, size);
      case SkinScene.lava:
        _lava(canvas, size);
      case SkinScene.aurora:
        _aurora(canvas, size);
      case SkinScene.dunes:
        _dunes(canvas, size);
      case SkinScene.sakura:
        _sakura(canvas, size);
      case SkinScene.rain:
        _rain(canvas, size);
      case SkinScene.snow:
        _snow(canvas, size);
      case SkinScene.autumn:
        _autumn(canvas, size);
      case SkinScene.beach:
        _beach(canvas, size);
      case SkinScene.swamp:
        _swamp(canvas, size);
      case SkinScene.balloons:
        _balloons(canvas, size);
      case SkinScene.christmas:
        _christmas(canvas, size);
      case SkinScene.juneFest:
        _juneFest(canvas, size);
      case SkinScene.garden:
        _garden(canvas, size);
      case SkinScene.mushrooms:
        _mushrooms(canvas, size);
      case SkinScene.savanna:
        _savanna(canvas, size);
      case SkinScene.vinyl:
        _vinyl(canvas, size);
      case SkinScene.treasure:
        _treasure(canvas, size);
      case SkinScene.origami:
        _origami(canvas, size);
      case SkinScene.jurassic:
        _jurassic(canvas, size);
      case SkinScene.clockwork:
        _clockwork(canvas, size);
      case SkinScene.library:
        _library(canvas, size);
      case SkinScene.train:
        _train(canvas, size);
      case SkinScene.zen:
        _zen(canvas, size);
      case SkinScene.cats:
        _cats(canvas, size);
      case SkinScene.iceCream:
        _iceCream(canvas, size);
      case SkinScene.lab:
        _lab(canvas, size);
      case SkinScene.rainbow:
        _rainbow(canvas, size);
      case SkinScene.cinema:
        _cinema(canvas, size);
      case SkinScene.farm:
        _farm(canvas, size);
      case SkinScene.abyss:
        _abyss(canvas, size);
      case SkinScene.camp:
        _camp(canvas, size);
      case SkinScene.stadium:
        _stadium(canvas, size);
      case SkinScene.bakery:
        _bakery(canvas, size);
      case SkinScene.toys:
        _toys(canvas, size);
      case SkinScene.picnic:
        _picnic(canvas, size);
      case SkinScene.amazon:
        _amazon(canvas, size);
      case SkinScene.sunflower:
        _sunflower(canvas, size);
      case SkinScene.storm:
        _storm(canvas, size);
      case SkinScene.aloft:
        _aloft(canvas, size);
      case SkinScene.lighthouse:
        _lighthouse(canvas, size);
      case SkinScene.west:
        _west(canvas, size);
      case SkinScene.desktop:
        _desktop(canvas, size);
      case SkinScene.cassette:
        _cassette(canvas, size);
      case SkinScene.kraft:
        _kraft(canvas, size);
      case SkinScene.chalkboard:
        _chalkboard(canvas, size);
      case SkinScene.carnival:
        _carnival(canvas, size);
      case SkinScene.birthday:
        _birthday(canvas, size);
      case SkinScene.teaParty:
        _teaParty(canvas, size);
      case SkinScene.knitting:
        _knitting(canvas, size);
      case SkinScene.candyFloss:
        _candyFloss(canvas, size);
      case SkinScene.waterfall:
        _waterfall(canvas, size);
      case SkinScene.bamboo:
        _bamboo(canvas, size);
      case SkinScene.reef:
        _reef(canvas, size);
      case SkinScene.eclipse:
        _eclipse(canvas, size);
      case SkinScene.meteors:
        _meteors(canvas, size);
      case SkinScene.fog:
        _fog(canvas, size);
      case SkinScene.museum:
        _museum(canvas, size);
      case SkinScene.market:
        _market(canvas, size);
      case SkinScene.castle:
        _castle(canvas, size);
      case SkinScene.arcade:
        _arcade(canvas, size);
      case SkinScene.tubeTv:
        _tubeTv(canvas, size);
      case SkinScene.circuit:
        _circuit(canvas, size);
      case SkinScene.marble:
        _marble(canvas, size);
      case SkinScene.cork:
        _cork(canvas, size);
      case SkinScene.denim:
        _denim(canvas, size);
      case SkinScene.lanterns:
        _lanterns(canvas, size);
      case SkinScene.easter:
        _easter(canvas, size);
      case SkinScene.newYear:
        _newYear(canvas, size);
      case SkinScene.plush:
        _plushScene(canvas, size);
      case SkinScene.sleepy:
        _sleepyScene(canvas, size);
      case SkinScene.sushi:
        _sushiScene(canvas, size);
      case SkinScene.pizzeria:
        _pizzeriaScene(canvas, size);
      case SkinScene.watermelon:
        _watermelonScene(canvas, size);
      case SkinScene.chocolate:
        _chocolateScene(canvas, size);
      case SkinScene.burger:
        _burgerScene(canvas, size);
      case SkinScene.barbecue:
        _barbecueScene(canvas, size);
      case SkinScene.cave:
        _caveScene(canvas, size);
      case SkinScene.veggies:
        _veggiesScene(canvas, size);
      case SkinScene.hive:
        _hiveScene(canvas, size);
      case SkinScene.tulips:
        _tulipsScene(canvas, size);
      case SkinScene.submarine:
        _submarineScene(canvas, size);
      case SkinScene.pirate:
        _pirateScene(canvas, size);
      case SkinScene.atlantis:
        _atlantisScene(canvas, size);
      case SkinScene.iceberg:
        _icebergScene(canvas, size);
      case SkinScene.surf:
        _surfScene(canvas, size);
      case SkinScene.hurricane:
        _hurricaneScene(canvas, size);
      case SkinScene.dawn:
        _dawnScene(canvas, size);
      case SkinScene.kites:
        _kitesScene(canvas, size);
      case SkinScene.mars:
        _marsScene(canvas, size);
      case SkinScene.saturn:
        _saturnScene(canvas, size);
      case SkinScene.blackHole:
        _blackHoleScene(canvas, size);
      case SkinScene.constellations:
        _constellationsScene(canvas, size);
      case SkinScene.microscope:
        _microscopeScene(canvas, size);
      case SkinScene.egypt:
        _egyptScene(canvas, size);
      case SkinScene.venice:
        _veniceScene(canvas, size);
      case SkinScene.greece:
        _greeceScene(canvas, size);
      case SkinScene.rio:
        _rioScene(canvas, size);
      case SkinScene.sertao:
        _sertaoScene(canvas, size);
      case SkinScene.morocco:
        _moroccoScene(canvas, size);
      case SkinScene.tokyo:
        _tokyoScene(canvas, size);
      case SkinScene.subway:
        _subwayScene(canvas, size);
      case SkinScene.airport:
        _airportScene(canvas, size);
      case SkinScene.laundry:
        _laundryScene(canvas, size);
      case SkinScene.fairies:
        _fairiesScene(canvas, size);
      case SkinScene.magic:
        _magicScene(canvas, size);
      case SkinScene.mermaid:
        _mermaidScene(canvas, size);
      case SkinScene.skyIslands:
        _skyIslandsScene(canvas, size);
      case SkinScene.labyrinth:
        _labyrinthScene(canvas, size);
      case SkinScene.chess:
        _chessScene(canvas, size);
      case SkinScene.cards:
        _cardsScene(canvas, size);
      case SkinScene.basketball:
        _basketballScene(canvas, size);
      case SkinScene.skate:
        _skateScene(canvas, size);
      case SkinScene.racing:
        _racingScene(canvas, size);
      case SkinScene.watercolor:
        _watercolorScene(canvas, size);
      case SkinScene.piano:
        _pianoScene(canvas, size);
      case SkinScene.rock:
        _rockScene(canvas, size);
      case SkinScene.stainedGlass:
        _stainedGlassScene(canvas, size);
      case SkinScene.pottery:
        _potteryScene(canvas, size);
      case SkinScene.circus:
        _circusScene(canvas, size);
      case SkinScene.retrowave:
        _retrowaveScene(canvas, size);
      case SkinScene.polaroid:
        _polaroidScene(canvas, size);
      case SkinScene.typewriter:
        _typewriterScene(canvas, size);
      case SkinScene.floorPlan:
        _floorPlanScene(canvas, size);
      case SkinScene.wood:
        _woodScene(canvas, size);
      case SkinScene.tiles:
        _tilesScene(canvas, size);
      case SkinScene.pitch:
        _pitchScene(canvas, size);
    }
    if (energy > 0) _reaction(canvas, size);
    canvas.restore();
  }

  // Padrão: a única que usa a cor de destaque (é a skin "do usuário"):
  // três luzes grandes passeando devagar.
  void _calm(Canvas c, Size s) {
    final a = t * _tau;
    c.drawRect(Offset.zero & s, _fill(surface));
    _glow(c, Offset(s.width * (.2 + .15 * math.sin(a)), s.height * (.15 + .06 * math.cos(a))),
        s.width * .9, accent.withValues(alpha: .28));
    _glow(c, Offset(s.width * (.85 - .15 * math.cos(a)), s.height * (.55 + .08 * math.sin(a))),
        s.width * .8, accent.withValues(alpha: .16));
    _glow(c, Offset(s.width * (.3 + .2 * math.cos(a)), s.height * (.95 - .05 * math.sin(a))),
        s.width * .9, accent.withValues(alpha: .22));
  }

  // Pixelada: paisagem de jogo antigo que muda com a hora — amanhecer
  // de manhã, céu azul com sol e pássaros à tarde, lua e estrelas à noite.
  void _pixelSky(Canvas c, Size s) {
    const px = 8.0;
    double q(double v) => (v / px).floorToDouble() * px;
    final bands = const [
      [0xFF2B3A67, 0xFF3F4F86, 0xFF6A5A9A, 0xFFA8678F, 0xFFE08A7A],
      [0xFF1E4E8C, 0xFF2560A6, 0xFF2E73BD, 0xFF3D86C6, 0xFF57A0D3],
      [0xFF14142B, 0xFF1B1B3A, 0xFF23234A, 0xFF2C2C5C, 0xFF36366E],
    ][period];
    final bh = s.height / bands.length;
    for (var i = 0; i < bands.length; i++) {
      c.drawRect(Rect.fromLTWH(0, q(i * bh), s.width, bh + px), _fill(Color(bands[i])));
    }
    void disc(double cx, double cy, int cells, int a, int b) {
      final half = (cells - 1) / 2;
      for (var y = 0; y < cells; y++) {
        for (var x = 0; x < cells; x++) {
          final d = math.sqrt(math.pow(x - half, 2) + math.pow(y - half, 2));
          if (d < cells / 2) {
            c.drawRect(Rect.fromLTWH(q(cx) + x * px, q(cy) + y * px, px, px),
                _fill(_a((x + y) % 5 == 0 ? b : a)));
          }
        }
      }
    }
    if (period == 2) {
      for (var i = 0; i < 40 + _extra(30); i++) {
        if ((t * 8 + _r(i, 1) * 8).floor() % 4 == 0) continue;
        c.drawRect(Rect.fromLTWH(q(_r(i, 2) * s.width), q(_r(i, 3) * s.height * .6), px / 2, px / 2),
            _fill(_a(0xFFFFFFFF, .8)));
      }
      disc(s.width * .68, s.height * .08, 8, 0xFFFFF7C2, 0xFFD9D4A8);
    } else if (period == 0) {
      // Sol nascendo atrás dos morros, com raios em degraus.
      final bob = math.sin(t * _tau) * px;
      disc(s.width * .5 - px * 7, s.height * .70 + bob, 14, 0xFFFFC46B, 0xFFFFE0A3);
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(0, q(s.height * (.56 + i * .035)), s.width, px / 2),
            _fill(_a(0xFFFFD9A8, .18)));
      }
    } else {
      disc(s.width * .66, s.height * .07, 10, 0xFFFFE066, 0xFFFFF3A8);
      // Pássaros em "v" batendo asa.
      for (var i = 0; i < 4 + _extra(5); i++) {
        final x = q(((_r(i, 6) + t * _faster(1, .7)) % 1 * 1.3 - .15) * s.width);
        final y = q(s.height * (.2 + _r(i, 7) * .2));
        final up = (t * 16 + i).floor().isEven ? -px : 0.0;
        final ink = _fill(_a(0xFF10243F));
        c.drawRect(Rect.fromLTWH(x, y, px, px), ink);
        c.drawRect(Rect.fromLTWH(x - px, y + up, px, px), ink);
        c.drawRect(Rect.fromLTWH(x + px, y + up, px, px), ink);
      }
    }
    final cloudColor = _fill(_a(period == 0 ? 0xFFFFD9D0 : 0xFFFFFFFF, const [.5, .9, .22][period]));
    for (var i = 0; i < 4; i++) {
      final x = q(((_r(i, 4) + t * (i.isEven ? 1 : 2)) % 1 * 1.4 - .3) * s.width);
      final y = q(s.height * (.14 + _r(i, 5) * .25));
      c.drawRect(Rect.fromLTWH(x, y + px * 2, px * 12, px * 2), cloudColor);
      c.drawRect(Rect.fromLTWH(x + px * 2, y, px * 6, px * 2), cloudColor);
      c.drawRect(Rect.fromLTWH(x + px * 7, y + px, px * 3, px), cloudColor);
    }
    final hillColors = const [
      [0xFF2A6B4A, 0xFF3C8A5C],
      [0xFF2F8F4E, 0xFF45B366],
      [0xFF1F5C3A, 0xFF2E7D4F],
    ][period];
    for (var layer = 0; layer < 2; layer++) {
      final color = _fill(_a(hillColors[layer]));
      final period2 = px * (layer == 0 ? 56 : 28);
      final shift = q(t * _faster(period2 * (layer + 1), .8));
      for (var x = -px; x < s.width + px; x += px) {
        final xx = x + shift;
        final h = q(px * (9 - layer * 4) + (math.sin(xx / period2 * _tau) + 1) * px * 4);
        c.drawRect(Rect.fromLTWH(x, s.height - h, px, h), color);
        if (layer == 1 && (xx / px).round() % 14 == 0) {
          final top = s.height - h;
          final tree = _fill(_a(0xFF174A2E));
          c.drawRect(Rect.fromLTWH(x, top - px, px, px), _fill(_a(0xFF5D4037)));
          c.drawRect(Rect.fromLTWH(x - px * 2, top - px * 3, px * 5, px * 2), tree);
          c.drawRect(Rect.fromLTWH(x - px, top - px * 5, px * 3, px * 2), tree);
          c.drawRect(Rect.fromLTWH(x, top - px * 6, px, px), tree);
        }
      }
    }
  }

  // Game Boy: fase de plataforma nos 4 tons de verde — nuvens, morros,
  // chão de tijolos rolando, canos e uma moeda piscando.
  void _lcd(Canvas c, Size s) {
    const px = 6.0;
    const light = 0xFF9BBC0F, mid = 0xFF8BAC0F, dark = 0xFF306230, ink = 0xFF0F380F;
    c.drawRect(Offset.zero & s, _fill(_a(light)));
    final ground = ((s.height - px * 9) / px).floorToDouble() * px;
    for (var i = 0; i < 3; i++) {
      final x = ((_r(i, 1) + t) % 1.4 - .3) * s.width;
      final y = s.height * (.1 + i * .13);
      final p = _fill(_a(mid));
      c.drawRect(Rect.fromLTWH(x, y + px * 2, px * 14, px * 3), p);
      c.drawRect(Rect.fromLTWH(x + px * 2, y, px * 8, px * 2), p);
      c.drawRect(Rect.fromLTWH(x, y + px * 5, px * 14, px), _fill(_a(dark, .5)));
    }
    final hills = Path();
    for (var x = 0.0; x <= s.width; x += px) {
      final h = ((math.sin(x / s.width * _tau * 2 + t * _tau) + 1) * 7).floorToDouble() * px + px * 2;
      hills.addRect(Rect.fromLTWH(x, ground - h, px, h));
    }
    c.drawPath(hills, _fill(_a(mid)));
    c.drawRect(Rect.fromLTWH(0, ground, s.width, s.height - ground), _fill(_a(dark)));
    c.drawRect(Rect.fromLTWH(0, ground, s.width, px), _fill(_a(ink)));
    final scroll = (t * _faster(px * 48, .9)).floorToDouble() % (px * 8);
    for (var row = 0; row < 4; row++) {
      for (var x = -px * 8 - scroll + (row.isOdd ? px * 4 : 0); x < s.width; x += px * 8) {
        c.drawRect(Rect.fromLTWH(x, ground + px * (2 + row * 2), px * 7, px), _fill(_a(ink, .55)));
      }
    }
    final span = s.width + px * 60;
    for (var i = 0; i < 2; i++) {
      final x = span - ((t * span + i * span / 2) % span) - px * 20;
      final h = px * (7 + i * 5);
      c.drawRect(Rect.fromLTWH(x, ground - h, px * 8, h), _fill(_a(dark)));
      c.drawRect(Rect.fromLTWH(x - px, ground - h, px * 10, px * 3), _fill(_a(ink)));
      c.drawRect(Rect.fromLTWH(x + px, ground - h + px * 3, px * 2, h - px * 3), _fill(_a(mid, .6)));
      if ((t * 16).floor().isEven) {
        c.drawRect(Rect.fromLTWH(x + px * 2, ground - h - px * 9, px * 4, px * 6), _fill(_a(ink)));
        c.drawRect(Rect.fromLTWH(x + px * 3, ground - h - px * 8, px * 2, px * 4), _fill(_a(light)));
      }
    }
  }

  static final Map<int, TextPainter> _glyphCache = {};

  // Terminal: chuva de código cobrindo a tela, verde fósforo.
  void _codeRain(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(_a(0xFF000800)));
    const col = 20.0;
    const glyphs = '01<>{}[]#\$%=+*/;:ABCDEF';
    const tail = 14;
    for (var i = 0; i * col < s.width; i++) {
      final speed = 1 + (_r(i, 2) * 2).floor();
      final head =
          ((t * _faster(speed.toDouble(), .9) + _r(i, 3)) % 1) *
          (s.height + tail * col);
      for (var k = 0; k < tail; k++) {
        final y = head - k * col;
        if (y < -col || y > s.height) continue;
        final gi = (i * 7 + (y / col).floor() * 3 + (k == 0 ? (t * 60).floor() : 0)) % glyphs.length;
        final level = k == 0 ? 15 : (tail - k);
        final tp = _glyphCache.putIfAbsent(gi * 16 + level, () {
          return TextPainter(
            textDirection: TextDirection.ltr,
            text: TextSpan(
              text: glyphs[gi],
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: level == 15
                    ? const Color(0xFFD8FFE0)
                    : const Color(0xFF33FF66).withValues(alpha: .08 + .5 * level / tail),
              ),
            ),
          )..layout();
        });
        tp.paint(c, Offset(i * col + 3, y));
      }
    }
  }

  // Neon: parede de tijolos à noite com letreiros de neon piscando —
  // moldura rosa, raio ciano, círculo amarelo — e a onda no chão.
  void _neon(Canvas c, Size s) {
    _bg(c, s, const [0xFF0D0221, 0xFF1A0533, 0xFF0D0221]);
    final brick = _stroke(_a(0xFFFFFFFF, .05), 1);
    for (var y = 0.0, row = 0; y < s.height; y += 22, row++) {
      c.drawLine(Offset(0, y), Offset(s.width, y), brick);
      for (var x = row.isOdd ? 24.0 : 0.0; x < s.width; x += 48) {
        c.drawLine(Offset(x, y), Offset(x, y + 22), brick);
      }
    }
    void tube(Path p, int color, int seed) {
      final flick =
          (t * _faster(30, .8) + seed * 7).floor() % (energy > .4 ? 9 : 17) == 0
              ? .3
              : 1.0;
      final pulse = (.8 + .2 * math.sin(t * _tau * 2 + seed)) * flick;
      c.drawPath(p, _stroke(_a(color, .30 * pulse), 22)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
      c.drawPath(p, _stroke(_a(color, .9 * pulse), 4));
      c.drawPath(p, _stroke(_a(0xFFFFFFFF, .7 * pulse), 1.2));
    }
    tube(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, s.height * .05, s.width - 40, s.height * .2), const Radius.circular(34))), 0xFFFF2FB3, 1);
    final bolt = Path()
      ..moveTo(s.width * .62, s.height * .34)
      ..lineTo(s.width * .42, s.height * .52)
      ..lineTo(s.width * .56, s.height * .52)
      ..lineTo(s.width * .38, s.height * .72);
    tube(bolt, 0xFF00E5FF, 2);
    tube(Path()..addOval(Rect.fromCircle(center: Offset(s.width * .2, s.height * .62), radius: 34)), 0xFFFFE600, 3);
    tube(Path()..addOval(Rect.fromCircle(center: Offset(s.width * .82, s.height * .8), radius: 22)), 0xFFB388FF, 4);
    final zig = Path()..moveTo(0, s.height * .93 + math.sin(t * _tau * 2) * 12);
    for (var x = 0.0; x <= s.width; x += 6) {
      zig.lineTo(x, s.height * .93 + math.sin(x / 30 + t * _tau * 2) * 12);
    }
    tube(zig, 0xFFFF2FB3, 5);
  }

  // Brutalista: blocos chapados grandes com sombra dura. Parada.
  void _blocks(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(_a(0xFFF2EFE6)));
    const ink = Color(0xFF111111);
    void block(Rect r, int color) {
      c.drawRect(r.shift(const Offset(8, 8)), _fill(ink));
      c.drawRect(r, _fill(Color(color)));
      c.drawRect(r, _stroke(ink, 4)..strokeCap = StrokeCap.square);
    }
    block(Rect.fromLTWH(s.width - 150, s.height * .03, 120, 120), 0xFFFF4B2E);
    block(Rect.fromLTWH(-30, s.height * .3, 120, 190), 0xFFFFD400);
    block(Rect.fromLTWH(s.width * .45, s.height * .62, s.width * .7, 110), 0xFF2F5BFF);
    block(Rect.fromLTWH(-20, s.height - 130, 180, 100), 0xFFFFFFFF);
    c.drawCircle(Offset(s.width * .78, s.height * .42), 62, _fill(ink));
    c.drawCircle(Offset(s.width * .3, s.height * .14), 30, _fill(_a(0xFFFF4B2E)));
    c.drawCircle(Offset(s.width * .3, s.height * .14), 30, _stroke(ink, 4));
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(s.width * .1 + i * 16, s.height * .62), Offset(s.width * .1 + i * 16 + 40, s.height * .56),
          _stroke(ink, 4)..strokeCap = StrokeCap.square);
    }
  }

  // Caderno: folha pautada com margem, furos e rabiscos de caneta. Parada.
  void _paper(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(_a(0xFFF6F2E8)));
    final line = _stroke(_a(0xFF6A9FD8, .45), 1.2);
    for (var y = 96.0; y < s.height; y += 30) {
      c.drawLine(Offset(0, y), Offset(s.width, y), line);
    }
    c.drawLine(const Offset(52, 0), Offset(52, s.height), _stroke(_a(0xFFE57373, .9), 2));
    for (var y = 60.0; y < s.height; y += 90) {
      c.drawCircle(Offset(24, y), 9, _fill(_a(0xFFD9D2C0)));
      c.drawCircle(Offset(24, y), 9, _stroke(_a(0xFF26221A, .25), 1.2));
    }
    final pen = _stroke(_a(0xFF2979FF, .55), 2.4);
    final star = Path();
    final sc = Offset(s.width * .8, s.height * .12);
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * _tau * 2 / 5;
      final o = sc + Offset(math.cos(a), math.sin(a)) * 30;
      i == 0 ? star.moveTo(o.dx, o.dy) : star.lineTo(o.dx, o.dy);
    }
    c.drawPath(star, pen);
    final spiral = Path();
    for (var i = 0; i < 90; i++) {
      final a = i / 90 * _tau * 3;
      final o = Offset(s.width * .75, s.height * .86) + Offset(math.cos(a), math.sin(a)) * (4 + i * .38);
      i == 0 ? spiral.moveTo(o.dx, o.dy) : spiral.lineTo(o.dx, o.dy);
    }
    c.drawPath(spiral, pen);
    final squiggle = Path()..moveTo(70, s.height * .93 + math.sin(70 / 9) * 6);
    for (var x = 70.0; x < s.width * .55; x += 4) {
      squiggle.lineTo(x, s.height * .93 + math.sin(x / 9) * 6);
    }
    c.drawPath(squiggle, _stroke(_a(0xFFE53935, .5), 2.4));
  }

  // Bolha: bolhas de sabão grandes subindo, com borda furta-cor.
  void _soap(Canvas c, Size s) {
    _bg(c, s, const [0xFFD9F3FF, 0xFFBFE6FF, 0xFFE8DCFF]);
    for (var i = 0; i < 14 + _extra(20, 1.4); i++) {
      final speed = 1 + (_r(i, 1) * 2).floor();
      final rise = (_r(i, 2) + t * _faster(speed.toDouble(), .6)) % 1;
      final r = 18 + _r(i, 3) * 48;
      final x = _r(i, 4) * s.width + math.sin(t * _tau * 2 + i) * 18;
      final y = s.height + r - rise * (s.height + r * 2);
      final center = Offset(x, y);
      final rect = Rect.fromCircle(center: center, radius: r);
      c.drawCircle(center, r, Paint()
        ..shader = RadialGradient(colors: [_a(0xFFFFFFFF, .05), _a(0xFFB3E5FC, .35)], stops: const [.6, 1]).createShader(rect));
      c.drawCircle(center, r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..shader = SweepGradient(
          transform: GradientRotation(t * _tau + i),
          colors: [_a(0xFFFF8AD8, .8), _a(0xFF7FDBFF, .8), _a(0xFFFFE08A, .8), _a(0xFFB388FF, .8), _a(0xFFFF8AD8, .8)],
        ).createShader(rect));
      c.drawOval(Rect.fromCenter(center: center.translate(-r * .38, -r * .4), width: r * .42, height: r * .26), _fill(_a(0xFFFFFFFF, .8)));
      c.drawCircle(center.translate(r * .4, r * .42), r * .08, _fill(_a(0xFFFFFFFF, .6)));
    }
  }

  // Oceano: fundo do mar — raios de luz, cardume passando, algas
  // balançando, bolhas e ondas escuras na base.
  void _sea(Canvas c, Size s) {
    _bg(c, s, const [0xFF0B4F8A, 0xFF06305A, 0xFF02182E]);
    for (var i = 0; i < 5; i++) {
      final x = s.width * (i / 4) + math.sin(t * _tau + i * 1.7) * 40;
      final ray = Path()
        ..moveTo(x - 20, 0)
        ..lineTo(x + 40, 0)
        ..lineTo(x + 150, s.height * .85)
        ..lineTo(x + 20, s.height * .85)
        ..close();
      c.drawPath(ray, Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_a(0xFF9BE7FF, .22), _a(0xFF9BE7FF, 0)],
        ).createShader(Rect.fromLTWH(0, 0, s.width, s.height * .85)));
    }
    void fish(Offset o, double size, int color, bool right) {
      c.save();
      c.translate(o.dx, o.dy);
      if (!right) c.scale(-1, 1);
      final wag = math.sin(t * _tau * 8 + size) * size * .25;
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: size * 2, height: size), _fill(Color(color)));
      c.drawPath(Path()..moveTo(-size * .8, 0)..lineTo(-size * 1.6, -size * .5 + wag)..lineTo(-size * 1.6, size * .5 + wag)..close(), _fill(Color(color)));
      c.drawCircle(Offset(size * .55, -size * .1), size * .1, _fill(_a(0xFF02182E)));
      c.restore();
    }
    for (var i = 0; i < 7 + _extra(8); i++) {
      final right = i.isEven;
      final p = (_r(i, 1) + t * _faster(1 + i % 2, .6)) % 1;
      final x = (right ? p : 1 - p) * (s.width + 160) - 80;
      fish(Offset(x, s.height * (.25 + _r(i, 2) * .5) + math.sin(t * _tau * 2 + i) * 10), 10 + _r(i, 3) * 14,
          const [0xFFFFB74D, 0xFF4DD0E1, 0xFFFF8A80, 0xFFFFF176][i % 4], right);
    }
    for (var i = 0; i < 9; i++) {
      final x0 = (i + .5) / 9 * s.width;
      final h = s.height * (.16 + _r(i, 4) * .14);
      final weed = Path()..moveTo(x0, s.height);
      for (var k = 1; k <= 12; k++) {
        final f = k / 12;
        weed.lineTo(x0 + math.sin(f * 5 + t * _tau * 2 + i) * 14 * f, s.height - h * f);
      }
      c.drawPath(weed, _stroke(_a(i.isEven ? 0xFF1DB37A : 0xFF12805A, .9), 7));
    }
    c.drawPath(_wave(s, s.height * .95, 8, 1.5, t * _tau, amp2: 3), _fill(_a(0xFF021120)));
    for (var i = 0; i < 12 + _extra(20, 1.4); i++) {
      final rise = (_r(i, 5) + t * _faster(1 + i % 2, .7)) % 1;
      c.drawCircle(
        Offset(_r(i, 7) * s.width + math.sin(t * _tau * 3 + i) * 8, s.height * (1 - rise)),
        3 + _r(i, 8) * 6,
        _stroke(_a(0xFFCFF4FF, .6 * (1 - rise * .6)), 1.6),
      );
    }
  }

  // Pôr do Sol: synthwave — céu roxo/rosa/laranja, sol grande listrado,
  // montanhas e a grade magenta correndo.
  void _synthwave(Canvas c, Size s) {
    final horizon = s.height * .64;
    final sky = Rect.fromLTWH(0, 0, s.width, horizon);
    c.drawRect(sky, Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1B0638), Color(0xFF5A1470), Color(0xFFD8347E), Color(0xFFFF9E4A)],
        stops: [0, .45, .8, 1],
      ).createShader(sky));
    _stars(c, Size(s.width, horizon), 30, .5, _a(0xFFFFFFFF, .8));
    final sun = Offset(s.width * .5, horizon - 20);
    final r = s.width * .34;
    c.save();
    c.clipRect(sky);
    _glow(c, sun, r * 1.8, _a(0xFFFF6FB0, .35));
    c.drawCircle(sun, r, Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE96B), Color(0xFFFF9E4A), Color(0xFFFF3D8B)],
      ).createShader(Rect.fromCircle(center: sun, radius: r)));
    for (var i = 0; i < 6; i++) {
      final y = sun.dy - r * .15 + (i + t) * r * .2;
      c.drawRect(Rect.fromLTWH(sun.dx - r, y, r * 2, 2.0 + (i + t) * 1.6), _fill(_a(0xFFD8347E)));
    }
    final mount = Path()..moveTo(0, horizon);
    for (var i = 0; i <= 12; i++) {
      mount.lineTo(i / 12 * s.width, horizon - (i.isOdd ? 26 + _r(i, 1) * 44 : 6));
    }
    mount..lineTo(s.width, horizon)..close();
    c.drawPath(mount, _fill(_a(0xFF2A0845)));
    c.restore();
    c.drawRect(Rect.fromLTWH(0, horizon, s.width, s.height - horizon), _fill(_a(0xFF12032B)));
    final grid = _stroke(_a(0xFFFF4FD8, .85), 1.6);
    c.drawLine(Offset(0, horizon), Offset(s.width, horizon), _stroke(_a(0xFFFF9EE8), 2.5));
    for (var i = -10; i <= 10; i++) {
      c.drawLine(Offset(s.width * .5 + i * s.width * .05, horizon), Offset(s.width * .5 + i * s.width * .42, s.height), grid);
    }
    for (var i = 0; i < 9; i++) {
      final p = (i + t) / 9;
      final y = horizon + (s.height - horizon) * p * p;
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
  }

  // Floresta: pinheiral que muda com a hora — névoa e sol nascendo de
  // manhã, raios de sol e borboletas à tarde, lua e vaga-lumes à noite.
  void _forest(Canvas c, Size s) {
    if (period == 0) {
      _bg(c, s, const [0xFF27495A, 0xFF4F7F7A, 0xFFE9B384]);
      final sun = Offset(s.width * .32, s.height * .66);
      _glow(c, sun, 220, _a(0xFFFFD9A0, .55));
      c.drawCircle(sun, 34, _fill(_a(0xFFFFE8BE)));
      _pines(c, s, s.height * .70, 70, 1, _a(0xFF3F7F6B));
      for (var i = 0; i < 4 + _extra(3); i++) {
        final x = ((_r(i, 2) + t * _faster(1, .8)) % 1 * 2 - .5) * s.width;
        _glow(c, Offset(x, s.height * (.66 + i * .07)), s.width * .6, _a(0xFFFFFFFF, .16));
      }
      _pines(c, s, s.height * .84, 90, 2, _a(0xFF24594A));
      _pines(c, s, s.height * .98, 120, 3, _a(0xFF0F3329));
      for (var i = 0; i < 3 + _extra(4); i++) {
        final p = (t * _faster(1, .8) + i / 3) % 1;
        final o = Offset(p * (s.width + 80) - 40, s.height * (.16 + i * .07));
        final flap = math.sin(t * _tau * 8 + i) * 7;
        c.drawPath(
          Path()
            ..moveTo(o.dx - 16, o.dy + flap)
            ..quadraticBezierTo(o.dx - 8, o.dy - 8, o.dx, o.dy)
            ..quadraticBezierTo(o.dx + 8, o.dy - 8, o.dx + 16, o.dy + flap),
          _stroke(_a(0xFF0F2A2E), 2.5),
        );
      }
      return;
    }
    if (period == 1) {
      _bg(c, s, const [0xFF1D6B45, 0xFF2E8B57, 0xFF6DB872]);
      _glow(c, Offset(s.width * .1, 0), s.width * .9, _a(0xFFFFF3B0, .45));
      for (var i = 0; i < 5; i++) {
        final x = s.width * (i / 4 - .2) + math.sin(t * _tau + i * 1.7) * 24;
        final ray = Path()
          ..moveTo(x, 0)
          ..lineTo(x + 46, 0)
          ..lineTo(x + 230, s.height * .9)
          ..lineTo(x + 110, s.height * .9)
          ..close();
        c.drawPath(ray, Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_a(0xFFFFF6C2, .26), _a(0xFFFFF6C2, 0)],
          ).createShader(Rect.fromLTWH(0, 0, s.width, s.height * .9)));
      }
      _pines(c, s, s.height * .70, 70, 1, _a(0xFF2A7D4F));
      _pines(c, s, s.height * .84, 90, 2, _a(0xFF1B5E3A));
      _pines(c, s, s.height * .98, 120, 3, _a(0xFF0D3B24));
      for (var i = 0; i < 5 + _extra(6); i++) {
        final o = Offset(s.width * (.12 + i * .19) + math.sin(t * _tau + i * 2) * 36,
            s.height * (.3 + _r(i, 5) * .35) + math.cos(t * _tau * 2 + i) * 22);
        final flap = math.sin(t * _tau * 10 + i).abs();
        final wing = _fill(_a(const [0xFFFFD54F, 0xFFFF8A65, 0xFFFFFFFF, 0xFF81D4FA, 0xFFF48FB1][i]));
        c.drawOval(Rect.fromCenter(center: o.translate(-7 * flap, 0), width: 14 * flap + 2, height: 18), wing);
        c.drawOval(Rect.fromCenter(center: o.translate(7 * flap, 0), width: 14 * flap + 2, height: 18), wing);
        c.drawLine(o.translate(0, -8), o.translate(0, 8), _stroke(_a(0xFF0D3B24), 2));
      }
      return;
    }
    _bg(c, s, const [0xFF062A20, 0xFF0B3D2E, 0xFF145A41]);
    final moon = Offset(s.width * .75, s.height * .13);
    _glow(c, moon, 150, _a(0xFFE8FFD0, .22));
    c.drawCircle(moon, 30, _fill(_a(0xFFF1FFE0, .9)));
    _stars(c, s, 24, .4, _a(0xFFFFFFFF, .6));
    _pines(c, s, s.height * .70, 70, 1, _a(0xFF1B6B4C));
    _glow(c, Offset(s.width * (.3 + .2 * math.sin(t * _tau)), s.height * .72), s.width * .7, _a(0xFFCFFFE6, .12));
    _pines(c, s, s.height * .84, 90, 2, _a(0xFF0F4A34));
    _pines(c, s, s.height * .98, 120, 3, _a(0xFF052A1D));
    for (var i = 0; i < 18 + _extra(26); i++) {
      final blink = math.max(0.0, math.sin(t * _tau * _faster(3, .6) + i * 2.1));
      final o = Offset(
        _r(i, 3) * s.width + math.sin(t * _tau + i) * 26,
        s.height * (.35 + _r(i, 4) * .55) + math.cos(t * _tau + i * 1.3) * 18,
      );
      _glow(c, o, 16, _a(0xFFE9FF70, .5 * blink));
      c.drawCircle(o, 2.4, _fill(_a(0xFFFAFFC8, blink)));
    }
  }

  // Espaço: nebulosa, planeta com anéis e lua em órbita, planeta azul,
  // foguete cruzando a tela e um cometa.
  void _space(Canvas c, Size s) {
    _bg(c, s, const [0xFF050816, 0xFF0B1030, 0xFF1A1245]);
    _glow(c, Offset(s.width * .2, s.height * .32), s.width * .8, _a(0xFF7C4DFF, .25));
    _glow(c, Offset(s.width * .85, s.height * .72), s.width * .7, _a(0xFF22D3EE, .15));
    _stars(c, s, 90 + _extra(80), 1, _a(0xFFFFFFFF, .9), twinkle: 3);
    final p = Offset(s.width * .7, s.height * .24);
    const r = 60.0;
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(-.35);
    final ring = Rect.fromCenter(center: Offset.zero, width: r * 3.6, height: r * .9);
    c.drawArc(ring, math.pi, math.pi, false, _stroke(_a(0xFFE9C46A, .85), 9));
    final planet = Rect.fromCircle(center: Offset.zero, radius: r);
    c.drawCircle(Offset.zero, r, Paint()
      ..shader = RadialGradient(center: const Alignment(-.4, -.5), radius: 1, colors: [_a(0xFFFFC98B), _a(0xFFE76F51), _a(0xFF8E2A55)]).createShader(planet));
    c.save();
    c.clipPath(Path()..addOval(planet));
    for (var i = 0; i < 4; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(0, -r * .5 + i * r * .36), width: r * 2.4, height: r * .14), _fill(_a(0xFFFFE0B5, .35)));
    }
    c.restore();
    c.drawArc(ring, 0, math.pi, false, _stroke(_a(0xFFF4D58D), 9));
    c.restore();
    final ma = t * _tau;
    c.drawCircle(p + Offset(math.cos(ma) * r * 2.3, math.sin(ma) * r * .9 + 30), 9, _fill(_a(0xFFD6DCF5)));
    final b = Offset(s.width * .2, s.height * .76);
    const br = 42.0;
    c.drawCircle(b, br, Paint()
      ..shader = RadialGradient(center: const Alignment(-.4, -.5), radius: 1, colors: [_a(0xFF9BE7FF), _a(0xFF3A86FF), _a(0xFF1B2A78)]).createShader(Rect.fromCircle(center: b, radius: br)));
    c.drawOval(Rect.fromCenter(center: b.translate(-8, -10), width: 30, height: 18), _fill(_a(0xFF7CFFB2, .55)));
    c.drawOval(Rect.fromCenter(center: b.translate(14, 14), width: 22, height: 12), _fill(_a(0xFF7CFFB2, .55)));
    // Foguete cruzando na diagonal.
    final dx = s.width + 160, dy = -s.height * .4;
    final rp = Offset(-80 + t * dx, s.height * .68 + t * dy + math.sin(t * _tau * 3) * 6);
    c.save();
    c.translate(rp.dx, rp.dy);
    c.rotate(math.atan2(dy, dx));
    final flick = math.sin(t * _tau * 40) * 5;
    c.drawPath(Path()..moveTo(-24, -7)..lineTo(-50 - flick, 0)..lineTo(-24, 7)..close(), _fill(_a(0xFFFFC857)));
    c.drawPath(Path()..moveTo(-24, -4)..lineTo(-38 - flick * .5, 0)..lineTo(-24, 4)..close(), _fill(_a(0xFFFF6B35)));
    c.drawPath(Path()..moveTo(-24, -10)..lineTo(-36, -22)..lineTo(-10, -10)..close(), _fill(_a(0xFFFF5A5F)));
    c.drawPath(Path()..moveTo(-24, 10)..lineTo(-36, 22)..lineTo(-10, 10)..close(), _fill(_a(0xFFFF5A5F)));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-24, -10, 48, 20), const Radius.circular(6)), _fill(_a(0xFFF4F6FF)));
    c.drawPath(Path()..moveTo(24, -10)..quadraticBezierTo(44, 0, 24, 10)..close(), _fill(_a(0xFFFF5A5F)));
    c.drawCircle(const Offset(6, 0), 5.5, _fill(_a(0xFF3A86FF)));
    c.drawCircle(const Offset(6, 0), 5.5, _stroke(_a(0xFFB8C4E8), 1.5));
    c.restore();
    // Cometa.
    final p2 = (t * _faster(2, .8)) % 1;
    if (p2 < .5) {
      final k = p2 / .5;
      final head = Offset(s.width * (1.05 - k * 1.1), s.height * (.04 + k * .45));
      final tail = head.translate(80, -34);
      c.drawLine(head, tail, Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [_a(0xFFFFFFFF, math.sin(k * math.pi)), _a(0xFFFFFFFF, 0)]).createShader(Rect.fromPoints(head, tail)));
      c.drawCircle(head, 3, _fill(_a(0xFFFFFFFF, math.sin(k * math.pi))));
    }
  }

  // Noite Estrelada: céu em redemoinhos, estrelas com halo, lua
  // crescente, cipreste e vilarejo — à moda de Van Gogh.
  void _starryNight(Canvas c, Size s) {
    _bg(c, s, const [0xFF0A1740, 0xFF14307A, 0xFF1D4A9E]);
    for (var i = 0; i < 4; i++) {
      final center = Offset(s.width * (.2 + i * .25), s.height * (.2 + (i % 2) * .16));
      for (var k = 1; k <= 6; k++) {
        final r = k * 13.0 + i * 5;
        final rect = Rect.fromCircle(center: center, radius: r);
        final a0 = t * _tau * _faster(i.isEven ? 1 : -1, .6) + k * .7;
        c.drawArc(rect, a0, 2.2, false, _stroke(_a(k.isEven ? 0xFF7FB2FF : 0xFFBFD9FF, .5), 5));
        c.drawArc(rect, a0 + 3.2, 1.6, false, _stroke(_a(0xFFFFE27A, .35), 4));
      }
    }
    for (var i = 0; i < 11 + _extra(10); i++) {
      final tw = .6 + .4 * math.sin(t * _tau * _faster(2, .8) + i * 1.9);
      final o = Offset(_r(i, 1) * s.width, _r(i, 2) * s.height * .6);
      final r = 6 + _r(i, 3) * 8;
      _glow(c, o, r * 4 * tw, _a(0xFFFFE27A, .55));
      c.drawCircle(o, r * 1.6, _stroke(_a(0xFFFFF3B0, .5 * tw), 3));
      c.drawCircle(o, r * .7, _fill(_a(0xFFFFF7D0)));
    }
    final moon = Offset(s.width * .82, s.height * .1);
    _glow(c, moon, 90, _a(0xFFFFD23E, .5));
    c.drawCircle(moon, 30, _fill(_a(0xFFFFD23E)));
    c.drawCircle(moon.translate(-12, -4), 25, _fill(_a(0xFFE8A800)));
    c.drawPath(_wave(s, s.height * .86, 14, 1.2, 1.3, amp2: 5), _fill(_a(0xFF0E2A5E)));
    for (var i = 0; i < 8; i++) {
      final x = s.width * (.35 + i * .08);
      final y = s.height * .86 + math.sin(i * 1.7) * 8;
      c.drawRect(Rect.fromLTWH(x, y - 16, 18, 22), _fill(_a(0xFF0A1B42)));
      c.drawPath(Path()..moveTo(x - 3, y - 16)..lineTo(x + 9, y - 28)..lineTo(x + 21, y - 16)..close(), _fill(_a(0xFF0A1B42)));
      if ((i + (t * 4).floor()) % 3 != 0) c.drawRect(Rect.fromLTWH(x + 6, y - 10, 6, 7), _fill(_a(0xFFFFD23E)));
    }
    c.drawPath(_wave(s, s.height * .93, 8, 2, .4), _fill(_a(0xFF081638)));
    final sway = math.sin(t * _tau) * 6;
    final cyp = Path()
      ..moveTo(s.width * .04, s.height)
      ..quadraticBezierTo(s.width * .02, s.height * .7, s.width * .13 + sway, s.height * .36)
      ..quadraticBezierTo(s.width * .2, s.height * .62, s.width * .16 + sway * .5, s.height * .7)
      ..quadraticBezierTo(s.width * .3, s.height * .8, s.width * .26, s.height)
      ..close();
    c.drawPath(cyp, _fill(_a(0xFF06102B)));
  }

  // Meia-noite: lua cheia com crateras, estrelas e nuvens escuras
  // passando na frente.
  void _moonClouds(Canvas c, Size s) {
    _bg(c, s, const [0xFF04050A, 0xFF0A0F22, 0xFF121A36]);
    _stars(c, s, 70 + _extra(60), 1, _a(0xFFE8ECF7, .85), twinkle: 3);
    final moon = Offset(s.width * .7, s.height * .16);
    _glow(c, moon, 200, _a(0xFF93C5FD, .22));
    c.drawCircle(moon, 54, _fill(_a(0xFFEEF2FB)));
    for (final cr in const [[-18.0, -12.0, 11.0], [14.0, 8.0, 15.0], [-6.0, 24.0, 8.0], [22.0, -22.0, 6.0]]) {
      c.drawCircle(moon.translate(cr[0], cr[1]), cr[2], _fill(_a(0xFFC9D2E6)));
    }
    for (var i = 0; i < 5 + _extra(4); i++) {
      final x = ((_r(i, 3) + t * _faster(1 + i % 2, .8)) % 1 * 1.8 - .4) * s.width;
      _cloud(c, Offset(x, s.height * (.1 + i * .17)), 1.1 + _r(i, 4), _a(0xFF1C2647, .85));
    }
    c.drawPath(_wave(s, s.height * .93, 10, 1, 2, amp2: 4), _fill(_a(0xFF02030A)));
  }

  // Chiclete: bola de chiclete enchendo e estourando, pirulitos
  // girando e granulado caindo.
  void _gum(Canvas c, Size s) {
    _bg(c, s, const [0xFFFF9ACB, 0xFFFF7DBA, 0xFFFFA6D5]);
    const candy = [0xFFFFFFFF, 0xFF7FE3FF, 0xFFFFE066, 0xFFB388FF, 0xFF7CFFB2];
    for (var i = 0; i < 34 + _extra(40, 1.2); i++) {
      final fall = (_r(i, 1) + t * _faster(1 + i % 2, .8)) % 1;
      final o = Offset(_r(i, 3) * s.width, fall * (s.height + 30) - 15);
      final a = _r(i, 4) * _tau + t * _tau * 2;
      c.drawLine(o, o + Offset(math.cos(a), math.sin(a)) * 14, _stroke(_a(candy[i % 5], .9), 6));
    }
    void lolly(Offset o, double r, int color, int dir) {
      c.drawLine(o, o.translate(0, r * 3.2), _stroke(_a(0xFFFFFFFF), 7));
      c.drawCircle(o, r, _fill(_a(0xFFFFFFFF)));
      final sp = Path();
      for (var i = 0; i < 80; i++) {
        final a = i / 80 * _tau * 3 + t * _tau * dir;
        final pt = o + Offset(math.cos(a), math.sin(a)) * (i / 80 * r * .92);
        i == 0 ? sp.moveTo(pt.dx, pt.dy) : sp.lineTo(pt.dx, pt.dy);
      }
      c.drawPath(sp, _stroke(Color(color), r * .18));
    }
    lolly(Offset(s.width * .16, s.height * .2), 38, 0xFFFF2E88, 1);
    lolly(Offset(s.width * .86, s.height * .6), 30, 0xFF7C4DFF, -1);
    final center = Offset(s.width * .5, s.height * .86);
    if (t < .85) {
      final g = t / .85;
      final r = 30 + g * g * s.width * .36;
      c.drawCircle(center, r, _fill(_a(0xFFFF4FA3, .9)));
      c.drawCircle(center, r, _stroke(_a(0xFFFFFFFF, .5), 3));
      c.drawOval(Rect.fromCenter(center: center.translate(-r * .4, -r * .42), width: r * .45, height: r * .28), _fill(_a(0xFFFFFFFF, .75)));
    } else {
      final k = (t - .85) / .15;
      for (var i = 0; i < 12; i++) {
        final a = i / 12 * _tau;
        final d = s.width * .36 + k * 70;
        c.drawLine(center + Offset(math.cos(a), math.sin(a)) * d * .8, center + Offset(math.cos(a), math.sin(a)) * d,
            _stroke(_a(0xFFFFFFFF, 1 - k), 7));
      }
    }
  }

  // Código: editor com realce de sintaxe rolando e cursor piscando.
  void _editor(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(_a(0xFF0D1117)));
    c.drawRect(Rect.fromLTWH(0, 0, 40, s.height), _fill(_a(0xFF161B22)));
    const lh = 26.0;
    const rows = 40;
    final scroll = t * _faster(lh * rows, .9);
    const syntax = [0xFFFF7B72, 0xFF79C0FF, 0xFFA5D6FF, 0xFF7EE787, 0xFFD2A8FF, 0xFFE6EDF3, 0xFFFFA657];
    for (var row = -1; row * lh < s.height + lh; row++) {
      final idx = (row + (scroll / lh).floor()) % rows;
      final y = row * lh - scroll % lh + 8;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(10, y + 4, 20, 8), const Radius.circular(3)), _fill(_a(0xFF6E7681, .6)));
      if (_r(idx, 9) < .12) continue;
      var x = 54.0 + (_r(idx, 1) * 4).floor() * 20.0;
      final words = 1 + (_r(idx, 2) * 5).floor();
      for (var w = 0; w < words && x < s.width - 20; w++) {
        final len = 22 + _r(idx * 7 + w, 3) * 70;
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y + 2, len, 12), const Radius.circular(4)),
          _fill(_a(syntax[(idx * 3 + w) % syntax.length], .55)),
        );
        x += len + 10;
      }
      // Cursor: fica no fim de uma linha e sobe junto com ela.
      if (idx % 13 == 5 && (t * 60).floor().isEven) {
        c.drawRect(Rect.fromLTWH(x - 4, y - 2, 3, 18), _fill(_a(0xFF3FB950)));
      }
    }
  }

  // Lavanda: campo de lavanda — sol, morros lilases e ramos grandes
  // balançando, com borboletas.
  void _lavender(Canvas c, Size s) {
    _bg(c, s, const [0xFFF6E9FF, 0xFFE9E4FB, 0xFFFFE6F2]);
    final sun = Offset(s.width * .78, s.height * .14);
    _glow(c, sun, 160, _a(0xFFFFE9A8, .7));
    c.drawCircle(sun, 34, _fill(_a(0xFFFFF1C2)));
    c.drawPath(_wave(s, s.height * .62, 16, .8, 1), _fill(_a(0xFFC9B8F5)));
    c.drawPath(_wave(s, s.height * .72, 12, 1.1, 3), _fill(_a(0xFFAE97EE)));
    c.drawPath(_wave(s, s.height * .82, 8, 1.5, 5), _fill(_a(0xFF8FB573)));
    for (var layer = 0; layer < 2; layer++) {
      final n = layer == 0 ? 15 : 11;
      for (var i = 0; i < n; i++) {
        final x0 = (i + .5) / n * s.width + (_r(i + layer * 20, 1) - .5) * 16;
        final h = s.height * ((layer == 0 ? .22 : .30) + _r(i + layer * 20, 2) * .1);
        final sway = math.sin(t * _tau + i * .6 + layer) * (12 + layer * 8);
        final tip = Offset(x0 + sway, s.height - h);
        c.drawPath(
          Path()..moveTo(x0, s.height)..quadraticBezierTo(x0, s.height - h * .5, tip.dx, tip.dy),
          _stroke(_a(layer == 0 ? 0xFF7BA05B : 0xFF5E8A42), 3),
        );
        final size = layer == 0 ? 1.0 : 1.5;
        for (var k = 0; k < 9; k++) {
          final f = k / 9;
          final o = Offset(tip.dx - sway * f * .35, tip.dy + f * 70 * size);
          final col = _a(k.isEven ? (layer == 0 ? 0xFF9F7AEA : 0xFF7C4DDB) : (layer == 0 ? 0xFFB79CF2 : 0xFF9466E8));
          c.drawOval(Rect.fromCenter(center: o.translate(-4 * size, 0), width: 9 * size, height: 12 * size), _fill(col));
          c.drawOval(Rect.fromCenter(center: o.translate(4 * size, 4), width: 9 * size, height: 12 * size), _fill(col));
        }
      }
    }
    for (var i = 0; i < 3 + _extra(3); i++) {
      final o = Offset(s.width * (.2 + i * .3) + math.sin(t * _tau + i * 2) * 40, s.height * (.4 + i * .08) + math.cos(t * _tau * 2 + i) * 24);
      final flap = math.sin(t * _tau * 10 + i).abs();
      final wing = _fill(_a(const [0xFFFFB74D, 0xFFFF80AB, 0xFFFFFFFF][i]));
      c.drawOval(Rect.fromCenter(center: o.translate(-7 * flap, 0), width: 14 * flap + 2, height: 18), wing);
      c.drawOval(Rect.fromCenter(center: o.translate(7 * flap, 0), width: 14 * flap + 2, height: 18), wing);
      c.drawLine(o.translate(0, -8), o.translate(0, 8), _stroke(_a(0xFF2E1065), 2));
    }
  }

  // Café: xícara grande fumegando, com grãos de café girando ao redor.
  void _coffee(Canvas c, Size s) {
    _bg(c, s, const [0xFF2B1A12, 0xFF3A2318, 0xFF24140D]);
    _glow(c, Offset(s.width * .5, s.height * .8), s.width * .9, _a(0xFFD7A05A, .2));
    for (var i = 0; i < 14 + _extra(10); i++) {
      final o = Offset(_r(i, 1) * s.width, _r(i, 2) * s.height * .75 + math.sin(t * _tau * _faster(1, .7) + i) * 8);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(_r(i, 3) * _tau + t * _tau * (i.isEven ? 1 : -1));
      final sz = 10 + _r(i, 4) * 8;
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: sz * 2, height: sz * 1.3), _fill(_a(0xFF5A3420)));
      c.drawPath(Path()..moveTo(-sz * .8, 0)..quadraticBezierTo(0, -sz * .35, sz * .8, 0), _stroke(_a(0xFF2B1A12), 2));
      c.restore();
    }
    final w = s.width * .5;
    final cup = Rect.fromLTWH(s.width * .5 - w / 2, s.height - w * 1.05, w, w * .72);
    c.drawArc(Rect.fromLTWH(cup.right - w * .16, cup.top + w * .12, w * .36, w * .36), -1.5, 3, false, _stroke(_a(0xFFF5E6D3), w * .08));
    c.drawRRect(RRect.fromRectAndCorners(cup, bottomLeft: Radius.circular(w * .4), bottomRight: Radius.circular(w * .4)), _fill(_a(0xFFF5E6D3)));
    c.drawOval(Rect.fromCenter(center: cup.topCenter, width: w, height: w * .2), _fill(_a(0xFFE2CDB3)));
    c.drawOval(Rect.fromCenter(center: cup.topCenter, width: w * .88, height: w * .14), _fill(_a(0xFF4A2A18)));
    c.drawOval(Rect.fromCenter(center: cup.bottomCenter.translate(0, w * .06), width: w * 1.5, height: w * .16), _fill(_a(0xFFD9C2A5)));
    final hc = cup.center;
    c.drawPath(
      Path()
        ..moveTo(hc.dx, hc.dy - 10)
        ..cubicTo(hc.dx - 34, hc.dy - 40, hc.dx - 30, hc.dy + 14, hc.dx, hc.dy + 30)
        ..cubicTo(hc.dx + 30, hc.dy + 14, hc.dx + 34, hc.dy - 40, hc.dx, hc.dy - 10),
      _fill(_a(0xFFD7A05A)),
    );
    final top = cup.top - s.height * .45;
    for (var i = 0; i < 3; i++) {
      final path = Path();
      final x0 = hc.dx - w * .25 + i * w * .25;
      for (var k = 0; k <= 30; k++) {
        final f = k / 30;
        final y = cup.top - 14 - f * s.height * .45;
        final x = x0 + math.sin(f * 7 - t * _tau * 2 + i * 2) * 22 * f;
        k == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      c.drawPath(path, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [_a(0xFFF5E6D3, .5), _a(0xFFF5E6D3, 0)],
        ).createShader(Rect.fromLTWH(0, top, s.width, s.height * .45)));
    }
  }

  // Menta: folhas grandes de hortelã caindo girando, com bolhas.
  void _mint(Canvas c, Size s) {
    _bg(c, s, const [0xFFE6FFF2, 0xFFD9FBE9, 0xFFB8F3D6]);
    for (var i = 0; i < 10 + _extra(14); i++) {
      final rise = (_r(i, 7) + t * _faster(1, .8)) % 1;
      final r = 6 + _r(i, 9) * 14;
      c.drawCircle(Offset(_r(i, 8) * s.width, (s.height + 2 * r) * (1 - rise) - r), r, _fill(_a(0xFFFFFFFF, .6)));
    }
    for (var i = 0; i < 14 + _extra(16); i++) {
      final fall = (_r(i, 1) + t * _faster(1 + i % 2, .7)) % 1;
      final o = Offset(_r(i, 3) * s.width + math.sin(t * _tau * 2 + i) * 36, fall * (s.height + 120) - 60);
      final sz = 1.4 + _r(i, 4) * 1.4;
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau * (i.isEven ? 1 : -1) + i);
      c.scale(sz);
      final leaf = Path()
        ..moveTo(0, -18)
        ..cubicTo(16, -10, 14, 10, 0, 18)
        ..cubicTo(-14, 10, -16, -10, 0, -18);
      c.drawPath(leaf, _fill(_a(i % 3 == 0 ? 0xFF0E9F6E : (i % 3 == 1 ? 0xFF34D399 : 0xFF10B981))));
      final vein = _stroke(_a(0xFFD9FBE9, .8), 1);
      c.drawLine(const Offset(0, -15), const Offset(0, 15), vein);
      for (var k = -1; k <= 1; k++) {
        c.drawLine(Offset(0, k * 7.0), Offset(8, k * 7.0 - 5), vein);
        c.drawLine(Offset(0, k * 7.0), Offset(-8, k * 7.0 - 5), vein);
      }
      c.restore();
    }
  }

  // Cidade: prédios à noite com janelas acendendo e apagando, lua,
  // antenas piscando e carros passando na avenida.
  void _city(Canvas c, Size s) {
    _bg(c, s, const [0xFF0A0D24, 0xFF1B1F4B, 0xFF4A2C6B]);
    _stars(c, s, 40, .45, _a(0xFFFFFFFF, .7));
    final moon = Offset(s.width * .2, s.height * .12);
    _glow(c, moon, 130, _a(0xFFFFF3C4, .25));
    c.drawCircle(moon, 30, _fill(_a(0xFFFFF3C4)));
    final road = s.height * .93;
    for (var i = 0; i < 9; i++) {
      final bw = s.width / 9 + 2;
      final bh = s.height * (.3 + _r(i, 1) * .22);
      c.drawRect(Rect.fromLTWH(i * (bw - 2), road - bh, bw, bh), _fill(_a(0xFF1A2050)));
      for (var k = 0; k < 6; k++) {
        if (_r(i * 10 + k, 8) < .5) continue;
        c.drawRect(Rect.fromLTWH(i * (bw - 2) + 6 + (k % 2) * 14, road - bh + 12 + (k ~/ 2) * 30, 6, 8), _fill(_a(0xFFFFE9A8, .45)));
      }
    }
    for (var i = 0; i < 6; i++) {
      final bw = s.width / 6;
      final x0 = i * bw;
      final bh = s.height * (.22 + _r(i, 2) * .34);
      final top = road - bh;
      c.drawRect(Rect.fromLTWH(x0 + 2, top, bw - 4, bh), _fill(_a(0xFF080A1C)));
      if (i.isOdd) {
        c.drawLine(Offset(x0 + bw / 2, top), Offset(x0 + bw / 2, top - 26), _stroke(_a(0xFF080A1C), 3));
        if ((t * 16 + i).floor().isEven) {
          _glow(c, Offset(x0 + bw / 2, top - 26), 12, _a(0xFFFF4D4D, .8));
          c.drawCircle(Offset(x0 + bw / 2, top - 26), 2.5, _fill(_a(0xFFFF4D4D)));
        }
      }
      final rows = (bh / 24).floor() - 1;
      for (var row = 0; row < rows; row++) {
        for (var col = 0; col < 3; col++) {
          final k = i * 100 + row * 10 + col;
          final lit =
              ((t * 3 + _r(k, 4)).floor() + (_r(k, 3) * 3).floor()) %
                  (3 + (energy * 2).round()) !=
              0;
          c.drawRect(
            Rect.fromLTWH(x0 + 9 + col * (bw - 18) / 3, top + 12 + row * 24, (bw - 18) / 3 - 5, 13),
            _fill(_a(lit ? (k % 5 == 0 ? 0xFF9BE7FF : 0xFFFFC857) : 0xFF171C40)),
          );
        }
      }
    }
    c.drawRect(Rect.fromLTWH(0, road, s.width, s.height - road), _fill(_a(0xFF05060F)));
    for (var x = -40.0 + (t * 160) % 40; x < s.width; x += 40) {
      c.drawRect(Rect.fromLTWH(x, road + (s.height - road) / 2 - 1, 18, 2.5), _fill(_a(0xFFFFFFFF, .35)));
    }
    for (var i = 0; i < 4 + _extra(4); i++) {
      final right = i.isEven;
      final p = (t * _faster(1 + i % 2, .9) + _r(i, 7)) % 1;
      final x = (right ? p : 1 - p) * (s.width + 160) - 80;
      final y = road + (s.height - road) * (right ? .28 : .74);
      final color = right ? 0xFFFFF3C4 : 0xFFFF4D4D;
      final tail = Offset(x + (right ? -60 : 60), y);
      c.drawLine(Offset(x, y), tail, Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: right ? [_a(color, 0), _a(color)] : [_a(color), _a(color, 0)]).createShader(right ? Rect.fromLTRB(tail.dx, y - 3, x, y + 3) : Rect.fromLTRB(x, y - 3, tail.dx, y + 3)));
      _glow(c, Offset(x, y), 14, _a(color, .6));
    }
  }

  // Gelo: caverna de gelo — estalactites, cristais grandes girando e
  // um brilho atravessando.
  void _frost(Canvas c, Size s) {
    _bg(c, s, const [0xFFCFEBFB, 0xFFEAF7FF, 0xFFD6EEFC]);
    final ice = Path()..moveTo(0, 0);
    for (var i = 0; i <= 9; i++) {
      final x = i / 9 * s.width;
      ice..lineTo(x, 0)..lineTo(x + s.width / 18, 30 + _r(i, 1) * 90)..lineTo(x + s.width / 9, 0);
    }
    ice.close();
    c.drawPath(ice, Paint()
      ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_a(0xFF7CC4EE), _a(0xFFBDE4F8, .6)]).createShader(Rect.fromLTWH(0, 0, s.width, 120)));
    for (var i = 0; i < 9 + _extra(10); i++) {
      final o = Offset(_r(i, 1) * s.width, s.height * (.2 + _r(i, 2) * .75));
      final r = 26 + _r(i, 3) * 44;
      final paint = _stroke(_a(i.isEven ? 0xFF5BB4E5 : 0xFF8FD0F2, .85), 3);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau / 6 * (i.isEven ? 1 : -1));
      for (var k = 0; k < 6; k++) {
        c.rotate(_tau / 6);
        c.drawLine(Offset.zero, Offset(0, -r), paint);
        for (final f in const [.4, .65]) {
          c.drawLine(Offset(0, -r * f), Offset(r * .24, -r * (f + .22)), paint);
          c.drawLine(Offset(0, -r * f), Offset(-r * .24, -r * (f + .22)), paint);
        }
      }
      c.drawCircle(Offset.zero, r * .12, _fill(_a(0xFFFFFFFF)));
      c.restore();
    }
    final x = (t * 1.6 - .3) * s.width;
    final band = Rect.fromLTWH(x, 0, s.width * .3, s.height);
    c.drawRect(band, Paint()
      ..shader = LinearGradient(colors: [_a(0xFFFFFFFF, 0), _a(0xFFFFFFFF, .55), _a(0xFFFFFFFF, 0)]).createShader(band));
  }

  // Grafite: prancheta de desenho técnico — grade, engrenagens girando
  // e o traço de lápis se desenhando.
  void _blueprint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(_a(0xFF17171A)));
    final fine = _stroke(_a(0xFFFFFFFF, .05), 1);
    final bold = _stroke(_a(0xFFFFFFFF, .11), 1);
    for (var x = 0.0, i = 0; x < s.width; x += 20, i++) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), i % 5 == 0 ? bold : fine);
    }
    for (var y = 0.0, i = 0; y < s.height; y += 20, i++) {
      c.drawLine(Offset(0, y), Offset(s.width, y), i % 5 == 0 ? bold : fine);
    }
    final pencil = _stroke(_a(0xFFD1D5DB, .75), 2.2);
    void gear(Offset o, double r, int teeth, double turns) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau * _faster(turns, .8));
      final p = Path();
      for (var i = 0; i < teeth * 2; i++) {
        final a0 = i / (teeth * 2) * _tau;
        final a1 = (i + 1) / (teeth * 2) * _tau;
        final rr = i.isEven ? r : r * .82;
        final p0 = Offset(math.cos(a0), math.sin(a0)) * rr;
        final p1 = Offset(math.cos(a1), math.sin(a1)) * rr;
        i == 0 ? p.moveTo(p0.dx, p0.dy) : p.lineTo(p0.dx, p0.dy);
        p.lineTo(p1.dx, p1.dy);
      }
      p.close();
      c.drawPath(p, pencil);
      c.drawCircle(Offset.zero, r * .3, pencil);
      c.drawLine(Offset(-r * .3, 0), Offset(r * .3, 0), pencil);
      c.restore();
    }
    gear(Offset(s.width * .72, s.height * .2), 62, 12, 1);
    gear(Offset(s.width * .72 - 62 * .82 - 38 * .82 - 4, s.height * .2 + 34), 38, 8, -1);
    final shape = Path()
      ..addOval(Rect.fromCircle(center: Offset(s.width * .7, s.height * .82), radius: 80))
      ..moveTo(s.width * .06, s.height * .95)
      ..lineTo(s.width * .3, s.height * .62)
      ..lineTo(s.width * .54, s.height * .95)
      ..close();
    final draw = t < .6 ? t / .6 : (t > .9 ? (1 - t) / .1 : 1.0);
    for (final m in shape.computeMetrics()) {
      c.drawPath(m.extractPath(0, m.length * draw), pencil);
    }
    final dim = _stroke(_a(0xFF9CA3AF, .6), 1.2);
    c.drawLine(Offset(s.width * .06, s.height * .975), Offset(s.width * .54, s.height * .975), dim);
    c.drawLine(Offset(s.width * .06, s.height * .965), Offset(s.width * .06, s.height * .985), dim);
    c.drawLine(Offset(s.width * .54, s.height * .965), Offset(s.width * .54, s.height * .985), dim);
  }

  // Limão: sol amarelo girando e rodelas grandes de limão e de lima,
  // com gotas de suco.
  void _citrus(Canvas c, Size s) {
    _bg(c, s, const [0xFFFFF9A6, 0xFFF7FF8A, 0xFFE9F86A]);
    final sun = Offset(s.width * .88, s.height * .06);
    for (var i = 0; i < 14; i++) {
      final a = i / 14 * _tau + t * _tau / 7;
      final d = Offset(math.cos(a), math.sin(a));
      c.drawLine(sun + d * 80, sun + d * (170 + (i.isEven ? 40 : 0)), _stroke(_a(0xFFFFD21F, .8), 10));
    }
    c.drawCircle(sun, 64, _fill(_a(0xFFFFC107)));
    void slice(Offset o, double r, bool lime, double rot) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(rot);
      c.drawCircle(Offset.zero, r, _fill(_a(lime ? 0xFF7CB518 : 0xFFFFC400)));
      c.drawCircle(Offset.zero, r * .9, _fill(_a(0xFFFFFDE7)));
      final flesh = _fill(_a(lime ? 0xFFB8E04A : 0xFFFFE94A));
      for (var k = 0; k < 8; k++) {
        final a0 = k / 8 * _tau + .06;
        final a1 = (k + 1) / 8 * _tau - .06;
        c.drawPath(
          Path()
            ..moveTo(math.cos((a0 + a1) / 2) * r * .1, math.sin((a0 + a1) / 2) * r * .1)
            ..lineTo(math.cos(a0) * r * .8, math.sin(a0) * r * .8)
            ..arcToPoint(Offset(math.cos(a1) * r * .8, math.sin(a1) * r * .8), radius: Radius.circular(r * .8))
            ..close(),
          flesh,
        );
      }
      c.restore();
    }
    for (var i = 0; i < 6; i++) {
      slice(
        Offset(_r(i, 1) * s.width, s.height * (.25 + i * .14) + math.sin(t * _tau + i) * 14),
        40 + _r(i, 2) * 34,
        i % 3 == 2,
        t * _tau * (i.isEven ? 1 : -1) + i,
      );
    }
    for (var i = 0; i < 10 + _extra(12); i++) {
      final fall = (_r(i, 5) + t * _faster(1 + i % 2, .7)) % 1;
      final o = Offset(_r(i, 6) * s.width, fall * (s.height + 40) - 20);
      c.drawPath(Path()..moveTo(o.dx, o.dy - 12)..quadraticBezierTo(o.dx + 9, o.dy + 4, o.dx, o.dy + 8)..quadraticBezierTo(o.dx - 9, o.dy + 4, o.dx, o.dy - 12), _fill(_a(0xFFFFFFFF, .75)));
    }
  }

  // Vulcão: vulcão em erupção — cratera brilhando, lava escorrendo,
  // fumaça, mar de lava e brasas.
  void _lava(Canvas c, Size s) {
    _bg(c, s, const [0xFF120303, 0xFF2A0705, 0xFF5A1406]);
    final crater = Offset(s.width * .5, s.height * .42);
    final pulse = .8 + .2 * math.sin(t * _tau * 3);
    _glow(c, crater, s.width * .8, _a(0xFFFF6B35, .5 * pulse));
    for (var i = 0; i < 5; i++) {
      final rise = (_r(i, 9) + t) % 1;
      c.drawCircle(crater.translate(math.sin(i * 2.0 + rise * 4) * 40, -rise * s.height * .45), 30 + rise * 60, _fill(_a(0xFF3A2A28, .5 * math.sin(rise * math.pi))));
    }
    final cone = Path()
      ..moveTo(-20, s.height * .92)
      ..lineTo(s.width * .38, s.height * .42)
      ..lineTo(s.width * .62, s.height * .42)
      ..lineTo(s.width + 20, s.height * .92)
      ..close();
    c.drawPath(cone, _fill(_a(0xFF1A0A08)));
    for (var i = 0; i < 4; i++) {
      final x0 = s.width * (.41 + i * .06);
      final flow = Path()..moveTo(x0, s.height * .42);
      final len = .2 + .28 * ((math.sin(t * _tau + i * 1.7) + 1) / 2) + i % 2 * .1;
      for (var k = 1; k <= 14; k++) {
        final f = k / 14 * len;
        flow.lineTo(x0 + (i - 1.5) * f * s.width * .5 + math.sin(k * 1.3 + i) * 5, s.height * (.42 + f));
      }
      c.drawPath(flow, _stroke(_a(0xFFFF6B35), 9));
      c.drawPath(flow, _stroke(_a(0xFFFFD166), 3));
    }
    c.drawOval(Rect.fromCenter(center: crater, width: s.width * .26, height: 16), _fill(_a(0xFFFFD166, pulse)));
    c.drawPath(_wave(s, s.height * .9, 12, 1.5, t * _tau, amp2: 5), _fill(_a(0xFFE8491D)));
    c.drawPath(_wave(s, s.height * .94, 9, 2, -t * _tau + 1, amp2: 4), _fill(_a(0xFFFF8A3D)));
    c.drawPath(_wave(s, s.height * .975, 6, 3, t * _tau * 2), _fill(_a(0xFFFFD166)));
    for (var i = 0; i < 26 + _extra(48, 1.6); i++) {
      final rise = (_r(i, 1) + t * _faster(1 + i % 3, .9)) % 1;
      final o = Offset(_r(i, 3) * s.width + math.sin(t * _tau * 2 + i) * 20, s.height * (1 - rise));
      c.drawCircle(o, 2 + _r(i, 4) * 3, _fill(_a(0xFFFFCC80, 1 - rise)));
    }
  }

  // Aurora Boreal: cortinas verdes e violetas ondulando sobre
  // montanhas nevadas e um céu estrelado.
  void _aurora(Canvas c, Size s) {
    _bg(c, s, const [0xFF010B14, 0xFF02141F, 0xFF073042]);
    _stars(c, s, 60, .8, _a(0xFFFFFFFF, .8));
    const colors = [0xFF3DFFB0, 0xFF22D3EE, 0xFFB388FF];
    for (var band = 0; band < 3 + _extra(2); band++) {
      for (var x = 0.0; x < s.width; x += 6) {
        final k = x / s.width * _tau;
        final top = s.height * (.06 + band * .1) + math.sin(k * 1.3 + t * _tau * _faster(1, .5) + band) * (46 + 26 * energy) + math.sin(k * 3.1 - t * _tau * 2) * 16;
        final h = s.height * .3 + math.sin(k * 2 + t * _tau + band * 2) * 70;
        final r = Rect.fromLTWH(x, top, 6.5, h);
        // A escrita pode acrescentar cortinas: o índice dobra na lista de
        // cores. Antes ele passava do fim e a cena quebrava no meio do
        // desenho, e as montanhas (pintadas depois) sumiam.
        final tone = _a(colors[band % colors.length], 1);
        c.drawRect(r, Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.withValues(alpha: 0), tone.withValues(alpha: .42), tone.withValues(alpha: 0)],
            stops: const [0, .25, 1],
          ).createShader(r));
      }
    }
    void mountain(double base, double h, int seed, int color) {
      final p = Path()..moveTo(-60, s.height);
      final snow = Path();
      const n = 5;
      for (var i = 0; i <= n; i++) {
        final x0 = (i - .5) / n * s.width + seed * 30.0 - 30;
        final peak = Offset(x0 + s.width / n / 2, base - h * (.6 + _r(i + seed * 9, 1) * .4));
        p..lineTo(x0, base)..lineTo(peak.dx, peak.dy);
        final w = s.width / n * .18;
        final ph = base - peak.dy;
        snow
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(peak.dx - w, peak.dy + ph * .36)
          ..lineTo(peak.dx - w * .3, peak.dy + ph * .26)
          ..lineTo(peak.dx + w * .2, peak.dy + ph * .4)
          ..lineTo(peak.dx + w, peak.dy + ph * .36)
          ..close();
      }
      p..lineTo(s.width + 60, base)..lineTo(s.width + 60, s.height)..close();
      c.drawPath(p, _fill(Color(color)));
      c.drawPath(snow, _fill(_a(0xFFE6FFF7, .9)));
    }
    mountain(s.height * .88, s.height * .22, 1, 0xFF0B3A4A);
    mountain(s.height * .96, s.height * .16, 2, 0xFF051E28);
  }

  // Deserto: sol enorme, dunas em camadas, cactos e areia soprando.
  void _dunes(Canvas c, Size s) {
    _bg(c, s, const [0xFFFFE9B8, 0xFFF9D79A, 0xFFF2C27A]);
    final sun = Offset(s.width * .3, s.height * .2);
    _glow(c, sun, 220, _a(0xFFFFF6D6, .9));
    c.drawCircle(sun, 62, _fill(_a(0xFFFFF3C4)));
    c.drawPath(_wave(s, s.height * .60, 22, .7, 1), _fill(_a(0xFFE9B36C)));
    void cactus(Offset o, double h) {
      const green = 0xFF4F7A3A;
      c.drawLine(o, o.translate(0, -h), _stroke(_a(green), h * .2));
      c.drawPath(Path()..moveTo(o.dx, o.dy - h * .4)..lineTo(o.dx - h * .32, o.dy - h * .4)..lineTo(o.dx - h * .32, o.dy - h * .7), _stroke(_a(green), h * .15));
      c.drawPath(Path()..moveTo(o.dx, o.dy - h * .55)..lineTo(o.dx + h * .3, o.dy - h * .55)..lineTo(o.dx + h * .3, o.dy - h * .85), _stroke(_a(green), h * .15));
    }
    cactus(Offset(s.width * .82, s.height * .66), 70);
    c.drawPath(_wave(s, s.height * .72, 20, .9, 3), _fill(_a(0xFFD9964A)));
    cactus(Offset(s.width * .14, s.height * .8), 100);
    c.drawPath(_wave(s, s.height * .84, 16, 1.2, 5), _fill(_a(0xFFC47F36)));
    c.drawPath(_wave(s, s.height * .94, 10, 1.6, 2), _fill(_a(0xFFA9662A)));
    for (var i = 0; i < 2; i++) {
      final p = (t + i * .5) % 1;
      final r = 22.0 + i * 8;
      final o = Offset(p * (s.width + 160) - 80, s.height * (.8 + i * .12) - r - (math.sin(p * math.pi * 6)).abs() * 30);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(p * _tau * 4);
      final twig = _stroke(_a(0xFF7A4E1D), 1.8);
      for (var k = 0; k < 8; k++) {
        c.rotate(math.pi / 8);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * (.7 + (k % 3) * .35)), twig);
      }
      c.drawCircle(Offset.zero, r, _stroke(_a(0xFF8D5A24), 2.2));
      c.restore();
    }
    for (var i = 0; i < 40 + _extra(70, 1.4); i++) {
      final drift = (_r(i, 1) + t * _faster(1 + i % 3, .8)) % 1;
      final y = s.height * (.5 + _r(i, 3) * .5) + math.sin(drift * _tau) * 6;
      c.drawLine(Offset(drift * (s.width + 40) - 20, y), Offset(drift * (s.width + 40) - 4, y - 2), _stroke(_a(0xFFFFF3D6, .8), 2));
    }
  }

  // Sakura: galhos carregados de flores e pétalas grandes caindo.
  void _sakura(Canvas c, Size s) {
    _bg(c, s, const [0xFFFFEEF5, 0xFFFFE4EE, 0xFFFFCFE0]);
    _glow(c, Offset(s.width * .2, s.height * .3), s.width * .8, _a(0xFFFFFFFF, .6));
    final sway = math.sin(t * _tau) * 4;
    final b1 = Path()
      ..moveTo(s.width + 10, 10)
      ..quadraticBezierTo(s.width * .7, 50 + sway, s.width * .25, 120 + sway * 2);
    final b2 = Path()
      ..moveTo(s.width * .72, 44 + sway)
      ..quadraticBezierTo(s.width * .66, 130, s.width * .5, 210 + sway * 2);
    final b3 = Path()
      ..moveTo(-10, s.height * .78)
      ..quadraticBezierTo(s.width * .2, s.height * .8 + sway, s.width * .42, s.height * .7 + sway * 2);
    c.drawPath(b1, _stroke(_a(0xFF4E342E), 10));
    c.drawPath(b2, _stroke(_a(0xFF4E342E), 6));
    c.drawPath(b3, _stroke(_a(0xFF4E342E), 7));
    void blossom(Offset o, double r, int seed) {
      for (var k = 0; k < 5; k++) {
        final a = k / 5 * _tau + seed;
        c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * .75, r * .6, _fill(_a(seed.isEven ? 0xFFF472B6 : 0xFFFBA7C9)));
      }
      c.drawCircle(o, r * .32, _fill(_a(0xFFFFF176)));
    }
    var n = 0;
    for (final b in [b1, b2, b3]) {
      for (final m in b.computeMetrics()) {
        for (var d = 14.0; d < m.length; d += 30) {
          final tan = m.getTangentForOffset(d);
          if (tan == null) continue;
          blossom(tan.position.translate((_r(n, 1) - .5) * 34, (_r(n, 2) - .5) * 34), 11 + _r(n, 3) * 8, n);
          n++;
        }
      }
    }
    for (var i = 0; i < 26 + _extra(34, 1.2); i++) {
      final fall = (_r(i, 2) + t * _faster(1 + i % 2, .6)) % 1;
      final o = Offset(
        (_r(i, 4) * 1.4 - fall * .4) * s.width + math.sin(t * _tau * 2 + i) * 22,
        fall * (s.height + 40) - 20,
      );
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau * 2 + i);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 18, height: 11 * (.35 + .65 * math.sin(t * _tau * 3 + i).abs())),
          _fill(_a(i.isEven ? 0xFFF472B6 : 0xFFFBA7C9)));
      c.restore();
    }
  }

  // Chuva: nuvens carregadas, chuva forte, relâmpago de vez em quando,
  // poste aceso e poças com ondulações.
  void _rain(Canvas c, Size s) {
    _bg(c, s, const [0xFF141E2A, 0xFF1F2E3F, 0xFF2C4257]);
    final flash = (t > .62 && t < .65) || (t > .68 && t < .70);
    if (flash) {
      c.drawRect(Offset.zero & s, _fill(_a(0xFFDDEBFF, .22)));
      final bolt = Path()
        ..moveTo(s.width * .3, s.height * .14)
        ..lineTo(s.width * .24, s.height * .28)
        ..lineTo(s.width * .33, s.height * .3)
        ..lineTo(s.width * .25, s.height * .46)
        ..lineTo(s.width * .31, s.height * .47)
        ..lineTo(s.width * .27, s.height * .58);
      c.drawPath(bolt, _stroke(_a(0xFFBFDFFF, .5), 12)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
      c.drawPath(bolt, _stroke(_a(0xFFFFFFFF), 3));
    }
    for (var i = 0; i < 6; i++) {
      final x = ((_r(i, 3) + t) % 1 * 1.8 - .4) * s.width;
      _cloud(c, Offset(x, s.height * (.06 + (i % 3) * .05)), 1.6 + _r(i, 4), _a(i.isEven ? 0xFF3A4A5E : 0xFF2A3848));
    }
    final ground = s.height * .92;
    final lamp = Offset(s.width * .8, s.height * .58);
    c.drawLine(Offset(s.width * .86, ground), Offset(s.width * .86, lamp.dy - 10), _stroke(_a(0xFF0B1118), 6));
    c.drawLine(Offset(s.width * .86, lamp.dy - 10), lamp.translate(0, -10), _stroke(_a(0xFF0B1118), 5));
    _glow(c, lamp, 130, _a(0xFFFFD27F, .35));
    c.drawCircle(lamp, 9, _fill(_a(0xFFFFE9B0)));
    // Quanto mais forte a escrita, mais grosso e mais rápido o aguaceiro.
    for (var i = 0; i < 120 + _extra(160, 1.3); i++) {
      final fall = (_r(i, 1) + t * _faster(2 + i % 3, .6)) % 1;
      final len = (14 + _r(i, 3) * 18) * (1 + energy * .45);
      final x = _r(i, 2) * (s.width + 100) - fall * 70;
      final y = fall * (s.height + 40) - 20;
      c.drawLine(Offset(x, y), Offset(x - len * .25, y + len), _stroke(_a(0xFF9FD3F5, .3 + .45 * _r(i, 5)), 1.8));
    }
    c.drawRect(Rect.fromLTWH(0, ground, s.width, s.height - ground), _fill(_a(0xFF0F1822)));
    c.drawOval(Rect.fromCenter(center: Offset(lamp.dx, ground + 22), width: 150, height: 22), _fill(_a(0xFFFFD27F, .14)));
    for (var i = 0; i < 8 + _extra(10); i++) {
      final p = (t * _faster(3, .8) + _r(i, 5)) % 1;
      final o = Offset(_r(i, 6) * s.width, ground + 10 + _r(i, 7) * (s.height - ground - 16));
      c.drawOval(Rect.fromCenter(center: o, width: 10 + p * 60, height: 3 + p * 11), _stroke(_a(0xFF9FD3F5, .6 * (1 - p)), 1.5));
    }
  }

  // Inverno: nevasca — pinheiros com neve, boneco de neve, chão branco
  // e flocos grandes caindo em camadas.
  void _snow(Canvas c, Size s) {
    _bg(c, s, const [0xFFCFE1F5, 0xFFE4EEF9, 0xFFF4F8FD]);
    c.drawPath(_wave(s, s.height * .7, 18, .8, 1), _fill(_a(0xFFC2D6EC)));
    _pines(c, s, s.height * .8, 64, 1, _a(0xFF8FB0CF));
    _pines(c, s, s.height * .9, 96, 2, _a(0xFF5E86AD));
    c.drawPath(_wave(s, s.height * .9, 10, 1.3, 2), _fill(_a(0xFFFFFFFF)));
    final base = Offset(s.width * .72, s.height * .9);
    final outline = _stroke(_a(0xFF9DB8D6), 2);
    for (final b in const [[0.0, 34.0], [-48.0, 25.0], [-84.0, 18.0]]) {
      c.drawCircle(base.translate(0, b[0]), b[1], _fill(_a(0xFFFFFFFF)));
      c.drawCircle(base.translate(0, b[0]), b[1], outline);
    }
    c.drawCircle(base.translate(-6, -88), 2.5, _fill(_a(0xFF1E3A5F)));
    c.drawCircle(base.translate(6, -88), 2.5, _fill(_a(0xFF1E3A5F)));
    c.drawPath(Path()..moveTo(base.dx, base.dy - 83)..lineTo(base.dx + 16, base.dy - 80)..lineTo(base.dx, base.dy - 78)..close(), _fill(_a(0xFFFF8A3D)));
    c.drawRect(Rect.fromLTWH(base.dx - 20, base.dy - 104, 40, 5), _fill(_a(0xFF1E3A5F)));
    c.drawRect(Rect.fromLTWH(base.dx - 13, base.dy - 126, 26, 24), _fill(_a(0xFF1E3A5F)));
    c.drawLine(base.translate(-18, -66), base.translate(18, -66), _stroke(_a(0xFFE53935), 6));
    for (var i = 0; i < 60 + _extra(90, 1.2); i++) {
      final depth = _r(i, 1);
      final fall =
          (_r(i, 2) + t * _faster((1 + (depth * 2).floor()).toDouble(), .5)) %
          1;
      final o = Offset(_r(i, 3) * s.width + math.sin(t * _tau * 2 + i) * (10 + depth * 18), fall * (s.height + 30) - 15);
      final r = 2 + depth * 6;
      c.drawCircle(o, r, _fill(_a(0xFFFFFFFF)));
      c.drawCircle(o, r, _stroke(_a(0xFF8FB8E0, .7), 1.2));
    }
  }

  // Outono: árvores de copa laranja, morros dourados e folhas grandes
  // caindo e girando.
  void _autumn(Canvas c, Size s) {
    _bg(c, s, const [0xFFFFF1D6, 0xFFFBD9A5, 0xFFF4B66A]);
    final sun = Offset(s.width * .75, s.height * .16);
    _glow(c, sun, 190, _a(0xFFFFF6D6, .9));
    c.drawCircle(sun, 40, _fill(_a(0xFFFFEDB8)));
    c.drawPath(_wave(s, s.height * .64, 18, .8, 1), _fill(_a(0xFFE8A55A)));
    c.drawPath(_wave(s, s.height * .75, 14, 1.1, 3), _fill(_a(0xFFD9843B)));
    const leafColors = [0xFFE8590C, 0xFFF08C00, 0xFFD9480F, 0xFFFAB005, 0xFFC92A2A];
    void tree(Offset base, double sc, int seed) {
      final sway = math.sin(t * _tau + seed) * 4 * sc;
      final top = base.translate(sway, -120 * sc);
      c.drawPath(Path()..moveTo(base.dx, base.dy)..quadraticBezierTo(base.dx, base.dy - 60 * sc, top.dx, top.dy), _stroke(_a(0xFF5D3A1A), 14 * sc));
      c.drawLine(base.translate(0, -70 * sc), top.translate(-40 * sc, 10 * sc), _stroke(_a(0xFF5D3A1A), 6 * sc));
      c.drawLine(base.translate(0, -80 * sc), top.translate(42 * sc, 4 * sc), _stroke(_a(0xFF5D3A1A), 6 * sc));
      for (var k = 0; k < 9; k++) {
        final a = k / 9 * _tau;
        final o = top + Offset(math.cos(a) * 46 * sc, math.sin(a) * 34 * sc - 10 * sc);
        c.drawCircle(o, (30 + _r(k + seed * 9, 1) * 14) * sc, _fill(_a(leafColors[(k + seed) % 5])));
      }
      c.drawCircle(top.translate(0, -14 * sc), 40 * sc, _fill(_a(leafColors[(seed + 1) % 4])));
    }
    tree(Offset(s.width * .62, s.height * .76), .8, 1);
    c.drawPath(_wave(s, s.height * .85, 12, 1.3, 5), _fill(_a(0xFFB8651F)));
    tree(Offset(s.width * .2, s.height * .88), 1.4, 2);
    tree(Offset(s.width * .92, s.height * .9), 1.1, 3);
    c.drawPath(_wave(s, s.height * .95, 8, 1.8, 2), _fill(_a(0xFF8F4A14)));
    for (var i = 0; i < 26 + _extra(34, 1.2); i++) {
      final fall = (_r(i, 1) + t * _faster(1 + i % 2, .6)) % 1;
      final o = Offset(_r(i, 3) * s.width + math.sin(t * _tau * 2 + i) * 34, fall * (s.height + 80) - 40);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau * (i.isEven ? 2 : -2) + i);
      c.scale(.8 + _r(i, 4) * .7);
      final leaf = Path()
        ..moveTo(0, -14)
        ..cubicTo(13, -8, 11, 8, 0, 14)
        ..cubicTo(-11, 8, -13, -8, 0, -14);
      c.drawPath(leaf, _fill(_a(leafColors[i % 5])));
      c.drawLine(const Offset(0, -11), const Offset(0, 18), _stroke(_a(0xFF7A3B0E, .8), 1.2));
      c.restore();
    }
  }

  // Praia: sol, mar com ondas indo e vindo, areia, coqueiro balançando
  // e gaivotas.
  void _beach(Canvas c, Size s) {
    _bg(c, s, const [0xFF4FC3F7, 0xFF7DD3FC, 0xFFD6F1FF]);
    final sun = Offset(s.width * .76, s.height * .13);
    _glow(c, sun, 200, _a(0xFFFFF8D6, .9));
    c.drawCircle(sun, 52, _fill(_a(0xFFFFE566)));
    for (var i = 0; i < 3; i++) {
      final x = ((_r(i, 3) + t) % 1 * 1.6 - .3) * s.width;
      _cloud(c, Offset(x, s.height * (.2 + i * .1)), .9 + i * .2, _a(0xFFFFFFFF, .9));
    }
    final seaTop = s.height * .62;
    c.drawRect(Rect.fromLTWH(0, seaTop, s.width, s.height - seaTop), _fill(_a(0xFF0284C7)));
    for (var i = 0; i < 4; i++) {
      c.drawPath(_wave(s, seaTop + 8 + i * 22, 5, 2 + i * .5, t * _tau * (i.isEven ? 1 : -1) + i, amp2: 2),
          _fill(_a(const [0xFF0EA5E9, 0xFF38BDF8, 0xFF22B8E8, 0xFF7DD3FC][i])));
    }
    final reach = math.sin(t * _tau) * (14 + 10 * energy);
    c.drawPath(_wave(s, s.height * .82 + reach, 7, 1.6, -t * _tau), _fill(_a(0xFFFFFFFF, .9)));
    c.drawPath(_wave(s, s.height * .85 + reach * .5, 8, 1, 2), _fill(_a(0xFFF5DEB3)));
    c.drawPath(_wave(s, s.height * .93, 6, 1.4, 4), _fill(_a(0xFFEBCB94)));
    final sway = math.sin(t * _tau) * .05;
    final root = Offset(s.width * .14, s.height * .98);
    final topP = Offset(s.width * .3 + sway * 200, s.height * .52);
    final trunk = Path()..moveTo(root.dx, root.dy)..quadraticBezierTo(s.width * .12, s.height * .72, topP.dx, topP.dy);
    c.drawPath(trunk, _stroke(_a(0xFF8D6E63), 16));
    c.drawPath(trunk, _stroke(_a(0xFF6D4C41), 4));
    for (var k = 0; k < 7; k++) {
      final a = -math.pi * 1.1 + k / 6 * math.pi * 1.2 + sway * 2;
      final end = topP + Offset(math.cos(a), math.sin(a) * .7 + .35) * 110;
      final mid = topP + Offset(math.cos(a), math.sin(a) * .7 - .25) * 60;
      c.drawPath(
        Path()
          ..moveTo(topP.dx, topP.dy)
          ..quadraticBezierTo(mid.dx, mid.dy - 14, end.dx, end.dy)
          ..quadraticBezierTo(mid.dx, mid.dy + 14, topP.dx, topP.dy),
        _fill(_a(k.isEven ? 0xFF2E9E4F : 0xFF1F7A3A)),
      );
    }
    c.drawCircle(topP.translate(4, 8), 8, _fill(_a(0xFF5D4037)));
    c.drawCircle(topP.translate(-8, 10), 8, _fill(_a(0xFF6D4C41)));
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final o = Offset(p * (s.width + 80) - 40, s.height * (.3 + i * .06));
      final flap = math.sin(t * _tau * 8 + i) * 7;
      c.drawPath(
        Path()
          ..moveTo(o.dx - 18, o.dy + flap)
          ..quadraticBezierTo(o.dx - 9, o.dy - 9, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 9, o.dy - 9, o.dx + 18, o.dy + flap),
        _stroke(_a(0xFF082F49), 3),
      );
    }
  }

  // Pântano: lua esverdeada, árvores secas, água parada com ondulações,
  // taboas, névoa e vaga-lumes.
  void _swamp(Canvas c, Size s) {
    _bg(c, s, const [0xFF0D1408, 0xFF1C2410, 0xFF2A3A14]);
    final moon = Offset(s.width * .28, s.height * .14);
    _glow(c, moon, 180, _a(0xFFC6F56B, .22));
    c.drawCircle(moon, 36, _fill(_a(0xFFE6F7B0, .9)));
    const dark = 0xFF080D04;
    final water = s.height * .86;
    for (var i = 0; i < 3; i++) {
      final x = s.width * (.08 + i * .42);
      final h = s.height * (.5 + _r(i, 1) * .2);
      c.drawPath(Path()..moveTo(x, water)..quadraticBezierTo(x + 10, water - h * .5, x - 6, water - h), _stroke(_a(dark), 12));
      for (var k = 0; k < 5; k++) {
        final o = Offset(x + 2, water - h * (.45 + k * .12));
        final dir = k.isEven ? 1 : -1;
        final len = 50.0 - k * 6;
        c.drawPath(Path()..moveTo(o.dx, o.dy)..quadraticBezierTo(o.dx + dir * len * .6, o.dy - 6, o.dx + dir * len, o.dy - len * .5), _stroke(_a(dark), 4));
        c.drawLine(Offset(o.dx + dir * len * .7, o.dy - len * .25), Offset(o.dx + dir * len * .7, o.dy + 26 + math.sin(t * _tau + k + i) * 5), _stroke(_a(0xFF3C4F1C), 2));
      }
    }
    c.drawRect(Rect.fromLTWH(0, water, s.width, s.height - water), _fill(_a(0xFF16240C)));
    c.drawRect(Rect.fromLTWH(moon.dx - 30, water, 60, s.height - water), _fill(_a(0xFFC6F56B, .12)));
    for (var i = 0; i < 4 + _extra(8); i++) {
      final p = (t * _faster(1, .9) + i / 4) % 1;
      final o = Offset(s.width * (.2 + _r(i, 6) * .6), water + 20 + _r(i, 7) * (s.height - water - 30));
      c.drawOval(Rect.fromCenter(center: o, width: 20 + p * 90, height: 5 + p * 16), _stroke(_a(0xFFA3E635, .5 * (1 - p)), 1.6));
    }
    for (var i = 0; i < 13; i++) {
      final x0 = (i + .3) / 13 * s.width;
      final h = s.height * (.16 + _r(i, 1) * .14);
      final sway = math.sin(t * _tau + i * .8) * 10;
      c.drawPath(Path()..moveTo(x0, s.height)..quadraticBezierTo(x0, s.height - h * .5, x0 + sway, s.height - h), _stroke(_a(0xFF5C7A22), 3.5));
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x0 + sway * .9, s.height - h + 22), width: 11, height: 38), const Radius.circular(6)),
        _fill(_a(0xFF5D3A1A)),
      );
    }
    for (var i = 0; i < 4; i++) {
      final x = ((_r(i, 2) + t) % 1 * 2 - .5) * s.width;
      _glow(c, Offset(x, s.height * (.74 + i * .05)), s.width * .5, _a(0xFFD8F5B0, .14));
    }
    for (var i = 0; i < 14 + _extra(22); i++) {
      final blink = math.max(0.0, math.sin(t * _tau * _faster(3, .6) + i * 2.7));
      final o = Offset(_r(i, 3) * s.width + math.sin(t * _tau + i) * 24, s.height * (.3 + _r(i, 4) * .5));
      _glow(c, o, 16, _a(0xFFB2FF59, .55 * blink));
      c.drawCircle(o, 2.2, _fill(_a(0xFFE9FFB0, blink)));
    }
  }

  // Balões: balões de ar quente coloridos flutuando sobre morros
  // verdes, com nuvens e pássaros.
  void _balloons(Canvas c, Size s) {
    _bg(c, s, const [0xFF8FD3FF, 0xFFC4E8FF, 0xFFFFF3D9]);
    _glow(c, Offset(s.width * .1, s.height * .05), 220, _a(0xFFFFFBE0, .9));
    for (var i = 0; i < 4; i++) {
      final x = ((_r(i, 3) + t) % 1 * 1.7 - .35) * s.width;
      _cloud(c, Offset(x, s.height * (.12 + i * .16)), .9 + _r(i, 4) * .8, _a(0xFFFFFFFF, .9));
    }
    c.drawPath(_wave(s, s.height * .84, 16, .9, 1), _fill(_a(0xFF9AD29A)));
    c.drawPath(_wave(s, s.height * .91, 12, 1.3, 4), _fill(_a(0xFF6DBB78)));
    c.drawPath(_wave(s, s.height * .97, 6, 2, 2), _fill(_a(0xFF4C9F5E)));
    const pairs = [
      [0xFFFF6B6B, 0xFFFFE066],
      [0xFF4D96FF, 0xFFFFFFFF],
      [0xFFFF9F1C, 0xFFE71D36],
      [0xFF9B5DE5, 0xFFFEE440],
      [0xFF2EC4B6, 0xFFFFFFFF],
    ];
    // Balões subindo devagar: cada um percorre a tela de baixo para cima
    // e some antes de voltar por baixo, então o ciclo não dá salto. Antes
    // eles subiam e desciam no mesmo lugar (reverso) e os extras nasciam
    // fora da tela.
    for (var i = 0; i < 7; i++) {
      final p = (_r(i, 5) + t * (.30 + _r(i, 6) * .22)) % 1;
      final r = 22 + _r(i, 2) * 26;
      final o = Offset(
        s.width * (.10 + i * .135) + math.sin(t * _tau + i * 1.7) * 12,
        s.height * (.98 - p * .96),
      );
      final vis = math
          .min(1.0, math.min(p / .10, (1 - p) / .14))
          .clamp(0.0, 1.0);
      if (vis <= .01) continue;
      final top = pairs[i % pairs.length][0];
      final band = pairs[i % pairs.length][1];
      final env = Rect.fromCenter(center: o, width: r * 2, height: r * 2.3);
      final basket = Rect.fromCenter(
        center: o.translate(0, r * 1.75),
        width: r * .5,
        height: r * .36,
      );
      final rope = _stroke(_a(0xFF6B4A2B, vis), 1.4);
      c.drawLine(o.translate(-r * .6, r * .85), basket.topLeft, rope);
      c.drawLine(o.translate(r * .6, r * .85), basket.topRight, rope);
      c.drawOval(env, _fill(_a(top, vis)));
      c.save();
      c.clipPath(Path()..addOval(env));
      c.drawOval(
        Rect.fromCenter(center: o, width: r * 1.2, height: r * 2.3),
        _fill(_a(band, vis)),
      );
      c.drawOval(
        Rect.fromCenter(center: o, width: r * .45, height: r * 2.3),
        _fill(_a(top, vis)),
      );
      c.restore();
      c.drawOval(
        Rect.fromCenter(
          center: o.translate(-r * .45, -r * .55),
          width: r * .3,
          height: r * .5,
        ),
        _fill(_a(0xFFFFFFFF, .45 * vis)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(basket, const Radius.circular(3)),
        _fill(_a(0xFF8D5A2B, vis)),
      );
    }
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final o = Offset(p * (s.width + 80) - 40, s.height * (.34 + i * .1));
      final flap = math.sin(t * _tau * 8 + i) * 6;
      c.drawPath(
        Path()
          ..moveTo(o.dx - 14, o.dy + flap)
          ..quadraticBezierTo(o.dx - 7, o.dy - 7, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 7, o.dy - 7, o.dx + 14, o.dy + flap),
        _stroke(_a(0xFF12324A), 2.5),
      );
    }
  }

  // Natal: noite de neve, pinheiro com pisca-pisca e presentes.
  void _christmas(Canvas c, Size s) {
    _bg(c, s, [0xFF1F0A1C, 0xFF4A1020, 0xFF6B1B2A]);
    _stars(c, s, 34, .5, _a(0xFFFFE9C7, .9));
    c.drawPath(
      _wave(s, s.height * .80, 16, .9, .6),
      _fill(_a(0xFFD9C4CF, .55)),
    );
    final snow = _wave(s, s.height * .87, 12, 1.2, 2.4);
    // O pinheiro, em quatro andares.
    final cx = s.width * .7, base = s.height * .88;
    final h = s.height * .46, w = math.min(s.width * .56, h * .8);
    c.drawRect(
      Rect.fromCenter(
          center: Offset(cx, base - 6), width: w * .12, height: h * .16),
      _fill(_a(0xFF5B3A2A)),
    );
    for (var i = 0; i < 4; i++) {
      final y = base - h * (.06 + i * .21);
      final half = w / 2 * (1 - i * .2);
      final tier = Path()
        ..moveTo(cx - half, y)
        ..quadraticBezierTo(cx, y + 14, cx + half, y)
        ..lineTo(cx, y - h * .33)
        ..close();
      c.drawPath(tier, _fill(_a(i.isEven ? 0xFF1F5B3E : 0xFF266B49)));
      // Cordão de luzes de cada andar, piscando devagar em revezamento.
      const bulbs = [0xFFFFC857, 0xFFFF6B6B, 0xFF6FD3FF, 0xFFA6F27B];
      final n = 6 - i;
      for (var k = 0; k < n; k++) {
        final u = (k + .5) / n;
        final o = Offset(
          cx - half * .84 + half * 1.68 * u,
          y - 9 + math.sin(u * math.pi) * 11,
        );
        final lit = .45 +
            .55 * (.5 + .5 * math.sin(t * _tau * 5 + (k + i) * _tau / 3));
        final color = bulbs[(k + i) % bulbs.length];
        _glow(c, o, 13, _a(color, .55 * lit));
        c.drawCircle(o, 3.4, _fill(_a(color, .55 + .45 * lit)));
      }
    }
    final top = Offset(cx, base - h * 1.03);
    _glow(c, top, 40, _a(0xFFFFE08A, .5 + .12 * math.sin(t * _tau * 2)));
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 13.0 : 5.6;
      final v = -math.pi / 2 + i * math.pi / 5;
      final p = top + Offset(math.cos(v), math.sin(v)) * r;
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    c.drawPath(star..close(), _fill(_a(0xFFFFD75E)));
    c.drawPath(snow, _fill(_a(0xFFF7EEF2, .92)));
    for (var i = 0; i < 3; i++) {
      final box = Rect.fromLTWH(
        s.width * (.10 + i * .15),
        s.height * .875 - (i == 1 ? 40 : 28),
        i == 1 ? 38 : 34,
        i == 1 ? 40 : 28,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(3)),
        _fill(_a(const [0xFF2F8F6B, 0xFFE5484D, 0xFF4C8DFF][i])),
      );
      final ribbon = _stroke(_a(0xFFFFE9C7), 3.4);
      c.drawLine(box.topCenter, box.bottomCenter, ribbon);
      c.drawLine(box.centerLeft, box.centerRight, ribbon);
      for (final side in [-1.0, 1.0]) {
        c.drawOval(
          Rect.fromCenter(
              center: box.topCenter.translate(side * 5.5, -4),
              width: 10,
              height: 7),
          _stroke(_a(0xFFFFE9C7), 2.4),
        );
      }
    }
    final flakes = 38 + _extra(38);
    for (var i = 0; i < flakes; i++) {
      final p = (_r(i, 1) + t * (1 + i % 2)) % 1;
      c.drawCircle(
        Offset(
          _r(i, 2) * s.width + math.sin(t * _tau * 2 + i) * 9,
          p * (s.height + 20) - 10,
        ),
        1.3 + _r(i, 3) * 2.1,
        _fill(_a(0xFFFFFFFF, .85)),
      );
    }
  }

  // Festa Junina: céu de São João, varais de bandeirinha e a fogueira.
  void _juneFest(Canvas c, Size s) {
    _bg(c, s, [0xFF0B1433, 0xFF1D2C5E, 0xFF5B3558]);
    _stars(c, s, 40, .6, _a(0xFFFFF1CF, .9));
    c.drawPath(
      _wave(s, s.height * .78, 20, .8, 1.1),
      _fill(_a(0xFF16203F)),
    );
    // Casinha com a janela acesa.
    final hx = s.width * .16, hy = s.height * .80;
    c.drawRect(Rect.fromLTWH(hx - 34, hy - 44, 68, 48), _fill(_a(0xFF7A4A3A)));
    c.drawPath(
      Path()
        ..moveTo(hx - 44, hy - 42)
        ..lineTo(hx, hy - 74)
        ..lineTo(hx + 44, hy - 42)
        ..close(),
      _fill(_a(0xFFB5533C)),
    );
    c.drawRect(Rect.fromLTWH(hx - 24, hy - 32, 17, 17), _fill(_a(0xFFFFD778)));
    c.drawRect(Rect.fromLTWH(hx + 6, hy - 32, 17, 36), _fill(_a(0xFF4B2A22)));
    c.drawPath(
      _wave(s, s.height * .84, 10, 1.1, 3),
      _fill(_a(0xFF3A2434)),
    );
    // Varais: a corda faz barriga e cada bandeirinha balança.
    const flags = [0xFFFF5D5D, 0xFFFFC93C, 0xFF3EC1D3, 0xFF7BD66B, 0xFFFF9F1C, 0xFFF277B5];
    for (var row = 0; row < 3; row++) {
      final y0 = s.height * (.07 + row * .13), sag = 26.0 + row * 8;
      Offset at(double u) => Offset(
            u * s.width,
            y0 +
                (row.isEven ? u * 26 : (1 - u) * 26) +
                math.sin(u * math.pi) * sag,
          );
      final rope = Path()..moveTo(0, at(0).dy);
      for (var i = 1; i <= 24; i++) {
        rope.lineTo(at(i / 24).dx, at(i / 24).dy);
      }
      c.drawPath(rope, _stroke(_a(0xFFE9D8B4, .8), 1.6));
      final n = (s.width / 38).round().clamp(6, 40);
      for (var i = 0; i < n; i++) {
        final o = at((i + .5) / n);
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(math.sin(t * _tau * 2 + i * .8 + row) * .13);
        c.drawPath(
          Path()
            ..moveTo(-10, 0)
            ..lineTo(10, 0)
            ..lineTo(10, 27)
            ..lineTo(0, 18)
            ..lineTo(-10, 27)
            ..close(),
          _fill(_a(flags[(i + row * 2) % flags.length])),
        );
        c.restore();
      }
    }
    // Fogueira: toras cruzadas e línguas de fogo.
    final f = Offset(s.width * .66, s.height * .875);
    _glow(c, f.translate(0, -40),
        150 + math.sin(t * _tau * 7) * 8, _a(0xFFFF8A2A, .42));
    for (final (color, k) in [
      (0xFFFF5A1F, 1.0),
      (0xFFFFA62B, .7),
      (0xFFFFE27A, .4),
    ]) {
      final fire = Path()..moveTo(f.dx - 40 * k, f.dy - 8);
      for (var i = 0; i < 5; i++) {
        final tall = (56 + 40 * (1 - (i - 2).abs() / 2.6)) *
            k *
            (1 + .16 * math.sin(t * _tau * (6 + i % 3) + i * 2 + k * 5));
        final x = f.dx + (-32 + i * 16) * k;
        fire
          ..quadraticBezierTo(x - 9 * k, f.dy - tall * .5, x, f.dy - tall)
          ..quadraticBezierTo(
              x + 5 * k, f.dy - tall * .5, x + 8 * k, f.dy - 18 * k);
      }
      fire
        ..lineTo(f.dx + 40 * k, f.dy - 8)
        ..close();
      c.drawPath(fire, _fill(_a(color, .92)));
    }
    for (final side in [-1.0, 1.0]) {
      c.drawLine(f.translate(-46 * side, 6), f.translate(46 * side, -12),
          _stroke(_a(0xFF6B4027), 13));
      c.drawLine(f.translate(-44 * side, 5), f.translate(44 * side, -12),
          _stroke(_a(0xFF8F5A38), 5));
    }
    final sparks = 16 + _extra(20);
    for (var i = 0; i < sparks; i++) {
      final p = (_r(i, 4) + t * (2 + i % 2)) % 1;
      c.drawCircle(
        Offset(
          f.dx + (_r(i, 5) - .5) * 70 + math.sin(p * 9 + i) * 13,
          f.dy - 60 - p * s.height * .36,
        ),
        1 + _r(i, 6) * 1.7,
        _fill(_a(0xFFFFC46B, (1 - p) * .95)),
      );
    }
  }

  // Jardim: sol, canteiro balançando e borboletas passeando.
  void _garden(Canvas c, Size s) {
    _bg(c, s, [0xFFCDEBF5, 0xFFE9F6E4, 0xFFF6F3D2]);
    final sun = Offset(s.width * .82, s.height * .13);
    _glow(c, sun, 130, _a(0xFFFFE58A, .8));
    c.drawCircle(sun, 34, _fill(_a(0xFFFFDC66)));
    for (var i = 0; i < 2; i++) {
      final p = (t + i * .5) % 1;
      _cloud(c, Offset(p * (s.width + 200) - 100, s.height * (.12 + i * .11)),
          .8 + i * .2, _a(0xFFFFFFFF, .8));
    }
    c.drawPath(_wave(s, s.height * .70, 24, .8, .4), _fill(_a(0xFFBFE3A0)));
    c.drawPath(_wave(s, s.height * .79, 16, 1.1, 2), _fill(_a(0xFF9BD07C)));
    // Cerquinha.
    final fence = _fill(_a(0xFFFFFFFF, .9));
    for (var x = 8.0; x < s.width; x += 30) {
      c.drawPath(
        Path()
          ..moveTo(x, s.height * .80)
          ..lineTo(x, s.height * .80 - 40)
          ..lineTo(x + 7, s.height * .80 - 49)
          ..lineTo(x + 14, s.height * .80 - 40)
          ..lineTo(x + 14, s.height * .80)
          ..close(),
        fence,
      );
    }
    c.drawRect(
        Rect.fromLTWH(0, s.height * .80 - 32, s.width, 7), fence);
    c.drawPath(_wave(s, s.height * .845, 9, 1.4, 1), _fill(_a(0xFF74B85A)));
    const petals = [0xFFF06595, 0xFFFFA94D, 0xFF9775FA, 0xFFFF6B6B, 0xFFFFFFFF];
    final flowers = (s.width / 30).round().clamp(8, 40);
    for (var i = 0; i < flowers; i++) {
      final x = (i + .2 + _r(i, 1) * .6) * s.width / flowers;
      final base = s.height * (.90 + _r(i, 2) * .09);
      final tall = 46 + _r(i, 3) * 48;
      final bend = math.sin(t * _tau * 2 + i * 1.3) * 7;
      final head = Offset(x + bend, base - tall);
      c.drawPath(
        Path()
          ..moveTo(x, base + 20)
          ..quadraticBezierTo(x, base - tall * .5, head.dx, head.dy),
        _stroke(_a(0xFF3F8F46), 3),
      );
      c.drawOval(
        Rect.fromCenter(
            center: Offset(x + 7, base - tall * .32), width: 15, height: 7),
        _fill(_a(0xFF4FA455)),
      );
      final r = 6.5 + _r(i, 4) * 3.5;
      for (var k = 0; k < 6; k++) {
        final v = k * _tau / 6 + i;
        c.drawCircle(
          head + Offset(math.cos(v), math.sin(v)) * r,
          r * .72,
          _fill(_a(petals[i % petals.length])),
        );
      }
      c.drawCircle(head, r * .62, _fill(_a(0xFFFFD43B)));
    }
    final wings = 4 + _extra(3);
    for (var i = 0; i < wings; i++) {
      // Voltas inteiras no ciclo: o voo fecha sem pulo.
      final v = t * _tau + i * 1.9;
      final o = Offset(
        s.width * (.5 + .4 * math.sin(v * (1 + i % 2) + i)),
        s.height * (.42 + .07 * i + .09 * math.sin(v * 2 + i * 2.4)),
      );
      final open = .35 + .65 * math.sin(t * _tau * 22 + i).abs();
      final color = const [0xFFFF922B, 0xFF4DABF7, 0xFFE64980, 0xFF9775FA][i % 4];
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(math.sin(v) * .3);
      for (final side in [-1.0, 1.0]) {
        c.drawOval(
          Rect.fromCenter(
              center: Offset(side * 8 * open, -5), width: 15 * open, height: 17),
          _fill(_a(color)),
        );
        c.drawOval(
          Rect.fromCenter(
              center: Offset(side * 6 * open, 6), width: 11 * open, height: 12),
          _fill(_a(color, .75)),
        );
      }
      c.drawLine(const Offset(0, -9), const Offset(0, 9),
          _stroke(_a(0xFF3B2F2F), 2.6));
      c.restore();
    }
  }

  /// Um cogumelo com o pé em [o]; [glow] acende o chapéu.
  void _mushroom(Canvas c, Offset o, double r, int cap, double glow) {
    if (glow > 0) _glow(c, o.translate(0, -r * 1.3), r * 2.6, _a(cap, .42 * glow));
    c.drawPath(
      Path()
        ..moveTo(o.dx - r * .24, o.dy - r * 1.1)
        ..quadraticBezierTo(o.dx - r * .16, o.dy - r * .4, o.dx - r * .36, o.dy)
        ..lineTo(o.dx + r * .36, o.dy)
        ..quadraticBezierTo(
            o.dx + r * .16, o.dy - r * .4, o.dx + r * .24, o.dy - r * 1.1)
        ..close(),
      _fill(_a(0xFFE9E2CF)),
    );
    final top = Path()
      ..moveTo(o.dx - r, o.dy - r * .95)
      ..cubicTo(o.dx - r * .95, o.dy - r * 2.25, o.dx + r * .95,
          o.dy - r * 2.25, o.dx + r, o.dy - r * .95)
      ..quadraticBezierTo(o.dx, o.dy - r * .7, o.dx - r, o.dy - r * .95);
    c.drawPath(top, _fill(_a(cap)));
    for (final (x, y, k) in [(-.45, -1.35, .17), (.12, -1.62, .2), (.55, -1.22, .14)]) {
      c.drawOval(
        Rect.fromCenter(
            center: o.translate(x * r, y * r), width: k * r * 2, height: k * r * 1.6),
        _fill(_a(0xFFFFFFFF, .75)),
      );
    }
  }

  // Cogumelos: troncos na névoa, cogumelos que respiram luz e esporos.
  void _mushrooms(Canvas c, Size s) {
    _bg(c, s, [0xFF0B1F24, 0xFF14363A, 0xFF1D4A43]);
    _glow(c, Offset(s.width * .5, s.height * .42), s.width * .8, _a(0xFF7CF2C4, .13));
    for (var layer = 0; layer < 2; layer++) {
      final n = 5 + layer;
      for (var i = 0; i < n; i++) {
        final x = (i + _r(i, 20 + layer) * .7) * s.width / (n - 1) - 14;
        final w = 20.0 + layer * 12 + _r(i, 22) * 14;
        c.drawPath(
          Path()
            ..moveTo(x, -10)
            ..quadraticBezierTo(x + w * .2, s.height * .5, x - w * .5, s.height * .9)
            ..lineTo(x + w * 1.6, s.height * .9)
            ..quadraticBezierTo(x + w * .85, s.height * .5, x + w, -10)
            ..close(),
          _fill(_a(layer == 0 ? 0xFF1B4244 : 0xFF0F2B2E)),
        );
      }
      c.drawPath(
        _wave(s, s.height * (.80 + layer * .06), 12, 1.1 + layer * .4, 1.0 + layer),
        _fill(_a(layer == 0 ? 0xFF163A38 : 0xFF0D2726)),
      );
    }
    const caps = [0xFF7CF2C4, 0xFFFF7EB6, 0xFF8FB8FF, 0xFFFFB86B];
    for (var i = 0; i < 7; i++) {
      final breath = .5 + .5 * math.sin(t * _tau * 2 + i * 1.7);
      _mushroom(
        c,
        Offset(s.width * (.07 + i * .145), s.height * (.90 + (i % 3) * .035)),
        15 + _r(i, 24) * 19,
        caps[i % 4],
        .35 + .65 * breath,
      );
    }
    final spores = 26 + _extra(26);
    for (var i = 0; i < spores; i++) {
      final p = (_r(i, 25) + t * (1 + i % 2)) % 1;
      final o = Offset(
        _r(i, 26) * s.width + math.sin(t * _tau * 2 + i) * 13,
        s.height * (.95 - p * .85),
      );
      final fade = math.sin(p * math.pi);
      _glow(c, o, 7, _a(caps[i % 4], .5 * fade));
      c.drawCircle(o, 1.2 + _r(i, 27), _fill(_a(0xFFF2FFF9, .9 * fade)));
    }
  }

  /// Acácia de copa chata, com o pé em [o].
  void _acacia(Canvas c, Offset o, double h, Color color) {
    final wood = _stroke(color, h * .05);
    c.drawLine(o, o.translate(h * .03, -h * .6), wood);
    for (final (x, y) in [(-.32, -.82), (.05, -.88), (.4, -.8)]) {
      c.drawLine(o.translate(h * .02, -h * .5), o.translate(x * h, y * h),
          _stroke(color, h * .032));
    }
    for (final (x, y, w) in [(-.26, -.86, .62), (.28, -.84, .66), (.02, -.96, .74)]) {
      c.drawOval(
        Rect.fromCenter(
            center: o.translate(x * h, y * h), width: w * h, height: h * .17),
        _fill(color),
      );
    }
  }

  /// Girafa em silhueta; [bend] balança o pescoço.
  void _giraffe(Canvas c, Offset o, double h, Color color, double bend) {
    final neck = o.translate(h * .52 + bend, -h * .95);
    for (final x in [0.0, .07, .27, .34]) {
      c.drawLine(o.translate(x * h, 0), o.translate(x * h, -h * .4),
          _stroke(color, h * .042));
    }
    c.drawOval(
      Rect.fromCenter(
          center: o.translate(h * .17, -h * .44), width: h * .48, height: h * .2),
      _fill(color),
    );
    c.drawLine(o.translate(h * .32, -h * .46), neck, _stroke(color, h * .08));
    c.drawOval(
      Rect.fromCenter(
          center: neck.translate(h * .06, h * .01), width: h * .2, height: h * .085),
      _fill(color),
    );
    c.drawLine(neck, neck.translate(-h * .01, -h * .09), _stroke(color, h * .022));
    c.drawLine(o.translate(-h * .06, -h * .46), o.translate(-h * .1, -h * .28),
        _stroke(color, h * .02));
  }

  // Savana: sol enorme no horizonte, acácias, girafas e capim no vento.
  void _savanna(Canvas c, Size s) {
    _bg(c, s, [0xFF7A2413, 0xFFD9541E, 0xFFFFA32E, 0xFFFFCE6B]);
    final sun = Offset(s.width * .5, s.height * .56);
    _glow(c, sun, s.width * .75, _a(0xFFFFE08A, .55));
    c.drawCircle(sun, s.width * .27, _fill(_a(0xFFFFE9A8)));
    c.drawCircle(sun, s.width * .235, _fill(_a(0xFFFFF4CC)));
    // Bando de pássaros atravessando o céu uma vez por ciclo.
    for (var i = 0; i < 5; i++) {
      final o = Offset(
        ((t + .1) % 1) * (s.width + 180) - 60 - (i - 2).abs() * 20,
        s.height * .2 + (i - 2) * 13 + math.sin(t * _tau * 2 + i) * 4,
      );
      final flap = math.sin(t * _tau * 16 + i) * 5;
      c.drawPath(
        Path()
          ..moveTo(o.dx - 9, o.dy - 3 + flap)
          ..quadraticBezierTo(o.dx - 4, o.dy - 5, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 4, o.dy - 5, o.dx + 9, o.dy - 3 + flap),
        _stroke(_a(0xFF4A1A0C), 2.2),
      );
    }
    c.drawPath(_wave(s, s.height * .70, 9, .8, .3), _fill(_a(0xFFB5531F)));
    _acacia(c, Offset(s.width * .16, s.height * .72), s.height * .15, _a(0xFF7A3212));
    c.drawPath(_wave(s, s.height * .76, 10, 1.1, 2.2), _fill(_a(0xFF7F3514)));
    _giraffe(c, Offset(s.width * .30, s.height * .79), s.height * .16,
        _a(0xFF47200F), math.sin(t * _tau) * 5);
    _giraffe(c, Offset(s.width * .13, s.height * .80), s.height * .105,
        _a(0xFF47200F), math.sin(t * _tau + 1.4) * 3);
    _acacia(c, Offset(s.width * .82, s.height * .84), s.height * .3, _a(0xFF3A180A));
    c.drawPath(_wave(s, s.height * .85, 8, 1.3, 4), _fill(_a(0xFF3A180A)));
    final blades = (s.width / 7).round().clamp(20, 160);
    for (var i = 0; i < blades; i++) {
      final x = i * s.width / blades;
      final base = s.height * (.88 + _r(i, 30) * .03);
      final tall = 14 + _r(i, 31) * 24;
      c.drawPath(
        Path()
          ..moveTo(x, base)
          ..quadraticBezierTo(x + 2, base - tall * .6,
              x + 6 + math.sin(t * _tau * 2 + x * .02) * 7, base - tall),
        _stroke(_a(i.isEven ? 0xFF572610 : 0xFF2A1006), 2.4),
      );
    }
  }

  // Vinil: quarto à noite, com a janela, a vitrola girando e notas no ar.
  void _vinyl(Canvas c, Size s) {
    _bg(c, s, [0xFF221B38, 0xFF2F2650, 0xFF3D2F5C]);
    final win = Rect.fromLTWH(s.width * .1, s.height * .1, s.width * .44, s.height * .27);
    final frame = RRect.fromRectAndRadius(win, const Radius.circular(10));
    c.drawRRect(frame, _fill(_a(0xFF17213F)));
    c.save();
    c.clipRRect(frame);
    c.drawCircle(win.topRight.translate(-34, 38), 17, _fill(_a(0xFFFFE6B8)));
    for (var i = 0; i < 6; i++) {
      final h = win.height * (.2 + _r(i, 40) * .36), w = win.width / 6;
      final b = Rect.fromLTWH(win.left + i * w, win.bottom - h, w - 2, h);
      c.drawRect(b, _fill(_a(0xFF0F1730)));
      for (var k = 0; k < 4; k++) {
        if (_r(i * 7 + k, 41) < .45) continue;
        final on = math.sin(t * _tau + i + k * 2) > -.8;
        c.drawRect(
          Rect.fromLTWH(b.left + 5 + (k % 2) * w * .4, b.top + 7 + (k ~/ 2) * 12, 4, 5),
          _fill(_a(0xFFFFC46B, on ? .85 : .2)),
        );
      }
    }
    c.restore();
    final bar = _stroke(_a(0xFF5A4B80), 5);
    c.drawRRect(frame, bar);
    c.drawLine(win.topCenter, win.bottomCenter, bar);
    // Prateleira com discos e uma plantinha.
    final shelf = s.height * .53;
    c.drawRect(Rect.fromLTWH(s.width * .5, shelf, s.width * .5, 8), _fill(_a(0xFF7A5570)));
    const spines = [0xFFFF9E7A, 0xFF6FC3C0, 0xFFF2C14E, 0xFFB58CFF, 0xFFE56B8C];
    for (var i = 0; i < 11; i++) {
      final h = 46 + _r(i, 42) * 12;
      c.drawRect(Rect.fromLTWH(s.width * .56 + i * 9, shelf - h, 7.5, h),
          _fill(_a(spines[i % 5], .85)));
    }
    final pot = Offset(s.width * .93, shelf);
    for (var i = 0; i < 5; i++) {
      final v = -2.4 + i * .42 + math.sin(t * _tau + i) * .05;
      c.drawPath(
        Path()
          ..moveTo(pot.dx, pot.dy - 18)
          ..quadraticBezierTo(pot.dx + math.cos(v) * 14, pot.dy - 44,
              pot.dx + math.cos(v) * 32, pot.dy - 20 + math.sin(v) * 36),
        _stroke(_a(0xFF62B58F), 5),
      );
    }
    c.drawRect(Rect.fromLTWH(pot.dx - 10, pot.dy - 20, 20, 20), _fill(_a(0xFFFF9E7A)));
    // Vitrola.
    final o = Offset(s.width * .42, s.height * .80);
    final r = math.min(s.width * .30, s.height * .15);
    _glow(c, o, r * 2.2, _a(0xFFFF9E7A, .2));
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(o.dx - r * 1.25, o.dy - r * 1.18, o.dx + r * 1.85, o.dy + r * 1.22),
        const Radius.circular(16),
      ),
      _fill(_a(0xFF8A5A48)),
    );
    c.drawCircle(o, r, _fill(_a(0xFF15111F)));
    for (var i = 1; i < 6; i++) {
      c.drawCircle(o, r * (.42 + i * .1), _stroke(_a(0xFF3B3350), 1.2));
    }
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(t * _tau * 6);
    for (final v in [.3, .3 + math.pi]) {
      c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * .74), v, .5, false,
          _stroke(_a(0xFFFFFFFF, .17), r * .34)..strokeCap = StrokeCap.butt);
    }
    c.drawCircle(Offset.zero, r * .34, _fill(_a(0xFFFF9E7A)));
    c.drawCircle(Offset(r * .19, 0), r * .06, _fill(_a(0xFFFFF0E0)));
    c.restore();
    c.drawCircle(o, r * .05, _fill(_a(0xFFF8EFFF)));
    final arm = o.translate(r * 1.5, -r * .82);
    final needle = o.translate(r * .72 + math.sin(t * _tau * 6) * 1.2, r * .34);
    c.drawPath(
      Path()
        ..moveTo(arm.dx, arm.dy)
        ..lineTo(arm.dx - 2, o.dy + r * .1)
        ..lineTo(needle.dx, needle.dy),
      _stroke(_a(0xFFE6DDF3), 4.4),
    );
    c.drawCircle(arm, 9, _fill(_a(0xFFE6DDF3)));
    final notes = 5 + _extra(5);
    for (var i = 0; i < notes; i++) {
      final p = (t + i / notes) % 1;
      final n = Offset(
        o.dx + r * .4 + math.sin(p * 7 + i * 2) * 26 + (i % 3 - 1) * 26,
        o.dy - r * 1.1 - p * s.height * .5,
      );
      final color = _a(spines[i % 5], math.sin(p * math.pi) * .95);
      c.drawOval(Rect.fromCenter(center: n, width: 11, height: 8), _fill(color));
      c.drawLine(n.translate(4.6, 0), n.translate(4.6, -21), _stroke(color, 2.2));
      if (i.isEven) {
        c.drawLine(n.translate(4.6, -21), n.translate(13, -16), _stroke(color, 3));
      }
    }
  }

  // Mapa do Tesouro: pergaminho com ilhas, rota pontilhada, navio e bússola.
  void _treasure(Canvas c, Size s) {
    _bg(c, s, [0xFFF3E3BC, 0xFFEBD8AE, 0xFFDCC28E]);
    for (var i = 0; i < 16; i++) {
      c.drawCircle(
        Offset(_r(i, 50) * s.width, _r(i, 51) * s.height),
        14 + _r(i, 52) * 40,
        _fill(_a(0xFFC9A76A, .13)),
      );
    }
    final ink = _a(0xFF7A5630);
    for (var i = 1; i < 6; i++) {
      final fold = _stroke(_a(0xFFA9824A, .22), 1.2);
      c.drawLine(Offset(0, s.height * i / 6), Offset(s.width, s.height * i / 6), fold);
      if (i < 4) {
        c.drawLine(Offset(s.width * i / 4, 0), Offset(s.width * i / 4, s.height), fold);
      }
    }
    // Ondinhas do mar.
    for (var i = 0; i < 18; i++) {
      final o = Offset(
        _r(i, 53) * s.width + math.sin(t * _tau * 2 + i) * 5,
        _r(i, 54) * s.height,
      );
      c.drawPath(
        Path()
          ..moveTo(o.dx - 11, o.dy)
          ..quadraticBezierTo(o.dx - 5, o.dy - 7, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 5, o.dy - 7, o.dx + 11, o.dy),
        _stroke(_a(0xFF7A9A94, .6), 1.8),
      );
    }
    void island(Offset o, double w, int seed) {
      final p = Path();
      for (var i = 0; i <= 14; i++) {
        final v = i / 14 * _tau;
        final k = 1 + (_r(i % 14, seed) - .5) * .34;
        final q = o + Offset(math.cos(v) * w * k, math.sin(v) * w * .58 * k);
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p..close(), _fill(_a(0xFFC9B26B)));
      c.drawPath(p, _stroke(ink, 2.4));
    }

    final a = Offset(s.width * .24, s.height * .84);
    final x = Offset(s.width * .74, s.height * .33);
    island(a, s.width * .19, 55);
    island(x, s.width * .22, 56);
    island(Offset(s.width * .16, s.height * .47), s.width * .1, 57);
    for (final (dx, h) in [(-.09, 34.0), (.02, 46.0), (.1, 30.0)]) {
      final m = x.translate(dx * s.width, -4);
      c.drawPath(
        Path()
          ..moveTo(m.dx - h * .55, m.dy)
          ..lineTo(m.dx, m.dy - h)
          ..lineTo(m.dx + h * .55, m.dy),
        _stroke(ink, 2.4),
      );
    }
    final palm = a.translate(-s.width * .06, 2);
    c.drawPath(
      Path()
        ..moveTo(palm.dx, palm.dy)
        ..quadraticBezierTo(palm.dx + 3, palm.dy - 24, palm.dx + 11, palm.dy - 40),
      _stroke(ink, 3.4),
    );
    for (var i = 0; i < 5; i++) {
      final v = -2.9 + i * .68 + math.sin(t * _tau * 2 + i) * .06;
      c.drawLine(palm.translate(11, -40),
          palm.translate(11 + math.cos(v) * 20, -40 + math.sin(v) * 15), _stroke(_a(0xFF6E8240), 4));
    }
    // A rota até o X, e o navio que vai e volta por ela.
    Offset route(double u) {
      final p1 = Offset(s.width * .95, s.height * .78);
      final p2 = Offset(s.width * .28, s.height * .60);
      final v = 1 - u;
      return a.translate(s.width * .16, -16) * (v * v * v) +
          p1 * (3 * v * v * u) +
          p2 * (3 * v * u * u) +
          x.translate(-6, 24) * (u * u * u);
    }

    for (var i = 0; i < 30; i++) {
      c.drawLine(route(i / 30), route((i + .55) / 30), _stroke(_a(0xFFA93424), 3.4));
    }
    final cross = _stroke(_a(0xFFA93424), 6.5);
    final mark = x.translate(4, 25);
    c.drawLine(mark.translate(-11, -9), mark.translate(11, 9), cross);
    c.drawLine(mark.translate(11, -9), mark.translate(-11, 9), cross);
    final go = .5 - .5 * math.cos(t * _tau);
    final ship = route(.12 + go * .7);
    c.save();
    c.translate(ship.dx, ship.dy);
    c.rotate(math.sin(t * _tau * 5) * .08);
    c.drawPath(
      Path()
        ..moveTo(-23, 0)
        ..lineTo(23, 0)
        ..quadraticBezierTo(17, 15, 9, 15)
        ..lineTo(-12, 15)
        ..quadraticBezierTo(-20, 12, -23, 0),
      _fill(_a(0xFF6B4526)),
    );
    c.drawLine(const Offset(0, 0), const Offset(0, -38), _stroke(_a(0xFF6B4526), 3));
    c.drawPath(
      Path()
        ..moveTo(2, -36)
        ..quadraticBezierTo(24, -22, 2, -5)
        ..close(),
      _fill(_a(0xFFFFFBEF)),
    );
    c.drawPath(
      Path()
        ..moveTo(-2, -32)
        ..quadraticBezierTo(-19, -20, -2, -7)
        ..close(),
      _fill(_a(0xFFF3E6C8)),
    );
    c.restore();
    // Rosa dos ventos: o ponteiro procura o norte.
    final rose = Offset(s.width * .21, s.height * .17);
    final rr = s.width * .125;
    c.drawCircle(rose, rr, _stroke(ink, 2.4));
    c.drawCircle(rose, rr * .82, _stroke(_a(0xFF7A5630, .5), 1.2));
    for (var i = 0; i < 8; i++) {
      final v = i * _tau / 8, long = i.isEven ? .78 : .46;
      c.drawPath(
        Path()
          ..moveTo(rose.dx + math.cos(v) * rr * long, rose.dy + math.sin(v) * rr * long)
          ..lineTo(rose.dx + math.cos(v + .8) * rr * .15, rose.dy + math.sin(v + .8) * rr * .15)
          ..lineTo(rose.dx + math.cos(v - .8) * rr * .15, rose.dy + math.sin(v - .8) * rr * .15)
          ..close(),
        _fill(_a(0xFFB08A50)),
      );
    }
    c.save();
    c.translate(rose.dx, rose.dy);
    c.rotate(math.sin(t * _tau * 2) * .28 + math.sin(t * _tau * 5) * .08);
    for (final (dir, color) in [(-1.0, 0xFFA93424), (1.0, 0xFF3D2A14)]) {
      c.drawPath(
        Path()
          ..moveTo(0, dir * rr * .74)
          ..lineTo(rr * .13, 0)
          ..lineTo(-rr * .13, 0)
          ..close(),
        _fill(_a(color)),
      );
    }
    c.restore();
  }

  // Origami: montanhas de papel dobrado, sol, nuvens e tsurus voando.
  void _origami(Canvas c, Size s) {
    _bg(c, s, [0xFFDDE6F6, 0xFFEFF2FA, 0xFFFDF1E9]);
    final sun = Offset(s.width * .74, s.height * .2);
    final sr = s.width * .13;
    for (var i = 0; i < 8; i++) {
      final v = i * _tau / 8 + .2, w = (i + 1) * _tau / 8 + .2;
      c.drawPath(
        Path()
          ..moveTo(sun.dx, sun.dy)
          ..lineTo(sun.dx + math.cos(v) * sr, sun.dy + math.sin(v) * sr)
          ..lineTo(sun.dx + math.cos(w) * sr, sun.dy + math.sin(w) * sr)
          ..close(),
        _fill(_a(const [0xFFF26B4A, 0xFFE8552F, 0xFFD9431E, 0xFFEE6340][i % 4])),
      );
    }
    // Nuvens facetadas, uma volta por ciclo.
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      final o = Offset(p * (s.width + 160) - 80, s.height * (.12 + i * .13));
      for (final (dx, w, h, color) in [
        (-26.0, 52.0, 24.0, 0xFFFFFFFF),
        (4.0, 56.0, 36.0, 0xFFF1F4FB),
        (32.0, 44.0, 22.0, 0xFFE3E9F5),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(o.dx + dx - w / 2, o.dy)
            ..lineTo(o.dx + dx - w * .1, o.dy - h)
            ..lineTo(o.dx + dx + w / 2, o.dy)
            ..close(),
          _fill(_a(color)),
        );
      }
    }
    // Três serras; cada pico tem a face clara e a face na sombra.
    const tones = [
      [0xFFC5D2EC, 0xFFAFC0E2],
      [0xFF94ABD8, 0xFF7C96CB],
      [0xFF5F7CB8, 0xFF4A67A5],
    ];
    for (var layer = 0; layer < 3; layer++) {
      final base = s.height * (.74 + layer * .13);
      final n = 4 + layer;
      final w = s.width / (n - 1.4);
      for (var i = -1; i <= n; i++) {
        final x = (i + layer * .35) * w * .82;
        final h = s.height * (.13 + _r(i + 9, 60 + layer) * .09);
        final peak = Offset(x + w * .06, base - h);
        final foot = Offset(x + w * .18, base);
        c.drawPath(
          Path()
            ..moveTo(x - w * .6, base)
            ..lineTo(peak.dx, peak.dy)
            ..lineTo(foot.dx, foot.dy)
            ..close(),
          _fill(_a(tones[layer][0])),
        );
        c.drawPath(
          Path()
            ..moveTo(peak.dx, peak.dy)
            ..lineTo(x + w * .6, base)
            ..lineTo(foot.dx, foot.dy)
            ..close(),
          _fill(_a(tones[layer][1])),
        );
      }
      c.drawRect(Rect.fromLTRB(0, base - 1, s.width, s.height),
          _fill(_a(tones[layer][1])));
    }
    const paper = [
      [0xFFFF8A65, 0xFFD9431E, 0xFFFFB199],
      [0xFFFFFFFF, 0xFFCBD5EA, 0xFFF1F4FB],
      [0xFFFFD166, 0xFFE0A92E, 0xFFFFE39C],
    ];
    final cranes = 3 + _extra(2);
    for (var i = 0; i < cranes; i++) {
      final p = (t + i * .31) % 1;
      final o = Offset(
        p * (s.width + 140) - 70,
        s.height * (.36 + (i % 3) * .1) + math.sin(t * _tau * 2 + i * 2) * 14,
      );
      final k = 1.0 - (i % 3) * .16;
      final flap = math.sin(t * _tau * 9 + i * 2) * 20 * k;
      final tone = paper[i % 3];
      void tri(List<double> v, int color) => c.drawPath(
            Path()
              ..moveTo(o.dx + v[0] * k, o.dy + v[1] * k)
              ..lineTo(o.dx + v[2] * k, o.dy + v[3] * k)
              ..lineTo(o.dx + v[4] * k, o.dy + v[5] * k)
              ..close(),
            _fill(_a(color)),
          );
      tri([-4, 0, -14, -22 - flap / k, 12, 2], tone[1]);
      tri([-10, 4, -36, -10, -2, 8], tone[2]);
      tri([6, 3, 26, -17, 13, 8], tone[2]);
      tri([26, -17, 38, -12, 24, -11], tone[1]);
      tri([-12, 3, 14, 3, 1, 14], tone[0]);
      tri([-8, 2, 2, -28 - flap / k, 10, 4], tone[0]);
    }
  }

  /// Dinossauro de pescoço comprido; [sway] balança a cabeça.
  void _longNeck(Canvas c, Offset o, double h, Color color, double sway) {
    for (final x in [-.24, -.12, .1, .2]) {
      c.drawLine(o.translate(x * h, 0), o.translate(x * h, -h * .3),
          _stroke(color, h * .09));
    }
    c.drawOval(
      Rect.fromCenter(
          center: o.translate(-h * .02, -h * .36), width: h * .64, height: h * .32),
      _fill(color),
    );
    c.drawPath(
      Path()
        ..moveTo(o.dx - h * .26, o.dy - h * .44)
        ..quadraticBezierTo(
            o.dx - h * .6, o.dy - h * .34, o.dx - h * .78, o.dy - h * .06)
        ..quadraticBezierTo(
            o.dx - h * .5, o.dy - h * .2, o.dx - h * .2, o.dy - h * .24),
      _fill(color),
    );
    final head = o.translate(h * .52 + sway, -h * 1.02);
    c.drawPath(
      Path()
        ..moveTo(o.dx + h * .2, o.dy - h * .4)
        ..quadraticBezierTo(o.dx + h * .44, o.dy - h * .6, head.dx, head.dy),
      _stroke(color, h * .11),
    );
    c.drawOval(
      Rect.fromCenter(
          center: head.translate(h * .06, 0), width: h * .22, height: h * .12),
      _fill(color),
    );
  }

  // Jurássico: vulcão ao longe, pescoçudos, pterodátilos e samambaias.
  void _jurassic(Canvas c, Size s) {
    _bg(c, s, [0xFF17434A, 0xFF3F8A72, 0xFFA9CF86, 0xFFF3E2A0]);
    _glow(c, Offset(s.width * .25, s.height * .4), s.width * .5, _a(0xFFFFF3B8, .5));
    final top = Offset(s.width * .7, s.height * .34);
    for (var i = 0; i < 7; i++) {
      final p = (t * 2 + i / 7) % 1;
      c.drawCircle(
        top.translate(math.sin(p * 5) * 12 + p * 40, -p * s.height * .22),
        10 + p * 30,
        _fill(_a(0xFFE9EAD0, math.sin(p * math.pi) * .45)),
      );
    }
    c.drawPath(
      Path()
        ..moveTo(s.width * .28, s.height * .66)
        ..quadraticBezierTo(s.width * .58, s.height * .52, top.dx - 24, top.dy)
        ..lineTo(top.dx + 24, top.dy)
        ..quadraticBezierTo(s.width * .84, s.height * .52, s.width * 1.14, s.height * .66)
        ..close(),
      _fill(_a(0xFF4F7F6A)),
    );
    c.drawPath(
      Path()
        ..moveTo(top.dx - 24, top.dy)
        ..lineTo(top.dx + 24, top.dy)
        ..lineTo(top.dx + 30, top.dy + 34)
        ..lineTo(top.dx + 14, top.dy + 18)
        ..lineTo(top.dx + 2, top.dy + 52)
        ..lineTo(top.dx - 10, top.dy + 20)
        ..lineTo(top.dx - 29, top.dy + 30)
        ..close(),
      _fill(_a(0xFFFF7A3C)),
    );
    // Pterodátilos planando, um ciclo por volta.
    for (var i = 0; i < 2; i++) {
      final p = (t + i * .55) % 1;
      final o = Offset(s.width * 1.2 - p * s.width * 1.4,
          s.height * (.15 + i * .1) + math.sin(t * _tau * 2 + i) * 10);
      final f = math.sin(t * _tau * 9 + i * 2) * 10;
      final k = 1.2 - i * .35;
      c.drawPath(
        Path()
          ..moveTo(o.dx - 26 * k, o.dy + 2)
          ..lineTo(o.dx - 6 * k, o.dy - 4 * k)
          ..lineTo(o.dx + 6 * k, o.dy - 26 * k + f)
          ..lineTo(o.dx + 12 * k, o.dy)
          ..lineTo(o.dx + 20 * k, o.dy + 6 * k)
          ..lineTo(o.dx + 8 * k, o.dy + 5 * k)
          ..lineTo(o.dx + 16 * k, o.dy + 20 * k - f * .6)
          ..lineTo(o.dx - 3 * k, o.dy + 5 * k)
          ..close(),
        _fill(_a(0xFF1D4A44)),
      );
    }
    c.drawPath(_wave(s, s.height * .64, 12, .9, 1), _fill(_a(0xFF3E7A5A)));
    _longNeck(c, Offset(s.width * .3, s.height * .69), s.height * .2,
        _a(0xFF2B5F48), math.sin(t * _tau) * 7);
    _longNeck(c, Offset(s.width * .74, s.height * .7), s.height * .11,
        _a(0xFF2B5F48), math.sin(t * _tau * 2 + 1) * 4);
    c.drawPath(_wave(s, s.height * .73, 12, 1.2, 3), _fill(_a(0xFF235341)));
    c.drawPath(_wave(s, s.height * .87, 10, 1.4, 5), _fill(_a(0xFF143528)));
    for (var i = 0; i < 6; i++) {
      final o = Offset(s.width * (i / 5), s.height * (.92 + (i % 2) * .06));
      final color = _a(i.isEven ? 0xFF1C4A35 : 0xFF2E6B47);
      for (var k = 0; k < 7; k++) {
        final v = -2.75 + k * .4 + math.sin(t * _tau * 2 + i + k * .4) * .05;
        final len = s.height * (.13 + _r(i, 70) * .06);
        final end = o + Offset(math.cos(v), math.sin(v)) * len;
        final mid = o + Offset(math.cos(v), math.sin(v) - .35) * len * .6;
        final side = Offset(-math.sin(v), math.cos(v)) * len * .09;
        c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(mid.dx + side.dx, mid.dy + side.dy, end.dx, end.dy)
            ..quadraticBezierTo(mid.dx - side.dx, mid.dy - side.dy, o.dx, o.dy),
          _fill(color),
        );
      }
    }
  }

  /// Engrenagem com o número de dentes [n] (múltiplo de seis).
  void _gear(Canvas c, Offset o, double r, int n, double turn, int hex, double alpha) {
    final p = Path()..fillType = PathFillType.evenOdd;
    for (var i = 0; i < n; i++) {
      for (final (d, k) in [(-.28, .88), (-.17, 1.0), (.17, 1.0), (.28, .88)]) {
        final v = turn + (i + d) / n * _tau;
        final q = o + Offset(math.cos(v), math.sin(v)) * r * k;
        i == 0 && d == -.28 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
    }
    p.close();
    for (var i = 0; i < 6; i++) {
      final v = turn + i / 6 * _tau;
      p.addOval(Rect.fromCircle(
          center: o + Offset(math.cos(v), math.sin(v)) * r * .52, radius: r * .17));
    }
    p.addOval(Rect.fromCircle(center: o, radius: r * .12));
    c.drawPath(p, _fill(_a(hex, alpha)));
    c.drawCircle(o, r * .8, _stroke(_a(0xFF000000, .16 * alpha), r * .025));
  }

  // Relojoaria: engrenagens encaixadas, relógio e pêndulo.
  void _clockwork(Canvas c, Size s) {
    _bg(c, s, [0xFF14212B, 0xFF1D3240, 0xFF2A3B42]);
    final u = s.width / 100;
    _glow(c, Offset(s.width * .5, s.height * .3), s.width * .8, _a(0xFFE9B95F, .16));
    // Doze dentes por ciclo em todas: giram encaixadas e fecham o laço.
    double turn(int n, int dir, double phase) => dir * t * _tau * 12 / n + phase;
    _gear(c, Offset(u * 8, s.height * .12), u * 26, 24, turn(24, 1, 0), 0xFF3A4F5C, 1);
    _gear(c, Offset(u * 94, s.height * .56), u * 30, 24, turn(24, -1, 0), 0xFF3A4F5C, 1);
    _gear(c, Offset(u * 14, s.height * .66), u * 24, 24, turn(24, 1, 0), 0xFFB98A3E, .95);
    _gear(c, Offset(u * 47, s.height * .725), u * 13, 12, turn(12, -1, .12), 0xFFE0B25C, .95);
    _gear(c, Offset(u * 78, s.height * .78), u * 19, 18, turn(18, 1, .05), 0xFFA8643C, .95);
    _gear(c, Offset(u * 26, s.height * .95), u * 20, 18, turn(18, 1, 0), 0xFFD09C48, .95);
    final o = Offset(s.width * .5, s.height * .3), r = u * 29;
    // Pêndulo por trás do mostrador.
    final swing = math.sin(t * _tau * 8) * .32;
    final bob = o + Offset(math.sin(swing), math.cos(swing)) * r * 1.95;
    c.drawLine(o, bob, _stroke(_a(0xFFB98A3E), 4));
    c.drawCircle(bob, u * 6, _fill(_a(0xFFE9B95F)));
    c.drawCircle(bob, u * 4.2, _fill(_a(0xFFF6D48C)));
    c.drawCircle(o, r * 1.12, _fill(_a(0xFFB98A3E)));
    c.drawCircle(o, r * 1.04, _fill(_a(0xFF7D5A28)));
    // Mostrador escuro: o texto claro das notas passa por cima dele.
    c.drawCircle(o, r, _fill(_a(0xFF1F303C)));
    for (var i = 0; i < 60; i++) {
      final v = i / 60 * _tau, d = Offset(math.cos(v), math.sin(v)), big = i % 5 == 0;
      c.drawLine(o + d * r * .92, o + d * r * (big ? .76 : .87),
          _stroke(_a(0xFFC79A4C), big ? 3.4 : 1.2));
    }
    void hand(double v, double len, double w, int hex) => c.drawLine(
          o - Offset(math.sin(v), -math.cos(v)) * r * .14,
          o + Offset(math.sin(v), -math.cos(v)) * r * len,
          _stroke(_a(hex), w),
        );
    hand(t * _tau + 5.2, .46, 6, 0xFFF0DDB4);
    hand(t * _tau * 2 + .9, .68, 4, 0xFFF0DDB4);
    // O ponteiro dos segundos dá o tranco de verdade.
    final tick = t * 30, whole = tick.floorToDouble();
    final snap = whole + Curves.easeOutBack.transform(((tick - whole) * 4).clamp(0.0, 1.0));
    hand(snap / 30 * _tau, .82, 1.8, 0xFFC2402E);
    c.drawCircle(o, r * .065, _fill(_a(0xFFC2402E)));
  }

  // Biblioteca: estantes cheias, velas tremendo e livros que voam.
  void _library(Canvas c, Size s) {
    _bg(c, s, [0xFF2A1118, 0xFF3B1B24, 0xFF4B242C]);
    const spines = [0xFF8E3B46, 0xFF3F6B62, 0xFFC08A3E, 0xFF4D5B8C, 0xFF7A4A68, 0xFFB5654A];
    const rows = 5;
    final gap = s.height / rows;
    for (var row = 0; row < rows; row++) {
      final floor = (row + 1) * gap - gap * .08;
      var x = 6.0, i = row * 40;
      while (x < s.width - 6) {
        i++;
        final w = 13 + _r(i, 80) * 13;
        // Um vão de vez em quando, para a vela.
        if (_r(i, 81) < .1) {
          x += w * 1.6;
          continue;
        }
        final h = gap * (.5 + _r(i, 82) * .24);
        final lean = _r(i, 83) < .1 ? .13 : 0.0;
        c.save();
        c.translate(x, floor);
        c.rotate(lean);
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, -h, w - 1.5, h), const Radius.circular(2)),
          _fill(_a(spines[(_r(i, 84) * 6).floor()], .62)),
        );
        final gold = _fill(_a(0xFFEFC66A, .55));
        c.drawRect(Rect.fromLTWH(0, -h * .86, w - 1.5, 2), gold);
        c.drawRect(Rect.fromLTWH(0, -h * .16, w - 1.5, 2), gold);
        c.restore();
        x += w + (lean > 0 ? h * .13 : 0);
      }
      c.drawRect(Rect.fromLTWH(0, floor, s.width, gap * .075), _fill(_a(0xFF6B3A2A)));
      c.drawRect(Rect.fromLTWH(0, floor + gap * .06, s.width, gap * .05), _fill(_a(0xFF1D0B10, .7)));
      final flame = Offset(s.width * (.16 + _r(row, 85) * .68), floor - gap * .3);
      final flick = math.sin(t * _tau * 9 + row * 2) + math.sin(t * _tau * 14 + row) * .5;
      _glow(c, flame, gap * (.72 + flick * .03), _a(0xFFFFC46B, .42));
      c.drawRect(Rect.fromLTRB(flame.dx - 5, flame.dy + 6, flame.dx + 5, floor),
          _fill(_a(0xFFF7E8CB)));
      c.drawPath(
        Path()
          ..moveTo(flame.dx + flick * 1.5, flame.dy - 15)
          ..quadraticBezierTo(flame.dx + 8, flame.dy, flame.dx, flame.dy + 5)
          ..quadraticBezierTo(flame.dx - 8, flame.dy, flame.dx + flick * 1.5, flame.dy - 15),
        _fill(_a(0xFFFFD98A)),
      );
    }
    final flying = 4 + _extra(3);
    for (var i = 0; i < flying; i++) {
      final p = (t + i / flying) % 1;
      final o = Offset(
        i.isEven ? p * (s.width + 120) - 60 : s.width + 60 - p * (s.width + 120),
        s.height * (.14 + (i % 4) * .21) + math.sin(t * _tau * 2 + i * 2) * 20,
      );
      final f = math.sin(t * _tau * 12 + i * 2) * 11;
      for (final (lift, len, hex) in [(4.0, 25.0, spines[i % 6]), (0.0, 22.0, 0xFFFBEEDC)]) {
        c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy + lift)
            ..quadraticBezierTo(o.dx - len * .5, o.dy - 9 + lift - f, o.dx - len, o.dy - f + lift)
            ..lineTo(o.dx - len + 2, o.dy + 14 - f + lift)
            ..quadraticBezierTo(o.dx - len * .5, o.dy + 7 + lift - f, o.dx, o.dy + 15 + lift)
            ..quadraticBezierTo(o.dx + len * .5, o.dy + 7 + lift - f, o.dx + len - 2, o.dy + 14 - f + lift)
            ..lineTo(o.dx + len, o.dy - f + lift)
            ..quadraticBezierTo(o.dx + len * .5, o.dy - 9 + lift - f, o.dx, o.dy + lift),
          _fill(_a(hex)),
        );
      }
      c.drawLine(o, o.translate(0, 15), _stroke(_a(0xFF9A6A58), 1.4));
    }
  }

  // Trem: montanhas, viaduto de pedra e a maria-fumaça atravessando.
  void _train(Canvas c, Size s) {
    _bg(c, s, [0xFFA9D8E6, 0xFFD6EEF2, 0xFFFFF1D9]);
    _glow(c, Offset(s.width * .78, s.height * .2), s.width * .3, _a(0xFFFFF0B8, .9));
    c.drawCircle(Offset(s.width * .78, s.height * .2), s.width * .075, _fill(_a(0xFFFFE08A)));
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      _cloud(c, Offset(p * (s.width + 200) - 100, s.height * (.1 + i * .09)), .75 - i * .15,
          _a(0xFFFFFFFF, .85));
    }
    for (var layer = 0; layer < 2; layer++) {
      final base = s.height * (.6 + layer * .08);
      for (var i = -1; i < 5; i++) {
        final x = s.width * ((i + layer * .5) * .3), h = s.height * (.16 + _r(i + 3, 90 + layer) * .12);
        final w = s.width * .3;
        c.drawPath(
          Path()
            ..moveTo(x - w, base)
            ..lineTo(x, base - h)
            ..lineTo(x + w, base)
            ..close(),
          _fill(_a(layer == 0 ? 0xFFA3C3D2 : 0xFF7FAAB4)),
        );
        if (layer == 0) {
          c.drawPath(
            Path()
              ..moveTo(x - w * .24, base - h * .76)
              ..lineTo(x, base - h)
              ..lineTo(x + w * .24, base - h * .76)
              ..lineTo(x + w * .1, base - h * .82)
              ..lineTo(x, base - h * .72)
              ..lineTo(x - w * .1, base - h * .82)
              ..close(),
            _fill(_a(0xFFFFFFFF)),
          );
        }
      }
      c.drawRect(Rect.fromLTRB(0, base - 1, s.width, s.height),
          _fill(_a(layer == 0 ? 0xFFA3C3D2 : 0xFF7FAAB4)));
    }
    c.drawPath(_wave(s, s.height * .76, 14, .9, 2), _fill(_a(0xFF7FB08A)));
    // Viaduto: arcos vazados na pedra.
    final deck = s.height * .66;
    final bridge = Path()..fillType = PathFillType.evenOdd;
    bridge.addRect(Rect.fromLTRB(-5, deck, s.width + 5, s.height * .9));
    final span = s.width / 3.4;
    for (var i = -1; i < 4; i++) {
      final x = i * span + span * .3;
      bridge.addPath(
        Path()
          ..moveTo(x + span * .1, s.height * .92)
          ..lineTo(x + span * .1, deck + span * .55)
          ..arcToPoint(Offset(x + span * .9, deck + span * .55),
              radius: Radius.circular(span * .4))
          ..lineTo(x + span * .9, s.height * .92)
          ..close(),
        Offset.zero,
      );
    }
    c.drawPath(bridge, _fill(_a(0xFFC9A98C)));
    c.drawRect(Rect.fromLTRB(0, deck, s.width, deck + 7), _fill(_a(0xFF9C7A60)));
    // A composição inteira cruza uma vez por ciclo.
    const u = 1.15;
    const cars = 3;
    final head = t * (s.width + 420) - 40;
    for (var i = 0; i < 10; i++) {
      final p = (t * 6 + i / 10) % 1;
      c.drawCircle(
        Offset(head - 18 - p * 130, deck - 62 - p * 62 - math.sin(p * 6 + i) * 5),
        5 + p * 19,
        _fill(_a(0xFFFFFFFF, .85 * (1 - p))),
      );
    }
    void wheels(double x, List<double> at, double r) {
      for (final w in at) {
        final o = Offset(x + w * u, deck - r);
        c.drawCircle(o, r, _fill(_a(0xFF2A3338)));
        final v = t * _tau * 40;
        c.drawLine(o - Offset(math.cos(v), math.sin(v)) * r * .7,
            o + Offset(math.cos(v), math.sin(v)) * r * .7, _stroke(_a(0xFFD8B25A), 1.6));
      }
    }

    void block(double x, double y, double w, double h, int hex, [double r = 4]) =>
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, deck - y - h, w, h), Radius.circular(r)),
            _fill(_a(hex)));
    for (var i = 1; i <= cars; i++) {
      final x = head - 84 - i * 88;
      block(x, 8, 80, 38, const [0xFF2F6F73, 0xFFC22F2A, 0xFFD99A2B][i - 1]);
      block(x - 2, 44, 84, 5, 0xFF2A3338, 2);
      for (var k = 0; k < 4; k++) {
        block(x + 7 + k * 18, 23, 12, 14, 0xFFFFF1C4, 2);
      }
      block(x + 78, 12, 12, 4, 0xFF2A3338, 1);
      wheels(x, [12, 56], 7);
    }
    block(head - 84, 10, 34, 48, 0xFFC22F2A);
    block(head - 88, 56, 42, 6, 0xFF2A3338, 2);
    block(head - 78, 34, 16, 16, 0xFFFFF1C4, 2);
    block(head - 54, 12, 52, 28, 0xFF2A3338, 9);
    block(head - 24, 36, 11, 24, 0xFF2A3338, 2);
    block(head - 27, 56, 17, 6, 0xFFD8B25A, 2);
    block(head - 8, 14, 8, 24, 0xFFD8B25A, 3);
    wheels(head - 84, [13, 38], 10);
    wheels(head - 84, [60, 72], 6);
    c.drawPath(_wave(s, s.height * .87, 10, 1.2, 4), _fill(_a(0xFF5C9270)));
    _pines(c, s, s.height * .96, 34, 1, _a(0xFF3C6E55));
  }

  // Zen: areia penteada em volta das pedras, bambu e carpas no laguinho.
  void _zen(Canvas c, Size s) {
    _bg(c, s, [0xFFF4F0E3, 0xFFEAE4D0, 0xFFE2DAC2]);
    final rake = _stroke(_a(0xFFCBC1A2), 1.8);
    for (var y = 8.0; y < s.height; y += 13) {
      final p = Path()..moveTo(0, y);
      for (var x = 0.0; x <= s.width + 12; x += 12) {
        p.lineTo(x, y + math.sin(x * .017 + y * .006) * 6);
      }
      c.drawPath(p, rake);
    }
    for (final (fx, fy, r, i) in [(.7, .24, .13, 0), (.24, .5, .095, 1), (.84, .56, .06, 2)]) {
      final o = Offset(s.width * fx, s.height * fy), k = r * s.width;
      for (var n = 5; n >= 1; n--) {
        final w = k + n * 12;
        c.drawOval(Rect.fromCenter(center: o, width: w * 2, height: w * 1.7),
            n == 5 ? _fill(_a(0xFFEAE4D0)) : rake);
      }
      final stone = Path();
      for (var q = 0; q <= 40; q++) {
        final v = q / 40 * _tau;
        final d = k * (1 + .08 * math.sin(v * 2 + i) + .05 * math.sin(v * 3 + i * 2));
        final z = o + Offset(math.cos(v) * d, math.sin(v) * d * .8);
        q == 0 ? stone.moveTo(z.dx, z.dy) : stone.lineTo(z.dx, z.dy);
      }
      c.drawPath(stone.shift(const Offset(4, 7)), _fill(_a(0xFFB5AC8E, .7)));
      c.drawPath(stone, _fill(_a(0xFF7D8580)));
      c.save();
      c.clipPath(stone);
      c.drawOval(
          Rect.fromCenter(center: o.translate(-k * .2, -k * .35), width: k * 1.6, height: k),
          _fill(_a(0xFF98A09A)));
      c.drawOval(
          Rect.fromCenter(center: o.translate(k * .5, k * .55), width: k * 1.2, height: k * .7),
          _fill(_a(0xFF6C9257)));
      c.restore();
    }
    // Laguinho com duas carpas em círculo.
    final pond = Offset(s.width * .46, s.height * .87);
    final pw = s.width * .43, ph = s.height * .1;
    final water = Rect.fromCenter(center: pond, width: pw * 2, height: ph * 2);
    c.drawOval(water.inflate(9), _fill(_a(0xFFA7A48F)));
    c.drawOval(water, _fill(_a(0xFF7FB5B0)));
    for (var i = 0; i < 3; i++) {
      final p = (t * 3 + i / 3) % 1;
      c.drawOval(
        Rect.fromCenter(center: pond.translate(pw * .3, -ph * .2), width: p * pw * .8, height: p * ph * .7),
        _stroke(_a(0xFFFFFFFF, .5 * (1 - p)), 1.6),
      );
    }
    for (var i = 0; i < 2; i++) {
      final v = t * _tau * 2 + i * math.pi;
      final o = pond + Offset(math.cos(v) * pw * .55, math.sin(v) * ph * .5);
      final wag = math.sin(t * _tau * 24 + i) * .35;
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(math.atan2(math.cos(v) * ph * .5, -math.sin(v) * pw * .55));
      final body = _a(i == 0 ? 0xFFF0713A : 0xFFFFF7EA);
      c.drawPath(
        Path()
          ..moveTo(-12, 0)
          ..lineTo(-27, -7 + wag * 14)
          ..lineTo(-22, wag * 9)
          ..lineTo(-27, 7 + wag * 14)
          ..close(),
        _fill(body),
      );
      c.drawOval(Rect.fromCenter(center: const Offset(-1, 0), width: 11, height: 22), _fill(body));
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 33, height: 13), _fill(body));
      c.drawOval(Rect.fromCenter(center: const Offset(4, 1), width: 12, height: 8),
          _fill(_a(i == 0 ? 0xFFFFF7EA : 0xFFF0713A)));
      c.restore();
    }
    // Bambus na beirada, balançando de leve.
    for (var i = 0; i < 4; i++) {
      final x = s.width * (.015 + i * .05), h = s.height * (.94 - i * .13);
      final sway = math.sin(t * _tau + i * .8) * 9;
      final color = _a(const [0xFF4F7F45, 0xFF6B9A58, 0xFF3E6B39, 0xFF82AE68][i]);
      Offset at(double k) => Offset(x + k * k * (sway + 16 + i * 4), h * (1 - k) - 14 * k);
      for (var k = 0; k < 8; k++) {
        c.drawLine(at(k / 8 + .006), at((k + 1) / 8 - .006), _stroke(color, 9.0 - i));
        if (k < 2) continue;
        for (final d in [.5, 1.0]) {
          final o = at(k / 8), end = o.translate(30 * d + 8, 12 + 12 * d + sway * .3);
          c.drawPath(
            Path()
              ..moveTo(o.dx, o.dy)
              ..quadraticBezierTo(o.dx + 18, o.dy - 5, end.dx, end.dy)
              ..quadraticBezierTo(o.dx + 10, o.dy + 9, o.dx, o.dy),
            _fill(color),
          );
        }
      }
    }
    for (var i = 0; i < 4 + _extra(5); i++) {
      final p = (t * 2 + _r(i, 95)) % 1;
      final o = Offset(_r(i, 96) * s.width + math.sin(p * 9 + i) * 26, p * (s.height + 40) - 20);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(math.sin(p * 9 + i) * 1.1 + i);
      c.drawPath(
        Path()
          ..moveTo(-9, 0)
          ..quadraticBezierTo(0, -5, 9, 0)
          ..quadraticBezierTo(0, 5, -9, 0),
        _fill(_a(0xFF82AE68, .9)),
      );
      c.restore();
    }
  }

  /// Gato sentado de costas em silhueta, com o rabo balançando.
  void _catBack(Canvas c, Offset o, double h, int hex, double wag) {
    final p = _fill(_a(hex));
    c.drawPath(
      Path()
        ..moveTo(o.dx + h * .2, o.dy - h * .06)
        ..quadraticBezierTo(o.dx + h * .62, o.dy + h * .02,
            o.dx + h * .6 + wag, o.dy - h * .3),
      _stroke(_a(hex), h * .1),
    );
    c.drawPath(
      Path()
        ..moveTo(o.dx - h * .3, o.dy)
        ..cubicTo(o.dx - h * .34, o.dy - h * .5, o.dx - h * .14, o.dy - h * .6,
            o.dx, o.dy - h * .62)
        ..cubicTo(o.dx + h * .14, o.dy - h * .6, o.dx + h * .34, o.dy - h * .5,
            o.dx + h * .3, o.dy)
        ..close(),
      p,
    );
    c.drawOval(
      Rect.fromCenter(
          center: o.translate(0, -h * .7), width: h * .46, height: h * .38),
      p,
    );
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx + d * h * .22, o.dy - h * .74)
          ..lineTo(o.dx + d * h * .2, o.dy - h)
          ..lineTo(o.dx + d * h * .03, o.dy - h * .86)
          ..close(),
        p,
      );
    }
  }

  /// Patinha: almofada e quatro dedos.
  void _pawPrint(Canvas c, Offset o, double r, double turn, Color color) {
    final p = _fill(color);
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(turn);
    c.drawOval(
        Rect.fromCenter(center: Offset(0, r * .25), width: r * 1.25, height: r), p);
    for (final (x, y) in [(-.72, -.28), (-.27, -.68), (.27, -.68), (.72, -.28)]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x * r, y * r), width: r * .4, height: r * .52),
        p,
      );
    }
    c.restore();
  }

  // Gatinhos: sala com janela, prateleiras, sofá, novelos e gatos.
  void _cats(Canvas c, Size s) {
    _bg(c, s, [0xFFFFE9DA, 0xFFFFDCC8, 0xFFFFD0BC]);
    for (var i = 0; i < 28; i++) {
      final col = i % 4, row = i ~/ 4;
      _pawPrint(
        c,
        Offset(s.width * ((col + (row.isEven ? .25 : .7)) / 4), s.height * (.05 + row * .115)),
        9,
        (i.isEven ? .4 : -.4),
        _a(0xFFF3BFA6, .5),
      );
    }
    // Janela com a tarde lá fora.
    final win = Rect.fromLTWH(s.width * .44, s.height * .155, s.width * .46, s.height * .215);
    c.drawRect(
      win,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_a(0xFF9ED9EE), _a(0xFFFFE3B0)],
        ).createShader(win),
    );
    c.save();
    c.clipRect(win);
    for (var i = 0; i < 2; i++) {
      final p = (t + i * .5) % 1;
      _cloud(c, Offset(win.left - 40 + p * (win.width + 80), win.top + 40 + i * 34),
          .42, _a(0xFFFFFFFF, .9));
    }
    // Passarinho que atravessa a janela, e os gatos olhando.
    final bird = Offset(win.left - 20 + ((t * 2) % 1) * (win.width + 40),
        win.top + win.height * .45 + math.sin(t * _tau * 4) * 9);
    final flap = math.sin(t * _tau * 22) * 6;
    c.drawPath(
      Path()
        ..moveTo(bird.dx - 9, bird.dy - 3 + flap)
        ..quadraticBezierTo(bird.dx - 4, bird.dy - 6, bird.dx, bird.dy)
        ..quadraticBezierTo(bird.dx + 4, bird.dy - 6, bird.dx + 9, bird.dy - 3 + flap),
      _stroke(_a(0xFF4A2C27), 2.6),
    );
    c.restore();
    final wood = _stroke(_a(0xFFB97B56), 7);
    c.drawRect(win, wood);
    c.drawLine(win.topCenter, win.bottomCenter, _stroke(_a(0xFFB97B56), 4));
    c.drawRect(Rect.fromLTWH(win.left - 12, win.bottom, win.width + 24, 9),
        _fill(_a(0xFF9C6243)));
    _catBack(c, Offset(win.left + win.width * .3, win.bottom), 62, 0xFF5B4147,
        math.sin(t * _tau * 3) * 7);
    _catBack(c, Offset(win.left + win.width * .72, win.bottom), 50, 0xFFE58F4D,
        math.sin(t * _tau * 3 + 1.6) * 6);
    // Prateleiras de gato na parede.
    for (final (x, y, w) in [(.05, .27, .27), (.62, .5, .31), (.06, .47, .3)]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width * x, s.height * y, s.width * w, 9),
            const Radius.circular(4)),
        _fill(_a(0xFF9C6243)),
      );
    }
    // Dormindo na prateleira: respira devagar.
    final nap = Offset(s.width * .19, s.height * .27);
    final breath = 1 + math.sin(t * _tau * 3) * .05;
    c.drawOval(
        Rect.fromCenter(center: nap.translate(0, -13 * breath), width: 68, height: 28 * breath),
        _fill(_a(0xFFF6F0EA)));
    c.drawCircle(nap.translate(-24, -15), 12, _fill(_a(0xFFF6F0EA)));
    for (final d in [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(nap.dx - 24 + d * 11, nap.dy - 18)
          ..lineTo(nap.dx - 24 + d * 10, nap.dy - 32)
          ..lineTo(nap.dx - 24 + d * 2, nap.dy - 25)
          ..close(),
        _fill(_a(d < 0 ? 0xFFF6F0EA : 0xFFE58F4D)),
      );
      c.drawArc(Rect.fromCenter(center: nap.translate(-24 + d * 5, -15), width: 6, height: 4),
          0, math.pi, false, _stroke(_a(0xFF4A2C27), 1.4));
    }
    c.drawOval(Rect.fromCenter(center: nap.translate(12, -19), width: 24, height: 14),
        _fill(_a(0xFFE58F4D)));
    c.drawPath(
      Path()
        ..moveTo(nap.dx + 30, nap.dy - 7)
        ..quadraticBezierTo(nap.dx + 40, nap.dy + 10,
            nap.dx + 34 + math.sin(t * _tau * 3) * 5, nap.dy + 26),
      _stroke(_a(0xFFE58F4D), 7),
    );
    // Plantinha e potinho com peixe nas outras prateleiras.
    final pot = Offset(s.width * .13, s.height * .47);
    for (var i = 0; i < 5; i++) {
      final v = -2.5 + i * .46 + math.sin(t * _tau * 2 + i) * .04;
      c.drawLine(pot.translate(0, -18),
          pot.translate(math.cos(v) * 26, -18 + math.sin(v) * 30), _stroke(_a(0xFF7DB07A), 6));
    }
    c.drawRect(Rect.fromLTWH(pot.dx - 11, pot.dy - 21, 22, 21), _fill(_a(0xFFD9697F)));
    _catBack(c, Offset(s.width * .8, s.height * .5), 66, 0xFF8A8FA0,
        math.sin(t * _tau * 3 + 3) * 8);
    // Sofá e tapete.
    final floor = s.height * .84;
    c.drawRect(Rect.fromLTRB(0, floor, s.width, s.height), _fill(_a(0xFFD9A07A)));
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(0, floor + i * s.height * .035), Offset(s.width, floor + i * s.height * .035),
          _stroke(_a(0xFFC98C66), 1.6));
    }
    final sofa = Rect.fromLTWH(s.width * .04, s.height * .66, s.width * .66, s.height * .2);
    RRect rr(Rect r, double k) => RRect.fromRectAndRadius(r, Radius.circular(k));
    c.drawRRect(rr(sofa, 26), _fill(_a(0xFFC65F7C)));
    c.drawRRect(
        rr(Rect.fromLTWH(sofa.left + 20, sofa.top + sofa.height * .46, sofa.width - 40, sofa.height * .4), 14),
        _fill(_a(0xFFE07F98)));
    for (final x in [sofa.left - 6, sofa.right - 26]) {
      c.drawRRect(rr(Rect.fromLTWH(x, sofa.top + sofa.height * .32, 32, sofa.height * .66), 14),
          _fill(_a(0xFFB24F6C)));
    }
    _catBack(c, Offset(sofa.left + sofa.width * .36, sofa.top + sofa.height * .52), 78,
        0xFFF2B36B, math.sin(t * _tau * 3 + .8) * 9);
    c.drawOval(
        Rect.fromCenter(center: Offset(s.width * .6, s.height * .945), width: s.width * .74, height: s.height * .085),
        _fill(_a(0xFFFFF1E2)));
    c.drawOval(
        Rect.fromCenter(center: Offset(s.width * .6, s.height * .945), width: s.width * .62, height: s.height * .06),
        _stroke(_a(0xFFE9A9B6), 4));
    // O novelo rola para lá e para cá, soltando o fio.
    final roll = math.sin(t * _tau);
    final ball = Offset(s.width * (.62 + roll * .2), s.height * .925);
    c.drawPath(
      Path()
        ..moveTo(s.width * .3, s.height * .955)
        ..cubicTo(s.width * .4, s.height * .975, ball.dx - 40, s.height * .93, ball.dx, ball.dy + 15),
      _stroke(_a(0xFF8B62C9), 2.4),
    );
    c.drawCircle(ball, 18, _fill(_a(0xFF8B62C9)));
    c.save();
    c.translate(ball.dx, ball.dy);
    c.rotate(roll * s.width * .2 / 18);
    for (final v in [0.0, 1.05, 2.1]) {
      c.save();
      c.rotate(v);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 14),
          _stroke(_a(0xFFB595E6), 1.8));
      c.restore();
    }
    c.restore();
  }

  /// Casquinha com bolas; [o] é a ponta de baixo.
  void _cone(Canvas c, Offset o, double r, List<int> scoops, double tilt) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(tilt);
    final cone = Path()
      ..moveTo(0, 0)
      ..lineTo(-r, -r * 2.3)
      ..lineTo(r, -r * 2.3)
      ..close();
    c.drawPath(cone, _fill(_a(0xFFE2A65A)));
    c.save();
    c.clipPath(cone);
    for (var i = -3; i < 6; i++) {
      final y = -r * 2.3 + i * r * .55;
      final line = _stroke(_a(0xFFBF7F38), r * .06);
      c.drawLine(Offset(-r, y), Offset(r, y + r * 1.1), line);
      c.drawLine(Offset(r, y), Offset(-r, y + r * 1.1), line);
    }
    c.restore();
    for (var i = 0; i < scoops.length; i++) {
      final y = -r * (2.75 + i * 1.15), k = r * (1.12 - i * .1);
      final paint = _fill(_a(scoops[i]));
      c.drawCircle(Offset(0, y), k, paint);
      for (var q = -2; q <= 2; q++) {
        c.drawCircle(Offset(q * k * .46, y + k * (.72 - (q.isEven ? 0 : .12))), k * .27, paint);
      }
      c.drawCircle(Offset(-k * .38, y - k * .36), k * .2, _fill(_a(0xFFFFFFFF, .55)));
    }
    c.drawCircle(Offset(r * .1, -r * (3.05 + scoops.length * 1.12)), r * .3, _fill(_a(0xFFE23B4E)));
    c.restore();
  }

  // Sorveteria: cobertura que escorre, casquinhas e granulado caindo.
  void _iceCream(Canvas c, Size s) {
    _bg(c, s, [0xFFFFF3CF, 0xFFFFE6D6, 0xFFFFD7E6]);
    for (var i = 0; i < 9; i++) {
      c.drawRect(Rect.fromLTWH(i * s.width / 9, 0, s.width / 18, s.height),
          _fill(_a(0xFFFFFFFF, .28)));
    }
    const tones = [0xFFFF9EC0, 0xFF9BDCC4, 0xFFFFC76B, 0xFFB79CF0, 0xFF8A5A44];
    // Cobertura no alto: as gotas esticam e encolhem.
    final drip = Path()..moveTo(-5, -5);
    const n = 9;
    drip.lineTo(-5, s.height * .06);
    for (var i = 0; i < n; i++) {
      final x = i * s.width / n, w = s.width / n;
      final h = s.height * (.07 + _r(i, 101) * .1) + math.sin(t * _tau * 2 + i * 1.7) * 9;
      drip
        ..cubicTo(x, s.height * .05 + h, x + w * .7, s.height * .05 + h, x + w * .7, s.height * .065)
        ..quadraticBezierTo(x + w * .85, s.height * .05, x + w, s.height * .065);
    }
    drip
      ..lineTo(s.width + 5, -5)
      ..close();
    c.drawPath(drip.shift(const Offset(0, 6)), _fill(_a(0xFFE07FA6, .45)));
    c.drawPath(drip, _fill(_a(0xFFFF9EC0)));
    for (var i = 0; i < 16; i++) {
      final o = Offset(_r(i, 102) * s.width, _r(i, 103) * s.height * .065);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(_r(i, 104) * 3);
      c.drawLine(const Offset(-4, 0), const Offset(4, 0),
          _stroke(_a(const [0xFFFFFFFF, 0xFFFFF08A, 0xFF9BE8D8][i % 3]), 3));
      c.restore();
    }
    for (var i = 0; i < 20 + _extra(20); i++) {
      final p = (_r(i, 105) + t * (1 + i % 2)) % 1;
      final o = Offset(_r(i, 106) * s.width + math.sin(p * 8 + i) * 10,
          s.height * (.14 + p * .72));
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(p * _tau * 2 + i);
      c.drawLine(const Offset(-4.5, 0), const Offset(4.5, 0),
          _stroke(_a(tones[i % 5], math.sin(p * math.pi)), 3.4));
      c.restore();
    }
    final sway = math.sin(t * _tau * 2);
    _cone(c, Offset(s.width * .2, s.height * .8), s.width * .075,
        const [0xFF9BDCC4, 0xFFFFF6E2], -.16 + sway * .03);
    _cone(c, Offset(s.width * .82, s.height * .76), s.width * .08,
        const [0xFFB79CF0, 0xFFFFC76B], .14 - sway * .03);
    _cone(c, Offset(s.width * .52, s.height * .86), s.width * .115,
        const [0xFF8A5A44, 0xFFFF9EC0, 0xFFFFF6E2], sway * .02);
    // Balcão com a vitrine de sabores.
    final top = s.height * .84;
    c.drawRect(Rect.fromLTRB(0, top, s.width, s.height), _fill(_a(0xFFF08BB0)));
    c.drawRect(Rect.fromLTRB(0, top, s.width, top + 9), _fill(_a(0xFFFFFFFF, .85)));
    for (var i = 0; i < 6; i++) {
      final x = s.width * (i + .5) / 6;
      c.drawRect(Rect.fromLTWH(x - s.width * .07, top + 24, s.width * .14, s.height * .07),
          _fill(_a(0xFFFFF6E8)));
      c.drawPath(
        Path()
          ..moveTo(x - s.width * .06, top + 24 + s.height * .06)
          ..quadraticBezierTo(x - s.width * .03, top + 20, x, top + 34)
          ..quadraticBezierTo(x + s.width * .03, top + 20, x + s.width * .06, top + 24 + s.height * .06)
          ..close(),
        _fill(_a(tones[i % 5])),
      );
    }
  }

  // Laboratório: vidrarias borbulhando, tubos e fumaça colorida.
  void _lab(Canvas c, Size s) {
    _bg(c, s, [0xFF10252F, 0xFF17333F, 0xFF1E4350]);
    final grid = _stroke(_a(0xFF2B5563, .55), 1);
    for (var x = 0.0; x < s.width; x += 34) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), grid);
    }
    for (var y = 0.0; y < s.height; y += 34) {
      c.drawLine(Offset(0, y), Offset(s.width, y), grid);
    }
    // Molécula girando no quadro.
    final m = Offset(s.width * .7, s.height * .2);
    final spin = t * _tau;
    final chalk = _a(0xFFBFE3DE, .8);
    final atoms = [
      for (var i = 0; i < 6; i++)
        m + Offset(math.cos(spin / 1 + i * _tau / 6), math.sin(spin + i * _tau / 6)) * s.width * .12,
    ];
    for (var i = 0; i < 6; i++) {
      c.drawLine(atoms[i], atoms[(i + 1) % 6], _stroke(chalk, 3));
      if (i.isEven) c.drawLine(atoms[i], atoms[i] + (atoms[i] - m) * .7, _stroke(chalk, 3));
    }
    for (var i = 0; i < 6; i++) {
      c.drawCircle(atoms[i], 8, _fill(_a(i.isEven ? 0xFFB4F04C : 0xFFFF7FA8)));
      if (i.isEven) c.drawCircle(atoms[i] + (atoms[i] - m) * .7, 6, _fill(_a(0xFF6FD3FF)));
    }
    final desk = s.height * .84;
    // Fumaça que sobe de cada vidro.
    void smoke(double x, double y, int hex, int k) {
      for (var i = 0; i < 7; i++) {
        final p = (t * 2 + i / 7) % 1;
        c.drawCircle(
          Offset(x + math.sin(p * 6 + k + i) * 12 * p * 2, y - p * s.height * .26),
          6 + p * 24,
          _fill(_a(hex, math.sin(p * math.pi) * .26)),
        );
      }
    }

    void liquid(Path glass, Rect box, double level, int hex, int salt) {
      c.drawPath(glass, _fill(_a(0xFFDFF5F2, .13)));
      c.save();
      c.clipPath(glass);
      final y = box.bottom - box.height * level;
      final wave = Path()..moveTo(box.left, box.bottom);
      for (var i = 0; i <= 12; i++) {
        wave.lineTo(box.left + box.width * i / 12,
            y + math.sin(i * .9 + t * _tau * 4 + salt) * 2.6);
      }
      wave
        ..lineTo(box.right, box.bottom)
        ..close();
      c.drawPath(wave, _fill(_a(hex, .9)));
      for (var i = 0; i < 9 + _extra(6); i++) {
        final p = (_r(i, salt) + t * (3 + i % 3)) % 1;
        c.drawCircle(
          Offset(box.left + box.width * (.15 + _r(i, salt + 1) * .7),
              box.bottom - p * box.height * level),
          2 + _r(i, salt + 2) * 4,
          _fill(_a(0xFFFFFFFF, .5 * (1 - p * .5))),
        );
      }
      c.restore();
      c.drawPath(glass, _stroke(_a(0xFFDFF5F2, .75), 3));
    }

    // Erlenmeyer, balão e béquer em cima da bancada.
    final ex = s.width * .24, eh = s.height * .23, ew = s.width * .17;
    smoke(ex, desk - eh, 0xFFB4F04C, 1);
    _glow(c, Offset(ex, desk - eh * .3), ew * 1.8, _a(0xFFB4F04C, .28));
    liquid(
      Path()
        ..moveTo(ex - ew * .24, desk - eh)
        ..lineTo(ex - ew * .24, desk - eh * .62)
        ..lineTo(ex - ew, desk - 10)
        ..quadraticBezierTo(ex - ew, desk, ex - ew * .85, desk)
        ..lineTo(ex + ew * .85, desk)
        ..quadraticBezierTo(ex + ew, desk, ex + ew, desk - 10)
        ..lineTo(ex + ew * .24, desk - eh * .62)
        ..lineTo(ex + ew * .24, desk - eh)
        ..close(),
      Rect.fromLTRB(ex - ew, desk - eh, ex + ew, desk),
      .46,
      0xFF9BDB37,
      110,
    );
    final br = s.width * .13, bo = Offset(s.width * .62, desk - br - s.height * .07);
    smoke(bo.dx, bo.dy - br * 2, 0xFFFF7FA8, 2);
    final flame = 13 + math.sin(t * _tau * 14) * 3;
    c.drawOval(Rect.fromCenter(center: Offset(bo.dx, desk - 20), width: 15, height: flame * 2.4),
        _fill(_a(0xFFFFA24C, .9)));
    c.drawOval(Rect.fromCenter(center: Offset(bo.dx, desk - 15), width: 8, height: flame * 1.3),
        _fill(_a(0xFF6FD3FF)));
    for (final d in [-1.0, 1.0]) {
      c.drawLine(Offset(bo.dx + d * br * .55, bo.dy + br * .9), Offset(bo.dx + d * br * .95, desk),
          _stroke(_a(0xFF7F98A0), 4));
    }
    liquid(
      Path()
        ..addArc(Rect.fromCircle(center: bo, radius: br), -1.3, _tau - .54)
        ..lineTo(bo.dx - br * .27, bo.dy - br * 1.9)
        ..lineTo(bo.dx + br * .27, bo.dy - br * 1.9)
        ..close(),
      Rect.fromLTRB(bo.dx - br, bo.dy - br * 1.9, bo.dx + br, bo.dy + br),
      .4,
      0xFFFF7FA8,
      120,
    );
    final kx = s.width * .88, kw = s.width * .1, kh = s.height * .12;
    liquid(
      Path()..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTRB(kx - kw, desk - kh, kx + kw, desk), const Radius.circular(8))),
      Rect.fromLTRB(kx - kw, desk - kh, kx + kw, desk),
      .6,
      0xFF56B9EE,
      130,
    );
    // Tubos de ensaio na prateleira.
    final shelf = s.height * .47;
    c.drawRect(Rect.fromLTWH(0, shelf, s.width * .54, 8), _fill(_a(0xFF3F6B79)));
    for (var i = 0; i < 5; i++) {
      final x = s.width * (.06 + i * .1);
      final box = Rect.fromLTWH(x, shelf - s.height * .09, s.width * .06, s.height * .115);
      liquid(
        Path()..addRRect(RRect.fromRectAndCorners(box,
            bottomLeft: Radius.circular(box.width / 2), bottomRight: Radius.circular(box.width / 2))),
        box,
        .35 + _r(i, 140) * .4,
        const [0xFFFFC76B, 0xFF56B9EE, 0xFFB79CF0, 0xFF9BDB37, 0xFFFF7FA8][i],
        141 + i * 3,
      );
    }
    c.drawRect(Rect.fromLTRB(0, desk, s.width, desk + 12), _fill(_a(0xFF7F98A0)));
    c.drawRect(Rect.fromLTRB(0, desk + 12, s.width, s.height), _fill(_a(0xFF284E5B)));
  }

  static const _bows = [
    0xFFFF7A85, 0xFFFFB05C, 0xFFFFE07A, 0xFF8FDE9A, 0xFF7CC4F5, 0xFFB79CF0, //
  ];

  // Arco-íris: castelo nas nuvens, arco cintilando e estrelinhas.
  void _rainbow(Canvas c, Size s) {
    _bg(c, s, [0xFFBFD6FF, 0xFFDCE3FF, 0xFFFFE6F3]);
    final o = Offset(s.width * .46, s.height * .66);
    final band = s.width * .045;
    for (var i = 0; i < 6; i++) {
      c.drawArc(
        Rect.fromCircle(center: o, radius: s.width * .74 - i * band),
        math.pi,
        math.pi,
        false,
        _stroke(_a(_bows[i], .9), band + 1)..strokeCap = StrokeCap.butt,
      );
    }
    // Brilho que corre pelo arco.
    final v = math.pi * (1 + (t * 2) % 1);
    final shine = o + Offset(math.cos(v), math.sin(v)) * (s.width * .74 - band * 2.5);
    _glow(c, shine, s.width * .22, _a(0xFFFFFFFF, .75));
    void sparkle(Offset p, double r, double alpha) {
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final a = i * _tau / 8, k = i.isEven ? r : r * .32;
        final q = p + Offset(math.cos(a), math.sin(a)) * k;
        i == 0 ? path.moveTo(q.dx, q.dy) : path.lineTo(q.dx, q.dy);
      }
      c.drawPath(path..close(), _fill(_a(0xFFFFFFFF, alpha)));
    }

    for (var i = 0; i < 16 + _extra(14); i++) {
      final tw = .5 + .5 * math.sin(t * _tau * (2 + i % 3) + i * 2.1);
      sparkle(Offset(_r(i, 150) * s.width, _r(i, 151) * s.height * .62),
          4 + _r(i, 152) * 7, tw);
    }
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3 + .1) % 1;
      _cloud(c, Offset(p * (s.width + 220) - 110, s.height * (.1 + i * .11)),
          .7 - i * .12, _a(0xFFFFFFFF, .92));
    }
    // Castelo flutuando de leve numa nuvem.
    final k = Offset(s.width * .5, s.height * .65 + math.sin(t * _tau * 2) * 6);
    final u = s.width / 100;
    void tower(double x, double w, double h, int wall, int roof) {
      final r = Rect.fromLTWH(k.dx + x * u - w * u / 2, k.dy - h * u, w * u, h * u);
      c.drawRect(r, _fill(_a(wall)));
      c.drawPath(
        Path()
          ..moveTo(r.left - u * 1.6, r.top)
          ..lineTo(r.center.dx, r.top - w * u * 1.35)
          ..lineTo(r.right + u * 1.6, r.top)
          ..close(),
        _fill(_a(roof)),
      );
      c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(r.center.dx, r.top + w * u * .75), width: w * u * .3, height: w * u * .5),
            Radius.circular(w * u * .15)),
        _fill(_a(0xFF8D7BD6)),
      );
      final top = Offset(r.center.dx, r.top - w * u * 1.35);
      final wave = math.sin(t * _tau * 6 + x) * 2.5;
      c.drawLine(top, top.translate(0, -u * 5), _stroke(_a(0xFF8D7BD6), 1.8));
      c.drawPath(
        Path()
          ..moveTo(top.dx, top.dy - u * 5)
          ..lineTo(top.dx + u * 5, top.dy - u * 3.8 + wave)
          ..lineTo(top.dx, top.dy - u * 2.4)
          ..close(),
        _fill(_a(0xFFFF8FB5)),
      );
    }

    tower(-13, 8, 26, 0xFFF1ECFF, 0xFFFF9EC0);
    tower(13, 8, 26, 0xFFF1ECFF, 0xFFFF9EC0);
    tower(0, 11, 34, 0xFFFFFFFF, 0xFFB79CF0);
    c.drawRect(Rect.fromLTRB(k.dx - 19 * u, k.dy - 14 * u, k.dx + 19 * u, k.dy), _fill(_a(0xFFE4DCFB)));
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(k.dx + (-19 + i * 7) * u, k.dy - 17 * u, 3.6 * u, 3.6 * u),
          _fill(_a(0xFFE4DCFB)));
    }
    c.drawRRect(
      RRect.fromRectAndCorners(Rect.fromCenter(center: k.translate(0, -4.5 * u), width: 9 * u, height: 11 * u),
          topLeft: Radius.circular(4.5 * u), topRight: Radius.circular(4.5 * u)),
      _fill(_a(0xFF8D7BD6)),
    );
    _cloud(c, k.translate(-14 * u, 5 * u), .82, _a(0xFFFFFFFF));
    _cloud(c, k.translate(15 * u, 6 * u), .82, _a(0xFFFFFFFF));
    _cloud(c, k.translate(0, 9 * u), 1, _a(0xFFFFFFFF));
    // Mar de nuvens.
    for (var row = 0; row < 3; row++) {
      final drift = math.sin(t * _tau + row * 2) * 14;
      for (var i = -1; i < 6; i++) {
        final x = i * s.width * .24 + row * 37 + drift;
        c.drawCircle(Offset(x, s.height * (.9 + row * .05)), s.width * (.15 + _r(i + 9, 153 + row) * .05),
            _fill(_a(const [0xFFE6DCFF, 0xFFF5E6FA, 0xFFFFFFFF][row])));
      }
      c.drawRect(Rect.fromLTRB(0, s.height * (.94 + row * .05), s.width, s.height),
          _fill(_a(const [0xFFE6DCFF, 0xFFF5E6FA, 0xFFFFFFFF][row])));
    }
  }

  // Cinema: telão, feixe do projetor, cortinas, plateia e pipoca.
  void _cinema(Canvas c, Size s) {
    _bg(c, s, [0xFF0E0C13, 0xFF1A1620, 0xFF120F17]);
    final screen = Rect.fromLTWH(s.width * .13, s.height * .13, s.width * .74, s.height * .27);
    final flick = math.sin(t * _tau * 18) * .04 + math.sin(t * _tau * 7) * .03;
    _glow(c, screen.center, s.width * .9, _a(0xFFBFD4FF, .22 + flick));
    // Feixe de luz com poeirinha.
    final lens = Offset(s.width * .5, s.height * .93);
    c.drawPath(
      Path()
        ..moveTo(lens.dx, lens.dy)
        ..lineTo(screen.left, screen.bottom)
        ..lineTo(screen.right, screen.bottom)
        ..close(),
      _fill(_a(0xFFDDE6FF, .07 + flick * .4)),
    );
    c.drawRect(screen.inflate(7), _fill(_a(0xFF000000)));
    c.drawRect(screen, _fill(_a(0xFFE9E3D0)));
    c.save();
    c.clipRect(screen);
    // Em cartaz: um foguete dando a volta na lua.
    final moon = screen.center.translate(-screen.width * .12, 4);
    c.drawRect(screen, _fill(_a(0xFF25304F)));
    for (var i = 0; i < 26; i++) {
      c.drawCircle(
        Offset(screen.left + _r(i, 160) * screen.width, screen.top + _r(i, 161) * screen.height),
        1 + _r(i, 162),
        _fill(_a(0xFFFFFFFF, .4 + .5 * (.5 + .5 * math.sin(t * _tau * 4 + i)))),
      );
    }
    final mr = screen.height * .3;
    final fly = t * _tau * 2;
    void rocket() {
      final q = moon + Offset(math.cos(fly) * mr * 1.9, math.sin(fly) * mr * .75);
      c.save();
      c.translate(q.dx, q.dy);
      c.rotate(math.atan2(math.cos(fly) * .75, -math.sin(fly) * 1.9));
      c.drawPath(
        Path()
          ..moveTo(-13, -4)
          ..lineTo(-24 - math.sin(t * _tau * 30) * 4, 0)
          ..lineTo(-13, 4)
          ..close(),
        _fill(_a(0xFFFFA24C)),
      );
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 30, height: 12), _fill(_a(0xFFF8F2E9)));
      c.drawCircle(const Offset(5, 0), 3, _fill(_a(0xFF56B9EE)));
      c.restore();
    }

    if (math.sin(fly) < 0) rocket();
    c.drawCircle(moon, mr, _fill(_a(0xFFF1E3B4)));
    for (final (x, y, k) in [(-.35, -.25, .2), (.3, .1, .26), (-.1, .45, .15)]) {
      c.drawCircle(moon.translate(x * mr, y * mr), k * mr, _fill(_a(0xFFD9C78F)));
    }
    if (math.sin(fly) >= 0) rocket();
    c.drawRect(screen, _fill(_a(0xFFFFFFFF, .04 + flick)));
    c.restore();
    // Cortinas e lambrequim.
    for (final side in [0, 1]) {
      for (var i = 0; i < 4; i++) {
        final w = s.width * .035;
        final x = side == 0 ? i * w - 4 : s.width - (i + 1) * w + 4;
        final sway = math.sin(t * _tau * 2 + i) * 2;
        c.drawPath(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x + w + 1, 0)
            ..quadraticBezierTo(x + w + 1 + sway, s.height * .3, x + w + 1, s.height * .56)
            ..lineTo(x, s.height * .56)
            ..close(),
          _fill(_a(i.isEven ? 0xFFA3242C : 0xFF7E1820)),
        );
      }
    }
    for (var i = 0; i < 7; i++) {
      final w = s.width / 7;
      c.drawOval(Rect.fromLTWH(i * w - 2, -s.height * .07, w + 4, s.height * .14),
          _fill(_a(i.isEven ? 0xFFB92C35 : 0xFF9A2029)));
      c.drawArc(Rect.fromLTWH(i * w - 2, -s.height * .07, w + 4, s.height * .14), .3, math.pi - .6,
          false, _stroke(_a(0xFFF2C14E), 3));
    }
    // Luzinhas correndo em volta da tela.
    for (var i = 0; i < 24; i++) {
      final k = i / 24;
      final x = screen.left - 4 + k * (screen.width + 8);
      final on = (i + (t * 48).floor()) % 3 == 0;
      c.drawCircle(Offset(x, screen.bottom + 15), 2.8, _fill(_a(0xFFF2C14E, on ? 1 : .3)));
    }
    for (var i = 0; i < 12; i++) {
      final p = (_r(i, 163) + t) % 1;
      final y = lens.dy - (lens.dy - screen.bottom) * p;
      c.drawCircle(
        Offset(lens.dx + (_r(i, 164) - .5) * screen.width * p, y),
        1.2,
        _fill(_a(0xFFFFFFFF, .5 * math.sin(p * math.pi))),
      );
    }
    // Pipocas pulando com a escrita.
    for (var i = 0; i < 6 + _extra(10); i++) {
      final p = (t * 3 + _r(i, 165)) % 1;
      final o = Offset(
        s.width * (.2 + _r(i, 166) * .6) + (p - .5) * 40 * (_r(i, 167) - .5),
        s.height * .86 - math.sin(p * math.pi) * s.height * (.08 + _r(i, 168) * .16),
      );
      for (final (x, y) in [(-3.5, 0.0), (3.5, -1.0), (0.0, -4.0), (0.0, 3.0)]) {
        c.drawCircle(o.translate(x, y), 4.2, _fill(_a(0xFFFFF3D0)));
      }
      c.drawCircle(o, 2, _fill(_a(0xFFE9B95F)));
    }
    // Poltronas.
    for (var row = 0; row < 3; row++) {
      final n = 5 + (row.isOdd ? 1 : 0);
      final w = s.width / 5, y = s.height * (.76 + row * .085);
      for (var i = 0; i < n; i++) {
        final x = (i - (row.isOdd ? .5 : 0)) * w;
        c.drawRRect(
          RRect.fromRectAndCorners(Rect.fromLTWH(x + 4, y, w - 8, s.height * .12),
              topLeft: const Radius.circular(18), topRight: const Radius.circular(18)),
          _fill(_a(const [0xFF4E1A22, 0xFF64202A, 0xFF7E2631][row])),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x + 13, y + 9, w - 26, s.height * .04), const Radius.circular(9)),
          _fill(_a(const [0xFF60222C, 0xFF7A2A36, 0xFF97313D][row])),
        );
      }
    }
  }

  // Fazenda: celeiro, moinho girando, cerca e ovelhas pastando.
  void _farm(Canvas c, Size s) {
    _bg(c, s, [0xFF9FD8EE, 0xFFD5EEF0, 0xFFFFF3CF]);
    final sun = Offset(s.width * .2, s.height * .16);
    _glow(c, sun, s.width * .34, _a(0xFFFFE27A, .7));
    c.drawCircle(sun, s.width * .075, _fill(_a(0xFFFFD84F)));
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3 + .2) % 1;
      _cloud(c, Offset(p * (s.width + 220) - 110, s.height * (.09 + i * .09)),
          .7 - i * .13, _a(0xFFFFFFFF, .9));
    }
    c.drawPath(_wave(s, s.height * .56, 16, .8, .6), _fill(_a(0xFFB5D98A)));
    // Moinho.
    final hub = Offset(s.width * .24, s.height * .42);
    c.drawPath(
      Path()
        ..moveTo(hub.dx - 15, hub.dy)
        ..lineTo(hub.dx + 15, hub.dy)
        ..lineTo(hub.dx + 27, s.height * .62)
        ..lineTo(hub.dx - 27, s.height * .62)
        ..close(),
      _fill(_a(0xFFFBF1DF)),
    );
    c.drawPath(
      Path()
        ..moveTo(hub.dx - 19, hub.dy)
        ..quadraticBezierTo(hub.dx, hub.dy - 34, hub.dx + 19, hub.dy)
        ..close(),
      _fill(_a(0xFFB5524A)),
    );
    c.save();
    c.translate(hub.dx, hub.dy);
    c.rotate(t * _tau * 2);
    for (var i = 0; i < 4; i++) {
      c.save();
      c.rotate(i * math.pi / 2);
      final len = s.height * .115;
      c.drawRect(Rect.fromLTWH(2, 9, 15, len - 9), _fill(_a(0xFFFFFFFF, .92)));
      final slat = _stroke(_a(0xFF9C6B4A), 1.4);
      for (var k = 1; k < 5; k++) {
        c.drawLine(Offset(2, 9 + k * (len - 9) / 5), Offset(17, 9 + k * (len - 9) / 5), slat);
      }
      c.drawLine(Offset.zero, Offset(0, len), _stroke(_a(0xFF7A4E34), 4));
      c.restore();
    }
    c.drawCircle(Offset.zero, 6, _fill(_a(0xFF7A4E34)));
    c.restore();
    // Celeiro.
    final b = Rect.fromLTWH(s.width * .52, s.height * .46, s.width * .38, s.height * .17);
    c.drawPath(
      Path()
        ..moveTo(b.left, b.bottom)
        ..lineTo(b.left, b.top)
        ..lineTo(b.left + b.width * .2, b.top - b.height * .42)
        ..lineTo(b.center.dx, b.top - b.height * .66)
        ..lineTo(b.right - b.width * .2, b.top - b.height * .42)
        ..lineTo(b.right, b.top)
        ..lineTo(b.right, b.bottom)
        ..close(),
      _fill(_a(0xFFC4433A)),
    );
    c.drawPath(
      Path()
        ..moveTo(b.left - 8, b.top + 5)
        ..lineTo(b.left + b.width * .2, b.top - b.height * .42)
        ..lineTo(b.center.dx, b.top - b.height * .68)
        ..lineTo(b.right - b.width * .2, b.top - b.height * .42)
        ..lineTo(b.right + 8, b.top + 5),
      _stroke(_a(0xFF6E3B34), 9),
    );
    final door = Rect.fromLTWH(b.center.dx - b.width * .19, b.bottom - b.height * .62, b.width * .38, b.height * .62);
    final trim = _stroke(_a(0xFFFFF6E8), 3.4);
    c.drawRect(door, _fill(_a(0xFFA8342C)));
    c.drawRect(door, trim);
    c.drawLine(door.topLeft, door.bottomRight, trim);
    c.drawLine(door.topRight, door.bottomLeft, trim);
    c.drawCircle(Offset(b.center.dx, b.top - b.height * .22), b.height * .13, _fill(_a(0xFFFFF6E8)));
    c.drawCircle(Offset(b.center.dx, b.top - b.height * .22), b.height * .09, _fill(_a(0xFF6E3B34)));
    c.drawPath(_wave(s, s.height * .64, 12, 1, 2.4), _fill(_a(0xFF97C66B)));
    // Ovelhas: comem e levantam a cabeça.
    void sheep(Offset o, double k, double phase, int dir) {
      final nod = math.max(0.0, math.sin(t * _tau * 2 + phase)) * 13 * k;
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(dir * k, k);
      final leg = _stroke(_a(0xFF4A3B3B), 5);
      for (final x in [-13.0, -5.0, 8.0, 15.0]) {
        c.drawLine(Offset(x, -12), Offset(x, 0), leg);
      }
      final wool = _fill(_a(0xFFFFFDF6));
      for (final (x, y, r) in [(-15.0, -22.0, 12.0), (-4.0, -29.0, 13.0), (9.0, -28.0, 13.0), (17.0, -19.0, 11.0), (0.0, -17.0, 14.0)]) {
        c.drawCircle(Offset(x, y), r, wool);
      }
      final h = Offset(28, -27 + nod / k);
      c.drawOval(Rect.fromCenter(center: h, width: 17, height: 14), _fill(_a(0xFF4A3B3B)));
      c.drawCircle(h.translate(-5, -7), 6.5, wool);
      c.drawCircle(h.translate(4, -2), 1.6, _fill(_a(0xFFFFFFFF)));
      c.restore();
    }

    sheep(Offset(s.width * .3, s.height * .73), .85, 0, 1);
    sheep(Offset(s.width * .74, s.height * .75), 1, 2.4, -1);
    c.drawPath(_wave(s, s.height * .79, 10, 1.3, 4), _fill(_a(0xFF7CB257)));
    sheep(Offset(s.width * .5, s.height * .88), 1.35, 4.2, 1);
    // Cerca e capim.
    final fence = _fill(_a(0xFFFBF1DF));
    final y = s.height * .915;
    for (final d in [12.0, 32.0]) {
      c.drawRect(Rect.fromLTWH(0, y + d, s.width, 7), fence);
    }
    for (var x = 8.0; x < s.width; x += 40) {
      c.drawPath(
        Path()
          ..moveTo(x, y + 56)
          ..lineTo(x, y + 6)
          ..lineTo(x + 7, y - 4)
          ..lineTo(x + 14, y + 6)
          ..lineTo(x + 14, y + 56)
          ..close(),
        fence,
      );
    }
    for (var i = 0; i < (s.width / 9).round(); i++) {
      final x = i * 9.0;
      c.drawLine(
        Offset(x, s.height + 4),
        Offset(x + math.sin(t * _tau * 2 + i * .5) * 5, s.height - 12 - _r(i, 200) * 20),
        _stroke(_a(i.isEven ? 0xFF5F9A40 : 0xFF6FAE4C), 4),
      );
    }
  }

  // Abissal: águas-vivas, peixes-lanterna e corais que brilham no escuro.
  void _abyss(Canvas c, Size s) {
    _bg(c, s, [0xFF0B2A47, 0xFF071A30, 0xFF030B17]);
    for (var i = 0; i < 4; i++) {
      final x = s.width * (.1 + i * .27) + math.sin(t * _tau + i) * 14;
      c.drawPath(
        Path()
          ..moveTo(x, -10)
          ..lineTo(x + 46, -10)
          ..lineTo(x + 6, s.height * .5)
          ..lineTo(x - 66, s.height * .5)
          ..close(),
        _fill(_a(0xFF4FA3C9, .05 + .025 * math.sin(t * _tau * 2 + i))),
      );
    }
    const lights = [0xFF5CF2E3, 0xFFB58CFF, 0xFFFF7FC0, 0xFF6FC0FF];
    void jelly(Offset o, double r, int hex, double phase) {
      final pulse = math.sin(t * _tau * 5 + phase);
      final w = r * (1 + pulse * .09), h = r * (1 - pulse * .12);
      _glow(c, o, r * 2.7, _a(hex, .3));
      for (var i = 0; i < 6; i++) {
        final x = o.dx + (i - 2.5) * w * .33;
        final path = Path()..moveTo(x, o.dy);
        for (var k = 1; k <= 8; k++) {
          path.lineTo(
            x + math.sin(t * _tau * 4 + phase + k * .8 + i) * 2.2 * k * r / 30,
            o.dy + k * r * (i.isEven ? .33 : .25),
          );
        }
        c.drawPath(path, _stroke(_a(hex, .55), i.isEven ? 2.6 : 1.6));
      }
      final bell = Path()
        ..moveTo(o.dx - w, o.dy)
        ..cubicTo(o.dx - w, o.dy - h * 1.5, o.dx + w, o.dy - h * 1.5, o.dx + w, o.dy);
      for (var i = 0; i < 5; i++) {
        final x = o.dx + w - (i + 1) * w * .4;
        bell.quadraticBezierTo(x + w * .2, o.dy + h * .28, x, o.dy);
      }
      c.drawPath(bell..close(), _fill(_a(hex, .5)));
      c.drawOval(
          Rect.fromCenter(center: o.translate(-w * .28, -h * .66), width: w * .6, height: h * .34),
          _fill(_a(0xFFFFFFFF, .4)));
      c.drawPath(bell, _stroke(_a(hex, .95), 2));
    }

    for (final (x, y, r, hex, ph) in [
      (.72, .2, 34.0, 0xFFB58CFF, 0.0),
      (.24, .33, 24.0, 0xFFFF7FC0, 1.6),
      (.8, .52, 18.0, 0xFF5CF2E3, 3.0),
      (.42, .13, 14.0, 0xFF6FC0FF, 4.2),
    ]) {
      jelly(
        Offset(s.width * x + math.sin(t * _tau + ph) * 12,
            s.height * y + math.sin(t * _tau * 2 + ph) * 16),
        r,
        hex,
        ph,
      );
    }
    // Peixe-lanterna que cruza o fundo.
    final p = (t + .28) % 1;
    final f = Offset(p * (s.width + 240) - 120, s.height * .67 + math.sin(t * _tau * 2) * 14);
    final lure = f.translate(56, -20 + math.sin(t * _tau * 6) * 4);
    _glow(c, lure, 88, _a(0xFFFFF0A0, .5));
    c.drawPath(
      Path()
        ..moveTo(f.dx + 6, f.dy - 24)
        ..quadraticBezierTo(f.dx + 30, f.dy - 62, lure.dx, lure.dy),
      _stroke(_a(0xFF2F5876), 3),
    );
    c.drawCircle(lure, 6.5, _fill(_a(0xFFFFF6C4)));
    final skin = _a(0xFF1D3F5B);
    final tail = math.sin(t * _tau * 14) * 7;
    c.drawPath(
      Path()
        ..moveTo(f.dx - 28, f.dy)
        ..lineTo(f.dx - 58, f.dy - 19 + tail)
        ..lineTo(f.dx - 49, f.dy + tail)
        ..lineTo(f.dx - 58, f.dy + 19 + tail)
        ..close(),
      _fill(skin),
    );
    c.drawOval(Rect.fromCenter(center: f, width: 78, height: 54), _fill(skin));
    c.drawPath(
      Path()
        ..moveTo(f.dx + 40, f.dy - 2)
        ..quadraticBezierTo(f.dx + 14, f.dy + 25, f.dx + 6, f.dy + 6)
        ..close(),
      _fill(_a(0xFF0A1626)),
    );
    for (var i = 0; i < 4; i++) {
      final x = f.dx + 12 + i * 7;
      c.drawPath(
        Path()
          ..moveTo(x, f.dy + 4.5 - i * 1.6)
          ..lineTo(x + 5, f.dy + 4 - i * 1.6)
          ..lineTo(x + 2.5, f.dy + 11 - i * 1.2)
          ..close(),
        _fill(_a(0xFFE6F6FF)),
      );
    }
    c.drawCircle(f.translate(16, -9), 6.5, _fill(_a(0xFFE6F6FF)));
    c.drawCircle(f.translate(18, -9), 3, _fill(_a(0xFF071728)));
    // Corais luminosos no chão.
    c.drawPath(_wave(s, s.height * .87, 13, 1.1, 2), _fill(_a(0xFF0A2036)));
    void coral(Offset o, double len, double v, int depth, int hex) {
      final end = o + Offset(math.cos(v), math.sin(v)) * len;
      c.drawLine(o, end, _stroke(_a(hex, .8), depth * 2.2));
      if (depth == 1) {
        final on = .5 + .5 * math.sin(t * _tau * 3 + o.dx);
        _glow(c, end, 13, _a(hex, .6 * on));
        c.drawCircle(end, 2.6, _fill(_a(0xFFFFFFFF, .4 + .6 * on)));
        return;
      }
      final sway = math.sin(t * _tau * 2 + o.dx) * .04;
      coral(end, len * .74, v - .48 + sway, depth - 1, hex);
      coral(end, len * .74, v + .44 + sway, depth - 1, hex);
    }

    for (var i = 0; i < 5; i++) {
      coral(Offset(s.width * (.07 + i * .22), s.height * (.92 + (i % 2) * .04)),
          s.height * (.035 + _r(i, 210) * .02), -math.pi / 2, 4, lights[i % 4]);
    }
    c.drawPath(_wave(s, s.height * .95, 9, 1.5, 4), _fill(_a(0xFF040E1B)));
    for (var i = 0; i < 34 + _extra(24); i++) {
      final k = (_r(i, 211) + t * (1 + i % 2)) % 1;
      c.drawCircle(
        Offset(_r(i, 212) * s.width + math.sin(k * 9 + i) * 8, s.height * (1 - k)),
        .8 + _r(i, 213) * 1.6,
        _fill(_a(lights[i % 4], .75 * math.sin(k * math.pi))),
      );
    }
  }

  // Acampamento: barraca acesa, fogueira, lago e estrelas cadentes.
  void _camp(Canvas c, Size s) {
    _bg(c, s, [0xFF171A33, 0xFF2D3057, 0xFF5B4568]);
    _stars(c, s, 90, .55, _a(0xFFFFF6DC));
    final moon = Offset(s.width * .78, s.height * .13);
    _glow(c, moon, s.width * .24, _a(0xFFFFF0C4, .4));
    c.drawCircle(moon, s.width * .06, _fill(_a(0xFFFFF3D2)));
    c.drawCircle(moon.translate(-s.width * .017, -s.width * .012), s.width * .013, _fill(_a(0xFFE9D9AC)));
    c.drawCircle(moon.translate(s.width * .02, s.width * .02), s.width * .01, _fill(_a(0xFFE9D9AC)));
    // Uma estrela cadente por volta.
    final fall = ((t - .3) / .12).clamp(0.0, 1.0);
    if (fall > 0 && fall < 1) {
      final o = Offset(s.width * (.1 + fall * .5), s.height * (.08 + fall * .16));
      c.drawLine(o, o.translate(-52, -29), _stroke(_a(0xFFFFFFFF, .8 * math.sin(fall * math.pi)), 2.4));
    }
    for (var layer = 0; layer < 2; layer++) {
      final base = s.height * (.58 + layer * .04);
      final p = Path()..moveTo(-10, base + 60);
      for (var i = 0; i <= 8; i++) {
        p.lineTo(s.width * i / 8 + (layer * 17), base - (i.isEven ? .03 : .12 + _r(i, 220 + layer) * .06) * s.height);
      }
      p
        ..lineTo(s.width + 20, base + 60)
        ..close();
      c.drawPath(p, _fill(_a(layer == 0 ? 0xFF474268 : 0xFF38365A)));
    }
    // Lago com o reflexo da lua.
    c.drawRect(Rect.fromLTRB(0, s.height * .6, s.width, s.height * .74), _fill(_a(0xFF3E4A78)));
    for (var i = 0; i < 8; i++) {
      final w = s.width * (.05 + _r(i, 222) * .08) * (1 + .3 * math.sin(t * _tau * 3 + i));
      c.drawLine(
        Offset(moon.dx - w, s.height * (.615 + i * .014)),
        Offset(moon.dx + w, s.height * (.615 + i * .014)),
        _stroke(_a(0xFFFFF0C4, .45), 2.6),
      );
    }
    _pines(c, s, s.height * .665, 24, 2, _a(0xFF23233D));
    c.drawPath(_wave(s, s.height * .72, 9, 1, 1), _fill(_a(0xFF2B3A3C)));
    final flick = .5 + .3 * math.sin(t * _tau * 13) + .2 * math.sin(t * _tau * 21 + 1);
    final fire = Offset(s.width * .7, s.height * .87);
    _glow(c, fire, s.width * (.5 + .04 * flick), _a(0xFFFF9A3D, .42));
    // Barraca com luz dentro.
    final top = Offset(s.width * .29, s.height * .6);
    final by = s.height * .84;
    _glow(c, Offset(top.dx, by - 34), s.width * .32, _a(0xFFFFC56B, .3));
    c.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(s.width * .55, by - 14)
        ..lineTo(s.width * .43, by)
        ..close(),
      _fill(_a(0xFFC25A2E)),
    );
    c.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(s.width * .43, by)
        ..lineTo(s.width * .06, by)
        ..close(),
      _fill(_a(0xFFF08A3E)),
    );
    c.drawPath(
      Path()
        ..moveTo(top.dx - 2, top.dy + (by - top.dy) * .24)
        ..lineTo(s.width * .325, by)
        ..lineTo(s.width * .175, by)
        ..close(),
      _fill(_a(0xFFFFE2A0)),
    );
    c.drawPath(
      Path()
        ..moveTo(top.dx - 2, top.dy + (by - top.dy) * .24)
        ..lineTo(s.width * .175, by)
        ..lineTo(s.width * .13, by)
        ..close(),
      _fill(_a(0xFFD8702F)),
    );
    // Bandeirolas de lampadinhas entre a barraca e o pinheiro.
    final line = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(s.width * .62, s.height * .66, s.width + 5, s.height * .53);
    c.drawPath(line, _stroke(_a(0xFF171A33), 2));
    for (final m in line.computeMetrics()) {
      for (var i = 1; i < 9; i++) {
        final o = m.getTangentForOffset(m.length * i / 9)!.position.translate(0, 6);
        final on = .55 + .45 * math.sin(t * _tau * 4 + i * 1.4);
        _glow(c, o, 17, _a(0xFFFFD98A, .5 * on));
        c.drawCircle(o, 4, _fill(_a(0xFFFFE9B4, .5 + .5 * on)));
      }
    }
    c.drawPath(_wave(s, s.height * .92, 7, 1.4, 3), _fill(_a(0xFF1C2829)));
    // Fogueira.
    for (final v in [-.35, .35]) {
      c.save();
      c.translate(fire.dx, fire.dy + 9);
      c.rotate(v);
      c.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -5, 68, 11), const Radius.circular(5)),
          _fill(_a(0xFF6E4630)));
      c.restore();
    }
    for (final (k, hex) in [(1.0, 0xFFFF6B2C), (.7, 0xFFFFA23A), (.42, 0xFFFFE27A)]) {
      final h = 82 * k * (.86 + .22 * flick), w = 26 * k;
      final lean = math.sin(t * _tau * 7 + k * 3) * 7 * k;
      c.drawPath(
        Path()
          ..moveTo(fire.dx - w, fire.dy)
          ..cubicTo(fire.dx - w * 1.2, fire.dy - h * .5, fire.dx - w * .1 + lean, fire.dy - h * .5, fire.dx + lean, fire.dy - h)
          ..cubicTo(fire.dx + w * .4 + lean, fire.dy - h * .55, fire.dx + w * 1.3, fire.dy - h * .4, fire.dx + w, fire.dy)
          ..quadraticBezierTo(fire.dx, fire.dy + 12 * k, fire.dx - w, fire.dy),
        _fill(_a(hex)),
      );
    }
    for (var i = 0; i < 16 + _extra(22); i++) {
      final p = (_r(i, 223) + t * (4 + i % 3)) % 1;
      c.drawCircle(
        Offset(fire.dx + math.sin(p * 7 + i * 2) * (8 + p * 34), fire.dy - 40 - p * s.height * .34),
        1 + _r(i, 224) * 1.8,
        _fill(_a(0xFFFFC46B, (1 - p) * .95)),
      );
    }
  }

  // Estádio: refletores, arquibancada pulando e gramado listrado.
  void _stadium(Canvas c, Size s) {
    _bg(c, s, [0xFF0B1E33, 0xFF16385A, 0xFF1F4F6E]);
    // Arquibancada: a torcida faz ola.
    final top = s.height * .23, bottom = s.height * .5;
    c.drawRect(Rect.fromLTRB(0, top, s.width, bottom), _fill(_a(0xFF17304A)));
    const shirts = [0xFFFFE14A, 0xFF3FA45B, 0xFFFFFFFF, 0xFF3C74D6, 0xFFFFE14A, 0xFFE2584F];
    for (var row = 0; row < 8; row++) {
      final y = top + 14 + row * (bottom - top) / 8;
      final step = s.width / 17;
      for (var i = 0; i < 18; i++) {
        final n = row * 18 + i;
        final x = (i + (row.isOdd ? .5 : 0)) * step;
        final wave = math.pow(math.max(0, math.sin(t * _tau * 2 - i * .37)), 6) * 9;
        final o = Offset(x, y - wave);
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, 11), width: step * .72, height: 15), const Radius.circular(5)),
          _fill(_a(shirts[(_r(n, 230) * 6).floor()], .82)),
        );
        c.drawCircle(o, step * .23, _fill(_a(const [0xFFF1C7A0, 0xFFB97B53, 0xFF7C4B33, 0xFFE0A97C][n % 4])));
      }
    }
    // Torcida na penumbra: o texto das notas passa por cima dela.
    c.drawRect(Rect.fromLTRB(0, top, s.width, bottom), _fill(_a(0xFF0E2438, .5)));
    c.drawRect(Rect.fromLTRB(0, bottom - 4, s.width, bottom + 13), _fill(_a(0xFFF4FFF2)));
    for (var i = 0; i < 6; i++) {
      c.drawRect(Rect.fromLTWH(((i / 6 + t * 1) % 1) * (s.width + 90) - 90, bottom + 1, 48, 8),
          _fill(_a(i.isEven ? 0xFF1F8A4C : 0xFFFFC52E)));
    }
    // Refletores nos dois cantos.
    for (final d in [0.0, 1.0]) {
      final o = Offset(s.width * (.12 + d * .76), s.height * .1);
      c.drawRect(Rect.fromLTRB(o.dx - 4, o.dy, o.dx + 4, top), _fill(_a(0xFF60788C)));
      final dir = d == 0 ? 1 : -1;
      c.drawPath(
        Path()
          ..moveTo(o.dx - 30, o.dy)
          ..lineTo(o.dx + 30, o.dy)
          ..lineTo(o.dx + dir * s.width * .75, s.height * .9)
          ..lineTo(o.dx + dir * s.width * .1, s.height * .9)
          ..close(),
        _fill(_a(0xFFFFFFFF, .055 + .02 * math.sin(t * _tau * 3 + d))),
      );
      _glow(c, o, s.width * .3, _a(0xFFF4FAFF, .5));
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 74, height: 36), const Radius.circular(5)),
          _fill(_a(0xFF3C5266)));
      for (var i = 0; i < 8; i++) {
        c.drawCircle(o.translate(-26.0 + (i % 4) * 17.4, i < 4 ? -8 : 8), 6.4, _fill(_a(0xFFFFFFFF)));
      }
    }
    // Gramado em perspectiva.
    final far = bottom + 13;
    for (var i = 0; i < 9; i++) {
      double y(int k) => far + (s.height - far) * math.pow(k / 9, 1.5);
      c.drawRect(Rect.fromLTRB(0, y(i), s.width, y(i + 1) + 1),
          _fill(_a(i.isEven ? 0xFF2C9A55 : 0xFF258A4A)));
    }
    final chalk = _stroke(_a(0xFFFFFFFF, .82), 3.4);
    final gy = far + (s.height - far) * .09;
    c.drawLine(Offset(0, gy), Offset(s.width, gy), chalk);
    c.drawPath(
      Path()
        ..moveTo(s.width * .16, gy)
        ..lineTo(s.width * .04, gy + s.height * .13)
        ..lineTo(s.width * .96, gy + s.height * .13)
        ..lineTo(s.width * .84, gy),
      chalk,
    );
    c.drawArc(Rect.fromCenter(center: Offset(s.width * .5, gy + s.height * .13), width: s.width * .34, height: s.height * .07),
        0, math.pi, false, chalk);
    // Gol com a rede balançando quando a bola entra.
    final goal = Rect.fromLTRB(s.width * .29, gy - s.height * .105, s.width * .71, gy);
    final shot = (t * 3) % 1;
    final hit = shot > .5 ? math.max(0.0, 1 - (shot - .5) * 4) : 0.0;
    final net = _stroke(_a(0xFFFFFFFF, .42), 1.1);
    for (var i = 0; i <= 12; i++) {
      final x = goal.left + goal.width * i / 12;
      final near = 1 - ((i / 12 - .68).abs() * 3).clamp(0.0, 1.0);
      c.drawPath(
        Path()
          ..moveTo(x, goal.top)
          ..quadraticBezierTo(x + math.sin(shot * 40) * 6 * hit * near, goal.center.dy - 12 * hit * near, x, goal.bottom),
        net,
      );
    }
    for (var i = 0; i <= 5; i++) {
      final y = goal.top + goal.height * i / 5;
      c.drawLine(Offset(goal.left, y), Offset(goal.right, y), net);
    }
    c.drawPath(
      Path()
        ..moveTo(goal.left, goal.bottom)
        ..lineTo(goal.left, goal.top)
        ..lineTo(goal.right, goal.top)
        ..lineTo(goal.right, goal.bottom),
      _stroke(_a(0xFFFFFFFF), 5),
    );
    // A bola: sai da marca, faz a curva e entra no ângulo.
    final spot = Offset(s.width * .42, s.height * .84);
    final corner = Offset(goal.left + goal.width * .7, goal.top + goal.height * .4);
    final k = Curves.easeOut.transform((shot / .5).clamp(0.0, 1.0));
    final fade = shot > .84 ? 1 - (shot - .84) / .16 : 1.0;
    final ball = Offset.lerp(spot, corner, k)! + Offset(math.sin(k * math.pi) * -52, -math.sin(k * math.pi) * 46);
    final r = 19 - k * 10;
    c.drawOval(
        Rect.fromCenter(center: Offset(ball.dx, spot.dy + (gy - spot.dy) * k + r), width: r * 2, height: r * .6),
        _fill(_a(0xFF0B3A20, .4 * fade)));
    c.drawCircle(ball, r, _fill(_a(0xFFFFFFFF, fade)));
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: ball, radius: r)));
    c.translate(ball.dx, ball.dy);
    c.rotate(k * 9);
    final dark = _fill(_a(0xFF20303A, fade));
    c.drawCircle(Offset.zero, r * .34, dark);
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset.fromDirection(i * _tau / 5, r * .95), r * .3, dark);
    }
    c.restore();
    // Papel picado da torcida.
    for (var i = 0; i < 16 + _extra(26); i++) {
      final p = (_r(i, 231) + t * (1 + i % 2)) % 1;
      c.save();
      c.translate(_r(i, 232) * s.width + math.sin(p * 9 + i) * 16, s.height * (.16 + p * .6));
      c.rotate(p * 14 + i);
      c.drawRect(const Rect.fromLTWH(-3.5, -2, 7, 4),
          _fill(_a(shirts[i % 6], .9 * math.sin(p * math.pi))));
      c.restore();
    }
  }

  // Padaria: forno aceso, prateleiras de pão, vapor e farinha no ar.
  void _bakery(Canvas c, Size s) {
    _bg(c, s, [0xFFFBEBD3, 0xFFF6DDB9, 0xFFEFCFA3]);
    // Azulejos.
    final joint = _stroke(_a(0xFFEBCB9F, .75), 1.6);
    const tile = 42.0;
    for (var row = 0; row * tile < s.height * .8; row++) {
      final y = row * tile;
      c.drawLine(Offset(0, y), Offset(s.width, y), joint);
      for (var x = row.isEven ? 0.0 : tile * .75; x < s.width; x += tile * 1.5) {
        c.drawLine(Offset(x, y), Offset(x, y + tile), joint);
      }
    }
    void steam(double x, double y, double h, int salt) {
      for (var i = 0; i < 3; i++) {
        final p = (t * 3 + i / 3 + salt * .17) % 1;
        final path = Path()..moveTo(x + (i - 1) * 13, y - p * h);
        for (var k = 1; k < 7; k++) {
          path.lineTo(x + (i - 1) * 13 + math.sin(k * 1.1 + t * _tau * 3 + i) * 5,
              y - p * h - k * h * .06);
        }
        c.drawPath(path, _stroke(_a(0xFFFFFFFF, .85 * math.sin(p * math.pi)), 5));
      }
    }

    void loaf(Offset o, double w, double h, int hex) {
      final body = Path()
        ..moveTo(o.dx - w, o.dy)
        ..cubicTo(o.dx - w * 1.15, o.dy - h * 1.35, o.dx + w * 1.15, o.dy - h * 1.35, o.dx + w, o.dy)
        ..close();
      c.drawPath(body, _fill(_a(hex)));
      c.save();
      c.clipPath(body);
      for (var i = -1; i <= 1; i++) {
        c.drawLine(Offset(o.dx + i * w * .52 - 7, o.dy - h * .4), Offset(o.dx + i * w * .52 + 7, o.dy - h * .95),
            _stroke(_a(0xFFFFE3AE), 5));
      }
      c.restore();
    }

    void croissant(Offset o, double r) {
      for (var i = 0; i < 5; i++) {
        final v = math.pi + (i + .5) / 5 * math.pi;
        final k = 1 - (i - 2).abs() * .2;
        c.drawCircle(o + Offset(math.cos(v) * r, math.sin(v) * r * .62), r * .44 * k,
            _fill(_a(i.isEven ? 0xFFD98B3E : 0xFFE8A353)));
      }
    }

    for (final (y, side) in [(.23, 0), (.4, 1)]) {
      final floor = s.height * y;
      c.drawRect(Rect.fromLTWH(s.width * .05, floor, s.width * .9, 11), _fill(_a(0xFF9A6238)));
      c.drawRect(Rect.fromLTWH(s.width * .05, floor + 11, s.width * .9, 5), _fill(_a(0xFF7A4826, .5)));
      for (var i = 0; i < 4; i++) {
        final o = Offset(s.width * (.17 + i * .22), floor);
        if ((i + side).isEven) {
          loaf(o, s.width * .09, s.height * .05, const [0xFFD08138, 0xFFC06F2C][side]);
        } else {
          croissant(o.translate(0, 2), s.width * .062);
        }
      }
      steam(s.width * (side == 0 ? .17 : .61), floor - s.height * .055, s.height * .055, side);
    }
    // Forno de tijolos com fogo.
    final oven = Rect.fromLTWH(s.width * .2, s.height * .5, s.width * .6, s.height * .29);
    final dome = Path()
      ..moveTo(oven.left, oven.bottom)
      ..lineTo(oven.left, oven.top + oven.height * .45)
      ..cubicTo(oven.left, oven.top - oven.height * .14, oven.right, oven.top - oven.height * .14, oven.right,
          oven.top + oven.height * .45)
      ..lineTo(oven.right, oven.bottom)
      ..close();
    c.drawPath(dome, _fill(_a(0xFFC46B45)));
    c.save();
    c.clipPath(dome);
    final mortar = _stroke(_a(0xFFE09A72), 2.6);
    for (var row = 0; row < 13; row++) {
      final y = oven.top + row * oven.height / 12;
      c.drawLine(Offset(oven.left, y), Offset(oven.right, y), mortar);
      for (var x = oven.left + (row.isEven ? 0 : 17); x < oven.right; x += 34) {
        c.drawLine(Offset(x, y), Offset(x, y + oven.height / 12), mortar);
      }
    }
    c.restore();
    final mouth = Path()
      ..moveTo(oven.center.dx - oven.width * .3, oven.bottom - 12)
      ..lineTo(oven.center.dx - oven.width * .3, oven.center.dy + oven.height * .1)
      ..cubicTo(oven.center.dx - oven.width * .3, oven.center.dy - oven.height * .28,
          oven.center.dx + oven.width * .3, oven.center.dy - oven.height * .28, oven.center.dx + oven.width * .3,
          oven.center.dy + oven.height * .1)
      ..lineTo(oven.center.dx + oven.width * .3, oven.bottom - 12)
      ..close();
    c.drawPath(mouth, _stroke(_a(0xFF8A4A30), 13));
    c.drawPath(mouth, _fill(_a(0xFF3A1A10)));
    c.save();
    c.clipPath(mouth);
    final flick = math.sin(t * _tau * 11) * .5 + math.sin(t * _tau * 17) * .5;
    _glow(c, Offset(oven.center.dx, oven.bottom - 26), oven.width * .42, _a(0xFFFF9A3D, .85));
    for (var i = 0; i < 7; i++) {
      final x = oven.center.dx + (i - 3) * oven.width * .085;
      final h = oven.height * (.27 + _r(i, 240) * .14) * (1 + .16 * math.sin(t * _tau * (9 + i % 3) + i * 2));
      c.drawPath(
        Path()
          ..moveTo(x - 14, oven.bottom - 10)
          ..quadraticBezierTo(x - 9, oven.bottom - h * .6, x + flick * 4, oven.bottom - h - 10)
          ..quadraticBezierTo(x + 11, oven.bottom - h * .55, x + 14, oven.bottom - 10)
          ..close(),
        _fill(_a(i.isEven ? 0xFFFF7A2C : 0xFFFFC04A)),
      );
    }
    c.restore();
    // Bancada com massa crescendo, farinha e o rolo.
    final desk = s.height * .79;
    c.drawRect(Rect.fromLTRB(0, desk, s.width, s.height), _fill(_a(0xFFB97B4C)));
    c.drawRect(Rect.fromLTRB(0, desk, s.width, desk + 12), _fill(_a(0xFFD49A66)));
    for (var i = 1; i < 5; i++) {
      c.drawLine(Offset(0, desk + 12 + i * s.height * .045), Offset(s.width, desk + 12 + i * s.height * .045),
          _stroke(_a(0xFFA56A3E), 1.8));
    }
    c.drawOval(Rect.fromCenter(center: Offset(s.width * .45, s.height * .905), width: s.width * .74, height: s.height * .07),
        _fill(_a(0xFFFFF8EA, .75)));
    final rise = 1 + .07 * math.sin(t * _tau * 2);
    final dough = Offset(s.width * .3, s.height * .915);
    c.drawPath(
      Path()
        ..moveTo(dough.dx - 54, dough.dy)
        ..cubicTo(dough.dx - 62, dough.dy - 56 * rise, dough.dx + 62, dough.dy - 56 * rise, dough.dx + 54, dough.dy)
        ..quadraticBezierTo(dough.dx, dough.dy + 13, dough.dx - 54, dough.dy),
      _fill(_a(0xFFFFEBC4)),
    );
    c.drawOval(Rect.fromCenter(center: dough.translate(-17, -27 * rise), width: 34, height: 13),
        _fill(_a(0xFFFFFFFF, .7)));
    final roll = s.width * (.7 + math.sin(t * _tau * 2) * .05);
    c.save();
    c.translate(roll, s.height * .91);
    c.rotate(-.28);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-66, -5, 132, 10), const Radius.circular(5)),
        _fill(_a(0xFFA84A16)));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-43, -12, 86, 24), const Radius.circular(9)),
        _fill(_a(0xFFEBC08A)));
    c.drawLine(const Offset(-35, -5), const Offset(35, -5), _stroke(_a(0xFFFFE3B8), 3.4));
    c.restore();
    for (var i = 0; i < 22 + _extra(26); i++) {
      final p = (_r(i, 241) + t * (1 + i % 2)) % 1;
      c.drawCircle(
        Offset(_r(i, 242) * s.width + math.sin(p * 8 + i) * 14, s.height * (.94 - p * .7)),
        1 + _r(i, 243) * 2,
        _fill(_a(0xFFFFFFFF, .8 * math.sin(p * math.pi))),
      );
    }
  }

  /// Retângulo de cantos redondos, atalho das cenas mais novas.
  void _rr(Canvas c, double x, double y, double w, double h, double r, int hex, [double alpha = 1]) =>
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)), _fill(_a(hex, alpha)));

  void _polygon(Canvas c, List<Offset> points, int hex, [double alpha = 1]) =>
      c.drawPath(Path()..addPolygon(points, true), _fill(_a(hex, alpha)));

  // Brinquedos: papel de parede, prateleira, blocos, trenzinho e bolinhas.
  void _toys(Canvas c, Size s) {
    _bg(c, s, [0xFFCDEEEA, 0xFFDDF3EC, 0xFFF1F6DF]);
    final w = s.width, h = s.height;
    for (var i = 0; i < 32; i++) {
      final o = Offset(w * ((i % 4) + ((i ~/ 4).isEven ? .25 : .75)) / 4, h * (.04 + (i ~/ 4) * .1));
      c.drawPath(_starPath(o, 7, 3), _fill(_a(0xFFFFFFFF, .75)));
    }
    _rr(c, w * .08, h * .3, w * .84, 11, 5, 0xFFD9A066);
    const tones = [0xFFE8604C, 0xFFFFC93C, 0xFF4F9BD9, 0xFF6DBE6B, 0xFFB07CD8];
    void block(double x, double y, double k, int hex, int kind) {
      _rr(c, x, y - k, k, k, k * .14, hex);
      _rr(c, x + k * .12, y - k * .88, k * .76, k * .76, k * .1, 0xFFFFFFFF, .88);
      final o = Offset(x + k / 2, y - k / 2);
      if (kind == 0) c.drawPath(_starPath(o, k * .27, k * .12), _fill(_a(hex)));
      if (kind == 1) c.drawCircle(o, k * .22, _fill(_a(hex)));
      if (kind == 2) {
        _polygon(c, [o.translate(0, -k * .24), o.translate(k * .25, k * .2), o.translate(-k * .25, k * .2)], hex);
      }
    }

    for (var i = 0; i < 3; i++) {
      block(w * (.13 + i * .125), h * .3, w * .115, tones[i], i);
    }
    block(w * .19, h * .3 - w * .115, w * .115, tones[3], 0);
    // Foguete de brinquedo na prateleira.
    final r = Offset(w * .74, h * .3);
    _polygon(c, [r.translate(-24, 0), r.translate(-12, -30), r.translate(12, -30), r.translate(24, 0)], 0xFFFFC93C);
    c.drawOval(Rect.fromCenter(center: r.translate(0, -44), width: 32, height: 86), _fill(_a(0xFFE8604C)));
    c.drawCircle(r.translate(0, -54), 8, _fill(_a(0xFFD9F2FF)));
    // Móbile balançando no alto.
    final swing = math.sin(t * _tau * 2) * .12;
    c.save();
    c.translate(w * .5, -4);
    c.rotate(swing);
    c.drawLine(Offset.zero, Offset(0, h * .06), _stroke(_a(0xFF8FA9A6), 2));
    c.drawLine(Offset(-w * .24, h * .06), Offset(w * .24, h * .06), _stroke(_a(0xFFD9A066), 5));
    for (var i = 0; i < 3; i++) {
      final o = Offset(w * (-.22 + i * .22), h * (.11 + (i == 1 ? .02 : 0)));
      c.drawLine(Offset(o.dx, h * .06), o, _stroke(_a(0xFF8FA9A6), 1.6));
      if (i == 1) {
        c.drawCircle(o.translate(0, 9), 13, _fill(_a(0xFFFFE07A)));
      } else {
        c.drawPath(_starPath(o.translate(0, 9), 14, 6), _fill(_a(tones[i == 0 ? 0 : 2])));
      }
    }
    c.restore();
    // Chão com tapete e trilho.
    final floor = h * .74;
    c.drawRect(Rect.fromLTRB(0, floor, w, h), _fill(_a(0xFFE9C08C)));
    c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .89), width: w * 1.06, height: h * .22), _fill(_a(0xFF7DB9E8)));
    final track = Rect.fromCenter(center: Offset(w * .5, h * .89), width: w * .84, height: h * .145);
    c.drawOval(track, _stroke(_a(0xFFFFFFFF, .85), 9));
    c.drawOval(track, _stroke(_a(0xFF5B8DB8), 3));
    for (var i = 3; i >= 0; i--) {
      final v = t * _tau - i * .3;
      final o = track.center + Offset(math.cos(v) * track.width / 2, math.sin(v) * track.height / 2);
      _rr(c, o.dx - 17, o.dy - 27, 34, 23, 6, tones[i]);
      if (i == 0) {
        _rr(c, o.dx - 13, o.dy - 41, 14, 16, 3, 0xFF4F9BD9);
        _rr(c, o.dx + 5, o.dy - 38, 7, 12, 2, 0xFF3B4A57);
      }
      c.drawCircle(o.translate(-9, -3), 6, _fill(_a(0xFF3B4A57)));
      c.drawCircle(o.translate(9, -3), 6, _fill(_a(0xFF3B4A57)));
    }
    // Bolinhas que quicam.
    for (var i = 0; i < 4 + _extra(4); i++) {
      final k = (t * (5 + i % 3) + _r(i, 300)) % 1;
      final x = w * (.1 + _r(i, 301) * .8);
      final y = floor + 14 - math.sin(k * math.pi) * h * (.1 + _r(i, 302) * .2);
      c.drawCircle(Offset(x, y), 11, _fill(_a(tones[i % 5])));
      c.drawCircle(Offset(x - 3.5, y - 4), 3, _fill(_a(0xFFFFFFFF, .7)));
    }
  }

  Path _starPath(Offset o, double r, double inner, [int points = 5]) {
    final p = Path();
    for (var i = 0; i < points * 2; i++) {
      final q = o + Offset.fromDirection(-math.pi / 2 + i * math.pi / points, i.isEven ? r : inner);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    return p..close();
  }

  // Piquenique: morro, árvore, toalha xadrez, cesta e formigas em fila.
  void _picnic(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFBFE6F5, 0xFFE8F5EC, 0xFFFFF3DD]);
    for (var i = 0; i < 2; i++) {
      final p = (t + i * .5) % 1;
      _cloud(c, Offset(p * (w + 220) - 110, h * (.1 + i * .1)), .72 - i * .14, _a(0xFFFFFFFF, .92));
    }
    c.drawPath(_wave(s, h * .46, 18, .7, 1), _fill(_a(0xFFA9D68A)));
    _rr(c, w * .77, h * .27, 22, h * .2, 8, 0xFF8A5A3C);
    for (final (x, y, r) in [(.7, .25, .12), (.87, .24, .13), (.78, .17, .14), (.8, .29, .11)]) {
      c.drawCircle(Offset(w * x + math.sin(t * _tau + x * 9) * 3, h * y), w * r, _fill(_a(0xFF6DB064)));
    }
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(w * (.66 + _r(i, 310) * .26), h * (.13 + _r(i, 311) * .16)), 6, _fill(_a(0xFFE2484B)));
    }
    c.drawPath(_wave(s, h * .52, 12, 1.1, 3), _fill(_a(0xFF8CC76C)));
    // A toalha em perspectiva, com o xadrez de verdade.
    final tl = Offset(w * .16, h * .6), tr = Offset(w * .84, h * .6);
    final bl = Offset(-w * .1, h * .93), br = Offset(w * 1.1, h * .93);
    Offset at(double u, double v) {
      final k = math.pow(v, 1.25).toDouble();
      return Offset.lerp(Offset.lerp(tl, tr, u), Offset.lerp(bl, br, u), k)!;
    }

    _polygon(c, [tl, tr, br, bl], 0xFFFFFDF8);
    for (var i = 0; i < 9; i += 2) {
      _polygon(c, [at(i / 9, 0), at((i + 1) / 9, 0), at((i + 1) / 9, 1), at(i / 9, 1)], 0xFFE2484B, .5);
      _polygon(c, [at(0, i / 9), at(1, i / 9), at(1, (i + 1) / 9), at(0, (i + 1) / 9)], 0xFFE2484B, .5);
    }
    // Cesta.
    final b = Offset(w * .33, h * .72);
    c.drawArc(Rect.fromCenter(center: b.translate(0, -34), width: 98, height: 92), math.pi, math.pi, false, _stroke(_a(0xFF9A6238), 8));
    _polygon(c, [b.translate(-58, -38), b.translate(58, -38), b.translate(48, 16), b.translate(-48, 16)], 0xFFC98B4E);
    for (var row = 0; row < 4; row++) {
      for (var i = 0; i < 7; i++) {
        if ((i + row).isOdd) continue;
        _rr(c, b.dx - 49 + i * 14, b.dy - 34 + row * 12, 13, 10, 3, 0xFFE0AA6A);
      }
    }
    _rr(c, b.dx - 62, b.dy - 44, 124, 11, 5, 0xFF9A6238);
    // Suco, melancia e morangos.
    _rr(c, w * .62, h * .665, 26, 44, 6, 0xFFFFB24D, .92);
    c.drawLine(Offset(w * .62 + 17, h * .69), Offset(w * .62 + 27, h * .64), _stroke(_a(0xFFE2484B), 4));
    final m = Offset(w * .78, h * .77);
    c.drawArc(Rect.fromCircle(center: m, radius: 36), 0, math.pi, true, _fill(_a(0xFF4F9A50)));
    c.drawArc(Rect.fromCircle(center: m, radius: 30), 0, math.pi, true, _fill(_a(0xFFFF6A6A)));
    for (var i = 0; i < 5; i++) {
      c.drawOval(Rect.fromCenter(center: m.translate(-19 + i * 9.5, 9 + (i % 2) * 7), width: 3.4, height: 5.4), _fill(_a(0xFF47241F)));
    }
    void berry(Offset o, double k) {
      c.drawPath(Path()
        ..moveTo(o.dx, o.dy + 15 * k)
        ..cubicTo(o.dx - 20 * k, o.dy + 3 * k, o.dx - 13 * k, o.dy - 13 * k, o.dx, o.dy - 8 * k)
        ..cubicTo(o.dx + 13 * k, o.dy - 13 * k, o.dx + 20 * k, o.dy + 3 * k, o.dx, o.dy + 15 * k), _fill(_a(0xFFE2333F)));
      c.drawPath(_starPath(o.translate(0, -9 * k), 9 * k, 4 * k), _fill(_a(0xFF4F9A50)));
      for (final (x, y) in [(-5.0, 0.0), (4.0, -1.0), (0.0, 6.0)]) {
        c.drawCircle(o.translate(x * k, y * k), 1.3 * k, _fill(_a(0xFFFFE8A8)));
      }
    }

    berry(Offset(w * .52, h * .81), 1);
    berry(Offset(w * .6, h * .83), .85);
    berry(Offset(w * .45, h * .84), .8);
    // Formigas levando migalhas, em fila.
    for (var i = 0; i < 8; i++) {
      final p = (t + i / 8) % 1;
      final o = Offset(p * (w + 60) - 30, h * .955 + math.sin(p * 18) * 5);
      for (final (dx, r) in [(-6.0, 4.0), (0.0, 3.0), (5.5, 3.6)]) {
        c.drawCircle(o.translate(dx, 0), r, _fill(_a(0xFF47241F)));
      }
      final step = math.sin(t * _tau * 30 + i) * 2;
      for (final dx in [-3.0, 0.0, 3.0]) {
        c.drawLine(o.translate(dx, 2), o.translate(dx + step, 7), _stroke(_a(0xFF47241F), 1.3));
      }
      if (i.isEven) _rr(c, o.dx - 4, o.dy - 12, 9, 7, 2, 0xFFFFE2A8);
    }
    for (var i = 0; i < 2 + _extra(4); i++) {
      final v = t * _tau * 2 + i * 2.6;
      final o = Offset(w * (.3 + i * .13 % .5) + math.cos(v) * 60, h * .4 + math.sin(v * 2) * 26);
      final f = .35 + .65 * math.sin(t * _tau * 18 + i).abs();
      for (final d in [-1.0, 1.0]) {
        c.drawOval(Rect.fromCenter(center: o.translate(d * 6 * f, 0), width: 11 * f, height: 14), _fill(_a(i.isEven ? 0xFFFFB24D : 0xFFB07CD8)));
      }
    }
  }

  /// Folhona de costela-de-adão, virada para [v].
  void _bigLeaf(Canvas c, Offset o, double len, double v, int hex, int vein) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(v);
    final p = Path()..moveTo(0, 0);
    const n = 5;
    for (var i = 0; i < n; i++) {
      final a = (i + .2) / n, b = (i + 1) / n;
      double width(double k) => len * .42 * math.sin(math.pi * (.12 + k * .86));
      p
        ..lineTo(len * a, -width(a))
        ..quadraticBezierTo(len * (b + .03), -width(b) * 1.1, len * b, -width(b) * .55);
    }
    p.lineTo(len, 0);
    for (var i = n - 1; i >= 0; i--) {
      final a = (i + .2) / n, b = (i + 1) / n;
      double width(double k) => len * .42 * math.sin(math.pi * (.12 + k * .86));
      p
        ..lineTo(len * b, width(b) * .55)
        ..quadraticBezierTo(len * (b + .03), width(b) * 1.1, len * a, width(a));
    }
    c.drawPath(p..close(), _fill(_a(hex)));
    c.drawLine(Offset.zero, Offset(len * .95, 0), _stroke(_a(vein), len * .022));
    for (var i = 1; i < n; i++) {
      for (final d in [-1.0, 1.0]) {
        c.drawLine(Offset(len * i / n - len * .06, 0), Offset(len * (i / n + .09), d * len * .24), _stroke(_a(vein), len * .012));
      }
    }
    c.restore();
  }

  // Amazônia: rio entre árvores, vitórias-régias, cipós e chuva fina.
  void _amazon(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF2F7A63, 0xFF4FA07A, 0xFF1B5647]);
    _glow(c, Offset(w * .5, h * .27), w * .7, _a(0xFFFFF3B0, .5));
    for (var layer = 0; layer < 2; layer++) {
      for (var i = 0; i < 7; i++) {
        final x = w * (i / 6), y = h * (.36 + layer * .05 + _r(i, 320 + layer) * .05);
        c.drawCircle(Offset(x, y), w * (.13 + _r(i, 322) * .06), _fill(_a(layer == 0 ? 0xFF3F8F6C : 0xFF2A7257)));
      }
      c.drawRect(Rect.fromLTRB(0, h * (.41 + layer * .05), w, h * .6), _fill(_a(layer == 0 ? 0xFF3F8F6C : 0xFF2A7257)));
    }
    // Rio que chega perto.
    c.drawPath(Path()
      ..moveTo(w * .46, h * .47)
      ..cubicTo(w * .7, h * .56, w * .1, h * .64, -w * .1, h * .92)
      ..lineTo(w * 1.1, h * .92)
      ..cubicTo(w * .9, h * .7, w * .8, h * .58, w * .54, h * .47)
      ..close(), _fill(_a(0xFF5FA8A0)));
    for (var i = 0; i < 9; i++) {
      final y = h * (.6 + i * .035), x = w * (.36 + _r(i, 323) * .4) + math.sin(t * _tau * 2 + i) * 10;
      c.drawLine(Offset(x, y), Offset(x + 26 + i * 5, y), _stroke(_a(0xFFBFE8DC, .6), 2.4));
    }
    for (final (x, y, r) in [(.3, .8, 30.0), (.66, .74, 22.0), (.82, .85, 34.0)]) {
      final o = Offset(w * x, h * y + math.sin(t * _tau * 2 + x * 8) * 3);
      c.drawArc(Rect.fromCenter(center: o, width: r * 2.4, height: r), .3, _tau - .5, true, _fill(_a(0xFF6FBF5C)));
      c.drawArc(Rect.fromCenter(center: o, width: r * 2.4, height: r), .3, _tau - .5, false, _stroke(_a(0xFF9BDB7C), 2.4));
      if (r > 25) c.drawPath(_starPath(o.translate(0, -7), 13, 6, 7), _fill(_a(0xFFFFD0E4)));
    }
    // Boto que salta uma vez por volta.
    final j = ((t - .45) / .16).clamp(0.0, 1.0);
    if (j > 0 && j < 1) {
      final o = Offset(w * (.4 + j * .26), h * .73 - math.sin(j * math.pi) * h * .1);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate((j - .5) * 2.2);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 66, height: 24), _fill(_a(0xFFFF9FB2)));
      _polygon(c, [const Offset(-4, -9), const Offset(-12, -22), const Offset(-15, -7)], 0xFFF07F98);
      _polygon(c, [const Offset(-28, 0), const Offset(-46, -11), const Offset(-42, 12)], 0xFFF07F98);
      c.drawLine(const Offset(30, 2), const Offset(44, 5), _stroke(_a(0xFFFF9FB2), 6));
      c.drawCircle(const Offset(22, -3), 2, _fill(_a(0xFF3A1A24)));
      c.restore();
    }
    for (var i = 0; i < 5; i++) {
      final x = w * (.08 + i * .21), len = h * (.18 + _r(i, 324) * .16);
      final sway = math.sin(t * _tau + i * 1.3) * 12;
      c.drawPath(Path()
        ..moveTo(x, -5)
        ..quadraticBezierTo(x + sway * .3, len * .6, x + sway, len), _stroke(_a(0xFF1B4A38), 4));
      for (var k = 1; k < 6; k++) {
        final q = k / 6;
        c.drawOval(Rect.fromCenter(center: Offset(x + sway * q * q + (k.isEven ? 7 : -7), len * q), width: 14, height: 7), _fill(_a(0xFF5FB266)));
      }
    }
    final sway = math.sin(t * _tau * 2) * .04;
    for (final (x, y, k, v, dark) in [(-.06, .2, .5, .35, 0), (1.06, .14, .46, 2.75, 0), (-.05, .98, .62, -.75, 1), (1.05, 1.0, .6, -2.4, 1), (.45, 1.06, .42, -1.5, 1)]) {
      _bigLeaf(c, Offset(w * x, h * y), w * k, v + sway, dark == 1 ? 0xFF14493A : 0xFF2F8A5C, dark == 1 ? 0xFF2A7257 : 0xFF7CC98C);
    }
    for (var i = 0; i < 26 + _extra(30); i++) {
      final p = (_r(i, 325) + t * (9 + i % 3)) % 1;
      final o = Offset(_r(i, 326) * w * 1.1 - p * 26, p * h * 1.1 - 20);
      c.drawLine(o, o.translate(-4, 16), _stroke(_a(0xFFE2FFF4, .32), 1.6));
    }
  }

  /// Girassol; [face] vira a flor para o sol.
  void _bloom(Canvas c, Offset o, double r, double turn, double face) {
    c.save();
    c.translate(o.dx, o.dy);
    c.scale(1 - face.abs() * .18, 1);
    for (var ring = 0; ring < 2; ring++) {
      for (var i = 0; i < 16; i++) {
        c.save();
        c.rotate(turn + (i + ring * .5) * _tau / 16);
        c.drawOval(Rect.fromCenter(center: Offset(r * (.72 - ring * .06), 0), width: r * .74, height: r * .25),
            _fill(_a(ring == 0 ? 0xFFF2A51E : 0xFFFFCB2E)));
        c.restore();
      }
    }
    c.drawCircle(Offset(face * r * .1, 0), r * .47, _fill(_a(0xFF7A431B)));
    c.drawCircle(Offset(face * r * .13, 0), r * .33, _fill(_a(0xFF5A2E12)));
    for (var i = 0; i < 22; i++) {
      final d = Offset.fromDirection(i * 2.4, r * .43 * math.sqrt(i / 22));
      c.drawCircle(d.translate(face * r * .11, 0), r * .028, _fill(_a(0xFFD99A3B)));
    }
    c.restore();
  }

  // Girassol: o sol atravessa o céu e as flores viram junto.
  void _sunflower(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF8FD3F0, 0xFFD6EFEA, 0xFFFFF0B0]);
    final path = math.sin(t * _tau);
    final sun = Offset(w * (.5 + path * .3), h * (.17 + path * path * .05));
    _glow(c, sun, w * .42, _a(0xFFFFE27A, .8));
    for (var i = 0; i < 12; i++) {
      final v = i * _tau / 12 + t * _tau;
      c.drawLine(sun + Offset.fromDirection(v, w * .11), sun + Offset.fromDirection(v, w * .145), _stroke(_a(0xFFFFC52E), 5));
    }
    c.drawCircle(sun, w * .085, _fill(_a(0xFFFFD84F)));
    _cloud(c, Offset(w * .2 + math.sin(t * _tau) * 20, h * .11), .6, _a(0xFFFFFFFF, .9));
    c.drawPath(_wave(s, h * .47, 14, .8, 1), _fill(_a(0xFFB9D67A)));
    for (var row = 0; row < 5; row++) {
      final y = h * (.48 + row * .025), r = 5.0 + row * 2.2;
      c.drawRect(Rect.fromLTRB(0, y + r * .6, w, h), _fill(_a(row.isEven ? 0xFF8FB84F : 0xFF7FAA44)));
      for (var x = (row.isEven ? 0.0 : r * 1.6); x < w + r; x += r * 3.2) {
        c.drawCircle(Offset(x, y), r * 1.25, _fill(_a(0xFFFFCB2E)));
        c.drawCircle(Offset(x, y), r * .55, _fill(_a(0xFF6E3B18)));
      }
    }
    for (final (x, y, r, i) in [(.16, .64, .13, 0), (.84, .62, .13, 1), (.5, .67, .15, 2), (.27, .83, .19, 3), (.79, .84, .2, 4)]) {
      final lean = math.sin(t * _tau * 2 + i) * 6;
      final o = Offset(w * x + lean, h * y);
      c.drawPath(Path()
        ..moveTo(w * x, h + 10)
        ..quadraticBezierTo(w * x - 8, h * (y + 1) / 2, o.dx, o.dy), _stroke(_a(0xFF4F8A36), 6 + r * 30));
      for (final d in [-1.0, 1.0]) {
        final q = Offset(w * x + d * 4, h * y + w * r * 1.5);
        c.drawPath(Path()
          ..moveTo(q.dx, q.dy)
          ..quadraticBezierTo(q.dx + d * w * r * .5, q.dy - w * r * .55, q.dx + d * w * r * 1.05, q.dy + 4)
          ..quadraticBezierTo(q.dx + d * w * r * .5, q.dy + w * r * .28, q.dx, q.dy), _fill(_a(0xFF6BA844)));
      }
      _bloom(c, o, w * r, lean * .01, ((sun.dx - o.dx) / w).clamp(-1.0, 1.0));
    }
    for (var i = 0; i < 12 + _extra(16); i++) {
      final p = (_r(i, 330) + t * (1 + i % 2)) % 1;
      c.drawCircle(Offset(_r(i, 331) * w + math.sin(p * 9 + i) * 16, h * (.95 - p * .6)), 1.8, _fill(_a(0xFFFFE88A, math.sin(p * math.pi))));
    }
  }

  // Tempestade: nuvens carregadas, chuva e raios que nascem devagar (sem
  // clarão na tela toda, que incomoda quem é sensível a luz piscando).
  void _storm(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF161B2B, 0xFF2A3352, 0xFF4A5478]);
    for (var b = 0; b < 3; b++) {
      final p = ((t - b * .33) % 1) / .2;
      if (p <= 0 || p >= 1) continue;
      final x0 = w * (.22 + b * .29), glow = math.sin(p * math.pi);
      _glow(c, Offset(x0, h * .3), w * .5, _a(0xFFB9C6FF, .3 * glow));
      final bolt = Path()..moveTo(x0, h * .2);
      var x = x0;
      final reach = (p * 2.2).clamp(0.0, 1.0);
      for (var i = 1; i <= 8; i++) {
        if (i / 8 > reach) break;
        x += (_r(i + b * 9, 340) - .5) * 62;
        bolt.lineTo(x, h * (.2 + i * .062));
        if (i == 4) {
          final fork = Path()
            ..moveTo(x, h * .448)
            ..lineTo(x + 24, h * .49)
            ..lineTo(x + 14, h * .53);
          c.drawPath(fork, _stroke(_a(0xFFFFF2A8, glow * .8), 2.4));
        }
      }
      c.drawPath(bolt, _stroke(_a(0xFFFFE45C, glow * .35), 11));
      c.drawPath(bolt, _stroke(_a(0xFFFFF8D0, glow), 3.6));
    }
    for (var layer = 0; layer < 3; layer++) {
      final drift = math.sin(t * _tau + layer * 2) * 20;
      for (var i = -1; i < 7; i++) {
        c.drawCircle(Offset(w * i * .19 + drift + layer * 22, h * (.05 + layer * .055 + _r(i + 9, 341 + layer) * .05)),
            w * (.15 + _r(i + 3, 344) * .06), _fill(_a(const [0xFF5A6488, 0xFF424B6E, 0xFF303856][2 - layer])));
      }
    }
    // Campo curvado no vento, com uma casinha de luz acesa.
    c.drawPath(_wave(s, h * .73, 16, .8, 1), _fill(_a(0xFF28304A)));
    final o = Offset(w * .7, h * .725);
    _glow(c, o.translate(0, -16), 62, _a(0xFFFFC46B, .5));
    _rr(c, o.dx - 27, o.dy - 34, 54, 40, 2, 0xFF1C2233);
    _polygon(c, [o.translate(-37, -31), o.translate(0, -64), o.translate(37, -31)], 0xFF141927);
    _rr(c, o.dx - 9, o.dy - 24, 18, 17, 2, 0xFFFFD67A);
    c.drawLine(o.translate(0, -24), o.translate(0, -7), _stroke(_a(0xFF1C2233), 2));
    final gust = 14 + math.sin(t * _tau * 3) * 7;
    final trunk = Offset(w * .22, h * .76);
    c.drawPath(Path()
      ..moveTo(trunk.dx, trunk.dy)
      ..quadraticBezierTo(trunk.dx - 2, trunk.dy - 60, trunk.dx - gust, trunk.dy - 110), _stroke(_a(0xFF141927), 9));
    for (final (dx, dy, r) in [(0.0, -118.0, 34.0), (-28.0, -106.0, 27.0), (-10.0, -142.0, 27.0), (-46.0, -124.0, 19.0)]) {
      c.drawCircle(trunk.translate(dx - gust * 1.3, dy), r, _fill(_a(0xFF1F2840)));
    }
    c.drawPath(_wave(s, h * .84, 11, 1.3, 4), _fill(_a(0xFF1C2233)));
    for (var i = 0; i < (w / 9).round(); i++) {
      final x = i * 9.0, tall = 18 + _r(i, 346) * 20;
      c.drawPath(Path()
        ..moveTo(x, h * .87)
        ..quadraticBezierTo(x - 3, h * .87 - tall * .7, x - gust - math.sin(t * _tau * 4 + i * .4) * 5, h * .87 - tall), _stroke(_a(0xFF38425F), 2.4));
    }
    for (var i = 0; i < 60 + _extra(60); i++) {
      final p = (_r(i, 347) + t * (12 + i % 4)) % 1;
      final q = Offset(_r(i, 348) * w * 1.3 - p * 70, h * (.16 + p * .86));
      c.drawLine(q, q.translate(-7, 21), _stroke(_a(0xFFB9C6E8, .4), 1.7));
    }
  }

  // Nas Nuvens: avião, balão e um mar branco lá embaixo.
  void _aloft(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF4FA9E6, 0xFF9AD3F4, 0xFFE9F7FF]);
    final sun = Offset(w * .8, h * .14);
    _glow(c, sun, w * .4, _a(0xFFFFF6C8, .85));
    c.drawCircle(sun, w * .06, _fill(_a(0xFFFFF3B8)));
    for (var i = 0; i < 4; i++) {
      final p = (t + i * .27) % 1;
      _cloud(c, Offset(w * 1.35 - p * w * 1.7, h * (.12 + i * .1)), .55 + (i % 2) * .3, _a(0xFFFFFFFF, .82));
    }
    // Balão.
    final b = Offset(w * .22, h * .4 + math.sin(t * _tau * 2) * 12);
    final r = w * .115;
    c.drawPath(Path()
      ..moveTo(b.dx - r * .34, b.dy + r * 1.2)
      ..cubicTo(b.dx - r * 1.5, b.dy + r * .1, b.dx - r * 1.1, b.dy - r * 1.15, b.dx, b.dy - r * 1.15)
      ..cubicTo(b.dx + r * 1.1, b.dy - r * 1.15, b.dx + r * 1.5, b.dy + r * .1, b.dx + r * .34, b.dy + r * 1.2)
      ..close(), _fill(_a(0xFFF2704A)));
    c.drawPath(Path()
      ..moveTo(b.dx - r * .15, b.dy + r * 1.2)
      ..cubicTo(b.dx - r * .75, b.dy, b.dx - r * .5, b.dy - r * 1.05, b.dx, b.dy - r * 1.15)
      ..cubicTo(b.dx + r * .5, b.dy - r * 1.05, b.dx + r * .75, b.dy, b.dx + r * .15, b.dy + r * 1.2)
      ..close(), _fill(_a(0xFFFFD98A)));
    for (final d in [-1.0, 1.0]) {
      c.drawLine(b.translate(d * r * .32, r * 1.2), b.translate(d * r * .22, r * 1.62), _stroke(_a(0xFF7A4E34), 1.6));
    }
    _rr(c, b.dx - r * .26, b.dy + r * 1.6, r * .52, r * .36, 4, 0xFFB0733F);
    // Avião cruzando, com o rastro.
    final p = (t * 1 + .12) % 1;
    final a = Offset(p * (w + 420) - 150, h * (.55 - p * .13));
    for (var i = 0; i < 16; i++) {
      c.drawCircle(a.translate(-66.0 - i * 15, 6 + i * 1.6), 7 + i * .7, _fill(_a(0xFFFFFFFF, .62 * (1 - i / 16))));
    }
    c.save();
    c.translate(a.dx, a.dy);
    c.rotate(-.1 + math.sin(t * _tau * 3) * .03);
    _polygon(c, [const Offset(-50, -5), const Offset(-68, -34), const Offset(-51, -34), const Offset(-30, -9)], 0xFFD9552F);
    c.drawPath(Path()
      ..moveTo(-62, -3)
      ..quadraticBezierTo(-20, -17, 40, -14)
      ..quadraticBezierTo(66, -10, 70, 1)
      ..quadraticBezierTo(62, 12, 30, 13)
      ..quadraticBezierTo(-30, 13, -62, -3), _fill(_a(0xFFFFFFFF)));
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(-20.0 + i * 11, -3), 3.2, _fill(_a(0xFF4FA9E6)));
    }
    _polygon(c, [const Offset(50, -11), const Offset(64, -5), const Offset(52, -4)], 0xFF2F6FA6);
    _polygon(c, [const Offset(14, 5), const Offset(-22, 36), const Offset(-36, 36), const Offset(-14, 5)], 0xFFD9552F);
    c.restore();
    for (var row = 0; row < 4; row++) {
      final drift = ((t * (1 + row % 2)) % 1) * w * .3;
      for (var i = -2; i < 6; i++) {
        c.drawCircle(Offset(i * w * .3 + drift + row * 31, h * (.75 + row * .075)), w * (.17 + _r(row, 350) * .04),
            _fill(_a(const [0xFFC9E6F8, 0xFFDCF0FB, 0xFFEEF8FE, 0xFFFFFFFF][row])));
      }
      c.drawRect(Rect.fromLTRB(0, h * (.79 + row * .075), w, h), _fill(_a(const [0xFFC9E6F8, 0xFFDCF0FB, 0xFFEEF8FE, 0xFFFFFFFF][row])));
    }
  }

  // Farol: o facho dá a volta, as ondas batem nas pedras.
  void _lighthouse(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF0C1B31, 0xFF1C3A61, 0xFF3E5F86]);
    _stars(c, s, 60, .5, _a(0xFFF3F7FF));
    final lamp = Offset(w * .7, h * .31);
    final v = t * _tau * 2, face = math.cos(v);
    // Visto de lado, o facho estica e encolhe enquanto gira.
    for (final d in [-1.0, 1.0]) {
      final reach = face * d;
      if (reach <= .05) continue;
      final end = lamp.dx + d * reach * w * 1.2;
      c.drawPath(Path()
        ..moveTo(lamp.dx, lamp.dy - 5)
        ..lineTo(end, lamp.dy - 62)
        ..lineTo(end, lamp.dy + 62)
        ..lineTo(lamp.dx, lamp.dy + 5)
        ..close(), Paint()
        ..shader = LinearGradient(
          begin: d > 0 ? Alignment.centerLeft : Alignment.centerRight,
          end: d > 0 ? Alignment.centerRight : Alignment.centerLeft,
          colors: [_a(0xFFFFF0B0, .75), _a(0xFFFFF0B0, 0)],
        ).createShader(Rect.fromPoints(Offset(lamp.dx, lamp.dy - 62), Offset(end, lamp.dy + 62))));
    }
    _glow(c, lamp, w * (.2 + .06 * math.sin(v).abs()), _a(0xFFFFE9A0, .8));
    c.drawPath(_wave(s, h * .64, 5, 1.2, 1), _fill(_a(0xFF24507C)));
    // Barquinho no horizonte.
    final boat = Offset(w * (.24 + math.sin(t * _tau) * .05), h * .645 + math.sin(t * _tau * 3) * 3);
    _polygon(c, [boat.translate(-20, -4), boat.translate(20, -4), boat.translate(13, 7), boat.translate(-13, 7)], 0xFF0E2036);
    _polygon(c, [boat.translate(-2, -7), boat.translate(-2, -36), boat.translate(17, -7)], 0xFFE9EEF7);
    // Rochedo e torre.
    c.drawPath(Path()
      ..moveTo(w * .4, h * .8)
      ..lineTo(w * .5, h * .69)
      ..lineTo(w * .58, h * .7)
      ..lineTo(w * .64, h * .655)
      ..lineTo(w * .79, h * .66)
      ..lineTo(w * .88, h * .71)
      ..lineTo(w * 1.05, h * .72)
      ..lineTo(w * 1.05, h * .84)
      ..lineTo(w * .4, h * .84)
      ..close(), _fill(_a(0xFF1A2C45)));
    const bands = 6;
    for (var i = 0; i < bands; i++) {
      final a = i / bands, b = (i + 1) / bands;
      double half(double k) => 19 + 15 * k;
      final y0 = lamp.dy + 21, y1 = h * .665;
      _polygon(c, [
        Offset(lamp.dx - half(a), y0 + (y1 - y0) * a), Offset(lamp.dx + half(a), y0 + (y1 - y0) * a),
        Offset(lamp.dx + half(b), y0 + (y1 - y0) * b), Offset(lamp.dx - half(b), y0 + (y1 - y0) * b),
      ], i.isEven ? 0xFFF3F1EA : 0xFFD9503F);
    }
    _rr(c, lamp.dx - 5, h * .52, 10, 16, 4, 0xFF20324C);
    _rr(c, lamp.dx - 7, h * .625, 14, 26, 6, 0xFF20324C);
    _rr(c, lamp.dx - 28, lamp.dy + 14, 56, 8, 3, 0xFF20324C);
    _rr(c, lamp.dx - 14, lamp.dy - 15, 28, 30, 3, 0xFFFFF3BE);
    c.drawLine(lamp.translate(0, -15), lamp.translate(0, 15), _stroke(_a(0xFF20324C), 2.4));
    _polygon(c, [lamp.translate(-21, -14), lamp.translate(0, -39), lamp.translate(21, -14)], 0xFFD9503F);
    for (var layer = 0; layer < 3; layer++) {
      final drift = math.sin(t * _tau * 2 + layer * 1.7);
      final y = h * (.75 + layer * .075);
      final p = Path()..moveTo(-60, h + 10);
      for (var x = -60.0; x < w + 60; x += 60) {
        p.quadraticBezierTo(x + 30 + drift * 18, y - 20 - drift * 6, x + 60 + drift * 18, y);
      }
      p
        ..lineTo(w + 80, h + 10)
        ..close();
      c.drawPath(p, _fill(_a(const [0xFF2C6394, 0xFF1F4C78, 0xFF14365A][layer])));
      c.drawPath(p, _stroke(_a(0xFFD8EAF7, .6), 2.4));
    }
    // Espuma que espirra na pedra.
    final hit = math.max(0.0, math.sin(t * _tau * 2));
    for (var i = 0; i < 12 + _extra(10); i++) {
      final a = -2.6 + _r(i, 360) * 1.7;
      c.drawCircle(Offset(w * .45, h * .765) + Offset(math.cos(a), math.sin(a)) * hit * (18 + _r(i, 361) * 52), 2 + _r(i, 362) * 3,
          _fill(_a(0xFFFFFFFF, .8 * hit)));
    }
  }

  // Faroeste: mesas ao pôr do sol, rua do saloon, cactos e bola de feno.
  void _west(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFF7A35B, 0xFFFFCB85, 0xFFFFE8BE]);
    c.drawCircle(Offset(w * .32, h * .36), w * .13, _fill(_a(0xFFFFF1C9)));
    for (final (x, y, k, hex) in [(.12, .5, .36, 0xFFD9855A), (.86, .5, .44, 0xFFC96F48), (.5, .5, .24, 0xFFE09A6C)]) {
      final o = Offset(w * x, h * y), r = w * k;
      _polygon(c, [o.translate(-r * .6, 0), o.translate(-r * .42, -r * .55), o.translate(-r * .36, -r * .82), o.translate(r * .34, -r * .82), o.translate(r * .42, -r * .5), o.translate(r * .62, 0)], hex);
      c.drawRect(Rect.fromLTWH(o.dx - r * .4, o.dy - r * .58, r * .8, r * .07), _fill(_a(0xFFFFD9A8, .4)));
    }
    c.drawRect(Rect.fromLTRB(0, h * .5, w, h), _fill(_a(0xFFEBC48A)));
    c.drawPath(_wave(s, h * .74, 7, 1, 2), _fill(_a(0xFFDDAE6E)));
    // Fachadas.
    void house(double x, double wide, double high, int wall, int trim, bool saloon) {
      final base = h * .72;
      _rr(c, x, base - high, wide, high, 2, wall);
      for (var i = 1; i < 9; i++) {
        c.drawLine(Offset(x, base - high * i / 9), Offset(x + wide, base - high * i / 9), _stroke(_a(0xFF43230F, .16), 1.4));
      }
      _rr(c, x - 6, base - high - 10, wide + 12, 13, 3, trim);
      if (saloon) {
        _rr(c, x + wide * .14, base - high * .93, wide * .72, high * .17, 3, 0xFFFFF2DC);
        // Letreiro sem letra: uma estrela entre dois traços.
        final m = Offset(x + wide / 2, base - high * .845);
        c.drawPath(_starPath(m, high * .06, high * .026), _fill(_a(0xFF96370F)));
        for (final d in [-1.0, 1.0]) {
          c.drawLine(m.translate(d * wide * .1, 0), m.translate(d * wide * .27, 0), _stroke(_a(0xFF96370F), 3.4));
        }
      }
      for (final d in [.2, .64]) {
        _rr(c, x + wide * d, base - high * .64, wide * .16, high * .16, 2, 0xFFFFE9A8);
      }
      _rr(c, x - 9, base - high * .42, wide + 18, 8, 2, trim);
      for (final d in [.02, .92]) {
        _rr(c, x + wide * d, base - high * .4, 6, high * .4, 1, trim);
      }
      _rr(c, x + wide * .36, base - high * .33, wide * .28, high * .33, 1, 0xFF43230F);
      final swing = saloon ? math.sin(t * _tau * 3) * .16 : 0.0;
      for (final d in [-1.0, 1.0]) {
        final dw = wide * .135 * (1 - swing.abs());
        _rr(c, d < 0 ? x + wide * .365 : x + wide * .635 - dw, base - high * .27, dw, high * .19, 2, trim);
      }
    }

    house(w * .47, w * .46, h * .25, 0xFFC78B57, 0xFF7A4426, true);
    house(w * .05, w * .31, h * .18, 0xFFD6A877, 0xFF8F5A35, false);
    void cactus(Offset o, double k) {
      final p = _stroke(_a(0xFF5E8A4A), 17 * k);
      c.drawLine(o, o.translate(0, -84 * k), p);
      c.drawPath(Path()
        ..moveTo(o.dx, o.dy - 30 * k)
        ..lineTo(o.dx - 27 * k, o.dy - 32 * k)
        ..lineTo(o.dx - 27 * k, o.dy - 58 * k)
        ..moveTo(o.dx, o.dy - 42 * k)
        ..lineTo(o.dx + 25 * k, o.dy - 44 * k)
        ..lineTo(o.dx + 25 * k, o.dy - 72 * k), _stroke(_a(0xFF5E8A4A), 13 * k)..strokeJoin = StrokeJoin.round);
      c.drawLine(o.translate(-3 * k, -6 * k), o.translate(-3 * k, -78 * k), _stroke(_a(0xFF8DB56E), 2.4 * k));
      c.drawPath(_starPath(o.translate(0, -94 * k), 9 * k, 4 * k), _fill(_a(0xFFE8604C)));
    }

    cactus(Offset(w * .13, h * .87), 1.1);
    cactus(Offset(w * .9, h * .93), 1.35);
    // Bola de feno atravessa quicando.
    for (var i = 0; i < 1 + (_extra(2) > 0 ? 1 : 0); i++) {
      final p = (t + i * .45) % 1;
      final o = Offset(p * (w + 120) - 60, h * (.86 + i * .07) - (math.sin(p * math.pi * 7).abs()) * 24);
      c.drawOval(Rect.fromCenter(center: Offset(o.dx, h * (.885 + i * .07)), width: 44, height: 8), _fill(_a(0xFFB98A50, .5)));
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(p * 24);
      for (var k = 0; k < 6; k++) {
        c.save();
        c.rotate(k * .53);
        c.drawOval(Rect.fromCenter(center: Offset(k.isEven ? 3 : -3, 0), width: 40, height: 25), _stroke(_a(k.isEven ? 0xFF9C6A32 : 0xFFBE8B48), 2.4));
        c.restore();
      }
      c.restore();
    }
    for (var i = 0; i < 14 + _extra(20); i++) {
      final p = (_r(i, 370) + t * (2 + i % 2)) % 1;
      c.drawCircle(Offset(p * (w + 40) - 20, h * (.76 + _r(i, 371) * .22) + math.sin(p * 12 + i) * 5), 1.4 + _r(i, 372) * 2, _fill(_a(0xFFFFF0D0, .7 * math.sin(p * math.pi))));
    }
  }

  // Área de Trabalho: ícones, janelas arrastadas sozinhas e barra embaixo.
  void _desktop(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFB4D8DA, 0xFFA9D0D3, 0xFF9DC6CB]);
    void bevel(Rect r, [bool pressed = false]) {
      c.drawRect(r, _fill(_a(0xFFD3DADF)));
      final light = _stroke(_a(pressed ? 0xFF7B8890 : 0xFFFFFFFF), 2)..strokeCap = StrokeCap.butt;
      final dark = _stroke(_a(pressed ? 0xFFFFFFFF : 0xFF7B8890), 2)..strokeCap = StrokeCap.butt;
      c.drawLine(r.topLeft, r.topRight, light);
      c.drawLine(r.topLeft, r.bottomLeft, light);
      c.drawLine(r.bottomLeft, r.bottomRight, dark);
      c.drawLine(r.topRight, r.bottomRight, dark);
    }

    // Ícones: pasta, papel, disquete, lixeira.
    for (var i = 0; i < 5; i++) {
      final o = Offset(w * .12, h * (.1 + i * .115));
      switch (i) {
        case 0 || 4:
          _rr(c, o.dx - 18, o.dy - 15, 17, 8, 2, 0xFFE0AE3C);
          _rr(c, o.dx - 18, o.dy - 11, 36, 25, 2, 0xFFFFD66B);
        case 1:
          _rr(c, o.dx - 13, o.dy - 17, 26, 34, 1, 0xFFFFFFFF);
          for (var k = 0; k < 4; k++) {
            c.drawLine(o.translate(-8, -9.0 + k * 6), o.translate(k == 3 ? 2 : 8, -9.0 + k * 6), _stroke(_a(0xFF1B5FA8), 1.8));
          }
        case 2:
          _rr(c, o.dx - 16, o.dy - 16, 32, 32, 2, 0xFF2F5A9A);
          _rr(c, o.dx - 9, o.dy - 16, 18, 12, 1, 0xFFD3DADF);
          _rr(c, o.dx - 11, o.dy + 1, 22, 15, 1, 0xFFFFFFFF);
        default:
          _polygon(c, [o.translate(-13, -11), o.translate(13, -11), o.translate(9, 17), o.translate(-9, 17)], 0xFFE9EEF1);
          _rr(c, o.dx - 16, o.dy - 16, 32, 5, 2, 0xFFFFFFFF);
      }
      _rr(c, o.dx - 17, o.dy + 22, 34, 6, 1, 0xFFFFFFFF, .85);
    }
    void window(Rect r, void Function(Rect inside) body, bool front) {
      c.drawRect(r.shift(const Offset(5, 6)), _fill(_a(0xFF17343A, .4)));
      bevel(r);
      final bar = Rect.fromLTWH(r.left + 4, r.top + 4, r.width - 8, 20);
      c.drawRect(bar, _fill(_a(front ? 0xFF1B5FA8 : 0xFF7B8890)));
      _rr(c, bar.left + 6, bar.top + 7, r.width * .35, 6, 1, 0xFFFFFFFF, .9);
      for (var i = 0; i < 3; i++) {
        bevel(Rect.fromLTWH(bar.right - 17.0 - i * 18, bar.top + 3, 14, 14));
      }
      final x = Offset(bar.right - 10, bar.top + 10);
      c.drawLine(x.translate(-3, -3), x.translate(3, 3), _stroke(_a(0xFF1B252B), 1.8));
      c.drawLine(x.translate(3, -3), x.translate(-3, 3), _stroke(_a(0xFF1B252B), 1.8));
      final inside = Rect.fromLTRB(r.left + 5, bar.bottom + 4, r.right - 5, r.bottom - 5);
      c.drawRect(inside, _fill(_a(0xFFFFFFFF)));
      c.save();
      c.clipRect(inside);
      body(inside);
      c.restore();
    }

    window(Rect.fromLTWH(w * .3 + math.sin(t * _tau) * 12, h * .1, w * .62, h * .24), (r) {
      c.drawRect(r, _fill(_a(0xFFBFE6F5)));
      c.drawCircle(Offset(r.right - 34, r.top + 30), 14, _fill(_a(0xFFFFD84F)));
      c.drawCircle(Offset(r.left + r.width * .3, r.bottom + 36), 74, _fill(_a(0xFF8CC76C)));
      c.drawCircle(Offset(r.left + r.width * .82, r.bottom + 44), 84, _fill(_a(0xFF6DB064)));
    }, false);
    window(Rect.fromLTWH(w * .22, h * .4 + math.sin(t * _tau + 1) * 8, w * .7, h * .22), (r) {
      final typed = (t * 3 % 1) * 5;
      for (var i = 0; i < 5; i++) {
        final k = (typed - i).clamp(0.0, 1.0) * const [.8, .62, .9, .5, .7][i];
        if (k > 0) _rr(c, r.left + 12, r.top + 14.0 + i * 20, r.width * k * .9, 7, 1, 0xFF48565F);
        if (typed.floor() == i) _rr(c, r.left + 16 + r.width * k * .9, r.top + 10.0 + i * 20, 3, 15, 0, 0xFF1B252B);
      }
    }, true);
    final load = (t * 2) % 1;
    window(Rect.fromLTWH(w * .36, h * .68, w * .56, h * .13), (r) {
      final n = (load * 13).floor();
      c.drawRect(Rect.fromLTWH(r.left + 12, r.center.dy - 11, r.width - 24, 22), _stroke(_a(0xFF7B8890), 2));
      for (var i = 0; i < n; i++) {
        final cell = (r.width - 28) / 12;
        if (i < 12) c.drawRect(Rect.fromLTWH(r.left + 15 + i * cell, r.center.dy - 8, cell - 3, 16), _fill(_a(0xFF1B5FA8)));
      }
    }, false);
    // Ampulheta que vira na hora de carregar.
    c.save();
    c.translate(w * .16, h * .76);
    c.rotate(load > .9 ? (load - .9) * 10 * math.pi : 0);
    _polygon(c, [const Offset(-15, -22), const Offset(15, -22), Offset.zero], 0xFFFFFFFF);
    _polygon(c, [const Offset(-15, 22), const Offset(15, 22), Offset.zero], 0xFFFFFFFF);
    final k = (load / .9).clamp(0.0, 1.0);
    _polygon(c, [Offset(-13 * (1 - k), -19 * (1 - k)), Offset(13 * (1 - k), -19 * (1 - k)), Offset.zero], 0xFFE0AE3C);
    _polygon(c, [const Offset(-14, 21), const Offset(14, 21), Offset(14 * (1 - k), 21 - 15 * k), Offset(-14 * (1 - k), 21 - 15 * k)], 0xFFE0AE3C);
    c.restore();
    final bar = Rect.fromLTWH(-3, h * .93, w + 6, h * .08);
    bevel(bar);
    bevel(Rect.fromLTWH(8, bar.top + 7, 84, 30));
    c.drawPath(_starPath(Offset(24, bar.top + 22), 9, 4), _fill(_a(0xFF1B5FA8)));
    _rr(c, 40, bar.top + 19, 40, 6, 1, 0xFF1B252B);
    bevel(Rect.fromLTWH(102, bar.top + 7, w * .3, 30), true);
    bevel(Rect.fromLTWH(w - 78, bar.top + 7, 68, 30), true);
    _rr(c, w - 64, bar.top + 19, 40, 6, 1, 0xFF1B252B);
    // Setinha passeando.
    final m = Offset(w * (.55 + .28 * math.sin(t * _tau * 2)), h * (.5 + .2 * math.sin(t * _tau * 3 + 1)));
    final arrow = [m, m.translate(0, 27), m.translate(6, 21), m.translate(11, 32), m.translate(16, 30), m.translate(11, 19), m.translate(20, 19)];
    _polygon(c, arrow, 0xFFFFFFFF);
    c.drawPath(Path()..addPolygon(arrow, true), _stroke(_a(0xFF1B252B), 1.8));
  }

  // Fita Cassete: sol listrado, a fita girando e barras de som.
  void _cassette(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF1E1230, 0xFF452458, 0xFF7A3568]);
    final sun = Offset(w * .5, h * .27), r = w * .27;
    _glow(c, sun, r * 1.9, _a(0xFFFF7FA8, .4));
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: sun, radius: r)));
    c.drawRect(Rect.fromCircle(center: sun, radius: r), Paint()
      ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_a(0xFFFFD56B), _a(0xFFFF5F8F)])
          .createShader(Rect.fromCircle(center: sun, radius: r)));
    for (var i = 0; i < 7; i++) {
      final k = (i + (t * 7) % 1) / 7;
      c.drawRect(Rect.fromLTWH(0, sun.dy + r * k, w, 2 + k * 11), _fill(_a(0xFF4A2659)));
    }
    c.restore();
    // Barras do equalizador.
    const bars = 15;
    for (var i = 0; i < bars; i++) {
      final level = 2 + ((.5 + .5 * math.sin(t * _tau * (6 + i % 4) + i * 1.9)) * 8 * (1 + energy * .3)).round();
      for (var k = 0; k < level && k < 11; k++) {
        _rr(c, w * (.05 + i * .06), h * .56 - k * 11, w * .045, 7.5, 2, k > 7 ? 0xFFFF5F8F : k > 4 ? 0xFFFFD56B : 0xFF3FE0D0, .9);
      }
    }
    // A fita.
    final b = Rect.fromCenter(center: Offset(w * .5, h * .74), width: w * .86, height: w * .55);
    _rr(c, b.left + 6, b.top + 8, b.width, b.height, 16, 0xFF120A1D, .5);
    _rr(c, b.left, b.top, b.width, b.height, 16, 0xFF3FB8B0);
    _rr(c, b.left + 8, b.top + 8, b.width - 16, b.height - 16, 11, 0xFF2A1A38);
    _rr(c, b.left + 22, b.top + 20, b.width - 44, b.height * .62, 9, 0xFFFFF0E0);
    for (final (i, hex) in [0xFFFF5F8F, 0xFFFF9A5C, 0xFFFFD56B, 0xFF3FE0D0].indexed) {
      c.drawRect(Rect.fromLTWH(b.left + 22, b.top + b.height * .39 + i * 7, b.width - 44, 7), _fill(_a(hex)));
    }
    for (var i = 0; i < 2; i++) {
      c.drawLine(Offset(b.left + 38, b.top + 36.0 + i * 15), Offset(b.left + b.width * (i == 0 ? .72 : .5), b.top + 36.0 + i * 15), _stroke(_a(0xFF5B3F73, .7), 3));
    }
    final win = Rect.fromCenter(center: b.center.translate(0, b.height * .02), width: b.width * .62, height: b.height * .3);
    _rr(c, win.left, win.top, win.width, win.height, win.height / 2, 0xFF1A1024);
    // Um carretel esvazia enquanto o outro enche, e volta.
    final full = .5 + .5 * math.sin(t * _tau);
    for (final (d, k) in [(-1.0, full), (1.0, 1 - full)]) {
      final o = win.center.translate(d * win.width * .33, 0);
      c.drawCircle(o, win.height * (.42 + k * .34), _fill(_a(0xFF6E4A3A)));
      c.drawCircle(o, win.height * .36, _fill(_a(0xFFFFF0FA)));
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(t * _tau * 8);
      for (var i = 0; i < 6; i++) {
        c.save();
        c.rotate(i * _tau / 6);
        _rr(c, win.height * .14, -2.6, win.height * .13, 5.2, 1, 0xFF2A1A38);
        c.restore();
      }
      c.drawCircle(Offset.zero, win.height * .15, _fill(_a(0xFF2A1A38)));
      c.restore();
    }
    _polygon(c, [Offset(b.left + b.width * .2, b.bottom - 8), Offset(b.left + b.width * .25, b.bottom - b.height * .17), Offset(b.right - b.width * .25, b.bottom - b.height * .17), Offset(b.right - b.width * .2, b.bottom - 8)], 0xFF3FB8B0);
    for (final d in [.33, .67]) {
      c.drawCircle(Offset(b.left + b.width * d, b.bottom - b.height * .09), 5, _fill(_a(0xFF2A1A38)));
    }
    for (var i = 0; i < 10 + _extra(14); i++) {
      final p = (_r(i, 380) + t * (1 + i % 3)) % 1;
      final o = Offset(_r(i, 381) * w, h * (1 - p));
      c.drawPath(_starPath(o, 5, 1.6, 4), _fill(_a(0xFFFFF0FA, .8 * math.sin(p * math.pi))));
    }
  }

  // Papel Kraft: fibras do papel, costura que anda e etiquetas no canto.
  void _kraft(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFE0C298, 0xFFDDBE94, 0xFFD6B486]);
    for (var i = 0; i < 150; i++) {
      final o = Offset(_r(i, 390) * w, _r(i, 391) * h), v = _r(i, 392) * math.pi;
      c.drawLine(o, o + Offset(math.cos(v), math.sin(v)) * (5 + _r(i, 393) * 12), _stroke(_a(i.isEven ? 0xFFB99566 : 0xFFF1DDBB, .45), 1.1));
    }
    // Pesponto em volta, andando um ponto por vez.
    final path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(15, 15, w - 30, h - 30), const Radius.circular(18)));
    for (final m in path.computeMetrics()) {
      final n = (m.length / 20).floor(), step = m.length / n;
      for (var i = 0; i < n; i++) {
        final a = (i + (t * 6) % 1) * step;
        c.drawPath(m.extractPath(a, math.min(a + step * .55, m.length)), _stroke(_a(0xFFFFF4E0, .85), 2.4));
      }
    }
    // Etiqueta pendurada num barbante.
    final swing = math.sin(t * _tau * 2) * .09;
    c.save();
    c.translate(w * .8, 14);
    c.rotate(swing);
    c.drawLine(Offset.zero, const Offset(0, 74), _stroke(_a(0xFF83290F), 2));
    _polygon(c, [const Offset(0, 66), const Offset(23, 86), const Offset(23, 142), const Offset(-23, 142), const Offset(-23, 86)], 0xFFF6E6CB);
    c.drawCircle(const Offset(0, 83), 5, _fill(_a(0xFFDDBE94)));
    final heart = Path()
      ..moveTo(0, 128)
      ..cubicTo(-20, 113, -10, 99, 0, 109)
      ..cubicTo(10, 99, 20, 113, 0, 128);
    c.drawPath(heart, _fill(_a(0xFF83290F)));
    c.restore();
    // Raminho seco preso com fita.
    final o = Offset(w * .18, h * .9);
    for (var i = -2; i <= 2; i++) {
      final v = -math.pi / 2 + i * .2 + math.sin(t * _tau + i) * .02, len = h * (.17 - i.abs() * .02);
      final end = o + Offset.fromDirection(v, len);
      c.drawLine(o, end, _stroke(_a(0xFF6F5A34), 2.2));
      for (var k = 3; k < 9; k++) {
        final q = Offset.lerp(o, end, k / 9)!;
        for (final d in [-1.0, 1.0]) {
          c.drawOval(Rect.fromCenter(center: q + Offset.fromDirection(v + d * 1.1, 8), width: 7, height: 11), _fill(_a(i.isEven ? 0xFF8A7B45 : 0xFFA06A3C)));
        }
      }
    }
    c.save();
    c.translate(o.dx, o.dy - 24);
    c.rotate(-.16);
    _rr(c, -36, -10, 72, 20, 1, 0xFFF6E6CB, .9);
    c.restore();
  }

  // Quadro-negro: rabiscos de giz que se desenham e se apagam.
  void _chalkboard(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF263B33, 0xFF22352E, 0xFF1E3029]);
    for (var i = 0; i < 16; i++) {
      final o = Offset(_r(i, 400) * w, _r(i, 401) * h * .9);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(-.4);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 170, height: 26), _fill(_a(0xFFFFFFFF, .022)));
      c.restore();
    }
    // Cada desenho nasce, fica um tempo e some, em turnos.
    void chalk(Path p, double from, int hex, [double width = 3]) {
      final k = ((t - from) % 1);
      final draw = (k / .16).clamp(0.0, 1.0), alpha = k > .72 ? (1 - (k - .72) / .12).clamp(0.0, 1.0) : 1.0;
      if (alpha <= 0) return;
      for (final m in p.computeMetrics()) {
        final part = m.extractPath(0, m.length * draw);
        c.drawPath(part, _stroke(_a(hex, .82 * alpha), width));
        c.drawPath(part.shift(const Offset(.8, 1)), _stroke(_a(hex, .25 * alpha), width + 2));
      }
    }

    final sun = Offset(w * .8, h * .13);
    chalk(Path()..addOval(Rect.fromCircle(center: sun, radius: 25)), .02, 0xFFFFD777);
    for (var i = 0; i < 8; i++) {
      final v = i * _tau / 8;
      chalk(Path()
        ..moveTo(sun.dx + math.cos(v) * 34, sun.dy + math.sin(v) * 34)
        ..lineTo(sun.dx + math.cos(v) * 47, sun.dy + math.sin(v) * 47), .06, 0xFFFFD777);
    }
    final g = Offset(w * .1, h * .42);
    chalk(Path()
      ..moveTo(g.dx, g.dy - h * .15)
      ..lineTo(g.dx, g.dy)
      ..lineTo(g.dx + w * .4, g.dy), .12, 0xFFF5F7EF);
    final curve = Path()..moveTo(g.dx, g.dy - 20);
    for (var i = 1; i <= 40; i++) {
      curve.lineTo(g.dx + w * .37 * i / 40, g.dy - 42 - math.sin(i / 40 * _tau * 1.5 - .6) * 34);
    }
    chalk(curve, .2, 0xFFFF9FB2);
    final h1 = Offset(w * .68, h * .53);
    chalk(Path()
      ..addPolygon([h1.translate(-34, 0), h1.translate(-34, -40), h1.translate(0, -72), h1.translate(34, -40), h1.translate(34, 0)], true), .3, 0xFFA8DDF5);
    chalk(Path()..addRect(Rect.fromLTWH(h1.dx - 10, h1.dy - 27, 20, 27)), .36, 0xFFA8DDF5);
    final pl = Offset(w * .24, h * .68);
    chalk(Path()..addOval(Rect.fromCircle(center: pl, radius: 27)), .42, 0xFFBCE8A8);
    chalk(Path()..addOval(Rect.fromCenter(center: pl, width: 92, height: 21)), .47, 0xFFBCE8A8);
    chalk(_starPath(Offset(w * .55, h * .73), 21, 9), .55, 0xFFFFD777);
    chalk(_starPath(Offset(w * .2, h * .16), 15, 6), .62, 0xFFF5F7EF);
    final eq = Offset(w * .72, h * .8);
    chalk(Path()
      ..moveTo(eq.dx - 40, eq.dy)
      ..lineTo(eq.dx - 18, eq.dy)
      ..moveTo(eq.dx - 29, eq.dy - 11)
      ..lineTo(eq.dx - 29, eq.dy + 11)
      ..moveTo(eq.dx, eq.dy - 5)
      ..lineTo(eq.dx + 20, eq.dy - 5)
      ..moveTo(eq.dx, eq.dy + 5)
      ..lineTo(eq.dx + 20, eq.dy + 5), .68, 0xFFF5F7EF);
    // Moldura de madeira, com apagador e gizes no beiral.
    final y = h * .915;
    c.drawRect(Rect.fromLTRB(0, y, w, h), _fill(_a(0xFF8F6239)));
    c.drawRect(Rect.fromLTRB(0, y, w, y + 9), _fill(_a(0xFFB5834F)));
    _rr(c, w * .12, y - 23, 70, 14, 2, 0xFFE3D9C6);
    _rr(c, w * .12, y - 11, 70, 12, 2, 0xFF4A3A2E);
    for (final (i, hex) in [0xFFFFFFFF, 0xFFFF9FB2, 0xFFFFD777, 0xFFA8DDF5].indexed) {
      _rr(c, w * (.5 + i * .11), y - 7, 30, 8, 4, hex);
    }
    for (var i = 0; i < 14 + _extra(24); i++) {
      final p = (_r(i, 402) + t * (1 + i % 2)) % 1;
      c.drawCircle(Offset(_r(i, 403) * w + math.sin(p * 8 + i) * 9, h * (.1 + p * .8)), 1 + _r(i, 404), _fill(_a(0xFFFFFFFF, .5 * math.sin(p * math.pi))));
    }
  }

  // Carnaval: serpentinas, máscaras, lampadinhas e confete.
  void _carnival(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF2A0B3F, 0xFF5B1B7A, 0xFF8E2A83]);
    const tones = [0xFFFFD23F, 0xFF3FE0A8, 0xFFFF5F8F, 0xFF56B9FF, 0xFFFF8A3D];
    for (var i = 0; i < 9; i++) {
      final v = -math.pi / 2 + (i - 4) * .3 + math.sin(t * _tau) * .05;
      _polygon(c, [Offset(w * .5, h * .98), Offset(w * .5, h * .98) + Offset.fromDirection(v - .06, h * 1.1), Offset(w * .5, h * .98) + Offset.fromDirection(v + .06, h * 1.1)], tones[i % 5], .09);
    }
    // Varais de lampadinhas acendendo em sequência.
    for (var row = 0; row < 2; row++) {
      final line = Path()
        ..moveTo(-5, h * (.05 + row * .07))
        ..quadraticBezierTo(w * .5, h * (.17 + row * .08), w + 5, h * (.04 + row * .08));
      c.drawPath(line, _stroke(_a(0xFF2A0B3F), 2.4));
      for (final m in line.computeMetrics()) {
        for (var i = 1; i < 11; i++) {
          final o = m.getTangentForOffset(m.length * i / 11)!.position.translate(0, 7);
          final on = .4 + .6 * (.5 + .5 * math.sin(t * _tau * 5 - i * .9 + row));
          _glow(c, o, 20, _a(tones[(i + row) % 5], .5 * on));
          c.drawCircle(o, 5.4, _fill(_a(tones[(i + row) % 5], .4 + .6 * on)));
        }
      }
    }
    // Serpentinas que desenrolam em espiral.
    for (var i = 0; i < 5; i++) {
      final x = w * (.08 + i * .21), len = h * (.3 + _r(i, 410) * .2);
      final p = Path();
      for (var k = 0; k <= 40; k++) {
        final q = Offset(x + math.sin(k * .55 + t * _tau * 2 + i) * (6 + k * .3), h * .1 + len * k / 40);
        k == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      c.drawPath(p, _stroke(_a(tones[i], .85), 6));
    }
    // Máscara grande com penas.
    void mask(Offset o, double k, int hex, int trim, double tilt) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(tilt);
      for (var i = -3; i <= 3; i++) {
        final v = -math.pi / 2 + i * .27 + math.sin(t * _tau * 2 + i) * .03, len = k * (1.05 - i.abs() * .09);
        c.save();
        c.rotate(v);
        c.drawOval(Rect.fromLTWH(k * .22, -k * .1, len, k * .2), _fill(_a(tones[(i + 3) % 5])));
        c.drawCircle(Offset(k * .22 + len * .84, 0), k * .06, _fill(_a(0xFFFFF3FF, .9)));
        c.restore();
      }
      final p = Path()..fillType = PathFillType.evenOdd;
      p
        ..moveTo(-k, -k * .22)
        ..quadraticBezierTo(-k * .5, -k * .58, 0, -k * .26)
        ..quadraticBezierTo(k * .5, -k * .58, k, -k * .22)
        ..quadraticBezierTo(k * .92, k * .4, k * .4, k * .36)
        ..quadraticBezierTo(k * .12, k * .34, 0, k * .08)
        ..quadraticBezierTo(-k * .12, k * .34, -k * .4, k * .36)
        ..quadraticBezierTo(-k * .92, k * .4, -k, -k * .22)
        ..close();
      for (final d in [-1.0, 1.0]) {
        p.addOval(Rect.fromCenter(center: Offset(d * k * .46, -k * .02), width: k * .42, height: k * .24));
      }
      c.drawPath(p, _fill(_a(hex)));
      c.drawPath(p, _stroke(_a(trim), k * .05));
      _polygon(c, [Offset(0, -k * .36), Offset(k * .1, -k * .22), Offset(0, -k * .06), Offset(-k * .1, -k * .22)], trim);
      c.restore();
    }

    mask(Offset(w * .5, h * .5 + math.sin(t * _tau * 2) * 7), w * .3, 0xFFB92C8A, 0xFFFFD23F, math.sin(t * _tau) * .06);
    mask(Offset(w * .17, h * .72), w * .14, 0xFF2F9A78, 0xFFFFF3FF, -.25);
    mask(Offset(w * .84, h * .71), w * .14, 0xFF3C62C9, 0xFFFFD23F, .24);
    // Multidão de braços para cima.
    for (var i = 0; i < 12; i++) {
      final x = w * i / 11, y = h * (.94 + (i % 2) * .02) - math.sin(t * _tau * 4 + i).abs() * 13;
      c.drawCircle(Offset(x, y), 19, _fill(_a(0xFF2A0B3F)));
      c.drawRect(Rect.fromLTRB(x - 24, y + 15, x + 24, h), _fill(_a(0xFF2A0B3F)));
      final v = math.sin(t * _tau * 4 + i) * .3;
      c.drawLine(Offset(x - 19, y + 24), Offset(x - 26 + v * 20, y - 32), _stroke(_a(0xFF2A0B3F), 9));
      c.drawLine(Offset(x + 19, y + 24), Offset(x + 26 + v * 20, y - 32), _stroke(_a(0xFF2A0B3F), 9));
    }
    for (var i = 0; i < 46 + _extra(50); i++) {
      final p = (_r(i, 411) + t * (1 + i % 3)) % 1;
      c.save();
      c.translate(_r(i, 412) * w + math.sin(p * 9 + i) * 18, p * h * 1.05 - 20);
      c.rotate(p * 16 + i);
      i.isEven
          ? c.drawRect(const Rect.fromLTWH(-4.5, -2.6, 9, 5.2), _fill(_a(tones[i % 5])))
          : c.drawCircle(Offset.zero, 3.6, _fill(_a(tones[i % 5])));
      c.restore();
    }
  }

  // Aniversário: bolo de três andares, velas, balões e presentes.
  void _birthday(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFFFD6E6, 0xFFFFE6F0, 0xFFFFF4E4]);
    const tones = [0xFFFF7FAE, 0xFF8E6BE0, 0xFFFFC24D, 0xFF5CC6C0, 0xFF6FA8F0];
    for (var i = 0; i < 40; i++) {
      c.drawCircle(Offset(_r(i, 420) * w, _r(i, 421) * h * .8), 3 + _r(i, 422) * 4, _fill(_a(tones[i % 5], .22)));
    }
    final line = Path()
      ..moveTo(-5, h * .03)
      ..quadraticBezierTo(w * .5, h * .15, w + 5, h * .03);
    c.drawPath(line, _stroke(_a(0xFFB97BA0), 2.4));
    for (final m in line.computeMetrics()) {
      for (var i = 0; i < 9; i++) {
        final tan = m.getTangentForOffset(m.length * (i + .5) / 9)!;
        final sway = math.sin(t * _tau * 2 + i) * 3;
        _polygon(c, [tan.position.translate(-15, 0), tan.position.translate(15, 0), tan.position.translate(sway, 34)], tones[i % 5]);
      }
    }
    for (var i = 0; i < 5; i++) {
      final o = Offset(w * const [.12, .29, .74, .9, .2][i], h * const [.34, .24, .25, .37, .5][i] + math.sin(t * _tau * 2 + i * 1.4) * 9);
      final r = w * .075;
      c.drawPath(Path()
        ..moveTo(o.dx, o.dy + r * 1.2)
        ..quadraticBezierTo(o.dx + math.sin(t * _tau * 2 + i) * 12, o.dy + r * 2.4, o.dx, o.dy + r * 3.7), _stroke(_a(0xFFB97BA0), 1.6));
      c.drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 2.4), _fill(_a(tones[i], .95)));
      _polygon(c, [o.translate(0, r * 1.15), o.translate(6, r * 1.36), o.translate(-6, r * 1.36)], tones[i]);
      c.drawOval(Rect.fromCenter(center: o.translate(-r * .36, -r * .5), width: r * .42, height: r * .66), _fill(_a(0xFFFFFFFF, .5)));
    }
    // Mesa.
    final table = h * .84;
    c.drawRect(Rect.fromLTRB(0, table, w, h), _fill(_a(0xFFFFFFFF)));
    for (var i = 0; i < 9; i++) {
      c.drawOval(Rect.fromLTWH(i * w / 8 - w / 16, table - 5, w / 8 + 1, 40), _fill(_a(i.isEven ? 0xFFFF9FC4 : 0xFFFFC2DA)));
    }
    c.drawRect(Rect.fromLTRB(0, table - 7, w, table + 9), _fill(_a(0xFFFF7FAE)));
    // Bolo.
    final x = w * .5;
    _rr(c, x - w * .3, table - 18, w * .6, 13, 6, 0xFFE4D3F2);
    var y = table - 18;
    for (final (k, tall, hex, ice) in [(.25, .085, 0xFFFFE2B0, 0xFFFF9FC4), (.185, .075, 0xFFF6C6DC, 0xFFFFFFFF), (.12, .062, 0xFFFFE2B0, 0xFFB79CF0)]) {
      final half = w * k, high = h * tall;
      _rr(c, x - half, y - high, half * 2, high, 8, hex);
      final p = Path()..moveTo(x - half, y - high + 8);
      const n = 7;
      for (var i = 0; i < n; i++) {
        final a = x - half + half * 2 * i / n, b = x - half + half * 2 * (i + 1) / n;
        final drop = high * (.26 + _r(i, 423) * .26);
        p.cubicTo(a, y - high + drop * 1.7, b, y - high + drop * 1.7, b, y - high + 10);
      }
      p
        ..lineTo(x + half, y - high)
        ..lineTo(x - half, y - high)
        ..close();
      c.drawPath(p, _fill(_a(ice)));
      for (var i = 0; i < 6; i++) {
        c.drawCircle(Offset(x - half * .8 + half * 1.6 * i / 5, y - high * .22), 3.4, _fill(_a(tones[i % 5])));
      }
      y -= high;
    }
    for (var i = -2; i <= 2; i++) {
      final cx = x + i * w * .043, top = y - 33;
      _rr(c, cx - 4, top, 8, 34, 2, tones[i + 2]);
      final f = math.sin(t * _tau * (11 + i) + i * 2) * 1.6;
      _glow(c, Offset(cx, top - 10), 21, _a(0xFFFFC24D, .55));
      c.drawPath(Path()
        ..moveTo(cx + f, top - 21)
        ..quadraticBezierTo(cx + 8, top - 6, cx, top - 2)
        ..quadraticBezierTo(cx - 8, top - 6, cx + f, top - 21), _fill(_a(0xFFFF9A3D)));
      c.drawCircle(Offset(cx, top - 7), 2.6, _fill(_a(0xFFFFF2B8)));
    }
    // Presentes, um deles dando pulinhos.
    for (final (px, k, a, b, hop) in [(.12, 44.0, 0xFF8E6BE0, 0xFFFFC24D, 1.0), (.88, 52.0, 0xFF5CC6C0, 0xFFFF7FAE, 0.0)]) {
      final up = hop * math.max(0.0, math.sin(t * _tau * 4)) * 11;
      final o = Offset(w * px, table - 5 - up);
      _rr(c, o.dx - k / 2, o.dy - k, k, k, 4, a);
      _rr(c, o.dx - 5, o.dy - k, 10, k, 0, b);
      _rr(c, o.dx - k / 2 - 4, o.dy - k - 7, k + 8, 13, 3, a);
      _rr(c, o.dx - 5, o.dy - k - 7, 10, 13, 0, b);
      for (final d in [-1.0, 1.0]) {
        c.drawOval(Rect.fromCenter(center: o.translate(d * 11, -k - 14), width: 21, height: 13), _stroke(_a(b), 4.4));
      }
    }
    for (var i = 0; i < 16 + _extra(34); i++) {
      final p = (_r(i, 424) + t * (1 + i % 2)) % 1;
      c.save();
      c.translate(_r(i, 425) * w + math.sin(p * 9 + i) * 14, p * h * .84);
      c.rotate(p * 13 + i);
      _rr(c, -4, -2, 8, 4, 1, tones[i % 5], .9);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(SkinScenePainter old) =>
      old.t != t ||
      old.scene != scene ||
      old.period != period ||
      old.accent != accent ||
      old.text != text ||
      old.surface != surface ||
      old.raised != raised ||
      old.muted != muted ||
      old.energy != energy ||
      old.focus != focus;
}


/// Desenha a cena de uma skin num PNG, para o popup nativo usar como
/// fundo (a janelinha flutuante não roda o Flutter). Pinta a mesma arte do
/// editor, com o véu da cor da skin por cima para o texto ficar legível.
Future<String?> writeSceneSnapshot({
  required SkinScene scene,
  required Color accent,
  required Color text,
  required Color surface,
  required Color raised,
  required Color muted,
  double scrim = .5,
  int width = 720,
  int height = 640,
}) async {
  try {
    final bytes = await _scenePng(
      scene: scene,
      t: .35,
      accent: accent,
      text: text,
      surface: surface,
      raised: raised,
      muted: muted,
      scrim: scrim,
      width: width,
      height: height,
    );
    if (bytes == null) return null;
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/noto_popup_scene.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  } catch (_) {
    return null;
  }
}

/// Uma cena animada da skin em PNG, no instante [t] do ciclo (0 a 1).
Future<Uint8List?> _scenePng({
  required SkinScene scene,
  required double t,
  required Color accent,
  required Color text,
  required Color surface,
  required Color raised,
  required Color muted,
  required double scrim,
  required int width,
  required int height,
}) async {
  try {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = Size(width.toDouble(), height.toDouble());
    SkinScenePainter(
      scene: scene,
      t: t,
      accent: accent,
      text: text,
      surface: surface,
      raised: raised,
      muted: muted,
    ).paint(canvas, size);
    final veil = scrim.clamp(0.0, 1.0);
    if (veil > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = surface.withValues(alpha: veil),
      );
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return null;
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } catch (_) {
    return null;
  }
}

/// Fundo com a cena de uma skin, animado. Usado no editor com a skin da
/// nota ou, quando ela segue o app, a skin do app. [scrim] cobre a cena
/// com a cor de fundo da skin
/// (0 a 1) para o texto continuar fácil de ler.
///
/// [intensity] é o fundo reagindo à escrita (4.10.0): 0 é a cena quase
/// parada, respirando; 1 é a cena no auge. Sem [intensity], a cena anda
/// no ritmo normal de sempre.
class SkinSceneBackground extends StatefulWidget {
  const SkinSceneBackground({
    super.key,
    required this.skin,
    this.scrim = 0,
    this.intensity,
    this.kick,
    this.focus,
  });
  final NotoSkin skin;
  final double scrim;
  final ValueListenable<double>? intensity;

  /// Cada letra escrita soma um no contador: a cena esquenta um pouco
  /// mais (movimento contínuo, sem reiniciar o ciclo).
  final ValueListenable<int>? kick;

  /// Onde o cursor está (coordenadas da tela), para o anel de energia
  /// aparecer no ponto da escrita.
  final Offset? Function()? focus;

  @override
  State<SkinSceneBackground> createState() => _SkinSceneBackgroundState();
}

class _SkinSceneBackgroundState extends State<SkinSceneBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);

  /// Fase do ciclo da cena (0 a 1), avançada na mão para a velocidade
  /// poder mudar no meio do caminho sem pulo: o relógio soma o tempo
  /// que passou multiplicado pela velocidade do momento.
  final ValueNotifier<double> _phase = ValueNotifier(0);
  Duration? _lastTick;

  /// Faísca da escrita: sobe para 1 a cada letra e cai sozinha.
  double _energy = 0;
  Offset? _focusGlobal;

  /// Quanto tempo a cena está parada. Sem escrita nem mudança de ritmo
  /// por um tempo, o relógio para: economia de bateria e o quadro fica
  /// congelado até a próxima letra.
  double _idleSeconds = 0;
  bool _paused = false;
  static const _idleLimit = 10.0;

  @override
  void initState() {
    super.initState();
    widget.kick?.addListener(_onKick);
  }

  @override
  void didUpdateWidget(SkinSceneBackground old) {
    super.didUpdateWidget(old);
    if (old.kick != widget.kick) {
      old.kick?.removeListener(_onKick);
      widget.kick?.addListener(_onKick);
    }
  }

  void _onKick() {
    _focusGlobal = widget.focus?.call() ?? _focusGlobal;
    // A escrita esquenta a cena aos poucos (até 1) e ela esfria devagar.
    // Assim o fundo ganha mais movimento contínuo enquanto se escreve, em
    // vez de reiniciar o ciclo a cada letra.
    _energy = math.min(1.0, _energy + .2);
    _idleSeconds = 0;
    // Cena parada (blocos, papel) também acende, e a que dormiu acorda:
    // precisa do relógio rodando de novo.
    if (mounted && (_paused || widget.skin.staticBackground)) {
      _paused = false;
      setState(() {});
    }
  }

  void _tick(Duration elapsed) {
    final last = _lastTick;
    _lastTick = elapsed;
    if (last == null) return;
    final dt = (elapsed - last).inMicroseconds / 1000000;
    if (_energy > 0) {
      // Esfria devagar: parar de escrever não corta o movimento de uma vez.
      _energy = math.max(0, _energy - dt * .3);
      // Cena parada só precisa do relógio enquanto a faísca existe.
      if (_energy == 0 && widget.skin.staticBackground) setState(() {});
    }
    final quiet = _energy == 0 &&
        (widget.intensity?.value ?? .25) <= .251;
    _idleSeconds = quiet ? _idleSeconds + dt : 0;
    if (_idleSeconds > _idleLimit) {
      _paused = true;
      _idleSeconds = 0;
      _ticker.stop();
      _lastTick = null;
    }
    final level = widget.intensity?.value.clamp(0.0, 1.0).toDouble();
    // Repouso (0,25) anda no ritmo normal da cena; digitando rápido
    // acelera até pouco mais que o dobro, nunca além disso.
    final speed = level == null ? 1.0 : .55 + level * 1.7;
    _phase.value =
        (_phase.value + dt / widget.skin.background.seconds * speed) % 1.0;
  }

  @override
  void dispose() {
    widget.kick?.removeListener(_onKick);
    _ticker.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.skin;
    final cs = Theme.of(context).colorScheme;
    final pal = skin.palette;
    final reduce = MediaQuery.of(context).disableAnimations;
    final moving =
        !reduce && !_paused && (!skin.staticBackground || _energy > .001);
    if (moving) {
      if (!_ticker.isActive) {
        _lastTick = null;
        _ticker.start();
      }
    } else {
      _ticker.stop();
    }
    // Fundo liso (acessibilidade): só a cor do tema, sem desenho.
    if (NotoSkinTheme.plainOf(context)) {
      _ticker.stop();
      return IgnorePointer(child: ColoredBox(color: cs.surface));
    }
    final surface = pal?.surface ?? cs.surface;
    // Posição do cursor agora, nas coordenadas desta cena.
    Offset? focusLocal;
    final focus = _focusGlobal;
    if (focus != null) {
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) focusLocal = box.globalToLocal(focus);
    }
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _phase,
              builder: (context, _) => CustomPaint(
                size: Size.infinite,
                painter: SkinScenePainter(
                  scene: skin.background.scene,
                  t: reduce ? 0 : _phase.value,
                  accent: pal?.accent ?? cs.primary,
                  text: pal?.text ?? cs.onSurface,
                  surface: surface,
                  raised: pal?.raised ?? cs.surfaceContainer,
                  muted: pal?.muted ?? cs.outline,
                  energy: reduce ? 0 : _energy,
                  focus: focusLocal,
                ),
              ),
            ),
          ),
          if (widget.scrim > 0)
            ColoredBox(color: surface.withValues(alpha: widget.scrim)),
        ],
      ),
    );
  }
}

/// Miniatura parada da cena de uma skin (cards de notas com tema próprio).
class SkinSceneThumb extends StatelessWidget {
  const SkinSceneThumb({super.key, required this.skin, this.scrim = .35});
  final NotoSkin skin;
  final double scrim;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pal = skin.palette;
    final surface = pal?.surface ?? cs.surface;
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: 360,
              height: 560,
              child: CustomPaint(
                painter: SkinScenePainter(
                  scene: skin.background.scene,
                  t: .37,
                  accent: pal?.accent ?? cs.primary,
                  text: pal?.text ?? cs.onSurface,
                  surface: surface,
                  raised: pal?.raised ?? cs.surfaceContainer,
                  muted: pal?.muted ?? cs.outline,
                ),
              ),
            ),
          ),
          ColoredBox(color: surface.withValues(alpha: scrim)),
        ],
      ),
    );
  }
}
