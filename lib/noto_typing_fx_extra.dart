part of 'noto_typing_fx.dart';

/// Marcas de escrita dos temas da 4.17: pequenas, embaixo da letra.
extension _ExtraFx on _WritingFxPainter {
  void _teacup(Canvas c, double s, double grow, double alpha) {
    final x = 9 * s, y = 8 * s, k = s * grow;
    c.drawPath(
        Path()
          ..moveTo(x - 6 * k, y)
          ..lineTo(x + 6 * k, y)
          ..quadraticBezierTo(x + 5 * k, y + 7 * k, x, y + 7 * k)
          ..quadraticBezierTo(x - 5 * k, y + 7 * k, x - 6 * k, y),
        _solid(style.main, alpha));
    c.drawCircle(Offset(x + 7 * k, y + 2.6 * k), 2.2 * k, _paint(style.main, 1.4 * s, alpha));
    for (var i = -1; i <= 1; i++) {
      c.drawLine(Offset(x + i * 3 * s, y - 2 * s), Offset(x + i * 3 * s + math.sin(t * 9 + i) * s, y - 6 * s * grow), _paint(style.second!, 1.2 * s, alpha * .8));
    }
  }

  void _knitting(Canvas c, double s, double grow, double alpha) {
    for (var i = 0; i < (5 * grow).ceil(); i++) {
      final x = (2 + i * 4.6) * s, color = i.isEven ? style.main : style.second!;
      c.drawPath(
          Path()
            ..moveTo(x - 2 * s, 7 * s)
            ..lineTo(x, 11.4 * s)
            ..lineTo(x + 2 * s, 7 * s),
          _paint(color, 2 * s, alpha));
    }
  }

  void _floss(Canvas c, double s, double grow, double alpha) {
    final x = 8 * s, y = 6 * s;
    c.drawLine(Offset(x, y), Offset(x, y + 9 * s), _paint(style.second!, 1.6 * s, alpha));
    for (final (dx, dy, r) in const [(-3.0, 0.0, 3.2), (3.0, 0.0, 3.2), (0.0, -2.6, 3.6), (0.0, 1.4, 3.2)]) {
      c.drawCircle(Offset(x + dx * s * grow, y + dy * s * grow), r * s * grow, _solid(style.main, alpha * .85));
    }
  }

  void _splash(Canvas c, double s, double grow, double alpha) {
    for (var i = 0; i < 6; i++) {
      final x = (1 + i * 3.4) * s, len = (4 + i % 3 * 3) * s;
      c.drawLine(Offset(x, 3 * s), Offset(x, 3 * s + len * grow), _paint(i.isEven ? style.main : style.second!, 1.7 * s, alpha));
    }
    c.drawOval(Rect.fromCenter(center: Offset(9.6 * s, 14 * s), width: 24 * s * grow, height: 4 * s * grow), _paint(style.second!, 1.2 * s, alpha));
  }

