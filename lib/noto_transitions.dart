import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'noto_art.dart';
import 'noto_skins.dart';
import 'noto_tiles.dart';

part 'noto_transitions_extra.dart';
part 'noto_transitions_world.dart';

/// Transições de tela dos temas (4.13): cada skin abre as telas do seu
/// jeito (onda no Oceano, pixels na Pixelada, virar a página no Caderno).
/// A tela nova aparece dentro de uma forma que cresce até cobrir tudo; ao
/// voltar, a forma encolhe. É só recorte e contorno, sem filtro pesado.

/// Forma que já apareceu no momento [t] (0 = nada, 1 = tela inteira).
typedef RevealShape = Path Function(Size s, double t);

class NotoReveal {
  const NotoReveal(
    this.shape, {
    this.edge = 3,
    this.front,
    this.milliseconds = 480,
  });

  final RevealShape shape;

  /// Espessura do contorno na cor de destaque (0 = sem contorno).
  final double edge;

  /// Desenho por cima das duas telas (as folhas do Outono, por exemplo).
  final void Function(Canvas canvas, Size s, double t)? front;

  /// Duração da ida; a volta leva dois terços disso.
  final int milliseconds;
}

/// Transição da skin. Sem forma própria (Neutra), a tela só esmaece.
NotoReveal? revealFor(NotoSkin skin) => notoReveals[skin.name];

const notoReveals = <String, NotoReveal>{
  'Padrão': NotoReveal(_iris),
  'Pixelada': NotoReveal(_pixels, edge: 0),
  'Game Boy': NotoReveal(_scanlines, edge: 0),
  'Terminal': NotoReveal(_crt),
  'Neon': NotoReveal(_tubes, edge: 2.5),
  'Brutalista': NotoReveal(_slabs, edge: 6),
  'Caderno': NotoReveal(_pageTurn, edge: 2),
  'Bolha': NotoReveal(_bubbles, edge: 2),
  'Oceano': NotoReveal(_tide, edge: 5),
  'Pôr do Sol': NotoReveal(_sunrise, edge: 5),
  'Floresta': NotoReveal(_pines),
  'Espaço': NotoReveal(_warp, edge: 2),
  'Noite Estrelada': NotoReveal(_star),
  'Meia-noite': NotoReveal(_moon),
  'Chiclete': NotoReveal(_gum, edge: 6),
  'Código': NotoReveal(_typedLines, edge: 0),
  'Lavanda': NotoReveal(_sprigs, edge: 2),
  'Café': NotoReveal(_pour, edge: 4),
  'Menta': NotoReveal(_leaf),
  'Cidade': NotoReveal(_skyline, edge: 2),
  'Gelo': NotoReveal(_crystal, edge: 2.5),
  'Grafite': NotoReveal(_hatch, edge: 1.5),
  'Limão': NotoReveal(_slices),
  'Vulcão': NotoReveal(_eruption, edge: 5),
  'Aurora Boreal': NotoReveal(_curtain, edge: 4),
  'Deserto': NotoReveal(_dune, edge: 4),
  'Sakura': NotoReveal(_blossom),
  'Chuva': NotoReveal(_drops, edge: 2),
  'Inverno': NotoReveal(_snowPile, edge: 4),
  'Outono': NotoReveal(_leafCover,
      edge: 0, front: _paintLeaves, milliseconds: 820),
  'Praia': NotoReveal(_shore, edge: 6),
  'Pântano': NotoReveal(_lilyPads, edge: 0),
  'Balões': NotoReveal(_balloon),
  'Natal': NotoReveal(_gift, edge: 5),
  'Festa Junina': NotoReveal(_pennants, edge: 0),
  'Jardim': NotoReveal(_butterfly),
  'Cogumelos': NotoReveal(_sprouts, edge: 0),
  'Savana': NotoReveal(_patches, edge: 0),
  'Vinil': NotoReveal(_grooves, edge: 1.5),
  'Mapa do Tesouro':
      NotoReveal(_scroll, edge: 0, front: _paintRollers, milliseconds: 560),
  'Origami': NotoReveal(_unfold, edge: 0),
  'Jurássico': NotoReveal(_claws, edge: 0),
  'Relojoaria':
      NotoReveal(_clockHand, edge: 0, front: _paintHand, milliseconds: 620),
  'Biblioteca': NotoReveal(_shelves, edge: 0),
  'Trem':
      NotoReveal(_trains, edge: 0, front: _paintTrains, milliseconds: 760),
  'Zen': NotoReveal(_enso, edge: 0, milliseconds: 620),
  'Gatinhos': NotoReveal(_pawSteps, edge: 0, milliseconds: 680),
  'Sorveteria': NotoReveal(_syrup, milliseconds: 560),
  'Laboratório': NotoReveal(_puff, edge: 0, milliseconds: 560),
  'Arco-íris':
      NotoReveal(_underBow, edge: 0, front: _paintBow, milliseconds: 680),
  'Cinema': NotoReveal(_betweenCurtains,
      edge: 0, front: _paintCurtains, milliseconds: 760),
  'Fazenda': NotoReveal(_windmill, milliseconds: 560),
  'Abissal':
      NotoReveal(_porthole, edge: 0, front: _paintPorthole, milliseconds: 620),
  'Acampamento':
      NotoReveal(_tentZip, edge: 0, front: _paintZip, milliseconds: 680),
  'Estádio':
      NotoReveal(_behindBall, edge: 0, front: _paintBall, milliseconds: 760),
  'Padaria':
      NotoReveal(_dough, edge: 0, front: _paintRollingPin, milliseconds: 680),
  'Brinquedos': NotoReveal(_dropBlocks, edge: 0, milliseconds: 620),
  'Piquenique': NotoReveal(_gingham, edge: 0, milliseconds: 580),
  'Amazônia': NotoReveal(_jungle, edge: 0, milliseconds: 580),
  'Girassol': NotoReveal(_petals, edge: 0, milliseconds: 560),
  'Tempestade': NotoReveal(_boltSplit, milliseconds: 520),
  'Nas Nuvens': NotoReveal(_contrail,
      edge: 0, front: _paintAirplane, milliseconds: 700),
  'Farol': NotoReveal(_beamSweep,
      edge: 0, front: _paintBeam, milliseconds: 620),
  'Faroeste':
      NotoReveal(_lassoLoop, edge: 0, front: _paintLasso, milliseconds: 600),
  'Área de Trabalho': NotoReveal(_windows,
      edge: 0, front: _paintWindows, milliseconds: 560),
  'Fita Cassete': NotoReveal(_reels, edge: 0, milliseconds: 580),
  'Papel Kraft': NotoReveal(_tear, edge: 0, front: _paintTear, milliseconds: 580),
  'Quadro-negro': NotoReveal(_erase,
      edge: 0, front: _paintEraser, milliseconds: 700),
  'Carnaval': NotoReveal(_confetti, edge: 0, milliseconds: 580),
  'Aniversário': NotoReveal(_cakeSlices, edge: 0, milliseconds: 600),
  'Chá da Tarde': NotoReveal(_doily, edge: 0, front: _paintDoily, milliseconds: 560),
  'Tricô': NotoReveal(_knit, edge: 0, front: _paintNeedles, milliseconds: 760),
  'Algodão-doce': NotoReveal(_floss, edge: 0, milliseconds: 580),
  'Cachoeira': NotoReveal(_falls, edge: 0, front: _paintSpray, milliseconds: 620),
  'Bambuzal': NotoReveal(_canes, edge: 0, milliseconds: 620),
  'Recife': NotoReveal(_shoal, edge: 0, front: _paintShoal, milliseconds: 700),
  'Eclipse': NotoReveal(_eclipseDisc, edge: 0, front: _paintCorona, milliseconds: 700),
  'Meteoros': NotoReveal(_streaks, edge: 2, milliseconds: 560),
  'Neblina': NotoReveal(_mist, edge: 0, milliseconds: 640),
  'Museu': NotoReveal(_frameIn, edge: 0, front: _paintFrame, milliseconds: 600),
  'Feira Livre': NotoReveal(_awning, edge: 0, front: _paintAwning, milliseconds: 640),
  'Castelo': NotoReveal(_gate, edge: 0, front: _paintGate, milliseconds: 680),
  'Fliperama': NotoReveal(_token, edge: 6, milliseconds: 640),
  'TV de Tubo': NotoReveal(_tubeIn, edge: 0, front: _paintTube, milliseconds: 600),
  'Circuito': NotoReveal(_powerUp, edge: 0, milliseconds: 580),
  'Mármore': NotoReveal(_veinSplit, edge: 0, front: _paintVein, milliseconds: 620),
  'Cortiça': NotoReveal(_pinned, edge: 0, front: _paintPins, milliseconds: 680),
  'Jeans': NotoReveal(_pocketUp, edge: 0, front: _paintSeam, milliseconds: 580),
  'Lanternas': NotoReveal(_lanternRise,
      edge: 0, front: _paintLanterns, milliseconds: 700),
  'Páscoa': NotoReveal(_eggGrow, edge: 6, milliseconds: 560),
  'Ano Novo': NotoReveal(_fireworks, edge: 0, milliseconds: 680),
  'Pelúcia': NotoReveal(_inPlush, edge: 3, milliseconds: 600),
  'Soninho': NotoReveal(_inSleepy, edge: 0, milliseconds: 600),
  'Sushi': NotoReveal(_inSushi, edge: 0, milliseconds: 600),
  'Pizzaria': NotoReveal(_inPizzeria, edge: 0, milliseconds: 640),
  'Melancia': NotoReveal(_inWatermelon, edge: 0, milliseconds: 600),
  'Chocolate': NotoReveal(_inChocolate, edge: 0, milliseconds: 600),
  'Hamburgueria': NotoReveal(_inBurger, edge: 0, milliseconds: 640),
  'Churrasco': NotoReveal(_inBarbecue, edge: 0, milliseconds: 600),
  'Caverna': NotoReveal(_inCave, edge: 0, milliseconds: 600),
  'Horta': NotoReveal(_inVeggies, edge: 0, milliseconds: 600),
  'Colmeia': NotoReveal(_inHive, edge: 0, milliseconds: 600),
  'Tulipas': NotoReveal(_inTulips, edge: 3, milliseconds: 600),
  'Submarino': NotoReveal(_inSubmarine, edge: 0, milliseconds: 600),
  'Navio Pirata': NotoReveal(_inPirate, edge: 0, front: _onPirate, milliseconds: 600),
  'Atlântida': NotoReveal(_inAtlantis, edge: 0, milliseconds: 600),
  'Iceberg': NotoReveal(_inIceberg, edge: 3, milliseconds: 600),
  'Surfe': NotoReveal(_inSurf, edge: 0, front: _onSurf, milliseconds: 680),
  'Furacão': NotoReveal(_inHurricane, edge: 0, milliseconds: 600),
  'Amanhecer': NotoReveal(_inDawn, edge: 0, milliseconds: 600),
  'Pipas': NotoReveal(_inKites, edge: 0, front: _onKites, milliseconds: 600),
  'Marte': NotoReveal(_inMars, edge: 0, milliseconds: 600),
  'Saturno': NotoReveal(_inSaturn, edge: 3, milliseconds: 600),
  'Buraco Negro': NotoReveal(_inBlackHole, edge: 0, front: _onBlackHole, milliseconds: 640),
  'Constelações': NotoReveal(_inConstellations, edge: 0, milliseconds: 600),
  'Microscópio': NotoReveal(_inMicroscope, edge: 0, milliseconds: 600),
  'Egito': NotoReveal(_inEgypt, edge: 0, milliseconds: 600),
  'Veneza': NotoReveal(_inVenice, edge: 0, milliseconds: 600),
  'Grécia': NotoReveal(_inGreece, edge: 0, milliseconds: 600),
  'Rio de Janeiro': NotoReveal(_inRio, edge: 0, milliseconds: 600),
  'Sertão': NotoReveal(_inSertao, edge: 0, milliseconds: 600),
  'Marrocos': NotoReveal(_inMorocco, edge: 3, milliseconds: 600),
  'Tóquio': NotoReveal(_inTokyo, edge: 0, front: _onTokyo, milliseconds: 600),
  'Metrô': NotoReveal(_inSubway, edge: 0, milliseconds: 600),
  'Aeroporto': NotoReveal(_inAirport, edge: 0, milliseconds: 600),
  'Lavanderia': NotoReveal(_inLaundry, edge: 3, milliseconds: 600),
  'Fadas': NotoReveal(_inFairies, edge: 0, milliseconds: 640),
  'Magia': NotoReveal(_inMagic, edge: 3, milliseconds: 600),
  'Sereia': NotoReveal(_inMermaid, edge: 0, milliseconds: 600),
  'Ilhas Flutuantes': NotoReveal(_inSkyIslands, edge: 0, milliseconds: 600),
  'Labirinto': NotoReveal(_inLabyrinth, edge: 0, milliseconds: 700),
  'Xadrez': NotoReveal(_inChess, edge: 0, milliseconds: 600),
  'Baralho': NotoReveal(_inCards, edge: 0, milliseconds: 640),
  'Basquete': NotoReveal(_inBasketball, edge: 0, milliseconds: 600),
  'Skate': NotoReveal(_inSkate, edge: 0, milliseconds: 600),
  'Corrida': NotoReveal(_inRacing, edge: 0, milliseconds: 600),
  'Aquarela': NotoReveal(_inWatercolor, edge: 0, milliseconds: 600),
  'Piano': NotoReveal(_inPiano, edge: 0, milliseconds: 640),
  'Rock': NotoReveal(_inRock, edge: 3, milliseconds: 600),
  'Vitral': NotoReveal(_inStainedGlass, edge: 0, milliseconds: 600),
  'Olaria': NotoReveal(_inPottery, edge: 3, milliseconds: 600),
  'Circo': NotoReveal(_inCircus, edge: 0, milliseconds: 600),
  'Synthwave': NotoReveal(_inRetrowave, edge: 0, milliseconds: 600),
  'Polaroid': NotoReveal(_inPolaroid, edge: 0, front: _onPolaroid, milliseconds: 760),
  'Máquina de Escrever': NotoReveal(_inTypewriter, edge: 0, milliseconds: 600),
  'Planta Técnica': NotoReveal(_inBlueprint, edge: 0, front: _onBlueprint, milliseconds: 680),
  'Madeira': NotoReveal(_inWood, edge: 0, milliseconds: 600),
  'Azulejo': NotoReveal(_inTiles, edge: 0, milliseconds: 600),
  'Breu': NotoReveal(_inPitch, edge: 3, milliseconds: 600),
};

