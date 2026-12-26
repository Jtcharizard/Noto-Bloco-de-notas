part of 'noto_pets.dart';

// Pets dos temas da 5.0.

Color _c(int hex, [double a = 1]) =>
    Color(0xFF000000 | hex).withValues(alpha: a.clamp(0.0, 1.0));

extension _WorldPen on PetPen {
  /// Forma macia em volta dos pontos.
  void blob(List<double> xy, Color c, {Color? edge = _ink}) =>
      shape(ArtPen.blobPath(xy), c, edge: edge);

  Path _soft(List<double> xy) {
    final path = Path()..moveTo(xy[0], xy[1]);
    final n = xy.length ~/ 2;
    for (var i = 1; i < n - 1; i++) {
      final last = i == n - 2;
      final x = last ? xy[i * 2 + 2] : (xy[i * 2] + xy[i * 2 + 2]) / 2;
      final y = last ? xy[i * 2 + 3] : (xy[i * 2 + 1] + xy[i * 2 + 3]) / 2;
      path.quadraticBezierTo(xy[i * 2], xy[i * 2 + 1], x, y);
    }
    if (n == 2) path.lineTo(xy[2], xy[3]);
    return path;
  }

  /// Rabo, pescoço ou tentáculo passando pelos pontos.
  void rope(List<double> xy, Color c, double w) => tube(_soft(xy), c, w);

  /// Traço fino passando pelos pontos.
  void curve(List<double> xy, Color c, [double w = 1.4]) =>
      canvas.drawPath(_soft(xy), stroke(c, w));

  /// Desenha dos dois lados: -1 à esquerda, 1 à direita.
  void both(void Function(double s) draw) {
    draw(-1);
    draw(1);
  }

  /// Vai e vem rápido durante a brincadeira, [times] vezes.
  double beat(double times) => math.sin(a * _tau * times) * hold;

  void glow(double x, double y, double r, Color c, double k) {
    if (r <= 0) return;
    final at = Offset(x, y);
    canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(colors: [
            c.withValues(alpha: (k * .6).clamp(0.0, 1.0)),
            c.withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: at, radius: r)));
  }

  void nose(double x, double y, [double w = 5, Color c = _ink]) =>
      oval(x, y, w, w * .7, c, edge: null);
}

// ------------------------------------------------------------------ Fofos

void _petPlush(PetPen p) {
  final fur = _c(0xB79BE0), patch = _c(0xF2C95B), felt = _c(0xF7E3D0), red = _c(0xD8506A);
  p.both((s) => p.oval(32 + s * 8, 57, 11, 6, patch));
  p.blob([16, 56, 14, 40, 20, 18, 32, 14, 44, 18, 50, 40, 48, 56, 32, 60], fur);
  p.oval(32, 47, 19, 17, felt);
  for (var i = 0; i < 5; i++) {
    p.line(24.0 + i * 4, 39.4 + (i - 2).abs() * .6, 24.0 + i * 4, 41.4 + (i - 2).abs() * .6, _c(0x8C6FBA), 1);
  }
  p.both((s) => p.arm(32 + s * 15, 38, .5 + p.hold * (s > 0 ? 1.2 : 1.5), fur, 12));
  p.head(() {
    p.both((s) => p.oval(32 + s * 10, 14, 9, 11, s < 0 ? patch : fur, angle: s * .4));
    p.oval(24, 27, 10, 10, _white);
    p.eye(24, 27, 2.8);
    // O outro olho é um botão.
    p.oval(40, 27, 9, 9, red);
    p.line(38.2, 25.2, 41.8, 28.8, _white, 1);
    p.line(41.8, 25.2, 38.2, 28.8, _white, 1);
    p.mouth(32, 33, 7);
    p.poly([28.6, 33.8, 31, 33.8, 29.8, 36.4], _white);
  });
  // O remendo chega voando e é costurado.
  final at = p.toss(const Offset(32, 47.4), Offset(32, 47.4 - math.sin(p.a * math.pi * 2).abs() * 16));
  p.around(at.dx, at.dy, () {
    p.blob([32, 52, 26.6, 46.6, 28.4, 42.6, 32, 45, 35.6, 42.6, 37.4, 46.6], red);
    p.line(29.6, 46, 31, 47.4, _white, .9);
    p.line(33, 47.4, 34.4, 46, _white, .9);
  }, angle: p.beat(2) * .5);
}

void _petSleepy(PetPen p) {
  final fur = _c(0xD9A066), cream = _c(0xFFF0DA), cap = _c(0x7C6BD0), rug = _c(0x6E9FE0);
  final roll = p.hold;
  p.rope([44, 56, 58, 56, 60, 42, 52, 38 + p.sway(1.6) * 2], fur, 6);
  p.torso(fur, cream, w: 25);
  p.head(() {
    p.both((s) {
      p.oval(32 + s * 12.4, 17, 11, 11, fur);
      p.oval(32 + s * 12.4, 17.6, 6, 6, _c(0xF2B0A0), edge: null);
    });
    p.oval(32, 28, 30, 23, fur);
    p.oval(32, 33, 18, 11, cream, edge: null);
    // Olhinhos pesados.
    p.both((s) {
      p.eye(32 + s * 7.4, 27.4, 2.6 - roll * 1);
      p.line(32 + s * 10.6, 25, 32 + s * 4.6, 24.6 + roll * 1.4, _ink, 1.3);
    });
    p.nose(32, 30.6, 4, _c(0x9A5A48));
    p.mouth(32, 33.4, 4.4 + roll * 2);
    p.blob([19, 20, 24, 12, 36, 10, 45, 18, 47, 21, 32, 18.6], cap);
    p.rope([40, 13, 52, 12, 55 + p.sway(2) * 1.4, 22], cap, 5);
    p.oval(55 + p.sway(2) * 1.4, 24, 7, 7, cream);
    p.box(18, 18.6, 28, 4.4, 2.2, cream);
  }, angle: roll * .12, dy: roll * 2);
  // Cobertor que sobe até o queixo.
  final y = 53 - roll * 13;
  p.blob([14, 60, 13, y + 2, 22, y - 1, 32, y + 1, 42, y - 1, 51, y + 2, 50, 60, 32, 61], rug);
  for (var i = 0; i < 3; i++) {
    if (y + 5 + i * 6 < 58) p.line(17, y + 5 + i * 6, 47, y + 5 + i * 6, _c(0xBFDCFA), 1.3);
  }
  p.both((s) => p.oval(32 + s * 9, y + .6, 7, 5, fur));
}

// ------------------------------------------------------------- Comidinhas

void _petSushi(PetPen p) {
  final body = _c(0xF79AAE), pale = _c(0xFFD3DA), band = _c(0xC23B3B);
  for (var i = 0; i < 6; i++) {
    final x = 21 + i * 4.4, w = p.sway(2.4, i * 1.1) * 2.4;
    p.rope([x, 44, x + w, 52, x + (i - 2.5) * 2 - w, 58], i.isEven ? body : _c(0xF286A0), 4);
  }
  p.head(() {
    p.poly([32, -2, 48, 13, 42, 18, 22, 18, 16, 13], body);
    p.blob([20, 46, 18, 30, 22, 14, 32, 4, 42, 14, 46, 30, 44, 46, 32, 48], body);
    p.oval(32, 40, 17, 9, pale, edge: null);
    for (final (x, y) in [(27.0, 14.0), (36.0, 11.0), (39.0, 18.0)]) {
      p.oval(x, y, 3, 3, pale, edge: null);
    }
    p.box(19.4, 20, 25.4, 5, 1, _white);
    p.oval(32, 22.5, 4.4, 4.4, band, edge: null);
    p.eyes(25, 39, 32.4, 3.2);
    p.mouth(32, 36.4, 5);
    p.cheeks(20.6, 43.4, 36.6, _c(0xE8607C));
  });
  // Dois tentáculos longos com hashis e um sushi.
  final spin = p.beat(2) * .5, lift = p.hold;
  p.rope([44, 42, 54, 44 - lift * 8, 52, 34 - lift * 12], body, 4);
  p.rope([20, 42, 10, 46, 10, 38], body, 4);
  p.around(52, 34 - lift * 12, () {
    p.line(50, 38, 58, 12, _ink, 3);
    p.line(50, 38, 58, 12, band, 1.6);
    p.line(53, 38, 62, 14, _ink, 3);
    p.line(53, 38, 62, 14, band, 1.6);
    if (lift > .1) {
      p.box(53, 10, 12, 8, 2, _white);
      p.box(53, 7.6, 12, 5, 2.4, _c(0xFA8A5F));
      p.line(56, 8.6, 57, 11.6, _c(0xFFD2B8), 1);
    }
  }, angle: spin * .5 - .1);
}

void _petPizzeria(PetPen p) {
  final tan = _c(0xD98B4A), white = _c(0xFFF6E8), dark = _c(0x5B3A2A), dough = _c(0xF7DFA8);
  p.blob([14, 57, 13, 42, 22, 34, 42, 34, 51, 42, 50, 57, 32, 60], white);
  p.blob([40, 36, 50, 42, 50, 56, 42, 56, 38, 46], tan, edge: null);
  p.both((s) => p.oval(32 + s * 9, 58, 9, 4.6, _c(0xF2B0A0)));
  p.head(() {
    p.both((s) => p.oval(32 + s * 15, 23, 9, 7, s < 0 ? dark : tan, angle: s * .5));
    p.oval(32, 30, 32, 24, white);
    p.blob([17, 30, 18, 21, 27, 18, 29, 26, 26, 38, 20, 38], dark, edge: null);
    p.blob([47, 30, 46, 21, 37, 18, 35, 26, 38, 38, 44, 38], tan, edge: null);
    p.eyes(23.6, 40.4, 28.6, 2.9);
    p.nose(32, 32, 5, _c(0xE88A8A));
    p.mouth(32, 34.6, 5.4);
    p.box(29.8, 36, 4.4, 3.4, .6, _white);
    // Chapéu de pizzaiolo.
    p.blob([22, 18, 18, 10, 25, 5, 32, 7, 39, 5, 46, 10, 42, 18], _white);
    p.box(22, 15, 20, 5.4, 1.6, _white);
    p.line(27, 9, 28, 14, _c(0xD8CFC4), 1);
    p.line(37, 9, 36, 14, _c(0xD8CFC4), 1);
  }, angle: p.beat(2) * .05);
  // Massa girando no dedo.
  final lift = p.hold;
  p.arm(48, 42, .9 + lift * 1.7, white, 12);
  final o = p.toss(const Offset(55, 43), const Offset(55, 17));
  p.around(o.dx, o.dy, () => p.oval(o.dx, o.dy, 21, 7 + lift * 2, dough), angle: math.sin(p.a * _tau * 3) * .3 * lift);
  p.oval(o.dx, o.dy - .6, 13, 3.4, _c(0xE5563C), edge: null);
  for (var i = 0; i < 3; i++) {
    final v = p.time * 5 * (p.playing ? 1 : 0) + i * 2.1;
    p.oval(o.dx + math.cos(v) * 5, o.dy - .6 + math.sin(v) * 1.2, 2.6, 1.6, _c(0xFFE08A), edge: null);
  }
}

void _petWatermelon(PetPen p) {
  final fur = _c(0xA8643A), belly = _c(0xF2D0A0), leg = _c(0x7A4426);
  p.both((s) => p.box(32 + s * 8 - 2.4, 48, 4.8, 11, 2, leg));
  p.blob([18, 52, 16, 40, 24, 32, 42, 32, 49, 42, 46, 54, 32, 56], fur);
  p.oval(32, 47, 15, 14, belly, edge: null);
  p.head(() {
    p.both((s) {
      p.oval(32 + s * 10, 11, 7, 9, fur, angle: s * .3);
      p.oval(32 + s * 10, 11.6, 3.6, 5, _c(0xE8A07A), edge: null, angle: s * .3);
    });
    p.blob([18, 26, 19, 14, 32, 9, 45, 14, 46, 26, 40, 37, 32, 40, 24, 37], fur);
    p.blob([25, 33, 27, 27, 32, 26, 37, 27, 39, 33, 32, 39], belly, edge: null);
    p.eyes(24.6, 39.4, 22.6, 3);
    p.nose(32, 28.4, 6, _c(0x4A2616));
    p.mouth(32, 32.6, 6);
    p.both((s) => p.line(32 + s * 8, 31, 32 + s * 15, 30 + s * p.sway(3) * .4, leg, .8));
  }, dy: p.beat(3).abs() * 2);
  // Fatia com mordida e sementes voando.
  final k = p.hold;
  p.around(32, 46, () {
    p.shape(Path()..addArc(const Rect.fromLTWH(18, 34, 28, 26), 0, math.pi)..close(), _c(0x2E8B57));
    p.shape(Path()..addArc(const Rect.fromLTWH(20.4, 35.4, 23.2, 21), 0, math.pi)..close(), _c(0xF2455F), edge: _c(0xE8F5CC));
    if (k > .4) {
      p.oval(28, 46, 6, 6, belly, edge: null);
      p.oval(33, 46, 6, 6, belly, edge: null);
    }
    for (final (x, y) in [(25.0, 49.6), (32.0, 52.4), (39.0, 49.6)]) {
      p.oval(x, y, 1.6, 2.6, _ink, edge: null);
    }
  }, dy: -k * 6);
  p.both((s) => p.oval(32 + s * 13, 47 - k * 6, 6, 5.4, leg));
  if (p.playing && p.a > .35 && p.a < .9) {
    for (var i = 0; i < 5; i++) {
      final q = ((p.a - .35) / .55 - i * .1).clamp(0.0, 1.0);
      if (q > 0 && q < 1) p.oval(37 + q * 24, 32 - math.sin(q * math.pi) * (9 + i * 3) + q * 12, 2.4, 1.7, _ink, edge: null);
    }
  }
}

void _petChocolate(PetPen p) {
  final fur = _c(0x7A4A30), snout = _c(0xA9714C), horn = _c(0xF0CF9E), choco = _c(0x4A2418);
  p.torso(fur, snout, w: 26);
  p.arm(20, 44, .4, fur);
  p.head(() {
    // Galhada larga.
    p.both((s) {
      p.blob([32 + s * 8, 14, 32 + s * 14, 14, 32 + s * 19, 8, 32 + s * 18, -1, 32 + s * 23, 4, 32 + s * 25, -2, 32 + s * 28, 5, 32 + s * 31, 3, 32 + s * 30, 13, 32 + s * 20, 20, 32 + s * 9, 18], horn);
      p.oval(32 + s * 13, 21, 10, 5, fur, angle: -s * .3);
    });
    p.blob([21, 22, 23, 11, 32, 9, 41, 11, 43, 22, 41, 30, 32, 33, 23, 30], fur);
    p.blob([21, 32, 24, 26, 32, 25, 40, 26, 43, 32, 40, 39, 32, 41, 24, 39], snout);
    p.eyes(26, 38, 20.6, 2.6);
    p.both((s) => p.oval(32 + s * 4.4, 30, 2.8, 2.2, _ink, edge: null));
    p.mouth(32, 34, 7);
    p.oval(32, 42, 4, 6, fur);
  });
  // Xícara de calda e o morango mergulhado.
  p.box(39, 47, 16, 12, 3, _c(0xE8694A));
  p.oval(47, 47, 16, 5, _c(0x6B3522));
  final dip = p.playing ? math.sin(p.a * math.pi * 3).abs() * p.hold : 0.0;
  final y = 38 - 6 * p.hold + dip * 13;
  p.arm(44, 43, 1.1 + p.hold * .5 - dip * .5, fur, 11);
  p.blob([42.6, y, 47, y - 3, 51.4, y, 50, y + 5, 47, y + 9, 44, y + 5], _c(0xE8384A));
  if (p.a > .25 && p.a < .97) p.blob([43.4, y + 3, 47, y + 2, 50.6, y + 3, 49.4, y + 6.6, 47, y + 9, 44.6, y + 6.6], choco, edge: null);
  p.poly([43.4, y - .8, 47, y - 4.4, 50.6, y - .8, 47, y + .8], _c(0x5FA04A));
  p.oval(47, 49.4, 14.6, 3, choco, edge: null);
}

void _petBurger(PetPen p) {
  final fur = _c(0xE8C49A), white = _c(0xFFF6EA), red = _c(0xE4572E);
  p.torso(fur, white, w: 30);
  p.box(22, 40, 20, 4.4, 2, red);
  p.oval(32, 45, 5, 5, _c(0xFFC93C));
  p.head(() {
    p.both((s) => p.blob([32 + s * 11, 14, 32 + s * 18, 10, 32 + s * 20, 19, 32 + s * 14, 21], fur));
    p.blob([15, 28, 17, 15, 32, 11, 47, 15, 49, 28, 44, 38, 32, 40, 20, 38], fur);
    p.blob([28, 12, 32, 11, 36, 12, 34.6, 27, 29.4, 27], white, edge: null);
    p.eyes(23.4, 40.6, 23.4, 3);
    // Bochechas caídas e dentinhos para cima.
    p.both((s) => p.oval(32 + s * 6.4, 32, 14, 11, white));
    p.nose(32, 26.6, 8);
    p.mouth(32, 34.6, 9);
    p.both((s) => p.poly([32 + s * 5, 36.4, 32 + s * 7.6, 36.4, 32 + s * 6.3, 32.8], _white));
    p.line(27, 17, 29.6, 19, _c(0xC49A6A), 1.2);
    p.line(37, 17, 34.4, 19, _c(0xC49A6A), 1.2);
  }, dy: p.playing && p.a > .8 ? math.sin((p.a - .8) * 15.7) * 3 : 0);
  // As camadas caem uma por uma.
  const layers = [(0xE0A04C, 4.6), (0x7CB84A, 2.6), (0xFFC83D, 2.2), (0x6B3522, 3.8), (0xE0A04C, 6.4)];
  var y = 60.0;
  for (final (i, (hex, h)) in layers.indexed) {
    y -= h;
    final k = p.playing ? ((p.a - i * .12) / .16).clamp(0.0, 1.0) : 1.0;
    p.box(24, y - (1 - k) * 40, 16, h, i == 4 ? 3 : 1.2, _c(hex, p.playing ? k : 1), edge: _c(0x2B2430, k));
  }
  p.both((s) => p.oval(32 + s * 11, 52, 7, 6, fur));
}

void _petBarbecue(PetPen p) {
  final gray = _c(0xA8917C), black = _c(0x4E4654), white = _c(0xFFFBF2), red = _c(0xE2432E);
  final fan = p.beat(5);
  p.both((s) {
    p.line(32 + s * 5, 50, 32 + s * 6, 59, _ink, 3.4);
    p.line(32 + s * 5, 50, 32 + s * 6, 59, red, 1.8);
    p.line(32 + s * 6, 59, 32 + s * 11, 59.4, red, 1.8);
  });
  p.blob([18, 50, 17, 38, 26, 31, 40, 32, 47, 42, 44, 52, 32, 55], gray);
  p.blob([24, 50, 24, 40, 32, 36, 40, 40, 40, 50, 32, 54], white, edge: null);
  p.poly([46, 40, 60, 46, 45, 50], black);
  p.blob([24, 32, 32, 30, 40, 32, 38, 41, 32, 44, 26, 41], black, edge: null);
  p.head(() {
    p.rope([26, 13, 18, 8, 9, 9 + p.sway(2)], black, 1.6);
    p.oval(32, 21, 23, 21, gray);
    p.blob([25, 15, 32, 10, 39, 15, 37, 20, 32, 18, 27, 20], black, edge: null);
    p.blob([25.6, 28, 32, 24, 38.4, 28, 32, 32], _white, edge: null);
    p.both((s) => p.oval(32 + s * 5.6, 21, 7, 7, red, edge: null));
    p.eyes(26.4, 37.6, 21, 2.5);
    p.poly([28.6, 24, 35.4, 24, 32, 32 + (p.playing ? 1.4 : 0)], red);
    p.line(29, 24.6, 32, 26, _ink, .8);
  }, angle: fan * .05);
  // Grelha com brasa e o leque.
  p.box(3, 51, 18, 7, 2, _c(0x4A3A3A));
  for (var i = 0; i < 4; i++) {
    p.oval(6.0 + i * 4, 51, 4.4, 3.4, i.isEven ? _c(0xFF7A2B) : _c(0xE2432E), edge: null);
  }
  p.line(2, 47.4, 22, 47.4, _ink, 1.4);
  p.box(6, 43.6, 12, 4.4, 2, _c(0x9C4326));
  p.glow(12, 50, 10 + p.hold * 6, _c(0xFF9A3C), .5 + p.hold * .8);
  for (var i = 0; i < 4 && p.playing; i++) {
    final k = (p.a * 2 + i * .25) % 1;
    p.oval(8 + i * 3 + math.sin(k * 6) * 2, 44 - k * 26, 1.8, 1.8, _c(0xFFC24A, 1 - k), edge: null);
  }
  p.around(22, 42, () {
    p.blob([22, 42, 20, 34, 12, 30, 8, 36, 14, 43], _c(0xF2D9A0));
    p.line(22, 42, 12, 34, _c(0xB98A4A), .8);
    p.line(22, 42, 12, 39, _c(0xB98A4A), .8);
    p.oval(23, 42.6, 7, 5, gray);
  }, angle: fan * .45);
}

