part of 'noto_transitions.dart';

// Transições dos temas da 5.0.

Offset _mid(Size s) => Offset(s.width / 2, s.height / 2);

double _soft(double t, double from, double span) =>
    Curves.easeInOut.transform(_part(t, from, span));

/// Pontos em x1, y1, x2, y2... virados, ampliados e levados para [at].
Path _stamp(Path path, Offset at, double scale, [double turn = 0]) =>
    path.transform((Matrix4.translationValues(at.dx, at.dy, 0)
          ..rotateZ(turn)
          ..scaleByDouble(scale, scale, 1, 1))
        .storage);

Path _poly(List<double> xy) => Path()
  ..addPolygon(
      [for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1])], true);

/// Grade de [cols] colunas com células quadradas.
void _cells(Size s, int cols, void Function(Offset center, double side, int col, int row, int rows) each) {
  if (s.isEmpty) return;
  final side = s.width / cols, rows = (s.height / side).ceil();
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      each(Offset((col + .5) * side, (row + .5) * side), side, col, row, rows);
    }
  }
}

/// Pelúcia: um remendo de coração.
Path _inPlush(Size s, double t) => t <= 0
    ? Path()
    : _stamp(
        Path()
          ..moveTo(0, 1.1)
          ..cubicTo(-2, -.2, -1.1, -1.5, 0, -.6)
          ..cubicTo(1.1, -1.5, 2, -.2, 0, 1.1)
          ..close(),
        _mid(s).translate(0, s.height * .02),
        _diag(s) * (.06 * math.sin(math.min(1, t * 5) * 1.57) + 1.35 * t * t),
        math.sin(t * 12) * .12 * (1 - t));

/// Soninho: a coberta sobe em babados.
Path _inSleepy(Size s, double t) => _below(
    s,
    (k) => s.height * (1.04 - 1.16 * Curves.easeInOut.transform(t)) - (math.sin(k * math.pi * 6).abs()) * 22 * math.sin(t * math.pi) + math.sin(k * 3 + t * 5) * 12 * math.sin(t * math.pi),
    steps: 72);

/// Sushi: fileiras correm em sentidos contrários, como esteiras.
Path _inSushi(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), h = s.height / 6;
  for (var i = 0; i < 6; i++) {
    final w = (s.width + h * 2) * _soft(t, i * .05, .72);
    if (w > 0) p.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i.isEven ? -h : s.width + h - w, i * h - 1, w, h + 2), Radius.circular(h / 2)));
  }
  return p;
}

/// Pizzaria: a pizza é servida fatia por fatia.
Path _inPizzeria(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = _mid(s);
  for (var i = 0; i < 8; i++) {
    final r = _diag(s) * .8 * _soft(t, i * .085, .38);
    if (r <= 0) continue;
    p.addPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..arcTo(Rect.fromCircle(center: c, radius: r), i * math.pi / 4 - 1.58, math.pi / 4 + .03, false)
          ..close(),
        Offset.zero);
  }
  return p;
}

/// Melancia: mordidas da direita para a esquerda.
Path _inWatermelon(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  if (t <= 0) return p;
  final r = s.height / 9, x = s.width + r - (s.width + r * 2.4) * Curves.easeInOut.transform(t);
  for (var i = 0; i < 7; i++) {
    p.addOval(Rect.fromCircle(center: Offset(x + r * .6 + math.sin(i * 2.1) * r * .3, (i + .5) * s.height / 7), radius: r));
  }
  return p..addRect(Rect.fromLTRB(x + r * .75, -10, s.width + r * 4, s.height + 10));
}

/// Chocolate: a calda escorre do alto.
Path _inChocolate(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 9;
  for (var i = 0; i < 9; i++) {
    final y = (s.height + w * 2) * _soft(t, _rnd(i, 3) * .3, .68) - w;
    p.addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(i * w - 2, -w * 3, (i + 1) * w + 2, y), Radius.circular(w / 2)));
  }
  return p;
}

/// Hamburgueria: as camadas caem e se empilham de baixo para cima.
Path _inBurger(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), h = s.height / 7;
  for (var i = 0; i < 7; i++) {
    final k = Curves.easeIn.transform(_part(t, i * .1, .38));
    if (k <= 0) continue;
    final y = -h * 1.2 + (s.height - i * h - h + h * 1.2) * k;
    p.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-10, y - 1, s.width + 20, h + 2), Radius.circular(10 * (1 - k))));
  }
  return p;
}

/// Churrasco: a brasa pega embaixo e sobe queimando.
Path _inBarbecue(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  _cells(s, 6, (o, side, col, row, rows) {
    final r = side * 1.05 * _soft(t, (1 - row / rows) * .5 + _rnd(col + row * 6, 2) * .16, .3);
    if (r > 0) p.addPath(_around(o, 9, (k) => r * (.82 + _rnd((k * 9).round() + col, row) * .3)), Offset.zero);
  });
  return p;
}

