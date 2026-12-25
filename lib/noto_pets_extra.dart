part of 'noto_pets.dart';

/// Pets dos temas da 4.17, com o mesmo lápis dos outros.

/// Chá da Tarde: pintinho que mora na xícara.
void _teaChick(PetPen p) {
  const down = Color(0xFFFFD95A), wing = Color(0xFFF7BE3A), beak = Color(0xFFF58A2E);
  const cup = Color(0xFFF2A7B2), rim = Color(0xFFFFF4EF);
  final up = p.hold, flap = math.sin(p.a * _tau * 7) * up;
  p.oval(32, 57.4, 48, 5, rim);
  p.around(32, 46, () {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 14.6, 34, 7, 12, wing, angle: -s * (.3 + flap * .7 + up * .5));
    }
    p.oval(32, 36, 27, 26, down);
    p.head(() {
      p.oval(32, 24, 25, 23, down);
      for (var i = -1; i <= 1; i++) {
        p.tube(
            Path()
              ..moveTo(32 + i * 1.6, 13)
              ..quadraticBezierTo(32 + i * 3, 9, 32 + i * 5 + p.sway(4, i * 1.0), 7.6),
            wing,
            1.6);
      }
      p.eyes(26, 38, 23, 2.6);
      final open = p.playing ? math.sin(p.a * _tau * 3).abs() * 3 * up : 0.0;
      p.poly([28.6, 27, 35.4, 27, 32, 31], beak);
      if (open > .6) p.poly([29.6, 29, 34.4, 29, 32, 30 + open], const Color(0xFFD96A20));
      p.cheeks(22.6, 41.4, 28, const Color(0xFFFF9B7A));
    }, angle: flap * .1);
  }, dy: 3 - up * 9 + flap.abs() * 1.4);
  // Xícara na frente: ele aparece e se esconde.
  p.ring(52, 45, 4.6, _ink, 4.6);
  p.ring(52, 45, 4.6, cup, 2.4);
  p.shape(
      Path()
        ..moveTo(13, 40)
        ..lineTo(51, 40)
        ..quadraticBezierTo(50, 57, 32, 57)
        ..quadraticBezierTo(14, 57, 13, 40),
      cup);
  p.line(14, 42.6, 50, 42.6, rim, 1.8);
  for (var i = 0; i < 5; i++) {
    p.oval(32 + math.cos(i * _tau / 5) * 3.4, 49 + math.sin(i * _tau / 5) * 3.4, 3.4, 3.4, rim, edge: null);
  }
  p.oval(32, 49, 3, 3, const Color(0xFFF4C36A), edge: null);
  if (up > .2) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 2 + i / 6) % 1, d = i.isEven ? 1.0 : -1.0;
      p.oval(32 + d * (19 + k * 10), 36 - math.sin(k * math.pi) * (8 + i) + k * 10, 3 * (1 - k) + 1, 4 * (1 - k) + 1, const Color(0xFFB8703F), edge: null);
    }
  }
}

/// Tricô: chinchila que tricota um cachecol.
void _chinchilla(PetPen p) {
  const fur = Color(0xFFA9A6BC), light = Color(0xFFEFEAF5), pink = Color(0xFFF7B5C2);
  const wool = Color(0xFFFFB7A0), mint = Color(0xFF9FD8CB);
  final work = p.hold, tick = math.sin(p.a * _tau * 9) * work;
  // Rabo peludo.
  for (var i = 0; i < 6; i++) {
    final k = i / 5;
    p.oval(45 + math.sin(k * 2.4) * 11 + p.sway(2) * k * 2, 53 - k * 25, 10 + (i.isEven ? 1.4 : 0), 10, i.isEven ? fur : const Color(0xFF8E8AA6));
  }
  p.torso(fur, light, w: 28);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 13, 14, 15, 17, fur, angle: s * .3);
      p.oval(32 + s * 13, 15, 9, 11, pink, edge: null, angle: s * .3);
    }
    p.oval(32, 27, 30, 23, fur);
    p.oval(32, 32, 16, 10, light, edge: null);
    p.eyes(24.4, 39.6, 26, 2.9);
    p.oval(32, 29.4, 4, 2.6, const Color(0xFFD9788A), edge: null);
    p.mouth(32, 31.6, 4.4);
    p.cheeks(20.6, 43.4, 31, pink);
    for (final s in [-1.0, 1.0]) {
      p.line(32 + s * 9, 31, 32 + s * 17, 29.6, light, .9);
      p.line(32 + s * 9, 33, 32 + s * 17, 34, light, .9);
    }
  }, angle: tick * .03);
  // Cachecol que cresce ponto a ponto.
  final len = 8.0 + 9 * (p.playing ? p.a : 0) * (work > 0 ? 1 : 0);
  p.box(25, 47, 14, len, 1, wool);
  for (var i = 0; i < 2; i++) {
    if (len > 5 + i * 5) p.box(25.6, 49.4 + i * 5, 12.8, 2, 0, mint, edge: null);
  }
  for (final s in [-1.0, 1.0]) {
    p.around(32 + s * 8, 47, () {
      p.line(32 + s * 13, 41, 32 - s * 6, 48.4, _ink, 3.4);
      p.line(32 + s * 13, 41, 32 - s * 6, 48.4, const Color(0xFFF2DDB4), 1.8);
      p.oval(32 + s * 13.4, 40.8, 3.6, 3.6, const Color(0xFFFF8FA3));
    }, angle: s * (.1 + tick * .22));
    p.oval(32 + s * 9, 46.6 + tick * s, 7, 6, fur);
  }
}

/// Algodão-doce: poodle que é quase um algodão-doce.
void _poodle(PetPen p) {
  const fluff = Color(0xFFFFB3D6), skin = Color(0xFFFFE3EF), blue = Color(0xFF9FD6FA);
  final puff = 1 + p.hold * .28, spin = p.playing ? math.sin(p.a * _tau * 3) * .1 : 0.0;
  void cloud(double x, double y, double r, Color c) {
    final path = Path();
    for (var i = 0; i <= 72; i++) {
      final v = i / 72 * _tau, k = r * (1 + .1 * math.cos(v * 8 + p.time * .6).abs());
      final at = Offset(x + math.cos(v) * k, y + math.sin(v) * k);
      i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    p.shape(path..close(), c);
  }

  final wag = p.sway(5) * 2 + p.sway(14) * 2 * p.hold;
  p.tube(
      Path()
        ..moveTo(44, 48)
        ..quadraticBezierTo(51, 45, 52 + wag, 38),
      skin,
      2.6);
  cloud(52 + wag, 35, 5 * puff, fluff);
  for (final x in [24.0, 40.0]) {
    p.box(x - 2, 48, 4, 8, 1, skin);
    cloud(x, 56, 4, fluff);
  }
  cloud(32, 46, 10.4 * (1 + p.hold * .08), fluff);
  p.head(() {
    p.oval(32, 27, 22, 19, skin);
    cloud(32, 15.4, 9.4 * puff, p.hold > .5 ? blue : fluff);
    for (final s in [-1.0, 1.0]) {
      p.around(32 + s * 11, 22, () => cloud(32 + s * 14, 29, 6.2 * puff, p.hold > .5 ? blue : fluff), angle: -s * p.hold * .5 + p.sway(3) * .05);
    }
    p.eyes(27, 37, 25.4, 2.4);
    p.oval(32, 29, 5, 3.6, _ink, edge: null);
    p.mouth(32, 31.4, 5);
    p.cheeks(23.6, 40.4, 30, const Color(0xFFFF7FAE));
    p.poly([32, 38, 27, 35.4, 27, 41], blue);
    p.poly([32, 38, 37, 35.4, 37, 41], blue);
    p.oval(32, 38, 3.6, 3.6, const Color(0xFFFFD98A));
  }, angle: spin);
  if (p.hold > .2) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 2 + i / 6) % 1, v = i * _tau / 6 + p.a * 2;
      p.star(32 + math.cos(v) * (16 + k * 14), 26 + math.sin(v) * (16 + k * 12), 2.8 * (1 - k) + .6, (i.isEven ? blue : const Color(0xFFFFD98A)).withValues(alpha: 1 - k * .8), angle: k * 4);
    }
  }
}

