part of 'noto_scenes.dart';

/// Cenas dos temas da 4.17. Seguem as mesmas regras das outras: preenchem a
/// tela, usam cores fixas e todo movimento fecha o ciclo sem pulo.
extension _ExtraScenes on SkinScenePainter {
  // ---------------------------------------------------------------- Fofos

  // Chá da Tarde: papel listrado, estante de xícaras e o bule fumegando.
  void _teaParty(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFFDEEE6, 0xFFFBE3DC, 0xFFF6D6D0]);
    for (var i = 0; i < 12; i += 2) {
      c.drawRect(Rect.fromLTWH(w * i / 12, 0, w / 12, h), _fill(_a(0xFFFFFFFF, .32)));
    }
    for (var i = 0; i < 26; i++) {
      final o = Offset(w * ((i % 6) * 2 + 1) / 12, h * (.05 + (i ~/ 6) * .15));
      for (var k = 0; k < 5; k++) {
        c.drawCircle(o + Offset.fromDirection(k * SkinScenePainter._tau / 5, 4.6), 3.4, _fill(_a(0xFFE59AA5, .32)));
      }
      c.drawCircle(o, 2.4, _fill(_a(0xFFF4C36A, .5)));
    }
    void cup(Offset o, double k, int hex) {
      c.drawOval(Rect.fromCenter(center: o.translate(0, k * .5), width: k * 2.3, height: k * .34), _fill(_a(0xFFFFFFFF)));
      c.drawOval(Rect.fromCenter(center: o.translate(k * .9, -k * .02), width: k * .66, height: k * .62), _stroke(_a(hex), k * .15));
      c.drawPath(
          Path()
            ..moveTo(o.dx - k * .86, o.dy - k * .5)
            ..lineTo(o.dx + k * .86, o.dy - k * .5)
            ..quadraticBezierTo(o.dx + k * .8, o.dy + k * .46, o.dx, o.dy + k * .5)
            ..quadraticBezierTo(o.dx - k * .8, o.dy + k * .46, o.dx - k * .86, o.dy - k * .5),
          _fill(_a(hex)));
      c.drawOval(Rect.fromCenter(center: o.translate(0, -k * .5), width: k * 1.72, height: k * .34), _fill(_a(0xFFFFF8F0)));
      c.drawOval(Rect.fromCenter(center: o.translate(0, -k * .47), width: k * 1.44, height: k * .22), _fill(_a(0xFFB8703F)));
    }

    // Prateleira com xícaras penduradas balançando.
    final shelf = h * .3;
    _rr(c, w * .06, shelf, w * .88, 10, 3, 0xFFC98F72);
    for (final (i, hex) in [0xFFF2A7B2, 0xFF9CC9BC, 0xFFF4C36A, 0xFFB9A6DE].indexed) {
      final x = w * (.17 + i * .22);
      cup(Offset(x, shelf - 15), 22, hex);
      c.save();
      c.translate(x, shelf + 10);
      c.rotate(math.sin(t * SkinScenePainter._tau * 2 + i * 1.3) * .09);
      c.drawLine(Offset.zero, const Offset(0, 12), _stroke(_a(0xFF8F5B45), 2));
      c.drawOval(const Rect.fromLTWH(-4, 10, 8, 8), _stroke(_a(hex), 3));
      _rr(c, -11, 17, 22, 17, 7, [0xFF9CC9BC, 0xFFF2A7B2, 0xFFB9A6DE, 0xFFF4C36A][i]);
      c.restore();
    }
    // Mesa com toalha rendada.
    final table = h * .83;
    c.drawRect(Rect.fromLTRB(0, table, w, h), _fill(_a(0xFFFFFFFF)));
    for (var i = 0; i <= 10; i++) {
      c.drawCircle(Offset(w * i / 10, table + 5), w * .056, _fill(_a(0xFFF2A7B2)));
      c.drawCircle(Offset(w * i / 10, table + 5), w * .034, _fill(_a(0xFFFFFFFF)));
    }
    c.drawRect(Rect.fromLTRB(0, table - 8, w, table + 6), _fill(_a(0xFFFFFFFF)));
    // Bule grande.
    final o = Offset(w * .4, table - w * .17), k = w * .17;
    c.drawPath(
        Path()
          ..moveTo(o.dx + k * .7, o.dy + k * .3)
          ..quadraticBezierTo(o.dx + k * 1.25, o.dy + k * .2, o.dx + k * 1.36, o.dy - k * .6),
        _stroke(_a(0xFF7DB5A6), k * .3));
    c.drawArc(Rect.fromCenter(center: o.translate(-k * .95, 0), width: k * 1.1, height: k * 1.1), 1.2, 3.9, false, _stroke(_a(0xFF7DB5A6), k * .18));
    c.drawOval(Rect.fromCenter(center: o, width: k * 2.2, height: k * 1.8), _fill(_a(0xFF9CC9BC)));
    c.drawOval(Rect.fromCenter(center: o.translate(-k * .45, -k * .35), width: k * .5, height: k * .3), _fill(_a(0xFFFFFFFF, .5)));
    c.drawOval(Rect.fromCenter(center: o.translate(0, -k * .82), width: k * 1.2, height: k * .3), _fill(_a(0xFF7DB5A6)));
    c.drawCircle(o.translate(0, -k * 1.02), k * .15, _fill(_a(0xFFF4C36A)));
    for (var i = 0; i < 5; i++) {
      c.drawCircle(o + Offset.fromDirection(i * SkinScenePainter._tau / 5, k * .3), k * .2, _fill(_a(0xFFFDEEE6)));
    }
    c.drawCircle(o, k * .17, _fill(_a(0xFFE59AA5)));
    cup(Offset(w * .8, table - 26), w * .1, 0xFFF2A7B2);
    // Vapor do bule e da xícara.
    for (var i = 0; i < 9 + _extra(9); i++) {
      final p = (_r(i, 500) + t * 3) % 1;
      final from = i.isEven ? o.translate(k * 1.4, -k * .75) : Offset(w * .8, table - 26 - w * .07);
      c.drawCircle(from.translate(math.sin(p * 6 + i) * 12, -p * h * .16), 5 + p * 13, _fill(_a(0xFFFFFFFF, .5 * math.sin(p * math.pi))));
    }
  }

  // Tricô: trama de lã, novelos e agulhas trabalhando.
  void _knitting(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF7A4B6B, 0xFF6C4060, 0xFF5B3452]);
    const step = 26.0;
    void stitch(double x, double y, Color color) {
      for (final d in [-1.0, 1.0]) {
        c.save();
        c.translate(x + d * step * .23, y);
        c.rotate(-d * .5);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: step * .42, height: step * .92), _fill(color));
        c.restore();
      }
    }

    final cols = (w / step).ceil() + 1, rows = (h / (step * .78)).ceil() + 1;
    for (var y = 0; y < rows; y++) {
      // Barrado nórdico no meio, com losangos.
      final band = (y / rows * 3) % 1;
      for (var x = 0; x < cols; x++) {
        final pattern = band > .72 && band < .93 && (x + y) % 4 == 0 || band > .72 && band < .93 && (x - y) % 4 == 0;
        final shine = .06 + .05 * math.sin(t * SkinScenePainter._tau + (x + y) * .35);
        stitch(x * step, y * step * .78, pattern ? _a(0xFFF6D7C8, .7) : _a(0xFFFFFFFF, shine));
      }
    }
    void ball(Offset o, double r, int hex, int dark, double turn) {
      c.drawOval(Rect.fromCenter(center: o.translate(0, r * .95), width: r * 1.9, height: r * .3), _fill(_a(0xFF2C1528, .35)));
      c.drawCircle(o, r, _fill(_a(hex)));
      c.save();
      c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: r)));
      c.translate(o.dx, o.dy);
      c.rotate(turn);
      for (var i = -3; i <= 3; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(i * r * .13, 0), width: r * (.4 + i.abs() * .5), height: r * 2.1), _stroke(_a(dark, .7), 2.4));
      }
      c.rotate(1.2);
      for (var i = 0; i < 4; i++) {
        c.drawOval(Rect.fromCenter(center: Offset(0, r * .55), width: r * (.5 + i * .5), height: r * (.3 + i * .22)), _stroke(_a(dark, .7), 2.4));
      }
      c.restore();
    }

    final roll = math.sin(t * SkinScenePainter._tau);
    // Fio que sai do novelo e atravessa a tela.
    final thread = Path()..moveTo(-10, h * .62);
    for (var i = 0; i <= 40; i++) {
      final k = i / 40;
      thread.lineTo(w * k * .76, h * (.62 + k * .2) + math.sin(k * 11 + t * SkinScenePainter._tau * 2) * 18 * (1 - k * .5));
    }
    c.drawPath(thread, _stroke(_a(0xFFFFB7A0), 5));
    ball(Offset(w * .78 + roll * 12, h * .84), w * .17, 0xFFFFB7A0, 0xFFD97F6B, roll * .5);
    ball(Offset(w * .43 - roll * 6, h * .91), w * .11, 0xFF9FD8CB, 0xFF5EA596, -roll * .5);
    ball(Offset(w * .16, h * .87), w * .14, 0xFFFFD98A, 0xFFD8A648, 0);
    // Cachecol nas agulhas, subindo e descendo a cada ponto.
    final n = Offset(w * .5, h * .24);
    for (final d in [-1.0, 1.0]) {
      c.save();
      c.translate(n.dx, n.dy);
      c.rotate(d * (.5 + .1 * math.sin(t * SkinScenePainter._tau * 8)));
      _rr(c, -3.4, -w * .34, 6.8, w * .5, 3, 0xFFF2DDB4);
      c.drawCircle(Offset(0, -w * .34), 8, _fill(_a(0xFFFF8FA3)));
      c.restore();
    }
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 7; x++) {
        c.save();
        c.translate(n.dx + (x - 3) * 19, n.dy + 26 + y * 15);
        c.scale(.8);
        stitch(0, 0, _a(y % 4 < 2 ? 0xFF9FD8CB : 0xFFFFD98A));
        c.restore();
      }
    }
    for (var i = 0; i < 10 + _extra(18); i++) {
      final p = (_r(i, 503) + t) % 1;
      c.drawCircle(Offset(_r(i, 504) * w + math.sin(p * 8 + i) * 16, h * (1 - p)), 1.6 + _r(i, 505) * 2, _fill(_a(0xFFFFE9DD, .5 * math.sin(p * math.pi))));
    }
  }

  // Algodão-doce: céu rosa e azul, parque ao longe e nuvens no palito.
  void _candyFloss(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFBFE3FF, 0xFFE3D6FF, 0xFFFFD3EA]);
    _glow(c, Offset(w * .5, h * .62), w * .7, _a(0xFFFFF6D8, .8));
    // Roda-gigante girando devagar.
    final o = Offset(w * .7, h * .47), r = w * .25;
    for (final d in [-1.0, 1.0]) {
      c.drawLine(o, Offset(o.dx + d * r * .62, h * .74), _stroke(_a(0xFFB79CE8), 7));
    }
    final turn = t * SkinScenePainter._tau;
    c.drawCircle(o, r, _stroke(_a(0xFFFFFFFF), 6));
    c.drawCircle(o, r * .84, _stroke(_a(0xFFE9A6D3), 3));
    const cabins = [0xFFFF9CC8, 0xFF8FD0F7, 0xFFFFD98A, 0xFFB79CE8];
    for (var i = 0; i < 8; i++) {
      final at = o + Offset.fromDirection(turn + i * SkinScenePainter._tau / 8, r);
      c.drawLine(o, at, _stroke(_a(0xFFFFFFFF, .9), 3));
      _rr(c, at.dx - 11, at.dy + 2, 22, 19, 7, cabins[i % 4]);
      _rr(c, at.dx - 7, at.dy + 6, 14, 7, 3, 0xFFFFFFFF);
    }
    c.drawCircle(o, 11, _fill(_a(0xFFFF9CC8)));
    // Tendas listradas.
    for (final (x, k, hex) in [(.18, .2, 0xFFFF9CC8), (.46, .14, 0xFF8FD0F7)]) {
      final top = Offset(w * x, h * .6), half = w * k;
      for (var i = 0; i < 6; i++) {
        final a = -half + half * i / 3, b = a + half / 3;
        _polygon(c, [top, Offset(top.dx + b, h * .69), Offset(top.dx + a, h * .69)], i.isEven ? hex : 0xFFFFFFFF);
        c.drawRect(Rect.fromLTRB(top.dx + a * .92, h * .69, top.dx + b * .92 + .5, h * .78), _fill(_a(i.isEven ? 0xFFFFFFFF : hex)));
      }
      final wave = math.sin(t * SkinScenePainter._tau * 4 + x * 9) * 4;
      _polygon(c, [top.translate(0, -22), top.translate(20, -15 + wave), top.translate(0, -8)], 0xFFB79CE8);
      c.drawLine(top, top.translate(0, -23), _stroke(_a(0xFFB79CE8), 2.4));
    }
    c.drawPath(_wave(s, h * .77, 8, 1, 0), _fill(_a(0xFFCDEBCB)));
    c.drawPath(_wave(s, h * .84, 10, 1.4, 2), _fill(_a(0xFFB4DFC0)));
    void floss(Offset at, double k, int hex, int light, double tilt) {
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(tilt);
      _polygon(c, [Offset(-k * .13, k * .4), Offset(k * .13, k * .4), Offset(0, k * 2.1)], 0xFFFFF4DE);
      for (final (x, y, q) in const [(-.55, .1, .55), (.55, .1, .55), (-.4, -.5, .58), (.42, -.5, .56), (0, .2, .64), (0, -.8, .55)]) {
        c.drawCircle(Offset(x * k, y * k), q * k, _fill(_a(hex)));
      }
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCenter(center: Offset(-k * .1, -k * .2), width: k * (.7 + i * .5), height: k * (.6 + i * .42)), 3.3, 1.7, false, _stroke(_a(light, .8), 3));
      }
      c.restore();
    }

    final sway = math.sin(t * SkinScenePainter._tau * 2) * .06;
    floss(Offset(w * .16, h * .84), w * .13, 0xFFFFA9D2, 0xFFFFE0F0, -.12 + sway);
    floss(Offset(w * .85, h * .86), w * .11, 0xFF9FD6FA, 0xFFE6F6FF, .14 - sway);
    for (var i = 0; i < 4; i++) {
      final x = ((_r(i, 510) + t) % 1 * 1.5 - .25) * w;
      _cloud(c, Offset(x, h * (.07 + i * .075)), .7 + _r(i, 511) * .5, _a(i.isEven ? 0xFFFFE3F2 : 0xFFFFFFFF, .9));
    }
    for (var i = 0; i < 16 + _extra(28); i++) {
      final p = (_r(i, 512) + t * 2) % 1;
      c.drawPath(_starPath(Offset(_r(i, 513) * w, h * (1 - p)), 5, 2.2), _fill(_a(cabins[i % 4], math.sin(p * math.pi) * .9)));
    }
  }

  // ------------------------------------------------------------- Natureza

  // Cachoeira: paredão de pedra, cortina d'água e bruma no poço.
  void _waterfall(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFBDE6E4, 0xFF7CC2BC, 0xFF3E8F8D]);
    // Rochas dos dois lados.
    for (final d in [-1.0, 1.0]) {
      double x(double k) => w * .5 + d * w * k;
      _polygon(c, [Offset(x(.6), h * .06), Offset(x(.3), h * .1), Offset(x(.25), h * .2), Offset(x(.21), h * .34), Offset(x(.26), h * .5), Offset(x(.2), h * .66), Offset(x(.24), h * .8), Offset(x(.6), h * .8)], 0xFF3F5B57);
      _polygon(c, [Offset(x(.6), h * .16), Offset(x(.38), h * .2), Offset(x(.33), h * .38), Offset(x(.4), h * .55), Offset(x(.32), h * .8), Offset(x(.6), h * .8)], 0xFF4E6F69);
      for (var i = 0; i < 6; i++) {
        final o = Offset(x(.29 + _r(i, 520) * .2), h * (.14 + i * .11));
        c.drawOval(Rect.fromCenter(center: o, width: w * .17, height: 15), _fill(_a(0xFF6DA661)));
        for (var k = 0; k < 4; k++) {
          final sway = math.sin(t * SkinScenePainter._tau * 2 + i + k) * 4;
          c.drawPath(
              Path()
                ..moveTo(o.dx + (k - 1.5) * 13, o.dy)
                ..quadraticBezierTo(o.dx + (k - 1.5) * 15, o.dy + 18, o.dx + (k - 1.5) * 13 + sway, o.dy + 28 + _r(i * 4 + k, 521) * 26),
              _stroke(_a(0xFF558F4F), 3));
        }
      }
    }
    // Cortina d'água com fios que descem em velocidades diferentes.
    final fall = Path()
      ..moveTo(w * .22, h * .1)
      ..lineTo(w * .78, h * .1)
      ..lineTo(w * .73, h * .8)
      ..lineTo(w * .27, h * .8)
      ..close();
    c.drawPath(fall, _fill(_a(0xFFD9F5F3)));
    c.save();
    c.clipPath(fall);
    for (var i = 0; i < 34; i++) {
      final x = w * (.22 + .56 * _r(i, 522)), speed = 5 + (i % 4);
      final len = h * (.1 + _r(i, 523) * .16);
      final y = ((_r(i, 524) + t * speed) % 1) * (h * .9 + len) - len + h * .06;
      c.drawLine(Offset(x, y), Offset(x + (x - w / 2) * -.03, y + len), _stroke(_a(i % 3 == 0 ? 0xFFFFFFFF : 0xFF8FD0D2, .75), 2 + _r(i, 525) * 6));
    }
    c.restore();
    c.drawPath(
        Path()
          ..moveTo(w * .14, h * .1)
          ..quadraticBezierTo(w * .5, h * .06, w * .86, h * .1)
          ..quadraticBezierTo(w * .5, h * .125, w * .14, h * .1),
        _fill(_a(0xFFF1FCFB)));
    // Arco-íris na bruma.
    for (final (i, hex) in [0xFFFF9B9B, 0xFFFFD48A, 0xFFFFF3A8, 0xFFB5E8A6, 0xFFA3D5F5].indexed) {
      c.drawArc(Rect.fromCenter(center: Offset(w * .5, h * .84), width: w * (.96 - i * .05), height: h * (.42 - i * .022)), math.pi, math.pi, false, _stroke(_a(hex, .34), 9));
    }
    c.drawPath(_wave(s, h * .8, 5, 2, t * SkinScenePainter._tau * 2), _fill(_a(0xFF2F8587)));
    for (var i = 0; i < 6; i++) {
      final p = (t * 2 + i / 6) % 1;
      c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .83), width: w * (.5 + p * .9), height: 24 + p * 90), _stroke(_a(0xFFD9F5F3, .55 * (1 - p)), 3));
    }
    for (final (x, y, k) in [(.08, .87, .2), (.93, .9, .24), (.3, .97, .18)]) {
      c.drawOval(Rect.fromCenter(center: Offset(w * x, h * y), width: w * k * 1.6, height: w * k), _fill(_a(0xFF3F5B57)));
      c.drawOval(Rect.fromCenter(center: Offset(w * x - 5, h * y - w * k * .24), width: w * k, height: w * k * .3), _fill(_a(0xFF6DA661)));
    }
    for (var i = 0; i < 20 + _extra(26); i++) {
      final p = (_r(i, 526) + t * 3) % 1;
      c.drawCircle(Offset(w * (.2 + _r(i, 527) * .6) + (_r(i, 528) - .5) * 90 * p, h * .82 - math.sin(p * math.pi) * h * .1), 7 + p * 17, _fill(_a(0xFFFFFFFF, .28 * (1 - p))));
    }
  }

  // Bambuzal: varas em três planos, luz entrando e folhas caindo.
  void _bamboo(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFE9F5C9, 0xFFBFDF9A, 0xFF7FB56B]);
    _glow(c, Offset(w * .6, h * .1), w * .8, _a(0xFFFFFCE0, .9));
    for (var i = 0; i < 5; i++) {
      final x = w * (.1 + i * .24) + math.sin(t * SkinScenePainter._tau + i) * 10;
      _polygon(c, [Offset(x, -10), Offset(x + 34, -10), Offset(x - w * .2, h), Offset(x - w * .34, h)], 0xFFFFFFFF, .1);
    }
    void cane(double x, double k, int hex, int joint, double sway) {
      final wide = w * .062 * k, seg = h * .135 * k;
      c.save();
      c.translate(x, h + 10);
      c.rotate(sway);
      final n = (h * 1.1 / seg).ceil();
      for (var i = 0; i < n; i++) {
        final y = -(i + 1) * seg;
        _rr(c, -wide / 2, y + 2, wide, seg - 3, 4, hex);
        _rr(c, -wide * .3, y + 7, wide * .16, seg - 14, 2, 0xFFFFFFFF, .3);
        _rr(c, -wide * .6, y - 2, wide * 1.2, 6, 3, joint);
        if (i % 3 == 1 && k > .7) {
          final d = i.isEven ? 1.0 : -1.0;
          for (var q = 0; q < 3; q++) {
            c.save();
            c.translate(d * wide * .5, y);
            c.rotate(d * (.2 + q * .5) + math.sin(t * SkinScenePainter._tau * 2 + i + q) * .06);
            c.drawPath(
                Path()
                  ..moveTo(0, 0)
                  ..quadraticBezierTo(d * wide * 1.1, -wide * .42, d * wide * 2.5, 0)
                  ..quadraticBezierTo(d * wide * 1.1, wide * .42, 0, 0),
                _fill(_a(joint)));
            c.restore();
          }
        }
      }
      c.restore();
    }

    for (var i = 0; i < 9; i++) {
      cane(w * (.03 + i * .12), .55, 0xFFA5CF87, 0xFF8DBD72, math.sin(t * SkinScenePainter._tau + i) * .012);
    }
    for (var i = 0; i < 5; i++) {
      cane(w * (.09 + i * .22), .85, 0xFF79B05C, 0xFF5C9545, math.sin(t * SkinScenePainter._tau + i * 1.7) * .014);
    }
    for (final (i, x) in [.0, .87, 1.02].indexed) {
      cane(w * x, 1.35, 0xFF4F8C3E, 0xFF356B2C, math.sin(t * SkinScenePainter._tau + i * 2) * .012);
    }
    c.drawPath(_wave(s, h * .93, 8, 1.5, 1), _fill(_a(0xFF356B2C)));
    for (var i = 0; i < 12 + _extra(22); i++) {
      final p = (_r(i, 530) + t * (1 + i % 2)) % 1;
      c.save();
      c.translate(_r(i, 531) * w + math.sin(p * 7 + i) * 28, p * h * 1.05 - 15);
      c.rotate(math.sin(p * 9 + i) * 1.2);
      c.drawPath(
          Path()
            ..moveTo(-11, 0)
            ..quadraticBezierTo(0, -5, 11, 0)
            ..quadraticBezierTo(0, 5, -11, 0),
          _fill(_a(i.isEven ? 0xFF4F8C3E : 0xFFD8D26A, .9)));
      c.restore();
    }
  }

  // Recife: corais coloridos, cardume e luz da superfície.
  void _reef(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF0E7C9C, 0xFF0B5F86, 0xFF0A3F66]);
    for (var i = 0; i < 6; i++) {
      final x = w * (i / 5) + math.sin(t * SkinScenePainter._tau + i * 2) * 24;
      c.drawPath(
          Path()..addPolygon([Offset(x - 8, 0), Offset(x + 26, 0), Offset(x + 70, h * .75), Offset(x - 60, h * .75)], true),
          Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_a(0xFF9BE8F0, .16), _a(0xFF9BE8F0, 0)]).createShader(Rect.fromLTWH(0, 0, w, h * .75)));
    }
    void branch(Offset o, double len, double v, int depth, int hex, double wide) {
      final sway = math.sin(t * SkinScenePainter._tau * 2 + o.dx * .02) * .035 * (4 - depth);
      final e = o + Offset.fromDirection(v + sway, len);
      c.drawLine(o, e, _stroke(_a(hex), wide));
      if (depth == 0) return;
      branch(e, len * .76, v - .42, depth - 1, hex, wide * .76);
      branch(e, len * .76, v + .42, depth - 1, hex, wide * .76);
    }

    c.drawPath(_wave(s, h * .86, 14, 1.2, .6), _fill(_a(0xFF0B4A6E)));
    branch(Offset(w * .14, h * .92), h * .075, -math.pi / 2 - .1, 4, 0xFFFF6F7D, 13);
    branch(Offset(w * .88, h * .92), h * .068, -math.pi / 2 + .1, 4, 0xFFB68CF2, 12);
    branch(Offset(w * .36, h * .96), h * .045, -math.pi / 2, 3, 0xFFFFB454, 10);
    // Leque e esponjas.
    for (var i = -5; i <= 5; i++) {
      c.drawLine(Offset(w * .66, h * .95), Offset(w * .66, h * .95) + Offset.fromDirection(-math.pi / 2 + i * .13 + math.sin(t * SkinScenePainter._tau * 2) * .03, h * .15), _stroke(_a(0xFFFF9FC7), 4));
    }
    for (final (x, y, k) in [(.5, .93, 30.0), (.57, .95, 22.0), (.44, .96, 20.0)]) {
      _rr(c, w * x - k / 2, h * y - k * 2, k, k * 2.6, k * .4, 0xFFFFD166);
      c.drawOval(Rect.fromCenter(center: Offset(w * x, h * y - k * 1.9), width: k * .7, height: k * .34), _fill(_a(0xFFB87C22)));
    }
    c.drawPath(_wave(s, h * .945, 9, 1.8, 2), _fill(_a(0xFFE9D3A0)));
    // Estrela-do-mar e concha.
    c.drawPath(_starPath(Offset(w * .28, h * .968), 15, 7), _fill(_a(0xFFFF8A5C)));
    void fish(Offset o, double k, int hex, int stripe, double d) {
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(d, 1);
      final tail = math.sin(t * SkinScenePainter._tau * 12 + o.dy) * .25;
      _polygon(c, [Offset(-k * .8, 0), Offset(-k * 1.5, -k * (.55 + tail)), Offset(-k * 1.5, k * (.55 - tail))], hex);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: k * 2, height: k * 1.25), _fill(_a(hex)));
      c.drawOval(Rect.fromCenter(center: Offset(-k * .1, 0), width: k * .34, height: k * 1.16), _fill(_a(stripe)));
      c.drawCircle(Offset(k * .6, -k * .14), k * .15, _fill(_a(0xFF0A2A40)));
      c.restore();
    }

    for (var i = 0; i < 11 + _extra(8); i++) {
      final lane = _r(i, 540), d = i % 3 == 0 ? -1.0 : 1.0;
      final p = (_r(i, 541) + t * (1 + i % 2)) % 1;
      final x = (d > 0 ? p : 1 - p) * (w + 100) - 50;
      fish(Offset(x, h * (.12 + lane * .55) + math.sin(p * SkinScenePainter._tau * 3 + i) * 9), 8 + _r(i, 542) * 9, const [0xFFFFB454, 0xFF6FE0D2, 0xFFFF8FB5, 0xFFFFE36E][i % 4], const [0xFFFFFFFF, 0xFF1E8C93, 0xFFFFE3EE, 0xFF3A6EA5][i % 4], d);
    }
    for (var i = 0; i < 18 + _extra(26); i++) {
      final p = (_r(i, 543) + t * 2) % 1;
      c.drawCircle(Offset(_r(i, 544) * w + math.sin(p * 9 + i) * 8, h * (.92 - p * .95)), 2 + _r(i, 545) * 4.5, _stroke(_a(0xFFD5FAFF, .6), 1.4));
    }
  }

  // --------------------------------------------------------- Céu e clima

  // Eclipse: a lua cobre o sol, a coroa se acende e as estrelas aparecem.
  void _eclipse(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF0B0A17, 0xFF1B1330, 0xFF4A2338]);
    _stars(c, s, 70, .75, _a(0xFFFFEFD8, .9));
    final o = Offset(w * .5, h * .33), r = w * .23;
    // A lua passeia: total no meio do ciclo, anel de diamante nas pontas.
    final off = math.sin(t * SkinScenePainter._tau) * r * .2, total = 1 - (off.abs() / (r * .2)) * .5;
    _glow(c, o, r * 3.1, _a(0xFFFF9A4A, .3 + .16 * total));
    for (var i = 0; i < 40; i++) {
      final v = i * SkinScenePainter._tau / 40 + _r(i, 550) * .1;
      final len = r * (1.25 + _r(i, 551) * .75 + .1 * math.sin(t * SkinScenePainter._tau * 3 + i));
      final side = Offset.fromDirection(v + math.pi / 2, r * .07);
      final p = o + Offset.fromDirection(v, r * .9);
      _polygon(c, [p + side, p - side, o + Offset.fromDirection(v, len)], 0xFFFFE7B8, .16 + .12 * total);
    }
    c.drawCircle(o, r * 1.035, _fill(_a(0xFFFFE9B0)));
    c.drawCircle(o.translate(off, off * .3), r, _fill(_a(0xFF0B0A17)));
    for (var i = 0; i < 5; i++) {
      c.drawCircle(o.translate(off + (_r(i, 552) - .5) * r * 1.2, (_r(i, 553) - .5) * r * 1.2), r * (.06 + _r(i, 554) * .1), _fill(_a(0xFF17152A)));
    }
    final flash = o.translate(-(off >= 0 ? 1 : -1) * r, -r * .16);
    _glow(c, flash, r * .7, _a(0xFFFFFFFF, .9 * (1 - total)));
    // Serras em silhueta, com gente olhando.
    c.drawPath(_wave(s, h * .74, 26, 1.1, .4, amp2: 14), _fill(_a(0xFF2B1730)));
    c.drawPath(_wave(s, h * .84, 20, 1.6, 2.2, amp2: 10), _fill(_a(0xFF1A0F22)));
    for (final (x, k) in [(.27, 1.0), (.34, .72), (.72, 1.1)]) {
      final y = h * .845 + math.sin(x / 1 * SkinScenePainter._tau * 1.6 + 2.2) * 20;
      final p = _fill(_a(0xFF0B0712));
      c.drawCircle(Offset(w * x, y - 34 * k), 8 * k, p);
      _rr(c, w * x - 8 * k, y - 26 * k, 16 * k, 34 * k, 7, 0xFF0B0712);
      c.drawLine(Offset(w * x + 5 * k, y - 20 * k), Offset(w * x + 17 * k, y - 36 * k), _stroke(p.color, 4.4 * k));
    }
    for (var i = 0; i < 14 + _extra(24); i++) {
      final p = (_r(i, 555) + t) % 1;
      c.drawCircle(Offset(_r(i, 556) * w, h * (.98 - p * .5)), 1.4 + _r(i, 557) * 1.6, _fill(_a(0xFFFFB46A, .8 * math.sin(p * math.pi))));
    }
  }

  // Meteoros: riscos de luz sobre o lago e o observatório.
  void _meteors(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF071330, 0xFF14285A, 0xFF35528F]);
    _stars(c, s, 90, .7, _a(0xFFEAF3FF, .95));
    // Faixa da galáxia.
    for (var i = 0; i < 9; i++) {
      _glow(c, Offset(w * (i / 8), h * (.5 - i * .045)), w * .22, _a(i.isEven ? 0xFF7FA8F5 : 0xFFB99CF2, .13));
    }
    for (var i = 0; i < 11 + _extra(12); i++) {
      final speed = 2 + i % 3, p = (_r(i, 560) + t * speed) % 1;
      // Cada um risca rápido e espera a vez.
      if (p > .4) continue;
      final k = p / .4, from = Offset(w * (.2 + _r(i, 561) * 1.1), -20 + h * _r(i, 562) * .3);
      final head = from + Offset(-w * .75, h * .42) * k;
      final tail = head + Offset(w * .75, -h * .42) * (.26 * math.sin(k * math.pi));
      final fade = math.sin(k * math.pi);
      c.drawLine(
          head,
          tail,
          Paint()
            ..strokeWidth = 3.4
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(colors: [_a(0xFFFFFFFF, fade), _a(0xFF8FC4FF, 0)]).createShader(Rect.fromPoints(head, tail)));
      _glow(c, head, 17, _a(0xFFBFE0FF, .9 * fade));
      c.drawCircle(head, 2.6, _fill(_a(0xFFFFFFFF, fade)));
    }
    c.drawPath(_wave(s, h * .72, 24, 1.3, 1.5, amp2: 12), _fill(_a(0xFF10214A)));
    _pines(c, s, h * .76, w * .07, 4, _a(0xFF0A1533));
    // Observatório com a fenda acesa.
    final o = Offset(w * .74, h * .735);
    _rr(c, o.dx - 35, o.dy - 30, 70, 46, 3, 0xFFDCE6F7);
    c.drawArc(Rect.fromCenter(center: o.translate(0, -30), width: 82, height: 78), math.pi, math.pi, true, _fill(_a(0xFFB4C5E4)));
    c.save();
    c.translate(o.dx, o.dy - 34);
    c.rotate(-.5 + math.sin(t * SkinScenePainter._tau) * .16);
    _polygon(c, [const Offset(-5, 0), const Offset(5, 0), const Offset(8, -36), const Offset(-8, -36)], 0xFFFFE9A8);
    _rr(c, -5, -55, 10, 44, 3, 0xFF46598A);
    c.restore();
    _rr(c, o.dx - 8, o.dy - 8, 16, 24, 7, 0xFFFFE9A8);
    // Lago espelhando o céu.
    c.drawRect(Rect.fromLTRB(0, h * .82, w, h), _fill(_a(0xFF1B3570)));
    for (var i = 0; i < 26; i++) {
      final y = h * (.83 + _r(i, 563) * .16), len = 16 + _r(i, 564) * 44;
      final x = _r(i, 565) * w + math.sin(t * SkinScenePainter._tau * 2 + i) * 9;
      c.drawLine(Offset(x, y), Offset(x + len, y), _stroke(_a(0xFFA9CCFF, .2 + .3 * _r(i, 566)), 2));
    }
  }

  // Neblina: pinheiros em camadas, bruma passando e um lampião aceso.
  void _fog(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFDDE5E8, 0xFFC7D3D8, 0xFFAFBFC6]);
    c.drawCircle(Offset(w * .7, h * .16), w * .1, _fill(_a(0xFFFFFFFF, .75)));
    _glow(c, Offset(w * .7, h * .16), w * .34, _a(0xFFFFFFFF, .7));
    void mist(double y, double tall, double alpha, int seed, double speed) {
      for (var i = 0; i < 6; i++) {
        final x = ((_r(i, seed) + t * speed) % 1 * 1.8 - .4) * w;
        final box = Rect.fromCenter(center: Offset(x, y + (_r(i, seed + 1) - .5) * tall), width: w * (.7 + _r(i, seed + 2) * .5), height: tall);
        c.drawOval(
            box,
            Paint()
              ..shader = RadialGradient(colors: [_a(0xFFF4F8F9, alpha), _a(0xFFF4F8F9, 0)]).createShader(box));
      }
    }

    void trees(double y, double k, int hex, int seed) {
      for (var i = 0; i < 9; i++) {
        final x = w * (i / 8) + (_r(i, seed) - .5) * 30, tall = h * k * (.75 + _r(i, seed + 1) * .5);
        for (var q = 0; q < 4; q++) {
          final top = y - tall + tall * q * .2, half = tall * (.09 + q * .055);
          _polygon(c, [Offset(x, top), Offset(x + half, top + tall * .34), Offset(x - half, top + tall * .34)], hex);
        }
        c.drawRect(Rect.fromLTWH(x - 3, y - tall * .1, 6, tall * .14), _fill(_a(hex)));
      }
      c.drawRect(Rect.fromLTRB(0, y - 16, w, h), _fill(_a(hex)));
    }

    trees(h * .5, .2, 0xFFA3B4BB, 570);
    mist(h * .48, h * .13, .85, 572, 1);
    trees(h * .67, .25, 0xFF7E939C, 575);
    mist(h * .66, h * .14, .8, 577, 2);
    trees(h * .84, .3, 0xFF546A73, 580);
    // Caminho e lampião.
    _polygon(c, [Offset(w * .42, h * .84), Offset(w * .5, h * .84), Offset(w * .78, h), Offset(w * .18, h)], 0xFF8FA1A8);
    final l = Offset(w * .22, h * .68);
    c.drawLine(l, Offset(l.dx, h * .93), _stroke(_a(0xFF2E3D44), 6));
    final lit = .85 + .15 * math.sin(t * SkinScenePainter._tau * 5) * math.sin(t * SkinScenePainter._tau * 3);
    _glow(c, l, w * .32, _a(0xFFFFD48A, .8 * lit));
    _rr(c, l.dx - 12, l.dy - 17, 24, 30, 4, 0xFFFFE4AE);
    _polygon(c, [l.translate(-17, -17), l.translate(17, -17), l.translate(0, -32)], 0xFF2E3D44);
    _rr(c, l.dx - 14, l.dy + 11, 28, 5, 2, 0xFF2E3D44);
    mist(h * .86, h * .15, .72, 583, 2);
    mist(h * .97, h * .16, .85, 586, 1);
    for (var i = 0; i < _extra(18); i++) {
      final p = (_r(i, 588) + t * 2) % 1;
      c.drawCircle(Offset(_r(i, 589) * w, h * (1 - p)), 2.4, _fill(_a(0xFFFFFFFF, math.sin(p * math.pi))));
    }
  }

  // ------------------------------------------------------------- Lugares

  // Museu: parede vermelha, quadros, colunas e a luz correndo as obras.
  void _museum(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF6B2737, 0xFF5B1F2E, 0xFF4A1825]);
    for (var i = 0; i < 14; i++) {
      for (var j = 0; j < 9; j++) {
        c.save();
        c.translate(w * j / 8 + (i.isOdd ? w / 16 : 0), h * i / 16);
        c.rotate(math.pi / 4);
        c.drawRect(const Rect.fromLTWH(-6, -6, 12, 12), _stroke(_a(0xFFE9B96B, .12), 1.4));
        c.restore();
      }
    }
    void frame(Rect r, void Function() art) {
      c.drawRect(r.inflate(13).shift(const Offset(5, 7)), _fill(_a(0xFF1D0810, .4)));
      c.drawRect(r.inflate(13), _fill(_a(0xFFD8A24A)));
      c.drawRect(r.inflate(8), _stroke(_a(0xFFF7DA95), 2.4));
      c.drawRect(r.inflate(3), _fill(_a(0xFF8A5F22)));
      c.save();
      c.clipRect(r);
      art();
      c.restore();
    }

    // Obras inventadas: paisagem, retrato geométrico e abstrato.
    final a = Rect.fromLTWH(w * .1, h * .1, w * .42, h * .15);
    frame(a, () {
      c.drawRect(a, _fill(_a(0xFFF7D9A8)));
      c.drawCircle(Offset(a.right - a.width * .28, a.top + a.height * .36), a.height * .17, _fill(_a(0xFFE8743B)));
      for (final (i, hex) in [0xFF8BB8A8, 0xFF4F8C86, 0xFF2D5C66].indexed) {
        final p = Path()..moveTo(a.left, a.bottom);
        for (var k = 0; k <= 20; k++) {
          p.lineTo(a.left + a.width * k / 20, a.top + a.height * (.56 + i * .14) + math.sin(k * .5 + i * 2) * 9);
        }
        c.drawPath(p..lineTo(a.right, a.bottom), _fill(_a(hex)));
      }
    });
    final b = Rect.fromLTWH(w * .67, h * .12, w * .22, h * .17);
    frame(b, () {
      c.drawRect(b, _fill(_a(0xFF2D5C66)));
      _polygon(c, [Offset(b.center.dx, b.top + b.height * .5), b.bottomLeft, b.bottomRight], 0xFFE8B0A0);
      c.drawOval(Rect.fromCenter(center: b.center.translate(0, -b.height * .1), width: b.width * .48, height: b.height * .44), _fill(_a(0xFFF7D9A8)));
      c.drawArc(Rect.fromCenter(center: b.center.translate(0, -b.height * .16), width: b.width * .6, height: b.height * .46), math.pi, math.pi, true, _fill(_a(0xFF3B1A20)));
      for (final d in [-1.0, 1.0]) {
        c.drawCircle(b.center.translate(d * b.width * .1, -b.height * .08), 2.2, _fill(_a(0xFF3B1A20)));
      }
    });
    final d2 = Rect.fromLTWH(w * .16, h * .37, w * .26, h * .14);
    frame(d2, () {
      c.drawRect(d2, _fill(_a(0xFFFBF3E4)));
      c.drawRect(Rect.fromLTWH(d2.left, d2.top, d2.width * .45, d2.height * .6), _fill(_a(0xFF3C62C9)));
      c.drawCircle(d2.center.translate(d2.width * .16, d2.height * .1), d2.height * .3, _fill(_a(0xFFE8743B)));
      _polygon(c, [d2.bottomLeft, d2.bottomLeft.translate(d2.width * .5, 0), d2.bottomLeft.translate(d2.width * .2, -d2.height * .6)], 0xFFF0C24B);
    });
    // Foco de luz que visita cada quadro.
    final aim = Offset(w * .5 + math.sin(t * SkinScenePainter._tau) * w * .3, h * .22);
    final lamp = Offset(w * .5, -14);
    c.drawPath(
        Path()
          ..moveTo(lamp.dx - 7, lamp.dy)
          ..lineTo(aim.dx - w * .2, h * .56)
          ..lineTo(aim.dx + w * .2, h * .56)
          ..lineTo(lamp.dx + 7, lamp.dy),
        Paint()
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_a(0xFFFFF0C2, .34), _a(0xFFFFF0C2, .02)]).createShader(Rect.fromLTWH(0, 0, w, h * .56)));
    // Rodapé, piso e cordão.
    final floor = h * .8;
    c.drawRect(Rect.fromLTRB(0, floor - 18, w, floor), _fill(_a(0xFFE6D3B8)));
    c.drawRect(Rect.fromLTRB(0, floor, w, h), _fill(_a(0xFFB98554)));
    for (var i = -6; i <= 6; i++) {
      c.drawLine(Offset(w * .5 + i * w * .1, floor), Offset(w * .5 + i * w * .24, h), _stroke(_a(0xFF8F6239, .7), 2));
    }
    // Vaso no pedestal.
    final v = Offset(w * .73, floor + 12);
    _rr(c, v.dx - 29, v.dy - h * .13, 58, h * .13, 2, 0xFFF1E7D6);
    _rr(c, v.dx - 35, v.dy - h * .13 - 8, 70, 11, 2, 0xFFFFFBF2);
    final y = v.dy - h * .13 - 8;
    c.drawPath(
        Path()
          ..moveTo(v.dx - 13, y - 66)
          ..lineTo(v.dx + 13, y - 66)
          ..quadraticBezierTo(v.dx + 4, y - 52, v.dx + 26, y - 34)
          ..quadraticBezierTo(v.dx + 26, y - 8, v.dx + 11, y)
          ..lineTo(v.dx - 11, y)
          ..quadraticBezierTo(v.dx - 26, y - 8, v.dx - 26, y - 34)
          ..quadraticBezierTo(v.dx - 4, y - 52, v.dx - 13, y - 66),
        _fill(_a(0xFFD96A3B)));
    c.drawRect(Rect.fromLTWH(v.dx - 25, y - 34, 50, 8), _fill(_a(0xFF3B1A20)));
    for (final x in [.08, .32, .56]) {
      _rr(c, w * x - 4, floor + 26, 8, 62, 3, 0xFFD8A24A);
      c.drawCircle(Offset(w * x, floor + 24), 8, _fill(_a(0xFFF7DA95)));
      c.drawOval(Rect.fromCenter(center: Offset(w * x, floor + 89), width: 34, height: 9), _fill(_a(0xFFD8A24A)));
      if (x < .5) {
        c.drawPath(
            Path()
              ..moveTo(w * x, floor + 34)
              ..quadraticBezierTo(w * (x + .12), floor + 70 + math.sin(t * SkinScenePainter._tau * 2 + x * 9) * 5, w * (x + .24), floor + 34),
            _stroke(_a(0xFFC2354F), 8));
      }
    }
    for (var i = 0; i < 14 + _extra(22); i++) {
      final p = (_r(i, 590) + t) % 1;
      c.drawCircle(Offset(_r(i, 591) * w, h * (.75 - p * .7)), 1.4, _fill(_a(0xFFFFF0C2, .7 * math.sin(p * math.pi))));
    }
  }

  // Feira Livre: barracas listradas cheias de frutas e bandeirolas.
  void _market(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF9EDCF2, 0xFFCDEEF3, 0xFFFFF1D0]);
    _glow(c, Offset(w * .15, h * .08), w * .4, _a(0xFFFFE07A, .8));
    c.drawCircle(Offset(w * .15, h * .08), w * .08, _fill(_a(0xFFFFD34D)));
    for (var i = 0; i < 3; i++) {
      _cloud(c, Offset(((_r(i, 600) + t) % 1 * 1.5 - .25) * w, h * (.07 + i * .06)), .8, _a(0xFFFFFFFF, .9));
    }
    // Casinhas do fundo.
    for (final (i, hex) in [0xFFF7B267, 0xFF7FC8A9, 0xFFF4845F, 0xFF8FB8DE, 0xFFF2C14E].indexed) {
      final x = w * i / 5, top = h * (.24 + _r(i, 601) * .05);
      c.drawRect(Rect.fromLTRB(x, top, x + w / 5 + 1, h * .6), _fill(_a(hex, .75)));
      _polygon(c, [Offset(x - 4, top), Offset(x + w / 5 + 4, top), Offset(x + w / 10, top - h * .04)], 0xFFB5563C, .8);
      for (final q in [.25, .62]) {
        _rr(c, x + w / 5 * q, top + 18, 12, 20, 6, 0xFFFFFFFF, .85);
      }
    }
    void stall(double x, double y, double k, int hex, void Function(Offset o) goods) {
      final wide = w * k, left = w * x;
      for (final d in [.04, .93]) {
        c.drawRect(Rect.fromLTWH(left + wide * d, y, 6, h * .2), _fill(_a(0xFF8F6239)));
      }
      // Toldo que balança com o vento.
      const n = 8;
      for (var i = 0; i < n; i++) {
        final a = left + wide * i / n, b = a + wide / n + .5, drop = math.sin(t * SkinScenePainter._tau * 2 + i * .7 + x * 9) * 3;
        final paint = _fill(_a(i.isEven ? hex : 0xFFFFFFFF));
        c.drawRect(Rect.fromLTRB(a, y - h * .045, b, y + 8), paint);
        c.drawOval(Rect.fromLTRB(a, y - 4, b, y + 20 + drop), paint);
      }
      // Banca inclinada com caixotes.
      final top = y + h * .115;
      for (var i = 0; i < 3; i++) {
        goods(Offset(left + wide * (.18 + i * .32), top - 4));
      }
      for (var i = 0; i < 3; i++) {
        _rr(c, left + wide * (.03 + i * .32), top, wide * .3, h * .045, 3, 0xFFC98B4E);
        c.drawLine(Offset(left + wide * (.05 + i * .32), top + h * .022), Offset(left + wide * (.31 + i * .32), top + h * .022), _stroke(_a(0xFF8F6239), 2.4));
      }
      c.drawRect(Rect.fromLTWH(left, top + h * .045, wide, h * .075), _fill(_a(hex)));
      c.drawRect(Rect.fromLTWH(left, top + h * .045, wide, 6), _fill(_a(0xFF8F6239)));
    }

    void pile(Offset o, int hex, int leaf) {
      for (final (dx, dy) in const [(-13.0, 0.0), (0.0, 0.0), (13.0, 0.0), (-7.0, -11.0), (7.0, -11.0), (0.0, -21.0)]) {
        c.drawCircle(o.translate(dx, dy), 8.4, _fill(_a(hex)));
        c.drawCircle(o.translate(dx - 2.4, dy - 2.6), 2.2, _fill(_a(0xFFFFFFFF, .5)));
      }
      c.drawOval(Rect.fromCenter(center: o.translate(4, -30), width: 9, height: 5), _fill(_a(leaf)));
    }

    void bananas(Offset o) {
      for (var i = 0; i < 4; i++) {
        c.drawArc(Rect.fromCenter(center: o.translate(-5 + i * 4.0, -16), width: 34, height: 38), .5, 1.7, false, _stroke(_a(i.isEven ? 0xFFFFD34D : 0xFFF2B72E), 7));
      }
    }

    var n = 0;
    stall(.03, h * .47, .52, 0xFFE8503A, (o) => pile(o, const [0xFFF58A2E, 0xFFE33E3E, 0xFF7FBF3F][n++ % 3], 0xFF3E8F45));
    n = 0;
    stall(.6, h * .52, .5, 0xFF2F9E6B, (o) => n++ == 1 ? pile(o, 0xFFB565C9, 0xFF3E8F45) : bananas(o));
    c.drawRect(Rect.fromLTRB(0, h * .74, w, h), _fill(_a(0xFFD9C4A0)));
    for (var i = 0; i < 40; i++) {
      final row = i ~/ 8;
      _rr(c, w * (i % 8) / 8 + (row.isOdd ? w / 16 : 0) - 4, h * (.75 + row * .05), w / 8 - 5, h * .042, 7, i % 3 == 0 ? 0xFFC9B18A : 0xFFE4D2B2);
    }
    // Melancias no chão.
    for (final (x, y, k) in [(.16, .87, 34.0), (.32, .9, 28.0), (.84, .88, 38.0)]) {
      final o = Offset(w * x, h * y);
      c.drawOval(Rect.fromCenter(center: o, width: k * 2.2, height: k * 1.6), _fill(_a(0xFF3E8F45)));
      for (var i = -1; i <= 1; i++) {
        c.drawArc(Rect.fromCenter(center: o, width: k * (.5 + i.abs() * .9), height: k * 1.6), i >= 0 ? -1.5 : 1.6, 3, false, _stroke(_a(0xFF246B33), 4));
      }
    }
    // Bandeirolas entre os postes.
    final line = Path()
      ..moveTo(0, h * .17)
      ..quadraticBezierTo(w * .5, h * .25, w, h * .15);
    c.drawPath(line, _stroke(_a(0xFF8F6239), 2));
    for (final m in line.computeMetrics()) {
      for (var i = 0; i < 11; i++) {
        final o = m.getTangentForOffset(m.length * (i + .5) / 11)!.position;
        _polygon(c, [o.translate(-10, 0), o.translate(10, 0), o.translate(math.sin(t * SkinScenePainter._tau * 3 + i) * 4, 22)], const [0xFFE8503A, 0xFFFFD34D, 0xFF2F9E6B, 0xFF3C82C9][i % 4]);
      }
    }
    for (var i = 0; i < 5 + _extra(16); i++) {
      final p = (_r(i, 605) + t * 2) % 1;
      c.drawPath(_starPath(Offset(_r(i, 606) * w, h * (.8 - p * .6)), 5, 2), _fill(_a(0xFFFFD34D, math.sin(p * math.pi))));
    }
  }

  // Castelo: torres com flâmulas, ponte e o dragão de pipa ao longe.
  void _castle(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF5B6FC4, 0xFFA99BDD, 0xFFFFD0B8]);
    _glow(c, Offset(w * .5, h * .6), w * .9, _a(0xFFFFF0C8, .6));
    for (var i = 0; i < 4; i++) {
      _cloud(c, Offset(((_r(i, 610) + t) % 1 * 1.5 - .25) * w, h * (.06 + i * .09)), .8 + _r(i, 611) * .5, _a(0xFFFFFFFF, .65));
    }
    c.drawPath(_wave(s, h * .7, 26, 1, 2), _fill(_a(0xFF8C93C9)));
    void tower(double x, double top, double wide, int hex, int roof) {
      final left = w * x - wide / 2;
      c.drawRect(Rect.fromLTRB(left, top, left + wide, h * .84), _fill(_a(hex)));
      c.drawRect(Rect.fromLTRB(left + wide * .72, top, left + wide, h * .84), _fill(_a(0xFF3B3566, .16)));
      for (var i = 0; i < 4; i++) {
        c.drawRect(Rect.fromLTWH(left - 5 + i * (wide + 10) / 3.6, top - 13, wide / 5.4, 15), _fill(_a(hex)));
      }
      c.drawRect(Rect.fromLTWH(left - 5, top - 1, wide + 10, 11), _fill(_a(0xFFB9B2D6)));
      _polygon(c, [Offset(left - 2, top - 11), Offset(left + wide + 2, top - 11), Offset(left + wide / 2, top - wide * 1.3)], roof);
      final f = Offset(left + wide / 2, top - wide * 1.3);
      c.drawLine(f, f.translate(0, -26), _stroke(_a(0xFF3B3566), 2.4));
      final flag = Path()..moveTo(f.dx, f.dy - 26);
      for (var i = 0; i <= 8; i++) {
        flag.lineTo(f.dx + i * 3.6, f.dy - 26 + math.sin(i * .8 - t * SkinScenePainter._tau * 6) * 2.4 + i * .5);
      }
      c.drawPath(
          flag
            ..lineTo(f.dx + 20, f.dy - 18)
            ..lineTo(f.dx + 27, f.dy - 11)
            ..lineTo(f.dx, f.dy - 13)
            ..close(),
          _fill(_a(0xFFFFC94D)));
      for (var i = 0; i < 3; i++) {
        final y = top + 28 + i * h * .085;
        if (y > h * .76) break;
        final on = .55 + .45 * math.sin(t * SkinScenePainter._tau * 2 + x * 11 + i * 2);
        _rr(c, left + wide / 2 - 6, y, 12, 21, 6, 0xFF3B3566);
        _rr(c, left + wide / 2 - 4, y + 2, 8, 17, 4, 0xFFFFE08A, on);
      }
    }

    tower(.3, h * .4, w * .13, 0xFFD9D3EC, 0xFF7A4FB0);
    tower(.7, h * .37, w * .14, 0xFFD9D3EC, 0xFF7A4FB0);
    tower(.5, h * .33, w * .17, 0xFFEAE5F6, 0xFFC2486B);
    c.drawRect(Rect.fromLTRB(w * .14, h * .62, w * .86, h * .84), _fill(_a(0xFFE2DDF2)));
    for (var i = 0; i < 11; i++) {
      c.drawRect(Rect.fromLTWH(w * (.14 + i * .068), h * .6, w * .04, h * .03), _fill(_a(0xFFE2DDF2)));
    }
    for (var i = 0; i < 22; i++) {
      _rr(c, w * (.17 + _r(i, 612) * .62), h * (.64 + _r(i, 613) * .15), 22, 9, 2, 0xFFC3BBDF, .7);
    }
    tower(.14, h * .5, w * .16, 0xFFEAE5F6, 0xFFC2486B);
    tower(.86, h * .5, w * .16, 0xFFEAE5F6, 0xFFC2486B);
    // Portão e ponte.
    c.drawPath(
        Path()
          ..moveTo(w * .4, h * .84)
          ..lineTo(w * .4, h * .74)
          ..arcToPoint(Offset(w * .6, h * .74), radius: Radius.circular(w * .1))
          ..lineTo(w * .6, h * .84),
        _fill(_a(0xFF4B3A5E)));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(w * (.42 + i * .04), h * .71), Offset(w * (.42 + i * .04), h * .84), _stroke(_a(0xFF8F83B0), 3));
    }
    c.drawPath(_wave(s, h * .83, 8, 1.4, 0), _fill(_a(0xFF5FA36A)));
    c.drawRect(Rect.fromLTRB(0, h * .89, w, h), _fill(_a(0xFF4F7FC4)));
    for (var i = 0; i < 12; i++) {
      final x = _r(i, 614) * w + math.sin(t * SkinScenePainter._tau * 2 + i) * 9, y = h * (.905 + _r(i, 615) * .09);
      c.drawLine(Offset(x, y), Offset(x + 30, y), _stroke(_a(0xFFCFE4FF, .5), 2.4));
    }
    _polygon(c, [Offset(w * .4, h * .84), Offset(w * .6, h * .84), Offset(w * .72, h), Offset(w * .28, h)], 0xFF9C6B43);
    for (var i = 0; i < 6; i++) {
      final k = i / 6;
      c.drawLine(Offset(w * (.4 - .12 * k), h * (.84 + .16 * k)), Offset(w * (.6 + .12 * k), h * (.84 + .16 * k)), _stroke(_a(0xFF6F4729), 3));
    }
    // Andorinhas dando a volta nas torres.
    for (var i = 0; i < 5 + _extra(5); i++) {
      final v = t * SkinScenePainter._tau * 2 + i * 1.25;
      final o = Offset(w * .5 + math.cos(v) * w * .42, h * .28 + math.sin(v) * h * .06 + i * 5), up = math.sin(t * SkinScenePainter._tau * 24 + i) * 6;
      c.drawPath(
          Path()
            ..moveTo(o.dx - 10, o.dy - up)
            ..quadraticBezierTo(o.dx - 4, o.dy - 3, o.dx, o.dy)
            ..quadraticBezierTo(o.dx + 4, o.dy - 3, o.dx + 10, o.dy - up),
          _stroke(_a(0xFF3B3566), 2.6));
    }
  }

  // ------------------------------------------------------- Retrô e código

  // Fliperama: carpete espacial, máquinas acesas e fichas caindo.
  void _arcade(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF140A2E, 0xFF23104A, 0xFF140A2E]);
    const tones = [0xFFFF3D9A, 0xFF27E0E8, 0xFFFFD23F, 0xFF7CFF6B];
    for (var i = 0; i < 26; i++) {
      final o = Offset(_r(i, 620) * w, _r(i, 621) * h * .5), hex = tones[i % 4];
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(_r(i, 622) * 6);
      switch (i % 3) {
        case 0:
          _polygon(c, [const Offset(0, -9), const Offset(9, 8), const Offset(-9, 8)], hex, .34);
        case 1:
          c.drawCircle(Offset.zero, 7, _stroke(_a(hex, .34), 3));
        default:
          c.drawPath(
              Path()
                ..moveTo(-14, 0)
                ..lineTo(-7, -7)
                ..lineTo(0, 0)
                ..lineTo(7, -7)
                ..lineTo(14, 0),
              _stroke(_a(hex, .34), 3));
      }
      c.restore();
    }
    // Letreiro de setas correndo.
    for (var i = 0; i < 9; i++) {
      final on = ((t * 24).floor() + i) % 3 == 0 ? 1.0 : .3;
      final x = w * (.1 + i * .1);
      c.drawPath(
          Path()
            ..moveTo(x - 7, h * .1 - 10)
            ..lineTo(x + 5, h * .1)
            ..lineTo(x - 7, h * .1 + 10),
          _stroke(_a(tones[0], on), 5));
    }
    void cabinet(double x, double k, int hex, int seed) {
      final wide = w * .27 * k, left = w * x - wide / 2, base = h * .9, top = base - h * .5 * k;
      _glow(c, Offset(w * x, top + h * .16 * k), wide * 1.1, _a(hex, .34));
      _rr(c, left, top, wide, base - top, 9, 0xFF0D0620);
      _rr(c, left, top, wide * .08, base - top, 4, hex);
      _rr(c, left + wide * .92, top, wide * .08, base - top, 4, hex);
      _rr(c, left + wide * .1, top + 7, wide * .8, h * .05 * k, 4, hex);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(Offset(left + wide * (.2 + i * .15), top + 7 + h * .025 * k), 4 * k, _fill(_a(0xFFFFFFFF, ((t * 32).floor() + i + seed) % 5 == 0 ? 1 : .35)));
      }
      final scr = Rect.fromLTWH(left + wide * .13, top + h * .075 * k, wide * .74, h * .17 * k);
      c.drawRRect(RRect.fromRectAndRadius(scr, const Radius.circular(7)), _fill(_a(0xFF050914)));
      c.save();
      c.clipRect(scr);
      final u = scr.width / 16;
      void px(num a, num b, int color, [num sw = 1, num sh = 1]) =>
          c.drawRect(Rect.fromLTWH(scr.left + a * u, scr.top + b * u, sw * u + .4, sh * u + .4), _fill(_a(color)));
      switch (seed) {
        case 0:
          // Nave contra blocos que descem em passinhos.
          final step = (t * 16).floor() % 4;
          for (var i = 0; i < 12; i++) {
            px(2 + (i % 4) * 3 + (step < 2 ? step : 4 - step), 2 + (i ~/ 4) * 2.4, tones[(i ~/ 4) + 1], 2, 1.4);
          }
          final ship = 6 + math.sin(t * SkinScenePainter._tau * 2) * 5;
          px(ship, 15, tones[1], 3);
          px(ship + 1, 14, tones[1]);
          px(ship + 1, 13 - (t * 96) % 9, 0xFFFFFFFF, 1, 1.4);
        case 1:
          // Corrida: a pista vem na direção da tela.
          px(0, 0, 0xFF27306B, 16, 7);
          px(0, 7, 0xFF1B8A5A, 16, 12);
          _polygon(c, [Offset(scr.center.dx - u, scr.top + 7 * u), Offset(scr.center.dx + u, scr.top + 7 * u), Offset(scr.right, scr.bottom), Offset(scr.left, scr.bottom)], 0xFF3A3A4E);
          for (var i = 0; i < 4; i++) {
            final p = (t * 12 + i / 4) % 1;
            px(8 - p * .5, 7 + p * p * 12, 0xFFFFFFFF, .3 + p, .4 + p * 1.6);
          }
          px(6 + math.sin(t * SkinScenePainter._tau * 2) * 2.6, 14.6, tones[0], 4, 2);
        default:
          // Raquetes e a bolinha.
          final bx = 8 + math.asin(math.sin(t * SkinScenePainter._tau * 4)) * 3.7, by = 8 + math.asin(math.sin(t * SkinScenePainter._tau * 6)) * 3.4;
          for (var i = 0; i < 8; i++) {
            px(7.8, i * 2.4, 0xFF3B4A7A, .5, 1.2);
          }
          px(1, by - 2, tones[1], 1, 4);
          px(14, by - 2, tones[0], 1, 4);
          px(bx, by, 0xFFFFFFFF, 1.1, 1.1);
      }
      for (var y = scr.top; y < scr.bottom; y += 4) {
        c.drawRect(Rect.fromLTWH(scr.left, y, scr.width, 1.4), _fill(_a(0xFF000000, .28)));
      }
      c.restore();
      final pad = scr.bottom + 10;
      _polygon(c, [Offset(left + wide * .06, pad), Offset(left + wide * .94, pad), Offset(left + wide * 1.02, pad + h * .05 * k), Offset(left - wide * .02, pad + h * .05 * k)], 0xFF3A1D70);
      c.drawLine(Offset(left + wide * .27, pad + 18 * k), Offset(left + wide * .27 + math.sin(t * SkinScenePainter._tau * 6 + seed) * 6, pad - 6), _stroke(_a(0xFFB9B2D6), 4));
      c.drawCircle(Offset(left + wide * .27 + math.sin(t * SkinScenePainter._tau * 6 + seed) * 6, pad - 8), 7 * k, _fill(_a(tones[0])));
      for (var i = 0; i < 3; i++) {
        c.drawCircle(Offset(left + wide * (.55 + i * .15), pad + 15 * k), 5.4 * k, _fill(_a(tones[i + 1])));
      }
      _rr(c, left + wide * .36, pad + h * .09 * k, wide * .28, h * .07 * k, 3, 0xFF3A1D70);
      c.drawRect(Rect.fromLTWH(left + wide * .47, pad + h * .105 * k, 4, 15 * k), _fill(_a(tones[2])));
    }

    c.drawRect(Rect.fromLTRB(0, h * .87, w, h), _fill(_a(0xFF35185F)));
    cabinet(.18, .88, tones[1], 1);
    cabinet(.83, .88, tones[2], 2);
    cabinet(.5, 1.12, tones[0], 0);
    for (var i = 0; i < 9 + _extra(22); i++) {
      final p = (_r(i, 623) + t * (2 + i % 2)) % 1, face = math.cos(t * SkinScenePainter._tau * 12 + i).abs();
      final o = Offset(_r(i, 624) * w, p * h * 1.06 - 20);
      c.drawOval(Rect.fromCenter(center: o, width: 16 * face + 3, height: 16), _fill(_a(0xFFD89B1E)));
      c.drawOval(Rect.fromCenter(center: o, width: 11 * face + 2, height: 11), _fill(_a(0xFFFFE27A)));
    }
  }

  // TV de Tubo: sala com a televisão trocando de canal.
  void _tubeTv(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF3E5C5A, 0xFF35504F, 0xFF2B4241]);
    // Papel de parede de gotas geométricas.
    for (var i = 0; i < 48; i++) {
      final row = i ~/ 6, o = Offset(w * ((i % 6) + (row.isOdd ? .5 : 0)) / 5, h * row * .092);
      c.drawOval(Rect.fromCenter(center: o, width: w * .13, height: h * .08), _fill(_a(0xFFE3A857, .15)));
      c.drawOval(Rect.fromCenter(center: o.translate(0, h * .008), width: w * .08, height: h * .05), _fill(_a(0xFFD96C47, .22)));
      c.drawOval(Rect.fromCenter(center: o.translate(0, h * .015), width: w * .035, height: h * .022), _fill(_a(0xFFF5E6C5, .28)));
    }
    final floor = h * .82;
    c.drawRect(Rect.fromLTRB(0, floor, w, h), _fill(_a(0xFF7A4B2C)));
    for (var i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(0, floor + i * h * .04, w, 2), _fill(_a(0xFF5A351E)));
    }
    c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .92), width: w * .95, height: h * .11), _fill(_a(0xFFD96C47)));
    c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .92), width: w * .74, height: h * .08), _fill(_a(0xFFE3A857)));
    // Móvel e televisão.
    _rr(c, w * .1, h * .7, w * .8, h * .09, 6, 0xFF9C6237);
    for (final x in [.17, .8]) {
      _polygon(c, [Offset(w * x, h * .79), Offset(w * (x + .04), h * .79), Offset(w * (x + .03), h * .87), Offset(w * (x + .012), h * .87)], 0xFF5A351E);
    }
    for (final x in [.14, .52]) {
      _rr(c, w * x, h * .715, w * .34, h * .06, 4, 0xFFB87845);
      c.drawCircle(Offset(w * (x + .17), h * .745), 5, _fill(_a(0xFFF5E6C5)));
    }
    final tv = Rect.fromLTWH(w * .14, h * .4, w * .72, h * .3);
    for (final d in [-1.0, 1.0]) {
      final tip = Offset(tv.center.dx + d * (w * .2 + math.sin(t * SkinScenePainter._tau * 2) * 5), tv.top - h * .13);
      c.drawLine(Offset(tv.center.dx, tv.top), tip, _stroke(_a(0xFFCFD8D6), 4));
      c.drawCircle(tip, 6, _fill(_a(0xFFF5E6C5)));
    }
    c.drawRRect(RRect.fromRectAndRadius(tv, const Radius.circular(24)), _fill(_a(0xFFD96C47)));
    c.drawRRect(RRect.fromRectAndRadius(tv.deflate(6), const Radius.circular(19)), _stroke(_a(0xFFF19A74), 3));
    final scr = Rect.fromLTWH(tv.left + 18, tv.top + 18, tv.width * .7, tv.height - 36);
    final glass = RRect.fromRectAndRadius(scr, const Radius.circular(28));
    _glow(c, scr.center, w * .56, _a(0xFFBFF3E8, .28));
    c.drawRRect(glass.inflate(5), _fill(_a(0xFF2A1C16)));
    c.save();
    c.clipRRect(glass);
    // Três canais; entre um e outro passa o chiado, sem piscar a tela.
    final ch = (t * 3).floor() % 3, k = (t * 3) % 1;
    final bw = scr.width / 7;
    if (ch == 0) {
      for (final (i, hex) in [0xFFF3EFE2, 0xFFF0CE4B, 0xFF55C8C4, 0xFF69BE5B, 0xFFC95FB0, 0xFFD9503F, 0xFF3C62C9].indexed) {
        c.drawRect(Rect.fromLTWH(scr.left + i * bw, scr.top, bw + 1, scr.height), _fill(_a(hex)));
      }
      c.drawRect(Rect.fromLTWH(scr.left, scr.bottom - scr.height * .22, scr.width, scr.height * .22), _fill(_a(0xFF20232B)));
    } else if (ch == 1) {
      c.drawRect(scr, _fill(_a(0xFF8FD0F7)));
      c.drawCircle(Offset(scr.left + scr.width * .75, scr.top + scr.height * .3), 20, _fill(_a(0xFFFFE07A)));
      c.drawRect(Rect.fromLTWH(scr.left, scr.bottom - scr.height * .3, scr.width, scr.height * .3), _fill(_a(0xFF69BE5B)));
      final o = Offset(scr.left + scr.width * k, scr.bottom - scr.height * .3 - math.sin(k * SkinScenePainter._tau * 4).abs() * 28);
      _rr(c, o.dx - 13, o.dy - 24, 26, 24, 6, 0xFFD9503F);
      c.drawCircle(o.translate(5, -15), 3, _fill(_a(0xFFFFFFFF)));
    } else {
      c.drawRect(scr, _fill(_a(0xFF1B2440)));
      for (var i = 0; i < 4; i++) {
        c.drawCircle(scr.center, 14 + ((k * 2 + i / 4) % 1) * scr.width * .6, _stroke(_a(const [0xFFF0CE4B, 0xFF55C8C4, 0xFFC95FB0, 0xFFF3EFE2][i], .9), 6));
      }
      c.drawPath(_starPath(scr.center, 26, 12), _fill(_a(0xFFF0CE4B)));
    }
    final noise = k < .14 ? 1 - k / .14 : 0.0;
    if (noise > 0) {
      for (var i = 0; i < 130; i++) {
        c.drawRect(Rect.fromLTWH(scr.left + _r(i, 630 + (t * 60).floor() % 7) * scr.width, scr.top + _r(i, 640) * scr.height, 13, 5), _fill(_a(i.isEven ? 0xFFC9D2D0 : 0xFF6B7674, noise * .8)));
      }
    }
    for (var y = scr.top; y < scr.bottom; y += 5) {
      c.drawRect(Rect.fromLTWH(scr.left, y, scr.width, 1.6), _fill(_a(0xFF000000, .16)));
    }
    c.drawOval(Rect.fromLTWH(scr.left + 14, scr.top + 8, scr.width * .36, scr.height * .2), _fill(_a(0xFFFFFFFF, .22)));
    c.restore();
    final px = tv.right - tv.width * .11;
    for (final (i, y) in [.2, .42].indexed) {
      final o = Offset(px, tv.top + tv.height * y);
      c.drawCircle(o, 15, _fill(_a(0xFFF5E6C5)));
      final v = i == 0 ? ch * 1.1 : 1.0;
      c.drawLine(o, o + Offset.fromDirection(v, 13), _stroke(_a(0xFF5A351E), 4));
    }
    for (var i = 0; i < 5; i++) {
      _rr(c, px - 16, tv.top + tv.height * (.6 + i * .06), 32, 5, 2, 0xFF8E3F27);
    }
    // Plantinha e quadro.
    _rr(c, w * .06, h * .19, w * .25, h * .13, 4, 0xFFF5E6C5);
    _rr(c, w * .085, h * .203, w * .2, h * .104, 2, 0xFF55A09B);
    _polygon(c, [Offset(w * .1, h * .3), Offset(w * .17, h * .235), Offset(w * .24, h * .3)], 0xFFE3A857);
    for (var i = 0; i < 12 + _extra(20); i++) {
      final p = (_r(i, 645) + t) % 1;
      c.drawCircle(Offset(_r(i, 646) * w, h * (.8 - p * .5)), 1.7, _fill(_a(0xFFF5E6C5, .6 * math.sin(p * math.pi))));
    }
  }

  // Circuito: trilhas de cobre, chips e pulsos de luz viajando.
  void _circuit(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF07352B, 0xFF062A23, 0xFF04201B]);
    const cell = 24.0;
    for (var x = cell / 2; x < w; x += cell) {
      for (var y = cell / 2; y < h; y += cell) {
        c.drawCircle(Offset(x, y), 1.3, _fill(_a(0xFF2C7A62, .5)));
      }
    }
    // Trilhas em ângulos de 45°, cada uma com o seu pulso.
    for (var i = 0; i < 17; i++) {
      var o = Offset((_r(i, 650) * w / cell).round() * cell, (_r(i, 651) * h / cell).round() * cell);
      final p = Path()..moveTo(o.dx, o.dy);
      final start = o;
      for (var k = 0; k < 5; k++) {
        final v = ((_r(i * 7 + k, 652) * 8).floor()) * math.pi / 4;
        final len = cell * (2 + (_r(i * 7 + k, 653) * 5).floor());
        o += Offset(math.cos(v), math.sin(v)) * len;
        p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, _stroke(_a(0xFF1E8C68, .75), 4));
      for (final e in [start, o]) {
        c.drawCircle(e, 7, _fill(_a(0xFFD8A24A)));
        c.drawCircle(e, 3, _fill(_a(0xFF04201B)));
      }
      for (final m in p.computeMetrics()) {
        final at = ((t * (2 + i % 3) + _r(i, 654)) % 1) * (m.length + 60);
        final a = math.max(0.0, at - 60), b = math.min(m.length, at);
        if (b <= a) continue;
        c.drawPath(m.extractPath(a, b), _stroke(_a(0xFF6BFFC4, .35), 10));
        c.drawPath(m.extractPath(a, b), _stroke(_a(0xFFD9FFF0), 3.4));
      }
    }
    void chip(Rect r, int pins) {
      for (var i = 0; i < pins; i++) {
        final k = (i + .5) / pins;
        _rr(c, r.left - 10, r.top + r.height * k - 3, r.width + 20, 6, 1, 0xFFC9D2D0);
        _rr(c, r.left + r.width * k - 3, r.top - 10, 6, r.height + 20, 1, 0xFFC9D2D0);
      }
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), _fill(_a(0xFF11181B)));
      c.drawRRect(RRect.fromRectAndRadius(r.deflate(7), const Radius.circular(4)), _stroke(_a(0xFF3A474C), 2));
      c.drawCircle(r.topLeft.translate(17, 17), 4, _fill(_a(0xFF3A474C)));
    }

    final cpu = Rect.fromCenter(center: Offset(w * .55, h * .47), width: w * .32, height: w * .32);
    chip(cpu, 8);
    final beat = .5 + .5 * math.sin(t * SkinScenePainter._tau * 3);
    _glow(c, cpu.center, w * .22, _a(0xFF6BFFC4, .25 + .3 * beat));
    final core = Rect.fromCenter(center: cpu.center, width: w * .13, height: w * .13);
    c.drawRRect(RRect.fromRectAndRadius(core, const Radius.circular(4)), _stroke(_a(0xFF6BFFC4, .5 + .5 * beat), 3));
    c.drawRRect(RRect.fromRectAndRadius(core.deflate(10), const Radius.circular(3)), _fill(_a(0xFF6BFFC4, .3 + .5 * beat)));
    chip(Rect.fromLTWH(w * .08, h * .17, w * .26, w * .13), 5);
    chip(Rect.fromLTWH(w * .1, h * .77, w * .18, w * .18), 5);
    // Capacitores, resistores e leds.
    for (final (x, y) in [(.78, .17), (.9, .17), (.78, .24)]) {
      final o = Offset(w * x, h * y);
      c.drawCircle(o, 16, _fill(_a(0xFF27506B)));
      c.drawCircle(o, 11, _fill(_a(0xFFB9CBD2)));
      c.drawLine(o.translate(-6, 0), o.translate(6, 0), _stroke(_a(0xFF6F858E), 2));
    }
    for (var i = 0; i < 3; i++) {
      final o = Offset(w * .8, h * (.72 + i * .045));
      c.drawLine(o.translate(-34, 0), o.translate(34, 0), _stroke(_a(0xFFC9D2D0), 3));
      _rr(c, o.dx - 21, o.dy - 7, 42, 14, 6, 0xFFE0C08C);
      for (final (k, hex) in [0xFFD9503F, 0xFF3C62C9, 0xFFD8A24A].indexed) {
        c.drawRect(Rect.fromLTWH(o.dx - 13 + k * 10, o.dy - 7, 4, 14), _fill(_a(hex)));
      }
    }
    for (var i = 0; i < 5; i++) {
      final on = .35 + .65 * (.5 + .5 * math.sin(t * SkinScenePainter._tau * 4 - i * 1.1)), hex = i.isEven ? 0xFFFF6B5C : 0xFFFFD23F;
      final o = Offset(w * (.42 + i * .07), h * .9);
      _glow(c, o, 24, _a(hex, .6 * on));
      _rr(c, o.dx - 5, o.dy - 8, 10, 16, 5, hex, .4 + .6 * on);
    }
    for (var i = 0; i < _extra(24); i++) {
      _glow(c, Offset(_r(i, 655) * w, _r(i, 656) * h), 12, _a(0xFF6BFFC4, energy * .6));
    }
  }

  // ------------------------------------------------------------- Simples

  // Mármore: veios dourados e cinzas que se movem quase nada.
  void _marble(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFFAF9F7, 0xFFF1EFEC, 0xFFF7F5F2]);
    for (var i = 0; i < 7; i++) {
      _glow(c, Offset(_r(i, 660) * w, h * (i + .5) / 7), w * .5, _a(0xFFB9B5B0, .16));
    }
    void vein(int seed, int hex, double wide, double alpha, [double? from]) {
      final p = Path();
      final x0 = from != null ? w * from : _r(seed, 661) * w * 1.3 - w * .3;
      for (var i = 0; i <= 60; i++) {
        final k = i / 60;
        final x = x0 + k * w * .75 + math.sin(k * 9 + seed) * w * .06 + math.sin(k * 23 + seed * 3) * w * .024 + math.sin(t * SkinScenePainter._tau + seed) * 3;
        i == 0 ? p.moveTo(x, -10) : p.lineTo(x, h * 1.02 * k);
      }
      c.drawPath(p, _stroke(_a(hex, alpha * .35), wide * 4));
      c.drawPath(p, _stroke(_a(hex, alpha), wide));
    }

    for (var i = 0; i < 6; i++) {
      vein(i, 0xFF9C9892, 1.4 + _r(i, 662) * 2, .32);
    }
    vein(11, 0xFFC9A24B, 3, .85, .02);
    vein(14, 0xFFC9A24B, 1.6, .7, .36);
    // Brilho que passa pelos veios dourados.
    final x = (t * 1.8 - .4) * w;
    final r = Rect.fromLTWH(x, 0, w * .4, h);
    c.drawRect(r, Paint()..shader = LinearGradient(colors: [_a(0xFFFFFFFF, 0), _a(0xFFFFFFFF, .55 + energy * .3), _a(0xFFFFFFFF, 0)]).createShader(r));
    for (var i = 0; i < 12 + _extra(20); i++) {
      final k = math.sin((t + _r(i, 663)) * SkinScenePainter._tau * 2);
      if (k > 0) c.drawPath(_starPath(Offset(_r(i, 664) * w, _r(i, 665) * h), 6 * k, 1.6 * k, 4), _fill(_a(0xFFD9B45E, k)));
    }
  }

  // Cortiça: mural com bilhetes, alfinetes, barbante e fotos.
  void _cork(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFD6A871, 0xFFCF9F67, 0xFFC5945C]);
    for (var i = 0; i < 420; i++) {
      final o = Offset(_r(i, 670) * w, _r(i, 671) * h);
      c.drawOval(Rect.fromCenter(center: o, width: 3 + _r(i, 672) * 7, height: 2 + _r(i, 673) * 4), _fill(_a(i % 3 == 0 ? 0xFF8F6236 : i % 3 == 1 ? 0xFFEBC793 : 0xFFA8774A, .4)));
    }
    final pins = <Offset>[];
    void note(double x, double y, double wide, double tall, int hex, int pin, double tilt, int kind) {
      final o = Offset(w * x, h * y);
      pins.add(o);
      c.save();
      c.translate(o.dx, o.dy);
      // Balança preso pelo alfinete.
      c.rotate(tilt + math.sin(t * SkinScenePainter._tau * 2 + x * 9) * .025);
      final r = Rect.fromLTWH(-wide / 2, -9, wide, tall);
      c.drawRect(r.shift(const Offset(4, 6)), _fill(_a(0xFF4A2E14, .3)));
      c.drawRect(r, _fill(_a(hex)));
      switch (kind) {
        case 0:
          for (var i = 0; i < 4; i++) {
            c.drawLine(Offset(-wide * .36, 14 + i * 14), Offset(wide * (i == 3 ? .06 : .36), 14 + i * 14), _stroke(_a(0xFF6B4A2B, .5), 2.4));
          }
        case 1:
          final pic = Rect.fromLTWH(-wide / 2 + 8, 0, wide - 16, tall - 36);
          c.drawRect(pic, _fill(_a(0xFF8FCBE8)));
          c.drawCircle(pic.topRight.translate(-17, 16), 8, _fill(_a(0xFFFFE07A)));
          _polygon(c, [pic.bottomLeft, Offset(pic.center.dx - 8, pic.top + 17), Offset(pic.center.dx + 18, pic.bottom)], 0xFF5FA36A);
          _polygon(c, [Offset(pic.center.dx - 8, pic.bottom), Offset(pic.center.dx + 19, pic.top + 28), pic.bottomRight], 0xFF3E8F55);
        default:
          for (var i = 0; i < 3; i++) {
            final y = 16.0 + i * 18;
            c.drawRect(Rect.fromLTWH(-wide * .37, y - 6, 11, 11), _stroke(_a(0xFF3C62C9), 2));
            if (i < 2) {
              c.drawPath(
                  Path()
                    ..moveTo(-wide * .37 + 2, y - 1)
                    ..lineTo(-wide * .37 + 5, y + 3)
                    ..lineTo(-wide * .37 + 12, y - 8),
                  _stroke(_a(0xFF2F9E6B), 2.6));
            }
            c.drawLine(Offset(-wide * .2, y), Offset(wide * .35, y), _stroke(_a(0xFF6B4A2B, .5), 2.4));
          }
      }
      c.restore();
      c.drawCircle(o.translate(2, 3), 7, _fill(_a(0xFF4A2E14, .3)));
      c.drawCircle(o, 7, _fill(_a(pin)));
      c.drawCircle(o.translate(-2, -2.4), 2.2, _fill(_a(0xFFFFFFFF, .75)));
    }

    note(.24, .09, w * .33, h * .12, 0xFFFFF1A8, 0xFFE33E3E, -.05, 0);
    note(.74, .16, w * .34, h * .17, 0xFFFFFFFF, 0xFF3C82C9, .06, 1);
    note(.3, .36, w * .34, h * .11, 0xFFCDEBFF, 0xFF2F9E6B, .04, 2);
    note(.75, .5, w * .32, h * .12, 0xFFFFCFDD, 0xFFFFC22E, -.05, 0);
    note(.27, .63, w * .36, h * .18, 0xFFFFFFFF, 0xFFE33E3E, -.04, 1);
    note(.76, .79, w * .34, h * .12, 0xFFD6F2C4, 0xFF8E6BE0, .05, 2);
    // Barbante vermelho ligando as pistas; ele se estica conforme o tempo.
    final yarn = Path()..moveTo(pins.first.dx, pins.first.dy);
    for (var i = 1; i < pins.length; i++) {
      final m = Offset.lerp(pins[i - 1], pins[i], .5)!.translate(0, 14 + math.sin(t * SkinScenePainter._tau * 2 + i) * 6);
      yarn.quadraticBezierTo(m.dx, m.dy, pins[i].dx, pins[i].dy);
    }
    c.drawPath(yarn, _stroke(_a(0xFFC2354F, .9), 2.6));
    for (var i = 0; i < _extra(16); i++) {
      c.drawCircle(Offset(_r(i, 674) * w, _r(i, 675) * h), 4 * energy, _fill(_a(0xFFFFF1A8, energy)));
    }
  }

  // Jeans: trama diagonal, costuras amarelas, bolso e etiqueta.
  void _denim(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF3A5F8F, 0xFF33557F, 0xFF2B4A72]);
    for (var i = -30; i < 90; i++) {
      final x = i * 13.0;
      c.drawLine(Offset(x, 0), Offset(x - h * .5, h), _stroke(_a(0xFFA9C4E4, .1 + .07 * _r(i + 40, 680)), 2.4));
    }
    for (final (x, y, k) in [(.3, .3, .5), (.75, .62, .42), (.2, .85, .4)]) {
      _glow(c, Offset(w * x, h * y), w * k, _a(0xFFC9DDF2, .2));
    }
    // Costura que corre: o pesponto anda devagar pela linha.
    void seam(Path p, [double wide = 3.4]) {
      for (final m in p.computeMetrics()) {
        final shift = (t * 6 % 1) * 20;
        for (var d = shift - 20; d < m.length; d += 20) {
          final a = math.max(0.0, d), b = math.min(m.length, d + 12);
          if (b > a) {
            c.drawPath(m.extractPath(a, b).shift(const Offset(1, 2)), _stroke(_a(0xFF16283F, .5), wide));
            c.drawPath(m.extractPath(a, b), _stroke(_a(0xFFF2B84B), wide));
          }
        }
      }
    }

    c.drawRect(Rect.fromLTRB(0, h * .1, w, h * .115), _fill(_a(0xFF16283F, .35)));
    for (final y in [.093, .124]) {
      seam(Path()
        ..moveTo(0, h * y)
        ..lineTo(w, h * y));
    }
    Path pocket(Rect r) => Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.right, r.bottom - r.height * .2)
      ..lineTo(r.center.dx, r.bottom)
      ..lineTo(r.left, r.bottom - r.height * .2)
      ..close();
    final r = Rect.fromLTWH(w * .26, h * .47, w * .58, h * .36);
    c.drawPath(pocket(r).shift(const Offset(4, 8)), _fill(_a(0xFF16283F, .4)));
    c.drawPath(pocket(r), _fill(_a(0xFF41689B)));
    c.save();
    c.clipPath(pocket(r));
    for (var i = -10; i < 50; i++) {
      c.drawLine(Offset(r.left + i * 13, r.top), Offset(r.left + i * 13 - r.height * .5, r.bottom), _stroke(_a(0xFFA9C4E4, .14), 2.4));
    }
    c.restore();
    seam(pocket(r.deflate(9)));
    seam(Path()
      ..moveTo(r.left + 9, r.top + 32)
      ..lineTo(r.right - 9, r.top + 32));
    seam(Path()
      ..moveTo(r.left + 12, r.center.dy)
      ..quadraticBezierTo(r.center.dx - 20, r.center.dy - 14, r.center.dx, r.center.dy + 34)
      ..quadraticBezierTo(r.center.dx + 20, r.center.dy - 14, r.right - 12, r.center.dy));
    for (final o in [r.topLeft.translate(9, 9), r.topRight.translate(-9, 9)]) {
      c.drawCircle(o, 8, _fill(_a(0xFFC77A3B)));
      c.drawCircle(o, 4, _fill(_a(0xFFF0B57A)));
    }
    // Etiqueta de couro.
    c.save();
    c.translate(w * .74, h * .24);
    c.rotate(.05);
    _rr(c, -w * .16, -h * .045, w * .32, h * .09, 5, 0xFFB5713C);
    _rr(c, -w * .14, -h * .035, w * .28, h * .07, 3, 0xFFC98B4E);
    c.drawPath(_starPath(Offset.zero, 20, 9), _fill(_a(0xFF7A4520)));
    c.restore();
    // Botão com brilho.
    final b = Offset(w * .17, h * .22);
    c.drawCircle(b.translate(2, 4), 25, _fill(_a(0xFF16283F, .4)));
    c.drawCircle(b, 25, _fill(_a(0xFFC77A3B)));
    c.drawCircle(b, 18, _stroke(_a(0xFFF0B57A), 3));
    c.drawPath(_starPath(b, 9, 4), _fill(_a(0xFFF0B57A)));
    _glow(c, b + Offset.fromDirection(t * SkinScenePainter._tau, 15), 15, _a(0xFFFFFFFF, .7));
    for (var i = 0; i < _extra(18); i++) {
      c.drawLine(Offset(_r(i, 681) * w, _r(i, 682) * h), Offset(_r(i, 681) * w + 9, _r(i, 682) * h), _stroke(_a(0xFFF2B84B, energy), 3));
    }
  }

  // -------------------------------------------------------------- Festas

  // Lanternas: balõezinhos de papel subindo do lago, com barcos de luz.
  void _lanterns(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF1A1440, 0xFF4A2358, 0xFFA8485A]);
    _stars(c, s, 40, .45, _a(0xFFFFEFD0, .8));
    _glow(c, Offset(w * .5, h * .68), w * .9, _a(0xFFFFB45A, .4));
    // Serras em camadas e um pavilhão de telhado curvo.
    c.drawPath(_wave(s, h * .6, 34, 1, 1.2, amp2: 14), _fill(_a(0xFF55305F)));
    c.drawPath(_wave(s, h * .67, 24, 1.4, 3, amp2: 10), _fill(_a(0xFF3A2150)));
    final o = Offset(w * .74, h * .72);
    for (final (dy, half) in const [(0.0, 62.0), (-42.0, 46.0), (-78.0, 30.0)]) {
      final y = o.dy + dy;
      c.drawRect(Rect.fromLTRB(o.dx - half * .7, y - 28, o.dx + half * .7, y), _fill(_a(0xFFFFC46B, .8 + .2 * math.sin(t * SkinScenePainter._tau * 2 + dy))));
      for (var i = 0; i <= 4; i++) {
        c.drawRect(Rect.fromLTWH(o.dx - half * .7 + i * half * .35 - 2, y - 28, 4, 28), _fill(_a(0xFF7A2C3C)));
      }
      c.drawPath(
          Path()
            ..moveTo(o.dx - half * 1.15, y - 32)
            ..quadraticBezierTo(o.dx - half * .6, y - 30, o.dx - half * .4, y - 46)
            ..lineTo(o.dx + half * .4, y - 46)
            ..quadraticBezierTo(o.dx + half * .6, y - 30, o.dx + half * 1.15, y - 32)
            ..quadraticBezierTo(o.dx, y - 18, o.dx - half * 1.15, y - 32),
          _fill(_a(0xFF24143C)));
    }
    // Lago com o reflexo das luzes.
    c.drawRect(Rect.fromLTRB(0, h * .72, w, h), _fill(_a(0xFF2B1B4C)));
    for (var i = 0; i < 54; i++) {
      final x = _r(i, 690) * w + math.sin(t * SkinScenePainter._tau * 2 + i) * 9, y = h * (.735 + _r(i, 691) * .26);
      c.drawLine(Offset(x, y), Offset(x + 14 + _r(i, 692) * 30, y), _stroke(_a(i % 3 == 0 ? 0xFFFFE0A0 : 0xFFFF9A5C, .16 + .26 * (.5 + .5 * math.sin(t * SkinScenePainter._tau * 3 + i))), 2.6));
    }
    void lantern(Offset at, double k, int hex, double tilt, double alpha) {
      _glow(c, at, k * 2.6, _a(0xFFFFB45A, .5 * alpha));
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(tilt);
      final body = Path()
        ..moveTo(-k * .55, k)
        ..quadraticBezierTo(-k * 1.05, -k * .4, -k * .5, -k * .95)
        ..quadraticBezierTo(0, -k * 1.2, k * .5, -k * .95)
        ..quadraticBezierTo(k * 1.05, -k * .4, k * .55, k)
        ..close();
      c.drawPath(body, _fill(_a(hex, alpha)));
      c.save();
      c.clipPath(body);
      c.drawOval(Rect.fromCenter(center: Offset(0, k * .8), width: k * 1.5, height: k * 1.9), _fill(_a(0xFFFFF0B0, .75 * alpha)));
      c.restore();
      for (final x in [-.3, .3]) {
        c.drawLine(Offset(k * x * .8, k), Offset(k * x * 1.3, -k * .98), _stroke(_a(0xFF8E3A2E, .35 * alpha), 1.4));
      }
      c.drawLine(Offset(-k * .55, k), Offset(k * .55, k), _stroke(_a(0xFF8E3A2E, alpha), 2.6));
      c.restore();
    }

    for (var i = 0; i < 13 + _extra(9); i++) {
      final p = (_r(i, 693) + t * (1 + i % 2)) % 1, far = _r(i, 694), k = 8 + far * far * 24;
      final x = w * (.04 + _r(i, 695) * .92) + math.sin(p * SkinScenePainter._tau + i) * 16;
      lantern(Offset(x, h * (.76 - p * .86)), k, const [0xFFFF9A4A, 0xFFFFB85C, 0xFFFF7A5C, 0xFFFFCF70][i % 4], math.sin(p * SkinScenePainter._tau * 2 + i) * .1, math.min(1, math.min(p, 1 - p) * 9));
    }
    // Barquinhos de papel com vela.
    for (final (i, (x, y, k)) in const [(.18, .84, 1.0), (.52, .9, 1.25), (.86, .85, .9), (.3, .96, 1.3)].indexed) {
      final q = Offset(w * x + math.sin(t * SkinScenePainter._tau + i * 2) * 8, h * y + math.sin(t * SkinScenePainter._tau * 2 + i) * 3);
      _glow(c, q.translate(0, -8 * k), 40 * k, _a(0xFFFFC46B, .6));
      for (final d in [-1.0, 0.0, 1.0]) {
        _polygon(c, [q.translate(d * 16 * k - 11 * k, 2), q.translate(d * 19 * k, -13 * k + d.abs() * 4 * k), q.translate(d * 16 * k + 11 * k, 2), q.translate(d * 8 * k, 9 * k)], d == 0 ? 0xFFFF9FB5 : 0xFFF27A98);
      }
      _rr(c, q.dx - 3 * k, q.dy - 13 * k, 6 * k, 10 * k, 1, 0xFFFFF4DE);
      c.drawOval(Rect.fromCenter(center: q.translate(math.sin(t * SkinScenePainter._tau * 9 + i) * .8, -17 * k), width: 5 * k, height: 9 * k), _fill(_a(0xFFFFE27A)));
    }
  }

  // Páscoa: campo de flores com ovos pintados e cesta.
  void _easter(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFFD8F1FF, 0xFFF0F6E4, 0xFFFFF3CC]);
    _glow(c, Offset(w * .8, h * .1), w * .5, _a(0xFFFFF0A0, .9));
    for (var i = 0; i < 4; i++) {
      _cloud(c, Offset(((_r(i, 700) + t) % 1 * 1.5 - .25) * w, h * (.07 + i * .07)), .8 + _r(i, 701) * .4, _a(0xFFFFFFFF, .95));
    }
    c.drawPath(_wave(s, h * .5, 26, 1, .5), _fill(_a(0xFFC6E8A9)));
    c.drawPath(_wave(s, h * .62, 24, 1.2, 2.4), _fill(_a(0xFFA6D98A)));
    // Cerquinha branca.
    for (var i = 0; i < 9; i++) {
      final x = w * i / 8.4, y = h * .575 + math.sin(i * .8) * 6;
      _rr(c, x, y, 15, h * .085, 3, 0xFFFFFFFF);
      _polygon(c, [Offset(x, y + 2), Offset(x + 15, y + 2), Offset(x + 7.5, y - 10)], 0xFFFFFFFF);
    }
    for (final y in [.6, .63]) {
      c.drawRect(Rect.fromLTWH(0, h * y, w, 6), _fill(_a(0xFFFFFFFF)));
    }
    c.drawPath(_wave(s, h * .7, 16, 1.4, 4), _fill(_a(0xFF85C66C)));
    const tones = [0xFFFF9FC4, 0xFF9CB8F2, 0xFFFFD166, 0xFFB79CE8, 0xFF7FD3C0];
    void egg(Offset o, double k, int i, double tilt) {
      final r = Rect.fromCenter(center: Offset.zero, width: k * 1.5, height: k * 2);
      c.save();
      c.translate(o.dx, o.dy);
      c.drawOval(Rect.fromCenter(center: Offset(0, k * .95), width: k * 1.6, height: k * .34), _fill(_a(0xFF3E7A35, .35)));
      c.rotate(tilt);
      final p = Path()
        ..moveTo(0, r.top)
        ..cubicTo(k * .62, r.top, k * .8, k * .1, k * .75, k * .3)
        ..cubicTo(k * .7, k * .84, k * .36, k, 0, k)
        ..cubicTo(-k * .36, k, -k * .7, k * .84, -k * .75, k * .3)
        ..cubicTo(-k * .8, k * .1, -k * .62, r.top, 0, r.top);
      c.drawPath(p, _fill(_a(tones[i % 5])));
      c.save();
      c.clipPath(p);
      final other = tones[(i + 2) % 5];
      switch (i % 3) {
        case 0:
          for (var q = 0; q < 3; q++) {
            final zig = Path()..moveTo(-k, -k * .45 + q * k * .5);
            for (var z = 0; z <= 8; z++) {
              zig.lineTo(-k + z * k / 4, -k * .45 + q * k * .5 + (z.isEven ? 0 : k * .18));
            }
            c.drawPath(zig, _stroke(_a(q == 1 ? 0xFFFFFFFF : other), k * .13));
          }
        case 1:
          for (var q = 0; q < 14; q++) {
            c.drawCircle(Offset((q % 4 - 1.5) * k * .42, (q ~/ 4 - 1.4) * k * .5), k * .12, _fill(_a(q.isEven ? 0xFFFFFFFF : other)));
          }
        default:
          c.drawRect(Rect.fromLTWH(-k, -k * .3, k * 2, k * .3), _fill(_a(0xFFFFFFFF)));
          c.drawRect(Rect.fromLTWH(-k, k * .16, k * 2, k * .22), _fill(_a(other)));
      }
      c.drawOval(Rect.fromCenter(center: Offset(-k * .34, -k * .4), width: k * .24, height: k * .46), _fill(_a(0xFFFFFFFF, .6)));
      c.restore();
      c.restore();
    }

    // Cesta com ovos espiando.
    final b = Offset(w * .7, h * .8), k = w * .17;
    c.drawArc(Rect.fromCenter(center: b.translate(0, -k * .1), width: k * 1.9, height: k * 2.4), math.pi, math.pi, false, _stroke(_a(0xFFB87845), 9));
    for (var i = 0; i < 4; i++) {
      egg(b.translate((i - 1.5) * k * .46, -k * .22 - math.max(0, math.sin(t * SkinScenePainter._tau * 2 + i * 1.6)) * 8), k * .33, i, (i - 1.5) * .14);
    }
    c.drawPath(
        Path()
          ..moveTo(b.dx - k, b.dy - k * .1)
          ..lineTo(b.dx + k, b.dy - k * .1)
          ..lineTo(b.dx + k * .76, b.dy + k * .8)
          ..lineTo(b.dx - k * .76, b.dy + k * .8)
          ..close(),
        _fill(_a(0xFFD9A066)));
    for (var i = 0; i < 4; i++) {
      for (var j = 0; j < 8; j++) {
        if ((i + j).isEven) _rr(c, b.dx - k * .84 + j * k * .22, b.dy + i * k * .2, k * .19, k * .15, 2, 0xFFB87845);
      }
    }
    _rr(c, b.dx - k * 1.06, b.dy - k * .2, k * 2.12, k * .2, 6, 0xFFC98B4E);
    egg(Offset(w * .17, h * .81), w * .085, 0, -.12 + math.sin(t * SkinScenePainter._tau * 2) * .05);
    egg(Offset(w * .4, h * .9), w * .068, 1, .16 - math.sin(t * SkinScenePainter._tau * 2) * .05);
    egg(Offset(w * .92, h * .93), w * .075, 5, -.1);
    // Flores e capim que balançam.
    for (var i = 0; i < 34; i++) {
      final x = _r(i, 702) * w, y = h * (.75 + _r(i, 703) * .25), sway = math.sin(t * SkinScenePainter._tau * 2 + i) * 4, tall = 16 + _r(i, 704) * 20;
      c.drawLine(Offset(x, y), Offset(x + sway, y - tall), _stroke(_a(0xFF4F9A45), 2.4));
      if (i % 2 == 0) {
        for (var q = 0; q < 5; q++) {
          c.drawCircle(Offset(x + sway, y - tall) + Offset.fromDirection(q * SkinScenePainter._tau / 5, 4.4), 3.6, _fill(_a(i % 4 == 0 ? 0xFFFFFFFF : tones[i % 5])));
        }
        c.drawCircle(Offset(x + sway, y - tall), 2.8, _fill(_a(0xFFFFC22E)));
      }
    }
    for (var i = 0; i < 4 + _extra(8); i++) {
      final v = t * SkinScenePainter._tau * (1 + i % 2) + i * 1.9;
      final o = Offset(w * (.2 + _r(i, 705) * .6) + math.cos(v) * 44, h * (.32 + _r(i, 706) * .2) + math.sin(v * 2) * 20);
      final flap = math.sin(t * SkinScenePainter._tau * 24 + i).abs();
      for (final d in [-1.0, 1.0]) {
        c.drawOval(Rect.fromCenter(center: o.translate(d * 5 * flap, -2), width: 10 * flap + 2, height: 13), _fill(_a(tones[i % 5])));
      }
      c.drawLine(o.translate(0, -5), o.translate(0, 6), _stroke(_a(0xFF5B4A3A), 2));
    }
  }

  // Ano Novo: fogos sobre a baía, com a cidade refletida na água.
  void _newYear(Canvas c, Size s) {
    final w = s.width, h = s.height;
    _bg(c, s, [0xFF070B24, 0xFF141C4A, 0xFF2D2F6B]);
    _stars(c, s, 50, .5, _a(0xFFFFFFFF, .7));
    const tones = [0xFFFFD66B, 0xFFFF7FAE, 0xFF7FE3F5, 0xFFB79CFF, 0xFF9BF2A0];
    // Cada fogo sobe, abre e some no próprio ritmo; o brilho cresce macio.
    for (var i = 0; i < 9 + _extra(6); i++) {
      final speed = 2 + i % 3, p = (_r(i, 710) + t * speed) % 1, seed = i * 3;
      final o = Offset(w * (.12 + _r(seed, 711) * .76), h * (.1 + _r(seed, 712) * .3));
      final hex = tones[i % 5];
      if (p < .28) {
        final k = p / .28, y = h * .7 + (o.dy - h * .7) * Curves.easeOut.transform(k);
        c.drawLine(Offset(o.dx, y), Offset(o.dx, y + 34 * (1 - k)), _stroke(_a(0xFFFFE9B0, .8), 2.6));
        continue;
      }
      final k = (p - .28) / .72, open = Curves.easeOutCubic.transform(math.min(1, k * 1.6)), fade = math.pow(1 - k, 1.3).toDouble() * math.min(1.0, k * 8);
      final r = w * (.15 + _r(seed, 713) * .1);
      _glow(c, o, r * 1.3, _a(hex, .24 * fade));
      final rays = 14 + i % 3 * 4;
      for (var q = 0; q < rays; q++) {
        final v = q * SkinScenePainter._tau / rays, drop = Offset(0, k * k * 34);
        for (final ring in [1.0, .58]) {
          final at = o + Offset.fromDirection(v + (ring < 1 ? .15 : 0), r * open * ring) + drop;
          c.drawLine(o + Offset.fromDirection(v + (ring < 1 ? .15 : 0), r * open * ring * .74) + drop * .8, at, _stroke(_a(ring < 1 ? 0xFFFFFFFF : hex, .7 * fade), 2.2));
          c.drawCircle(at, 2.8, _fill(_a(hex, fade)));
        }
      }
    }
    // Morros e prédios da orla.
    c.drawPath(_wave(s, h * .66, 34, .8, 2.4, amp2: 10), _fill(_a(0xFF0D1233)));
    for (var i = 0; i < 13; i++) {
      final x = w * i / 13, tall = h * (.05 + _r(i, 714) * .13);
      c.drawRect(Rect.fromLTWH(x, h * .76 - tall, w / 13 - 3, tall), _fill(_a(i.isEven ? 0xFF1B2255 : 0xFF232B66)));
      for (var q = 0; q < (tall / 13).floor(); q++) {
        for (var z = 0; z < 2; z++) {
          if (_r(i * 31 + q * 2 + z, 715) > .4) {
            c.drawRect(Rect.fromLTWH(x + 5 + z * 10, h * .76 - tall + 6 + q * 13, 5, 6), _fill(_a(0xFFFFE08A, .55 + .4 * math.sin(t * SkinScenePainter._tau * 2 + i + q))));
          }
        }
      }
    }
    // Mar com reflexos coloridos e barquinhos iluminados.
    c.drawRect(Rect.fromLTRB(0, h * .76, w, h), _fill(_a(0xFF10184A)));
    for (var i = 0; i < 60; i++) {
      final y = h * (.77 + _r(i, 716) * .22), x = _r(i, 717) * w + math.sin(t * SkinScenePainter._tau * 2 + i) * 10;
      c.drawLine(Offset(x, y), Offset(x + 14 + _r(i, 718) * 28, y), _stroke(_a(tones[i % 5], .16 + .24 * (.5 + .5 * math.sin(t * SkinScenePainter._tau * 3 + i))), 2.6));
    }
    for (final (x, y, k) in [(.22, .84, 1.0), (.76, .89, 1.3)]) {
      final o = Offset(w * x, h * y + math.sin(t * SkinScenePainter._tau * 2 + x * 9) * 4);
      _polygon(c, [o.translate(-34 * k, -4), o.translate(34 * k, -4), o.translate(23 * k, 11 * k), o.translate(-23 * k, 11 * k)], 0xFFF3F4FF);
      c.drawLine(o, o.translate(0, -44 * k), _stroke(_a(0xFFF3F4FF), 2.6));
      _polygon(c, [o.translate(3, -43 * k), o.translate(3, -9), o.translate(24 * k, -9)], 0xFFFFFFFF, .92);
      for (var i = 0; i < 5; i++) {
        c.drawCircle(Offset.lerp(o.translate(0, -44 * k), o.translate(-32 * k, -5), i / 4)!, 2.6, _fill(_a(tones[i])));
      }
    }
    for (var i = 0; i < 26 + _extra(34); i++) {
      final p = (_r(i, 719) + t * (1 + i % 2)) % 1;
      c.save();
      c.translate(_r(i, 720) * w + math.sin(p * 8 + i) * 14, p * h * 1.05 - 15);
      c.rotate(p * 14 + i);
      c.drawRect(const Rect.fromLTWH(-3.6, -2, 7.2, 4), _fill(_a(tones[i % 5], .85)));
      c.restore();
    }
  }
}