const _tau = math.pi * 2;

/// Sorteio fixo do item [i], entre 0 e 1.
double _rnd(int i, [int salt = 0]) {
  final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Progresso de um item que começa em [from] e leva [span] do tempo.
double _part(double t, double from, double span) =>
    ((t - from) / span).clamp(0.0, 1.0);

double _diag(Size s) => math.sqrt(s.width * s.width + s.height * s.height);

/// Polígono em volta de [c]: [radius] recebe o ângulo, de 0 a 1.
Path _around(Offset c, int points, double Function(double k) radius,
    {double turn = 0}) {
  final p = Path();
  for (var i = 0; i < points; i++) {
    final k = i / points;
    final v = turn + k * _tau - math.pi / 2;
    final r = radius(k);
    final x = c.dx + math.cos(v) * r, y = c.dy + math.sin(v) * r;
    i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
  }
  return p..close();
}

/// Tudo abaixo da linha [y], que recebe a posição de 0 a 1 na largura.
Path _below(Size s, double Function(double k) y, {int steps = 40}) {
  final p = Path()
    ..moveTo(-20, s.height + 60)
    ..lineTo(-20, y(0));
  for (var i = 0; i <= steps; i++) {
    p.lineTo(s.width * i / steps, y(i / steps));
  }
  return p
    ..lineTo(s.width + 20, y(1))
    ..lineTo(s.width + 20, s.height + 60)
    ..close();
}

/// Tudo à esquerda da linha [x], que recebe a posição de 0 a 1 na altura.
Path _leftOf(Size s, double Function(double k) x, {int steps = 50}) {
  final p = Path()
    ..moveTo(-60, -20)
    ..lineTo(x(0), -20);
  for (var i = 0; i <= steps; i++) {
    p.lineTo(x(i / steps), s.height * i / steps);
  }
  return p
    ..lineTo(x(1), s.height + 20)
    ..lineTo(-60, s.height + 20)
    ..close();
}

/// Padrão: círculo que nasce no botão +.
Path _iris(Size s, double t) => Path()
  ..addOval(Rect.fromCircle(
    center: Offset(s.width / 2, s.height * (.94 - .3 * t)),
    radius: _diag(s) * t,
  ));

/// Pixelada: quadradinhos aparecendo fora de ordem.
Path _pixels(Size s, double t) {
  final p = Path();
  const cols = 9;
  final cell = s.width / cols;
  final rows = (s.height / cell).ceil();
  for (var i = 0; i < cols * rows; i++) {
    final k = _part(t, _rnd(i) * .72, .24);
    if (k <= 0) continue;
    // Cresce em três passos, sem suavizar: é pixel.
    final side = cell * (k * 3).ceil() / 3 + .6;
    p.addRect(Rect.fromCenter(
      center: Offset((i % cols + .5) * cell, (i ~/ cols + .5) * cell),
      width: side,
      height: side,
    ));
  }
  return p;
}

/// Game Boy: linhas da tela entrando, uma de cada lado.
Path _scanlines(Size s, double t) {
  final p = Path();
  const rows = 26;
  final h = s.height / rows;
  for (var i = 0; i < rows; i++) {
    // Oito passos, como a tela antiga.
    final k = (_part(t, i / rows * .45, .5) * 8).ceil() / 8;
    final w = s.width * k;
    p.addRect(Rect.fromLTWH(i.isEven ? 0 : s.width - w, i * h, w, h + .6));
  }
  return p;
}

/// Terminal: monitor de tubo ligando.
Path _crt(Size s, double t) {
  final w = s.width * Curves.easeOut.transform(_part(t, 0, .4));
  final h = 5 + (s.height - 5) * _part(t, .38, .6);
  return Path()
    ..addRect(Rect.fromCenter(
        center: s.center(Offset.zero), width: w, height: t == 0 ? 0 : h));
}

/// Neon: tubos que acendem do meio para os lados.
Path _tubes(Size s, double t) {
  final p = Path();
  const n = 7;
  final w = s.width / n;
  for (var i = 0; i < n; i++) {
    final k = _part(t, (i - n ~/ 2).abs() * .12, .62);
    final side = (w + 14) * k;
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset((i + .5) * w, s.height / 2),
        width: side,
        height: (s.height + 60) * (.25 + .75 * k) * (k > 0 ? 1 : 0),
      ),
      Radius.circular(12 * (1 - k)),
    ));
  }
  return p;
}

/// Brutalista: quatro blocos que batem, um de cada lado.
Path _slabs(Size s, double t) {
  final p = Path();
  final h = s.height / 4;
  for (var i = 0; i < 4; i++) {
    final k = Curves.easeInExpo.transform(_part(t, i * .18, .36));
    final w = s.width * k;
    p.addRect(Rect.fromLTWH(i.isEven ? 0 : s.width - w, i * h, w, h + .6));
  }
  return p;
}

/// Caderno: a folha vira a partir do canto de baixo.
Path _pageTurn(Size s, double t) {
  final reach = (s.width + s.height) * 1.12 * t;
  // Curva da folha dobrando no meio da diagonal.
  final bend = math.sin(t * math.pi) * s.width * .22;
  final a = Offset(s.width, s.height - reach);
  final b = Offset(s.width - reach, s.height);
  final mid = Offset((a.dx + b.dx) / 2 + bend, (a.dy + b.dy) / 2 + bend);
  return Path()
    ..moveTo(s.width, s.height)
    ..lineTo(a.dx, a.dy)
    ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy)
    ..close();
}

/// Bolha: bolhas crescendo até se juntarem.
Path _bubbles(Size s, double t) {
  final p = Path();
  for (var i = 0; i < 15; i++) {
    final k = _part(t, _rnd(i, 3) * .35, .65);
    if (k <= 0) continue;
    p.addOval(Rect.fromCircle(
      center: Offset(
        s.width * ((i % 3) + .2 + .6 * _rnd(i, 1)) / 3,
        s.height * ((i ~/ 3) + .2 + .6 * _rnd(i, 2)) / 5,
      ),
      radius: s.longestSide * .34 * k,
    ));
  }
  return p;
}

/// Oceano: a maré sobe com a onda na frente.
Path _tide(Size s, double t) => _below(
      s,
      (k) =>
          s.height * 1.08 -
          s.height * 1.2 * t +
          math.sin(k * _tau * 1.5 + t * 9) * 22 +
          math.sin(k * _tau * 3 - t * 6) * 8,
    );

/// Pôr do Sol: o sol nasce atrás do horizonte.
Path _sunrise(Size s, double t) => Path()
  ..addOval(Rect.fromCircle(
    center: Offset(s.width / 2, s.height * (1.12 - .62 * t)),
    radius: s.width * .18 * (t * 4).clamp(0.0, 1.0) +
        _diag(s) * .56 * t * t,
  ));

/// Floresta: pinheiros crescendo de baixo para cima.
Path _pines(Size s, double t) => _below(
      s,
      (k) {
        final saw = (k * 7) % 1;
        final peak = 1 - (saw - .5).abs() * 2;
        final tall = 70 + 60 * _rnd((k * 7).floor(), 4);
        return s.height * 1.02 + 60 - (s.height * 1.2 + 60) * t - peak * tall * (t * 5).clamp(0, 1);
      },
      steps: 70,
    );

/// Espaço: salto na velocidade da luz.
Path _warp(Size s, double t) => _around(
      s.center(Offset.zero),
      48,
      (k) {
        final ray = (k * 48).round().isEven ? 1.0 : .45;
        final far = .6 + .8 * _rnd((k * 48).round(), 5);
        return _diag(s) * (1.35 * t * t + ray * far * .55 * t * (1 - t) * 2);
      },
    );

/// Noite Estrelada: uma estrela de quatro pontas gira e toma a tela.
Path _star(Size s, double t) => _around(
      s.center(Offset.zero),
      8,
      (k) => _diag(s) * t * ((k * 8).round().isEven ? 1.9 : .3 + .7 * t),
      turn: (1 - t) * 1.2,
    );

/// Meia-noite: a lua cresce de minguante a cheia.
Path _moon(Size s, double t) {
  final c = Offset(s.width * (.7 - .2 * t), s.height * (.3 + .2 * t));
  final r = _diag(s) * .72 * t;
  final full = Path()..addOval(Rect.fromCircle(center: c, radius: r));
  if (t > .92 || t == 0) return full;
  final bite = Path()
    ..addOval(Rect.fromCircle(
      center: c.translate(-r * (.45 + 1.7 * t), -r * .15),
      radius: r * .95,
    ));
  return Path.combine(PathOperation.difference, full, bite);
}