/// Cachoeira: lontra boiando com a pedrinha preferida.
void _otter(PetPen p) {
  const fur = Color(0xFF8A6248), light = Color(0xFFF0D9BC), water = Color(0xFF6FD0D2);
  final bob = p.sway(2) * 1.2, lift = p.hump;
  p.around(32, 46, () {
    p.around(52, 46, () => p.oval(56, 45, 15, 6, fur, angle: -.3), angle: p.sway(3) * .16);
    p.oval(36, 45, 38, 19, fur);
    p.oval(38, 41.6, 28, 11, light, edge: null);
    for (final d in [-3.0, 4.0]) {
      p.oval(52 + d * .4, 37.4 + d * .3, 6.6, 5, fur, angle: -.6 + math.sin(p.a * _tau * 5) * .3 * p.hold);
    }
    p.around(18, 40, () {
      p.oval(10.6, 25.4, 6.4, 6.4, fur);
      p.oval(27.4, 25.4, 6.4, 6.4, fur);
      p.oval(19, 33, 23, 21, fur);
      p.oval(19, 36.6, 15, 11, light, edge: null);
      p.eyes(13.6, 24.4, 31, 2.4);
      p.oval(19, 33.6, 5, 3.4, _ink, edge: null);
      p.mouth(19, 36.2, 5);
      p.cheeks(10.6, 27.4, 35.4, const Color(0xFFFF9B8A));
      for (final s in [-1.0, 1.0]) {
        p.line(19 + s * 5, 36, 19 + s * 11, 35, light, .9);
        p.line(19 + s * 5, 37.8, 19 + s * 11, 38.6, light, .9);
      }
    }, angle: p.sway(1.6) * .04 - lift * .08);
    // A pedrinha sobe girando e volta para as patas.
    final at = Offset(38, 36 - lift * 27);
    p.around(at.dx, at.dy, () {
      p.oval(at.dx, at.dy, 10, 7.6, const Color(0xFF9FB3BA));
      p.oval(at.dx - 1.6, at.dy - 1.4, 3.6, 1.8, _white.withValues(alpha: .7), edge: null);
    }, angle: p.a * _tau * 2);
    p.around(33, 42, () => p.oval(33, 39, 5.4, 9, fur, angle: .4), angle: -lift * .5);
    p.around(43, 42, () => p.oval(43, 39, 5.4, 9, fur, angle: -.4), angle: lift * .5);
  }, dy: bob, angle: p.sway(1.4) * .03);
  final wave = Path()..moveTo(2, 60);
  for (var i = 0; i <= 30; i++) {
    wave.lineTo(2 + i * 2.0, 51.4 + math.sin(i * .62 + p.time * 2.4) * 1.5);
  }
  p.shape(
      wave
        ..lineTo(62, 60)
        ..close(),
      water,
      edge: const Color(0xFF2F8587));
  p.line(12, 56, 24, 56, _white.withValues(alpha: .7), 1.3);
  p.line(36, 57.4, 50, 57.4, _white.withValues(alpha: .7), 1.3);
}

/// Bambuzal: panda-vermelho que sobe na vara.
void _redPanda(PetPen p) {
  const fur = Color(0xFFD9673A), dark = Color(0xFF4A2A26), light = Color(0xFFFFF0E0);
  const cane = Color(0xFF6FA84F), joint = Color(0xFF4F8C3E);
  final climb = p.hump * 13, reach = math.sin(p.a * _tau * 4) * p.hold;
  p.box(44, -2, 7, 61, 2, cane);
  for (final y in [8.0, 24.0, 40.0, 55.0]) {
    p.box(43, y, 9, 2.6, 1, joint);
  }
  p.leaf(57, 11 + p.sway(2), 1.1, joint, angle: .4);
  p.leaf(38, 5 - p.sway(2), .9, joint, angle: 2.6);
  p.around(32, 57, () {
    // Rabo em anéis.
    for (var i = 0; i < 6; i++) {
      final k = i / 5;
      p.oval(20 - math.sin(k * 2.2) * 11 + p.sway(2.2) * k * 2, 53 - k * 20, 10, 9, i.isEven ? fur : const Color(0xFFF2B27C));
    }
    p.oval(32, 47, 23, 21, fur);
    p.oval(32, 49, 13, 13, dark, edge: null);
    p.oval(26, 57, 9, 5, dark);
    p.oval(38, 57, 9, 5, dark);
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.poly([32 + s * 5, 16, 32 + s * 15, 8.6, 32 + s * 15.4, 21], fur);
        p.poly([32 + s * 8, 16.4, 32 + s * 13.4, 12.4, 32 + s * 13.4, 19], light, edge: null);
      }
      p.oval(32, 26, 29, 23, fur);
      for (final s in [-1.0, 1.0]) {
        p.oval(32 + s * 9.4, 28.6, 8, 11, light, edge: null, angle: s * .4);
        p.oval(32 + s * 6, 18.6, 5, 3.6, light, edge: null);
      }
      p.oval(32, 31.4, 13, 9, light, edge: null);
      p.eyes(26, 38, 25.4, 2.5);
      p.oval(32, 29, 4.6, 3.2, _ink, edge: null);
      p.mouth(32, 31.4, 4.6);
      p.cheeks(22, 42, 31.4, const Color(0xFFFFA58A));
    }, angle: p.hold * .1);
    p.arm(23, 44, .3 + p.hold * .5, dark, 10);
    p.around(41, 42, () => p.oval(45, 41, 11, 6, dark), angle: -.3 - reach * .3);
  }, dy: -climb);
  if (p.hold > .3) {
    for (var i = 0; i < 4; i++) {
      final k = (p.a * 2 + i / 4) % 1;
      p.leaf(12.0 + i * 14, 4 + k * 42, .6 * (1 - k * .5), cane, angle: k * 6 + i);
    }
  }
}

/// Recife: cavalo-marinho que solta bolhas.
void _seahorse(PetPen p) {
  const body = Color(0xFFFFB454), light = Color(0xFFFFE2AE), fin = Color(0xFFFF7F6E);
  final curl = p.hold, swim = p.sway(2.4);
  p.around(32, 32, () {
    // Rabo que enrola e desenrola.
    p.tube(
        Path()
          ..moveTo(34, 43)
          ..cubicTo(37, 51, 33, 58, 26, 57)
          ..cubicTo(18, 56, 18 - curl * 4, 47 - curl * 2, 25, 47)
          ..cubicTo(29, 47, 29, 52.6, 25.4, 52),
        body,
        4.4);
    p.around(41, 36, () => p.shape(
        Path()
          ..moveTo(40, 30)
          ..quadraticBezierTo(52, 28, 51, 36)
          ..quadraticBezierTo(52, 43, 40, 42),
        fin), angle: math.sin(p.time * 11) * .14);
    p.oval(34, 36, 18, 23, body);
    p.oval(31.4, 37, 10, 17, light, edge: null);
    for (var i = 0; i < 4; i++) {
      p.line(27.4, 31.4 + i * 4, 35, 31 + i * 4, const Color(0xFFE59A3B), 1.1);
    }
    p.head(() {
      for (var i = 0; i < 4; i++) {
        p.poly([31.0 + i * 4, 11 + i * 1.6, 34 + i * 4, 4.6 + i * 2.4, 36.6 + i * 3.4, 13 + i * 2], fin);
      }
      p.shape(
          Path()
            ..moveTo(26, 21)
            ..lineTo(12, 23.4)
            ..quadraticBezierTo(8.6, 26.6, 12, 29)
            ..lineTo(26, 29),
          body);
      p.oval(33, 21, 22, 20, body);
      p.oval(11.6, 26, 3, 4.6, fin, edge: null);
      p.eye(28.4, 19.6, 3);
      p.oval(35, 26, 5.4, 3.4, const Color(0xFFFF8F7E), edge: null);
    }, angle: swim * .05 - curl * .1);
  }, dy: swim * 1.2, angle: math.sin(p.a * _tau * 2) * .16 * curl);
  final n = p.playing ? 6 : 2;
  for (var i = 0; i < n; i++) {
    final k = p.playing ? (p.a * 2 + i / n) % 1 : (p.time * .24 + i / n) % 1;
    p.bubble(9 + math.sin(k * 7 + i) * 3.4, 25 - k * 23, 1.4 + k * 2 + i % 2);
  }
}