// --------------------------------------------------------------- Natureza

void _petCave(PetPen p) {
  final rock = _c(0x7F7F9E), light = _c(0xA9A9C6), dark = _c(0x5A5A7A), gem = _c(0x7FE0E8), moss = _c(0x7DBB6A);
  final glow = p.hold;
  p.both((s) => p.poly([32 + s * 4, 50, 32 + s * 14, 50, 32 + s * 15, 60, 32 + s * 3, 60], dark));
  p.poly([17, 36, 24, 30, 40, 30, 47, 36, 46, 52, 38, 55, 26, 55, 18, 52], rock);
  p.poly([24, 30, 40, 30, 36, 36, 26, 36], light, edge: null);
  p.both((s) => p.around(32 + s * 16, 37, () {
        p.poly([32 + s * 12, 34, 32 + s * 21, 34, 32 + s * 21, 43, 32 + s * 14, 43], rock);
        p.poly([32 + s * 14, 43, 32 + s * 23, 43, 32 + s * 24, 53, 32 + s * 13, 53], light);
      }, angle: -s * glow * .7));
  p.head(() {
    p.poly([19, 14, 27, 9, 39, 8, 46, 15, 46, 28, 39, 33, 25, 33, 18, 27], rock);
    p.poly([19, 14, 27, 9, 39, 8, 46, 15, 34, 17], light, edge: null);
    p.blob([20, 13, 26, 7, 33, 9, 40, 6, 46, 13, 38, 14, 32, 12.4, 27, 15], moss);
    p.line(41, 17, 44, 22, dark, 1.2);
    p.line(44, 22, 42, 25, dark, 1.2);
    p.both((s) => p.oval(32 + s * 6.6, 22, 7.4, 7.4, _c(0x2A2848), edge: null));
    p.eyes(25.4, 38.6, 22, 2.6, gem);
    p.mouth(32, 28, 7);
    p.line(36, 7, 37, 2, moss, 1.6);
    p.oval(37, 1.6, 4, 3, _c(0xFFB3D9));
  });
  p.poly([32, 38, 37, 43, 32, 50, 27, 43], _c(0x2A2848));
  final o = p.toss(const Offset(32, 44), Offset(32, 44 - math.sin(p.a * math.pi) * 14));
  if (p.playing) p.glow(o.dx, o.dy, 15, gem, glow * 1.6);
  p.poly([o.dx, o.dy - 6, o.dx + 4, o.dy - 1, o.dx, o.dy + 6, o.dx - 4, o.dy - 1], gem);
  p.poly([o.dx, o.dy - 6, o.dx + 4, o.dy - 1, o.dx, o.dy], _white.withValues(alpha: .6), edge: null);
}

void _petVeggies(PetPen p) {
  final fur = _c(0x7A584C), snout = _c(0xD99A8C), mane = _c(0x3E2A2A), soil = _c(0x8A5A3C), carrot = _c(0xF2812C), leaf = _c(0x5FA047);
  // Puxa, puxa... e a cenoura sai de uma vez.
  final tug = p.playing && p.a < .45 ? math.sin(p.a / .45 * _tau * 3) * 2 : 0.0;
  final out = p.playing ? Curves.easeOutBack.transform(((p.a - .45) / .14).clamp(0.0, 1.0)) * (p.a > .88 ? (1 - p.a) / .12 : 1.0) : 0.0;
  p.torso(fur, snout, w: 27);
  p.head(() {
    for (var i = 0; i < 7; i++) {
      p.poly([22.0 + i * 3, 14 - (i % 2) * 1, 23.6 + i * 3, 5 + (i - 3).abs() * 1.0, 26.0 + i * 3, 13], mane);
    }
    p.both((s) => p.poly([32 + s * 10, 15, 32 + s * 19, 7, 32 + s * 17, 20], fur));
    p.blob([17, 26, 19, 14, 32, 10, 45, 14, 47, 26, 41, 36, 32, 38, 23, 36], fur);
    p.oval(32, 30, 17, 12, snout);
    p.both((s) {
      p.oval(32 + s * 3.4, 29, 2.8, 3.8, _ink, edge: null);
      p.poly([32 + s * 8, 34, 32 + s * 11.4, 33, 32 + s * 11.6, 25], _white);
    });
    p.eyes(23.6, 40.4, 21.6, 2.7);
    p.mouth(32, 34.8, 7);
    // Lenço de jardineiro.
    p.blob([20, 17, 25, 11, 32, 9.6, 39, 11, 44, 17, 32, 14.4], _c(0x4F9DC0));
    p.oval(28, 12.6, 2, 2, _white, edge: null);
    p.oval(36, 12.6, 2, 2, _white, edge: null);
  }, angle: tug * .05 - out * .08);
  final y = 60 - tug.abs() - out * 40;
  p.canvas.save();
  p.canvas.clipRect(Rect.fromLTRB(-30, -60, 94, 58.5 + out * 10));
  p.around(51, y, () {
    p.both((s) => p.blob([51, y - 6, 51 + s * 3, y - 13, 51 + s * 9, y - 17, 51 + s * 6, y - 9], leaf));
    p.blob([51, y - 6, 48, y - 14, 51, y - 20, 54, y - 14], leaf);
    p.blob([44, y - 5, 51, y - 8, 58, y - 5, 56, y + 6, 51, y + 20, 46, y + 6], carrot);
    p.line(46, y, 50, y + .6, _c(0xC95F18), 1.2);
    p.line(53, y + 5, 56, y + 4.4, _c(0xC95F18), 1.2);
    p.line(48, y + 9, 51, y + 9.6, _c(0xC95F18), 1.2);
  }, angle: out * .25);
  p.canvas.restore();
  p.blob([37, 61, 41, 55.6, 51, 54.4, 61, 55.6, 65, 61, 51, 62.4], soil);
  p.arm(43, 43, .9 + out * 1.4, fur, 11);
  p.arm(21, 43, .4 + out * 1.8, fur, 10);
  if (p.playing && p.a > .45 && p.a < .8) {
    for (var i = 0; i < 7; i++) {
      final k = (p.a - .45) / .35;
      p.oval(51 + (i - 3) * k * 6, 56 - math.sin(k * math.pi) * (14 + i % 3 * 5), 2.8, 2.4, soil.withValues(alpha: 1 - k), edge: null);
    }
  }
}

void _petHive(PetPen p) {
  final fur = _c(0xC9A06A), vest = _c(0x4A342A), cream = _c(0xF7E2B8), honey = _c(0xF2A21A);
  p.blob([44, 52, 60, 58, 63, 38, 56, 28 + p.sway(1.8) * 2, 50, 40, 44, 44], vest);
  p.torso(fur, cream, w: 24);
  p.blob([21, 42, 26, 38, 38, 38, 43, 42, 38, 52, 32, 44, 26, 52], vest, edge: null);
  p.arm(23, 44, .4 + p.hold * .6, fur);
  p.head(() {
    p.both((s) => p.oval(35 + s * 8, 14, 7, 7, fur));
    // Focinho comprido apontando para o favo.
    p.blob([44, 24, 43, 13, 33, 11, 25, 17, 14, 25, 9, 30, 11, 33, 22, 32, 33, 35, 42, 32], fur);
    p.blob([44, 24, 43, 15, 38, 13, 37, 25, 41, 32], vest, edge: null);
    p.nose(10.6, 30.6, 4.4);
    p.eye(30, 20.6, 2.8);
    p.oval(32, 26.4, 5, 3, _c(0xF2A08A, .7), edge: null);
    p.curve([15, 32, 20, 32.4, 24, 31], _ink, 1.2);
    // Língua fina.
    final k = p.playing ? math.sin(p.a * math.pi * 4).abs() * p.hold : 0.0;
    if (k > .02) p.curve([11, 32, 9, 36, 9 + p.sway(8), 34 + k * 9], _c(0xF27F8C), 2);
  }, angle: -p.hold * .1);
  p.both((s) => p.poly([32 + s * 8 - 5, 59.4, 32 + s * 8, 56, 32 + s * 8 + 5, 59.4], _ink, edge: null));
  // Favo escorrendo.
  for (final (x, y) in [(8.0, 47.0), (14.6, 47.0), (4.7, 53.0), (11.3, 53.0), (17.9, 53.0)]) {
    p.star(x, y, 4.4, honey, points: 3, edge: _c(0x9A5B00));
    p.poly([for (var i = 0; i < 6; i++) ...[x + math.sin(i * 1.047) * 3.8, y - math.cos(i * 1.047) * 3.8]], _c(0xFFC94A), edge: _c(0x9A5B00));
  }
  p.line(14, 56, 14, 58 + p.sway(1.4) * 1.4, honey, 2.6);
}

void _petTulips(PetPen p) {
  final wing = _c(0xF08BB4), wing2 = _c(0xF7B63A), body = _c(0x4A3350);
  // As tulipas ficam no chão; ela pousa numa e na outra.
  for (final (x, hex) in [(10.0, 0xE2466B), (32.0, 0xFFD25C), (54.0, 0x9B5FC0)]) {
    p.line(x, 60, x, 53, _c(0x5D9C4B), 2.2);
    p.blob([x - 5, 47, x - 2, 49, x, 46, x + 2, 49, x + 5, 47, x + 5, 53, x, 56, x - 5, 53], _c(hex));
  }
  final dx = p.playing ? math.sin(p.a * _tau) * 19 : 0.0, dy = p.playing ? -math.sin(p.a * _tau * 2).abs() * 7 : 0.0;
  final f = .82 + p.sway(p.playing ? 16 : 3.4) * .18;
  p.around(32, 28, () {
    p.around(32, 28, () {
      p.both((s) {
        p.blob([32, 25, 32 + s * 8, 8, 32 + s * 24, 3, 32 + s * 29, 13, 32 + s * 22, 25, 32 + s * 8, 28], wing);
        p.blob([32, 28, 32 + s * 10, 28, 32 + s * 21, 31, 32 + s * 20, 42, 32 + s * 10, 43], wing2);
        p.oval(32 + s * 19, 13, 8, 8, _c(0xFFE3F0), edge: null);
        p.oval(32 + s * 19, 13, 4, 4, _c(0xB02E6A), edge: null);
        p.oval(32 + s * 13.6, 35, 5, 5, _c(0xFFF3D0), edge: null);
      });
    }, sx: f);
    p.box(29, 24, 6, 19, 3, body);
    p.line(30, 34, 34, 34, _c(0xF7B63A), 1.4);
    p.line(30, 38, 34, 38, _c(0xF7B63A), 1.4);
    p.both((s) {
      p.curve([32 + s * 2, 13, 32 + s * 4, 6, 32 + s * 9, 3 + p.sway(3, s)], _ink, 1.4);
      p.oval(32 + s * 9, 3 + p.sway(3, s), 3, 3, wing2);
    });
    p.oval(32, 19, 17, 15, _c(0x7A5478));
    p.eyes(28, 36, 18.6, 2.8);
    p.mouth(32, 22, 4.4);
    p.cheeks(24.8, 39.2, 22, wing);
  }, dx: dx, dy: dy, angle: p.playing ? math.cos(p.a * _tau) * .18 : 0);
}

// -------------------------------------------------------------------- Mar

void _petSubmarine(PetPen p) {
  final blue = _c(0x4F9CC4), deep = _c(0x35789E), pale = _c(0xE6F5FA), brass = _c(0xE8B84A);
  final up = p.hold;
  p.around(50, 44, () => p.blob([48, 46, 52, 36, 48, 26, 55, 27, 58, 32, 62, 25, 66, 27, 61, 37, 56, 50], blue), angle: p.sway(2) * .12);
  p.blob([6, 42, 9, 26, 24, 20, 40, 24, 52, 38, 53, 52, 40, 59, 18, 58, 8, 52], blue);
  p.blob([7, 46, 20, 48, 38, 46, 46, 54, 34, 58.6, 18, 57.6, 9, 52], pale, edge: null);
  for (var i = 0; i < 4; i++) {
    p.curve([14.0 + i * 6, 50, 15.0 + i * 6, 54, 18.0 + i * 5, 57], _c(0xB4D6E4), 1);
  }
  p.eye(17, 39, 3);
  p.eye(33, 39, 3);
  p.mouth(25, 42.6, 8);
  p.cheeks(12.4, 38, 44, _c(0xF7A0B0));
  p.around(38, 50, () => p.oval(42, 53, 14, 7, deep, angle: .6), angle: p.sway(2.6) * .2 - up * .5);
  // Quepe de capitão e periscópio.
  p.blob([14, 24, 16, 17, 25, 15, 34, 17, 36, 24], _white);
  p.box(14, 21.6, 22, 4, 1.6, _c(0x1F4058));
  p.star(25, 19, 2.6, brass);
  final y = 20 - up * 17;
  p.box(38, y + 3, 5, 26 - y, 1, brass);
  p.around(40, y + 4, () {
    p.box(31, y, 12, 6.4, 2, brass);
    p.oval(31, y + 3.2, 4, 6, _c(0xBFF0FF));
  }, sx: p.playing && p.a > .5 ? -1 : 1);
  if (p.playing) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 3 + i / 6) % 1, d = (i - 2.5) * 2.4;
      p.oval(25 + d * k * 2, 13 - math.sin(k * math.pi) * 14 + k * 5, 2.8, 3.6, _c(0x9FE3F7, up * (1 - k * .6)), edge: null);
    }
  }
}

void _petPirate(PetPen p) {
  final gray = _c(0xAEB8C6), white = _c(0xFFFDF8), beak = _c(0xF2B03C), red = _c(0xD9534A);
  final up = p.hold;
  p.both((s) {
    p.line(32 + s * 5, 52, 32 + s * 6, 58, beak, 2.4);
    p.poly([32 + s * 2, 60, 32 + s * 6, 56.6, 32 + s * 11, 60], beak);
  });
  p.blob([18, 50, 17, 38, 26, 30, 38, 30, 47, 38, 46, 50, 32, 56], white);
  p.poly([44, 42, 60, 47, 44, 51], gray);
  p.around(20, 40, () => p.blob([21, 35, 14, 40, 12, 52, 20, 50, 25, 42], gray), angle: p.sway(2) * .06);
  p.head(() {
    p.oval(32, 23, 25, 23, white);
    p.eye(26, 22, 2.8);
    p.blob([28.6, 26, 36, 24.4, 46, 28, 44, 32, 34, 31], beak);
    p.line(30, 28.4, 42, 28.8, _ink, 1);
    p.oval(42.6, 30.4, 3, 2, red, edge: null);
    // Lenço e tapa-olho.
    p.blob([19, 19, 22, 10, 32, 6.4, 42, 10, 45, 19, 32, 15.6], red);
    for (final (x, y) in [(26.0, 11.6), (33.0, 9.6), (39.6, 13.4)]) {
      p.oval(x, y, 2.6, 2.6, white, edge: null);
    }
    p.rope([20, 18, 12, 18, 9, 23 + p.sway(3) * 1.4], red, 2.6);
    p.line(20, 17.6, 45, 21, _ink, 1.4);
    p.oval(38.4, 21.4, 8, 8, _c(0x2B2430));
  }, angle: -up * .08);
  // Sabre erguido com brilho.
  p.around(44, 42, () {
    p.blob([45, 40, 49, 26, 46, 10, 53, 24, 50, 40], _c(0xDCE6F0));
    p.line(42, 40.6, 53, 40.6, _ink, 3.6);
    p.line(42, 40.6, 53, 40.6, _c(0xF0C063), 2);
    p.blob([42, 38, 50, 40, 50, 46, 43, 48, 38, 43], gray);
  }, angle: .9 - up * 1.0 + p.beat(3) * .12);
  if (up > .8) p.star(47, 5, 5, _c(0xFFF3C4), points: 4, angle: p.a * 4);
}

void _petAtlantis(PetPen p) {
  final top = _c(0x6A8FD8), spot = _c(0xBFE0FF), belly = _c(0xEFF7FF), gold = _c(0xF2D479);
  final glide = p.playing ? math.sin(p.a * _tau) : 0.0, f = p.sway(2.4) * 4;
  p.around(32, 34, () {
    p.rope([32, 48, 34 + p.sway(2) * 3, 56, 30 - p.sway(2) * 4, 64], top, 2.6);
    p.blob([32, 14, 44, 20, 58, 25 + f, 65, 31 + f * 1.4, 52, 40 + f * .4, 40, 48, 32, 51, 24, 48, 12, 40 + f * .4, -1, 31 + f * 1.4, 6, 25 + f, 20, 20], top);
    p.blob([32, 28, 42, 30, 44, 38, 32, 47, 20, 38, 22, 30], belly, edge: null);
    for (final (x, y, r) in [(12.0, 30.0, 4.0), (18.0, 25.0, 3.0), (52.0, 30.0, 4.0), (46.0, 25.0, 3.0), (32.0, 20.0, 3.4)]) {
      p.oval(x, y + (x - 32).abs() * f * .03, r, r, spot, edge: null);
    }
    p.both((s) => p.blob([32 + s * 5, 16, 32 + s * 6, 8, 32 + s * 10, 9, 32 + s * 10, 18], top));
    p.eyes(25.4, 38.6, 33, 3);
    p.mouth(32, 37, 6);
    p.cheeks(20.8, 43.2, 38, _c(0xF7A0C0));
    // Tridente nas costas, que brilha.
    p.around(50, 36, () {
      p.line(50, 54, 50, 12, _ink, 3.8);
      p.line(50, 54, 50, 12, gold, 2.2);
      p.curve([44, 8, 44, 17, 50, 18, 56, 17, 56, 8], _ink, 3.8);
      p.curve([44, 8, 44, 17, 50, 18, 56, 17, 56, 8], gold, 2.2);
      p.poly([48, 8, 50, 2, 52, 8], gold);
      p.oval(50, 40, 8, 5, top);
    }, angle: .3 + p.hold * -.3);
    if (p.playing) p.glow(50, 8, 14, _c(0x8FF0D0), p.hold * 1.5);
  }, dx: glide * 7, dy: -p.hump * 8, angle: glide * .2);
}

void _petIceberg(PetPen p) {
  final body = _c(0x8FA9C4), dark = _c(0x5F7C9C), belly = _c(0xF4F9FC), horn = _c(0xF7E6C0);
  final cut = p.beat(3);
  p.around(30, 46, () {
    p.blob([48, 48, 56, 40, 64, 40, 60, 47, 64, 54, 55, 54], body);
    p.blob([10, 46, 12, 30, 26, 24, 42, 29, 54, 44, 50, 56, 30, 59, 14, 56], body);
    p.blob([11, 48, 24, 50, 42, 49, 48, 55, 30, 58.4, 15, 55.4], belly, edge: null);
    for (final (x, y, r) in [(30.0, 28.0, 3.0), (37.0, 32.0, 3.6), (43.0, 38.0, 3.0), (36.0, 26.6, 2.0), (47.0, 44.0, 2.4)]) {
      p.oval(x, y, r, r * .8, dark, edge: null);
    }
    p.eyes(18.6, 31.4, 39, 2.9);
    p.mouth(25, 42.4, 6);
    p.cheeks(14.6, 35.6, 43.4, _c(0xF7A0B0));
    p.oval(37, 54, 12, 6, dark, angle: .5 + p.sway(2) * .15);
    // Chifre torcido.
    p.poly([18, 30, 25, 26, 6, -3], horn);
    for (var i = 1; i < 6; i++) {
      final k = i / 6;
      p.line(18 - k * 12, 30 - k * 33, 25 - k * 19 + 1.6, 27 - k * 30 + 2.4, _c(0xC9A66A), 1);
    }
  }, angle: cut * .1 - p.hold * .06, dx: p.hold * -2);
  if (p.playing) {
    // Raspas de gelo e o floco que ele risca.
    p.star(11, 9, 7 * p.hold, _c(0xBFE9FA, p.hold), points: 6, angle: p.a, edge: _c(0x5FA9CC, p.hold));
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 3 + i / 6) % 1;
      p.star(6 + i * 3 + k * (i - 3) * 3, 6 + k * 22, 1.8, _c(0xDFF6FF, (1 - k) * p.hold), points: 4, edge: _c(0x5FA9CC, (1 - k) * p.hold));
    }
  }
}

