part of 'noto_transitions.dart';

/// Transições dos temas da 4.17.

Paint _ink(int color, [double alpha = 1]) =>
    Paint()..color = Color(color).withValues(alpha: alpha);

Paint _pen(int color, double width, [double alpha = 1]) => _ink(color, alpha)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Chá da Tarde: a toalhinha de renda se abre girando.
Path _doily(Size s, double t) => _around(
      s.center(Offset.zero),
      144,
      (k) => _diag(s) * .62 * t * (1 + .07 * math.cos(k * _tau * 16).abs()),
      turn: (1 - t) * 1.2,
    );

void _paintDoily(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final r = _diag(s) * .62 * t;
  for (var i = 0; i < 16; i++) {
    final at = s.center(Offset.zero) +
        Offset.fromDirection(i * _tau / 16 + (1 - t) * 1.2 - math.pi / 2, r * .95);
    c.drawCircle(at, r * .045, _pen(0xFFF2A7B2, 3, 1 - t));
  }
}

/// Fileira de tricô [i]: quanto dela já foi tecido.
double _knitRow(double t, int i, int rows) => _part(t, i / rows * .9, .9 / rows + .04);

/// Tricô: as carreiras vão e voltam, ponto por ponto.
Path _knit(Size s, double t) {
  final p = Path();
  const rows = 9;
  final h = s.height / rows;
  for (var i = 0; i < rows; i++) {
    final k = _knitRow(t, i, rows);
    if (k <= 0) continue;
    final w = (s.width + h) * k;
    final r = i.isEven
        ? Rect.fromLTWH(-h / 2, i * h - 1, w, h + 2)
        : Rect.fromLTWH(s.width + h / 2 - w, i * h - 1, w, h + 2);
    p.addRRect(RRect.fromRectAndRadius(r, Radius.circular(k < 1 ? h * .4 : 0)));
  }
  return p;
}

void _paintNeedles(Canvas c, Size s, double t) {
  if (t <= 0 || t >= .97) return;
  const rows = 9;
  final h = s.height / rows, i = (t / .9 * rows).floor().clamp(0, rows - 1);
  final k = _knitRow(t, i, rows), x = i.isEven ? s.width * k : s.width * (1 - k);
  final at = Offset(x, (i + .5) * h), d = math.sin(t * 90) * .16;
  for (final side in [-1.0, 1.0]) {
    final e = at + Offset.fromDirection(-math.pi / 2 + side * (.6 + d), h * 1.7);
    c
      ..drawLine(at, e, _pen(0xFF4E2D47, 11))
      ..drawLine(at, e, _pen(0xFFF2DDB4, 7))
      ..drawCircle(e, 9, _ink(0xFFFF8FA3));
  }
}

/// Algodão-doce: flocos se enrolam no palito até virar uma nuvem só.
Path _floss(Size s, double t) {
  final p = Path(), c = Offset(s.width / 2, s.height * .5);
  if (t <= 0) return p;
  const n = 22;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeOut.transform(_part(t, i / n * .5, .5));
    if (k <= 0) continue;
    final far = i / n;
    p.addOval(Rect.fromCircle(
        center: c + Offset(math.cos(i * 2.4) * s.width * .6, math.sin(i * 2.4) * s.height * .56) * far,
        radius: s.longestSide * .34 * k));
  }
  return p;
}

/// Cachoeira: a água desce em fios de velocidades diferentes.
Path _falls(Size s, double t) {
  final p = Path()
    ..moveTo(-10, -20)
    ..lineTo(s.width + 10, -20);
  const n = 36;
  for (var i = n; i >= 0; i--) {
    final late = _rnd(i ~/ 3, 90) * .3;
    final k = Curves.easeIn.transform(_part(t, late, .7));
    p.lineTo(-10 + (s.width + 20) * i / n, -20 + (s.height + 60) * k + math.sin(i * 2.0) * 14 * k * (1 - k));
  }
  return p..close();
}