/// Eclipse: mariposa que dança em volta da luz.
void _moth(PetPen p) {
  const fuzz = Color(0xFFF1DEC4), wing = Color(0xFFC99A6B), dark = Color(0xFF6B4530), glow = Color(0xFFFFB259);
  final flap = p.sleep > .5 ? .9 : .78 + .22 * math.sin(p.time * (8 + 8 * p.hold));
  final v = p.a * _tau, dx = math.sin(v) * 9 * p.hold, dy = (math.cos(v) - 1) * 4 * p.hold;
  // O sol pequenininho, com a lua passando na frente.
  final sun = const Offset(53, 10);
  p.oval(sun.dx, sun.dy, 15 + p.hold * 5, 15 + p.hold * 5, glow.withValues(alpha: .35), edge: null);
  p.oval(sun.dx, sun.dy, 10, 10, const Color(0xFFFFE3A1), edge: null);
  p.oval(sun.dx + 5 - p.hold * 5, sun.dy - 1 + p.hold, 9, 9, const Color(0xFF2A1D38), edge: null);
  p.around(30, 36, () {
    for (final s in [-1.0, 1.0]) {
      p.around(30, 38, () {
        p.shape(
            Path()
              ..moveTo(30, 38)
              ..cubicTo(30 + s * 8, 14, 30 + s * 29, 12, 30 + s * 27, 27)
              ..cubicTo(30 + s * 26, 38, 30 + s * 14, 42, 30, 40),
            wing);
        p.shape(
            Path()
              ..moveTo(30, 40)
              ..cubicTo(30 + s * 12, 40, 30 + s * 23, 44, 30 + s * 18, 54)
              ..cubicTo(30 + s * 13, 60, 30 + s * 4, 52, 30, 44),
            const Color(0xFFB07F56));
        p.oval(30 + s * 18, 26, 8, 8, dark, edge: null);
        p.oval(30 + s * 18, 26, 4.4, 4.4, glow, edge: null);
        p.oval(30 + s * 13, 49, 4, 4, const Color(0xFFF1DEC4), edge: null);
      }, sx: flap);
    }
    p.oval(30, 44, 12, 21, fuzz);
    for (final y in [43.0, 47.0, 51.0]) {
      p.line(26, y, 34, y, wing, 1.5);
    }
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.tube(
            Path()
              ..moveTo(30 + s * 4, 21)
              ..quadraticBezierTo(30 + s * 6, 12, 30 + s * 13, 9 + p.sway(3)),
            dark,
            1.4);
        for (var i = 0; i < 3; i++) {
          p.line(30 + s * (6 + i * 2.4), 15.4 - i * 2, 30 + s * (9 + i * 2.4), 16.6 - i * 1.6, dark, 1.2);
        }
      }
      p.oval(30, 36.6, 20, 8, const Color(0xFFFFF4E4));
      p.oval(30, 28, 21, 18, fuzz);
      p.eyes(25, 35, 27, 3);
      p.mouth(30, 30.4, 4);
      p.cheeks(21.8, 38.2, 31, const Color(0xFFFF9B7A));
    });
  }, dx: dx, dy: dy, angle: math.sin(v) * .14 * p.hold);
}

/// Meteoros: gambá que apanha a estrela cadente.
void _possum(PetPen p) {
  const fur = Color(0xFF8C93A8), face = Color(0xFFF7F4FA), dark = Color(0xFF3F4358), pink = Color(0xFFF7A9B8);
  final grab = p.hold;
  p.tube(
      Path()
        ..moveTo(43, 54)
        ..cubicTo(58, 58, 61, 44, 53 + p.sway(2) * 2, 40)
        ..cubicTo(49, 38, 47, 43, 51, 45),
      pink,
      2.6);
  p.torso(fur, face, w: 24);
  p.arm(23, 45, .4 + grab * 1.9, dark, 11);
  p.arm(41, 45, .4 + grab * 1.9, dark, 11);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 12, 14, 11, 12, dark);
      p.oval(32 + s * 12, 14.6, 6, 7, pink, edge: null);
    }
    p.shape(
        Path()
          ..moveTo(18, 22)
          ..cubicTo(19, 9, 45, 9, 46, 22)
          ..cubicTo(46, 31, 38, 38, 32, 39)
          ..cubicTo(26, 38, 18, 31, 18, 22),
        face);
    p.shape(
        Path()
          ..moveTo(27, 12.4)
          ..quadraticBezierTo(32, 10.6, 37, 12.4)
          ..lineTo(32, 22),
        fur,
        edge: null);
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 6.6, 23.6, 8.6, 9, dark.withValues(alpha: .35), edge: null);
    }
    p.eyes(25.6, 38.4, 23.4, 2.7);
    p.oval(32, 32.6, 5.4, 4, pink);
    p.mouth(32, 35, 4);
    p.cheeks(22.6, 41.4, 29, pink);
  }, angle: p.sway(1.7) * .04, dy: -grab);
  // A estrela cai do canto, ele segura e ela brilha.
  final k = p.playing ? (p.a / .3).clamp(0.0, 1.0) : 0.0;
  if (p.playing) {
    final at = Offset.lerp(const Offset(62, -8), const Offset(32, 6), Curves.easeIn.transform(k))!;
    final fade = p.a > .86 ? (1 - p.a) / .14 : 1.0;
    if (k < 1) p.line(at.dx, at.dy, at.dx + 13, at.dy - 7, const Color(0xFFBFE0FF), 2.6);
    p.oval(at.dx, at.dy, 15 + math.sin(p.a * _tau * 5) * 2, 15 + math.sin(p.a * _tau * 5) * 2, const Color(0xFFFFE9A8).withValues(alpha: .4 * fade), edge: null);
    p.star(at.dx, at.dy, 6.4, const Color(0xFFFFE07A).withValues(alpha: fade), angle: p.a * 3, edge: _ink.withValues(alpha: fade));
  }
}

/// Neblina: garça de um pé só, que troca de pé.
void _heron(PetPen p) {
  const white = Color(0xFFF7FAFB), grey = Color(0xFF9DB0B8), beak = Color(0xFFF2A83B), leg = Color(0xFF566A73);
  final flap = p.hold * (.6 + .4 * math.sin(p.a * _tau * 5));
  p.line(31, 44, 30.6, 58, leg, 2.2);
  p.line(27, 58, 34.6, 58, leg, 2);
  // A outra perna fica dobrada; na dança, chuta para a frente.
  p.around(35, 45, () {
    p.line(35, 45, 40, 50, leg, 2.2);
    p.line(40, 50, 35, 53.4, leg, 2.2);
  }, angle: -p.hump * .9);
  p.around(31, 46, () {
    p.poly([14, 40, 4, 46, 17, 47], grey);
    p.oval(28, 40, 29, 17, white);
    p.around(29, 37, () {
      p.shape(
          Path()
            ..moveTo(33, 35)
            ..cubicTo(26, 30, 12, 34, 8, 44)
            ..cubicTo(16, 48, 28, 47, 33, 42),
          grey);
      for (final d in [0.0, 4.0]) {
        p.line(14 + d, 43 - d * .3, 25 + d, 40 - d * .3, leg, 1.1);
      }
    }, angle: flap * 1.1);
    p.tube(
        Path()
          ..moveTo(38, 38)
          ..cubicTo(50, 34, 32, 26, 40 + p.sway(1.4), 17),
        white,
        5.4);
    p.around(40, 17, () {
      p.poly([45, 13.4, 62, 17.4, 45, 19.4], beak);
      p.line(46, 16.8, 58, 17.4, const Color(0xFFC67E1E), 1);
      p.oval(40, 15, 14, 12.6, white);
      p.shape(
          Path()
            ..moveTo(38, 9.6)
            ..quadraticBezierTo(27, 8.6, 21, 14 + p.sway(3) * 1.4)
            ..quadraticBezierTo(29, 12.4, 36, 14),
          leg);
      p.eye(42, 14.4, 2.3);
      p.oval(41, 18.6, 4, 2.4, const Color(0xFFFFB3A3), edge: null);
    }, angle: p.sway(1.4) * .05 + p.hump * -.14);
  }, angle: p.sway(1.2) * .025 + math.sin(p.a * _tau * 2) * .06 * p.hold);
}