void _petSurf(PetPen p) {
  final blue = _c(0x5F93C8), deep = _c(0x3F6FA6), pale = _c(0xEAF5FC), wax = _c(0xFF8A5B);
  final hop = p.hump, spin = p.playing ? ((p.a - .25) / .5).clamp(0.0, 1.0) : 0.0;
  if (hop < .5) {
    for (var i = 0; i < 6; i++) {
      p.oval(4.0 + i * 11.4, 60 + p.sway(4, i * 1.0), 13, 6, _c(0xE6FBFA), edge: _c(0x35A7A8));
    }
  }
  p.around(32, 38, () {
    p.blob([0, 50, 12, 54, 32, 55, 52, 54, 65, 47, 56, 58, 32, 61, 8, 58], wax);
    p.line(8, 56, 57, 55.4, _c(0xFFF3D6), 1.8);
    p.around(36, 40, () {
      // De perfil, com o corpo arqueado e o bico comprido.
      p.blob([49, 46, 57, 40, 58, 33, 63, 37, 61, 44, 66, 50, 58, 51, 50, 52], blue);
      p.poly([36, 17, 47, 9, 46, 24], deep);
      p.blob([15, 32, 17, 20, 28, 14, 42, 18, 52, 32, 55, 47, 44, 52, 28, 50, 18, 42], blue);
      p.blob([19, 40, 30, 39, 42, 43, 51, 48, 42, 51, 28, 49.6], pale, edge: null);
      p.blob([20, 28, 6, 29, 1, 32, 4, 36.4, 20, 37], blue);
      p.curve([3, 33.4, 12, 33.6, 21, 36.4], _ink, 1.4);
      p.eye(23.6, 28.4, 3);
      p.oval(26, 34.6, 5, 3.2, _c(0xF7A0B0), edge: null);
      p.around(33, 41, () => p.blob([30, 38, 37, 39, 38, 50, 31, 47], deep), angle: p.sway(2.4) * .15 + p.hold * .8);
    }, angle: p.sway(1.8) * .04);
  }, dy: -hop * 12, angle: spin * _tau, sx: 1 - p.hold * .12, sy: 1 - p.hold * .12);
}

// ----------------------------------------------------------- Céu e clima

void _petHurricane(PetPen p) {
  final fur = _c(0x5C4A48), snout = _c(0xD9B09A), horn = _c(0xF7EBCF), wind = _c(0xBFD6CC);
  final k = p.hold;
  final spin = p.playing ? math.cos(p.a * _tau * 3) : 1.0;
  for (var i = 0; i < 5; i++) {
    final w = 24.0 + i * 8;
    p.canvas.drawArc(Rect.fromCenter(center: Offset(32, 58 - i * 11), width: w, height: 8), p.a * _tau * 5 + i, math.pi * 1.3, false, p.stroke(wind.withValues(alpha: k), 2));
  }
  p.around(32, 40, () {
    p.rope([44, 50, 55, 50, 56, 38 + p.sway(3) * 3], fur, 3);
    p.oval(56, 36 + p.sway(3) * 3, 6, 8, _ink);
    p.torso(fur, snout, w: 32);
    p.head(() {
      p.both((s) {
        p.blob([32 + s * 9, 16, 32 + s * 17, 14, 32 + s * 21, 6, 32 + s * 19, 1, 32 + s * 26, 7, 32 + s * 23, 18, 32 + s * 11, 21], horn);
        p.oval(32 + s * 17, 22, 9, 5.4, fur, angle: s * .3);
      });
      p.blob([18, 24, 20, 12, 32, 9, 44, 12, 46, 24, 42, 34, 32, 37, 22, 34], fur);
      p.blob([26, 12, 30, 7, 32, 11, 35, 7, 39, 12, 33, 18], _c(0x3E2E2E));
      p.oval(32, 31, 21, 13, snout);
      p.both((s) => p.oval(32 + s * 4.8, 29.6, 3, 3.4, _ink, edge: null));
      p.curve([29, 33, 28.6, 37, 32, 38.4, 35.4, 37, 35, 33], _c(0xE8B84A), 2);
      p.eyes(24.4, 39.6, 21, 2.7);
    });
  }, sx: spin.abs() < .12 ? .12 : spin, dy: -k * 6);
  for (var i = 0; i < 4 && p.playing; i++) {
    final v = p.a * _tau * 3 + i * 1.6;
    p.leaf(32 + math.cos(v) * 28, 22 + i * 9 + math.sin(v) * 4, .6, _c(0x9DB84E, k), angle: v * 2);
  }
}

void _petDawn(PetPen p) {
  final brown = _c(0x8A6242), yellow = _c(0xFFCF3C), dark = _c(0x3A2A2E);
  final sing = p.beat(4).abs();
  // Sol subindo atrás.
  final sun = p.toss(const Offset(32, 60), const Offset(32, 10));
  if (p.playing) {
    for (var i = 0; i < 12; i++) {
      final v = i * _tau / 12 + p.a;
      p.line(sun.dx + math.cos(v) * 24, sun.dy + math.sin(v) * 24, sun.dx + math.cos(v) * 29, sun.dy + math.sin(v) * 29, _c(0xFFB84A, p.hold), 2);
    }
    p.oval(sun.dx, sun.dy, 42, 42, _c(0xFFD98A, p.hold * .8), edge: null);
  }
  p.both((s) => p.line(32 + s * 5, 52, 32 + s * 5, 59, dark, 2.2));
  p.box(4, 58, 56, 4, 2, _c(0x9A6B44));
  p.poly([42, 46, 58, 56, 40, 55], brown);
  p.blob([19, 48, 18, 36, 26, 29, 38, 29, 46, 36, 45, 48, 32, 56], yellow);
  p.both((s) => p.around(32 + s * 13, 36, () => p.blob([32 + s * 10, 32, 32 + s * 17, 38, 32 + s * 16, 50, 32 + s * 10, 46], brown), angle: -s * (p.sway(2) * .05 + sing * .5)));
  p.head(() {
    p.oval(32, 21, 26, 23, _white);
    p.blob([19, 19, 23, 10, 32, 7.6, 41, 10, 45, 19, 38, 14.6, 32, 14, 26, 14.6], dark, edge: null);
    p.oval(32, 9.6, 8, 3.4, yellow, edge: null);
    p.blob([18.6, 24, 21, 18.6, 32, 21, 43, 18.6, 45.4, 24, 32, 27], dark, edge: null);
    p.eyes(25.6, 38.4, 22.4, 2.8, _white);
    p.both((s) => p.oval(32 + s * 6.4, 22.4, 2.6, 3.2, p.blinking ? dark : _c(0x1C1418), edge: null));
    p.poly([27.6, 25, 36.4, 25, 32, 29.4 - sing], dark);
    if (sing > .05) p.poly([28.6, 27.6, 35.4, 27.6, 32, 30 + sing * 4], _c(0xF28A7A));
  }, dy: -sing * 1.6);
  for (var i = 0; i < 3 && p.playing; i++) {
    final k = (p.a * 2 + i / 3) % 1, x = 46 + k * 13, y = 22 - k * 20 + i * 2;
    p.oval(x, y, 4, 3, _c(0xB2405A, (1 - k) * p.hold), edge: null);
    p.line(x + 1.8, y, x + 1.8, y - 8, _c(0xB2405A, (1 - k) * p.hold), 1.4);
  }
}

void _petKites(PetPen p) {
  final gray = _c(0xC9D2DE), yellow = _c(0xFFE27A), cheek = _c(0xF58A4A);
  p.both((s) => p.oval(32 + s * 5, 58, 7, 4, _c(0xF2A8A0)));
  p.poly([26, 50, 20, 62, 32, 56], gray);
  p.blob([19, 48, 18, 36, 26, 30, 38, 30, 46, 36, 45, 49, 32, 57], gray);
  p.oval(32, 48, 15, 14, _c(0xEEF2F7), edge: null);
  p.around(20, 38, () => p.blob([21, 33, 15, 40, 16, 51, 23, 46], _c(0xF7F9FC)), angle: p.sway(2) * .06);
  p.head(() {
    // Topete de penas.
    for (var i = 0; i < 4; i++) {
      p.around(32, 12, () => p.blob([30, 13, 30, 3, 33, -4 + i * 2.0, 35, 3, 34, 13], yellow), angle: -.5 + i * .3 + p.hold * .15 + p.sway(3, i * 1.0) * .04);
    }
    p.oval(32, 22, 27, 24, yellow);
    p.eyes(25.6, 38.4, 21, 2.8);
    p.both((s) => p.oval(32 + s * 9, 26.6, 6.6, 6, cheek, edge: null));
    p.blob([28.4, 24, 32, 21.6, 35.6, 24, 34, 29, 32, 30.6, 30, 29], _c(0x8C94A4));
  }, angle: p.hold * -.12);
  // Pipa e linha.
  final o = p.toss(const Offset(54, 34), Offset(50 + math.sin(p.a * _tau * 2) * 7, 4 + math.sin(p.a * _tau * 3) * 3));
  final h = Offset(45, 42 - p.hold * 8);
  p.around(44, 38, () => p.blob([42, 34, 48, 36, 50, 44, 43, 46], _c(0xF7F9FC)), angle: -p.hold * .9);
  p.curve([h.dx, h.dy, (h.dx + o.dx) / 2 + 3, (h.dy + o.dy) / 2 + 4, o.dx, o.dy], _ink, .9);
  p.around(o.dx, o.dy, () {
    for (var i = 0; i < 4; i++) {
      p.oval(o.dx + p.sway(5, i * 1.0) * 2, o.dy + 11 + i * 4, 4, 2.6, i.isEven ? _c(0xF25F4C) : yellow);
    }
    p.poly([o.dx, o.dy - 9, o.dx + 8, o.dy, o.dx, o.dy + 9, o.dx - 8, o.dy], _c(0xF25F4C));
    p.poly([o.dx, o.dy - 9, o.dx + 8, o.dy, o.dx, o.dy], _c(0xFFD23F), edge: null);
    p.poly([o.dx, o.dy + 9, o.dx - 8, o.dy, o.dx, o.dy], _c(0xFFD23F), edge: null);
  }, angle: .25 + p.beat(2) * .3);
}

// ------------------------------------------------------ Espaço e ciência

void _petMars(PetPen p) {
  final red = _c(0xD9583C), light = _c(0xF28A5C), dark = _c(0x8A2E22), water = _c(0x7FD0E0);
  final dig = p.beat(4);
  // Rabo arqueado que fura o chão.
  final down = p.hold;
  Offset at(double x1, double y1, double x2, double y2) => Offset(x1 + (x2 - x1) * down, y1 + (y2 - y1) * down + dig * down * 2);
  final chain = [at(45, 50, 45, 48), at(55, 46, 53, 40), at(60, 35, 60, 35), at(60, 22, 65, 40), at(54, 10, 65, 49)];
  p.rope([for (final o in [...chain, at(43, 3, 61, 56)]) ...[o.dx, o.dy]], dark, 5);
  for (final (i, o) in chain.indexed) {
    p.oval(o.dx, o.dy, 13 - i * .8, 13 - i * .8, i.isEven ? red : light);
  }
  final tip = at(43, 3, 61, 56);
  p.around(tip.dx, tip.dy, () {
    p.poly([tip.dx - 4, tip.dy - 1, tip.dx + 3, tip.dy + 4, tip.dx - 9, tip.dy + 9], dark);
    p.oval(tip.dx, tip.dy, 11, 10, light);
  }, angle: -down * .9);
  p.both((s) {
    for (var i = 0; i < 3; i++) {
      p.rope([32 + s * 11, 47.0 + i * 3, 32 + s * (20 + i * 1.0), 44.0 + i * 5, 32 + s * (22 - i * 2.0), 58], dark, 2.4);
    }
  });
  p.oval(32, 48, 30, 19, red);
  p.both((s) {
    p.rope([32 + s * 13, 42, 32 + s * 24, 40, 32 + s * 23, 30], red, 4);
    p.around(32 + s * 23, 27, () {
      p.blob([32 + s * 19, 30, 32 + s * 16, 22, 32 + s * 20, 15, 32 + s * 23, 23, 32 + s * 28, 16, 32 + s * 29, 25, 32 + s * 25, 31], light);
    }, angle: s * p.sway(2.4, s) * .14);
  });
  p.head(() {
    p.oval(32, 36, 27, 21, light);
    p.eyes(26, 38, 34, 3.1);
    p.both((s) => p.line(32 + s * 9, 28.6, 32 + s * 4, 30, dark, 1.6));
    p.mouth(32, 39, 6);
    p.cheeks(22.4, 41.6, 39, dark);
    // Capacete de vidro.
    p.oval(32, 35, 33, 28, _white.withValues(alpha: .18), edge: _c(0xCFE9F2));
    p.canvas.drawArc(const Rect.fromLTWH(19, 24, 26, 22), 3.5, .7, false, p.stroke(_white.withValues(alpha: .9), 2));
  });
  if (p.playing && p.a > .3) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 4 + i / 6) % 1;
      p.oval(57 + (i - 2.5) * k * 3.4, 56 - math.sin(k * math.pi) * 22, 3, 4, water.withValues(alpha: p.hold), edge: null);
    }
  }
}

void _petSaturn(PetPen p) {
  final bell = _c(0xC9A8F7), pale = _c(0xF0E3FF), ring = _c(0xF2C98A);
  final pulse = p.sway(2.4) * 1.2, hoop = p.hold;
  for (var i = 0; i < 5; i++) {
    final x = 22 + i * 5.0, w = p.sway(2.4, i * .9) * 3;
    p.rope([x, 32, x + w, 42, x - w, 50, x + w, 58 - (i - 2).abs() * 2], i.isEven ? pale : _c(0xFFB3D9), 2.4);
  }
  p.around(32, 30, () {
    p.blob([12 - pulse, 33, 13, 17, 22, 6, 32, 3, 42, 6, 51, 17, 52 + pulse, 33, 44, 37, 38, 33, 32, 37, 26, 33, 20, 37], bell);
    p.blob([18, 16, 24, 8, 31, 7, 26, 13, 21, 21], pale, edge: null);
    for (final (x, y, r) in [(41.0, 12.0, 3.0), (45.0, 19.0, 2.0), (36.0, 8.0, 2.0)]) {
      p.oval(x, y, r, r, pale, edge: null);
    }
    p.eyes(25.4, 38.6, 23, 3);
    p.mouth(32, 27.4, 5.4);
    p.cheeks(20.6, 43.4, 28, _c(0xFF8FC0));
  }, angle: math.sin(p.a * _tau * 3) * .1 * hoop);
  // Bambolê de anel: metade na frente, meio inclinado.
  final v = math.sin(p.a * _tau * 3) * .3 * hoop - .12, y = 38 - hoop * 3 + math.sin(p.a * _tau * 3) * 2 * hoop;
  p.around(32, y, () {
    final r = Rect.fromCenter(center: Offset(32, y), width: 58, height: 15);
    p.canvas.drawArc(r, -.35, math.pi + .7, false, p.stroke(_ink, 5.6));
    p.canvas.drawArc(r, -.35, math.pi + .7, false, p.stroke(ring, 3.6));
    p.canvas.drawArc(r, .2, math.pi - .4, false, p.stroke(_c(0xFFF0CC), 1.2));
    for (var i = 0; i < 3 && p.playing; i++) {
      final a = (p.a * 3 + i / 3) % 1 * math.pi;
      p.star(32 + math.cos(a) * 29, y + math.sin(a) * 7.5, 2.8, _white, points: 4);
    }
  }, angle: v);
}

void _petBlackHole(PetPen p) {
  final black = _c(0x3A3350), sheen = _c(0x6A5CA0), beak = _c(0x8A8296), fire = _c(0xFFB057);
  // Encolhe num buraco à esquerda e sai em outro, à direita.
  final double k = p.playing ? (p.a < .5 ? 1 - math.min(1.0, p.a * 3) : math.min(1.0, (p.a - .55).clamp(0.0, 1.0) * 3)) : 1.0;
  final x = p.playing ? (p.a < .5 ? -1.0 : 1.0) : 0.0;
  if (p.playing) {
    final hx = 32 + x * 17 * math.sin(math.min(1, (1 - k) * 2 + .3) * 1.57), r = p.hold * 15;
    for (var i = 0; i < 3; i++) {
      p.canvas.drawArc(Rect.fromCenter(center: Offset(hx, 34), width: r * 2 + i * 5, height: r * 2.4 + i * 5), p.a * 14 + i, 4.4, false, p.stroke([_c(0xFFF1C4), fire, _c(0xFF6B4A)][i].withValues(alpha: p.hold), 2));
    }
    p.oval(hx, 34, r * 2, r * 2.4, _c(0x050308), edge: null);
  }
  if (k <= .03) return;
  p.around(32, 36, () {
    p.both((s) {
      p.line(32 + s * 5, 52, 32 + s * 5, 59, _ink, 2.4);
      p.line(32 + s * 5 - 3, 59.4, 32 + s * 5 + 3, 59.4, _ink, 2.2);
    });
    p.poly([42, 42, 60, 54, 40, 54], black);
    p.blob([18, 48, 17, 36, 26, 29, 38, 29, 47, 36, 46, 48, 32, 56], black);
    p.both((s) => p.around(32 + s * 13, 36, () {
          p.blob([32 + s * 10, 31, 32 + s * 17, 37, 32 + s * 17, 51, 32 + s * 9, 46], sheen);
          p.line(32 + s * 14, 40, 32 + s * 15.4, 48, black, 1.2);
        }, angle: -s * p.hold * .8));
    p.head(() {
      p.blob([25, 11, 23, 4, 30, 8, 32, 2, 35, 8, 41, 5, 39, 12], black);
      p.oval(32, 21, 26, 24, black);
      p.both((s) => p.oval(32 + s * 6, 20.6, 9, 9.6, sheen, edge: null));
      p.eyes(26, 38, 20.6, 3, fire);
      p.both((s) => p.oval(32 + s * 6, 20.8, 2.4, 3.4, p.blinking ? sheen : _ink, edge: null));
      p.blob([27, 25, 32, 22.6, 37, 25, 34, 30, 32, 35, 30, 30], beak);
      p.star(43, 14, 2.6, fire, points: 4, angle: p.time);
    });
  }, dx: x * (1 - k) * 17, sx: k, sy: k, angle: (1 - k) * 4 * x);
}

void _petConstellations(PetPen p) {
  final fur = _c(0xD9A878), cream = _c(0xFFF2DC), dark = _c(0x5B3E36), star = _c(0xFFF0A8);
  p.rope([44, 54, 52, 54, 53, 48], fur, 5);
  p.torso(fur, cream, w: 24);
  for (final (x, y) in [(23.0, 44.0), (41.0, 45.0), (23.6, 50.0), (41.4, 51.0)]) {
    p.oval(x, y, 2.4, 2.4, dark, edge: null);
  }
  p.head(() {
    p.both((s) {
      p.poly([32 + s * 5, 14, 32 + s * 14, 3, 32 + s * 17, 19], fur);
      p.poly([32 + s * 9, 13, 32 + s * 13.4, 7, 32 + s * 15, 16], _c(0xF2B8A0), edge: null);
      // Tufos na ponta da orelha.
      p.line(32 + s * 14, 3.4, 32 + s * 17, -3 + p.sway(2, s), _ink, 2.2);
      p.poly([32 + s * 13, 26, 32 + s * 22, 33, 32 + s * 17, 34, 32 + s * 18, 39, 32 + s * 9, 36], cream);
    });
    p.oval(32, 25, 28, 24, fur);
    p.blob([23, 32, 26, 27, 32, 26, 38, 27, 41, 32, 32, 38], cream, edge: null);
    p.both((s) => p.line(32 + s * 3, 14.4, 32 + s * 4, 18.4, dark, 1.6));
    p.eyes(25, 39, 23.6, 3.1, _c(0x3F5F8C));
    p.nose(32, 28.4, 5, dark);
    p.mouth(32, 31, 5);
  }, angle: p.sway(1.8) * .03);
  // A pata liga as estrelas, uma de cada vez.
  const dots = [Offset(6, 40), Offset(8, 20), Offset(22, -4), Offset(44, -6), Offset(58, 14), Offset(58, 36)];
  if (p.playing) {
    final done = p.a * 7;
    for (var i = 0; i < dots.length; i++) {
      if (i > 0 && done > i) {
        final to = Offset.lerp(dots[i - 1], dots[i], (done - i).clamp(0, 1).toDouble())!;
        p.line(dots[i - 1].dx, dots[i - 1].dy, to.dx, to.dy, _c(0x8FB3F2, p.hold), 1.6);
      }
      if (done > i) p.star(dots[i].dx, dots[i].dy, 3.6, star.withValues(alpha: p.hold), points: 4, angle: p.time, edge: _c(0x8A6A2C, p.hold));
    }
  }
  p.arm(22, 44, .3 + p.hold * (p.a < .5 ? 2 : .6), fur, 11);
  p.arm(42, 44, .3 + p.hold * (p.a < .5 ? .6 : 2), fur, 11);
}