/// Caverna: estalactites e estalagmites se encontram.
Path _inCave(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), k = Curves.easeInOut.transform(t), w = s.width / 6;
  if (t <= 0) return p;
  // Cada lado é uma fileira de dentes; o fundo dela anda junto.
  List<double> teeth(double base, double dir, int salt) => [
        -w, base - dir * 40, //
        for (var i = -1; i < 7; i++) ...[
          i * w, base + dir * s.height * (.72 * k - .02),
          i * w + w / 2, base + dir * s.height * (.72 * k - .02 + (.1 + _rnd(i + 2, salt) * .16) * math.sin(math.min(1, t * 3) * 1.57)),
        ],
        s.width + w, base - dir * 40,
      ];
  return p
    ..addPath(_poly(teeth(0, 1, 1)), Offset.zero)
    ..addPath(_poly(teeth(s.height, -1, 4).reversedPairs), Offset.zero);
}

extension on List<double> {
  /// Mesmos pontos na ordem contrária, para o preenchimento somar.
  List<double> get reversedPairs => [
        for (var i = length - 2; i >= 0; i -= 2) ...[this[i], this[i + 1]],
      ];
}

/// Horta: os canteiros brotam de baixo para cima, em tufos.
Path _inVeggies(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  const rows = 7;
  final gap = s.height / rows, w = s.width / 6;
  for (var row = 0; row < rows; row++) {
    for (var i = 0; i < 7; i++) {
      final k = _soft(t, row * .075 + _rnd(i + row * 7, 2) * .1, .42);
      if (k <= 0) continue;
      final o = Offset((i + (row.isOdd ? 0 : .5)) * w, s.height - row * gap);
      p.addPath(_around(o.translate(0, -gap * .5 * k), 14, (q) => gap * .98 * k * ((q * 14).round().isEven ? 1 : .86)), Offset.zero);
    }
  }
  return p;
}

/// Colmeia: favos se abrem do meio para fora.
Path _inHive(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), r = s.width / 7;
  for (var j = -1; j * r * 1.5 < s.height + r * 2; j++) {
    for (var i = -1; i < 6; i++) {
      final o = Offset((i + (j.isOdd ? .5 : 0)) * r * 1.732, j * r * 1.5);
      final k = _soft(t, (o - _mid(s)).distance / _diag(s) * .95, .4);
      if (k > 0) p.addPath(_around(o, 6, (_) => r * 1.03 * k), Offset.zero);
    }
  }
  return p;
}

/// Tulipas: a flor abre.
Path _inTulips(Size s, double t) => t <= 0
    ? Path()
    : _stamp(
        Path()
          ..moveTo(-1, -1.2)
          ..quadraticBezierTo(-.6, -.9, -.45, -.65)
          ..quadraticBezierTo(-.3, -1.2, 0, -1.6)
          ..quadraticBezierTo(.3, -1.2, .45, -.65)
          ..quadraticBezierTo(.6, -.9, 1, -1.2)
          ..cubicTo(1.35, .1, .9, 1.1, 0, 1.1)
          ..cubicTo(-.9, 1.1, -1.35, .1, -1, -1.2)
          ..close(),
        Offset(s.width / 2, s.height * (.5 + .12 * (1 - t))),
        _diag(s) * (.05 * math.min(1, t * 5) + 1.25 * t * t));

/// Submarino: as vigias se abrem uma a uma.
Path _inSubmarine(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  const spots = [(.5, .5, 0.0), (.18, .24, .1), (.82, .3, .16), (.2, .78, .2), (.8, .76, .24), (.5, .06, .28), (.5, .96, .3)];
  for (final (x, y, d) in spots) {
    final r = s.longestSide * .44 * _soft(t, d, .66);
    if (r > 0) p.addOval(Rect.fromCircle(center: Offset(x * s.width, y * s.height), radius: r));
  }
  return p;
}

/// Navio Pirata: a vela desce estufada pelo vento.
Path _inPirate(Size s, double t) {
  if (s.isEmpty) return Path();
  final y = s.height * 1.12 * Curves.easeInOut.transform(t) - s.height * .02, belly = s.height * .16 * math.sin(t * math.pi);
  return Path()
    ..moveTo(-10, -20)
    ..lineTo(s.width + 10, -20)
    ..lineTo(s.width + 10, y)
    ..quadraticBezierTo(s.width / 2, y + belly * 2 * (t < .5 ? .5 : 1), -10, y)
    ..close();
}

void _onPirate(Canvas c, Size s, double t) {
  final y = s.height * 1.12 * Curves.easeInOut.transform(t) - s.height * .02, belly = s.height * .16 * math.sin(t * math.pi);
  final p = ArtPen(c), low = belly * 2 * (t < .5 ? .5 : 1);
  p
    ..k([-10, y, s.width * .5, y + low, s.width + 10, y], 7, 0xF0C063)
    ..k([-10, y - 16, s.width * .5, y + low - 16, s.width + 10, y - 16], 2, 0xD9534A);
}