/// Museu: gorila vigia com a lanterna.
void _gorilla(PetPen p) {
  const fur = Color(0xFF4C4A5E), face = Color(0xFFB9A79C), cap = Color(0xFF2F4B7C), gold = Color(0xFFF0C26E);
  final aim = p.playing ? math.sin(p.a * _tau) * .5 * p.hold : 0.0;
  if (p.hold > .05) {
    p.around(48, 45, () {
      p.canvas.drawPath(
          Path()
            ..moveTo(52, 43)
            ..lineTo(69, 35)
            ..lineTo(69, 56)
            ..lineTo(52, 48)
            ..close(),
          p.fill(const Color(0xFFFFF0A8).withValues(alpha: .5 * p.hold)));
    }, angle: aim - .3);
  }
  p.oval(32, 47, 30, 23, fur);
  p.oval(32, 49, 17, 15, const Color(0xFF6B687F), edge: null);
  p.oval(24, 57, 12, 6, fur);
  p.oval(40, 57, 12, 6, fur);
  p.around(19, 40, () => p.oval(16, 48, 9.6, 19, fur), angle: .1 + p.sway(1.8) * .03);
  p.head(() {
    p.oval(32, 24, 29, 26, fur);
    p.oval(17.6, 26, 6, 7, face);
    p.oval(46.4, 26, 6, 7, face);
    p.oval(27, 23.4, 12, 11, face, edge: null);
    p.oval(37, 23.4, 12, 11, face, edge: null);
    p.oval(32, 31, 19, 12, face, edge: null);
    p.eyes(27, 37, 24, 2.4);
    p.oval(30, 28.4, 2, 1.6, _ink, edge: null);
    p.oval(34, 28.4, 2, 1.6, _ink, edge: null);
    p.mouth(32, 31.4, 7);
    p.cheeks(23, 41, 30.4, const Color(0xFFE88F80));
    // Quepe de vigia.
    p.shape(
        Path()
          ..moveTo(18, 14)
          ..quadraticBezierTo(17, 4, 32, 4)
          ..quadraticBezierTo(47, 4, 46, 14),
        cap);
    p.box(18.4, 12, 27.2, 4, 1.2, const Color(0xFF22375C));
    p.shape(
        Path()
          ..moveTo(22, 16)
          ..quadraticBezierTo(32, 21, 42, 16),
        const Color(0xFF22375C));
    p.star(32, 8.6, 3, gold);
  }, angle: aim * .16);
  p.around(45, 40, () {
    p.oval(47, 44.6, 9.6, 13, fur);
    p.around(48, 47, () {
      p.box(46, 43.4, 11, 5.2, 1.6, const Color(0xFFD9503F));
      p.poly([57, 42, 61, 41, 61, 51, 57, 50], gold);
    }, angle: aim - .3);
  });
}

/// Feira Livre: quati que pega a banana e disfarça.
void _coati(PetPen p) {
  const fur = Color(0xFFB0703F), dark = Color(0xFF50301F), light = Color(0xFFFBE3C2), banana = Color(0xFFFFD34D);
  final got = p.hold;
  // Rabo comprido listrado, sempre em pé.
  for (var i = 0; i < 9; i++) {
    final k = i / 8;
    p.oval(17 - k * 7 + math.sin(p.time * 2 + k * 3) * 3 * k, 52 - k * 46, 7.4 - k * 2.4, 7, i.isEven ? fur : dark);
  }
  p.torso(fur, light, w: 23);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(33 + s * 10.6, 15, 8, 8, dark);
      p.oval(33 + s * 10.6, 15.6, 4.4, 4.4, light, edge: null);
    }
    p.oval(33, 24, 26, 21, fur);
    for (final s in [-1.0, 1.0]) {
      p.oval(33 + s * 6.4, 23, 9.6, 9, dark, edge: null, angle: s * .3);
      p.oval(33 + s * 6.4, 17.6, 4.4, 2.6, light, edge: null);
    }
    // Focinho comprido e arrebitado.
    final sniff = math.sin(p.time * 7) * (p.sleep > .5 ? 0 : .7);
    p.shape(
        Path()
          ..moveTo(27, 27)
          ..quadraticBezierTo(33, 23, 39, 27)
          ..quadraticBezierTo(40, 34, 36, 35 + sniff)
          ..lineTo(30, 35 + sniff)
          ..quadraticBezierTo(26, 34, 27, 27),
        light);
    p.oval(33, 34 + sniff, 7, 4.6, _ink, edge: null);
    p.oval(32, 33 + sniff, 2, 1.2, _white.withValues(alpha: .7), edge: null);
    if (p.blinking) {
      for (final s in [-1.0, 1.0]) {
        p.line(33 + s * 6 - 2, 23, 33 + s * 6 + 2, 23, _white, 1.5);
      }
    } else {
      // Na hora da banana, os olhos fogem para o lado.
      final look = got * 1.4 * math.sin(p.a * _tau * 2);
      for (final s in [-1.0, 1.0]) {
        p.oval(33 + s * 6, 23, 5, 5.6, _white, edge: null);
        p.oval(33 + s * 6 + look, 23, 2.8, 3.4, _ink, edge: null);
      }
    }
  }, angle: got * math.sin(p.a * _tau * 2) * .08);
  void fruit(double x, double y, double angle) => p.around(x, y, () {
        p.shape(
            Path()
              ..moveTo(x - 8, y - 5)
              ..quadraticBezierTo(x - 5, y + 6, x + 8, y + 3)
              ..quadraticBezierTo(x + 9, y, x + 6, y - 1)
              ..quadraticBezierTo(x - 1, y + 1, x - 4, y - 6)
              ..close(),
            banana);
        p.box(x - 8.4, y - 7.4, 3.6, 3, .8, dark, edge: null);
      }, angle: angle);

  final at = p.toss(const Offset(52, 53), const Offset(33, 45));
  if (!p.playing) {
    fruit(52, 53, .1);
    fruit(55, 49.4, -.3);
  } else {
    fruit(55, 52, -.2);
    fruit(at.dx, at.dy, got * .5);
  }
  p.arm(24, 44, .3 - got * .9, dark, 10);
  p.arm(41, 44, .5 - got * 1.1, dark, 10);
  if (got > .5) {
    // Assobio de quem não fez nada.
    final k = (p.a * 3) % 1;
    final c = const Color(0xFFE8503A).withValues(alpha: 1 - k);
    p.oval(52 + k * 5, 22 - k * 14, 4, 3.2, c, edge: null);
    p.line(53.6 + k * 5, 22 - k * 14, 53.6 + k * 5, 15.6 - k * 14, c, 1.4);
  }
}