  void _shoot(Canvas c, double s, double grow, double alpha) {
    final x = 6 * s, top = (15 - 14 * grow) * s;
    c.drawLine(Offset(x, 15 * s), Offset(x, top), _paint(style.main, 2.8 * s, alpha));
    for (var i = 1; i < 3; i++) {
      final y = 15 * s - i * 5 * s * grow;
      c.drawLine(Offset(x - 2 * s, y), Offset(x + 2 * s, y), _paint(style.second!, 1.2 * s, alpha));
      final d = i.isEven ? -1.0 : 1.0;
      c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + d * 5 * s, y - 4 * s, x + d * 10 * s * grow, y - s)
            ..quadraticBezierTo(x + d * 5 * s, y + s, x, y),
          _solid(style.second!, alpha));
    }
  }

  void _fish(Canvas c, double s, double grow, double alpha) {
    for (var i = 0; i < 2; i++) {
      final o = Offset((4 + 11 * grow - i * 9) * s, (7 + i * 5) * s), r = (4 - i) * s;
      final color = i == 0 ? style.main : style.second!;
      c.drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 1.2), _solid(color, alpha));
      c.drawPath(Path()..addPolygon([o.translate(-r * .7, 0), o.translate(-r * 1.6, -r * .6), o.translate(-r * 1.6, r * .6)], true), _solid(color, alpha));
    }
  }

  void _corona(Canvas c, double s, double grow, double alpha) {
    final o = Offset(8 * s, 8 * s);
    for (var i = 0; i < 10; i++) {
      final v = i * math.pi / 5;
      c.drawLine(o + Offset.fromDirection(v, 5 * s), o + Offset.fromDirection(v, (5 + (i.isEven ? 4 : 2.6) * grow) * s), _paint(style.main, 1.3 * s, alpha));
    }
    c.drawCircle(o, 4 * s, _paint(style.second!, 1.8 * s, alpha));
  }

  void _meteor(Canvas c, double s, double grow, double alpha) {
    final head = Offset((22 - 18 * grow) * s, (1 + 12 * grow) * s);
    for (var i = 3; i >= 1; i--) {
      c.drawLine(head, head + Offset(4.0 * i, -2.7 * i) * s * grow, _paint(style.main, (2.4 - i * .5) * s, alpha * (1.2 - i * .3)));
    }
    c.drawCircle(head, 2 * s, _solid(style.second!, alpha));
  }

  void _mist(Canvas c, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final w = (20 - i * 4) * s * grow, x = (i.isEven ? 0 : 5) * s + math.sin(t * 3 + i) * 2 * s;
      c.drawLine(Offset(x, (6 + i * 3.6) * s), Offset(x + w, (6 + i * 3.6) * s), _paint(i == 1 ? style.second! : style.main, 2.2 * s, alpha * .6));
    }
  }

  void _frame(Canvas c, double s, double grow, double alpha) {
    final r = Rect.fromCenter(center: Offset(8 * s, 7.4 * s), width: 15 * s * grow, height: 11 * s * grow);
    c.drawRect(r, _paint(style.main, 1.9 * s, alpha));
    c.drawPath(Path()..addPolygon([r.bottomLeft + Offset(2 * s, -2 * s), r.center.translate(-s, -s), r.bottomRight + Offset(-2 * s, -2 * s)], true), _solid(style.second!, alpha));
  }

  void _fruit(Canvas c, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final o = Offset((4 + i * 6) * s, (10 - (i == 1 ? 3 : 0) * grow) * s);
      c.drawCircle(o, 3 * s * grow, _solid(i == 1 ? style.second! : style.main, alpha));
      c.drawLine(o.translate(0, -3 * s * grow), o.translate(1.4 * s, -5 * s * grow), _paint(const Color(0xFF3E8F45), 1.2 * s, alpha));
    }
  }

  void _tower(Canvas c, double s, double grow, double alpha) {
    final top = (15 - 10 * grow) * s;
    c.drawRect(Rect.fromLTRB(4 * s, top, 12 * s, 15 * s), _solid(style.main, alpha));
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH((3.4 + i * 3.4) * s, top - 2 * s, 2.2 * s, 2.4 * s), _solid(style.main, alpha));
    }
    final flag = Offset(8 * s, top - 2 * s);
    c.drawLine(flag, flag.translate(0, -5 * s * grow), _paint(style.second!, s, alpha));
    c.drawPath(Path()..addPolygon([flag.translate(0, -5 * s * grow), flag.translate(5 * s * grow, -3.6 * s * grow), flag.translate(0, -2 * s * grow)], true), _solid(style.second!, alpha));
  }

  void _token(Canvas c, double s, double grow, double alpha) {
    final o = Offset(8 * s, (13 - 9 * math.sin(grow * math.pi * .7)) * s), face = math.cos(t * 9).abs();
    c.drawOval(Rect.fromCenter(center: o, width: (1.6 + 7 * face) * s, height: 9 * s), _solid(style.second!, alpha));
    c.drawOval(Rect.fromCenter(center: o, width: (.6 + 4 * face) * s, height: 5.6 * s), _paint(style.main, 1.3 * s, alpha));
  }

  void _antenna(Canvas c, double s, double grow, double alpha) {
    final r = Rect.fromLTWH(s, 6 * s, 15 * s, 9 * s);
    c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(2 * s)), _paint(style.main, 1.8 * s, alpha));
    for (final d in [-1.0, 1.0]) {
      c.drawLine(r.topCenter, r.topCenter + Offset(d * 4.6 * s * grow, -5 * s * grow), _paint(style.main, 1.2 * s, alpha));
    }
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH((3 + i * 3.8) * s, 8 * s, 3 * s, 5 * s * grow), _solid(i == 1 ? style.main : style.second!, alpha * .8));
    }
  }

  void _trace(Canvas c, double s, double grow, double alpha) {
    final p = Path()
      ..moveTo(0, 7 * s)
      ..lineTo(7 * s, 7 * s)
      ..lineTo(12 * s, 12 * s)
      ..lineTo(24 * s, 12 * s);
    for (final m in p.computeMetrics()) {
      c.drawPath(m.extractPath(0, m.length * grow), _paint(style.main, 1.7 * s, alpha));
      final at = m.getTangentForOffset(m.length * grow)!.position;
      c.drawCircle(at, 2.2 * s, _solid(style.second!, alpha));
    }
    c.drawCircle(Offset(0, 7 * s), 1.8 * s, _solid(style.second!, alpha));
  }

  void _vein(Canvas c, double s, double grow, double alpha) {
    final p = Path()..moveTo(0, 9 * s);
    for (var i = 1; i <= (24 * grow).round(); i++) {
      p.lineTo(i * s, (9 + math.sin(i * .5) * 2 + math.sin(i * 1.3) * 1.2) * s);
    }
    c.drawPath(p, _paint(style.second!, 3.4 * s, alpha * .3));
    c.drawPath(p, _paint(style.main, 1.3 * s, alpha));
  }

  void _pin(Canvas c, double s, double grow, double alpha) {
    final y = (2 + 6 * grow) * s;
    c.drawRect(Rect.fromLTWH(2 * s, 7 * s, 12 * s, 8 * s), _solid(style.second!, alpha * .8));
    c.drawLine(Offset(8 * s, y), Offset(8 * s, y + 4 * s), _paint(const Color(0xFF8C8C96), s, alpha));
    c.drawCircle(Offset(8 * s, y), 2.8 * s, _solid(style.main, alpha));
  }

  void _denim(Canvas c, double s, double grow, double alpha) {
    for (var row = 0; row < 2; row++) {
      for (var i = 0; i < (5 * grow).ceil(); i++) {
        final x = (i * 5 + row * 2) * s, y = (8 + row * 4) * s;
        c.drawLine(Offset(x, y), Offset(x + 3 * s, y), _paint(row == 0 ? style.main : style.second!, 1.8 * s, alpha));
      }
    }
  }

  void _lantern(Canvas c, double s, double grow, double alpha) {
    final o = Offset(8 * s, (14 - 8 * grow) * s);
    c.drawCircle(o, 8 * s, _solid(style.second!, alpha * .25));
    c.drawOval(Rect.fromCenter(center: o, width: 9 * s * grow, height: 11 * s * grow), _solid(style.main, alpha));
    c.drawOval(Rect.fromCenter(center: o, width: 3.4 * s * grow, height: 10 * s * grow), _solid(style.second!, alpha * .8));
    for (final d in [-1.0, 1.0]) {
      c.drawLine(o.translate(-2 * s, d * 5.4 * s * grow), o.translate(2 * s, d * 5.4 * s * grow), _paint(style.second!, 1.5 * s, alpha));
    }
  }

  void _egg(Canvas c, double s, double grow, double alpha) {
    final r = Rect.fromCenter(center: Offset(7 * s, 8 * s), width: 10 * s * grow, height: 13 * s * grow);
    c.drawOval(r, _solid(style.main, alpha));
    final zig = Path()..moveTo(r.left + r.width * .06, r.center.dy);
    for (var i = 1; i <= 6; i++) {
      zig.lineTo(r.left + r.width * (.06 + i * .147), r.center.dy + (i.isOdd ? -1.6 : 0) * s);
    }
    c.drawPath(zig, _paint(style.second!, 1.5 * s, alpha));
  }

  void _spark(Canvas c, double s, double grow, double alpha) {
    final o = Offset(9 * s, 7 * s);
    for (var i = 0; i < 12; i++) {
      final v = i * math.pi / 6, far = (i.isEven ? 9 : 6) * s * grow;
      final color = i.isEven ? style.main : style.second!;
      c.drawLine(o + Offset.fromDirection(v, far * .5), o + Offset.fromDirection(v, far), _paint(color, 1.4 * s, alpha));
      c.drawCircle(o + Offset.fromDirection(v, far), 1.1 * s, _solid(color, alpha));
    }
  }
}