/// Atlântida: as colunas engrossam até virar parede.
Path _inAtlantis(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 5;
  for (var i = 0; i < 5; i++) {
    final d = (i - 2).abs() * .08, k = _soft(t, d, .8);
    if (k <= 0) continue;
    final x = (i + .5) * w, half = w * .52 * k, top = s.height * (1 - _soft(t, d, .45));
    p
      ..addRect(Rect.fromLTRB(x - half, top, x + half, s.height + 4))
      ..addRect(Rect.fromLTRB(x - half * 1.3, top - 14, x + half * 1.3, top + 8));
  }
  return p;
}

/// Iceberg: a montanha de gelo emerge.
Path _inIceberg(Size s, double t) {
  if (s.isEmpty) return Path();
  final w = s.width, h = s.height, y = h * (1.02 - 1.75 * Curves.easeInOut.transform(t));
  return _poly([-w * .3, h * 2, -w * .3, y + h * .72, w * .12, y + h * .4, w * .28, y + h * .36, w * .52, y, w * .68, y + h * .24, w * .84, y + h * .3, w * 1.3, y + h * .72, w * 1.3, h * 2]);
}

double _surfX(Size s, double t, double k) =>
    s.width * (1.75 * Curves.easeInOut.transform(t) - .25) + s.width * .28 * math.sin(k * math.pi * 1.15 - .5) * (1 - t * .3) - 20;

/// Surfe: a onda corre a tela de lado.
Path _inSurf(Size s, double t) => _leftOf(s, (k) => _surfX(s, t, k));

void _onSurf(Canvas c, Size s, double t) {
  final p = ArtPen(c);
  for (var i = 0; i < 26; i++) {
    final k = i / 25;
    p.d(_surfX(s, t, k) + math.sin(i * 2 + t * 20) * 5, k * s.height, 10 + _rnd(i) * 9, i % 3 == 0 ? 0xBFF5EC : 0xFFFFFF, .95);
  }
}

/// Furacão: braços em espiral que engrossam girando.
Path _inHurricane(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = _mid(s), far = _diag(s) * .62;
  if (t <= 0) return p;
  final w = math.pi / 5 * 1.04 * Curves.easeInOut.transform(t), reach = far * math.min(1, t * 1.8);
  for (var arm = 0; arm < 5; arm++) {
    final pts = <Offset>[];
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i <= 18; i++) {
        final k = side < 0 ? i / 18 : 1 - i / 18;
        pts.add(c + Offset.fromDirection(arm * math.pi * .4 + k * 2.6 - t * 3 + side * w, reach * k));
      }
    }
    p.addPath(Path()..addPolygon(pts, true), Offset.zero);
  }
  return p..addOval(Rect.fromCircle(center: c, radius: far * .9 * t * t * t));
}

/// Amanhecer: os raios se abrem até tudo virar dia.
Path _inDawn(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = Offset(s.width / 2, s.height * 1.04), r = _diag(s) * 1.2;
  if (t <= 0) return p;
  final w = math.pi / 18 * 1.05 * Curves.easeInOut.transform(t);
  for (var i = 0; i <= 9; i++) {
    final a = -math.pi + i * math.pi / 9;
    p.addPath(Path()..addPolygon([c, c + Offset.fromDirection(a - w, r), c + Offset.fromDirection(a + w, r)], true), Offset.zero);
  }
  return p..addOval(Rect.fromCircle(center: c, radius: s.width * .34 * math.min(1, t * 2)));
}

/// Pipas: um losango que sobe balançando.
Path _inKites(Size s, double t) => t <= 0
    ? Path()
    : _stamp(_poly([0, -1.2, .95, 0, 0, 1.2, -.95, 0]), _kiteAt(s, t), _diag(s) * (.07 * math.min(1, t * 5) + 1.2 * t * t), math.sin(t * 10) * .24 * (1 - t));

Offset _kiteAt(Size s, double t) => Offset(s.width * (.5 + math.sin(t * 9) * .1 * (1 - t)), s.height * (.5 + .22 * (1 - t) * (1 - t)));

void _onKites(Canvas c, Size s, double t) {
  if (t <= 0) return;
  final o = _kiteAt(s, t), k = _diag(s) * (.07 * math.min(1, t * 5) + 1.2 * t * t), p = ArtPen(c);
  for (var i = 0; i < 7; i++) {
    final y = o.dy + k * 1.2 + i * 18, x = o.dx + math.sin(i * .8 - t * 20) * (5 + i * 2);
    p.r(x - 6, y, 12, 13, 2, i.isEven ? 0xF25F4C : 0xFFD23F);
  }
}

/// Marte: a poeira do pouso se espalha baixa e depois sobe.
Path _inMars(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  if (t <= 0) return p;
  final w = s.width * 2.6 * math.pow(t, .8), h = s.height * 2.7 * t * t;
  p.addOval(Rect.fromCenter(center: Offset(s.width / 2, s.height * .96), width: w, height: h + 20));
  for (var i = 0; i < 8; i++) {
    final a = math.pi + (i + .5) * math.pi / 8;
    p.addOval(Rect.fromCircle(center: Offset(s.width / 2 + math.cos(a) * w * .48, s.height * .96 + math.sin(a) * h * .48), radius: s.width * .16 * math.min(1, t * 2)));
  }
  return p;
}

