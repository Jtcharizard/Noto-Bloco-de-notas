import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'noto_skins.dart';

/// Mascotinho do Noto (4.11): fica no canto do editor enquanto a pessoa
/// escreve e brinca com um objeto do tema (skin) em uso — pingo de chuva
/// na Chuva, folha no Outono, peixe no Oceano, estrela no Espaço e por
/// aí. Ele balança enquanto você digita, pisca quando fica quieto e, de
/// vez em quando, joga o objeto para cima e pega de volta.
///
/// A animação só roda enquanto há escrita ou toque recente: parado por
/// alguns segundos, o desenho congela (economia de bateria e nada de
/// animação eterna atrapalhando testes). Com "movimento reduzido" ligado
/// no sistema, ele fica parado num quadro bonito.

/// Brinquedo que o mascote usa no tema atual.
enum MascotToyShape {
  star,
  sparkle,
  drop,
  snow,
  leaf,
  petal,
  bubble,
  fish,
  ember,
  code,
  pixel,
  balloon,
  coffee,
  moon,
  sun,
  heart,
  shell,
  cloud,
}

class MascotLook {
  const MascotLook(this.toy, this.toyName);
  final MascotToyShape toy;

  /// Nome do brinquedo, para leitura em voz alta (acessibilidade).
  final String toyName;
}

/// Estilos do mascote (duas versões para testar): redondinho e pixelado.
const mascotStyleNames = ['Redondinho', 'Pixelado'];

MascotLook mascotLookFor(NotoSkin skin) {
  switch (skin.name) {
    case 'Chuva':
      return const MascotLook(MascotToyShape.drop, 'pingo de chuva');
    case 'Inverno':
    case 'Gelo':
      return const MascotLook(MascotToyShape.snow, 'floco de neve');
    case 'Outono':
      return const MascotLook(MascotToyShape.leaf, 'folha de outono');
    case 'Sakura':
      return const MascotLook(MascotToyShape.petal, 'pétala de cerejeira');
    case 'Espaço':
    case 'Noite Estrelada':
      return const MascotLook(MascotToyShape.star, 'estrela');
    case 'Meia-noite':
      return const MascotLook(MascotToyShape.moon, 'lua');
    case 'Bolha':
      return const MascotLook(MascotToyShape.bubble, 'bolha de sabão');
    case 'Oceano':
      return const MascotLook(MascotToyShape.fish, 'peixinho');
    case 'Praia':
      return const MascotLook(MascotToyShape.shell, 'concha');
    case 'Vulcão':
      return const MascotLook(MascotToyShape.ember, 'brasinha');
    case 'Floresta':
    case 'Menta':
      return const MascotLook(MascotToyShape.leaf, 'folhinha');
    case 'Pântano':
      return const MascotLook(MascotToyShape.sparkle, 'vagalume');
    case 'Código':
    case 'Terminal':
      return const MascotLook(MascotToyShape.code, 'chave de código');
    case 'Pixelada':
    case 'Game Boy':
      return const MascotLook(MascotToyShape.pixel, 'bloquinho');
    case 'Balões':
      return const MascotLook(MascotToyShape.balloon, 'balão');
    case 'Café':
      return const MascotLook(MascotToyShape.coffee, 'xicrinha de café');
    case 'Pôr do Sol':
    case 'Deserto':
    case 'Limão':
      return const MascotLook(MascotToyShape.sun, 'solzinho');
    case 'Chiclete':
      return const MascotLook(MascotToyShape.heart, 'coraçãozinho');
    case 'Neon':
    case 'Cidade':
    case 'Lavanda':
    case 'Aurora Boreal':
      return const MascotLook(MascotToyShape.sparkle, 'faísca');
    default:
      return const MascotLook(MascotToyShape.cloud, 'nuvem');
  }
}

