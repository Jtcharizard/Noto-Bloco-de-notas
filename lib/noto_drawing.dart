import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

/// Um traço do desenho: pontos, cor, espessura e se é borracha.
class _Stroke {
  _Stroke({
    required this.points,
    required this.color,
    required this.width,
    required this.eraser,
  });

  final List<Offset> points;
  final Color color;
  final double width;
  final bool eraser;
}

class _DrawingPainter extends CustomPainter {
  _DrawingPainter({
    required this.strokes,
    required this.current,
    this.background,
  });

  final List<_Stroke> strokes;
  final _Stroke? current;
  final ui.Image? background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );
    if (background != null) {
      canvas.drawImageRect(
        background!,
        Rect.fromLTWH(
          0,
          0,
          background!.width.toDouble(),
          background!.height.toDouble(),
        ),
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint(),
      );
    }
    for (final stroke in [...strokes, if (current != null) current!]) {
      _paintStroke(canvas, stroke);
    }
  }

  void _paintStroke(Canvas canvas, _Stroke stroke) {
    if (stroke.points.isEmpty) return;
    // A borracha pinta de branco por cima (o desenho vive sobre fundo branco).
    final paint = Paint()
      ..color = stroke.eraser ? Colors.white : stroke.color
      ..strokeWidth = stroke.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    if (stroke.points.length == 1) {
      canvas.drawCircle(
        stroke.points.first,
        stroke.width / 2,
        paint..style = PaintingStyle.fill,
      );
      return;
    }
    final path = Path()
      ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
    for (var i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter old) => true;
}

/// Tela de desenho à mão livre: traços com o dedo, cores, espessura,
/// borracha, desfazer e limpar tudo. Ao salvar, o desenho vira uma imagem
/// PNG guardada no aparelho e devolvida como caminho de arquivo.
/// Devolve null quando sai sem salvar, '' quando o desenho foi apagado.
class DrawingPage extends StatefulWidget {
  const DrawingPage({
    super.key,
    required this.noteId,
    this.existingPath,
    required this.accent,
  });

  final String noteId;
  final String? existingPath;
  final Color accent;

  @override
  State<DrawingPage> createState() => _DrawingPageState();
}

class _DrawingPageState extends State<DrawingPage> {
  final _boundaryKey = GlobalKey();
  final List<_Stroke> _strokes = [];
  _Stroke? _current;
  Color _color = Colors.black;
  double _width = 6;
  bool _eraser = false;
  ui.Image? _background;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadBackground();
  }

  Future<void> _loadBackground() async {
    final path = widget.existingPath;
    if (path == null || path.isEmpty) return;
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      if (mounted) setState(() => _background = image);
    } catch (_) {
      /* Desenho antigo corrompido: começa em branco mesmo assim. */
    }
  }

  void _startStroke(Offset point) {
    setState(() {
      _current = _Stroke(
        points: [point],
        color: _color,
        width: _width,
        eraser: _eraser,
      );
    });
  }

  void _addPoint(Offset point) {
    final current = _current;
    if (current == null) return;
    setState(() => current.points.add(point));
  }

  void _endStroke() {
    final current = _current;
    if (current == null) return;
    setState(() {
      _strokes.add(current);
      _current = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_strokes.isEmpty && _background == null) {
      if (mounted) Navigator.pop(context);
      return;
    }
    setState(() => _saving = true);
    try {
      final boundary =
          _boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw const FormatException('Sem imagem');
      final dir = await getApplicationDocumentsDirectory();
      final path =
          '${dir.path}/noto_drawing_${widget.noteId}_${DateTime.now().microsecondsSinceEpoch}.png';
      await File(path).writeAsBytes(bytes.buffer.asUint8List());
      if (mounted) Navigator.pop(context, path);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: const Duration(seconds: 2), content: Text('Não deu para salvar o desenho.')),
        );
      }
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpar o desenho?'),
        content: const Text('Apaga todos os traços desta tela.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() {
        _strokes.clear();
        _current = null;
        _background = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final colors = <(String, Color)>[
      ('Preto', Colors.black),
      ('Vermelho', const Color(0xFFEF4444)),
      ('Azul', const Color(0xFF2563EB)),
      ('Verde', const Color(0xFF16A34A)),
      ('Cor de destaque', widget.accent),
      ('Branco', Colors.white),
    ];
    final widths = <(String, double)>[
      ('Fina', 3),
      ('Média', 6),
      ('Grossa', 12),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Desenhar'),
        actions: [
          IconButton(
            tooltip: 'Desfazer último traço',
            icon: const Icon(Icons.undo_rounded),
            onPressed: _strokes.isEmpty
                ? null
                : () => setState(() => _strokes.removeLast()),
          ),
          IconButton(
            tooltip: 'Limpar tudo',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _strokes.isEmpty && _background == null
                ? null
                : _clearAll,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: cs.surfaceContainerLowest,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (details) => _startStroke(details.localPosition),
                onPanUpdate: (details) => _addPoint(details.localPosition),
                onPanEnd: (_) => _endStroke(),
                onPanCancel: _endStroke,
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: CustomPaint(
                    painter: _DrawingPainter(
                      strokes: _strokes,
                      current: _current,
                      background: _background,
                    ),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
          ),
          Material(
            color: cs.surfaceContainer,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        for (final (label, color) in colors)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Tooltip(
                              message: label,
                              child: GestureDetector(
                                onTap: () => setState(() {
                                  _color = color;
                                  _eraser = false;
                                }),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _color == color && !_eraser
                                          ? cs.primary
                                          : cs.outlineVariant,
                                      width: _color == color && !_eraser
                                          ? 3
                                          : 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Borracha',
                          icon: const Icon(Icons.cleaning_services_outlined),
                          color: _eraser ? cs.primary : null,
                          onPressed: () =>
                              setState(() => _eraser = !_eraser),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final (label, width) in widths)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: _width == width,
                              onSelected: (_) => setState(() {
                                _width = width;
                                _eraser = false;
                              }),
                            ),
                          ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(_saving ? 'Salvando...' : 'Salvar'),
                        ),
                      ],
                    ),
                    if (widget.existingPath != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pop(context, ''),
                          child: const Text('Apagar desenho da nota'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