/// Saturno: o anel inclinado engorda até virar tudo.
Path _inSaturn(Size s, double t) => t <= 0
    ? Path()
    : _stamp(Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 2.2 * math.min(1, t * 1.7), height: 2.2 * math.pow(t, 2.2).toDouble() + .02)), _mid(s), _diag(s) * .62, -.4);

/// Buraco Negro: a tela antiga é engolida pelo centro.
Path _inBlackHole(Size s, double t) {
  if (s.isEmpty) return Path();
  final k = 1 - Curves.easeInOut.transform(t), p = Path()..fillType = PathFillType.evenOdd;
  if (t <= 0) return Path();
  p.addRect(Rect.fromLTRB(-_diag(s), -_diag(s), s.width + _diag(s), s.height + _diag(s)));
  if (k > .002) p.addPath(_around(_mid(s), 60, (q) => _diag(s) * .56 * k * (1 + .06 * math.sin(q * _tau * 5 + t * 14)), turn: t * 3), Offset.zero);
  return p;
}

void _onBlackHole(Canvas c, Size s, double t) {
  final r = _diag(s) * .56 * (1 - Curves.easeInOut.transform(t)), p = ArtPen(c);
  for (var i = 0; i < 3; i++) {
    p.arc(s.width / 2, s.height / 2, r * (1 + i * .05), t * 2 + i * .3, .62, 9 - i * 2.6, [0xFFF1C4, 0xFFB057, 0xFF6B4A][i], .9);
  }
}

/// Constelações: estrelas de quatro pontas acendem e se juntam.
Path _inConstellations(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  for (var i = 0; i < 9; i++) {
    final o = Offset(s.width * (.16 + (i % 3) * .34 + (_rnd(i, 1) - .5) * .12), s.height * (.14 + (i ~/ 3) * .36 + (_rnd(i, 2) - .5) * .1));
    final k = _soft(t, i * 5 % 9 * .035, .7);
    if (k > 0) p.addPath(_around(o, 8, (q) => s.longestSide * .42 * k * ((q * 8).round().isEven ? 1 : .22 + .7 * k)), Offset.zero);
  }
  return p;
}

/// Microscópio: a célula se divide em duas, quatro, oito...
Path _inMicroscope(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  if (t <= 0) return p;
  final a = _soft(t, .1, .35), b = _soft(t, .35, .4), r = s.longestSide * (.05 * math.min(1, t * 5) + .36 * t * t + .1 * t);
  for (var i = 0; i < 8; i++) {
    final dx = (i % 2 == 0 ? -1 : 1) * s.width * .26 * a, dy = ((i ~/ 2) - 1.5) * s.height * .28 * b;
    p.addOval(Rect.fromCircle(center: _mid(s).translate(dx, dy), radius: r));
  }
  return p;
}

/// Egito: a pirâmide cresce em degraus.
Path _inEgypt(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), n = 12, h = s.height / n, k = Curves.easeInOut.transform(t);
  for (var i = 0; i < n; i++) {
    final half = s.width * (1.75 * k - i * .1);
    if (half > 0) p.addRect(Rect.fromLTRB(s.width / 2 - half, s.height - (i + 1) * h - 1, s.width / 2 + half, s.height - i * h + 1));
  }
  return p;
}

/// Veneza: três janelas em arco sobem lado a lado.
Path _inVenice(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 3;
  for (var i = 0; i < 3; i++) {
    final y = s.height + w - (s.height + w * 2.1) * _soft(t, [.12, 0.0, .2][i], .78), open = .8 + .22 * _part(t, .5, .4), x = (i + .5) * w;
    p.addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(x - w * open / 2 - 1, y, x + w * open / 2 + 1, s.height + w * 2), topLeft: Radius.circular(w / 2), topRight: Radius.circular(w / 2)));
  }
  return p;
}

/// Grécia: a escadaria sobe degrau por degrau.
Path _inGreece(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 8;
  for (var i = 0; i < 8; i++) {
    final y = s.height * (1.02 - 1.06 * _soft(t, i * .07, .46));
    p.addRect(Rect.fromLTRB(i * w - 1, y, (i + 1) * w + 1, s.height + 10));
  }
  return p;
}

/// Rio de Janeiro: faixas onduladas engrossam como um calçadão.
Path _inRio(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), n = 9, gap = s.height / n;
  if (t <= 0) return p;
  final half = gap * .56 * Curves.easeInOut.transform(t);
  for (var i = -1; i <= n; i++) {
    double y(double k) => (i + .5) * gap + math.sin(k * _tau * 1.5 + i * math.pi) * gap * .34 * math.sin(t * math.pi) ;
    p.addPath(Path()..addPolygon([
          for (var q = 0; q <= 30; q++) Offset(s.width * (q / 30 * 1.1 - .05), y(q / 30) - half),
          for (var q = 30; q >= 0; q--) Offset(s.width * (q / 30 * 1.1 - .05), y(q / 30) + half),
        ], true), Offset.zero);
  }
  return p;
}