/// Chiclete: a bola incha molenga.
Path _gum(Size s, double t) => _around(
      Offset(s.width / 2, s.height * .55),
      60,
      (k) =>
          _diag(s) * .68 * t *
          (1 + .13 * (1 - t) * math.sin(k * _tau * 5 + t * 10)),
    );

/// Código: linhas sendo digitadas, com recuo.
Path _typedLines(Size s, double t) {
  final p = Path();
  const rows = 20;
  final h = s.height / rows;
  for (var i = 0; i < rows; i++) {
    final k = _part(t, i / rows * .6, .38);
    if (k <= 0) continue;
    // O recuo some no fim, para a linha fechar inteira.
    final indent = s.width * const [0, .08, .16, .08][i % 4] * (1 - k);
    p.addRect(Rect.fromLTWH(indent, i * h, (s.width - indent) * k, h + .6));
  }
  return p;
}

/// Lavanda: o campo floresce, florzinha por florzinha.
Path _sprigs(Size s, double t) {
  final p = Path();
  const cols = 5, rows = 9;
  final w = s.width / cols, h = s.height / rows;
  for (var i = 0; i < cols * rows; i++) {
    final row = i ~/ cols;
    final k = _part(t, (rows - row) / rows * .5 + _rnd(i, 6) * .1, .38);
    if (k <= 0) continue;
    p.addOval(Rect.fromCenter(
      center: Offset((i % cols + .5) * w, (row + .5) * h),
      width: w * 1.6 * k,
      height: h * 1.75 * k,
    ));
  }
  return p;
}

/// Café: o fio cai e a xícara enche.
Path _pour(Size s, double t) {
  final fall = _part(t, 0, .3);
  final level = _part(t, .24, .76);
  final p = _below(
    s,
    (k) =>
        s.height * 1.04 -
        s.height * 1.14 * level +
        math.sin(k * _tau * 2 + t * 14) * 9 * (1 - level),
  );
  final w = s.width * (.09 + .05 * math.sin(t * 20).abs());
  p.addRect(Rect.fromLTWH(
      s.width / 2 - w / 2, -4, w, (s.height + 8) * fall));
  return p;
}

/// Menta: uma folha se abre.
Path _leaf(Size s, double t) {
  final l = _diag(s) * 1.75 * t;
  final w = l * (.42 + .4 * t);
  final m = Matrix4.identity()
    ..translateByDouble(s.width / 2, s.height / 2, 0, 1)
    ..rotateZ(-.9 + .5 * t);
  return (Path()
        ..moveTo(-l / 2, 0)
        ..quadraticBezierTo(0, -w, l / 2, 0)
        ..quadraticBezierTo(0, w, -l / 2, 0)
        ..close())
      .transform(m.storage);
}

/// Cidade: os prédios sobem até tampar o céu.
Path _skyline(Size s, double t) {
  final p = Path();
  const n = 8;
  final w = s.width / n;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeOutCubic.transform(_part(t, _rnd(i, 7) * .38, .6));
    final h = s.height * 1.01 * k;
    p.addRect(Rect.fromLTWH(i * w, s.height - h, w + .6, h));
  }
  return p;
}

/// Gelo: um cristal de seis pontas congela a tela.
Path _crystal(Size s, double t) {
  final p = Path();
  final c = s.center(Offset.zero);
  p.addPath(_around(c, 6, (_) => _diag(s) * .66 * t), Offset.zero);
  for (var i = 0; i < 6; i++) {
    final v = i * _tau / 6 + .52;
    final far = _diag(s) * .5 * (t * 1.5).clamp(0.0, 1.0);
    p.addPath(
      _around(
        c + Offset(math.cos(v), math.sin(v)) * far,
        6,
        (_) => s.width * .5 * t,
        turn: .3 * i,
      ),
      Offset.zero,
    );
  }
  return p;
}

/// Grafite: hachura de lápis engrossando.
Path _hatch(Size s, double t) {
  final p = Path();
  const n = 13;
  final span = s.width + s.height;
  final gap = span / n;
  for (var i = 0; i < n; i++) {
    final draw = _part(t, i / n * .35, .4);
    final thick = gap * 1.02 * (.12 + .88 * _part(t, .35 + i / n * .2, .42));
    if (draw <= 0) continue;
    final x = i * gap + (gap - thick) / 2;
    final h = s.height * draw;
    // Faixa inclinada: desce indo para a esquerda.
    p.addPolygon([
      Offset(x, 0),
      Offset(x + thick, 0),
      Offset(x + thick - h, h),
      Offset(x - h, h),
    ], true);
  }
  return p;
}

/// Limão: os gomos se abrem.
Path _slices(Size s, double t) {
  final p = Path();
  final c = s.center(Offset.zero);
  final r = _diag(s) * .8;
  for (var i = 0; i < 8; i++) {
    final from = i * _tau / 8 + t * .4;
    final sweep = _tau / 8 * math.min(1.004, t * 1.04);
    p
      ..moveTo(c.dx, c.dy)
      ..arcTo(Rect.fromCircle(center: c, radius: r * (t * 2.2).clamp(0, 1)),
          from, math.max(sweep, .001), false)
      ..close();
  }
  return p;
}

/// Vulcão: a lava jorra do meio e escorre para os lados.
Path _eruption(Size s, double t) => _below(
      s,
      (k) {
        final side = (k - .5).abs() * 2;
        final jet = math.exp(-side * side * (9 - 8 * t));
        final rough = math.sin(k * 34) * 12 + math.sin(k * 61 + 2) * 7;
        return s.height * 1.03 -
            s.height * (1.1 * t * t + jet * 1.1 * t * (1 - t) * 1.9) +
            rough * (1 - t);
      },
      steps: 60,
    );

/// Aurora Boreal: a cortina de luz desce ondulando.
Path _curtain(Size s, double t) {
  final p = Path()..moveTo(-20, -60);
  for (var i = -2; i <= 42; i++) {
    final k = i / 40;
    p.lineTo(
      s.width * k,
      -s.height * .16 +
          s.height * 1.34 * t +
          math.sin(k * _tau * 1.2 + t * 5) * s.height * .1 * (1 - t) +
          math.sin(k * _tau * 2.7 - t * 4) * s.height * .04,
    );
  }
  return p
    ..lineTo(s.width + 20, -60)
    ..close();
}

/// Deserto: a duna avança com o vento.
Path _dune(Size s, double t) => _leftOf(
      s,
      (k) =>
          -s.width * .55 +
          s.width * 1.62 * t +
          s.width * .5 * k * (1 - t * .5) +
          math.sin(k * _tau * .9 + .6) * s.width * .1 * (1 - t),
    );

/// Sakura: a flor de cinco pétalas abre girando.
Path _blossom(Size s, double t) => _around(
      s.center(Offset.zero),
      100,
      (k) {
        final petal = math.cos((k * 5 % 1 - .5) * math.pi).abs();
        final notch = (k * 5 % 1 - .5).abs() < .06 ? .9 : 1.0;
        return _diag(s) * t * (.25 + .5 * t + .55 * math.sqrt(petal) * notch);
      },
      turn: (1 - t) * .9,
    );

/// Chuva: pingos escorrem em colunas.
Path _drops(Size s, double t) {
  final p = Path();
  const n = 12;
  final w = s.width / n;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeIn.transform(_part(t, _rnd(i, 8) * .4, .58));
    if (k <= 0) continue;
    final h = (s.height + w * 2) * k;
    p.addRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(i * w, -w, w + .8, h),
      bottomLeft: Radius.circular(w / 2),
      bottomRight: Radius.circular(w / 2),
    ));
  }
  return p;
}

/// Inverno: a neve acumula em montinhos.
Path _snowPile(Size s, double t) => _below(
      s,
      (k) {
        final bump = math.sin((k * 5 % 1) * math.pi);
        final tall = 26 + 26 * _rnd((k * 5).floor(), 9);
        return s.height * 1.02 -
            s.height * 1.08 * t -
            bump * tall * (t * 4).clamp(0, 1);
      },
      steps: 60,
    );

/// Outono: as folhas chegam no vento, lotam a tela e vão embora.
Path _leafCover(Size s, double t) {
  // A tela troca escondida atrás das folhas, quando elas cobrem tudo.
  if (t >= .54) return Path()..addRect(Offset.zero & s);
  if (t <= .3) return Path();
  final p = Path();
  final grow = _part(t, .3, .24);
  for (final leaf in _leaves(s, t)) {
    if (leaf.inside) p.addPath(_leafPath(leaf, .3 + .6 * grow), Offset.zero);
  }
  return p;
}

typedef _Leaf = ({Offset at, double turn, double size, int i, bool inside});

const _leafCols = 5, _leafRows = 9;

/// Onde está cada folha no momento [t]. Entram de um lado, pousam em
/// cima umas das outras e saem voando pelo outro.
Iterable<_Leaf> _leaves(Size s, double t) sync* {
  final w = s.width / _leafCols, h = s.height / _leafRows;
  for (var i = 0; i < _leafCols * _leafRows; i++) {
    // Fora de ordem, para a pilha não formar fileiras.
    final slot = (i * 17) % (_leafCols * _leafRows);
    final col = slot % _leafCols, row = slot ~/ _leafCols;
    final order = (col / _leafCols + (1 - row / _leafRows)) / 2;
    final into = Curves.easeOutCubic
        .transform(_part(t, order * .16 + _rnd(i, 10) * .06, .28));
    final away = Curves.easeInCubic
        .transform(_part(t, .54 + order * .1 + _rnd(i, 11) * .06, .28));
    final drift = -(1 - into) + away;
    yield (
      at: Offset(
        (col + .5 + (_rnd(i, 12) - .5) * .4) * w + drift * s.width * 1.5,
        (row + .5 + (_rnd(i, 13) - .5) * .4) * h -
            drift.abs() * s.height * (.12 + .3 * _rnd(i, 14)) +
            math.sin(drift * 5 + i) * 26 * drift.abs(),
      ),
      turn: _rnd(i, 15) * _tau + drift * (2 + 3 * _rnd(i, 16)),
      size: math.max(w * 1.55, h * 1.3) * (.95 + .3 * _rnd(i, 17)),
      i: i,
      inside: into > .97 && away == 0,
    );
  }
}

/// Folha de cinco pontas com cabinho.
Path _leafPath(_Leaf leaf, [double scale = 1]) {
  const outline = [
    (0.0, -1.0), (.17, -.62), (.42, -.70), (.40, -.36), (.92, -.38), //
    (.70, -.06), (.86, .16), (.44, .26), (.50, .54), (.10, .44), (.05, .95),
  ];
  final cos = math.cos(leaf.turn), sin = math.sin(leaf.turn);
  Offset at(double x, double y) =>
      leaf.at +
      Offset(x * cos - y * sin, x * sin + y * cos) * leaf.size * scale;
  final p = Path()..moveTo(at(0, -1).dx, at(0, -1).dy);
  for (final (x, y) in outline.skip(1)) {
    p.lineTo(at(x, y).dx, at(x, y).dy);
  }
  for (final (x, y) in outline.reversed.take(outline.length - 1)) {
    p.lineTo(at(-x, y).dx, at(-x, y).dy);
  }
  return p..close();
}

