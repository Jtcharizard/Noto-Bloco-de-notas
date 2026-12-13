import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'noto_skins.dart';

/// Avisa a camada de desenho que uma letra foi escrita.
class TypingFxController extends ChangeNotifier {
  void pulse() => notifyListeners();
}

/// Acha o campo editável dentro de um campo de texto (para saber onde
/// fica o cursor).
RenderEditable? findEditableIn(RenderObject? node) {
  if (node == null) return null;
  if (node is RenderEditable) return node;
  RenderEditable? found;
  node.visitChildren((child) {
    found ??= findEditableIn(child);
  });
  return found;
}

/// Como a marca de escrita de cada skin é desenhada.
enum WritingFxShape {
  /// Onda suave, para skins leves.
  wave,

  /// Blocos de pixel, para skins de videogame.
  pixel,

  /// Blocos em tons de LCD verde (Game Boy).
  lcd,

  /// Cursor de bloco e varredura de tela, como um terminal.
  terminal,

  /// Tubo brilhante com halo, para skins neon.
  neon,

  /// Barra carimbada com sombra dura, para skins brutalistas.
  stamp,

  /// Traço de tinta que engrossa e afina, para skins de papel.
  ink,

  /// Bolha macia que estica e encolhe.
  blob,

  /// Linha em zigue-zague.
  zigzag,

  /// Cantoneira de código.
  bracket,

  /// Pinguinhos de chuva, para a skin Chuva.
  rain,
}

class WritingFxStyle {
  const WritingFxStyle(
    this.shape,
    this.main, {
    this.second,
    this.glow = 0,
    this.weight = 1,
    this.steps = 0,
    this.shadow,
  });

  final WritingFxShape shape;
  final Color main;
  final Color? second;

  /// Desfoque do brilho. 0 = sem brilho.
  final double glow;

  /// Espessura do traço (multiplicador).
  final double weight;

  /// Quadros da animação em blocos (0 = suave).
  final int steps;

  /// Cor da sombra dura.
  final Color? shadow;
}

/// A marca de escrita de cada skin. Cada uma segue o estilo da sua skin.
WritingFxStyle writingFxStyleFor(NotoSkin skin, ColorScheme cs) {
  final accent = cs.primary;
  final second = cs.tertiary;
  switch (skin.name) {
    case 'Pixelada':
      return WritingFxStyle(
        WritingFxShape.pixel,
        accent,
        second: second,
        weight: 1.1,
        steps: 5,
      );
    case 'Game Boy':
      return WritingFxStyle(
        WritingFxShape.lcd,
        const Color(0xFF0F380F),
        second: const Color(0xFF306230),
        weight: 1.2,
        steps: 6,
      );
    case 'Terminal':
      return WritingFxStyle(
        WritingFxShape.terminal,
        const Color(0xFF39FF14),
        second: const Color(0xFF7CFC7C),
        weight: 1,
      );
    case 'Código':
      return WritingFxStyle(
        WritingFxShape.bracket,
        accent,
        second: second,
        weight: 1,
      );
    case 'Grafite':
      return WritingFxStyle(
        WritingFxShape.bracket,
        accent,
        second: cs.outline,
        weight: .8,
      );
    case 'Brutalista':
      return WritingFxStyle(
        WritingFxShape.stamp,
        const Color(0xFF111111),
        second: const Color(0xFFFFD400),
        shadow: const Color(0xFF111111),
        weight: 1.3,
      );
    case 'Quadrinhos':
      return WritingFxStyle(
        WritingFxShape.stamp,
        accent,
        second: const Color(0xFF111111),
        shadow: const Color(0xFF111111),
        weight: 1.4,
      );
    case 'Abóbora':
      return WritingFxStyle(
        WritingFxShape.zigzag,
        accent,
        second: second,
        weight: 1.1,
      );
    case 'Caderno':
    case 'Café':
    case 'Deserto':
    case 'Sakura':
    case 'Vinho':
    case 'Floresta':
    case 'Inverno':
    case 'Praia':
    case 'Outono':
      return WritingFxStyle(
        WritingFxShape.ink,
        accent,
        second: second,
        weight: 1.1,
      );
    case 'Neon':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: second,
        glow: 14,
      );
    case 'Vulcão':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFFFFD08A),
        glow: 16,
      );
    case 'Aurora Boreal':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFF9D4EDD),
        glow: 12,
      );
    case 'Pântano':
      return WritingFxStyle(
        WritingFxShape.neon,
        const Color(0xFFC1FF72),
        second: accent,
        glow: 10,
      );
    case 'Noite Estrelada':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: second,
        glow: 9,
      );
    case 'Oceano':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFF7FE8FF),
        glow: 9,
      );
    case 'Espaço':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFFE8ECFF),
        glow: 11,
      );
    case 'Cidade':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFFFF8C42),
        glow: 8,
      );
    case 'Chuva':
      return WritingFxStyle(
        WritingFxShape.rain,
        accent,
        second: const Color(0xFFE6F1FA),
        weight: .9,
      );
    case 'Balões':
      return WritingFxStyle(
        WritingFxShape.blob,
        accent,
        second: second,
        weight: 1,
      );
    case 'Bolha':
    case 'Chiclete':
    case 'Lavanda':
    case 'Menta':
    case 'Gelo':
    case 'Limão':
    case 'Uva':
      return WritingFxStyle(
        WritingFxShape.blob,
        accent,
        second: second,
        weight: 1,
      );
    case 'Pôr do Sol':
      return WritingFxStyle(
        WritingFxShape.wave,
        accent,
        second: const Color(0xFFFFB4A2),
        glow: 7,
      );
    case 'Cereja':
      return WritingFxStyle(
        WritingFxShape.wave,
        accent,
        second: const Color(0xFFFFC2CD),
        glow: 6,
      );
    case 'Meia-noite':
      return WritingFxStyle(
        WritingFxShape.wave,
        accent,
        second: second,
        glow: 7,
      );
    default:
      return WritingFxStyle(
        WritingFxShape.wave,
        accent,
        second: second,
        glow: 6,
      );
  }
}