/// Sertão: a sanfona se abre do meio, com o fole em ziguezague.
Path _inSertao(Size s, double t) {
  if (t <= 0 || s.isEmpty) return Path();
  final half = s.width * .64 * Curves.easeInOut.transform(t), tooth = s.width * .07 * math.sin(math.min(1, t * 3) * 1.57);
  const n = 16;
  double edge(int i) => half + (i.isEven ? 0 : -tooth) * (half > tooth ? 1 : half / tooth);
  return Path()
    ..addPolygon([
      for (var i = 0; i <= n; i++) Offset(s.width / 2 + edge(i), s.height * i / n),
      for (var i = n; i >= 0; i--) Offset(s.width / 2 - edge(i), s.height * i / n),
    ], true);
}

/// Marrocos: um arco de ponta cresce a partir do chão.
Path _inMorocco(Size s, double t) => t <= 0
    ? Path()
    : _stamp(
        Path()
          ..moveTo(-.62, .1)
          ..lineTo(-.62, -.5)
          ..cubicTo(-1.05, -.9, -.8, -1.3, -.4, -1.5)
          ..cubicTo(-.15, -1.6, -.05, -1.75, 0, -1.95)
          ..cubicTo(.05, -1.75, .15, -1.6, .4, -1.5)
          ..cubicTo(.8, -1.3, 1.05, -.9, .62, -.5)
          ..lineTo(.62, .1)
          ..close(),
        Offset(s.width / 2, s.height * (1.0 + .3 * t)),
        s.longestSide * (.12 * math.min(1, t * 4) + 1.5 * t * t));

/// Tóquio: portas de papel correm para os lados.
Path _inTokyo(Size s, double t) {
  if (s.isEmpty) return Path();
  final half = s.width * .52 * Curves.easeInOut.transform(t);
  return Path()..addRect(Rect.fromLTRB(s.width / 2 - half, -10, s.width / 2 + half, s.height + 10));
}

void _onTokyo(Canvas c, Size s, double t) {
  final half = s.width * .52 * Curves.easeInOut.transform(t), p = ArtPen(c), w = s.width / 2;
  for (final side in [-1.0, 1.0]) {
    final x = side < 0 ? w - half - w : w + half;
    p.r(x, 0, w, s.height, 0, 0xFFF6E8);
    for (var i = 0; i <= 3; i++) {
      p.r(x + i * (w - 6) / 3, 0, 6, s.height, 0, 0x3A2333);
    }
    for (var i = 0; i <= 8; i++) {
      p.r(x, i * (s.height - 6) / 8, w, i == 0 || i == 8 ? 6 : 3, 0, 0x3A2333);
    }
  }
}

/// Metrô: linhas com curva engrossam como no mapa.
Path _inSubway(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), n = 6, gap = s.height * 1.5 / n;
  final half = gap * .58 * _soft(t, .25, .75) + 5 * math.min(1, t * 8);
  if (t <= 0) return p;
  for (var i = 0; i < n; i++) {
    final y = (i + .5) * gap - s.height * .25, to = s.width * 1.1 * _part(t, i * .04, .4), a = s.width * .35, b = s.width * .6, up = gap * .5;
    double at(double x) => x < a ? y : x > b ? y - up : y - up * (x - a) / (b - a);
    final xs = [0.0, a, b, s.width * 1.1].map((x) => math.min(x, to)).toList();
    p.addPath(Path()..addPolygon([
          for (final x in xs) Offset(x - 5, at(x) - half),
          for (final x in xs.reversed) Offset(x - 5, at(x) + half),
        ], true), Offset.zero);
  }
  return p;
}

/// Aeroporto: as plaquinhas do painel viram em sequência.
Path _inAirport(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  _cells(s, 8, (o, side, col, row, rows) {
    final k = _soft(t, (col / 8 + row / rows) * .33, .34);
    if (k > 0) p.addRect(Rect.fromCenter(center: o, width: side + 1.5, height: (side + 1.5) * k));
  });
  return p;
}

/// Lavanderia: o tambor gira e cresce.
Path _inLaundry(Size s, double t) => t <= 0
    ? Path()
    : _around(_mid(s), 72, (k) => _diag(s) * .78 * math.pow(t, 1.5) * (1 + .16 * math.sin(k * _tau * 4) * (1 - t)), turn: t * 7);

/// Fadas: o pó brilhante gira e se espalha.
Path _inFairies(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  for (var i = 0; i < 46; i++) {
    final q = i / 45, k = _soft(t, q * .5, .48);
    if (k <= 0) continue;
    p.addOval(Rect.fromCircle(center: _mid(s) + Offset.fromDirection(i * 2.4 + t * 1.2, _diag(s) * .54 * math.sqrt(q)), radius: _diag(s) * .145 * k));
  }
  return p;
}