void _petMicroscope(PetPen p) {
  // Um vira dois, dão tchau e se juntam de novo.
  void bear(double x, double k) => p.around(32, 40, () {
        final skin = _c(0x9CCFA4), dark = _c(0x5F9E72), pale = _c(0xDDF2D8);
        for (var i = 0; i < 4; i++) {
          p.both((s) {
            final y = 32.0 + i * 7;
            p.oval(32 + s * (15 - (i - 1).abs() * .6), y, 9, 6.4, dark, angle: s * (.3 + p.sway(3, i + s) * .16));
            for (var c = -1; c <= 1; c++) {
              p.line(32 + s * 19, y + c * 1.6 + 1, 32 + s * 21.4, y + c * 2 + 1.6, _ink, 1);
            }
          });
        }
        p.blob([18, 58, 16, 40, 20, 26, 32, 21, 44, 26, 48, 40, 46, 58, 32, 61], skin);
        for (var i = 0; i < 3; i++) {
          p.curve([19, 39.0 + i * 7, 32, 42.0 + i * 7, 45, 39.0 + i * 7], dark, 1.2);
        }
        p.head(() {
          p.blob([18, 26, 20, 14, 32, 9, 44, 14, 46, 26, 40, 35, 32, 37, 24, 35], skin);
          p.oval(32, 29.6, 14, 11, pale);
          p.ring(32, 30, 3.4, _ink, 1.6);
          p.oval(32, 30, 3, 3, _c(0xE8788C), edge: null);
          p.eyes(23.6, 40.4, 22, 2.7);
          p.cheeks(20.8, 43.2, 27, _c(0xF2A0B4));
        });
      }, dx: x, sx: k, sy: k, dy: (1 - k) * 18);

  final k = p.hold;
  if (k < .03) {
    bear(0, 1);
  } else {
    bear(-15 * k, 1 - k * .34);
    bear(15 * k, 1 - k * .34);
    if (k > .9) p.star(32, 26, 4 + p.sway(8), _c(0xD96BA0), points: 4);
  }
}

// ----------------------------------------------------------- Pelo mundo

void _petEgypt(PetPen p) {
  final green = _c(0x4F9E7E), pale = _c(0xF5E3AE), gold = _c(0xF2B93C), blue = _c(0x2F7FB0);
  final w = p.beat(3) * 6 + p.sway(1.8) * 1.4;
  // Cesto e o corpo que sai dele.
  p.rope([32, 58, 32 - w * .6, 48, 32 + w * .4, 38], green, 11);
  p.curve([32, 56, 32 - w * .6, 48, 32 + w * .4, 40], pale, 5);
  p.around(32 + w * .5, 26, () {
    p.blob([32, 40, 20, 38, 12, 26, 16, 13, 26, 8, 38, 8, 48, 13, 52, 26, 44, 38], green);
    p.blob([32, 38, 23, 35, 18, 25, 22, 16, 32, 13, 42, 16, 46, 25, 41, 35], gold, edge: null);
    for (var i = 0; i < 4; i++) {
      p.both((s) => p.line(32 + s * 11, 17.0 + i * 5, 32 + s * (17 - i * .6), 16.0 + i * 5, blue, 2));
    }
    p.oval(32, 22, 21, 22, green);
    p.oval(32, 29, 11, 8, pale, edge: null);
    p.eyes(27, 37, 20.6, 2.8);
    p.both((s) => p.line(32 + s * 8.4, 21.4, 32 + s * 11.4, 22.6, _ink, 1.4));
    p.mouth(32, 27.4, 5);
    final lick = p.playing ? p.beat(5).abs() : math.max(0.0, p.sway(1.1) - .9) * 8;
    if (lick > .1) {
      p.line(32, 29.6, 32, 30 + lick * 4, _c(0xE8485A), 1.4);
      p.line(32, 30 + lick * 4, 30.6, 32 + lick * 4, _c(0xE8485A), 1.2);
      p.line(32, 30 + lick * 4, 33.4, 32 + lick * 4, _c(0xE8485A), 1.2);
    }
    p.box(23, 9.4, 18, 4, 1.6, gold);
    p.oval(32, 9.6, 5, 6, blue);
  }, dx: w * .5, angle: w * .03);
  p.blob([15, 48, 32, 46, 49, 48, 47, 59, 32, 61.4, 17, 59], _c(0xC98F4E));
  for (var i = 0; i < 4; i++) {
    p.line(19.0 + i * 7, 50, 22.0 + i * 7, 58, _c(0x8A5A28), 1.2);
    p.line(24.0 + i * 7, 50, 20.0 + i * 7, 58, _c(0x8A5A28), 1.2);
  }
  // Flauta tocando sozinha.
  if (p.playing) {
    p.around(8, 34, () {
      p.line(3, 24, 13, 42, _ink, 4.4);
      p.line(3, 24, 13, 42, _c(0xE0B070), 2.8);
      for (var i = 0; i < 3; i++) {
        p.oval(6.4 + i * 2, 30.0 + i * 3.6, 1.5, 1.5, _ink, edge: null);
      }
    }, sx: p.hold, sy: p.hold, angle: p.beat(3) * .15);
    for (var i = 0; i < 2; i++) {
      final k = (p.a * 3 + i * .5) % 1;
      p.oval(6 + k * 8, 20 - k * 16, 3.6, 2.8, _c(0x8A5200, (1 - k) * p.hold), edge: null);
      p.line(7.6 + k * 8, 20 - k * 16, 7.6 + k * 8, 13 - k * 16, _c(0x8A5200, (1 - k) * p.hold), 1.3);
    }
  }
}

void _petVenice(PetPen p) {
  final fur = _c(0x9A9CB4), pale = _c(0xE8E8F2), red = _c(0xC23B3B), hat = _c(0xF7E2A8);
  final row = p.beat(2);
  p.around(32, 56, () {
    // Remo.
    p.around(46, 42, () {
      p.line(53, 14, 40, 62, _ink, 3.6);
      p.line(53, 14, 40, 62, _c(0xC98A4C), 2.2);
      p.blob([40, 56, 43, 57, 41, 67, 36, 66], _c(0xC98A4C));
    }, angle: row * .4);
    p.blob([24, 52, 22, 40, 27, 33, 37, 33, 42, 40, 40, 52], _white);
    for (var i = 0; i < 4; i++) {
      p.line(23.6, 38.0 + i * 4, 40.4, 38.0 + i * 4, red, 1.8);
    }
    p.arm(40, 38, 1.2 + row * .4, fur, 11);
    p.arm(24, 38, .5 - row * .3, fur, 10);
    p.head(() {
      p.both((s) => p.blob([32 + s * 8, 14, 32 + s * 16, 13, 32 + s * 17, 22, 32 + s * 12, 23], _c(0x7C7E9A)));
      p.blob([21, 18, 24, 10, 34, 9, 42, 15, 43, 24, 36, 29, 24, 33, 13, 33, 11, 28, 18, 25], fur);
      p.blob([12, 32, 13, 28, 22, 27, 30, 29, 24, 33], pale, edge: null);
      p.nose(12, 28.4, 5);
      p.eye(26, 19.4, 2.8);
      p.eye(36.6, 19.4, 2.6);
      p.curve([14, 32, 20, 32.6, 26, 30], _ink, 1.2);
      // Chapéu de palha com fita.
      p.oval(33, 10.6, 34, 6, hat);
      p.box(24, 3, 18, 7.6, 2, hat);
      p.box(24, 7, 18, 3, 0, red);
      p.rope([42, 9, 48, 12, 47 + p.sway(3), 19], red, 1.8);
    });
    // Gôndola.
    p.blob([-3, 44, 2, 50, 14, 53, 48, 53, 60, 48, 66, 38, 64, 52, 52, 60, 12, 60, 0, 55], _c(0x2A2030));
    p.curve([4, 53, 30, 56, 60, 50], _c(0xE0B04C), 1.4);
    p.line(65.4, 39, 63, 36, _c(0xE0B04C), 2);
  }, angle: p.sway(1.6) * .03 + row * .05, dx: row * 3);
  for (var i = 0; i < 6; i++) {
    p.oval(2.0 + i * 12, 61.4 + p.sway(2, i * 1.0) * .8, 13, 4, _c(0x5FB8BC), edge: null);
  }
}

void _petGreece(PetPen p) {
  final fur = _c(0xA89A94), pale = _c(0xF7F0EA), mane = _c(0x5F524E), wood = _c(0xD9A05F);
  final kick = p.playing && p.a > .55 ? math.sin((p.a - .55) / .45 * math.pi) : 0.0;
  p.around(20, 56, () {
    p.rope([50, 38, 58, 42, 57, 50 + p.sway(3) * 2], fur, 2.4);
    p.oval(57, 51 + p.sway(3) * 2, 5, 7, mane);
    p.around(46, 46, () {
      p.box(42, 44, 6, 15, 2.4, fur);
      p.box(42, 55, 6, 4.6, 1, mane);
    }, angle: -kick * 1.3);
    p.box(23, 44, 6, 15, 2.4, fur);
    p.box(23, 55, 6, 4.6, 1, mane);
    p.box(31, 45, 6, 14, 2.4, fur);
    p.box(31, 55, 6, 4.6, 1, mane);
    p.blob([18, 42, 24, 33, 42, 32, 53, 38, 52, 49, 38, 52, 22, 51], fur);
    p.oval(35, 49, 20, 6, pale, edge: null);
    // Cesto de flores.
    p.box(35, 34, 15, 11, 2, wood);
    p.line(36, 38, 49, 38, _c(0x9A6A34), 1);
    for (var i = 0; i < 5; i++) {
      final up = p.playing ? math.sin((p.a * 2 + i * .13) % 1 * math.pi) * p.hold * 13 : 0.0;
      p.star(36.6 + i * 3, 31.6 - (i % 2) * 2.4 - up, 3.8, [_c(0xE0559A), _white, _c(0xF7C93C), _c(0xE0559A), _c(0x5F8FE0)][i], angle: up * .3, edge: _ink);
    }
    p.head(() {
      p.both((s) {
        p.oval(19 + s * 6, 7, 6.6, 18, fur, angle: s * .3 + p.sway(1.7, s) * .06);
        p.oval(19 + s * 6, 7.6, 3, 12, _c(0xF2B8B0), edge: null, angle: s * .3 + p.sway(1.7, s) * .06);
      });
      p.blob([10, 22, 13, 14, 22, 13, 29, 19, 30, 32, 24, 42, 14, 40, 8, 32], fur);
      p.blob([14, 15, 17, 8, 22, 13, 25, 20, 19, 19], mane);
      p.oval(16, 34, 19, 14, pale);
      p.both((s) => p.oval(16 + s * 4, 32, 2.4, 3, _ink, edge: null));
      p.eyes(13.4, 24.4, 23.4, 2.7);
      p.mouth(16, 36.6, 7);
      p.oval(26, 28, 4, 3, _c(0xF2A0A0, .7), edge: null);
    }, angle: kick * .2);
  }, angle: kick * .3);
}

void _petRio(PetPen p) {
  final gold = _c(0xF7A23C), deep = _c(0xDB7424), face = _c(0x8A5646), coco = _c(0x5FA04A);
  p.rope([42, 54, 58, 56, 60, 40, 50, 34 + p.sway(2) * 3], deep, 4.4);
  p.torso(gold, _c(0xFFCF86), w: 23);
  p.head(() {
    // Juba comprida: uma mancha só, com pontas para baixo.
    for (final (k, c) in [(1.0, deep), (.86, gold)]) {
      p.blob([
        for (final (x, y) in [(0.0, -22.0), (7.0, -20.0), (9.0, -23.0), (15.0, -15.0), (19.0, -15.0), (19.0, -5.0), (23.0, -1.0), (20.0, 7.0), (22.0, 14.0), (15.0, 14.0), (13.0, 20.0), (6.0, 15.0), (0.0, 20.0)]) ...[32 + x * k, 25 + y * k + p.sway(2, x) * .4],
        for (final (x, y) in [(-6.0, 15.0), (-13.0, 20.0), (-15.0, 14.0), (-22.0, 14.0), (-20.0, 7.0), (-23.0, -1.0), (-19.0, -5.0), (-19.0, -15.0), (-15.0, -15.0), (-9.0, -23.0), (-7.0, -20.0)]) ...[32 + x * k, 25 + y * k + p.sway(2, x) * .4],
      ], c, edge: k == 1 ? _ink : null);
    }
    for (final (x1, y1, x2, y2) in [(21.0, 17.0, 16.0, 13.0), (18.0, 25.0, 12.0, 25.0), (20.0, 33.0, 15.0, 37.0), (26.0, 11.0, 24.0, 6.0)]) {
      p.line(x1, y1, x2, y2, deep, 1.6);
      p.line(64 - x1, y1, 64 - x2, y2, deep, 1.6);
    }
    p.blob([22, 24, 24, 17, 32, 16, 40, 17, 42, 24, 39, 33, 32, 36, 25, 33], face);
    p.eyes(27, 37, 23.6, 3.2);
    p.both((s) => p.oval(32 + s * 1.6, 28, 1.6, 1.8, _ink, edge: null));
    p.mouth(32, 31, 5);
  }, angle: p.beat(1) * .06);
  // Coco verde com canudo.
  final up = p.hold;
  p.around(32, 50, () {
    p.blob([22, 48, 26, 42, 38, 42, 42, 48, 40, 57, 32, 60, 24, 57], coco);
    p.oval(32, 43.6, 12, 4.4, _white);
    p.line(33, 43, 37, 33, _ink, 3.4);
    p.line(33, 43, 37, 33, _c(0xF25F4C), 2);
    p.around(41, 40, () {
      p.canvas.drawArc(const Rect.fromLTWH(37, 35, 11, 9), math.pi, math.pi, true, p.fill(_c(0xFFD23F)));
      p.line(42.5, 39.6, 40, 44, _c(0x8A5A2C), 1);
    }, angle: .3);
  }, dy: -up * 5);
  p.both((s) => p.oval(32 + s * 10.4, 51 - up * 5, 6.4, 5.4, deep));
  for (var i = 0; i < 3 && p.playing; i++) {
    final k = (p.a * 3 + i / 3) % 1;
    p.oval(46 + k * 8, 36 - k * 16, 3, 4, _c(0xBFF0FF, (1 - k) * up), edge: _c(0x5FB8D8, (1 - k) * up));
  }
}

void _petSertao(PetPen p) {
  final skin = _c(0x9DB05A), pale = _c(0xF2E3AC), dark = _c(0x5F6E2E), leather = _c(0xA85F2E), red = _c(0xD93A34);
  final pull = p.playing ? math.sin(p.a * _tau * 3) * p.hold : p.sway(1.6) * .12;
  p.rope([42, 52, 56, 58, 63, 48, 58, 40 + p.sway(2) * 2], skin, 4.4);
  p.torso(skin, pale, w: 22);
  p.head(() {
    p.blob([18, 24, 21, 15, 32, 12, 43, 15, 46, 24, 40, 33, 32, 36, 24, 33], skin);
    p.oval(32, 30.6, 22, 9, pale, edge: null);
    p.both((s) {
      p.oval(32 + s * 9, 19, 11, 11, skin);
      p.oval(32 + s * 9, 19, 7.6, 7.6, _white, edge: null);
      p.oval(32 + s * 2.4, 25, 1.4, 1.4, _ink, edge: null);
    });
    p.eyes(23.6, 40.4, 19.4, 2.7);
    p.mouth(32, 29, 9);
    for (final (x, y) in [(28.0, 15.6), (32.0, 18.0), (36.0, 15.6)]) {
      p.oval(x, y, 2, 2, dark, edge: null);
    }
    // Chapéu de couro em meia-lua, com estrelas.
    p.blob([12, 13, 16, 3, 26, -3, 38, -3, 48, 3, 52, 13, 42, 11, 32, 9.6, 22, 11], leather);
    p.star(32, 3.6, 3.6, _c(0xF7D98C));
    p.both((s) => p.star(32 + s * 10, 5.4, 2.4, _c(0xF7D98C)));
  }, angle: pull * .09, dy: -pull.abs() * 1.4);
  // Sanfona abrindo e fechando.
  final open = 5 + (pull + 1) * 4;
  for (var i = 0; i < 6; i++) {
    final x = 32 + (i - 2.5) * open / 3, h = 13 + (i.isEven ? 0 : 2.4);
    p.box(x - open / 5, 45, open / 2.6, h.toDouble(), .8, i.isEven ? _c(0x3A2A34) : _c(0xF7E3C0));
  }
  p.both((s) {
    final x = 32 + s * (open + 4);
    p.box(x - 4, 43.6, 8, 16, 1.6, red);
    for (var i = 0; i < 4; i++) {
      s < 0 ? p.oval(x, 46.0 + i * 3.6, 2, 2, _white, edge: null) : p.box(x - 1, 45.0 + i * 3.6, 4, 2.4, .4, _white, edge: null);
    }
    p.oval(x + s * 4, 52, 6, 7, skin);
  });
}

void _petMorocco(PetPen p) {
  final fur = _c(0xD9A566), pale = _c(0xF7DFB4), dark = _c(0x8A5A34), rug = _c(0xA8322C), gold = _c(0xF2C46C);
  final fly = p.hold;
  p.around(32, 56, () {
    p.blob([18, 52, 19, 42, 26, 40, 30, 31, 38, 31, 41, 40, 50, 42, 50, 53, 34, 57], fur);
    // Manta na corcova.
    p.poly([29, 33, 39, 33, 44, 47, 25, 47], rug);
    p.line(26, 43, 43.4, 43, gold, 1.6);
    p.oval(34, 38, 5, 5, gold, edge: null);
    p.both((s) => p.oval(34 + s * 10, 56, 12, 5.4, fur));
    p.rope([20, 46, 12, 42, 14, 28], fur, 8);
    p.head(() {
      p.both((s) => p.oval(17 + s * 7, 11, 5, 7, fur, angle: s * .5));
      p.blob([8, 20, 10, 11, 18, 8, 26, 12, 28, 20, 26, 29, 17, 32, 8, 29], fur);
      p.blob([12, 11, 14, 4, 18, 8, 22, 4, 23, 11, 18, 13], dark);
      p.oval(16.6, 26, 19, 11, pale);
      p.both((s) => p.oval(16.6 + s * 3.6, 24, 2.4, 1.8, _ink, edge: null));
      p.both((s) {
        p.eye(17.6 + s * 5.6, 17.4, 2.8);
        p.line(17.6 + s * 8, 15, 17.6 + s * 10, 13.6, _ink, 1.2);
      });
      p.mouth(16.6, 27.4, 7);
      p.line(7.6, 22, 27, 22.4, rug, 1.8);
      p.oval(27, 25, 3, 4, gold);
    }, angle: p.sway(2) * .03);
    // Tapete ondulando.
    final f = p.sway(p.playing ? 9 : 2) * (1 + fly * 1.6);
    p.blob([0, 57 + f, 14, 55, 32, 57 - f, 50, 58, 64, 55 + f, 65, 61 + f, 50, 63, 32, 62 - f, 14, 60, 0, 62 + f], _c(0x1C7C7D));
    p.curve([4, 59.4 + f, 18, 57.6, 32, 59.4 - f, 48, 60.4, 61, 58 + f], gold, 1.4);
    p.both((s) {
      for (var i = 0; i < 3; i++) {
        p.line(32 + s * 32, 57.6 + i * 1.8 + f, 32 + s * 36, 57.4 + i * 2.2 + f, gold, 1);
      }
    });
  }, dy: -fly * 10, dx: math.sin(p.a * _tau) * 7 * fly, angle: math.cos(p.a * _tau) * .1 * fly);
  for (var i = 0; i < 5 && p.playing; i++) {
    final k = (p.a * 2 + i / 5) % 1;
    p.star(56 - i * 11 + math.sin(k * 6) * 3, 54 + k * 9, 2.4 * (1 - k), gold.withValues(alpha: fly), points: 4);
  }
}