/// Castelo: bode cavaleiro de armadura.
void _goat(PetPen p) {
  const fur = Color(0xFFF6F1E8), horn = Color(0xFFC9A877), steel = Color(0xFFB9C4DA), red = Color(0xFFC2486B), gold = Color(0xFFFFD27A);
  final raise = p.hold;
  // Capa.
  p.shape(
      Path()
        ..moveTo(23, 37)
        ..quadraticBezierTo(8 + p.sway(2) * 2 - raise * 3, 48, 13 + p.sway(2) * 2, 58)
        ..lineTo(46, 58)
        ..quadraticBezierTo(48, 46, 41, 37),
      red);
  p.torso(steel, const Color(0xFFDCE4F2), w: 23);
  p.line(32, 41, 32, 54, const Color(0xFF8692AE), 1.3);
  p.box(22, 50, 20, 3.4, 1, const Color(0xFF7A5230));
  p.box(29.6, 49, 4.8, 5.4, 1, gold);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.tube(
          Path()
            ..moveTo(32 + s * 6, 14)
            ..cubicTo(32 + s * 8, 2, 32 + s * 19, 3, 32 + s * 17, 13),
          horn,
          4);
      p.oval(32 + s * 15.4, 22, 12, 6, fur, angle: s * (.35 + p.sway(3) * .06));
      p.oval(32 + s * 15.4, 22.4, 7, 2.8, const Color(0xFFF7B5C2), edge: null, angle: s * .35);
    }
    p.shape(
        Path()
          ..moveTo(20, 21)
          ..cubicTo(20, 9, 44, 9, 44, 21)
          ..cubicTo(44, 30, 40, 36, 32, 36)
          ..cubicTo(24, 36, 20, 30, 20, 21),
        fur);
    p.shape(
        Path()
          ..moveTo(27.4, 34)
          ..quadraticBezierTo(30, 44, 33 + p.sway(2.6), 44)
          ..quadraticBezierTo(35, 40, 36.6, 34),
        const Color(0xFFE3D8C6));
    p.eyes(26.4, 37.6, 21.6, 2.4);
    p.oval(32, 28.4, 6, 3.6, const Color(0xFFE59AA5), edge: null);
    p.mouth(32, 30.8, 5);
    p.cheeks(23, 41, 27.4, const Color(0xFFFFA9A0));
    p.shape(
        Path()
          ..moveTo(24, 14.4)
          ..lineTo(24, 7.4)
          ..lineTo(28.4, 11)
          ..lineTo(32, 6)
          ..lineTo(35.6, 11)
          ..lineTo(40, 7.4)
          ..lineTo(40, 14.4)
          ..close(),
        gold);
  }, angle: -raise * .05);
  // Escudo de um lado, bandeira do outro.
  p.around(18, 47, () {
    p.shape(
        Path()
          ..moveTo(10, 41)
          ..quadraticBezierTo(17, 43, 24, 41)
          ..quadraticBezierTo(25, 53, 17, 57)
          ..quadraticBezierTo(9, 53, 10, 41),
        const Color(0xFF7A4FB0));
    p.star(17, 48.4, 4.6, gold);
  }, angle: -raise * .12);
  p.around(44, 46, () {
    p.box(46, 16, 2.6, 34, 1, const Color(0xFF7A5230));
    final flag = Path()..moveTo(48.6, 17);
    for (var i = 0; i <= 8; i++) {
      flag.lineTo(48.6 + i * 1.6, 17 + math.sin(i * .9 - p.time * 5) * (.9 + raise));
    }
    p.shape(
        flag
          ..lineTo(58, 22.6)
          ..lineTo(61.6, 27)
          ..lineTo(48.6, 28)
          ..close(),
        gold);
    p.oval(46, 45, 7, 7, steel);
  }, angle: .06 + math.sin(p.a * _tau * 3) * .26 * raise, dy: -raise * 7);
}

/// Fliperama: furão recordista.
void _ferret(PetPen p) {
  const fur = Color(0xFFE9D3B0), dark = Color(0xFF6B4A3A), light = Color(0xFFFFF6E6), pink = Color(0xFFFF3D9A), cyan = Color(0xFF27E0E8);
  final play = p.hold, jerk = math.sin(p.a * _tau * 6) * play;
  p.tube(
      Path()
        ..moveTo(23, 54)
        ..cubicTo(10, 57, 4, 48, 8 + p.sway(3) * 2, 40),
      dark,
      5);
  p.oval(30, 46, 19, 26, fur);
  p.oval(30, 48, 11, 18, light, edge: null);
  p.oval(24, 57.4, 9, 5, dark);
  p.oval(35, 57.4, 9, 5, dark);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(30 + s * 11, 14, 8, 8.4, fur);
      p.oval(30 + s * 11, 14.6, 4.4, 5, const Color(0xFFF7B5C2), edge: null);
    }
    p.oval(30, 23, 27, 21, fur);
    p.shape(
        Path()
          ..moveTo(18, 21)
          ..quadraticBezierTo(24, 15, 30, 20)
          ..quadraticBezierTo(36, 15, 42, 21)
          ..quadraticBezierTo(38, 28.6, 30, 25)
          ..quadraticBezierTo(22, 28.6, 18, 21),
        dark,
        edge: null);
    p.oval(30, 28.6, 12, 8.6, light, edge: null);
    if (p.blinking) {
      p.line(22, 22, 26, 22, _white, 1.6);
      p.line(34, 22, 38, 22, _white, 1.6);
    } else {
      for (final x in [24.0, 36.0]) {
        p.oval(x, 21.8, 5.4, 6, play > .3 ? cyan : _white, edge: null);
        p.oval(x + jerk * .8, 21.8, 3, 3.8, _ink, edge: null);
      }
    }
    p.oval(30, 26, 4.4, 3, const Color(0xFFD9788A), edge: null);
    p.mouth(30, 28.4, 4.6);
    // Viseira neon.
    p.shape(
        Path()
          ..moveTo(17, 15.4)
          ..quadraticBezierTo(30, 7, 43, 15.4)
          ..lineTo(43, 17.6)
          ..quadraticBezierTo(30, 11.4, 17, 17.6)
          ..close(),
        pink);
  }, angle: jerk * .08);
  // Painel com alavanca e botões.
  p.box(35, 43, 25, 15.6, 2, const Color(0xFF3A1D70));
  p.poly([35, 45, 60, 45, 57, 40, 38, 40], const Color(0xFF5B2FA0));
  p.around(43, 42, () {
    p.line(43, 42, 43, 33, _ink, 3.6);
    p.line(43, 42, 43, 33, const Color(0xFFCFC6E8), 2);
    p.oval(43, 32, 6.4, 6.4, pink);
  }, angle: jerk * .4);
  p.oval(50, 42.4, 4, 2.6, cyan);
  p.oval(55, 42.4 + (jerk > 0 ? .8 : 0), 4, 2.6, const Color(0xFFFFD23F));
  p.oval(41, 37 + jerk * .4, 6, 5, dark);
  p.around(36, 44, () => p.oval(46, 44, 14, 5, dark), angle: -.1 + jerk.abs() * .1);
  if (play > .2) {
    for (var i = 0; i < 5; i++) {
      final k = (p.a * 3 + i / 5) % 1;
      p.box(44 + (i - 2) * 5.0, 28 - k * 26, 3, 3, 0, [pink, cyan, const Color(0xFFFFD23F)][i % 3].withValues(alpha: 1 - k), edge: null);
    }
  }
}

/// TV de Tubo: ornitorrinco que acerta a antena.
void _platypus(PetPen p) {
  const fur = Color(0xFF7A5540), light = Color(0xFFE3C29B), bill = Color(0xFFF0983A), web = Color(0xFFD97F2B);
  final fix = p.hold, turn = math.sin(p.a * _tau * 3) * fix;
  p.around(18, 53, () {
    p.oval(12, 52, 19, 11, const Color(0xFF5C3E2E));
    for (final d in [-3.0, 0.0, 3.0]) {
      p.line(6, 52 + d * .6, 17, 52 + d, const Color(0xFF7A5540), 1);
    }
  }, angle: p.sway(2.4) * .1);
  p.oval(31, 46, 27, 23, fur);
  p.oval(31, 49, 16, 15, light, edge: null);
  p.oval(24, 57.4, 12, 5, web);
  p.oval(39, 57.4, 12, 5, web);
  p.head(() {
    p.oval(31, 25, 28, 24, fur);
    p.eyes(24, 38, 20.4, 2.5);
    p.shape(
        Path()
          ..moveTo(20, 26)
          ..quadraticBezierTo(31, 21, 42, 26)
          ..cubicTo(50, 29, 47, 36, 31, 35)
          ..cubicTo(15, 36, 12, 29, 20, 26),
        bill);
    p.line(17, 31, 45, 31, web, 1.3);
    p.oval(28, 27.4, 1.8, 1.4, _ink, edge: null);
    p.oval(34, 27.4, 1.8, 1.4, _ink, edge: null);
    p.cheeks(19.6, 42.4, 25, const Color(0xFFFF9B8A));
    // Topete com antena.
    for (final s in [-1.0, 1.0]) {
      p.around(31, 14, () {
        p.line(31, 14, 31 + s * 9, 1.6, _ink, 3);
        p.line(31, 14, 31 + s * 9, 1.6, const Color(0xFFCFD8D6), 1.6);
        p.oval(31 + s * 9, 1.6, 4, 4, const Color(0xFFD96C47));
      }, angle: s * turn * .25);
    }
    p.box(26, 12, 10, 4.6, 2, const Color(0xFFD96C47));
  }, angle: turn * .06);
  // Tevê pequena: chiado parado, imagem boa quando ele acerta.
  p.box(44, 42, 18, 16, 3, const Color(0xFFD96C47));
  p.box(46, 44, 11, 11, 2.4, const Color(0xFF24343A));
  if (fix > .45) {
    for (final (i, c) in const [Color(0xFFF0CE4B), Color(0xFF55C8C4), Color(0xFF69BE5B), Color(0xFFC95FB0)].indexed) {
      p.box(46.8 + i * 2.4, 44.8, 2.5, 9.4, 0, c, edge: null);
    }
  } else {
    for (var i = 0; i < 9; i++) {
      final v = math.sin(i * 37.7 + (p.time * 6).floor() * 3.1).abs();
      p.box(47 + v * 7, 45 + i % 5 * 1.9, 2.4, 1, 0, const Color(0xFFC9D2D0), edge: null);
    }
  }
  p.oval(59.4, 46.4, 2.4, 2.4, light, edge: null);
  p.oval(59.4, 50.4, 2.4, 2.4, light, edge: null);
  p.arm(19, 44, .3 + fix * 1.4, fur, 10);
  p.around(43, 42, () => p.oval(46, 41.6, 11, 6, fur), angle: -fix * .4 + turn * .1);
}