void _paintLeaves(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const colors = [
    Color(0xFFD9480F), Color(0xFFF08C00), Color(0xFFB5341A), //
    Color(0xFFE8A33D), Color(0xFF9C4A1A), Color(0xFFF2B84B),
  ];
  for (final leaf in _leaves(s, t)) {
    final reach = leaf.size * 1.1;
    if (leaf.at.dx < -reach || leaf.at.dx > s.width + reach) continue;
    final color = colors[leaf.i % colors.length];
    final path = _leafPath(leaf);
    canvas.drawPath(path, Paint()..color = color);
    // Contorno e nervuras num tom mais escuro da própria folha.
    final dark = Paint()
      ..color = Color.lerp(color, const Color(0xFF3B1505), .42)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, dark);
    final cos = math.cos(leaf.turn), sin = math.sin(leaf.turn);
    Offset at(double x, double y) =>
        leaf.at + Offset(x * cos - y * sin, x * sin + y * cos) * leaf.size;
    canvas.drawLine(at(0, .9), at(0, -.72), dark);
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(at(0, .22), at(side * .62, -.2), dark);
      canvas.drawLine(at(0, -.1), at(side * .3, -.48), dark);
    }
  }
}

/// Cogumelos: brotam do chão e os chapéus se juntam.
Path _sprouts(Size s, double t) {
  final p = Path();
  void join(Path piece) => p.addPath(piece, Offset.zero);
  const n = 9;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeOut.transform(_part(t, _rnd(i, 18) * .3, .68));
    if (k <= 0) continue;
    final x = s.width * ((i * 4 % n) + .5) / n;
    // Os de trás sobem mais alto, para fechar o topo da tela.
    final top = s.height * (1.04 - k * (.5 + .16 * (i % 4)) * 1.12);
    final r = s.width * (.1 + .4 * k * k) + s.height * .12 * k * k;
    join(Path()
      ..addRect(Rect.fromLTRB(x - r * .4, top, x + r * .4, s.height + 20)));
    join(Path()
      ..moveTo(x - r, top + r * .35)
      ..cubicTo(x - r, top - r, x + r, top - r, x + r, top + r * .35)
      ..close());
  }
  // O chão sobe por último e tapa o que sobrou entre os pés.
  final ground = _part(t, .5, .46);
  if (ground > 0) {
    join(Path()
      ..addRect(Rect.fromLTWH(-10, s.height * (1.02 - 1.06 * ground),
          s.width + 20, s.height * 1.1)));
  }
  return p;
}

/// Savana: as manchas da girafa se espalham.
Path _patches(Size s, double t) {
  final p = Path();
  const cols = 5;
  final w = s.width / cols, h = w * .9;
  final rows = (s.height / h).ceil() + 1;
  final reach = _diag(s) / 2;
  for (var row = 0; row <= rows; row++) {
    for (var col = -1; col <= cols; col++) {
      final i = row * 11 + col + 1;
      final c = Offset((col + (row.isEven ? .5 : 1)) * w, row * h);
      final far = (c - s.center(Offset.zero)).distance / reach;
      final k = _part(t, far * .42 + _rnd(i, 19) * .1, .44);
      if (k <= 0) continue;
      // Pontas tortas que se acertam quando as manchas encostam.
      p.addPath(
        _around(
          c + Offset(_rnd(i, 21) - .5, _rnd(i, 22) - .5) * w * .55 * (1 - k),
          6,
          (v) =>
              w * .74 * (.35 + .65 * k) * math.min(1, k * 5) *
              (1 - .62 * (1 - k) * _rnd(i * 7 + (v * 6).round(), 20)),
          turn: (_rnd(i, 23) - .5) * 1.6 * (1 - k),
        ),
        Offset.zero,
      );
    }
  }
  return p;
}

/// Vinil: os sulcos do disco se preenchem, de dentro para fora.
Path _grooves(Size s, double t) {
  final p = Path()..fillType = PathFillType.evenOdd;
  final c = s.center(Offset.zero);
  const n = 9;
  final step = _diag(s) * .53 / n;
  for (var i = 0; i < n; i++) {
    final k = _part(t, i / n * .5, .46);
    if (k <= 0) continue;
    final outer = (i + 1) * step;
    p.addOval(Rect.fromCircle(center: c, radius: outer));
    final inner = outer - step * k;
    if (inner > .5) p.addOval(Rect.fromCircle(center: c, radius: inner));
  }
  return p;
}

/// Mapa do Tesouro: o pergaminho se desenrola do meio.
Path _scroll(Size s, double t) => Path()
  ..addRect(Rect.fromCenter(
    center: s.center(Offset.zero),
    width: (s.width + 70) * t,
    height: t == 0 ? 0 : s.height + 10,
  ));

void _paintRollers(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final half = (s.width + 70) * t / 2;
  // O rolo afina conforme o papel sai dele.
  final w = 38 - 18 * t;
  for (final side in [-1.0, 1.0]) {
    final box = Rect.fromCenter(
      center: Offset(s.width / 2 + side * half, s.height / 2),
      width: w,
      height: s.height + 10,
    );
    canvas.drawRect(
      box,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF9C7440), Color(0xFFF3E1B6), //
            Color(0xFFD9BC82), Color(0xFF8A6334),
          ],
          stops: [0, .35, .7, 1],
        ).createShader(box),
    );
    final edge = Paint()
      ..color = const Color(0xFF6B4A24)
      ..strokeWidth = 1.6;
    canvas
      ..drawLine(box.topLeft, box.bottomLeft, edge)
      ..drawLine(box.topRight, box.bottomRight, edge);
  }
}

/// Origami: o papel se desdobra em triângulos.
Path _unfold(Size s, double t) {
  final p = Path();
  const cols = 4;
  final side = s.width / cols;
  final rows = (s.height / side).ceil();
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      final x = col * side, y = row * side;
      final order = (row / rows + col / cols) / 2;
      for (var half = 0; half < 2; half++) {
        final k = Curves.easeOut
            .transform(_part(t, order * .5 + half * .1, .38));
        if (k <= 0) continue;
        final len = side * k + .8;
        // Cada metade abre a partir do canto reto dela.
        p.addPolygon(
          half == 0
              ? [Offset(x, y), Offset(x + len, y), Offset(x, y + len)]
              : [
                  Offset(x + side, y + side),
                  Offset(x + side - len, y + side),
                  Offset(x + side, y + side - len),
                ],
          true,
        );
      }
    }
  }
  return p;
}

/// Jurássico: três garras rasgam a tela.
Path _claws(Size s, double t) {
  final p = Path();
  final c = s.center(Offset.zero);
  // Rasgo inclinado, de cima à direita para baixo à esquerda.
  final along = const Offset(-.42, 1) / math.sqrt(1 + .42 * .42);
  final across = Offset(along.dy, -along.dx);
  final reach = _diag(s) * .62, gap = _diag(s) * .19;
  for (var i = 0; i < 3; i++) {
    final cut = Curves.easeOut.transform(_part(t, i * .07, .32));
    if (cut <= 0) continue;
    final wide = _part(t, .22, .74);
    final half = 7 * cut + gap * 2.4 * wide * wide;
    final o = c + across * ((i - 1) * gap);
    // As pontas só engrossam no fim, para o rasgo continuar afiado.
    final blunt = half * _part(t, .4, .55);
    final a = o - along * reach, b = o + along * (reach * (2 * cut - 1));
    final m = Offset.lerp(a, b, .5)!;
    Offset off(Offset at, double k) => at + across * k;
    p.addPolygon([
      off(a, -blunt), off(m, -half), off(b, -blunt), //
      off(b, blunt), off(m, half), off(a, blunt),
    ], true);
  }
  return p;
}

/// Relojoaria: o ponteiro dá a volta e troca a tela.
Path _clockHand(Size s, double t) {
  if (t <= 0) return Path();
  final turn = _part(t, 0, .96);
  if (turn >= .999) return Path()..addRect(Offset.zero & s);
  final c = s.center(Offset.zero);
  return Path()
    ..moveTo(c.dx, c.dy)
    ..arcTo(Rect.fromCircle(center: c, radius: _diag(s)), -math.pi / 2,
        _tau * turn, false)
    ..close();
}

void _paintHand(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  // O ponteiro encolhe para o eixo no fim da volta.
  final k = math.min(1.0, math.min(t * 8, (1 - t) * 8));
  final brass = Paint()..color = const Color(0xFFE9B95F);
  final dark = Paint()..color = const Color(0xFF6B4A1C);
  canvas
    ..save()
    ..translate(s.width / 2, s.height / 2)
    ..rotate(_tau * _part(t, 0, .96));
  final len = _diag(s) * .55 * k;
  for (final (grow, paint) in [(2.0, dark), (0.0, brass)]) {
    canvas.drawPath(
      Path()
        ..moveTo(-5 - grow, 34 * k)
        ..lineTo(-3 - grow, -len)
        ..lineTo(3 + grow, -len)
        ..lineTo(5 + grow, 34 * k)
        ..close(),
      paint,
    );
  }
  for (var i = 0; i < 10; i++) {
    canvas
      ..save()
      ..rotate(i * _tau / 10)
      ..drawRect(Rect.fromLTWH(-4.5 * k, -31 * k, 9 * k, 14 * k), brass)
      ..restore();
  }
  canvas
    ..drawCircle(Offset.zero, 24 * k, brass)
    ..drawCircle(Offset.zero, 13 * k, dark)
    ..drawCircle(Offset.zero, 6 * k, brass)
    ..restore();
}

/// Biblioteca: os livros enchem as prateleiras, de pé, um a um.
Path _shelves(Size s, double t) {
  final p = Path();
  const rows = 5, books = 8;
  final h = s.height / rows, w = s.width / books;
  for (var row = 0; row < rows; row++) {
    for (var i = 0; i < books; i++) {
      final order = row.isEven ? i : books - 1 - i;
      final k = Curves.easeOutCubic
          .transform(_part(t, order / books * .4 + row * .05, .38));
      if (k <= 0) continue;
      // Lombadas de alturas diferentes, que só se igualam no fim.
      final tall = h * k * (1 - .3 * _rnd(row * 9 + i, 24) * (1 - _part(t, .6, .36)));
      p.addRect(Rect.fromLTWH(
          i * w - .4, (row + 1) * h - tall - .4, w + .8, tall + .8));
    }
  }
  return p;
}

const _trainRows = 3;

/// Até onde a frente do trem da faixa [i] já andou.
double _trainHead(Size s, double t, int i) =>
    Curves.easeInOut.transform(_part(t, i * .09, .8)) * s.width * 2.1;

/// Trem: três trens cruzam a tela e trazem a página nova atrás.
Path _trains(Size s, double t) {
  final p = Path();
  final h = s.height / _trainRows;
  for (var i = 0; i < _trainRows; i++) {
    // A troca acontece escondida atrás dos vagões.
    final edge = (_trainHead(s, t, i) - s.width * .5).clamp(0.0, s.width);
    if (edge <= 0) continue;
    p.addRect(Rect.fromLTWH(
        i.isEven ? 0 : s.width - edge, i * h - .5, edge, h + 1));
  }
  return p;
}