void _paintSpray(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  for (var i = 0; i < 26; i++) {
    final k = Curves.easeIn.transform(_part(t, _rnd(i * 36 ~/ 26 ~/ 3, 90) * .3, .7));
    c.drawCircle(
        Offset(s.width * (i + .5) / 26, (s.height + 40) * k - 14 + _rnd(i, 91) * 26),
        5 + _rnd(i, 92) * 12,
        _ink(0xFFF1FCFB, .8 * (1 - t)));
  }
}

/// Bambuzal: as varas crescem e fecham o bambuzal.
Path _canes(Size s, double t) {
  final p = Path();
  const n = 7;
  final w = s.width / n;
  for (var i = 0; i < n; i++) {
    final from = (i * 3 % n) / n * .34;
    final up = Curves.easeOut.transform(_part(t, from, .5));
    if (up <= 0) continue;
    final wide = w * (.42 + .6 * _part(t, from + .24, .42));
    final x = (i + .5) * w, top = s.height * (1 - up * 1.04);
    p.addRect(Rect.fromLTRB(x - wide / 2, top, x + wide / 2, s.height + 10));
    // Nós da vara.
    for (var y = s.height * .86; y > top + 10; y -= s.height * .16) {
      p.addRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: wide * 1.16, height: 12), const Radius.circular(6)));
    }
  }
  return p;
}

double _shoalX(Size s, double t, double k) =>
    -s.width * .3 + s.width * 1.5 * t - math.sin(k * math.pi) * -s.width * .14;

/// Recife: um cardume atravessa e traz a tela junto.
Path _shoal(Size s, double t) => _leftOf(
    s, (k) => _shoalX(s, t, k) + math.sin(k * _tau * 9).abs() * 16 * (1 - t));

void _paintShoal(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const tones = [0xFFFFB454, 0xFF6FE0D2, 0xFFFF8FB5, 0xFFFFE36E];
  for (var i = 0; i < 26; i++) {
    final k = _rnd(i, 93), r = 13 + _rnd(i, 94) * 13;
    final o = Offset(_shoalX(s, t, k) + (_rnd(i, 95) - .35) * 70, s.height * k + math.sin(t * 20 + i) * 7);
    final wag = math.sin(t * 60 + i) * r * .3;
    c
      ..drawPath(
          Path()
            ..addPolygon([o.translate(-r * .7, 0), o.translate(-r * 1.5, -r * .6 + wag), o.translate(-r * 1.5, r * .6 + wag)], true),
          _ink(tones[i % 4]))
      ..drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 1.2), _ink(tones[i % 4]))
      ..drawCircle(o.translate(r * .55, -r * .12), r * .14, _ink(0xFF0A2A40));
  }
}

(Offset, double) _moonAt(Size s, double t) {
  final slide = Curves.easeOut.transform(_part(t, 0, .5)), grow = Curves.easeIn.transform(_part(t, .4, .6));
  return (
    Offset(s.width * (1.3 - .8 * slide), s.height * (.3 + .2 * slide)),
    s.width * .2 + _diag(s) * .56 * grow,
  );
}

/// Eclipse: a lua entra na frente do sol e toma a tela.
Path _eclipseDisc(Size s, double t) {
  if (t <= 0) return Path();
  final (o, r) = _moonAt(s, t);
  return Path()..addOval(Rect.fromCircle(center: o, radius: r));
}

void _paintCorona(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final (o, r) = _moonAt(s, t);
  final fade = 1 - _part(t, .75, .25);
  for (final (w, a) in [(26.0, .16), (13.0, .34), (5.0, 1.0)]) {
    c.drawCircle(o, r, _pen(0xFFFFD48A, w, a * fade));
  }
  c.drawCircle(o + Offset.fromDirection(-2.3, r), 11, _ink(0xFFFFFFFF, fade));
}