/// Circuito: aranhinha que tece uma trilha de luz.
void _spider(PetPen p) {
  const body = Color(0xFF2C6E5B), dark = Color(0xFF16453A), glow = Color(0xFF6BFFC4), gold = Color(0xFFFFD27A);
  final drop = p.hump * 9;
  p.line(32, -6, 32, 18 + drop, glow.withValues(alpha: .9), 1.3);
  p.around(32, 34, () {
    for (final s in [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        final wave = math.sin(p.time * 3 + i * 1.2 + s) * 1.2 + math.sin(p.a * _tau * 6 + i * 1.6) * 3 * p.hold;
        final knee = Offset(32 + s * (17 + i * 1.6), 22 + i * 6.4 + wave), foot = Offset(32 + s * (23 + (i == 0 || i == 3 ? 0 : 3)), 34 + i * 7.4 - wave);
        p.tube(
            Path()
              ..moveTo(32 + s * 8, 32 + i * 2.6)
              ..lineTo(knee.dx, knee.dy)
              ..lineTo(foot.dx, foot.dy),
            dark,
            2.2);
        p.oval(foot.dx, foot.dy, 3.6, 3.6, gold, edge: null);
      }
    }
    p.oval(32, 43, 27, 24, body);
    // Trilhas nas costas, que se acendem na brincadeira.
    final lit = glow.withValues(alpha: .45 + .55 * p.hold);
    for (final s in [-1.0, 1.0]) {
      p.canvas.drawPath(
          Path()
            ..moveTo(32 + s * 3, 52)
            ..lineTo(32 + s * 3, 47)
            ..lineTo(32 + s * 8, 42.6),
          p.stroke(lit, 1.6));
      p.oval(32 + s * 8, 42.4, 3, 3, gold, edge: null);
    }
    p.box(29, 44.6, 6, 5, 1, dark, edge: null);
    p.oval(32, 47, 2, 2, lit, edge: null);
    p.head(() {
      p.oval(32, 27, 27, 22, body);
      p.eyes(26, 38, 27, 3.6);
      p.oval(22.6, 20, 3, 3, glow, edge: null);
      p.oval(32, 17.8, 3, 3, glow, edge: null);
      p.oval(41.4, 20, 3, 3, glow, edge: null);
      p.mouth(32, 32, 5);
      p.cheeks(20.8, 43.2, 32, const Color(0xFFFF9B8A));
    });
  }, dy: drop - 2 + p.sway(1.8) * .8);
  if (p.hold > .1) {
    // Teia quadrada, de circuito.
    for (var i = 0; i < 3; i++) {
      final k = ((p.a * 1.6 - i * .16) * 1.6).clamp(0.0, 1.0);
      final r = Rect.fromCenter(center: const Offset(32, 34), width: 30.0 + i * 13, height: 26.0 + i * 13);
      for (final m in (Path()..addRect(r)).computeMetrics()) {
        p.canvas.drawPath(m.extractPath(0, m.length * k), p.stroke(glow.withValues(alpha: p.hold * .55), 1.3));
      }
    }
  }
}

/// Mármore: cisne que abre as asas.
void _swan(PetPen p) {
  const white = Color(0xFFFFFFFF), shade = Color(0xFFDDD9D3), gold = Color(0xFFD9B45E), beak = Color(0xFFE88A3A);
  final open = p.hold * (.8 + .2 * math.sin(p.a * _tau * 4));
  p.around(32, 52, () {
    p.around(24, 44, () => p.shape(
        Path()
          ..moveTo(33, 42)
          ..cubicTo(26, 26 - open * 8, 8, 28 - open * 8, 4, 36 - open * 9)
          ..cubicTo(7, 46, 20, 52, 33, 50),
        shade), angle: open * .24);
    p.shape(
        Path()
          ..moveTo(44, 42)
          ..cubicTo(48, 56, 38, 57, 28, 57)
          ..cubicTo(14, 57, 8, 50, 5, 41)
          ..cubicTo(14, 46, 26, 36, 44, 42),
        white);
    p.around(32, 46, () {
      p.shape(
          Path()
            ..moveTo(38, 45)
            ..cubicTo(33, 33 - open * 6, 18, 34 - open * 8, 12, 40 - open * 10)
            ..cubicTo(16, 50, 28, 54, 38, 50),
          white);
      for (final d in [0.0, 4.4]) {
        p.line(19 + d, 44 - open * 5 + d * .5, 31, 48 - d * .5, shade, 1.3);
      }
    }, angle: open * .3);
    p.tube(
        Path()
          ..moveTo(42, 47)
          ..cubicTo(56, 42, 36, 28, 44 + p.sway(1.3), 16),
        white,
        6.6);
    p.around(44, 16, () {
      p.poly([49.6, 13.4, 60.6, 18.6, 49.6, 20], beak);
      p.oval(44.4, 15, 15, 13, white);
      p.poly([48, 13.4, 52, 13, 51, 17.6], _ink, edge: null);
      p.eye(45.6, 14.4, 2.3);
      p.oval(43, 18.6, 4.4, 2.6, const Color(0xFFFFB9A8), edge: null);
      // Coroa fina.
      p.shape(
          Path()
            ..moveTo(38.4, 9.6)
            ..lineTo(38, 3.6)
            ..lineTo(41.6, 6.6)
            ..lineTo(44, 2)
            ..lineTo(46.4, 6.6)
            ..lineTo(50, 3.6)
            ..lineTo(49.6, 9.6)
            ..close(),
          gold);
    }, angle: p.sway(1.3) * .05 - p.hump * .12);
  }, dy: p.sway(1.8) * .8);
  for (var i = 0; i < 2; i++) {
    p.line(6 + i * 26 + p.sway(2, i * 2.0) * 2, 59, 26 + i * 28 + p.sway(2, i * 2.0) * 2, 59, const Color(0xFFB9C9CE), 1.6);
  }
  if (p.hold > .2) {
    for (var i = 0; i < 5; i++) {
      final k = (p.a * 2 + i / 5) % 1;
      p.star(6 + i * 11.0, 34 - k * 28, 2.8 * math.sin(k * math.pi), gold, points: 4);
    }
  }
}