class NotoMascot extends StatefulWidget {
  const NotoMascot({
    super.key,
    required this.skin,
    this.typing,
    this.style = 0,
    this.size = 68,
  });

  final NotoSkin skin;

  /// Avisa a cada letra escrita (TypingFxController do editor).
  final Listenable? typing;

  /// 0 = redondinho, 1 = pixelado.
  final int style;
  final double size;

  @override
  State<NotoMascot> createState() => _NotoMascotState();
}

class _NotoMascotState extends State<NotoMascot>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration? _last;
  double _time = 0;

  /// Escrita recente (0 a 1): deixa o mascote mais animado.
  double _energy = 0;

  /// Pulinho (1 = no auge, cai até 0).
  double _bounce = 0;

  /// Tempo desde a última letra ou toque.
  double _quiet = 99;

  /// Progresso do arremesso do brinquedo (-1 = parado na mão).
  double _toy = -1;

  /// Espera entre um arremesso e outro.
  double _toyCooldown = 0;

  int _pulses = 0;
  bool _reduceMotion = false;

  static const _quietLimit = 3.2;

  @override
  void initState() {
    super.initState();
    widget.typing?.addListener(_onTyping);
  }

  @override
  void didUpdateWidget(NotoMascot old) {
    super.didUpdateWidget(old);
    if (old.typing != widget.typing) {
      old.typing?.removeListener(_onTyping);
      widget.typing?.addListener(_onTyping);
    }
  }

  @override
  void dispose() {
    widget.typing?.removeListener(_onTyping);
    _ticker.dispose();
    super.dispose();
  }

  void _wake() {
    if (_ticker.isActive || _reduceMotion) return;
    _last = null;
    _ticker.start();
  }

  void _onTyping() {
    _pulses++;
    _energy = math.min(1, _energy + .4);
    _bounce = 1;
    _quiet = 0;
    _toyCooldown = math.max(0, _toyCooldown);
    if (_toy < 0 && _toyCooldown <= 0 && _pulses % 4 == 0) {
      _toy = 0;
      _toyCooldown = 2.4;
    }
    if (_reduceMotion) {
      setState(() {});
      return;
    }
    _wake();
  }

  void _play() {
    _bounce = 1;
    _quiet = 0;
    _toy = 0;
    _toyCooldown = 1.6;
    if (_reduceMotion) {
      setState(() {});
      return;
    }
    _wake();
  }

  void _tick(Duration elapsed) {
    final last = _last;
    _last = elapsed;
    if (last == null) return;
    final dt = ((elapsed - last).inMicroseconds / 1000000).clamp(0.0, .05);
    _time += dt;
    _quiet += dt;
    _energy = math.max(0, _energy - dt * .8);
    if (_bounce > 0) _bounce = math.max(0, _bounce - dt * 2.8);
    if (_toy >= 0) {
      _toy += dt / 1.35;
      if (_toy >= 1) _toy = -1;
    }
    if (_toyCooldown > 0) _toyCooldown = math.max(0, _toyCooldown - dt);
    if (!mounted) return;
    if (_quiet > _quietLimit && _bounce == 0 && _toy < 0 && _energy == 0) {
      _ticker.stop();
      setState(() {});
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final look = mascotLookFor(widget.skin);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _reduceMotion = reduce;
    if (reduce && _ticker.isActive) _ticker.stop();
    return Semantics(
      label: 'Mascote do Noto brincando com ${look.toyName}',
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _play,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _MascotPainter(
              toy: look.toy,
              pixel: widget.style == 1,
              time: reduce ? 0 : _time,
              energy: reduce ? 0 : _energy,
              bounce: reduce ? 0 : _bounce,
              toyT: reduce ? -1 : _toy,
              body: Color.alphaBlend(
                cs.primary.withValues(alpha: .28),
                cs.surfaceContainerHighest,
              ),
              belly: Color.alphaBlend(
                Colors.white.withValues(alpha: .38),
                cs.surfaceContainerHighest,
              ),
              accent: cs.primary,
              ink: cs.onSurface,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.toy,
    required this.pixel,
    required this.time,
    required this.energy,
    required this.bounce,
    required this.toyT,
    required this.body,
    required this.belly,
    required this.accent,
    required this.ink,
    required this.dark,
  });

  final MascotToyShape toy;
  final bool pixel;
  final double time;
  final double energy;
  final double bounce;
  final double toyT;
  final Color body;
  final Color belly;
  final Color accent;
  final Color ink;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas.save();
    canvas.scale(s);

    final bob = math.sin(time * 2.1) * 1.4 * (0.6 + energy * 0.6);
    final jump = math.sin(math.min(1, 1 - bounce) * math.pi) * 5 * bounce;
    final dy = -bounce * 4 - jump + bob;
    final tilt = math.sin(time * 1.7) * .035 +
        (energy > .05 ? math.sin(time * 9) * .02 * energy : 0);

    // Sombra no chão: encolhe quando o mascote pula.
    final shadowW = 30 - bounce * 8;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 58), width: shadowW, height: 5.5),
      Paint()..color = Colors.black.withValues(alpha: dark ? .32 : .14),
    );

    canvas.save();
    canvas.translate(32, 40 + dy);
    canvas.rotate(tilt);
    canvas.translate(-32, -40);

    final outline = Paint()
      ..color = ink.withValues(alpha: .85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = pixel ? 2 : 1.6;
    final bodyPaint = Paint()..color = body;
    final bellyPaint = Paint()..color = belly;
    final accentPaint = Paint()..color = accent;
    final inkPaint = Paint()..color = ink;

    if (pixel) {
      // Versão pixelada: corpo em blocos com sombra dura.
      final shadow = Paint()..color = ink.withValues(alpha: .35);
      canvas.drawRect(
        const Rect.fromLTWH(19, 24, 30, 30).shift(const Offset(3, 3)),
        shadow,
      );
      canvas.drawRect(const Rect.fromLTWH(17, 23, 30, 31), bodyPaint);
      canvas.drawRect(const Rect.fromLTWH(17, 23, 30, 31), outline);
      // Orelhinhas / broto.
      canvas.drawRect(const Rect.fromLTWH(23, 17, 6, 7), accentPaint);
      canvas.drawRect(const Rect.fromLTWH(35, 17, 6, 7), accentPaint);
      // Barriga.
      canvas.drawRect(const Rect.fromLTWH(24, 37, 16, 12), bellyPaint);
      // Pés.
      canvas.drawRect(const Rect.fromLTWH(21, 53, 8, 5), bodyPaint);
      canvas.drawRect(const Rect.fromLTWH(35, 53, 8, 5), bodyPaint);
      canvas.drawRect(const Rect.fromLTWH(21, 53, 8, 5), outline);
      canvas.drawRect(const Rect.fromLTWH(35, 53, 8, 5), outline);
      // Olhos (piscam quando parado).
      final blink = _blink();
      for (final x in [24.0, 36.0]) {
        if (blink < .5) {
          canvas.drawRect(Rect.fromLTWH(x, 32, 4, 5), inkPaint);
          canvas.drawRect(Rect.fromLTWH(x + 2, 33, 2, 2), Paint()..color = Colors.white);
        } else {
          canvas.drawRect(Rect.fromLTWH(x, 34, 4, 1.5), inkPaint);
        }
      }
      // Bochechas e boca.
      canvas.drawRect(
        const Rect.fromLTWH(20, 39, 4, 2),
        Paint()..color = accent.withValues(alpha: .55),
      );
      canvas.drawRect(
        const Rect.fromLTWH(40, 39, 4, 2),
        Paint()..color = accent.withValues(alpha: .55),
      );
      if (energy > .25) {
        canvas.drawRect(const Rect.fromLTWH(30, 40, 4, 4), inkPaint);
      } else {
        canvas.drawRect(const Rect.fromLTWH(29, 41, 6, 1.5), inkPaint);
      }
    } else {
      // Versão redondinha: corpo macio, bracinhos e brotinho no topo.
      final bodyRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(15, 23, 34, 32),
        const Radius.circular(17),
      );
      canvas.drawRRect(bodyRect, bodyPaint);
      canvas.drawRRect(bodyRect, outline);
      // Pezinhos.
      for (final x in [22.0, 42.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 55), width: 9, height: 5),
          bodyPaint,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 55), width: 9, height: 5),
          outline,
        );
      }
      // Brotinho na cabeça: duas folhinhas na cor do destaque.
      final sprout = Paint()
        ..color = accent
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(28.5, 20), width: 8, height: 5),
        sprout,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(35.5, 20), width: 8, height: 5),
        sprout,
      );
      canvas.drawLine(
        const Offset(32, 24),
        const Offset(32, 20),
        Paint()
          ..color = ink.withValues(alpha: .7)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
      // Barriga clara.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(32, 43), width: 20, height: 15),
        bellyPaint,
      );
      // Bracinhos: o da direita levanta quando está animado.
      final armLift = energy * 4 + (toyT >= 0 ? math.sin(toyT * math.pi) * 5 : 0);
      final armPaint = Paint()
        ..color = body
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(14.5, 42), width: 6.5, height: 9),
        armPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(49.5, 41 - armLift),
          width: 6.5,
          height: 9,
        ),
        armPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(14.5, 42), width: 6.5, height: 9),
        outline,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(49.5, 41 - armLift),
          width: 6.5,
          height: 9,
        ),
        outline,
      );
      // Olhos.
      final blink = _blink();
      for (final x in [25.0, 39.0]) {
        if (blink < .5) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, 35), width: 4.2, height: 5.4),
            inkPaint,
          );
          canvas.drawCircle(
            Offset(x + 1.1, 34),
            1,
            Paint()..color = Colors.white.withValues(alpha: .9),
          );
        } else {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(x, 36), width: 6, height: 4),
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..strokeCap = StrokeCap.round,
          );
        }
      }
      // Bochechas.
      final cheek = Paint()..color = accent.withValues(alpha: .45);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(21.5, 41), width: 5, height: 3),
        cheek,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(42.5, 41), width: 5, height: 3),
        cheek,
      );
      // Boca: carinha feliz quando está animado.
      if (energy > .25) {
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(32, 42), width: 5, height: 4.5),
          inkPaint,
        );
      } else {
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(32, 40), width: 8, height: 6),
          .15 * math.pi,
          .7 * math.pi,
          false,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    canvas.restore();

    // Brinquedo do tema: parado na mão (ou balançando), ou no ar quando
    // o mascote joga para cima e pega de volta.
    double toyX;
    double toyY;
    double toyAngle;
    if (toyT >= 0) {
      final arc = math.sin(toyT * math.pi);
      toyX = 50 + arc * 4;
      toyY = 36 - arc * 26;
      toyAngle = toyT * math.pi * 2;
    } else {
      toyX = 49 + math.sin(time * 1.9) * 1.2;
      toyY = 31 + math.sin(time * 2.3) * 1.2;
      toyAngle = math.sin(time * 1.3) * .18;
    }
    _paintToy(canvas, Offset(toyX, toyY + dy), toyAngle);

    canvas.restore();
  }

  /// 1 = olho aberto; 0 = piscando (bate rápido de vez em quando).
  double _blink() {
    final cycle = (time * .42) % 1;
    if (cycle > .93) return 0;
    return 1;
  }

  void _paintToy(Canvas canvas, Offset at, double angle) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final main = Paint()..color = accent;
    final light = Paint()..color = Color.lerp(accent, Colors.white, .5)!;
    final line = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final edge = Paint()
      ..color = ink.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    switch (toy) {
      case MascotToyShape.star:
        final path = _starPath(8, 3.4);
        canvas.drawPath(path, main);
        canvas.drawPath(path, edge);
      case MascotToyShape.sparkle:
        final path = _starPath(9, 2.6, points: 4);
        canvas.drawPath(path, main);
        canvas.drawCircle(const Offset(5, -5), 1.4, light);
      case MascotToyShape.drop:
        final path = Path()
          ..moveTo(0, -8)
          ..cubicTo(4, -3, 6, 1, 6, 4)
          ..arcToPoint(const Offset(-6, 4), radius: const Radius.circular(6))
          ..cubicTo(-6, 1, -4, -3, 0, -8);
        canvas.drawPath(path, main);
        canvas.drawCircle(const Offset(-2, 3), 1.6, light);
      case MascotToyShape.snow:
        for (var i = 0; i < 3; i++) {
          canvas.save();
          canvas.rotate(i * math.pi / 3);
          canvas.drawLine(const Offset(0, -8), const Offset(0, 8), line);
          canvas.drawLine(const Offset(0, -5), const Offset(2.5, -6.5), line);
          canvas.drawLine(const Offset(0, -5), const Offset(-2.5, -6.5), line);
          canvas.drawLine(const Offset(0, 5), const Offset(2.5, 6.5), line);
          canvas.drawLine(const Offset(0, 5), const Offset(-2.5, 6.5), line);
          canvas.restore();
        }
      case MascotToyShape.leaf:
        final path = Path()
          ..moveTo(-7, 5)
          ..quadraticBezierTo(-6, -6, 7, -6)
          ..quadraticBezierTo(6, 6, -7, 5);
        canvas.drawPath(path, main);
        canvas.drawLine(
          const Offset(-6, 4.5),
          const Offset(5, -4.5),
          Paint()
            ..color = ink.withValues(alpha: .45)
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.round,
        );
      case MascotToyShape.petal:
        final path = Path()
          ..moveTo(0, 8)
          ..cubicTo(-8, 2, -7, -7, 0, -8)
          ..cubicTo(7, -7, 8, 2, 0, 8);
        canvas.drawPath(path, main);
        canvas.drawPath(path, edge);
        canvas.drawCircle(const Offset(-1.5, 0), 1.6, light);
      case MascotToyShape.bubble:
        canvas.drawCircle(Offset.zero, 7, line..strokeWidth = 1.8);
        canvas.drawCircle(const Offset(-2.5, -2.5), 1.8, light);
        canvas.drawCircle(const Offset(6, -6), 1.6, line..strokeWidth = 1.2);
      case MascotToyShape.fish:
        final oval = Rect.fromCenter(center: Offset.zero, width: 14, height: 9);
        canvas.drawOval(oval, main);
        final tail = Path()
          ..moveTo(7, 0)
          ..lineTo(12, -5)
          ..lineTo(12, 5)
          ..close();
        canvas.drawPath(tail, main);
        canvas.drawCircle(const Offset(-3.5, -1), 1.2, Paint()..color = Colors.white);
      case MascotToyShape.ember:
        final path = Path()
          ..moveTo(0, 8)
          ..cubicTo(-8, 7, -7, 1, -3, -3)
          ..quadraticBezierTo(-3, 0, -1, -1)
          ..cubicTo(-2, -6, 2, -8, 3, -9)
          ..cubicTo(2, -4, 7, 0, 6, 5)
          ..cubicTo(5, 8, 2, 8, 0, 8);
        canvas.drawPath(path, main);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 4), width: 4, height: 5),
          light,
        );
      case MascotToyShape.code:
        canvas.drawLine(const Offset(-2, -6), const Offset(-8, 0), line);
        canvas.drawLine(const Offset(-8, 0), const Offset(-2, 6), line);
        canvas.drawLine(const Offset(2, -6), const Offset(8, 0), line);
        canvas.drawLine(const Offset(8, 0), const Offset(2, 6), line);
      case MascotToyShape.pixel:
        final a = Paint()..color = accent;
        final b = Paint()..color = Color.lerp(accent, ink, .35)!;
        canvas.drawRect(const Rect.fromLTWH(-7, -7, 7, 7), a);
        canvas.drawRect(const Rect.fromLTWH(0, -7, 7, 7), b);
        canvas.drawRect(const Rect.fromLTWH(-7, 0, 7, 7), b);
        canvas.drawRect(const Rect.fromLTWH(0, 0, 7, 7), a);
      case MascotToyShape.balloon:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, -2), width: 12, height: 15),
          main,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(-2, -5), width: 3, height: 5),
          light,
        );
        canvas.drawLine(const Offset(0, 6), const Offset(1, 10), line);
      case MascotToyShape.coffee:
        final cup = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7, -3, 11, 10),
          const Radius.circular(2.5),
        );
        canvas.drawRRect(cup, main);
        canvas.drawArc(
          const Rect.fromLTWH(2, -1, 7, 6),
          -math.pi / 2,
          math.pi,
          false,
          line,
        );
        canvas.drawLine(const Offset(-4, -6), const Offset(-3, -8), line);
        canvas.drawLine(const Offset(-1, -6), const Offset(0, -9), line);
      case MascotToyShape.moon:
        final outer = Path()
          ..addOval(Rect.fromCircle(center: Offset.zero, radius: 8));
        final inner = Path()
          ..addOval(Rect.fromCircle(center: const Offset(-4, -1), radius: 7));
        canvas.drawPath(
          Path.combine(PathOperation.difference, outer, inner),
          main,
        );
      case MascotToyShape.sun:
        canvas.drawCircle(Offset.zero, 5, main);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            Offset(math.cos(a) * 7, math.sin(a) * 7),
            Offset(math.cos(a) * 9.5, math.sin(a) * 9.5),
            line,
          );
        }
      case MascotToyShape.heart:
        final path = Path()
          ..moveTo(0, 8)
          ..cubicTo(-10, 0, -8, -8, -1, -5)
          ..cubicTo(0, -4.5, 0, -4.5, 1, -5)
          ..cubicTo(8, -8, 10, 0, 0, 8);
        canvas.drawPath(path, main);
        canvas.drawCircle(const Offset(-3, -3), 1.6, light);
      case MascotToyShape.shell:
        final path = Path()
          ..moveTo(-8, 5)
          ..quadraticBezierTo(-9, -7, 0, -7)
          ..quadraticBezierTo(9, -7, 8, 5)
          ..close();
        canvas.drawPath(path, main);
        for (final x in [-4.0, 0.0, 4.0]) {
          canvas.drawLine(
            Offset(x * .3, -6),
            Offset(x, 4.5),
            Paint()
              ..color = ink.withValues(alpha: .4)
              ..strokeWidth = 1,
          );
        }
      case MascotToyShape.cloud:
        final p = Paint()..color = accent;
        canvas.drawCircle(const Offset(-4, 1), 5, p);
        canvas.drawCircle(const Offset(1, -3), 6, p);
        canvas.drawCircle(const Offset(6, 1), 4.5, p);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(1, 3), width: 16, height: 7),
          p,
        );
    }
    canvas.restore();
  }

  Path _starPath(double outer, double inner, {int points = 5}) {
    final path = Path();
    final total = points * 2;
    for (var i = 0; i < total; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / points;
      final x = math.cos(a) * r;
      final y = math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) =>
      old.toy != toy ||
      old.pixel != pixel ||
      old.time != time ||
      old.energy != energy ||
      old.bounce != bounce ||
      old.toyT != toyT ||
      old.body != body ||
      old.belly != belly ||
      old.accent != accent ||
      old.ink != ink ||
      old.dark != dark;
}