/// Meteoros: riscos na diagonal que se alargam até virar céu.
Path _streaks(Size s, double t) {
  final p = Path();
  const n = 9;
  final slant = s.height * .55, step = (s.width + slant) / n;
  for (var i = 0; i < n; i++) {
    final from = _rnd(i, 96) * .3;
    final run = Curves.easeOut.transform(_part(t, from, .4));
    if (run <= 0) continue;
    final half = step * (.03 + .5 * Curves.easeIn.transform(_part(t, from + .22, .48)));
    final x = step * (i + .5);
    // De cima, à direita, para baixo, à esquerda.
    final a = Offset(x, -4), b = Offset(x - slant * run, -4 + (s.height + 8) * run);
    p.addPolygon([a.translate(half + .6, 0), b.translate(half + .6, 0), b.translate(-half - .6, 0), a.translate(-half - .6, 0)], true);
  }
  return p;
}

/// Neblina: faixas de bruma se estendem dos dois lados.
Path _mist(Size s, double t) {
  final p = Path();
  const n = 9;
  final h = s.height / n;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeInOut.transform(_part(t, _rnd(i, 97) * .28, .72));
    if (k <= 0) continue;
    final w = s.width * 2.6 * k, tall = h * (.5 + 1.5 * k);
    p.addOval(Rect.fromCenter(
        center: Offset(s.width * (i.isEven ? .1 + .4 * k : .9 - .4 * k), (i + .5) * h), width: w, height: tall * (1 + k)));
  }
  return p;
}

Rect _frameAt(Size s, double t) {
  final k = Curves.easeInOutCubic.transform(t);
  return Rect.fromCenter(
      center: s.center(Offset.zero), width: s.width * (.02 + 1.2 * k), height: s.height * (.02 + 1.12 * k));
}

/// Museu: a tela nova é um quadro que chega perto.
Path _frameIn(Size s, double t) => t <= 0 ? Path() : (Path()..addRect(_frameAt(s, t)));

void _paintFrame(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final r = _frameAt(s, t), w = 10 + 16 * t;
  c
    ..drawRect(r.inflate(w / 2), _pen(0xFFD8A24A, w)..strokeJoin = StrokeJoin.miter)
    ..drawRect(r.inflate(w * .8), _pen(0xFFF7DA95, 3)..strokeJoin = StrokeJoin.miter)
    ..drawRect(r.inflate(1), _pen(0xFF8A5F22, 3)..strokeJoin = StrokeJoin.miter);
}

const _awnings = 7;

/// Feira Livre: o toldo listrado desce.
Path _awning(Size s, double t) {
  final p = Path();
  final w = s.width / _awnings;
  for (var i = 0; i < _awnings; i++) {
    final k = Curves.easeOut.transform(_part(t, (i - 3).abs() * .05, .85));
    if (k <= 0) continue;
    final y = (s.height + w) * k - w / 2;
    p
      ..addRect(Rect.fromLTRB(i * w - .5, -10, (i + 1) * w + .5, y))
      ..addOval(Rect.fromCenter(center: Offset((i + .5) * w, y), width: w + 1, height: w));
  }
  return p;
}

void _paintAwning(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final w = s.width / _awnings;
  for (var i = 0; i < _awnings; i++) {
    final k = Curves.easeOut.transform(_part(t, (i - 3).abs() * .05, .85));
    final y = (s.height + w) * k - w / 2;
    final paint = _ink(i.isEven ? 0xFFE8503A : 0xFFFFFBF0);
    c
      ..drawRect(Rect.fromLTRB(i * w, y - w * 1.1, (i + 1) * w + .5, y), paint)
      ..drawArc(Rect.fromCenter(center: Offset((i + .5) * w, y), width: w, height: w), 0, math.pi, true, paint);
  }
}

/// Castelo: o portão em arco se abre para você entrar.
Path _gate(Size s, double t) {
  if (t <= 0) return Path();
  final k = Curves.easeIn.transform(t);
  final half = s.width * (.05 + .75 * k), top = s.height * (1 - 1.1 * math.min(1, t * 1.05)) - half * .1;
  return Path()
    ..moveTo(s.width / 2 - half, s.height + 10)
    ..lineTo(s.width / 2 - half, top + half)
    ..arcToPoint(Offset(s.width / 2 + half, top + half), radius: Radius.circular(half))
    ..lineTo(s.width / 2 + half, s.height + 10)
    ..close()
    ..addRect(Rect.fromLTRB(s.width / 2 - half, s.height * (1 - _part(t, .7, .3)) - (t >= .999 ? 10 : 0), s.width / 2 + half, s.height + 10));
}