void _petTokyo(PetPen p) {
  final fur = _c(0xE8A45C), cream = _c(0xFFF4E2), scarf = _c(0xE8485A);
  final slurp = p.hold;
  p.around(46, 46, () {
    p.canvas.drawCircle(const Offset(50, 42), 8, p.stroke(_ink, 8.6));
    p.canvas.drawCircle(const Offset(50, 42), 8, p.stroke(fur, 6));
    p.canvas.drawCircle(const Offset(50, 42), 6.6, p.stroke(cream, 2));
  }, angle: p.sway(5) * .14);
  p.torso(fur, cream, w: 26);
  p.head(() {
    p.both((s) {
      p.poly([32 + s * 5, 14, 32 + s * 13, 4, 32 + s * 16, 19], fur);
      p.poly([32 + s * 9, 13, 32 + s * 12.6, 7.6, 32 + s * 14, 16], _c(0xF7B8A0), edge: null);
    });
    p.oval(32, 25, 31, 25, fur);
    p.blob([18, 29, 23, 25, 29, 27, 32, 24, 35, 27, 41, 25, 46, 29, 41, 36, 32, 38, 23, 36], cream, edge: null);
    p.both((s) => p.oval(32 + s * 6, 17.4, 4.6, 3, cream, edge: null, angle: s * .2));
    if (slurp > .5) {
      p.both((s) => p.curve([32 + s * 9, 24, 32 + s * 6.6, 21.6, 32 + s * 4.2, 24], _ink, 1.7));
    } else {
      p.eyes(25.4, 38.6, 23.4, 2.8);
    }
    p.nose(32, 27.6, 5);
    p.mouth(32, 30, 5.4);
    p.cheeks(19.8, 44.2, 29, _c(0xF27F7A));
    // Faixa na testa.
    p.blob([18, 18, 24, 13.4, 32, 12, 40, 13.4, 46, 18, 40, 16.8, 32, 15.6, 24, 16.8], scarf);
    p.oval(32, 14, 3, 3, _white, edge: null);
  });
  if (slurp > .1) {
    for (var i = 0; i < 3; i++) {
      p.curve([30.0 + i * 2, 33, 29.0 + i * 3 + p.sway(9, i * 1.0), 40, 30.0 + i * 2, 48], _c(0xFFE08A, slurp), 1.8);
    }
  }
  // Tigela fumegante e hashis.
  p.oval(32, 49, 28, 8, _c(0xF7F0E4));
  p.oval(32, 48.8, 23, 5.4, _c(0xD98A3C), edge: null);
  p.oval(26, 48.4, 6, 4, _white);
  p.oval(26, 48.4, 2.8, 2.2, _c(0xFFB12E), edge: null);
  p.box(35, 44.6, 7, 4.4, .6, _c(0x2F5B40));
  p.blob([18, 50, 46, 50, 43, 58, 36, 61, 28, 61, 21, 58], _c(0x35406F));
  p.curve([20, 54, 26, 52.6, 32, 54, 38, 52.6, 44, 54], _white, 1.4);
  p.around(48, 46, () {
    p.line(50, 48, 36, 38, _ink, 2.8);
    p.line(50, 48, 36, 38, _c(0xE8485A), 1.6);
    p.line(51, 45.6, 36, 36, _c(0xE8485A), 1.6);
    p.oval(50, 48, 7, 6, fur);
  }, dy: p.beat(3) * 2);
  for (var i = 0; i < 3; i++) {
    final k = (p.time * .4 + i / 3) % 1;
    p.curve([26.0 + i * 6, 44 - k * 10, 28.0 + i * 6, 40 - k * 12, 26.0 + i * 6, 36 - k * 12], _white.withValues(alpha: (1 - k) * .7), 1.4);
  }
}

// ---------------------------------------------------------------- Lugares

void _petSubway(PetPen p) {
  final pink = _c(0xF2A08C), dark = _c(0xD97C6A), cap = _c(0x2F5FA0), tile = _c(0x5A6878);
  final up = p.playing ? math.sin(p.a * math.pi * 2.5).abs() : 1.0;
  // Boca do túnel.
  p.blob([4, 60, 5, 40, 16, 27, 32, 23, 48, 27, 59, 40, 60, 60], tile);
  p.blob([10, 60, 11, 43, 20, 32, 32, 29, 44, 32, 53, 43, 54, 60], _c(0x14181F));
  p.canvas.save();
  p.canvas.clipRect(const Rect.fromLTRB(-20, -30, 84, 59));
  p.around(32, 56, () {
    final w = p.sway(1.8) * 2;
    p.rope([32, 74, 32 - w, 58, 32 + w, 44, 32, 28], pink, 15);
    for (var i = 0; i < 6; i++) {
      p.curve([25, 38.0 + i * 5, 32, 40.0 + i * 5, 39, 38.0 + i * 5], dark, 1.5);
    }
    p.head(() {
      p.oval(32, 23, 24, 23, pink);
      p.eyes(27, 37, 22.6, 3);
      p.mouth(32, 27, 6);
      p.cheeks(23.4, 40.6, 27.4, _c(0xF26F6F));
      p.blob([20, 15, 23, 7, 32, 4.6, 41, 7, 44, 15, 32, 13], cap);
      p.blob([19, 15.4, 32, 12.6, 45, 15.4, 43, 18.6, 32, 16.6, 21, 18.6], _c(0x1C2C4A));
      p.oval(32, 9.6, 5, 5, _c(0xFFCB3D));
    }, angle: p.beat(3) * .12);
    // Plaquinha que ela abana.
    p.around(43, 42, () {
      p.line(41, 46, 52, 34, _ink, 2.6);
      p.oval(54, 29, 15, 15, _c(0xE5484D));
      p.box(48.4, 27, 11.2, 4, .6, _white, edge: null);
    }, angle: p.beat(4) * .4);
  }, dy: (1 - up) * 46);
  p.canvas.restore();
  p.box(2, 58.6, 60, 4, 1, _c(0xFFCB3D));
  for (var i = 0; i < 6; i++) {
    p.poly([5.0 + i * 10, 62, 9.0 + i * 10, 59.2, 12.0 + i * 10, 59.2, 8.0 + i * 10, 62], _ink, edge: null);
  }
}

void _petAirport(PetPen p) {
  final white = _c(0xFFFDF8), gray = _c(0xC8D0DC), beak = _c(0xF7B23C), pouch = _c(0xF7CF7A), bag = _c(0xE5684C);
  final k = p.hold;
  p.both((s) {
    p.line(32 + s * 5, 52, 32 + s * 5, 58, beak, 2.6);
    p.poly([32 + s * 5 - 5, 60, 32 + s * 5, 56.4, 32 + s * 5 + 5, 60], beak);
  });
  p.poly([45, 40, 61, 44, 45, 50], gray);
  p.blob([20, 48, 21, 36, 30, 30, 42, 32, 50, 42, 46, 53, 32, 56], white);
  p.around(42, 40, () => p.blob([34, 38, 45, 36, 53, 46, 44, 51, 36, 47], gray), angle: p.sway(2) * .06 - k * .3);
  p.rope([30, 38, 36, 28, 32, 18], white, 8);
  p.head(() {
    p.around(27, 20, () {
      // Bolsa do bico: abre, engole a mala e balança.
      p.blob([27, 22, 4, 24, 5, 28 + k * 4, 12, 34 + k * 9, 23, 33 + k * 7, 29, 26], pouch);
      if (p.a > .3 && p.playing) {
        p.box(9.4, 25 + k * 2, 13, 9, 1.6, bag.withValues(alpha: .55 * k), edge: _ink.withValues(alpha: .35 * k));
      }
    }, angle: p.beat(4) * .04);
    p.around(28, 18, () => p.blob([29, 17, 16, 19, 1, 22, 1, 25, 14, 25, 29, 24], beak), angle: p.playing && p.a < .35 ? math.sin(p.a / .35 * math.pi) * .5 : 0);
    p.oval(33, 15, 20, 18, white);
    p.eye(30, 13.6, 2.9);
    p.oval(35.6, 18, 4.4, 3, _c(0xF7A0A0, .8), edge: null);
    p.blob([38, 7, 44, 1, 45, 6, 49, 6, 42, 13], gray);
    // Quepe.
    p.blob([25, 8.6, 27, 1.4, 34, 0, 41, 3, 42, 9, 34, 7], _c(0x2B4C80));
    p.line(24.6, 8.8, 34, 7.4, _ink, 2);
    p.star(33, 4, 2.4, _c(0xF7C93C));
  }, dy: k * 1);
  final o = p.toss(const Offset(10, 54), const Offset(12, 27));
  if (!p.playing || p.a < .26 || p.a > .9) {
    p.box(o.dx - 7, o.dy - 5, 14, 11, 2, bag);
    p.box(o.dx - 3, o.dy - 8, 6, 3.6, 1.6, _c(0x8A3A2A));
    p.line(o.dx - 4, o.dy - 4, o.dx - 4, o.dy + 5, _white, 1.3);
    p.star(o.dx + 2, o.dy, 2.6, _c(0xFFD25C));
  }
}

void _petLaundry(PetPen p) {
  final fur = _c(0xB88A5C), pale = _c(0xF2D9B4), dark = _c(0x7A5638);
  final k = p.hold;
  // Máquina com porta redonda; na brincadeira ela entra e gira.
  void marmot() {
    p.torso(fur, pale, w: 25);
    p.arm(20, 43, .5 + p.sway(2) * .08, fur);
    p.arm(44, 43, .5 - p.sway(2) * .08, fur);
    p.head(() {
      p.both((s) => p.oval(32 + s * 12, 16, 7, 7, dark));
      p.blob([17, 28, 19, 15, 32, 11, 45, 15, 47, 28, 41, 37, 32, 39, 23, 37], fur);
      p.both((s) => p.oval(32 + s * 6, 32, 13, 10, pale, edge: null));
      p.nose(32, 27.6, 6, dark);
      p.eyes(24.4, 39.6, 23.4, 2.8);
      p.mouth(32, 31.4, 5);
      p.box(29.4, 33, 5.2, 4, .8, _white);
      p.line(32, 33, 32, 36.6, _ink, .8);
      p.blob([20, 17, 24, 10, 32, 8, 40, 10, 44, 17, 32, 14], _c(0xFF8FB1));
      p.oval(26, 12.4, 2.4, 2.4, _white, edge: null);
      p.oval(34, 11, 2.4, 2.4, _white, edge: null);
    });
  }

  if (k < .05) {
    marmot();
    p.box(3, 50, 16, 10, 2, _c(0x7FC0F0));
    p.blob([4, 51, 6, 45, 12, 43, 17, 46, 18, 51], _white);
    p.oval(10, 46.6, 5, 3, _c(0xFFD25C), edge: null);
    return;
  }
  p.around(32, 58, () {
    p.box(4, 4, 56, 56, 5, _white);
    p.box(4, 4, 56, 9, 4, _c(0x9FD0F0));
    p.oval(11, 8.4, 4, 4, _c(0x2660A4));
    p.box(38, 6, 17, 5, 1.4, _c(0x1B2F4B));
    p.oval(32, 36, 43, 43, _c(0xB8C8D8));
    p.oval(32, 36, 36, 36, _c(0x4F8FC0));
    p.around(32, 36, () => p.around(32, 36, marmot, sx: .5, sy: .5), angle: p.a * _tau * 3);
    for (var i = 0; i < 7; i++) {
      final v = i * .9 - p.a * 14;
      p.bubble(32 + math.cos(v) * 14, 38 + math.sin(v) * 13, 2.4 + i % 3);
    }
    p.canvas.drawArc(const Rect.fromLTWH(17, 21, 30, 30), 3.4, .8, false, p.stroke(_white.withValues(alpha: .8), 2.4));
  }, sx: k, sy: k, dx: p.beat(14) * .9);
}

// --------------------------------------------------------------- Fantasia

void _petFairies(PetPen p) {
  final body = _c(0x5FC8B0), dark = _c(0x2F8C80), wing = _c(0xE3FBFF, .72), dust = _c(0xFFF0A0);
  final f = p.sway(18) * .16;
  p.around(32, 32, () {
    p.both((s) {
      p.around(32, 30, () => p.oval(32 + s * 17, 24, 31, 9, wing, edge: _c(0x7FC8D8), angle: -s * .3), angle: s * f);
      p.around(32, 33, () => p.oval(32 + s * 15, 35, 26, 8, wing, edge: _c(0x7FC8D8), angle: s * .18), angle: -s * f);
    });
    p.rope([32, 34, 32 + p.sway(2) * 1.6, 46, 34 + p.sway(2) * 3, 59], body, 5);
    for (var i = 0; i < 4; i++) {
      p.line(29.8, 41.0 + i * 4.4, 34.6, 41.0 + i * 4.4, dark, 1.6);
    }
    p.oval(32, 32, 13, 15, body);
    p.head(() {
      p.both((s) => p.curve([32 + s * 3, 10, 32 + s * 5, 4, 32 + s * 10, 3], _ink, 1.4));
      p.oval(32, 20, 20, 17, body);
      p.both((s) {
        p.oval(32 + s * 7.6, 18, 11, 13, _c(0xFFB3E0));
        p.eye(32 + s * 6.8, 19, 3.1);
      });
      p.mouth(32, 25, 4.6);
      // Coroinha de flor.
      for (var i = 0; i < 5; i++) {
        p.oval(26.0 + i * 3, 10.4 + (i - 2).abs() * .8, 4, 4, i.isEven ? _white : _c(0xFFD86B));
      }
    });
  }, dx: math.sin(p.a * _tau) * 9 * p.hold, dy: -p.hump * 5);
  // Saquinho de pó que vira chuva de brilho.
  if (p.playing) {
    for (var i = 0; i < 14; i++) {
      final k = (p.a * 2 + i / 14) % 1;
      p.star(32 + math.sin(p.a * _tau - k) * 9 + math.sin(i * 2.1) * (6 + k * 22), 24 + k * 34, 2.8 * (1 - k * .5), (i.isEven ? dust : _c(0xFFB3E0)).withValues(alpha: (1 - k) * p.hold), points: 4, angle: k * 5);
    }
  }
}

void _petMagic(PetPen p) {
  final fur = _c(0xD9A45C), white = _c(0xFFF8EA), beak = _c(0xF7B23C), robe = _c(0x6A4AB0), gold = _c(0xFFD86B);
  final k = p.hold;
  p.around(32, 58, () {
    p.rope([44, 54, 56, 54, 58, 42 + p.sway(2) * 2], fur, 3);
    p.oval(58, 40 + p.sway(2) * 2, 6, 7, _c(0x8A5A34));
    p.both((s) => p.around(32 + s * 11, 40, () {
          p.blob([32 + s * 9, 42, 32 + s * 14, 28, 32 + s * 27, 21, 32 + s * 26, 33, 32 + s * 21, 41, 32 + s * 13, 47], white);
          p.curve([32 + s * 14, 36, 32 + s * 20, 32, 32 + s * 24, 30], _c(0xC8B8A0), 1.1);
        }, angle: -s * (k * .35 + p.sway(k > .3 ? 9 : 2) * .1)));
    p.torso(fur, white, w: 24);
    p.blob([21, 41, 32, 38, 43, 41, 47, 56, 38, 53, 32, 45, 26, 53, 17, 56], robe);
    p.star(32, 42.6, 3, gold);
    p.head(() {
      p.both((s) => p.poly([32 + s * 7, 15, 32 + s * 15, 7, 32 + s * 13, 21], white));
      p.oval(32, 25, 26, 24, white);
      p.eyes(25.4, 38.6, 24, 3, _c(0x4A2E7A));
      p.blob([26.4, 27, 32, 24.4, 37.6, 27, 35, 32, 32, 37, 30, 32], beak);
      p.curve([28, 28.6, 32, 30, 36, 28.6], _c(0xB9702A), 1);
      // Chapéu pontudo com estrelas.
      p.blob([22, 14, 27, 5, 35, -4.6, 38.4, -2.6, 38, 5, 43, 14, 32, 16], robe);
      p.oval(32, 14.6, 32, 6, robe);
      p.star(29.6, 9.6, 2.4, gold);
      p.star(35, 3, 1.8, gold);
    });
    p.around(46, 45, () {
      p.line(46, 46, 57, 31, _ink, 3);
      p.line(46, 46, 57, 31, _c(0x9A6A44), 1.7);
      p.star(58, 29, 4.4 + k * 1.6, gold, angle: p.a * 8, edge: _ink);
      p.oval(46, 46, 6, 5.4, fur);
    }, angle: p.beat(3) * .5);
  }, dy: -k * 9);
  if (p.playing) {
    p.canvas.drawOval(const Rect.fromLTWH(12, 54, 40, 8), p.stroke(_c(0xE9B8FF, k), 1.8));
    for (var i = 0; i < 8; i++) {
      final v = p.a * _tau * 2 + i * .785;
      p.star(32 + math.cos(v) * 28, 32 + math.sin(v) * 25, 2.6, (i.isEven ? gold : _c(0xE9B8FF)).withValues(alpha: k), points: 4, angle: v);
    }
  }
}

void _petMermaid(PetPen p) {
  final skin = _c(0xFF9A7A), pale = _c(0xFFD0B8), shell = _c(0xE880AC);
  final k = p.hold;
  p.around(32, 32, () {
    p.blob([
      for (var i = 0; i < 10; i++) ...[
        32 + math.sin(i * math.pi / 5) * (i.isEven ? 31 + p.sway(2, i * 1.0) : 14),
        32 - math.cos(i * math.pi / 5) * (i.isEven ? 31 + p.sway(2, i * 1.0) : 14),
      ],
    ], skin);
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 3; j++) {
        final v = i * _tau / 5;
        p.oval(32 + math.sin(v) * (14.0 + j * 3.4), 31 - math.cos(v) * (14.0 + j * 3.4), 2.8 - j * .5, 2.8 - j * .5, pale, edge: null);
      }
    }
    p.eyes(26.4, 37.6, 29, 3.1);
    p.mouth(32, 33.4, 6);
    p.cheeks(22.6, 41.4, 34, _c(0xF25F7A));
    // Presilha de concha.
    p.around(42, 21, () {
      p.blob([42, 25, 37, 21, 38, 16, 42, 14, 46, 16, 47, 21], _c(0x8FE3E0));
      p.line(42, 24, 40, 17, _c(0x3F9E9A), .9);
      p.line(42, 24, 44, 17, _c(0x3F9E9A), .9);
    }, angle: .5);
  }, angle: p.sway(1.4) * .05 + math.sin(p.a * _tau) * .3 * k, dy: -k * 5, sx: .94, sy: .94);
  // Concha que abre na frente dela.
  final o = Offset(49, 54 - k * 2);
  p.around(o.dx - 9, o.dy, () => p.blob([o.dx - 9, o.dy, o.dx - 11, o.dy - 8, o.dx, o.dy - 13, o.dx + 11, o.dy - 8, o.dx + 9, o.dy], shell), angle: -k * 1.1);
  if (k > .1) {
    p.glow(o.dx, o.dy - 3, 13, _c(0xFFF3C4), k * 1.4);
    p.oval(o.dx, o.dy - 3 - math.max(0, p.beat(2)) * 7, 7, 7, _white);
    p.oval(o.dx - 1.4, o.dy - 4.6 - math.max(0, p.beat(2)) * 7, 2, 2, _c(0xFFD6E8), edge: null);
  }
  p.blob([o.dx - 11, o.dy - 1, o.dx, o.dy - 2, o.dx + 11, o.dy - 1, o.dx + 8, o.dy + 5, o.dx, o.dy + 7, o.dx - 8, o.dy + 5], shell);
  for (var i = -1; i <= 1; i++) {
    p.line(o.dx + i * 5, o.dy, o.dx + i * 3, o.dy + 5, _c(0xB4507E), 1);
  }
}

