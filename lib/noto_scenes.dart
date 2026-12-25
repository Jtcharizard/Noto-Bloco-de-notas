import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_provider/path_provider.dart';

import 'noto_skins.dart';
import 'noto_tiles.dart';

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
        return _SceneMood.light;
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