/// Cortiça: pica-pau que prega o bilhete.
void _woodpecker(PetPen p) {
  const dark = Color(0xFF3A3A4C), white = Color(0xFFFBF6EC), red = Color(0xFFE33E3E), beak = Color(0xFFE0B45C);
  final hit = p.playing ? math.pow(math.sin(p.a * _tau * 5).abs(), 3).toDouble() * p.hold : 0.0;
  // Tronco com o bilhete preso.
  p.box(48, 0, 15, 60, 2, const Color(0xFFC5945C));
  for (final (x, y) in [(52.0, 8.0), (58.0, 16.0), (53.0, 46.0), (59.0, 53.0), (56.0, 40.0)]) {
    p.oval(x, y, 4, 2, const Color(0xFF9A6E3E), edge: null);
  }
  p.around(55, 20, () {
    p.box(47, 19, 15, 15, .6, const Color(0xFFFFF1A8));
    p.line(50, 26, 59, 26, const Color(0xFFB59A4E), 1.1);
    p.line(50, 29, 57, 29, const Color(0xFFB59A4E), 1.1);
  }, angle: hit * .07 + p.sway(1.6) * .02);
  p.oval(54.6, 20.6, 4.6, 4.6, red);
  p.poly([22, 48, 13, 61, 21, 60, 28, 52], dark);
  p.around(38, 52, () {
    p.oval(30, 42, 21, 28, dark);
    p.oval(35, 43, 11, 20, white, edge: null);
    p.shape(
        Path()
          ..moveTo(25, 34)
          ..cubicTo(15, 40, 16, 52, 23, 56)
          ..cubicTo(31, 50, 32, 40, 25, 34),
        const Color(0xFF55556B));
    for (final y in [42.0, 46.0, 50.0]) {
      p.line(20, y, 26, y + .6, white, 1.5);
    }
    p.line(40, 47, 47, 45, const Color(0xFF8C7A5E), 2);
    p.line(40, 52, 47, 51, const Color(0xFF8C7A5E), 2);
    p.around(31, 30, () {
      p.shape(
          Path()
            ..moveTo(36, 12)
            ..quadraticBezierTo(24, 1, 13, 9 + p.sway(3))
            ..quadraticBezierTo(18, 10, 17, 15)
            ..quadraticBezierTo(20, 20, 25, 20),
          red);
      p.poly([40, 18, 53, 21, 40, 24.4], beak);
      p.oval(31, 21, 21, 20, dark);
      p.shape(
          Path()
            ..moveTo(23, 25)
            ..quadraticBezierTo(33, 21, 40, 26)
            ..quadraticBezierTo(34, 32, 24, 29),
          white,
          edge: null);
      p.oval(34.6, 18.6, 7.4, 7.8, white, edge: null);
      p.eye(35.4, 18.8, 2.4);
      p.oval(29.4, 26, 4.4, 2.8, const Color(0xFFFF9B8A), edge: null);
    }, angle: -.24 * (p.hold - hit) + hit * .1);
  }, angle: -.06 * p.hold + hit * .1);
  if (hit > .5) {
    for (final (x, y) in [(47.0, 13.0), (61.0, 14.0), (63.0, 23.0)]) {
      p.line(55 + (x - 55) * .7, 20 + (y - 20) * .7, x, y, _ink, 1.5);
    }
  }
}

/// Jeans: salsichinha que estica dentro da calça.
void _dachshund(PetPen p) {
  const fur = Color(0xFFA9623A), dark = Color(0xFF6E3B24), light = Color(0xFFF0C08C), denim = Color(0xFF41689B), thread = Color(0xFFF2B84B);
  final long = p.hump * 27, wag = p.sway(6) * .2 + p.sway(18) * .3 * p.hold;
  p.around(12 - long * .4, 41, () => p.tube(
      Path()
        ..moveTo(13 - long * .4, 41)
        ..quadraticBezierTo(5 - long * .4, 38, 5 - long * .4, 30),
      fur,
      2.8), angle: wag);
  for (final x in [15.0 - long * .4, 22.0 - long * .4, 38.0, 45.0]) {
    p.box(x - 2.6, 49, 5.2, 9, 2, fur);
  }
  p.box(9 - long * .4, 37, 41 + long * .4, 16, 8, fur);
  // Jardineira jeans com pesponto.
  p.box(17 - long * .3, 36.4, 20 + long * .3, 17.4, 2.4, denim);
  for (var i = 0; i < 6; i++) {
    final x = 19 - long * .3 + i * (17 + long * .3) / 6;
    p.line(x, 39, x + 1.7, 39, thread, 1.2);
    p.line(x, 51, x + 1.7, 51, thread, 1.2);
  }
  p.box(22 - long * .2, 42, 9, 7, 1, const Color(0xFF557BAC));
  p.around(44, 36, () {
    p.oval(44, 25, 23, 21, fur);
    p.shape(
        Path()
          ..moveTo(46, 22)
          ..quadraticBezierTo(62, 24, 63, 30)
          ..quadraticBezierTo(61, 36, 45, 34),
        light);
    p.oval(61, 27, 5.4, 4.4, _ink, edge: null);
    p.eye(48.6, 21.4, 2.6);
    p.oval(49, 15.6, 4.4, 2, light, edge: null);
    p.mouth(54.6, 31, 5);
    p.oval(46, 29, 4.4, 2.8, const Color(0xFFFF9B8A), edge: null);
    p.around(38, 18, () => p.oval(35, 27, 11, 21, dark, angle: .1), angle: p.sway(2.4) * .06 + math.sin(p.a * _tau * 4) * .34 * p.hold);
    p.box(38, 35.6, 12, 3.6, 1.6, const Color(0xFFD9503F));
    p.oval(47, 39.6, 4, 4, thread);
  }, angle: p.sway(1.8) * .04 - p.hold * .08);
}

/// Lanternas: carpa que salta do lago e acende a lanterna.
void _koi(PetPen p) {
  const body = Color(0xFFFFF6EC), spot = Color(0xFFFF7A4A), fin = Color(0xFFFFB38A), water = Color(0xFF5A6FC0);
  final jump = p.hump, wag = p.sway(4) * .12 + math.sin(p.a * _tau * 5) * .2 * p.hold;
  // Lanterna pendurada, que se acende quando ela chega perto.
  final lit = .35 + .65 * p.hold;
  p.line(52, -6, 52, 6, _ink, 1.4);
  p.around(52, 0, () {
    p.oval(52, 15, 24 * lit, 26 * lit, const Color(0xFFFFC23D).withValues(alpha: .3 * lit), edge: null);
    p.oval(52, 15, 15, 17, Color.lerp(const Color(0xFFC2485A), const Color(0xFFFF8A4A), lit)!);
    p.oval(52, 15, 6, 16, const Color(0xFFFFE9A8).withValues(alpha: .3 + .6 * lit), edge: null);
    p.box(48.4, 5.4, 7.2, 3, .8, const Color(0xFFFFD27A));
    p.box(48.4, 21.8, 7.2, 3, .8, const Color(0xFFFFD27A));
    p.line(52, 25, 52, 30, const Color(0xFFFFD27A), 1.6);
  }, angle: p.sway(1.6) * .07 + jump * .08);
  p.around(28, 40, () {
    p.around(46, 44, () {
      p.shape(
          Path()
            ..moveTo(43, 44)
            ..cubicTo(50, 34, 58, 32, 61, 35)
            ..quadraticBezierTo(56, 42, 57, 45)
            ..quadraticBezierTo(60, 51, 58, 55)
            ..cubicTo(51, 54, 46, 50, 43, 45),
          fin);
      p.line(49, 43, 56, 38, spot, 1.2);
      p.line(49, 46, 55, 50.6, spot, 1.2);
    }, angle: wag);
    p.shape(
        Path()
          ..moveTo(21, 31)
          ..cubicTo(26, 20, 36, 22, 39, 33),
        fin);
    p.shape(
        Path()
          ..moveTo(4, 42)
          ..cubicTo(5, 26, 30, 26, 47, 42)
          ..lineTo(47, 46)
          ..cubicTo(32, 58, 6, 58, 4, 42),
        body);
    p.oval(30, 35, 11, 7, spot, edge: null, angle: .3);
    p.oval(13, 32.6, 9, 5, spot, edge: null, angle: -.5);
    p.oval(39, 42, 6, 5, spot, edge: null);
    for (final (x, y) in [(24.0, 43.0), (29.0, 46.6), (34.0, 43.6), (29.0, 41.0)]) {
      p.canvas.drawArc(Rect.fromCenter(center: Offset(x, y), width: 5, height: 5), -1.2, 2.4, false, p.stroke(fin, 1.2));
    }
    p.around(20, 49, () => p.oval(23, 53, 12, 6.4, fin, angle: .5), angle: -wag);
    p.eyes(9, 18.6, 39, 2.6);
    p.mouth(13, 44, 5);
    p.cheeks(5.8, 21, 44, const Color(0xFFFF9B8A));
    for (final s in [-1.0, 1.0]) {
      p.tube(
          Path()
            ..moveTo(13 + s * 5, 46.6)
            ..quadraticBezierTo(13 + s * 8, 49, 13 + s * 7 + p.sway(3), 52),
          fin,
          1.2);
    }
  }, dy: 3 - jump * 15 + p.sway(2) * (1 - p.hold), angle: .1 + jump * .34 + p.sway(1.8) * .02);
  final wave = Path()..moveTo(1, 60);
  for (var i = 0; i <= 31; i++) {
    wave.lineTo(1 + i * 2.0, 54 + math.sin(i * .6 + p.time * 2.4) * 1.4);
  }
  p.shape(
      wave
        ..lineTo(63, 60)
        ..close(),
      water,
      edge: const Color(0xFF35427F));
  if (jump > .2) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 2 + i / 6) % 1, d = i - 2.5;
      p.oval(28 + d * (4 + k * 6), 53 - math.sin(k * math.pi) * 11, 2.8, 3.4, const Color(0xFFA9B8F0), edge: null);
    }
  }
}