/// Magia: a estrela de sete pontas gira e toma a tela.
Path _inMagic(Size s, double t) {
  if (s.isEmpty) return Path();
  if (t <= 0) return Path();
  final r = _diag(s) * (.08 * math.min(1, t * 5) + 1.1 * t * t);
  return _around(_mid(s), 14, (k) => (k * 14).round().isEven ? r : r * (.48 + .4 * t), turn: t * 2.2);
}

/// Sereia: a concha abre em leque.
Path _inMermaid(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = Offset(s.width / 2, s.height * 1.02), r = _diag(s) * 1.05 * Curves.easeOut.transform(_part(t, 0, .75));
  if (t <= 0) return p;
  final spread = math.pi * .56 * _soft(t, .06, .9);
  for (var i = 0; i < 9; i++) {
    final a = -math.pi / 2 + (i - 4) / 4 * spread, w = spread / 8 + .05;
    p.addPath(Path()
      ..moveTo(c.dx, c.dy + 6)
      ..lineTo(c.dx + math.cos(a - w) * r, c.dy + math.sin(a - w) * r)
      ..quadraticBezierTo(c.dx + math.cos(a) * r * 1.14, c.dy + math.sin(a) * r * 1.14, c.dx + math.cos(a + w) * r, c.dy + math.sin(a + w) * r)
      ..close(), Offset.zero);
  }
  return p;
}

/// Ilhas Flutuantes: as ilhas sobem e se encostam.
Path _inSkyIslands(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final k = _soft(t, i * 3 % 8 * .035, .74);
    if (k <= 0) continue;
    final o = Offset(s.width * (i.isEven ? .22 : .78), s.height * (.05 + (i ~/ 2) * .3 + (1 - k) * .3));
    p.addPath(_stamp(ArtPen.blobPath([-1, 0, -.6, -.5, .1, -.62, .7, -.45, 1.05, 0, .7, .5, .25, 1, -.1, 1.2, -.5, .7]), o, s.longestSide * .5 * k), Offset.zero);
  }
  return p;
}

/// Labirinto: o caminho em espiral se fecha de fora para dentro.
Path _inLabyrinth(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  const cols = 7;
  final side = s.width / cols, rows = (s.height / side).ceil();
  var left = 0, top = 0, right = cols - 1, bottom = rows - 1;
  final cells = <(int, int)>[];
  while (left <= right && top <= bottom) {
    for (var x = left; x <= right; x++) {
      cells.add((x, top));
    }
    for (var y = top + 1; y <= bottom; y++) {
      cells.add((right, y));
    }
    if (bottom > top) {
      for (var x = right - 1; x >= left; x--) {
        cells.add((x, bottom));
      }
    }
    if (right > left) {
      for (var y = bottom - 1; y > top; y--) {
        cells.add((left, y));
      }
    }
    left++;
    top++;
    right--;
    bottom--;
  }
  final n = cells.length * t / .96;
  for (var i = 0; i < math.min(n, cells.length.toDouble()); i++) {
    p.addRect(Rect.fromLTWH(cells[i].$1 * side - 1, cells[i].$2 * side - 1, side + 2, side + 2));
  }
  return p;
}

/// Xadrez: as casas pretas entram por um lado, as brancas pelo outro.
Path _inChess(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  _cells(s, 6, (o, side, col, row, rows) {
    final dark = (col + row).isEven, k = _soft(t, (dark ? row / rows : 1 - row / rows) * .32 + (dark ? 0 : .3), .36);
    if (k > 0) p.addRect(Rect.fromCenter(center: o, width: (side + 2) * k, height: (side + 2) * k));
  });
  return p;
}

/// Baralho: o leque de cartas varre a tela.
Path _inCards(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = Offset(s.width / 2, s.height * 1.25), len = s.height * 1.5;
  const n = 11;
  for (var i = 0; i < n; i++) {
    final k = _soft(t, i * .045, .46);
    if (k <= 0) continue;
    final a = -.62 + 1.24 * i / (n - 1), w = s.width * .32;
    p.addPath(_stamp(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2, -len * k, w, len), const Radius.circular(18))), c, 1, a), Offset.zero);
  }
  return p;
}

/// Basquete: a rede se estica em losangos.
Path _inBasketball(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), side = s.width / 5;
  for (var j = -1; j * side * .62 < s.height + side; j++) {
    for (var i = -1; i < 7; i++) {
      final o = Offset((i + (j.isOdd ? .5 : 0)) * side, j * side * .62), k = _soft(t, o.dy.clamp(0, s.height) / s.height * .5, .46);
      if (k > 0) p.addPath(_poly([o.dx, o.dy - side * .66 * k, o.dx + side * .54 * k, o.dy, o.dx, o.dy + side * .66 * k, o.dx - side * .54 * k, o.dy]), Offset.zero);
    }
  }
  return p;
}

/// Skate: a rampa enche pelas bordas.
Path _inSkate(Size s, double t) => _below(s, (k) {
      final q = (k * 2 - 1).abs();
      return s.height * (1.03 - 1.5 * Curves.easeInOut.transform(t) + .44 * (1 - math.pow(q, 3)) * math.sin(math.min(1, t * 1.6) * 1.57));
    });