void _paintTrains(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const bodies = [Color(0xFFC22F2A), Color(0xFF2F6F73), Color(0xFFD99A2B)];
  final h = s.height / _trainRows;
  final iron = Paint()..color = const Color(0xFF2A3338);
  final brass = Paint()..color = const Color(0xFFE7B84E);
  final glass = Paint()..color = const Color(0xFFFFF1C4);
  for (var i = 0; i < _trainRows; i++) {
    final head = _trainHead(s, t, i);
    if (head <= 0 || head >= s.width * 2.1) continue;
    canvas
      ..save()
      ..translate(i.isEven ? 0 : s.width, i * h);
    if (i.isOdd) canvas.scale(-1, 1);
    final car = s.width * .52;
    final body = Paint()..color = bodies[i];
    for (var k = 0; k < 2; k++) {
      final x = head - (k + 1) * car;
      final box = Rect.fromLTWH(x, 0, car + 1, h);
      canvas
        ..drawRect(box, body)
        ..drawRect(Rect.fromLTWH(x, 0, car + 1, h * .09), iron)
        ..drawRect(Rect.fromLTWH(x, h * .62, car + 1, h * .035), brass)
        ..drawRect(Rect.fromLTWH(x, h * .8, car + 1, h * .2 + 1), iron)
        ..drawRect(Rect.fromLTWH(x, 0, 3, h), iron);
      for (var n = 0; n < 2; n++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + car * (.12 + n * .42), h * .2, car * .32, h * .32),
            const Radius.circular(8),
          ),
          glass,
        );
        final o = Offset(x + car * (.28 + n * .44), h * .86);
        canvas
          ..drawCircle(o, h * .12, brass)
          ..drawCircle(o, h * .095, iron);
        final spoke = Offset.fromDirection(head / (h * .12)) * h * .085;
        canvas.drawLine(o - spoke, o + spoke, Paint()
          ..color = brass.color
          ..strokeWidth = 3);
      }
    }
    // Frente arredondada com o farol.
    canvas
      ..drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(head - 1, h * .06, h * .16, h * .8),
            topRight: Radius.circular(h * .14), bottomRight: Radius.circular(h * .05)),
        iron,
      )
      ..drawCircle(Offset(head + h * .09, h * .34), h * .05, brass)
      ..restore();
  }
}

/// Zen: uma pincelada fecha o círculo e a tinta se espalha.
Path _enso(Size s, double t) {
  final p = Path();
  if (t <= 0) return p;
  final c = s.center(Offset.zero);
  final sweep = Curves.easeInOut.transform(_part(t, 0, .6));
  final spread = _part(t, .4, .56);
  final r = s.width * .33, ink = s.width * .055;
  final flow = spread * spread;
  const steps = 72;
  final outer = <Offset>[], inner = <Offset>[];
  for (var i = 0; i <= steps; i++) {
    final u = i / steps * sweep;
    final d = Offset.fromDirection(-2.1 + u * _tau);
    // O traço engrossa e afina, como pincel de verdade.
    final brush = ink * (.55 + .45 * math.sin(u * math.pi) + .12 * math.sin(u * 40));
    outer.add(c + d * (r + brush + flow * _diag(s) * .56));
    inner.add(c + d * math.max(0, r - brush - math.min(1, flow * 2.2) * r));
  }
  return p..addPolygon([...outer, ...inner.reversed], true);
}

/// Gatinhos: patinhas carimbam a tela até cobrir tudo.
Path _pawSteps(Size s, double t) {
  final p = Path();
  const cols = 3;
  final w = s.width / cols;
  final rows = (s.height / w).ceil() + 1;
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      final i = row * cols + col;
      // O gato sobe a tela em zigue-zague, um passo depois do outro.
      final step = (rows - 1 - row) * cols + (row.isEven ? col : cols - 1 - col);
      final order = step / (rows * cols);
      final k = _part(t, order * .52, .16);
      if (k <= 0) continue;
      final swell = _part(t, .5, .46);
      final r = w * (.36 * Curves.easeOutBack.transform(k) + .98 * swell * swell);
      final c = Offset((col + .5) * w + (_rnd(i, 25) - .5) * w * .2,
          (row + .35) * w + (_rnd(i, 26) - .5) * w * .2);
      final turn = (_rnd(i, 27) - .5) * .9;
      final cos = math.cos(turn), sin = math.sin(turn);
      void pad(double x, double y, double rx, double ry) => p.addOval(
            Rect.fromCenter(
              center: c + Offset(x * cos - y * sin, x * sin + y * cos) * r,
              width: rx * r * 2,
              height: ry * r * 2,
            ),
          );
      pad(0, .28, .72, .58);
      pad(-.8, -.32, .25, .31);
      pad(-.3, -.76, .26, .34);
      pad(.3, -.76, .26, .34);
      pad(.8, -.32, .25, .31);
    }
  }
  return p;
}

/// Sorveteria: a cobertura escorre de cima até embaixo.
Path _syrup(Size s, double t) {
  const n = 7;
  final w = s.width / n;
  final p = Path()..moveTo(-10, -10);
  double tip(int i) =>
      s.height * 1.12 * _part(t, _rnd(i, 28) * .22, .74) - s.height * .02;
  double gap(int i) =>
      (s.height * 1.3 * _part(t, .26, .72) - s.height * .02).clamp(-10.0, s.height * 1.3);
  p.lineTo(-10, tip(0));
  for (var i = 0; i < n; i++) {
    final x = i * w, low = math.max(tip(i), gap(i));
    // Gota redonda embaixo, com a dobra entre uma e outra.
    p
      ..lineTo(x + w * .04, low - w * .4)
      ..cubicTo(x + w * .04, low + w * .22, x + w * .8, low + w * .22,
          x + w * .8, low - w * .4)
      ..lineTo(x + w * .8, math.min(gap(i), low) - w * .4)
      ..quadraticBezierTo(x + w * .92, math.min(gap(i), low) - w * .75, x + w * 1.04,
          math.min(gap(i), low) - w * .4);
  }
  return p
    ..lineTo(s.width + 10, -10)
    ..close();
}

/// Laboratório: a poção solta uma nuvem que toma a tela.
Path _puff(Size s, double t) {
  final p = Path();
  if (t <= 0) return p;
  final c = Offset(s.width / 2, s.height * .56);
  final reach = _diag(s) * .7;
  for (var ring = 0; ring < 4; ring++) {
    final k = _part(t, ring * .1, .92 - ring * .1);
    if (k <= 0) continue;
    final n = ring == 0 ? 1 : ring * 5;
    for (var i = 0; i < n; i++) {
      final v = (i + _rnd(i, 30 + ring) * .5) / n * _tau + k * .5;
      final d = ring / 3.4 * reach * k;
      p.addOval(Rect.fromCircle(
        center: c + Offset.fromDirection(v, d),
        radius: reach * (.17 + .16 * _rnd(i, 33 + ring)) * k + reach * .16 * k * k,
      ));
    }
  }
  return p;
}

double _bowReach(Size s, double t) => _diag(s) * 1.16 * t;

/// Arco-íris: um arco-íris cresce do canto e pinta a tela nova.
Path _underBow(Size s, double t) => Path()
  ..addOval(Rect.fromCircle(
      center: Offset(0, s.height), radius: _bowReach(s, t)));

void _paintBow(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const colors = [
    Color(0xFFB79CF0), Color(0xFF7CC4F5), Color(0xFF8FDE9A), //
    Color(0xFFFFE07A), Color(0xFFFFB05C), Color(0xFFFF7A85),
  ];
  // As faixas engrossam no meio do caminho e afinam ao sair.
  final band = s.width * .055 * math.sin(math.min(1, t * 1.1) * math.pi).clamp(.12, 1);
  final r = _bowReach(s, t);
  for (var i = 0; i < colors.length; i++) {
    canvas.drawCircle(
      Offset(0, s.height),
      r + (i - .5) * band,
      Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = band + .8,
    );
  }
}

/// Quanto cada cortina cobre: fecha até o meio, espera e abre.
double _curtainShut(double t) => t < .42
    ? Curves.easeInOut.transform(_part(t, 0, .4))
    : 1 - Curves.easeInOut.transform(_part(t, .5, .48));

/// Cinema: a cortina fecha e abre com a tela nova.
Path _betweenCurtains(Size s, double t) {
  // A troca acontece atrás do pano, do meio para os lados.
  final open = _part(t, .3, .16);
  if (open <= 0) return Path();
  // Antes de fechar de vez, só troca o que o pano já cobriu.
  final shut = t < .42 ? _curtainShut(t) : 1.0;
  final w = s.width / 2 * shut * open;
  return Path()
    ..addRect(Rect.fromLTRB(-1, -1, w + 1, s.height + 1))
    ..addRect(Rect.fromLTRB(s.width - w - 1, -1, s.width + 1, s.height + 1));
}

void _paintCurtains(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final shut = _curtainShut(t);
  if (shut <= 0) return;
  const folds = 7;
  // Um pouco além do meio, para os dois panos se encontrarem sem fresta.
  final w = (s.width / 2 + 8) * shut;
  for (final side in [0, 1]) {
    canvas.save();
    if (side == 1) {
      canvas
        ..translate(s.width, 0)
        ..scale(-1, 1);
    }
    for (var i = 0; i < folds; i++) {
      final box = Rect.fromLTWH(i * w / folds, 0, w / folds + 1, s.height);
      canvas.drawRect(
        box,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF6E141C), Color(0xFFC4323C), Color(0xFF8A1C25)],
            stops: [0, .45, 1],
          ).createShader(box),
      );
    }
    final gold = Paint()..color = const Color(0xFFF2C14E);
    canvas
      ..drawRect(Rect.fromLTWH(w - 5, 0, 5, s.height), gold)
      ..drawRect(Rect.fromLTWH(0, s.height - 16, w, 6), gold)
      ..restore();
  }
}

/// Fazenda: as pás do moinho giram e varrem a tela.
Path _windmill(Size s, double t) {
  final p = Path();
  if (t <= 0) return p;
  if (t >= .98) return p..addRect(Offset.zero & s);
  final c = s.center(Offset.zero);
  final box = Rect.fromCircle(center: c, radius: _diag(s) * math.min(1, t * 3));
  for (var i = 0; i < 4; i++) {
    p
      ..moveTo(c.dx, c.dy)
      ..arcTo(box, i * _tau / 4 - .7, _tau / 4 * t / .98, false)
      ..close();
  }
  return p;
}

double _portholeSize(Size s, double t) =>
    _diag(s) * .62 * Curves.easeIn.transform(t);

/// Abissal: a escotilha do submarino abre para a tela nova.
Path _porthole(Size s, double t) => Path()
  ..addOval(Rect.fromCircle(
      center: s.center(Offset.zero), radius: _portholeSize(s, t)));

void _paintPorthole(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final c = s.center(Offset.zero), r = _portholeSize(s, t);
  final w = s.width * .085 * math.min(1, t * 4);
  void ring(double at, double width, Color color) => canvas.drawCircle(
        c,
        at,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
  ring(r + w * .5, w, const Color(0xFF8A6A3A));
  ring(r + w * .5, w * .66, const Color(0xFFD8AE62));
  ring(r + w * .36, w * .14, const Color(0xFFF6DDA2));
  // Parafusos que giram com o aro.
  for (var i = 0; i < 12; i++) {
    final o = c + Offset.fromDirection(i * _tau / 12 + t * 1.6, r + w * .5);
    canvas
      ..drawCircle(o, w * .19, Paint()..color = const Color(0xFF6B4E26))
      ..drawCircle(o, w * .12, Paint()..color = const Color(0xFFF1CF8C));
  }
}

/// Quanto a barraca já abriu na altura [k] (0 em cima, 1 embaixo).
double _flap(Size s, double t, double k) {
  // O zíper desce primeiro; depois as abas se afastam, mais embaixo.
  final zip = _part(t, k * .34, .1);
  final open = Curves.easeInOut.transform(_part(t, .16 + (1 - k) * .2, .6));
  return s.width * .56 * open + 5 * zip;
}

/// Acampamento: o zíper da barraca desce e as abas se abrem.
Path _tentZip(Size s, double t) {
  if (t <= 0) return Path();
  final c = s.width / 2;
  const n = 24;
  return Path()
    ..addPolygon([
      for (var i = 0; i <= n; i++)
        Offset(c - _flap(s, t, i / n), s.height * i / n),
      for (var i = n; i >= 0; i--)
        Offset(c + _flap(s, t, i / n), s.height * i / n),
    ], true);
}

void _paintZip(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const n = 24;
  final c = s.width / 2;
  for (final side in [-1.0, 1.0]) {
    final path = Path();
    for (var i = 0; i <= n; i++) {
      final x = c + side * _flap(s, t, i / n), y = s.height * i / n;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    // Barra dobrada do pano e a carreira de dentes do zíper.
    canvas
      ..drawPath(
          path.shift(Offset(side * 9, 0)),
          Paint()
            ..color = const Color(0xFFD8702F)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 20)
      ..drawPath(
          path,
          Paint()
            ..color = const Color(0xFFFFE2A0)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
  }
  final pull = Offset(c, s.height * _part(t, 0, .36));
  if (t < .5) {
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: pull, width: 20, height: 26),
              const Radius.circular(6)),
          Paint()..color = const Color(0xFFB9BFCC))
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(pull.dx - 5, pull.dy + 8, 10, 30),
              const Radius.circular(5)),
          Paint()..color = const Color(0xFFE7EAF0));
  }
}