/// Desenha, a cada letra escrita, uma marca no estilo da skin em uso.
/// Fica atrás do texto e não pega toques.
class WritingFxOverlay extends StatefulWidget {
  const WritingFxOverlay({
    super.key,
    required this.controller,
    required this.caret,
    required this.fontSize,
    required this.skin,
  });

  final TypingFxController controller;

  /// Retângulo do cursor em coordenadas da tela. null = sem cursor agora.
  final Rect? Function() caret;

  final double fontSize;

  /// Skin da nota: define o desenho da marca.
  final NotoSkin skin;

  @override
  State<WritingFxOverlay> createState() => _WritingFxOverlayState();
}

class _WritingFxOverlayState extends State<WritingFxOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  Rect? _caret;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPulse);
  }

  @override
  void didUpdateWidget(WritingFxOverlay old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onPulse);
      widget.controller.addListener(_onPulse);
    }
  }

  void _onPulse() {
    if (!mounted) return;
    final next = widget.caret();
    if (next != null) _caret = next;
    _anim.forward(from: 0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPulse);
    _anim.dispose();
    super.dispose();
  }

  Rect? _localCaret() {
    final box = context.findRenderObject() as RenderBox?;
    final rect = _caret;
    if (box == null || !box.hasSize || rect == null) return null;
    final topLeft = box.globalToLocal(rect.topLeft);
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, rect.width, rect.height);
  }

  @override
  Widget build(BuildContext context) {
    final style = writingFxStyleFor(
      widget.skin,
      Theme.of(context).colorScheme,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => CustomPaint(
          size: Size.infinite,
          painter: _WritingFxPainter(
            style: style,
            t: _anim.value,
            caret: _localCaret(),
            fontSize: widget.fontSize,
          ),
        ),
      ),
    );
  }
}

class _WritingFxPainter extends CustomPainter {
  _WritingFxPainter({
    required this.style,
    required this.t,
    required this.caret,
    required this.fontSize,
  });

  final WritingFxStyle style;
  final double t;
  final Rect? caret;
  final double fontSize;