/// Corrida: faixas inclinadas passam voando.
Path _inRacing(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), h = s.height / 7, lean = h * .8;
  for (var i = 0; i < 7; i++) {
    final x = (s.width + lean * 2) * Curves.easeIn.transform(_part(t, i * 3 % 7 * .055, .6)) - lean;
    p.addPath(_poly([-lean * 3, i * h - 1, x + lean, i * h - 1, x, (i + 1) * h + 1, -lean * 3, (i + 1) * h + 1]), Offset.zero);
  }
  return p;
}

/// Aquarela: manchas de tinta se espalham no papel.
Path _inWatercolor(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  const spots = [(.3, .24), (.76, .4), (.24, .66), (.7, .84), (.86, .08), (.5, .5), (.1, .96)];
  for (final (i, (x, y)) in spots.indexed) {
    final k = _soft(t, i * .045, .7);
    if (k <= 0) continue;
    p.addPath(_around(Offset(x * s.width, y * s.height), 40, (q) => s.longestSide * .42 * k * (1 + .13 * math.sin(q * _tau * 3 + i) + .09 * math.sin(q * _tau * 7 + i * 2))), Offset.zero);
  }
  return p;
}

/// Piano: as teclas descem em escala.
Path _inPiano(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 7;
  for (var i = 0; i < 7; i++) {
    final y = s.height * 1.04 * Curves.easeOutCubic.transform(_part(t, .02 + i * .085, .42));
    if (y > 0) p.addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(i * w - 1, -20, (i + 1) * w + 1, y + 6), const Radius.circular(8)));
  }
  return p;
}

/// Rock: a palheta treme e cresce.
Path _inRock(Size s, double t) => t <= 0
    ? Path()
    : _stamp(
        Path()
          ..moveTo(0, 1.25)
          ..cubicTo(-.5, .9, -1.15, -.2, -1, -.7)
          ..cubicTo(-.8, -1.1, .8, -1.1, 1, -.7)
          ..cubicTo(1.15, -.2, .5, .9, 0, 1.25)
          ..close(),
        _mid(s).translate(math.sin(t * 60) * 7 * (1 - t), 0),
        _diag(s) * (.07 * math.min(1, t * 6) + 1.4 * t * t),
        math.sin(t * 40) * .1 * (1 - t));

/// Vitral: os vidros da rosácea acendem em anéis.
Path _inStainedGlass(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = _mid(s), far = _diag(s) * .56;
  const n = 12, rings = 4;
  for (var r = 0; r < rings; r++) {
    for (var i = 0; i < n; i++) {
      final k = _soft(t, r * .13 + (i * 5 % n) / n * .2, .34);
      if (k <= 0) continue;
      final a = i * _tau / n, w = _tau / n * .54 * k, r1 = far * (r + .5 - .53 * k) / rings, r2 = far * (r + .5 + .53 * k) / rings;
      p.addPath(Path()..addPolygon([
            c + Offset.fromDirection(a - w, math.max(0, r1)),
            c + Offset.fromDirection(a - w, r2 * 1.02),
            c + Offset.fromDirection(a, r2 * 1.05),
            c + Offset.fromDirection(a + w, r2 * 1.02),
            c + Offset.fromDirection(a + w, math.max(0, r1)),
          ], true), Offset.zero);
    }
  }
  return p..addOval(Rect.fromCircle(center: c, radius: far * .1 * t));
}

/// Olaria: um vaso gira no torno e cresce.
Path _inPottery(Size s, double t) {
  if (s.isEmpty) return Path();
  if (t <= 0) return Path();
  final spin = 1 + math.sin(t * 26) * .12 * (1 - t);
  final vase = Path()
    ..moveTo(-.5, -1.25)
    ..lineTo(.5, -1.25)
    ..cubicTo(.42, -.95, .4, -.8, .62, -.55)
    ..cubicTo(1.15, 0, .95, .65, .5, 1.05)
    ..lineTo(-.5, 1.05)
    ..cubicTo(-.95, .65, -1.15, 0, -.62, -.55)
    ..cubicTo(-.4, -.8, -.42, -.95, -.5, -1.25)
    ..close();
  return _stamp(vase.transform(Matrix4.diagonal3Values(spin, 2 - spin, 1).storage),
      _mid(s), _diag(s) * (.06 * math.min(1, t * 5) + 1.6 * t * t));
}

/// Circo: a lona desce em gomos a partir do mastro.
Path _inCircus(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), c = Offset(s.width / 2, -s.height * .06);
  const n = 9;
  for (var i = 0; i < n; i++) {
    final r = _diag(s) * 1.16 * _soft(t, i.isEven ? 0 : .22, .74);
    if (r <= 0) continue;
    final a = math.pi * i / n, w = math.pi / n + .02;
    p.addPath(Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r)
      ..quadraticBezierTo(c.dx + math.cos(a + w / 2) * r * 1.12, c.dy + math.sin(a + w / 2) * r * 1.12, c.dx + math.cos(a + w) * r, c.dy + math.sin(a + w) * r)
      ..close(), Offset.zero);
  }
  return p;
}