/// Centro da bola gigante: entra embaixo à esquerda e sai em cima.
(Offset, double) _bigBall(Size s, double t) {
  final r = s.width * .62;
  final from = Offset(-r * 1.1, s.height + r * .5);
  final to = Offset(s.width + r * 1.1, -r * .5);
  return (Offset.lerp(from, to, Curves.easeInOut.transform(t))!, r);
}

/// Estádio: a bola cruza a tela e a página nova vem atrás dela.
Path _behindBall(Size s, double t) {
  if (t >= .97) return Path()..addRect(Offset.zero & s);
  final (o, _) = _bigBall(s, t);
  final travel = Offset(s.width * 2.36, -s.height - s.width * .62);
  final along = travel / travel.distance;
  final across = Offset(-along.dy, along.dx) * _diag(s) * 1.5;
  final back = along * -_diag(s) * 2.5;
  // A divisa passa pelo meio da bola, em curva, escondida atrás dela.
  return Path()
    ..addPolygon([
      o + across,
      o - across,
      o - across + back,
      o + across + back,
    ], true);
}

void _paintBall(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final (o, r) = _bigBall(s, t);
  final box = Rect.fromCircle(center: o, radius: r);
  // Rastro de grama acompanhando a divisa dos lados da bola.
  final travel = Offset(s.width * 2.36, -s.height - s.width * .62);
  final along = travel / travel.distance;
  final across = Offset(-along.dy, along.dx);
  for (final side in [-1.0, 1.0]) {
    for (var i = 0; i < 26; i++) {
      final at = o + across * side * (r * .7 + i * 24);
      canvas.drawCircle(
          at + along * (_rnd(i, 40) - .5) * 30,
          20 + _rnd(i, 41) * 14,
          Paint()..color = i.isEven ? const Color(0xFF2C9A55) : const Color(0xFF237F45));
    }
  }
  canvas
    ..save()
    ..clipPath(Path()..addOval(box))
    ..drawRect(box, Paint()..color = const Color(0xFFFDFDFB))
    ..translate(o.dx, o.dy)
    ..rotate(t * 5);
  final ink = Paint()..color = const Color(0xFF20303A);
  final seam = Paint()
    ..color = const Color(0xFF20303A)
    ..strokeWidth = r * .022
    ..style = PaintingStyle.stroke;
  Path patch(Offset c, double k, double turn) => Path()
    ..addPolygon([
      for (var i = 0; i < 5; i++) c + Offset.fromDirection(turn + i * _tau / 5, k),
    ], true);
  canvas.drawPath(patch(Offset.zero, r * .27, 0), ink);
  for (var i = 0; i < 5; i++) {
    final v = i * _tau / 5;
    final far = Offset.fromDirection(v, r * .92);
    canvas
      ..drawPath(patch(far, r * .3, v + math.pi), ink)
      ..drawLine(Offset.fromDirection(v, r * .27), Offset.fromDirection(v, r * .62), seam)
      ..drawLine(
          far + Offset.fromDirection(v + math.pi + _tau / 5, r * .3),
          Offset.fromDirection(v + _tau / 10, r * .66),
          seam)
      ..drawLine(
          far + Offset.fromDirection(v + math.pi - _tau / 5, r * .3),
          Offset.fromDirection(v - _tau / 10, r * .66),
          seam);
  }
  canvas
    ..restore()
    ..drawCircle(
        o,
        r,
        Paint()
          ..color = const Color(0xFF20303A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);
}

double _pinAt(Size s, double t) => s.height * (1.1 - 1.2 * Curves.easeInOut.transform(t));

/// Padaria: o rolo sobe abrindo a massa.
Path _dough(Size s, double t) => Path()
  ..addRect(Rect.fromLTRB(
      -1, math.min(_pinAt(s, t), s.height + 1), s.width + 1, s.height + 1));

void _paintRollingPin(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final y = _pinAt(s, t), h = s.height * .085;
  // Sombra e a borda de massa que o rolo empurra.
  final fold = Paint()..color = const Color(0xFFFFEBC4);
  for (var i = 0; i < 9; i++) {
    canvas.drawCircle(
        Offset(s.width * (i + .5) / 9, y - h * .42),
        s.width * (.062 + .018 * math.sin(i * 2 + t * 20)),
        fold);
  }
  final handle = Paint()..color = const Color(0xFFA84A16);
  final body = Rect.fromLTRB(s.width * .07, y - h / 2, s.width * .93, y + h / 2);
  canvas
    ..drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTRB(-20, y - h * .2, s.width + 20, y + h * .2),
            Radius.circular(h * .2)),
        handle)
    ..drawRRect(
        RRect.fromRectAndRadius(body, Radius.circular(h * .3)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD9A266), Color(0xFFFFE0AE), //
              Color(0xFFEBC08A), Color(0xFFB87C44),
            ],
            stops: [0, .3, .6, 1],
          ).createShader(body));
  // Veios da madeira correndo mostram que ele gira.
  final grain = Paint()
    ..color = const Color(0x66A8703C)
    ..strokeWidth = 2;
  for (var i = 0; i < 5; i++) {
    final k = (i / 5 + t * 5) % 1;
    final gy = body.bottom - body.height * k;
    canvas.drawLine(Offset(body.left + 14, gy), Offset(body.right - 14, gy), grain);
  }
}

/// Brinquedos: blocos caem e se empilham até fechar a tela.
Path _dropBlocks(Size s, double t) {
  final p = Path();
  const cols = 5;
  final side = s.width / cols;
  final rows = (s.height / side).ceil();
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col < cols; col++) {
      final i = row * cols + col;
      // Os de baixo caem primeiro.
      final wait = (rows - 1 - row) / rows * .5 + _rnd(i, 50) * .12;
      final k = _part(t, wait, .34);
      if (k <= 0) continue;
      final y = s.height - (rows - row) * side;
      final drop = (1 - Curves.bounceOut.transform(k)) * (y + side * 1.2);
      p.addRect(Rect.fromLTWH(col * side - .5, y - drop - .5, side + 1, side + 1));
    }
  }
  return p;
}

/// Piquenique: a toalha se tece, faixa por faixa, em xadrez.
Path _gingham(Size s, double t) {
  final p = Path();
  final band = s.width / 6;
  final rows = (s.height / band).ceil();
  for (var i = 0; i < rows; i++) {
    // Pares primeiro; os ímpares fecham os buracos no fim.
    final k = Curves.easeOut.transform(i.isEven ? _part(t, .02 * (i / 2), .36) : _part(t, .54 + .015 * i, .28));
    if (k <= 0) continue;
    final w = s.width * k;
    p.addRect(Rect.fromLTWH(i % 4 < 2 ? 0 : s.width - w, i * band - .5, w, band + 1));
  }
  for (var i = 0; i < 6; i += 2) {
    final k = Curves.easeOut.transform(_part(t, .28 + i * .03, .36));
    if (k <= 0) continue;
    final h = s.height * k;
    p.addRect(Rect.fromLTWH(i * band - .5, i % 4 == 0 ? 0 : s.height - h, band + 1, h));
  }
  return p;
}

/// Amazônia: folhas enormes crescem dos dois lados e se cruzam.
Path _jungle(Size s, double t) {
  final p = Path();
  const n = 9;
  final gap = s.height / (n - 1);
  for (var i = 0; i < n; i++) {
    final left = i.isEven;
    final k = Curves.easeOutCubic.transform(_part(t, _rnd(i, 51) * .24, .7));
    if (k <= 0) continue;
    final root = Offset(left ? -s.width * .1 : s.width * 1.1, i * gap);
    final v = (left ? 0 : math.pi) + (_rnd(i, 52) - .5) * .5;
    final len = s.width * 1.55 * k, half = gap * (.3 + 1.35 * k * k);
    final along = Offset.fromDirection(v), across = Offset(along.dy, -along.dx);
    Offset at(double u, double d) => root + along * (len * u) + across * (half * d);
    p.addPath(
      Path()
        ..moveTo(root.dx, root.dy)
        ..cubicTo(at(.2, 1.3).dx, at(.2, 1.3).dy, at(.75, 1.2).dx, at(.75, 1.2).dy, at(1, 0).dx, at(1, 0).dy)
        ..cubicTo(at(.75, -1.2).dx, at(.75, -1.2).dy, at(.2, -1.3).dx, at(.2, -1.3).dy, root.dx, root.dy)
        ..close(),
      Offset.zero,
    );
  }
  final rest = _part(t, .62, .34);
  if (rest > 0) {
    // As beiradas fecham por último.
    p.addRect(Rect.fromLTRB(-1, -1, s.width / 2 * rest + 1, s.height + 1));
    p.addRect(Rect.fromLTRB(s.width - s.width / 2 * rest - 1, -1, s.width + 1, s.height + 1));
  }
  return p;
}

/// Girassol: as pétalas se abrem em voltas até a borda.
Path _petals(Size s, double t) {
  final p = Path();
  if (t <= 0) return p;
  final c = s.center(Offset.zero);
  final reach = _diag(s) * .56;
  p.addOval(Rect.fromCircle(center: c, radius: reach * .95 * t * t + reach * .1 * math.min(1, t * 5)));
  for (var ring = 0; ring < 3; ring++) {
    final k = Curves.easeOut.transform(_part(t, ring * .13, .6));
    if (k <= 0) continue;
    final n = 12 + ring * 4;
    final from = reach * (.08 + ring * .24) * k, len = reach * .46 * k;
    for (var i = 0; i < n; i++) {
      final v = (i + ring * .5) / n * _tau + (1 - k) * .8;
      final half = _tau / n * .56;
      final a = c + Offset.fromDirection(v, from), b = c + Offset.fromDirection(v, from + len);
      final q1 = c + Offset.fromDirection(v + half, from + len * .55);
      final q2 = c + Offset.fromDirection(v - half, from + len * .55);
      p.addPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(q2.dx, q2.dy, b.dx, b.dy)
          ..quadraticBezierTo(q1.dx, q1.dy, a.dx, a.dy)
          ..close(),
        Offset.zero,
      );
    }
  }
  return p;
}