void _paintGate(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  // Grade que sobe enquanto o portão cresce.
  final lift = s.height * 1.2 * _part(t, .1, .7), fade = 1 - _part(t, .6, .3);
  c
    ..save()
    ..clipPath(_gate(s, t));
  for (var i = 0; i < 9; i++) {
    final x = s.width * i / 8;
    c.drawLine(Offset(x, -20 - lift), Offset(x, s.height - lift), _pen(0xFF3B3566, 9, fade));
  }
  for (var i = 0; i < 12; i++) {
    final y = s.height * i / 12 - lift;
    c.drawLine(Offset(0, y), Offset(s.width, y), _pen(0xFF3B3566, 7, fade));
  }
  c.restore();
}

/// Fliperama: a ficha gira no ar e cai na tela.
Path _token(Size s, double t) {
  if (t <= 0) return Path();
  final r = s.width * .12 + _diag(s) * .62 * t * t;
  // Cada giro mostra a ficha de lado; perto da tela ela já vem de frente.
  final side = math.pow(1 - t, 3) * .85;
  final face = 1 - side * (1 - math.cos(t * _tau * 2).abs());
  return Path()
    ..addOval(Rect.fromCenter(
        center: Offset(s.width / 2, s.height * (.24 + .26 * math.min(1, t * 1.4))), width: r * 2 * face, height: r * 2));
}

Rect _screenAt(Size s, double t) {
  final k = Curves.easeInOut.transform(t);
  return Rect.fromCenter(
      center: s.center(Offset.zero),
      width: s.width * (.16 + 1.1 * k),
      height: s.width * .12 + (s.height * 1.08 - s.width * .12) * k);
}

RRect _tubeAt(Size s, double t) {
  final r = _screenAt(s, t);
  return RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide * .22 * (1 - _part(t, .8, .2))));
}

/// TV de Tubo: a televisão chega perto até a tela ser a sua.
Path _tubeIn(Size s, double t) => t <= 0 ? Path() : (Path()..addRRect(_tubeAt(s, t)));

void _paintTube(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final r = _screenAt(s, t), w = 14 + 34 * t;
  for (final d in [-1.0, 1.0]) {
    c.drawLine(r.topCenter, r.topCenter + Offset(d * r.width * .3, -r.width * .34), _pen(0xFFCFD8D6, 5));
  }
  c
    ..drawRRect(_tubeAt(s, t).inflate(w / 2), _pen(0xFFD96C47, w))
    ..drawRRect(_tubeAt(s, t).inflate(2), _pen(0xFF2A1C16, 5));
  // Linhas da imagem firmando.
  final fade = 1 - _part(t, .5, .4);
  if (fade > 0) {
    for (var y = r.top; y < r.bottom; y += 9) {
      c.drawLine(Offset(r.left, y), Offset(r.right, y), _pen(0xFFF5E6C5, 2, .3 * fade));
    }
  }
}

/// Circuito: a energia se espalha pela placa em ângulos de 45°.
Path _powerUp(Size s, double t) {
  final p = Path();
  const cols = 8;
  final side = s.width / cols, rows = (s.height / side).ceil();
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      final dx = (x - 3.5).abs(), dy = (y - (rows - 1) / 2).abs();
      // Distância de quem só anda reto ou na diagonal.
      final far = (math.max(dx, dy) + math.min(dx, dy) * .41) / (rows * .62);
      final k = _part(t, far * .62 + _rnd(y * 9 + x, 98) * .1, .26);
      if (k <= 0) continue;
      final c = Offset((x + .5) * side, (y + .5) * side), r = side * .78 * k;
      p.addPolygon([
        for (var i = 0; i < 8; i++) c + Offset.fromDirection(i * _tau / 8 + _tau / 16, r),
      ], true);
    }
  }
  return p;
}