/// Páscoa: coelha de orelha caída que pinta um ovo.
void _lop(PetPen p) {
  const fur = Color(0xFFC99A76), light = Color(0xFFFFF0DE), pink = Color(0xFFF7A9B8);
  const colors = [Color(0xFFFF7FAE), Color(0xFF7FB0F2), Color(0xFFFFC94D)];
  final paint = p.hold;
  p.oval(15, 51, 10, 10, light);
  p.torso(fur, light, w: 24);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.around(32 + s * 9, 13, () {
        p.oval(32 + s * 16.4, 25, 10, 26, fur, angle: -s * .2);
        p.oval(32 + s * 16.6, 27, 5, 17, pink, edge: null, angle: -s * .2);
      }, angle: -s * (p.sway(2.2) * .05 + paint * .3));
    }
    p.oval(32, 22, 27, 24, fur);
    p.oval(32, 27, 14, 11, light, edge: null);
    p.eyes(25.4, 38.6, 21, 2.7);
    p.poly([29.8, 24.6, 34.2, 24.6, 32, 27], pink, edge: null);
    p.mouth(32, 27.6, 5);
    p.cheeks(21.6, 42.4, 26.4, pink);
    for (var i = 0; i < 5; i++) {
      p.oval(32 + math.cos(i * _tau / 5) * 3, 10.4 + math.sin(i * _tau / 5) * 3, 3.6, 3.6, const Color(0xFFFFFFFF));
    }
    p.oval(32, 10.4, 3.2, 3.2, colors[2], edge: null);
  }, angle: paint * .08 + p.sway(1.7) * .03);
  // Ovo que ganha listras conforme o pincel passa.
  final egg = Path()
    ..moveTo(42, 38)
    ..cubicTo(48.6, 38, 51, 47, 51, 50)
    ..cubicTo(51, 56, 47, 58.6, 42, 58.6)
    ..cubicTo(37, 58.6, 33, 56, 33, 50)
    ..cubicTo(33, 47, 35.4, 38, 42, 38);
  p.shape(egg, const Color(0xFFFFFBF2), edge: null);
  p.canvas.save();
  p.canvas.clipPath(egg, doAntiAlias: !p.crisp);
  final done = p.playing ? p.a * 1.5 : 1.0;
  for (var i = 0; i < 3; i++) {
    final k = ((done - i * .3) / .3).clamp(0.0, 1.0);
    if (k > 0) p.box(32, 42.4 + i * 5.2, 20 * k, 3, 0, colors[i], edge: null);
  }
  p.canvas.restore();
  p.canvas.drawPath(egg, p.stroke(_ink));
  p.arm(24, 44, .2 - paint * .6, fur, 10);
  final hand = Offset(50 + math.sin(p.a * _tau * 5) * 4 * paint, 44 + (p.playing ? p.a * 9 * paint : 0));
  p.around(hand.dx, hand.dy, () {
    p.box(hand.dx - 1, hand.dy - 13, 2.8, 14, 1, const Color(0xFF9C6237));
    p.oval(hand.dx + .4, hand.dy + 2.4, 4, 5.4, colors[(done * 3).floor().clamp(0, 2)]);
    p.oval(hand.dx + .4, hand.dy - 6, 6, 5.6, fur);
  }, angle: .9);
}

/// Ano Novo: vaga-lume com a estrelinha acesa.
void _firefly(PetPen p) {
  const body = Color(0xFF4B4A86), light = Color(0xFFFFF0A0), wing = Color(0xFFD5E6FF), gold = Color(0xFFFFD66B), pink = Color(0xFFFF7FAE);
  final spark = p.hold, glow = .5 + .5 * math.sin(p.time * 3), flap = math.sin(p.time * 16) * .16;
  // Barriguinha acesa.
  p.oval(32, 49, 30 + glow * 4 + spark * 8, 26 + glow * 4 + spark * 8, const Color(0xFFFFC83D).withValues(alpha: .34), edge: null);
  for (final s in [-1.0, 1.0]) {
    p.around(32 + s * 6, 36, () => p.oval(32 + s * 17, 34, 23, 12, wing.withValues(alpha: .85), angle: -s * .4), angle: s * flap);
  }
  p.oval(32, 47, 19, 22, light);
  for (final y in [46.0, 50.6]) {
    p.line(24.6, y, 39.4, y, const Color(0xFFE0BE4E), 1.4);
  }
  p.oval(32, 38.6, 19, 13, body);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.tube(
          Path()
            ..moveTo(32 + s * 5, 15)
            ..quadraticBezierTo(32 + s * 6, 8, 32 + s * 12, 6 + p.sway(3)),
          body,
          1.6);
      p.oval(32 + s * 12, 5.6 + p.sway(3), 4, 4, gold);
    }
    p.oval(32, 24, 26, 22, body);
    p.oval(32, 26.6, 21, 15, const Color(0xFFF7DEC9), edge: null);
    p.eyes(26.4, 37.6, 25, 2.8);
    p.mouth(32, 28.8, 5);
    p.cheeks(23, 41, 29.6, const Color(0xFFFF9B8A));
    // Cartola de festa.
    p.box(26.6, 5, 11, 9, 1, const Color(0xFF1B2358));
    p.box(26.6, 10, 11, 2.6, 0, pink, edge: null);
    p.box(23, 13, 18, 3, 1.4, const Color(0xFF1B2358));
  }, angle: math.sin(p.a * _tau * 3) * .1 * spark);
  p.arm(24, 38, .5 + spark, body, 8);
  // Estrelinha que solta faíscas.
  p.around(42, 40, () {
    p.line(43, 40, 54, 27, _ink, 2.6);
    p.line(43, 40, 54, 27, const Color(0xFFCFC6E8), 1.2);
  }, angle: -spark * .2);
  final tip = Offset(54 - spark * 2.4, 27 - spark * 2.4);
  final n = p.playing ? 12 : 6;
  for (var i = 0; i < n; i++) {
    final k = ((p.playing ? p.a * 6 : p.time * .8) + i / n * 3) % 1, v = i * _tau / n + (p.playing ? p.a * 3 : 0);
    final r = (3 + 9 * spark) * (.4 + k * .8) + 1.4;
    final at = tip + Offset.fromDirection(v, r);
    p.line(tip.dx + math.cos(v) * r * .5, tip.dy + math.sin(v) * r * .5, at.dx, at.dy, (i.isEven ? gold : pink).withValues(alpha: 1 - k * .7), 1.3);
  }
  p.star(tip.dx, tip.dy, 3.4 + spark * 1.6, const Color(0xFFFFF6CF), points: 6, angle: p.time);
}