/// Tempestade: um raio racha a tela de cima a baixo e ela se abre.
Path _boltSplit(Size s, double t) {
  if (t <= 0) return Path();
  const n = 9;
  final down = _part(t, 0, .26);
  final open = Curves.easeIn.transform(_part(t, .2, .76));
  final wide = 5 * math.min(1, t * 8) + s.width * .78 * open;
  double x(int i) => s.width * (.5 + (i.isEven ? -.1 : .1) * (.6 + .8 * _rnd(i, 53)));
  final last = math.max(1, (n * down).ceil());
  return Path()
    ..addPolygon([
      for (var i = 0; i <= last; i++)
        Offset(x(i) - wide, s.height * math.min(i / n, down)),
      for (var i = last; i >= 0; i--)
        Offset(x(i) + wide, s.height * math.min(i / n, down)),
    ], true);
}

/// Onde está o avião da transição Nas Nuvens.
Offset _airplaneAt(Size s, double t) => Offset(
      -s.width * .3 + s.width * 1.9 * _part(t, 0, .62),
      s.height * (.56 - .12 * _part(t, 0, .62)),
    );

/// Nas Nuvens: o avião cruza e o rastro dele vira a tela nova.
Path _contrail(Size s, double t) {
  final p = Path();
  final plane = _airplaneAt(s, t);
  const n = 15;
  for (var i = 0; i < n; i++) {
    final x = s.width * (i / (n - 1));
    if (plane.dx < x) break;
    // Cada bolinha cresce desde que o avião passou por ela.
    final since = _part(t, (x + s.width * .3) / (s.width * 1.9) * .62, .5);
    final r = s.height * (.02 + .1 * since) + s.height * .56 * since * since;
    final y = s.height * (.56 - .12 * (x + s.width * .3) / (s.width * 1.9));
    p.addOval(Rect.fromCenter(center: Offset(x, y), width: s.width * .16 + r * .9, height: r * 2.2));
  }
  return p;
}

void _paintAirplane(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= .64) return;
  final o = _airplaneAt(s, t);
  final k = s.width / 360;
  canvas
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(-.16)
    ..scale(k * 1.35);
  final white = Paint()..color = const Color(0xFFFDFEFF);
  final red = Paint()..color = const Color(0xFFD9552F);
  final ink = Paint()
    ..color = const Color(0xFF17344D)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  Path poly(List<Offset> points) => Path()..addPolygon(points, true);
  final tail = poly(const [Offset(-50, -5), Offset(-72, -38), Offset(-52, -38), Offset(-28, -9)]);
  final body = Path()
    ..moveTo(-64, -3)
    ..quadraticBezierTo(-20, -19, 42, -15)
    ..quadraticBezierTo(70, -10, 72, 1)
    ..quadraticBezierTo(62, 13, 30, 14)
    ..quadraticBezierTo(-30, 14, -64, -3);
  final wing = poly(const [Offset(16, 5), Offset(-24, 42), Offset(-40, 42), Offset(-14, 5)]);
  for (final (path, paint) in [(tail, red), (body, white), (wing, red)]) {
    canvas
      ..drawPath(path, paint)
      ..drawPath(path, ink);
  }
  for (var i = 0; i < 6; i++) {
    canvas.drawCircle(Offset(-20.0 + i * 11, -4), 3.4, Paint()..color = const Color(0xFF4FA9E6));
  }
  canvas.restore();
}

/// Farol: o facho sai do canto e varre a tela.
Path _beamSweep(Size s, double t) {
  if (t <= 0) return Path();
  if (t >= .97) return Path()..addRect(Offset.zero & s);
  final o = Offset(-s.width * .04, s.height * 1.02);
  return Path()
    ..moveTo(o.dx, o.dy)
    ..arcTo(Rect.fromCircle(center: o, radius: _diag(s) * 1.2), -math.pi / 2 - .1,
        (math.pi / 2 + .2) * Curves.easeInOut.transform(_part(t, 0, .97)), false)
    ..close();
}

void _paintBeam(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= .97) return;
  final o = Offset(-s.width * .04, s.height * 1.02);
  final v = -math.pi / 2 - .1 + (math.pi / 2 + .2) * Curves.easeInOut.transform(_part(t, 0, .97));
  final far = _diag(s) * 1.2;
  // Luz macia dos dois lados da divisa.
  for (final (half, alpha) in [(.12, .16), (.075, .24), (.03, .5)]) {
    canvas.drawPath(
      Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo((o + Offset.fromDirection(v - half, far)).dx, (o + Offset.fromDirection(v - half, far)).dy)
        ..lineTo((o + Offset.fromDirection(v + half, far)).dx, (o + Offset.fromDirection(v + half, far)).dy)
        ..close(),
      Paint()..color = const Color(0xFFFFF0B0).withValues(alpha: alpha * math.min(1, (1 - t) * 5)),
    );
  }
}

/// Volta do laço no momento [t]: gira torta e vai abrindo.
Path _loop(Size s, double t) {
  final c = s.center(Offset.zero);
  final open = _diag(s) * (.62 * t * t + .1 * math.min(1, t * 4));
  final wobble = (1 - t) * .55;
  return _around(c, 48, (k) => open * (1 + wobble * math.cos((k * 2 + t * 2.4) * _tau) * .5));
}

/// Faroeste: o laço gira, abre e puxa a tela nova.
Path _lassoLoop(Size s, double t) => t <= 0 ? Path() : _loop(s, t);

void _paintLasso(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final loop = _loop(s, t);
  final o = Offset(s.width * .5, s.height * .5) +
      Offset.fromDirection(math.pi / 2 + .5, _diag(s) * (.62 * t * t + .1 * math.min(1, t * 4)));
  final rope = Path()
    ..addPath(loop, Offset.zero)
    ..moveTo(o.dx, o.dy)
    ..quadraticBezierTo(s.width * .1, s.height * .95, s.width * .3, s.height * 1.1);
  for (final (w, color) in [(13.0, const Color(0xFF6B4320)), (9.0, const Color(0xFFD9A866))]) {
    canvas.drawPath(
      rope,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
  // Fios torcidos da corda.
  final twist = Paint()
    ..color = const Color(0xFF8F5F2F)
    ..strokeWidth = 2;
  for (final m in loop.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 17) {
      final tan = m.getTangentForOffset(d)!;
      final v = Offset.fromDirection(-tan.angle + .9, 4.4);
      canvas.drawLine(tan.position - v, tan.position + v, twist);
    }
  }
}

/// Janelas que se abrem em cascata; a última toma a tela.
List<Rect> _windowRects(Size s, double t) {
  const spots = [
    (.06, .08, .62, .3), (.3, .2, .64, .32), (.08, .42, .6, .3), //
    (.34, .55, .6, .32), (0.0, 0.0, 1.0, 1.0),
  ];
  return [
    for (final (i, (x, y, w, h)) in spots.indexed)
      if (_part(t, i == 4 ? .5 : i * .11, i == 4 ? .46 : .2) case final k when k > 0)
        () {
          final full = Rect.fromLTWH(s.width * x, s.height * y, s.width * w, s.height * h);
          final e = Curves.easeOut.transform(k);
          return Rect.fromCenter(
              center: full.center, width: full.width * e, height: full.height * e);
        }(),
  ];
}

/// Área de Trabalho: janelas se abrem em cascata até uma tomar tudo.
Path _windows(Size s, double t) {
  final p = Path();
  for (final r in _windowRects(s, t)) {
    p.addRect(r);
  }
  return p;
}

void _paintWindows(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  final rects = _windowRects(s, t);
  final fade = 1 - _part(t, .82, .18);
  final frame = Paint()
    ..color = const Color(0xFFD3DADF).withValues(alpha: fade)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  for (final (i, r) in rects.indexed) {
    // Janela de trás some quando a da frente passa por cima.
    if (i < rects.length - 1 && t > .75) continue;
    final last = i == rects.length - 1;
    canvas
      ..drawRect(r, frame)
      ..drawRect(
          Rect.fromLTWH(r.left, r.top, r.width, math.min(30, r.height)),
          Paint()
            ..color = (last ? const Color(0xFF1B5FA8) : const Color(0xFF7B8890))
                .withValues(alpha: fade))
      ..drawRect(
          Rect.fromLTWH(r.right - math.min(27, r.width), r.top + 5, math.min(20, r.width), math.min(20, r.height)),
          Paint()..color = const Color(0xFFD3DADF).withValues(alpha: fade));
    if (r.width > 60) {
      canvas.drawRect(Rect.fromLTWH(r.left + 10, r.top + 11, r.width * .34, 8),
          Paint()..color = Colors.white.withValues(alpha: .9 * fade));
    }
  }
}

/// Fita Cassete: os dois carretéis giram e enchem a tela.
Path _reels(Size s, double t) {
  final p = Path();
  if (t <= 0) return p;
  final reach = _diag(s) * .78;
  for (final d in [-1.0, 1.0]) {
    final c = Offset(s.width * (.5 + d * .23), s.height / 2);
    final r = s.width * .13 * math.min(1, t * 5) + reach * t * t;
    // Dentes do carretel, que somem conforme ele enche.
    p.addPath(
      _around(c, 48, (k) => r * (1 + .16 * (1 - t) * (math.cos(k * _tau * 6) > 0 ? 1 : -1)),
          turn: d * t * 3),
      Offset.zero,
    );
  }
  // A fita entre os dois.
  final band = s.height * (.012 + .5 * _part(t, .35, .6));
  p.addRect(Rect.fromLTRB(s.width * .27, s.height / 2 - band, s.width * .73, s.height / 2 + band));
  return p;
}

/// Altura do rasgo em cada ponto da largura.
double _ripY(Size s, int i) => s.height * (.5 + (_rnd(i, 54) - .5) * .05);

/// Papel Kraft: o papel rasga no meio e as metades se afastam.
Path _tear(Size s, double t) {
  if (t <= 0) return Path();
  const n = 26;
  double open(int i) {
    // Começa da esquerda e corre para a direita.
    final k = Curves.easeInOut.transform(_part(t, i / n * .26, .7));
    return s.height * .56 * k;
  }

  return Path()
    ..addPolygon([
      for (var i = 0; i <= n; i++) Offset(s.width * i / n, _ripY(s, i) - open(i)),
      for (var i = n; i >= 0; i--) Offset(s.width * i / n, _ripY(s, i) + open(i)),
    ], true);
}

void _paintTear(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= 1) return;
  const n = 26;
  for (final d in [-1.0, 1.0]) {
    final p = Path();
    for (var i = 0; i <= n; i++) {
      final k = Curves.easeInOut.transform(_part(t, i / n * .26, .7));
      final at = Offset(s.width * i / n, _ripY(s, i) + d * s.height * .56 * k);
      if (k <= 0) break;
      i == 0 ? p.moveTo(at.dx, at.dy) : p.lineTo(at.dx, at.dy);
    }
    // Miolo claro do papel na beirada rasgada.
    canvas
      ..drawPath(
          p.shift(Offset(0, d * 5)),
          Paint()
            ..color = const Color(0xFFB99566)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 11)
      ..drawPath(
          p,
          Paint()
            ..color = const Color(0xFFFFF4E0)
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 9);
  }
}

const _wipes = 6;

/// Pontas da passada [i] do apagador, na diagonal.
(Offset, Offset) _wipe(Size s, int i) {
  final y = s.height * (i + .5) / _wipes;
  final a = Offset(-s.width * .16, y + s.width * .16);
  final b = Offset(s.width * 1.16, y - s.width * .16);
  return i.isEven ? (a, b) : (b, a);
}