  @override
  void paint(Canvas canvas, Size size) {
    final caret = this.caret;
    if (caret == null || t <= 0 || t >= 1) return;
    final s = (fontSize / 16).clamp(.8, 2.2);
    final grow = Curves.easeOutCubic.transform((t / .45).clamp(0.0, 1.0));
    final fade = t < .55 ? 1.0 : (1 - (t - .55) / .45).clamp(0.0, 1.0);
    final steps = style.steps > 0
        ? ((grow * style.steps).ceil() / style.steps).clamp(0.0, 1.0)
        : grow;
    final alpha = fade * (style.shape == WritingFxShape.terminal
        ? .7 + .3 * math.sin(t * math.pi * 6).abs()
        : 1);
    canvas.save();
    canvas.translate(caret.left, caret.bottom);
    switch (style.shape) {
      case WritingFxShape.wave:
        _wave(canvas, s, grow, alpha);
      case WritingFxShape.pixel:
        _pixel(canvas, s, steps, alpha);
      case WritingFxShape.lcd:
        _lcd(canvas, s, steps, alpha);
      case WritingFxShape.terminal:
        _terminal(canvas, size, s, alpha, t, caret.left);
      case WritingFxShape.neon:
        _neon(canvas, s, grow, alpha);
      case WritingFxShape.stamp:
        _stamp(canvas, s, grow, alpha);
      case WritingFxShape.ink:
        _ink(canvas, s, grow, alpha);
      case WritingFxShape.blob:
        _blob(canvas, s, grow, alpha);
      case WritingFxShape.zigzag:
        _zigzag(canvas, s, grow, alpha);
      case WritingFxShape.bracket:
        _bracket(canvas, s, grow, alpha);
      case WritingFxShape.rain:
        _rain(canvas, s, grow, alpha);
    }
    canvas.restore();
  }