double _veinX(Size s, double k) =>
    s.width * (.5 + .16 * math.sin(k * 7) + .06 * math.sin(k * 19 + 1));

/// Mármore: um veio dourado racha a pedra e as partes se afastam.
Path _veinSplit(Size s, double t) {
  if (t <= 0) return Path();
  const n = 40;
  double open(int i) => s.width * .8 * Curves.easeInOut.transform(_part(t, i / n * .3, .7));
  return Path()
    ..addPolygon([
      for (var i = 0; i <= n; i++) Offset(_veinX(s, i / n) - open(i), s.height * i / n),
      for (var i = n; i >= 0; i--) Offset(_veinX(s, i / n) + open(i), s.height * i / n),
    ].reversed.toList(), true);
}

void _paintVein(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const n = 40;
  for (final d in [-1.0, 1.0]) {
    final p = Path();
    for (var i = 0; i <= n; i++) {
      if (_part(t, i / n * .3, .02) <= 0) break;
      final x = _veinX(s, i / n) + d * s.width * .8 * Curves.easeInOut.transform(_part(t, i / n * .3, .7));
      i == 0 ? p.moveTo(x, 0) : p.lineTo(x, s.height * i / n);
    }
    c
      ..drawPath(p, _pen(0xFF8E8982, 9, .35))
      ..drawPath(p, _pen(0xFFD9B45E, 4));
  }
}

const _notes = 11;

/// Bilhete [i] do mural: lugar, lado e giro.
(Offset, double, double) _noteAt(Size s, int i) => (
      Offset(s.width * (i.isEven ? .27 : .75), s.height * (i * 2 + 1) / (_notes * 2)),
      s.width * .74,
      (_rnd(i, 99) - .5) * .3,
    );

/// Cortiça: os bilhetes vão sendo pregados até cobrir o mural.
Path _pinned(Size s, double t) {
  final p = Path();
  if (t >= .985) return p..addRect(Offset.zero & s);
  for (var i = 0; i < _notes; i++) {
    final k = Curves.easeOutBack.transform(_part(t, (i * 4 % _notes) / _notes * .6, .3));
    if (k <= 0) continue;
    final (o, side, turn) = _noteAt(s, i);
    p.addPolygon([
      for (var q = 0; q < 4; q++) o + Offset.fromDirection(turn + _tau / 8 + q * _tau / 4, side * .71 * k),
    ], true);
  }
  return p;
}

void _paintPins(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  for (var i = 0; i < _notes; i++) {
    final k = _part(t, (i * 4 % _notes) / _notes * .6 + .1, .1);
    if (k <= 0) continue;
    final (o, side, _) = _noteAt(s, i);
    final at = o.translate(0, -side * .3);
    final fade = 1 - _part(t, .85, .15);
    c
      ..drawCircle(at.translate(2, 4), 10, _ink(0xFF4A2E14, .3 * fade))
      ..drawCircle(at, 10 + 12 * (1 - k), _ink(const [0xFFE33E3E, 0xFF3C82C9, 0xFF2F9E6B, 0xFFFFC22E][i % 4], fade));
  }
}

Path _pocketAt(Size s, double t, [double inset = 0]) {
  final k = Curves.easeOut.transform(t);
  final top = s.height * (1.02 - 1.06 * k) + inset, half = s.width * (.34 + .34 * k) - inset;
  final x = s.width / 2, tip = s.height * (1.1 + .3 * k) - inset * 1.6;
  return Path()
    ..moveTo(x - half, top)
    ..lineTo(x + half, top)
    ..lineTo(x + half, tip - s.height * .12)
    ..lineTo(x, tip)
    ..lineTo(x - half, tip - s.height * .12)
    ..close();
}

/// Jeans: a tela nova sobe de dentro do bolso.
Path _pocketUp(Size s, double t) => t <= 0 ? Path() : _pocketAt(s, t);