/// Synthwave: faixas de sol se abrem a partir do horizonte.
Path _inRetrowave(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), n = 10, h = s.height / 2 / n;
  for (var i = 0; i < n; i++) {
    final k = _soft(t, i * .045, .5);
    if (k <= 0) continue;
    for (final side in [-1.0, 1.0]) {
      p.addRect(Rect.fromCenter(center: Offset(s.width / 2, s.height / 2 + side * (i + .5) * h), width: s.width * 1.02, height: (h + 1.5) * k));
    }
  }
  return p;
}

Rect _photoRect(Size s, double t) {
  final k = _soft(t, .42, .56), w = s.width * (.62 + .5 * k);
  final h = w * 1.05 + (s.height * 1.1 - s.width * 1.05) * k * (s.height > s.width ? 1 : 0);
  return Rect.fromLTWH((s.width - w) / 2, -h * 1.1 + (s.height / 2 + h * .6) * _soft(t, 0, .45), w, h);
}

/// Polaroid: a foto sai da câmera e depois cresce.
Path _inPolaroid(Size s, double t) => t <= 0 ? Path() : (Path()..addRect(t > .96 ? (Offset.zero & s).inflate(20) : _photoRect(s, t)));

void _onPolaroid(Canvas c, Size s, double t) {
  if (t <= 0) return;
  final r = _photoRect(s, t);
  final frame = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Rect.fromLTRB(r.left - 16, r.top - 16, r.right + 16, r.bottom + 60))
    ..addRect(r);
  c
    ..drawPath(frame.shift(const Offset(3, 5)), Paint()..color = const Color(0x33000000))
    ..drawPath(frame, Paint()..color = const Color(0xFFFFFDF6));
}

/// Máquina de Escrever: cada tecla batida marca um círculo.
Path _inTypewriter(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  _cells(s, 5, (o, side, col, row, rows) {
    final i = col + row * 5, k = Curves.easeOutBack.transform(_part(t, i * 7 % (rows * 5) / (rows * 5) * .68, .26));
    if (k > 0) p.addOval(Rect.fromCircle(center: o, radius: side * .74 * k));
  });
  return p;
}

/// Planta Técnica: o desenho abre a partir do canto, com as cotas.
Path _inBlueprint(Size s, double t) => Path()..addRect(Rect.fromLTRB(-10, -10, _blueX(s, t), _blueY(s, t)));
double _blueX(Size s, double t) => s.width * 1.08 * _soft(t, 0, .62) - 2;
double _blueY(Size s, double t) => s.height * 1.06 * _soft(t, .22, .74) + 26 * math.min(1, t * 6) - 2;

void _onBlueprint(Canvas c, Size s, double t) {
  if (t <= 0) return;
  final x = _blueX(s, t), y = _blueY(s, t), p = ArtPen(c);
  p
    ..l(-5, y, x + 26, y, 2.4, 0xFFD98A)
    ..l(x, -5, x, y + 26, 2.4, 0xFFD98A)
    ..ring(x, y, 9, 2.4, 0xF4F9FF);
  for (var i = 0; i * 22 < x; i++) {
    p.l(i * 22.0, y, i * 22.0, y + (i % 5 == 0 ? 14 : 7), 1.6, 0xFFD98A);
  }
}

/// Madeira: as tábuas entram por cima e por baixo.
Path _inWood(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path(), w = s.width / 5;
  for (var i = 0; i < 5; i++) {
    final h = s.height * 1.02 * _soft(t, i * .07, .66);
    p.addRect(Rect.fromLTWH(i * w - 1, i.isEven ? -2 : s.height + 2 - h, w + 2, h));
  }
  return p;
}

/// Azulejo: cada peça gira até encaixar.
Path _inTiles(Size s, double t) {
  if (s.isEmpty) return Path();
  final p = Path();
  _cells(s, 5, (o, side, col, row, rows) {
    final k = _soft(t, (o - _mid(s)).distance / _diag(s) * .9, .46);
    if (k > 0) p.addPath(_stamp(Path()..addRect(const Rect.fromLTRB(-.51, -.51, .51, .51)), o, side * k, (1 - k) * math.pi / 2), Offset.zero);
  });
  return p;
}

/// Breu: um olho que se abre no escuro.
Path _inPitch(Size s, double t) {
  if (s.isEmpty) return Path();
  if (t <= 0) return Path();
  final y = s.height / 2, open = s.height * 1.7 * Curves.easeInOut.transform(t), w = s.width * (.5 + .9 * t);
  return Path()
    ..moveTo(s.width / 2 - w, y)
    ..quadraticBezierTo(s.width / 2, y - open, s.width / 2 + w, y)
    ..quadraticBezierTo(s.width / 2, y + open, s.width / 2 - w, y)
    ..close();
}