void _petSkyIslands(PetPen p) {
  final red = _c(0xF2603C), orange = _c(0xFF9A3C), yellow = _c(0xFFD84A), ash = _c(0x8C8490);
  // Vira cinza no meio da brincadeira e renasce em chamas.
  final gone = p.playing ? (p.a < .3 ? p.a / .3 : p.a < .5 ? 1.0 : math.max(0.0, 1 - (p.a - .5) / .22)) : 0.0;
  if (p.playing) {
    p.blob([18, 60, 22, 55 - gone * 3, 32, 52 - gone * 5, 42, 55 - gone * 3, 46, 60], ash.withValues(alpha: p.hold));
    if (p.a > .4) {
      for (var i = 0; i < 7; i++) {
        final x = 14 + i * 6.0, h = (16 + (i % 3) * 7) * p.hold;
        p.blob([x - 4, 60, x - 3, 56 - h * .5, x + p.sway(9, i * 1.0) * 2, 58 - h, x + 3, 56 - h * .5, x + 4, 60], (i.isEven ? orange : yellow).withValues(alpha: .85 * p.hold), edge: null);
      }
    }
  }
  final k = 1 - gone;
  if (k < .04) {
    p.oval(28, 53, 3.4, 4, _ink, edge: null);
    p.oval(36, 53, 3.4, 4, _ink, edge: null);
    return;
  }
  p.around(32, 58, () {
    for (var i = 0; i < 3; i++) {
      p.rope([40, 48, 52, 50.0 - i * 5, 60, 44.0 - i * 11 + p.sway(2, i * 1.0) * 2], [red, orange, yellow][i], 4.4);
      p.oval(60, 43.0 - i * 11 + p.sway(2, i * 1.0) * 2, 6, 8, [yellow, red, orange][i]);
    }
    p.both((s) => p.line(32 + s * 5, 52, 32 + s * 5, 59, _c(0xD98A2C), 2.4));
    p.blob([19, 48, 18, 37, 26, 30, 38, 30, 46, 37, 45, 49, 32, 56], red);
    p.blob([24, 48, 25, 39, 32, 35, 39, 39, 40, 48, 32, 54], yellow, edge: null);
    p.both((s) => p.around(32 + s * 13, 38, () {
          p.blob([32 + s * 9, 34, 32 + s * 18, 31, 32 + s * 27, 34, 32 + s * 22, 38, 32 + s * 25, 43, 32 + s * 18, 43, 32 + s * 17, 48, 32 + s * 10, 45], orange);
          p.blob([32 + s * 10, 36, 32 + s * 17, 35, 32 + s * 17, 40, 32 + s * 11, 42], red, edge: null);
        }, angle: -s * (.1 + p.sway(p.playing ? 10 : 2) * .16)));
    p.head(() {
      p.blob([26, 12, 21, 3, 28, 6, 30, -5, 34, 4, 41, -2, 39, 6, 43, 6, 39, 13], orange);
      p.blob([30, 12, 30, 5, 33, 1, 35, 7, 35, 12], yellow, edge: null);
      p.oval(32, 21, 25, 23, red);
      p.both((s) => p.oval(32 + s * 6, 20.6, 8.4, 9, yellow, edge: null));
      p.eyes(26, 38, 21, 2.9);
      p.poly([28, 25, 36, 25, 32, 31], yellow);
      p.cheeks(22, 42, 26, _c(0xFFC07A));
    });
  }, sx: k, sy: k);
}

void _petLabyrinth(PetPen p) {
  final fur = _c(0x8A5E44), pale = _c(0xE3BE96), horn = _c(0xF7EBCF), gold = _c(0xE5C25A), cloth = _c(0x4F7FB0);
  final roll = p.hold;
  p.torso(fur, pale, w: 27);
  p.blob([19, 50, 32, 48, 45, 50, 44, 57, 32, 59, 20, 57], cloth);
  p.line(20, 51.4, 44, 51.4, gold, 1.8);
  p.head(() {
    p.both((s) {
      p.blob([32 + s * 9, 14, 32 + s * 17, 13, 32 + s * 19, 4, 32 + s * 16, -3, 32 + s * 24, 3, 32 + s * 24, 13, 32 + s * 17, 20, 32 + s * 10, 20], horn);
      p.oval(32 + s * 17, 22, 10, 5.4, fur, angle: s * .4);
    });
    p.blob([19, 23, 21, 12, 32, 9, 43, 12, 45, 23, 41, 33, 32, 36, 23, 33], fur);
    p.blob([25, 12, 28, 6, 32, 9, 36, 5, 39, 12, 36, 17, 32, 14, 28, 17], _c(0x5B3A2A));
    p.oval(32, 30.6, 19, 12, pale);
    p.both((s) => p.oval(32 + s * 4.2, 29, 2.6, 3, _ink, edge: null));
    p.eyes(25, 39, 20.8, 2.8);
    p.mouth(32, 32.8, 6);
    p.curve([29.6, 32, 29.6, 36, 32, 37, 34.4, 36, 34.4, 32], gold, 1.6);
  }, angle: math.sin(p.a * _tau) * .14 * roll);
  // Novelo dourado que rola em volta e desenrola.
  final v = p.a * _tau, o = p.toss(const Offset(51, 55), Offset(32 + math.cos(v) * 25, 56 + math.sin(v) * 4));
  p.arm(21, 43, .4 + roll * .7, fur);
  p.arm(43, 43, .4 + roll * .7, fur);
  if (p.playing) {
    p.curve([44, 50, 50, 60, 32, 64 - roll * 2, (o.dx + 32) / 2, 60, o.dx, o.dy + 3], gold.withValues(alpha: roll), 1.6);
  } else {
    p.curve([o.dx, 59, 44, 61, 41, 58], gold, 1.6);
  }
  p.around(o.dx, o.dy, () {
    p.oval(o.dx, o.dy, 13, 13, gold);
    p.canvas.drawArc(Rect.fromCircle(center: o, radius: 4), 0, 4, false, p.stroke(_c(0x9C7A20), 1.1));
    p.curve([o.dx - 5, o.dy - 2, o.dx, o.dy - 5, o.dx + 5, o.dy - 1], _c(0x9C7A20), 1.1);
    p.curve([o.dx - 5, o.dy + 2, o.dx, o.dy + 4, o.dx + 5, o.dy + 2], _c(0xFFF0B0), 1.1);
  }, angle: v * 3 * roll);
}

// ------------------------------------------------------ Jogos e esportes

void _petChess(PetPen p) {
  final black = _c(0x33303C), white = _c(0xFFFBF2), wood = _c(0xB98A5A);
  // Rabo enorme com listra.
  p.blob([42, 56, 60, 58, 66, 38, 60, 16 + p.sway(1.7) * 2, 50, 12, 48, 24, 53, 34, 46, 46], black);
  p.curve([47, 54, 58, 50, 60, 34, 54, 18 + p.sway(1.7) * 2], white, 5);
  p.torso(black, white, w: 23);
  p.head(() {
    p.both((s) => p.oval(32 + s * 11, 15, 8, 8, black));
    p.blob([19, 27, 21, 15, 32, 11, 43, 15, 45, 27, 39, 36, 32, 39, 25, 36], black);
    p.blob([29.4, 12, 32, 11, 34.6, 12, 35, 24, 40, 33, 32, 38, 24, 33, 29, 24], white, edge: null);
    p.both((s) => p.oval(32 + s * 7, 23.6, 7, 7.4, white, edge: null));
    p.eyes(25.2, 38.8, 23.8, 2.8);
    p.nose(32, 30, 5);
    p.mouth(32, 32.8, 5);
  }, angle: p.sway(1.5) * .03);
  // Tabuleiro e a dama que dá o xeque.
  p.poly([2, 60, 8, 52, 44, 52, 50, 60], wood);
  for (var i = 0; i < 4; i++) {
    p.poly([9.0 + i * 9, 53, 13.4 + i * 9, 53, 13.0 + i * 9.6, 56, 8.0 + i * 9.6, 56], _c(0x4A3020), edge: null);
    p.poly([12.6 + i * 9.6, 56, 17.4 + i * 9.6, 56, 17.0 + i * 10.4, 59.4, 11.4 + i * 10.4, 59.4], _c(0x4A3020), edge: null);
  }
  final fall = p.playing && p.a > .55 && p.a < .95 ? math.min(1.0, (p.a - .55) * 8) : 0.0;
  p.around(13, 54, () {
    p.blob([9, 54, 11, 48, 11, 42, 15, 42, 15, 48, 17, 54], black);
    p.oval(13, 40, 6, 6, black);
    p.line(13, 37, 13, 33.4, _ink, 1.8);
    p.line(11.4, 35, 14.6, 35, _ink, 1.8);
  }, angle: -fall * 1.5);
  final o = p.toss(const Offset(37, 54), Offset(37 - math.min(1, p.a * 2) * 17, 54 - math.sin(math.min(1, p.a * 2) * math.pi) * 16));
  p.arm(43, 43, .8 + p.hold * .8, black, 11);
  p.arm(21, 43, .3 + p.hold * .8, black, 10);
  p.blob([o.dx - 4.4, o.dy, o.dx - 2, o.dy - 7, o.dx - 2, o.dy - 13, o.dx + 2, o.dy - 13, o.dx + 2, o.dy - 7, o.dx + 4.4, o.dy], white);
  p.poly([o.dx - 4, o.dy - 12, o.dx - 5, o.dy - 18, o.dx - 2, o.dy - 15.4, o.dx, o.dy - 19, o.dx + 2, o.dy - 15.4, o.dx + 5, o.dy - 18, o.dx + 4, o.dy - 12], white);
  if (fall > .5) p.star(13, 30, 5 * fall, _c(0xF2B83C), angle: p.a * 5, edge: _ink);
}

void _petCards(PetPen p) {
  final white = _c(0xFFFDF8), crest = _c(0xFFE05C), beak = _c(0x55505E), red = _c(0xD63A3A);
  final k = p.hold;
  p.both((s) => p.oval(32 + s * 5, 58, 8, 4, beak));
  p.poly([26, 50, 32, 63, 38, 50], white);
  p.blob([19, 48, 18, 36, 26, 30, 38, 30, 46, 36, 45, 49, 32, 57], white);
  p.head(() {
    for (var i = 0; i < 5; i++) {
      p.around(33, 14, () => p.blob([31, 14, 30, 4, 34, -4, 36, 4, 35, 14], i.isEven ? crest : _c(0xFFCF3C)), angle: (i - 1.4) * (.16 + k * .24));
    }
    p.oval(32, 22, 27, 25, white);
    p.eyes(25.4, 38.6, 20.6, 2.9);
    p.blob([27, 23, 32, 19.6, 37, 23, 36, 29, 32, 34, 29, 29], beak);
    p.line(29.4, 27.6, 34.6, 27.6, _ink, 1);
    p.cheeks(21, 43, 25.6, _c(0xF7A8A0));
    // Gravata borboleta.
    p.poly([32, 37.4, 25, 33.6, 25, 41.4], red);
    p.poly([32, 37.4, 39, 33.6, 39, 41.4], red);
    p.oval(32, 37.4, 4, 4, _ink, edge: null);
  }, angle: p.beat(2) * .06);
  void card(double x, double y, double a, int kind, [double s = 1]) => p.around(x, y, () {
        p.box(x - 4.4, y - 6, 8.8, 12, 1.4, kind < 0 ? red : _white);
        if (kind == 0) p.poly([x, y - 3.4, x + 2.6, y, x, y + 3.4, x - 2.6, y], red, edge: null);
        if (kind == 1) p.blob([x, y + 3.4, x - 3.6, y - .4, x - 2, y - 3, x, y - 1.4, x + 2, y - 3, x + 3.6, y - .4], red, edge: null);
        if (kind < 0) p.box(x - 2.8, y - 4.4, 5.6, 8.8, .8, _white, edge: null);
      }, angle: a, sx: s, sy: s);
  // Arco de cartas de uma asa à outra.
  if (p.playing) {
    for (var i = 0; i < 9; i++) {
      final q = (p.a * 1.6 - i * .07).clamp(0.0, 1.0);
      card(12 + q * 40, 47 - math.sin(q * math.pi) * 46 * k, q * 5, -1, .9);
    }
    if (p.a > .62) card(32, 47 - k * 3, math.sin(p.a * 20) * .1, 1, 1 + k * .5);
  }
  p.both((s) => p.around(32 + s * 13, 37, () => p.blob([32 + s * 9, 32, 32 + s * 17, 36, 32 + s * 19, 47, 32 + s * 12, 50], white), angle: -s * k * .5));
  if (!p.playing) {
    card(9, 46, -.4, 0);
    card(13, 45, -.05, 1);
    card(17, 46, .3, 0);
  }
}

void _petBasketball(PetPen p) {
  final black = _c(0x4A4252), white = _c(0xFFF8F0), skin = _c(0xF2B09A), ball = _c(0xF28A2E);
  final up = p.playing ? math.sin(math.min(1, p.a * 1.5) * math.pi) : 0.0;
  // Cesta no canto, só na hora da enterrada.
  if (p.playing) {
    p.box(50, -7, 15, 14, 1.4, _white.withValues(alpha: p.hold), edge: _ink.withValues(alpha: p.hold));
    for (var i = 0; i < 4; i++) {
      p.line(43.0 + i * 4, 9, 45.4 + i * 2.6, 18, _white.withValues(alpha: p.hold), 1.2);
    }
    p.line(42, 8.6, 56, 8.6, _c(0xE5533C, p.hold), 2.6);
  }
  p.around(28, 58, () {
    p.both((s) {
      p.rope([28 + s * 6, 46, 28 + s * (7 + up * 3), 52, 28 + s * 7, 58], skin, 2.8);
      p.oval(29 + s * 7, 59, 9, 4, _c(0x2D6CB5));
    });
    p.blob([44, 44, 54, 36, 52, 46, 46, 50], white);
    p.oval(28, 43, 31, 20, black);
    p.box(17, 38, 14, 10, 2, _c(0x2D6CB5));
    p.line(24, 40, 24, 46, _white, 1.8);
    p.around(38, 42, () => p.blob([32, 38, 44, 36, 51, 42, 44, 48, 34, 47], white), angle: -up * .7);
    p.rope([20, 38, 12 + p.sway(2), 28, 20, 14], skin, 5);
    p.head(() {
      p.oval(20, 11, 18, 14, skin);
      p.both((s) {
        p.oval(20 + s * 5, 7, 8.4, 8.4, _white);
        p.eye(20 + s * 5, 7.4, 2.4);
      });
      p.blob([13, 13, 20, 10.6, 27, 13, 24, 17.4, 16, 17.4], _c(0xF2B83C));
      p.line(14.4, 14, 25.6, 14, _ink, 1);
      p.box(11, 1, 18, 3.4, 1.6, _c(0xE5533C));
      p.line(18, 0, 17, -5, black, 1.6);
      p.line(21, 0, 22.6, -5, black, 1.6);
    });
  }, dy: -up * 12, dx: up * 8);
  final after = p.playing && p.a > .5;
  final o = after ? Offset(49, 8 + math.min(1, (p.a - .5) * 3) * 46) : p.toss(const Offset(53, 53), Offset(49, 48 - up * 42));
  p.around(o.dx, o.dy, () {
    p.oval(o.dx, o.dy, 13, 13, ball);
    p.line(o.dx - 6, o.dy, o.dx + 6, o.dy, _ink, 1);
    p.line(o.dx, o.dy - 6, o.dx, o.dy + 6, _ink, 1);
    p.curve([o.dx - 4, o.dy - 5, o.dx - 1.6, o.dy, o.dx - 4, o.dy + 5], _ink, 1);
    p.curve([o.dx + 4, o.dy - 5, o.dx + 1.6, o.dy, o.dx + 4, o.dy + 5], _ink, 1);
  }, angle: p.a * 9);
}

void _petSkate(PetPen p) {
  final green = _c(0x7FC45A), dark = _c(0x4A8A3A), pale = _c(0xD9F2B4), cap = _c(0xFF7A45);
  final air = p.hump, flip = p.playing ? ((p.a - .22) / .56).clamp(0.0, 1.0) : 0.0;
  p.around(32, 50, () {
    // Pernas dobradas de grilo.
    p.both((s) {
      p.rope([32 + s * 8, 46, 32 + s * 21, 34 - air * 4, 32 + s * 17, 53 - air * 3], dark, 3.6);
      p.oval(32 + s * 17, 54 - air * 3, 8, 4, green);
    });
    p.blob([22, 52, 22, 40, 27, 33, 37, 33, 42, 40, 42, 52, 32, 56], green);
    p.blob([26, 51, 27, 41, 32, 38, 37, 41, 38, 51, 32, 54], pale, edge: null);
    p.both((s) => p.arm(32 + s * 9, 38, .8 + air * 1.2 + p.sway(2) * .1, green, 11));
    p.head(() {
      p.both((s) => p.curve([32 + s * 4, 10, 32 + s * 12, 1, 32 + s * 21, 2 + p.sway(3, s) * 2 + air * 4], _ink, 1.5));
      p.blob([20, 24, 22, 13, 32, 9, 42, 13, 44, 24, 38, 34, 32, 36, 26, 34], green);
      p.both((s) => p.oval(32 + s * 8, 21, 11, 13, _white));
      p.eyes(25, 39, 21.6, 3.2);
      p.mouth(32, 29.6, 6);
      p.blob([20, 14.6, 23, 6.6, 32, 4.4, 41, 6.6, 44, 14.6, 32, 12.6], cap);
      p.blob([40, 11, 52, 12, 54, 15.4, 43, 15.6], cap);
      p.oval(32, 8.6, 4.4, 4.4, _white, edge: null);
    }, angle: air * -.1);
  }, dy: -air * 15);
  // A prancha gira embaixo dele.
  p.around(32, 57 - air * 6, () {
    final v = math.cos(flip * _tau * 2);
    p.around(32, 57 - air * 6, () {
      p.blob([10, 54 - air * 6, 16, 56.4 - air * 6, 48, 56.4 - air * 6, 54, 54 - air * 6, 52, 58.4 - air * 6, 46, 59.4 - air * 6, 18, 59.4 - air * 6, 12, 58.4 - air * 6], v > 0 ? _c(0x5B3FB0) : _c(0xFFD23F));
      p.both((s) => p.oval(32 + s * 12, 61 - air * 6, 5, 5, _c(0x5FD6A8)));
    }, sy: v.abs() < .16 ? .16 : v);
  });
  for (var i = 0; i < 3 && p.playing; i++) {
    p.line(6.0 + i * 3, 40.0 + i * 5, 12.0 + i * 3, 40.0 + i * 5, _c(0x8E8AA8, air), 1.6);
  }
}

void _petRacing(PetPen p) {
  final fur = _c(0xF2B84A), pale = _c(0xFFF2D4), dark = _c(0x4A3226), red = _c(0xE5383B);
  final go = p.hold, shake = p.beat(12) * .6;
  // Poeira e riscos de velocidade.
  if (p.playing) {
    for (var i = 0; i < 5; i++) {
      final k = (p.a * 5 + i / 5) % 1;
      p.oval(58 + k * 10 - go * 4, 56 - k * 8 + (i % 2) * 3, 6 + k * 9, 5 + k * 7, _c(0xD8D2C8, (1 - k) * go), edge: null);
      p.line(60 + k * 8, 16.0 + i * 7, 70 + k * 8, 16.0 + i * 7, _c(0xFFFFFF, (1 - k) * go), 1.8);
    }
  }
  p.around(32, 56, () {
    p.rope([44, 44, 56, 40, 60 + go * 3, 28 + p.sway(3) * 3], fur, 4);
    p.oval(60 + go * 3, 27 + p.sway(3) * 3, 6, 6, dark);
    p.blob([20, 50, 20, 40, 26, 34, 38, 34, 44, 40, 44, 50], red);
    p.head(() {
      p.both((s) => p.oval(32 + s * 11, 13, 8, 8, fur));
      p.oval(32, 24, 28, 25, fur);
      for (final (x, y) in [(24.0, 14.0), (32.0, 13.0), (40.0, 14.0), (20.6, 21.0), (43.4, 21.0), (28.0, 17.0), (36.0, 17.0)]) {
        p.oval(x, y, 2.2, 2, dark, edge: null);
      }
      p.oval(32, 31, 16, 10, pale, edge: null);
      p.eyes(26, 38, 23, 2.9);
      // Lágrimas do guepardo.
      p.both((s) => p.curve([32 + s * 4.4, 25, 32 + s * 4.6, 29, 32 + s * 7, 33], dark, 1.6));
      p.nose(32, 28, 5);
      p.mouth(32, 30.6, 6);
      // Óculos de piloto na testa, que descem.
      p.around(32, 14, () {
        p.line(18.6, 16, 45.4, 16, _ink, 2.6);
        p.both((s) => p.oval(32 + s * 6.2, 16, 11, 8.4, _c(0x9FD8F2, .85)));
      }, dy: go * 7);
    }, angle: -go * .06);
    // Carrinho.
    p.blob([4, 54, 8, 46, 22, 44, 46, 44, 58, 47, 60, 55, 32, 57], red);
    p.box(24, 46, 12, 8, 2, _white);
    p.line(28, 48, 32, 48, _ink, 1.6);
    p.line(32, 48, 29.6, 52.4, _ink, 1.6);
    p.box(1, 51, 8, 3.4, 1, _c(0x20222B));
    p.box(53, 39, 9, 3, 1, _c(0x20222B));
    p.line(57, 42, 56, 47, _ink, 1.8);
    p.canvas.drawArc(const Rect.fromLTWH(13, 38, 10, 9), .3, 4.4, false, p.stroke(_ink, 2.4));
    p.oval(18, 40, 6, 5, fur);
  }, dx: -go * 4, dy: shake);
  for (final x in [15.0, 49.0]) {
    p.around(x - go * 4, 56, () {
      p.oval(x - go * 4, 56, 12, 12, _c(0x20222B));
      p.oval(x - go * 4, 56, 6, 6, _c(0xD8DCE8), edge: null);
      p.line(x - go * 4 - 2.6, 56, x - go * 4 + 2.6, 56, _ink, 1.2);
      p.line(x - go * 4, 53.4, x - go * 4, 58.6, _ink, 1.2);
    }, angle: -p.a * 40);
  }
}