void _paintSeam(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final fade = 1 - _part(t, .8, .2);
  c.drawPath(_pocketAt(s, t), _pen(0xFF1D3554, 6, fade));
  for (final m in _pocketAt(s, t, 13).computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 24) {
      c.drawPath(m.extractPath(d, d + 14), _pen(0xFFF2B84B, 4, fade));
    }
  }
}

/// Lanterna [i]: centro e tamanho no momento [t].
(Offset, double) _lanternAt(Size s, double t, int i) {
  final k = _part(t, (i * 5 % 9) / 9 * .32, .68);
  final e = Curves.easeInOut.transform(k);
  final goal = Offset(s.width * (.17 + (i % 3) * .33), s.height * (.14 + (i ~/ 3) * .36));
  return (
    Offset(goal.dx + math.sin(k * 7 + i) * 16 * (1 - k), s.height * 1.15 + (goal.dy - s.height * 1.15) * e),
    k <= 0 ? 0 : s.width * (.07 + .42 * math.pow(k, 3)),
  );
}

/// Lanternas: elas sobem do lago e se juntam.
Path _lanternRise(Size s, double t) {
  final p = Path();
  for (var i = 0; i < 9; i++) {
    final (o, r) = _lanternAt(s, t, i);
    if (r > 0) p.addOval(Rect.fromCenter(center: o, width: r * 2, height: r * 2.5));
  }
  return p;
}

void _paintLanterns(Canvas c, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final fade = 1 - _part(t, .72, .28);
  for (var i = 0; i < 9; i++) {
    final (o, r) = _lanternAt(s, t, i);
    if (r <= 0) continue;
    c
      ..drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 2.5), _pen(0xFFFFB85C, 7, fade))
      ..drawRect(Rect.fromCenter(center: o.translate(0, -r * 1.28), width: r * .7, height: r * .18), _ink(0xFFFFD27A, fade))
      ..drawRect(Rect.fromCenter(center: o.translate(0, r * 1.28), width: r * .7, height: r * .18), _ink(0xFFFFD27A, fade))
      ..drawLine(o.translate(0, r * 1.3), o.translate(0, r * 1.8), _pen(0xFFFFD27A, 3, fade));
  }
}

/// Páscoa: o ovo cresce balançando.
Path _eggGrow(Size s, double t) {
  if (t <= 0) return Path();
  final k = s.width * .16 * math.min(1, t * 6) + _diag(s) * .78 * t * t;
  final egg = Path()
    ..moveTo(0, -k * 1.3)
    ..cubicTo(k * .62, -k * 1.3, k, -k * .3, k, k * .16)
    ..cubicTo(k, k * .72, k * .56, k, 0, k)
    ..cubicTo(-k * .56, k, -k, k * .72, -k, k * .16)
    ..cubicTo(-k, -k * .3, -k * .62, -k * 1.3, 0, -k * 1.3)
    ..close();
  final m = Matrix4.translationValues(s.width / 2, s.height / 2, 0)
    ..rotateZ(math.sin(t * _tau * 2) * .22 * (1 - t));
  return egg.transform(m.storage);
}

/// Ano Novo: fogos se abrem em vários pontos até clarear tudo.
Path _fireworks(Size s, double t) {
  final p = Path();
  const spots = [
    Offset(.5, .36), Offset(.2, .18), Offset(.82, .22), Offset(.24, .62), //
    Offset(.78, .66), Offset(.5, .9), Offset(.5, .05),
  ];
  for (final (i, at) in spots.indexed) {
    final k = Curves.easeOut.transform(_part(t, i * .07, .56));
    if (k <= 0) continue;
    final r = s.longestSide * .4 * k, spike = .62 * (1 - _part(t, .5, .4));
    const rays = 16;
    p.addPath(
        _around(Offset(at.dx * s.width, at.dy * s.height), rays * 2,
            (q) => (q * rays * 2).round().isEven ? r : r * (1 - spike),
            turn: i * .3),
        Offset.zero);
  }
  return p;
}