  Paint _paint(Color color, double width, double alpha, {double glow = 0}) {
    final paint = Paint()
      ..color = color.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (glow > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, glow);
    }
    return paint;
  }

  void _wave(Canvas canvas, double s, double grow, double alpha) {
    final len = (30 + 20 * grow) * s;
    final base = 6 * s;
    final amp = 2.6 * s * (1 - .5 * t);
    final path = Path()..moveTo(0, base);
    final half = len / 4;
    for (var i = 0; i < 4; i++) {
      final dir = i.isEven ? -1.0 : 1.0;
      path.quadraticBezierTo(
        half * i + half / 2,
        base + dir * amp,
        half * (i + 1),
        base,
      );
    }
    if (style.glow > 0) {
      canvas.drawPath(
        path,
        _paint(style.main, 4.5 * s, alpha * .35, glow: style.glow * s),
      );
    }
    canvas.drawPath(path, _paint(style.main, 2.2 * s * style.weight, alpha));
  }

  void _pixel(Canvas canvas, double s, double steps, double alpha) {
    final cell = 4.4 * s;
    const count = 5;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > steps) break;
      final paint = Paint()
        ..color = (i.isEven ? style.main : (style.second ?? style.main))
            .withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(i * cell * 1.5, 4 * s + (i.isEven ? 0 : cell), cell, cell),
        paint,
      );
    }
  }

  void _lcd(Canvas canvas, double s, double steps, double alpha) {
    final cell = 4.6 * s;
    const count = 5;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > steps) break;
      final paint = Paint()
        ..color = (i.isEven ? style.main : (style.second ?? style.main))
            .withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(
          i * cell * 1.45,
          4 * s + (i % 3) * s * .9,
          cell,
          cell * .85,
        ),
        paint,
      );
    }
  }

  void _terminal(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    double t,
    double caretLeft,
  ) {
    final paint = Paint()
      ..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 3 * s, 8 * s, 3.2 * s), paint);
    final scan = Paint()
      ..color = (style.second ?? style.main).withValues(alpha: alpha * .35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(-caretLeft, 4 * s),
      Offset(size.width - caretLeft, 4 * s),
      scan,
    );
    final cursor = Paint()
      ..color = style.main.withValues(alpha: alpha * .5)
      ..strokeWidth = 1.4 * s;
    canvas.drawLine(
      Offset(10 * s, 2 * s - 6 * s * (1 - t)),
      Offset(10 * s, 9 * s),
      cursor,
    );
  }

  void _neon(Canvas canvas, double s, double grow, double alpha) {
    final len = (32 + 24 * grow) * s;
    final path = Path()
      ..moveTo(0, 6 * s)
      ..quadraticBezierTo(len / 2, 6 * s - 5 * s * (1 - t), len, 6 * s);
    final flicker = .75 + .25 * math.sin(t * math.pi * 8).abs();
    canvas.drawPath(
      path,
      _paint(
        style.main,
        7 * s * style.weight,
        alpha * .55 * flicker,
        glow: style.glow,
      ),
    );
    canvas.drawPath(
      path,
      _paint(style.main, 2.2 * s * style.weight, alpha * flicker),
    );
    if (style.second != null) {
      final dot = Paint()
        ..color = style.second!.withValues(alpha: alpha * .9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(len, 6 * s), 2.6 * s, dot);
    }
  }

  void _stamp(Canvas canvas, double s, double grow, double alpha) {
    final w = 34 * s * (.4 + .6 * grow);
    final rect = Rect.fromLTWH(-3 * s, 3 * s, w, 5 * s);
    final shadow = style.shadow ?? style.second;
    if (shadow != null) {
      canvas.drawRect(
        rect.shift(Offset(3 * s, 3 * s)),
        Paint()..color = shadow.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
    canvas.drawRect(
      rect,
      Paint()..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
    if (style.second != null && style.second != shadow) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.bottom - 1.8 * s, w, 1.4 * s),
        Paint()..color = style.second!.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  void _ink(Canvas canvas, double s, double grow, double alpha) {
    final len = (26 + 26 * grow) * s;
    final center = 6 * s;
    final path = Path()
      ..moveTo(0, center)
      ..cubicTo(
        len * .3,
        center - 3 * s,
        len * .7,
        center + 2.4 * s,
        len,
        center - 1.2 * s,
      );
    final paint = _paint(style.main, 2.8 * s * style.weight, alpha * .85);
    paint.strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
    final head = Paint()
      ..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(len, center - 1.2 * s), 1.7 * s, head);
  }

  void _blob(Canvas canvas, double s, double grow, double alpha) {
    final wobble = math.sin(t * math.pi * 3);
    final rx = (12 + 10 * grow) * s;
    final ry = (5.2 + 1.2 * wobble) * s;
    final center = Offset(rx * .75, 6.5 * s);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
      Paint()
        ..color = style.main.withValues(alpha: alpha * .55)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 1.5, height: ry * .8),
      Paint()
        ..color = (style.second ?? style.main).withValues(alpha: alpha * .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * s,
    );
  }

  void _zigzag(Canvas canvas, double s, double grow, double alpha) {
    const count = 5;
    final step = 7 * s;
    final len = count * step * (.4 + .6 * grow);
    final path = Path()..moveTo(0, 6 * s);
    for (var i = 1; i <= count; i++) {
      path.lineTo(
        math.min(i * step, len),
        6 * s + (i.isEven ? 3.2 : -1.2) * s,
      );
    }
    canvas.drawPath(path, _paint(style.main, 2.2 * s * style.weight, alpha));
  }

  void _bracket(Canvas canvas, double s, double grow, double alpha) {
    final len = (10 + 10 * grow) * s;
    final path = Path()
      ..moveTo(0, -3 * s)
      ..lineTo(0, 8 * s)
      ..lineTo(len, 8 * s);
    if (style.glow > 0) {
      canvas.drawPath(
        path,
        _paint(style.main, 3 * s, alpha * .4, glow: style.glow * s),
      );
    }
    canvas.drawPath(path, _paint(style.main, 2 * s * style.weight, alpha));
    if (style.second != null) {
      canvas.drawLine(
        Offset(len + 2 * s, -3 * s),
        Offset(len + 2 * s, 8 * s),
        _paint(style.second!, 1.4 * s, alpha * .6),
      );
    }
  }

  void _rain(Canvas canvas, double s, double grow, double alpha) {
    const count = 4;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > grow) break;
      final x = (5 + i * 6) * s;
      final drop = 4 * s * (1 - (t - i * .06).clamp(0.0, 1.0));
      canvas.drawLine(
        Offset(x, 2 * s + drop),
        Offset(x, 9 * s + drop),
        _paint(
          i.isEven ? style.main : (style.second ?? style.main),
          1.8 * s * style.weight,
          alpha,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_WritingFxPainter old) =>
      old.t != t || old.caret != caret || old.style != style;
}