// --------------------------------------------------------- Arte e música

void _petWatercolor(PetPen p) {
  const inks = [0x7A6BD8, 0xF2797A, 0xF7B84A, 0x3FB0A8, 0x7A6BD8];
  final q = p.a * 4, i = q.floor().clamp(0, 3);
  final body = p.playing ? Color.lerp(_c(inks[i]), _c(inks[i + 1]), q - i)! : _c(inks[0]);
  final soft = Color.lerp(body, _white, .5)!, swim = math.sin(p.a * _tau) * 8;
  p.around(32, 34, () {
    // Nadadeiras em véu, como tinta na água.
    for (var j = 0; j < 5; j++) {
      final w = p.sway(1.9, j * .8) * 4;
      p.blob([38, 34, 48, 22.0 + j * 5, 60, 14.0 + j * 9 + w, 64, 22.0 + j * 9 + w, 52, 34.0 + j * 3], (j.isEven ? body : soft).withValues(alpha: .72), edge: null);
    }
    p.blob([22, 22, 26, 10, 36, 4 + p.sway(2) * 2, 46, 8, 42, 20, 36, 26], soft.withValues(alpha: .85));
    p.blob([24, 44, 26, 54, 34, 61 + p.sway(2) * 2, 40, 56, 36, 45], soft.withValues(alpha: .85));
    p.blob([6, 34, 11, 22, 24, 18, 38, 25, 45, 35, 38, 45, 24, 49, 11, 45], body);
    p.blob([9, 41, 22, 40, 34, 42, 26, 48, 13, 45], soft, edge: null);
    for (final (x, y) in [(26.0, 26.0), (32.0, 30.0), (27.0, 33.0), (34.0, 36.0)]) {
      p.canvas.drawArc(Rect.fromCenter(center: Offset(x, y), width: 5, height: 5), -1.2, 2.4, false, p.stroke(_white.withValues(alpha: .7), 1.1));
    }
    p.around(25, 38, () => p.oval(29, 40, 11, 6, soft, angle: .5), angle: p.sway(4) * .3);
    p.eye(14.6, 31, 3.2);
    p.mouth(9.4, 38, 4.4);
    p.oval(17, 38, 5, 3, _c(0xF27F9A, .6), edge: null);
  }, dx: swim * p.hold, sx: p.playing && p.a > .5 ? -1 : 1, dy: p.sway(1.5) * 1.4);
  for (var j = 0; j < 7 && p.playing; j++) {
    final k = (p.a * 2 + j / 7) % 1, v = j * 2.4;
    p.oval(32 + math.cos(v) * k * 32, 34 + math.sin(v) * k * 26, 9 * (1 - k * .3), 8 * (1 - k * .3), _c(inks[j % 4], .5 * (1 - k) * p.hold), edge: null);
  }
}

void _petPiano(PetPen p) {
  final white = _c(0xFFFCF6), black = _c(0x2E2A34), red = _c(0xC2384A);
  // Uma nota de cada vez, da esquerda para a direita e de volta.
  final step = p.playing ? (p.a < .5 ? p.a * 2 : 2 - p.a * 2) * 7 : 3.0;
  final key = p.playing ? step.floor().clamp(0, 6) : -1, tap = p.playing ? math.sin(step % 1 * math.pi) : 0.0;
  p.rope([42, 48, 54, 44, 56, 34 + p.sway(4) * 3], white, 3.4);
  p.torso(white, white, w: 23);
  for (final (x, y, r) in [(25.0, 44.0, 4.0), (38.0, 46.0, 5.0), (31.0, 42.0, 2.6)]) {
    p.oval(x, y, r, r * .9, black, edge: null);
  }
  p.head(() {
    p.both((s) => p.around(32 + s * 11, 15, () => p.blob([32 + s * 9, 13, 32 + s * 17, 13, 32 + s * 21, 26, 32 + s * 16, 32, 32 + s * 12, 24], black), angle: s * tap * .12));
    p.oval(32, 24, 26, 25, white);
    for (final (x, y, r) in [(24.0, 14.6, 4.0), (39.0, 16.0, 3.4), (33.0, 13.0, 2.4), (21.6, 29.0, 2.6)]) {
      p.oval(x, y, r, r, black, edge: null);
    }
    p.oval(39, 22, 9, 10, black, edge: null);
    p.eye(26, 22.4, 2.8);
    if (p.blinking) {
      p.eye(38.4, 22.4, 2.8, _white);
    } else {
      p.oval(38.4, 22.4, 5.6, 6.8, _white, edge: null);
      p.eye(38.4, 22.6, 2.6);
    }
    p.nose(32, 27.6, 6.4);
    p.mouth(32, 31, 6);
    p.box(24, 36, 16, 3.4, 1.6, red);
  }, angle: (step - 3.5) * .03 * p.hold, dy: tap * 1.2);
  // Teclado.
  p.box(2, 50, 60, 11, 2, black);
  for (var i = 0; i < 7; i++) {
    p.box(4.0 + i * 8, 51.4 + (i == key ? 1 : 0), 7.4, 8, .8, i == key ? _c(0xFFE08A) : white);
  }
  for (final i in [0, 1, 3, 4, 5]) {
    p.box(9.4 + i * 8, 51.4, 4.6, 4.4, .6, black, edge: null);
  }
  final hx = p.playing ? 7.6 + step * 8 : 24.0;
  p.oval(math.min(58, hx), 51 - (p.playing ? (1 - tap) * 3 : 0), 7, 6, white);
  p.oval(p.playing ? math.max(6, 62 - hx) : 40, 51 - tap * 2, 7, 6, white);
  for (var i = 0; i < 4 && p.playing; i++) {
    final k = (p.a * 3 + i / 4) % 1, x = 8 + i * 15.0 + math.sin(k * 6) * 3, y = 40 - k * 36;
    p.oval(x, y, 4.4, 3.4, _c(0xE8C684, (1 - k) * p.hold), edge: null);
    p.line(x + 2, y, x + 2, y - 8, _c(0xE8C684, (1 - k) * p.hold), 1.4);
  }
}

void _petRock(PetPen p) {
  final red = _c(0xE8443C), light = _c(0xFF8068), dark = _c(0x9A2422), guitar = _c(0xF7C948);
  final solo = p.beat(7), k = p.hold;
  p.both((s) {
    for (var i = 0; i < 3; i++) {
      p.rope([32 + s * 9, 46.0 + i * 3, 32 + s * (17 + i * 1.0), 48.0 + i * 4, 32 + s * (17 - i * 1.0), 59], dark, 2.2);
    }
  });
  p.poly([26, 58, 32, 64, 38, 58, 41, 62, 23, 62], light);
  for (var i = 0; i < 3; i++) {
    p.blob([21.0 + i, 40.0 + i * 6, 32, 37.0 + i * 6, 43.0 - i, 40.0 + i * 6, 42.0 - i, 48.0 + i * 6, 32, 50.0 + i * 6, 22.0 + i, 48.0 + i * 6], red);
  }
  p.head(() {
    p.both((s) => p.curve([32 + s * 4, 12, 32 + s * 12, 1, 32 + s * 24, -2 + p.sway(3, s) * 3 + solo * 3], dark, 1.8));
    p.blob([19, 25, 21, 13, 32, 8, 43, 13, 45, 25, 40, 34, 32, 37, 24, 34], red);
    p.oval(26, 14, 8, 4, light, edge: null, angle: -.4);
    // Óculos estrela.
    p.both((s) => p.star(32 + s * 6.8, 22, 6.6, _c(0x2B2430), edge: _c(0xF7C948)));
    p.line(30, 21.4, 34, 21.4, _c(0xF7C948), 1.6);
    p.both((s) => p.line(32 + s * 5, 19.6, 32 + s * 7, 22, _white.withValues(alpha: .8), 1.2));
    p.mouth(32, 29, 8);
  }, angle: solo * .13, dy: solo.abs() * 1.6);
  // Guitarra raio e pinças.
  p.around(34, 48, () {
    p.line(36, 47, 60, 34, _ink, 5);
    p.line(36, 47, 60, 34, _c(0x7A4A2C), 3);
    p.poly([58, 31, 64, 29, 65, 34, 60, 37], _ink);
    p.poly([14, 46, 26, 38, 31, 43, 42, 40, 38, 47, 43, 53, 32, 53, 22, 60, 24, 52], guitar);
    p.line(24, 50, 60, 34, _white, .8);
    p.oval(30, 48, 5, 4, _ink, edge: null);
  }, angle: solo * .05 - k * .16);
  p.around(17, 42, () => p.blob([20, 44, 12, 44, 7, 36, 11, 28, 15, 35, 20, 30, 24, 37], light), angle: solo * .3, dy: 4 + solo * 3, dx: 9);
  p.around(48, 34, () => p.blob([45, 42, 42, 34, 46, 27, 49, 34, 55, 30, 55, 39], light), angle: .2);
  for (var i = 0; i < 4 && p.playing; i++) {
    final q = (p.a * 4 + i / 4) % 1;
    p.poly([56 + q * 8, 26.0 - q * 20 + i, 52 + q * 8, 33 - q * 20.0 + i, 55 + q * 8, 33 - q * 20.0 + i, 53 + q * 8, 39 - q * 20.0 + i, 60 + q * 8, 31 - q * 20.0 + i, 57 + q * 8, 31 - q * 20.0 + i], _c(0xF7C948, (1 - q) * k), edge: null);
  }
}

void _petStainedGlass(PetPen p) {
  const glass = [0xE0444F, 0xF5C65B, 0x3F8FD8, 0x4FB07A, 0x9A5FD0];
  final body = _c(0x3A3560), k = p.hold, lead = _c(0x1E1A33);
  p.both((s) {
    for (var i = 0; i < 3; i++) {
      p.rope([32 + s * 10, 42.0 + i * 5, 32 + s * 21, 40.0 + i * 7, 32 + s * 20, 59 - (2 - i) * 1.0], lead, 2);
    }
  });
  // Asas de vidro que se abrem.
  p.both((s) => p.around(32, 32, () {
        final wing = Path()
          ..moveTo(32, 30)
          ..cubicTo(32 + s * 20, 27, 32 + s * 23, 46, 32 + s * 10, 59)
          ..quadraticBezierTo(32, 60, 32, 56)
          ..close();
        p.canvas.save();
        p.canvas.clipPath(wing);
        for (var i = 0; i < 5; i++) {
          p.poly([32, 28.0 + i * 7, 32 + s * 24, 22.0 + i * 10, 32 + s * 24, 32.0 + i * 10, 32, 35.0 + i * 7], Color.lerp(_c(glass[i]), _white, .12 + .2 * math.sin(p.time * 2 + i).abs() + k * .2)!, edge: lead);
        }
        p.line(32 + s * 9, 28, 32 + s * 9, 60, lead, 1.4);
        p.canvas.restore();
        p.canvas.drawPath(wing, p.stroke(_ink, 1.8));
      }, angle: -s * k * 1.05));
  if (k > .1) {
    p.blob([25, 34, 32, 31, 39, 34, 39, 52, 32, 58, 25, 52], body);
    for (var i = 0; i < 3; i++) {
      p.line(26, 40.0 + i * 5, 38, 40.0 + i * 5, _c(0x6A62A0), 1.2);
    }
  }
  p.head(() {
    p.both((s) {
      p.curve([32 + s * 5, 11, 32 + s * 9, 3, 32 + s * 17, 3 + p.sway(2, s) * 1.6], _ink, 1.8);
      p.poly([32 + s * 14, 3, 32 + s * 19, -1 + p.sway(2, s), 32 + s * 21, 6], _c(0xF5C65B));
    });
    p.oval(32, 22, 27, 24, body);
    p.both((s) => p.oval(32 + s * 6.6, 21, 9, 10, _white, edge: null));
    p.eyes(25.8, 38.2, 21.4, 3.1);
    p.mouth(32, 27, 6, _c(0x120E22));
    p.cheeks(21.6, 42.4, 26.4, _c(0xE86F9A));
    p.poly([32, 8.6, 35.4, 12, 32, 15.4, 28.6, 12], _c(0xE0444F));
  }, dy: -k);
  if (p.playing) {
    for (var i = 0; i < 6; i++) {
      final v = i * 1.047 + p.a * 3;
      p.poly([32 + math.cos(v) * 32, 30 + math.sin(v) * 28 - 3, 32 + math.cos(v) * 32 + 3, 30 + math.sin(v) * 28, 32 + math.cos(v) * 32, 30 + math.sin(v) * 28 + 3, 32 + math.cos(v) * 32 - 3, 30 + math.sin(v) * 28], _c(glass[i % 5], k * .9), edge: null);
    }
  }
}

void _petPottery(PetPen p) {
  final fur = _c(0x9A8478), pale = _c(0xD9C8BC), dark = _c(0x5F4A42), clay = _c(0xC96F42), apron = _c(0x5F8F92);
  final k = p.hold, spin = p.time * (p.playing ? 12 : 0);
  p.blob([14, 58, 12, 44, 19, 35, 45, 35, 52, 44, 50, 58, 32, 61], fur);
  p.blob([22, 58, 23, 42, 32, 38, 41, 42, 42, 58, 32, 60], apron);
  p.head(() {
    p.both((s) {
      p.oval(32 + s * 11, 14, 9, 9, fur);
      p.oval(32 + s * 11, 14.6, 4.6, 4.6, _c(0xE8B0A4), edge: null);
    });
    p.blob([15, 27, 17, 16, 32, 11, 47, 16, 49, 27, 42, 37, 32, 39, 22, 37], fur);
    p.blob([22, 34, 25, 28, 32, 27, 39, 28, 42, 34, 32, 39], pale, edge: null);
    p.blob([26.4, 27, 32, 24, 37.6, 27, 35, 31, 29, 31], dark);
    p.eyes(22.6, 41.4, 24, 2.8);
    p.mouth(32, 32.6, 5);
    p.cheeks(19, 45, 30, _c(0xE8A090));
    // Sujinho de barro na testa.
    p.oval(39, 17, 5, 3, clay, edge: null, angle: .4);
  }, angle: p.sway(1.8) * .03);
  // Torno, com o vaso subindo e afinando.
  p.oval(32, 59, 34, 8, _c(0xC9B8A4));
  p.oval(32, 57.6, 29, 5.4, _c(0xE8DCCB));
  final grow = p.playing ? (p.a / .75).clamp(0.0, 1.0) * (p.a > .92 ? (1 - p.a) / .08 : 1.0) : 0.0;
  final top = 48 - grow * 13, w = 10 - math.sin(grow * math.pi) * 2.4 + math.sin(spin) * .4 * k;
  final neck = w * (1 - grow * .42);
  p.blob([32 - w, 57, 32 - w * 1.15, 52 - grow * 3, 32 - neck, top + 5, 32 - neck * 1.1, top, 32 + neck * 1.1, top, 32 + neck, top + 5, 32 + w * 1.15, 52 - grow * 3, 32 + w, 57, 32, 59], clay);
  p.oval(32, top + 1.4, neck * 1.7, 3.6, _c(0x7A3A1E), edge: null);
  for (var i = 0; i < 3; i++) {
    p.line(32 + math.sin(spin + i) * w * .6 - 2, 54.0 - i * (2.6 + grow * 2.6), 32 + math.sin(spin + i) * w * .6 + 2, 54.4 - i * (2.6 + grow * 2.6), _c(0xF0A880), 1.3);
  }
  final hy = 51 - grow * 8 + p.beat(3) * 1.4;
  p.both((s) {
    p.rope([32 + s * 18, 42, 32 + s * 20, 48, 32 + s * (w + 3), hy], fur, 5);
    p.oval(32 + s * (w + 2), hy, 6.4, 6, _c(0xB9683E));
  });
  for (var i = 0; i < 5 && p.playing; i++) {
    final q = (p.a * 4 + i / 5) % 1;
    p.oval(32 + math.cos(i * 1.3) * (17 + q * 13), 56 - math.sin(q * math.pi) * 9, 2.4, 2, clay.withValues(alpha: (1 - q) * k), edge: null);
  }
}

void _petCircus(PetPen p) {
  final fur = _c(0xF7983C), pale = _c(0xFFF3DC), dark = _c(0x33262A);
  // Aro de fitas coloridas: ele se encolhe e passa por dentro.
  final k = p.hold, jump = p.playing ? math.sin(((p.a - .2) / .6).clamp(0.0, 1.0) * math.pi) : 0.0;
  void hoop(double from) {
    final r = Rect.fromCenter(center: const Offset(32, 24), width: 50, height: 52);
    p.canvas.drawArc(r, from, math.pi, false, p.stroke(_ink.withValues(alpha: k), 6));
    p.canvas.drawArc(r, from, math.pi, false, p.stroke(_c(0xD9333F, k), 4));
    for (var i = 0; i < 6; i++) {
      final v = from + (i + .5) * math.pi / 6;
      p.canvas.drawArc(r, v - .1, .2, false, p.stroke(_c(0xFFE08A, k), 4));
      p.curve([32 + math.cos(v) * 25, 24 + math.sin(v) * 26, 32 + math.cos(v) * 30 + p.sway(6, i * 1.0) * 2, 24 + math.sin(v) * 31, 32 + math.cos(v) * 35, 24 + math.sin(v) * 34 + p.sway(6, i * 1.0) * 2], [_c(0x1F78A8, k), _c(0xF2C04C, k), _c(0xE8588A, k)][i % 3], 2.4);
    }
  }

  if (p.playing) hoop(math.pi);
  p.around(32, 44, () {
    p.rope([43, 52, 57, 52, 59, 38, 53, 32 + p.sway(2.2) * 3], fur, 4.6);
    for (var i = 0; i < 2; i++) {
      p.line(56.4, 47.0 - i * 6, 61.4, 48.0 - i * 7, dark, 1.8);
    }
    p.torso(fur, pale, w: 25);
    p.both((s) {
      p.line(32 + s * 12, 45, 32 + s * 8, 45.6, dark, 1.8);
      p.line(32 + s * 12.4, 49.4, 32 + s * 8.6, 49.4, dark, 1.8);
      p.arm(32 + s * 11, 42, .4 + jump * 1.9, fur, 11);
    });
    p.head(() {
      p.both((s) {
        p.oval(32 + s * 12, 14, 10, 10, fur);
        p.oval(32 + s * 12, 14.6, 5, 5, pale, edge: null);
      });
      p.oval(32, 26, 31, 26, fur);
      p.both((s) {
        p.oval(32 + s * 5, 32.4, 11, 9, pale, edge: null);
        p.line(32 + s * 15, 24, 32 + s * 11, 25, dark, 2);
        p.line(32 + s * 14.6, 28.6, 32 + s * 11, 28.6, dark, 2);
        p.line(32 + s * 4, 14.4, 32 + s * 3, 18.6, dark, 2);
      });
      p.line(32, 13.4, 32, 18.4, dark, 2);
      p.eyes(25.2, 38.8, 23.8, 3);
      p.nose(32, 28.8, 5.4, _c(0xD9606A));
      p.mouth(32, 32, 6.4);
      // Gola de babados.
      for (var i = 0; i < 6; i++) {
        p.oval(20.0 + i * 4.8, 39.6 + (2.5 - (i - 2.5).abs()) * .8, 6, 5, i.isEven ? _white : _c(0x7FC0E0));
      }
    });
  }, dy: -jump * 13, sx: 1 - k * .18, sy: 1 - k * .18, angle: jump * math.sin(p.a * _tau) * .3);
  if (p.playing) hoop(0);
}