/// Marcas dos temas da 5.0: um traço por item, separados por ";". A letra diz
/// a forma e, maiúscula, usa a segunda cor.
extension _WorldFx on _WritingFxPainter {
  static final _parsed = <String, List<(String, List<double>)>>{};

  void _glyph(Canvas c, double s, double grow, double alpha) {
    final items = _parsed[style.glyph] ??= [
      for (final item in style.glyph.split(';'))
        if (item.isNotEmpty)
          (
            item[0],
            [for (final n in item.substring(2).split(' ')) double.parse(n)],
          ),
    ];
    c.save();
    // Cresce a partir do meio da marca, com um balanço curto no fim.
    c.translate(9 * s, 9 * s);
    c.rotate((1 - grow) * -.5);
    c.scale(s * grow);
    c.translate(-9, -9);
    for (final (kind, v) in items) {
      final color = kind == kind.toUpperCase() ? style.second! : style.main;
      final fill = _solid(color, alpha), line = _paint(color, 1.5, alpha);
      switch (kind.toLowerCase()) {
        case 'c':
          c.drawCircle(Offset(v[0], v[1]), v[2], fill);
        case 'o':
          c.drawOval(
              Rect.fromCenter(center: Offset(v[0], v[1]), width: v[2], height: v[3]),
              fill);
        case 'r':
          c.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(v[0], v[1], v[2], v[3]),
                  const Radius.circular(1)),
              fill);
        case 'l':
          c.drawLine(Offset(v[0], v[1]), Offset(v[2], v[3]), line);
        case 'a':
          c.drawArc(Rect.fromCircle(center: Offset(v[0], v[1]), radius: v[2]),
              math.pi, math.pi, false, line);
        case 's':
          c.drawPath(
              Path()
                ..addPolygon([
                  for (var i = 0; i < 10; i++)
                    Offset(v[0], v[1]) +
                        Offset.fromDirection(i * math.pi / 5 - math.pi / 2,
                            i.isEven ? v[2] : v[2] * .45),
                ], true),
              fill);
        default:
          final points = [
            for (var i = 0; i + 1 < v.length; i += 2) Offset(v[i], v[i + 1]),
          ];
          final closed = kind.toLowerCase() == 'p';
          c.drawPath(Path()..addPolygon(points, closed), closed ? fill : line);
      }
    }
    c.restore();
  }
}