/// Quadro-negro: o apagador vai e volta e limpa a lousa.
Path _erase(Size s, double t) {
  final p = Path();
  final half = s.height / _wipes * .62 + s.width * .06;
  for (var i = 0; i < _wipes; i++) {
    final k = _part(t, i / _wipes * .92, .92 / _wipes + .04);
    if (k <= 0) continue;
    final (a, b) = _wipe(s, i);
    final e = Offset.lerp(a, b, k)!;
    final along = (b - a) / (b - a).distance;
    // Sempre para baixo, para as faixas somarem no mesmo sentido.
    final across = Offset(0, half);
    p.addPolygon(
      along.dx > 0
          ? [a - across, e - across + along * 14, e + across, a + across]
          : [e - across + along * 14, a - across, a + across, e + across],
      true,
    );
  }
  return p;
}

void _paintEraser(Canvas canvas, Size s, double t) {
  if (t <= 0 || t >= .97) return;
  final i = (t / .92 * _wipes).floor().clamp(0, _wipes - 1);
  final (a, b) = _wipe(s, i);
  final o = Offset.lerp(a, b, _part(t, i / _wipes * .92, .92 / _wipes + .04))!;
  canvas
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(-.24);
  final box = Rect.fromCenter(
      center: Offset.zero, width: s.width * .15, height: s.height / _wipes * 1.1);
  RRect round(Rect r) => RRect.fromRectAndRadius(r, const Radius.circular(9));
  canvas
    ..drawRRect(round(box.inflate(5)), Paint()..color = const Color(0xFF4A3A2E))
    ..drawRRect(round(box), Paint()..color = const Color(0xFFB5834F))
    ..drawRRect(
        round(Rect.fromCenter(
            center: Offset.zero, width: box.width * .5, height: box.height * .82)),
        Paint()..color = const Color(0xFFD9AC74));
  for (var k = 0; k < 10; k++) {
    canvas.drawCircle(
        Offset((_rnd(k, 55) - .5) * box.width * 2.4, (_rnd(k, 56) - .5) * box.height * 1.2),
        3 + _rnd(k, 57) * 6,
        Paint()..color = const Color(0x66F5F7EF));
  }
  canvas.restore();
}

/// Carnaval: o confete cai, cresce e fecha a tela.
Path _confetti(Size s, double t) {
  final p = Path();
  const cols = 7;
  final side = s.width / cols;
  final rows = (s.height / side).ceil() + 1;
  for (var row = 0; row < rows; row++) {
    for (var col = 0; col <= cols; col++) {
      final i = row * 11 + col;
      final k = _part(t, row / rows * .28 + _rnd(i, 58) * .24, .46);
      if (k <= 0) continue;
      final c = Offset(
        (col + (row.isEven ? 0 : .5)) * side + math.sin(k * 5 + i) * side * .5 * (1 - k),
        (row + .1) * side - (1 - k) * side * 1.4,
      );
      final grow = side * (.18 * math.min(1, k * 4) + .82 * k * k);
      // Redondo, quadradinho ou losango; todos do mesmo lado do relógio.
      p.addPath(
          _around(c, const [14, 4, 5][i % 3], (_) => grow * (i % 3 == 0 ? .9 : 1.15),
              turn: _rnd(i, 59) * 3 + k * 3),
          Offset.zero);
    }
  }
  return p;
}

/// Aniversário: as fatias do bolo chegam de fora e se juntam.
Path _cakeSlices(Size s, double t) {
  final p = Path();
  if (t >= .985) return p..addRect(Offset.zero & s);
  final c = s.center(Offset.zero);
  final far = _diag(s);
  const n = 8;
  for (var i = 0; i < n; i++) {
    final k = Curves.easeOutCubic.transform(_part(t, (i * 3 % n) / n * .4, .56));
    if (k <= 0) continue;
    final v = i * _tau / n;
    final tip = c + Offset.fromDirection(v + _tau / n / 2, far * .62 * (1 - k));
    p.addPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..arcTo(Rect.fromCircle(center: tip, radius: far), v - .003, _tau / n + .006, false)
        ..close(),
      Offset.zero,
    );
  }
  return p;
}

/// Praia: a onda vem, recua um pouco e cobre a areia.
Path _shore(Size s, double t) {
  final push = t + .16 * math.sin(t * _tau) * (1 - t);
  return _leftOf(
    s,
    (k) =>
        -s.width * .14 +
        s.width * 1.26 * push +
        math.sin(k * _tau * 2 + 1) * s.width * .07 * (1 - t) +
        math.sin(k * _tau * 5) * 7,
  );
}

/// Pântano: vitórias-régias se abrem na água.
Path _lilyPads(Size s, double t) {
  final p = Path();
  const spots = [
    Offset(.2, .84), Offset(.78, .7), Offset(.36, .52), //
    Offset(.84, .34), Offset(.18, .2), Offset(.66, .06), Offset(.6, .98),
  ];
  for (var i = 0; i < spots.length; i++) {
    final k = Curves.easeOut.transform(_part(t, i * .08, .52));
    if (k <= 0) continue;
    final r = s.longestSide * .4 * k;
    // Folha com o cortezinho, que fecha no fim.
    final gap = .5 * (1 - k);
    final c = Offset(spots[i].dx * s.width, spots[i].dy * s.height);
    p
      ..moveTo(c.dx, c.dy)
      ..arcTo(Rect.fromCenter(center: c, width: r * 2, height: r * 1.7),
          i * 1.3 + gap / 2, _tau - gap - .001, false)
      ..close();
  }
  return p;
}

/// Balões: um balão sobe e chega perto.
Path _balloon(Size s, double t) {
  final r = s.width * .12 + _diag(s) * .74 * t * t;
  final c = Offset(s.width / 2, s.height * (1.15 - .65 * t));
  final p = Path()
    ..addOval(Rect.fromCenter(center: c, width: r * 2, height: r * 2.3));
  final basket = r * .32;
  p.addRect(Rect.fromCenter(
      center: c.translate(0, r * 1.45), width: basket * 1.3, height: basket));
  return p;
}

/// Natal: a fita cruza o presente e o embrulho abre.
Path _gift(Size s, double t) {
  final ribbon = _part(t, 0, .4), open = _part(t, .34, .66);
  final w = s.width * (.12 + .9 * open), h = s.width * .12 + s.height * .96 * open;
  return Path()
    ..addRect(Rect.fromCenter(
        center: s.center(Offset.zero),
        width: w,
        height: (s.height + 20) * ribbon))
    ..addRect(Rect.fromCenter(
        center: s.center(Offset.zero),
        width: (s.width + 20) * ribbon,
        height: ribbon == 0 ? 0 : h));
}

/// Festa Junina: varais de bandeirinhas se desenrolam.
Path _pennants(Size s, double t) {
  final p = Path();
  const cols = 6, rows = 8;
  final w = s.width / cols, h = s.height / rows;
  for (var i = 0; i < cols * rows; i++) {
    final row = i ~/ cols, col = i % cols;
    final k = _part(t, row / rows * .42 + col / cols * .12, .44);
    if (k <= 0) continue;
    final x = col * w, y = row * h, len = h * 1.3 * k + .6;
    // Recorte em V da bandeirinha, coberto pela fileira de baixo no fim.
    final notch = math.min(h * .3 * (1 - k * .98), len * .7);
    p.addPolygon([
      Offset(x, y),
      Offset(x + w + .6, y),
      Offset(x + w + .6, y + len),
      Offset(x + w / 2, y + len - notch),
      Offset(x, y + len),
    ], true);
  }
  return p;
}

/// Jardim: a borboleta abre as asas.
Path _butterfly(Size s, double t) => _around(
      s.center(Offset.zero),
      120,
      (k) {
        final v = k * _tau - math.pi / 2;
        final wings = .32 +
            .62 * math.pow(math.cos(v).abs(), .7) *
                (1 + .28 * math.sin(v * 2 + (math.cos(v) < 0 ? math.pi : 0)).abs());
        final flap = 1 + .12 * math.sin(t * 16) * (1 - t);
        return _diag(s) * t * (wings * (1 - t) * flap + 1.05 * t);
      },
    );

// ---------------------------------------------------------------------

class _RevealClipper extends CustomClipper<Path> {
  _RevealClipper(this.reveal, this.animation) : super(reclip: animation);
  final NotoReveal reveal;
  final Animation<double> animation;

  @override
  Path getClip(Size size) => animation.value >= 1
      ? (Path()..addRect(Offset.zero & size))
      : reveal.shape(size, animation.value);

  @override
  bool shouldReclip(_RevealClipper old) =>
      old.reveal != reveal || old.animation != animation;
}

class _RevealEdge extends CustomPainter {
  _RevealEdge(this.reveal, this.animation, this.color, this.glow)
      : super(repaint: animation);
  final NotoReveal reveal;
  final Animation<double> animation;
  final Color color;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1) return;
    if (reveal.front != null) {
      canvas.save();
      canvas.clipRect(Offset.zero & size);
      reveal.front!(canvas, size, t);
      canvas.restore();
    }
    if (reveal.edge == 0) return;
    // O contorno some antes de encostar nas bordas da tela.
    final alpha = ((1 - t) * 2.6).clamp(0.0, 1.0);
    final path = reveal.shape(size, t);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.clipRect(Offset.zero & size);
    if (glow) {
      canvas.drawPath(
        path,
        paint
          ..color = color.withValues(alpha: alpha * .3)
          ..strokeWidth = reveal.edge * 4,
      );
    }
    canvas.drawPath(
      path,
      paint
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = reveal.edge,
    );
  }

  @override
  bool shouldRepaint(_RevealEdge old) =>
      old.reveal != reveal || old.color != color || old.glow != glow;
}

/// Mostra [child] pela forma da [skin], de acordo com [animation].
class NotoRevealTransition extends StatelessWidget {
  const NotoRevealTransition({
    super.key,
    required this.skin,
    required this.animation,
    required this.child,
  });

  final NotoSkin skin;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reveal = revealFor(skin);
    if (reveal == null) return FadeTransition(opacity: animation, child: child);
    return CustomPaint(
      foregroundPainter: _RevealEdge(
        reveal,
        animation,
        skin.palette?.accent ?? Theme.of(context).colorScheme.primary,
        skin.glow,
      ),
      child: ClipPath(
        clipper: _RevealClipper(reveal, animation),
        child: child,
      ),
    );
  }
}

/// Tela com a transição de uma skin específica: a nota com tema próprio
/// abre com a transição dela, não a do app.
class NotoPageRoute<T> extends MaterialPageRoute<T> {
  NotoPageRoute({required super.builder, this.skin, super.settings});

  final NotoSkin? skin;
}

/// Ligada ao tema: toda tela do app passa por aqui.
class NotoPageTransitions extends PageTransitionsBuilder {
  const NotoPageTransitions({
    required this.themed,
    required this.still,
    this.milliseconds = 480,
  });

  /// Duração da transição do tema em uso.
  final int milliseconds;

  /// Transição do tema; desligada, a tela só cresce de leve e aparece.
  final bool themed;

  /// "Menos movimento": a tela troca na hora.
  final bool still;

  @override
  Duration get transitionDuration => still
      ? Duration.zero
      : Duration(milliseconds: themed ? milliseconds : 280);

  @override
  Duration get reverseTransitionDuration => still
      ? Duration.zero
      : Duration(milliseconds: themed ? milliseconds * 2 ~/ 3 : 200);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Também respeita o "remover animações" do Android.
    if (still || MediaQuery.disableAnimationsOf(context)) return child;
    if (!themed) {
      final curved =
          animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: curved.drive(Tween(begin: .94, end: 1)),
          child: child,
        ),
      );
    }
    final own = route is NotoPageRoute<T> ? route.skin : null;
    return NotoRevealTransition(
      skin: own ?? NotoSkinTheme.of(context),
      animation: animation.drive(CurveTween(curve: Curves.easeInOutCubic)),
      child: child,
    );
  }
}