// --------------------------------------------------------- Retrô e código

void _petRetrowave(PetPen p) {
  final fur = _c(0x4A3B78), light = _c(0x7A66B8), pink = _c(0xFF77D0), cyan = _c(0x4FE3F2);
  final k = p.hold, drive = math.sin(p.a * _tau * 2) * k;
  p.rope([43, 48, 56, 48, 58, 34, 52, 27 + p.sway(2) * 3], fur, 4.6);
  p.torso(fur, light, w: 25);
  p.blob([19, 42, 26, 38, 29, 40, 27, 54, 19, 54], pink);
  p.blob([45, 42, 38, 38, 35, 40, 37, 54, 45, 54], pink);
  p.head(() {
    p.both((s) {
      p.blob([32 + s * 7, 13, 32 + s * 12, 5, 32 + s * 18, 10, 32 + s * 16, 20], fur);
      p.oval(32 + s * 12.6, 12, 5, 6, pink, edge: null);
    });
    p.oval(32, 24, 30, 25, fur);
    p.oval(32, 31, 15, 9, light, edge: null);
    p.eyes(25.4, 38.6, 23, 3, cyan);
    p.both((s) => p.oval(32 + s * 6.6, 23.2, 2, 3.8, p.blinking ? fur : _ink, edge: null));
    p.nose(32, 28.4, 5.4, pink);
    p.mouth(32, 31, 6);
    // Óculos de lente degradê, que descem da testa.
    final y = 12 + k * 10.6;
    p.box(18, y - 2.6, 28, 3, 1, _ink, edge: null);
    p.both((s) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(32 + s * 7, y + 1.4), width: 12.6, height: 8), const Radius.circular(3));
      p.canvas.drawRRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cyan, pink]).createShader(r.outerRect));
      p.canvas.drawRRect(r, p.stroke(_ink, 1.6));
      p.line(32 + s * 7 - 3, y + 3.4, 32 + s * 7 + 1, y - .6, _white.withValues(alpha: .8), 1.4);
    });
  }, angle: drive * .1);
  if (k > .05) {
    // Volante e faixa da estrada.
    p.around(32, 52, () {
      p.canvas.drawCircle(const Offset(32, 52), 11 * k, p.stroke(_ink, 5));
      p.canvas.drawCircle(const Offset(32, 52), 11 * k, p.stroke(cyan, 2.6));
      p.line(32 - 10 * k, 52, 32 + 10 * k, 52, _ink, 2.6);
      p.oval(32, 52, 6 * k, 6 * k, pink);
      p.both((s) => p.oval(32 + s * 11 * k, 50, 6.4, 6, fur));
    }, angle: drive * .7);
    for (var i = 0; i < 3; i++) {
      final q = (p.a * 5 + i / 3) % 1;
      p.both((s) => p.line(32 + s * (22 + q * 12), 44 + q * 14, 32 + s * (24 + q * 15), 47 + q * 17, pink.withValues(alpha: q * k), 2.2));
    }
  } else {
    p.both((s) => p.arm(32 + s * 11, 42, .3, fur));
  }
}

void _petPolaroid(PetPen p) {
  final fur = _c(0xB08A64), pale = _c(0xF2DFC4), dark = _c(0x5B4232), cam = _c(0xF7F2E6);
  final flash = p.playing && p.a > .22 && p.a < .4 ? math.sin((p.a - .22) / .18 * math.pi) : 0.0;
  final out = p.playing ? ((p.a - .42) / .2).clamp(0.0, 1.0) * (p.a > .85 ? (1 - p.a) / .15 : 1.0) : 0.0;
  p.rope([43, 55, 54, 59, 62, 55], fur, 3);
  p.torso(fur, pale, w: 27);
  p.head(() {
    p.both((s) {
      p.oval(32 + s * 12, 14, 12, 12, fur);
      p.oval(32 + s * 12, 14.6, 7, 7, _c(0xE8A896), edge: null);
    });
    p.oval(32, 27, 32, 26, fur);
    p.blob([21, 32, 25, 27, 32, 26, 39, 27, 43, 32, 38, 38.6, 32, 39.6, 26, 38.6], pale, edge: null);
    p.eyes(24.6, 39.4, 24, 2.7);
    p.nose(32, 28.4, 6.6, dark);
    // O sorriso de sempre.
    p.curve([26, 31.6, 28.6, 34.4, 32, 33, 35.4, 34.4, 38, 31.6], _ink, 1.5);
    if (p.playing) p.blob([28.4, 34.4, 32, 33.6, 35.6, 34.4, 32, 38], _c(0xE8788C));
    p.cheeks(20, 44, 31, _c(0xE88A7A));
  }, angle: p.hold * .1);
  // Câmera instantânea; a foto sai por baixo.
  p.around(32, 50, () {
    if (out > 0) {
      p.box(25.4, 52, 13.2, 13 * out + 2, .8, _white);
      if (out > .6) {
        p.box(27, 55, 10, 8, 0, _c(0xBFE0E8), edge: null);
        p.oval(32, 59, 5, 5, fur, edge: null);
      }
    }
    p.box(20, 43, 24, 14, 3, cam);
    p.box(20, 51, 24, 3, 0, _c(0xE8694A), edge: null);
    p.box(20, 51, 24, 1, 0, _c(0xF7C24A), edge: null);
    p.oval(32, 49, 10, 10, _c(0x34302B));
    p.oval(32, 49, 5.4, 5.4, _c(0x4FA3A5), edge: null);
    p.oval(30.8, 47.6, 1.8, 1.8, _white, edge: null);
    p.box(38, 44.4, 4.6, 3, .6, _c(0xFFF6C4));
  }, dy: -p.hold * 3);
  p.both((s) => p.oval(32 + s * 13, 50 - p.hold * 3, 6.4, 7, fur));
  if (flash > 0) {
    p.glow(40, 42, 34 * flash, _white, flash * 2);
    p.star(40, 42, 13 * flash, _c(0xFFFBE0, flash), points: 8);
  }
}

void _petTypewriter(PetPen p) {
  final a = _c(0x8FB56A), b = _c(0x6E9650), red = _c(0xB4352E), cream = _c(0xF2EBD8);
  final n = p.playing ? (p.a * 26).floor() : 0, k = p.hold;
  // Corpo em segmentos subindo atrás da máquina.
  const seg = [Offset(56, 58), Offset(57, 49), Offset(52, 42), Offset(44, 40), Offset(37, 36)];
  for (final (i, o) in seg.indexed) {
    final w = p.sway(2, i * .9) * 1.4;
    p.curve([o.dx + 3, o.dy, o.dx + 8, o.dy - 3 + w, o.dx + 11, o.dy + w], red, 2);
    p.oval(o.dx, o.dy + w * .4, 14, 13, i.isEven ? a : b);
  }
  // Máquina.
  p.box(8, 38, 30, 6, 2.6, _c(0x33302C));
  p.box(13, 25 - (n % 7) * .7, 20, 15, .6, _white);
  for (var i = 0; i < 3; i++) {
    p.line(15.4, 29.0 + i * 3.4 - (n % 7) * .7, 15.4 + (i == 2 ? (n % 9) * 1.5 : 14), 29.0 + i * 3.4 - (n % 7) * .7, i == 1 ? red : _ink, 1.1);
  }
  p.blob([6, 60, 7, 45, 12, 42, 34, 42, 39, 45, 40, 60], _c(0x4A6B62));
  for (var i = 0; i < 12; i++) {
    final down = p.playing && n * 5 % 12 == i ? 1.0 : 0.0;
    p.oval(12.0 + (i % 6) * 4.6 + (i > 5 ? 1.6 : 0), 49.4 + (i ~/ 6) * 5 + down, 3.8, 3.8, down > 0 ? _c(0xF7C948) : cream);
  }
  // Várias mãozinhas batendo nas teclas.
  for (var i = 0; i < 4; i++) {
    final hit = p.playing ? math.sin(p.a * _tau * 9 + i * 1.7) * 2.4 * k : 0.0;
    p.rope([40, 38.0 + i * 3, 36.0 - i * 5, 42 - hit, 33.0 - i * 6, 47.4 + hit * .6], b, 2.2);
    p.oval(33.0 - i * 6, 48 + hit * .6, 3.6, 3.4, red);
  }
  p.around(34, 24, () {
    p.both((s) => p.curve([36 + s * 4, 14, 36 + s * 8, 6, 36 + s * 14, 5 + p.sway(3, s) * 1.6], red, 1.8));
    p.oval(36, 24, 25, 23, a);
    p.eyes(30, 42, 23.4, 2.7);
    // Óculos redondos.
    p.both((s) => p.ring(36 + s * 6, 23.4, 5, _ink, 1.5));
    p.line(35, 22.6, 37, 22.6, _ink, 1.5);
    p.mouth(36, 29.4, 5);
    p.cheeks(26.4, 45.6, 28.6, _c(0xF28A7A));
    // Boina com lápis.
    p.blob([24, 15, 27, 8, 38, 6, 47, 10, 48, 15, 36, 14], red);
    p.line(37, 7, 38, 3.6, red, 2);
  }, angle: p.beat(6) * .04);
}

void _petBlueprint(PetPen p) {
  final brown = _c(0xC07A44), pale = _c(0xF7E0BC), clay = _c(0xB0683C), dark = _c(0x7A4426);
  // A casinha de barro sobe fiada por fiada.
  final built = p.playing ? ((p.a - .08) / .6).clamp(0.0, 1.0) : 1.0;
  p.line(36, 60, 64, 60, _c(0x7A5A3C), 4);
  p.canvas.save();
  p.canvas.clipRect(Rect.fromLTRB(30, 60 - built * 30, 70, 62));
  p.blob([38, 60, 37, 44, 43, 33, 52, 31, 61, 35, 65, 46, 64, 60], clay);
  for (var i = 0; i < 4; i++) {
    p.curve([39, 54.0 - i * 6, 51, 56.0 - i * 6, 63, 54.0 - i * 6], dark, 1);
  }
  p.blob([47, 60, 46, 50, 50, 43, 55, 45, 57, 52, 56, 60], _c(0x3A2218));
  p.canvas.restore();
  final peck = p.playing ? p.beat(5).abs() : 0.0;
  p.around(22, 56, () {
    p.both((s) {
      p.line(21 + s * 4, 52, 21 + s * 4, 59, dark, 2);
      p.line(21 + s * 4 - 3, 59.4, 21 + s * 4 + 3, 59.4, dark, 1.8);
    });
    p.poly([12, 42, 0, 48 + p.sway(3), 13, 51], brown);
    p.blob([10, 48, 10, 37, 17, 31, 27, 31, 34, 38, 32, 50, 21, 55], brown);
    p.blob([16, 49, 17, 40, 23, 36, 30, 41, 30, 49, 22, 53], pale, edge: null);
    p.around(14, 40, () => p.blob([14, 36, 21, 39, 19, 49, 11, 49], dark), angle: p.sway(2) * .06 + peck * .2);
    p.head(() {
      p.oval(23, 23, 24, 22, brown);
      p.blob([14, 27, 20, 24, 28, 25, 33, 29, 27, 33.6, 18, 33], pale, edge: null);
      p.eye(19, 22, 2.8);
      p.eye(29, 22, 2.8);
      p.poly([26, 25, 36, 27.4, 26, 30], _c(0x4A3428));
      // Capacete de obra.
      p.blob([11, 17, 13, 8, 23, 4.6, 33, 8, 35, 17, 23, 14.6], _c(0xFFC93C));
      p.blob([9.6, 17.4, 23, 14.4, 36.4, 17.4, 23, 18], _c(0xFFC93C));
      p.line(23, 5, 23, 14.6, _c(0xD99A1C), 2);
      if (p.playing && built < 1) p.oval(37, 28.4, 6, 5, clay);
    });
  }, dx: p.hold * 5, angle: peck * .16);
  if (p.playing && built >= 1) p.star(51, 24, 5 * p.hold, _c(0xFFD98A), points: 4, angle: p.a * 4, edge: _ink);
}

// ---------------------------------------------------------------- Simples

void _petWood(PetPen p) {
  final body = _c(0xF7E3BC), head = _c(0xD9883C), dark = _c(0x8A5226), wood = _c(0xC08A54);
  // Afunda num buraco da tora, sai no outro e volta andando.
  final a = p.a;
  final double sink = !p.playing ? 0.0 : a < .3 ? a / .3 : a < .42 ? 1.0 : a < .68 ? 1 - (a - .42) / .26 : 0.0;
  final double dx = !p.playing ? 0.0 : a < .3 ? -10 * math.min(1.0, a * 8) : a < .36 ? -10.0 : a < .8 ? 12.0 : 12 * (1 - (a - .8) / .2);
  p.canvas.save();
  p.canvas.clipRect(const Rect.fromLTRB(-30, -40, 94, 56));
  p.around(32, 40, () {
    p.both((s) {
      for (var i = 0; i < 3; i++) {
        p.line(32 + s * 8, 42.0 + i * 3, 32 + s * (15 + i * .6), 46.0 + i * 3, dark, 2);
      }
    });
    for (var i = 2; i >= 0; i--) {
      p.oval(32, 41.0 + i * 5, 21 - i * 1.0, 12, i.isEven ? body : _c(0xEDCF9C));
    }
    p.head(() {
      p.both((s) {
        for (var i = 0; i < 4; i++) {
          p.oval(32 + s * (6 + i * 2.6), 9.0 - i * 2.2 + p.sway(3, i + s) * .6, 3.2, 3.2, head);
        }
      });
      p.oval(32, 23, 29, 26, head);
      p.eyes(25.4, 38.6, 21.4, 3);
      // Mandíbulas que serram.
      final bite = p.playing ? p.beat(9) * .3 : p.sway(2) * .05;
      p.both((s) => p.around(32 + s * 5, 31, () => p.blob([32 + s * 7, 30, 32 + s * 8, 36, 32 + s * 2, 39.6, 32 + s * 3.4, 35, 32 + s * 3, 30], dark), angle: s * bite));
      p.mouth(32, 28.4, 6);
      p.cheeks(20.8, 43.2, 26.6, _c(0xF7B07A));
    });
  }, dx: dx, dy: sink * 58, angle: p.sway(p.playing ? 12 : 1.6) * .03);
  p.canvas.restore();
  // Tora deitada na frente.
  p.box(0, 50, 64, 12, 4, wood);
  p.oval(60, 56, 7, 12, _c(0xF2D3A0));
  p.oval(60, 56, 3.4, 6, wood, edge: _c(0x9C6A3C));
  p.curve([5, 54, 18, 52.6, 30, 54.6, 44, 53, 54, 54], _c(0x9C6A3C), 1.2);
  p.curve([4, 58.4, 20, 59.6, 36, 57.6, 54, 59], _c(0x9C6A3C), 1.2);
  if (p.playing) {
    for (var i = 0; i < 9; i++) {
      final k = (a * 4 + i / 9) % 1;
      p.oval(32 + dx + (i - 4) * (2 + k * 5), 50 - math.sin(k * math.pi) * 15, 2.8, 2.2, _c(0xB9783C, (1 - k) * p.hold), edge: null);
    }
  }
}

void _petTiles(PetPen p) {
  final silver = _c(0xB4C8DC), dark = _c(0x3F6A9C), pale = _c(0xF4F9FD), blue = _c(0x1F4E9E), sun = _c(0xE0A83A);
  final paint = p.beat(3);
  // Azulejo no cavalete e a flor aparecendo.
  p.box(37, 28, 27, 27, 1.6, _white);
  p.box(39, 30, 23, 23, 0, _white, edge: _c(0x7FA8DC));
  final shown = p.playing ? (p.a / .7).clamp(0.0, 1.0) : 1.0;
  for (var i = 0; i < 8; i++) {
    if (shown * 8 <= i) continue;
    final v = i * _tau / 8;
    p.oval(50.5 + math.cos(v) * 6.6, 41.5 + math.sin(v) * 6.6, 6, 3.4, i.isEven ? blue : _c(0x7FA8DC), edge: null, angle: v);
  }
  if (shown > .95) p.oval(50.5, 41.5, 5, 5, sun, edge: null);
  for (final (x, y) in [(40.6, 31.6), (60.4, 31.6), (40.6, 51.4), (60.4, 51.4)]) {
    p.oval(x, y, 2.4, 2.4, blue, edge: null);
  }
  p.around(20, 40, () {
    // Sardinha de pé, com rabo no chão.
    p.poly([13, 55, 7, 63, 18, 59, 29, 63, 24, 54], dark);
    p.blob([8, 40, 9, 22, 19, 8, 30, 21, 32, 40, 25, 57, 14, 57], silver);
    p.blob([20, 10, 30, 21, 32, 40, 25, 57, 23, 40], dark, edge: null);
    p.blob([10, 40, 11, 32, 18, 32, 21, 42, 17, 55, 13, 52], pale, edge: null);
    for (var i = 0; i < 4; i++) {
      p.oval(26.6 - i * .6, 34.0 + i * 5, 2.4, 2.4, _ink, edge: null);
    }
    p.canvas.drawArc(const Rect.fromLTWH(10, 24, 20, 12), .2, 2.7, false, p.stroke(dark, 1.4));
    p.eye(14, 21.6, 3);
    p.eye(25, 21.6, 3);
    p.mouth(19, 26, 5.4);
    p.cheeks(11.4, 28, 26.4, _c(0xF7A0A8));
    p.poly([19, 8, 22, 1, 27, 6, 24, 13], dark);
    p.around(9, 40, () => p.blob([10, 36, 2, 40, 3, 46, 10, 45], dark), angle: p.sway(2) * .2);
  }, angle: p.sway(1.6) * .03 + paint * .05);
  // Pincel.
  p.around(31, 42, () {
    p.line(29, 45, 41, 38, _ink, 3.2);
    p.line(29, 45, 41, 38, _c(0xC98A4C), 1.8);
    p.blob([40, 36.6, 46, 34.4, 42, 40], blue);
    p.blob([26, 40, 33, 41, 33, 48, 26, 48], dark);
  }, angle: paint * .4, dx: p.hold * 4);
}

void _petPitch(PetPen p) {
  final dark = _c(0x3A3C5C), mid = _c(0x5C5F8A), light = _c(0xA9B4FF);
  // Se desfaz em fumaça e se junta de novo.
  final gone = p.playing ? math.sin(p.a * math.pi) : 0.0, k = 1 - gone * .9;
  for (var i = 0; i < 14 && p.playing; i++) {
    final v = i * 2.4 + p.time * .5, r = 10 + gone * (12 + i * 1.5), w = 15 - gone * 5;
    p.glow(32 + math.cos(v) * r, 38 - gone * 12 + math.sin(v) * r * .7, w, i.isEven ? mid : light, .9);
  }
  p.around(32, 42, () {
    // Bolinha de sombra: orelhas de dobra, pezinhos e rabo enrolado.
    p.rope([44, 50, 57, 53, 60, 42, 53, 40 + p.sway(2) * 2], dark, 5);
    p.both((s) {
      p.oval(32 + s * 8, 57.4, 11, 5.4, mid, edge: light);
      p.blob([32 + s * 6, 20, 32 + s * 12, 8, 32 + s * 20, 11 + p.sway(2, s), 32 + s * 17, 25], dark, edge: light);
    });
    p.blob([12, 40, 15, 24, 32, 15, 49, 24, 52, 40, 46, 54, 32, 58, 18, 54], dark, edge: light);
    p.blob([18, 33, 21, 25, 30, 20, 26, 27, 21, 36], mid, edge: null);
  }, sx: k, sy: k);
  // Os olhos continuam acesos mesmo na fumaça.
  final up = -gone * 9;
  p.glow(25, 35 + up, 13, light, .7);
  p.glow(39, 35 + up, 13, light, .7);
  p.eyes(25, 39, 35 + up, 4.2, _c(0xEEF0FF));
  if (!p.blinking) {
    p.both((s) => p.oval(32 + s * 7, 35.8 + up, 3.6, 5, _c(0x1A1B30), edge: null));
  }
  if (gone < .5) {
    p.canvas.drawArc(Rect.fromCenter(center: Offset(32, 43 + up), width: 7, height: 5.6), .2, 2.7, false, p.stroke(light, 1.6));
    p.cheeks(18.6, 45.4, 42 + up, _c(0xF29AC0));
  }
  p.star(52, 12 + p.sway(1.6) * 1.6 - gone * 4, 3.4, light, points: 4, angle: p.time * .6);
}
