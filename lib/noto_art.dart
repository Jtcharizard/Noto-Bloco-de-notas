import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lápis curto para desenhar cenas e transições: formas simples, com a cor em
/// 0xRRGGBB e a opacidade no fim. Listas de pontos são x1, y1, x2, y2...
class ArtPen {
  const ArtPen(this.c);

  final Canvas c;

  static Color color(int hex, [double a = 1]) =>
      Color(0xFF000000 | hex).withValues(alpha: a.clamp(0.0, 1.0));

  static Paint _fill(int hex, double a) => Paint()..color = color(hex, a);

  static Paint _pen(int hex, double w, double a) => Paint()
    ..color = color(hex, a)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static Path _smooth(List<double> xy, bool close) {
    final n = xy.length ~/ 2;
    Offset at(int i) => Offset(xy[(i % n) * 2], xy[(i % n) * 2 + 1]);
    Offset mid(int i) => (at(i) + at(i + 1)) / 2;
    final path = Path();
    if (close) {
      path.moveTo(mid(n - 1).dx, mid(n - 1).dy);
      for (var i = 0; i < n; i++) {
        path.quadraticBezierTo(at(i).dx, at(i).dy, mid(i).dx, mid(i).dy);
      }
      return path..close();
    }
    path.moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < n - 1; i++) {
      final to = i == n - 2 ? at(n - 1) : mid(i);
      path.quadraticBezierTo(at(i).dx, at(i).dy, to.dx, to.dy);
    }
    if (n == 2) path.lineTo(at(1).dx, at(1).dy);
    return path;
  }

  /// Forma macia fechada em volta dos pontos.
  static Path blobPath(List<double> xy) => _smooth(xy, true);

  /// Elipse pelo centro.
  void o(double x, double y, double w, double h, int hex, [double a = 1]) =>
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          _fill(hex, a));

  /// Disco.
  void d(double x, double y, double r, int hex, [double a = 1]) =>
      c.drawCircle(Offset(x, y), r, _fill(hex, a));

  /// Retângulo pelo canto, com cantos redondos.
  void r(double x, double y, double w, double h, double k, int hex,
          [double a = 1]) =>
      c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(k)),
          _fill(hex, a));

  void l(double x1, double y1, double x2, double y2, double w, int hex,
          [double a = 1]) =>
      c.drawLine(Offset(x1, y1), Offset(x2, y2), _pen(hex, w, a));

  /// Polígono.
  void p(List<double> xy, int hex, [double a = 1]) => c.drawPath(
      Path()
        ..addPolygon([
          for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1]),
        ], true),
      _fill(hex, a));

  /// Mancha macia fechada.
  void b(List<double> xy, int hex, [double a = 1]) =>
      c.drawPath(_smooth(xy, true), _fill(hex, a));

  /// Traço macio aberto.
  void k(List<double> xy, double w, int hex, [double a = 1]) =>
      c.drawPath(_smooth(xy, false), _pen(hex, w, a));

  void ring(double x, double y, double r, double w, int hex, [double a = 1]) =>
      c.drawCircle(Offset(x, y), r, _pen(hex, w, a));

  /// Arco de [from] por [sweep] voltas.
  void arc(double x, double y, double r, double from, double sweep, double w,
          int hex, [double a = 1]) =>
      c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r),
          from * math.pi * 2, sweep * math.pi * 2, false, _pen(hex, w, a));

  void star(double x, double y, double r, int hex,
      [double a = 1, int points = 5, double inner = .45, double turn = 0]) {
    p([
      for (var i = 0; i < points * 2; i++) ...[
        x + math.sin(turn + i * math.pi / points) * (i.isEven ? r : r * inner),
        y - math.cos(turn + i * math.pi / points) * (i.isEven ? r : r * inner),
      ],
    ], hex, a);
  }

  /// Tudo abaixo de [y], de um lado ao outro.
  void hill(double h, double Function(double x) y, int hex, [double a = 1]) {
    final path = Path()..moveTo(-2, h + 2);
    for (var x = -2.0; x <= 102; x += 2) {
      path.lineTo(x, y(x));
    }
    c.drawPath(path
      ..lineTo(102, h + 2)
      ..close(), _fill(hex, a));
  }

  void glow(double x, double y, double r, int hex, [double a = 1]) {
    final at = Offset(x, y);
    c.drawCircle(
        at,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color(hex, a), color(hex, 0)])
              .createShader(Rect.fromCircle(center: at, radius: r)));
  }

  /// Desenha [body] com a origem em ([x], [y]).
  void at(double x, double y, VoidCallback body,
      {double turn = 0, double s = 1, double sx = 1}) {
    c.save();
    c.translate(x, y);
    c.rotate(turn);
    c.scale(s * sx, s);
    body();
    c.restore();
  }
}
