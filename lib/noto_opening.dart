import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'noto_evolution.dart';
import 'noto_pets.dart';
import 'noto_scenes.dart';
import 'noto_skins.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_transitions.dart';

/// Abertura do app (4.13): a cena do tema, o pet fazendo a brincadeira dele
/// e o nome do Noto entrando no estilo da skin. No fim, a tela inicial
/// aparece pela mesma transição do tema. Um toque pula.

/// Jeito de as letras entrarem.
enum OpeningLetters { rise, drop, pop, type, slide, wave, blink }

OpeningLetters openingLettersFor(NotoSkin skin) => switch (skin.name) {
      'Terminal' ||
      'Código' ||
      'Game Boy' ||
      'Área de Trabalho' ||
      'Quadro-negro' ||
      'Circuito' ||
      'TV de Tubo' ||
      'Constelações' ||
      'Aeroporto' ||
      'Máquina de Escrever' ||
      'Planta Técnica' =>
        OpeningLetters.type,
      'Neon' || 'Espaço' || 'Cidade' || 'Natal' || 'Cinema' ||
      'Eclipse' ||
      'Fliperama' ||
      'Museu' ||
      'Saturno' ||
      'Buraco Negro' ||
      'Tóquio' ||
      'Synthwave' =>
        OpeningLetters.blink,
      'Oceano' ||
      'Praia' ||
      'Aurora Boreal' ||
      'Lavanda' ||
      'Festa Junina' ||
      'Vinil' ||
      'Zen' ||
      'Arco-íris' ||
      'Abissal' ||
      'Farol' ||
      'Carnaval' ||
      'Recife' ||
      'Neblina' ||
      'Cachoeira' ||
      'Soninho' ||
      'Tulipas' ||
      'Submarino' ||
      'Atlântida' ||
      'Pipas' ||
      'Veneza' ||
      'Rio de Janeiro' ||
      'Fadas' ||
      'Sereia' ||
      'Aquarela' =>
        OpeningLetters.wave,
      'Chuva' ||
      'Inverno' ||
      'Outono' ||
      'Sakura' ||
      'Pixelada' ||
      'Gelo' ||
      'Origami' ||
      'Relojoaria' ||
      'Sorveteria' ||
      'Estádio' ||
      'Tempestade' ||
      'Meteoros' ||
      'Ano Novo' ||
      'Cortiça' ||
      'Pizzaria' ||
      'Hamburgueria' ||
      'Colmeia' ||
      'Navio Pirata' ||
      'Furacão' ||
      'Baralho' ||
      'Basquete' ||
      'Piano' ||
      'Rock' ||
      'Polaroid' =>
        OpeningLetters.drop,
      'Bolha' ||
      'Chiclete' ||
      'Limão' ||
      'Pântano' ||
      'Jardim' ||
      'Cogumelos' ||
      'Jurássico' ||
      'Gatinhos' ||
      'Laboratório' ||
      'Padaria' ||
      'Brinquedos' ||
      'Aniversário' ||
      'Piquenique' ||
      'Chá da Tarde' ||
      'Algodão-doce' ||
      'Páscoa' ||
      'Lanternas' ||
      'Pelúcia' ||
      'Melancia' ||
      'Microscópio' ||
      'Marrocos' ||
      'Lavanderia' ||
      'Magia' ||
      'Olaria' ||
      'Circo' ||
      'Azulejo' =>
        OpeningLetters.pop,
      'Brutalista' ||
      'Caderno' ||
      'Grafite' ||
      'Deserto' ||
      'Savana' ||
      'Mapa do Tesouro' ||
      'Trem' ||
      'Faroeste' ||
      'Papel Kraft' ||
      'Tricô' ||
      'Jeans' ||
      'Feira Livre' ||
      'Sushi' ||
      'Churrasco' ||
      'Surfe' ||
      'Marte' ||
      'Egito' ||
      'Sertão' ||
      'Metrô' ||
      'Labirinto' ||
      'Xadrez' ||
      'Skate' ||
      'Corrida' ||
      'Madeira' =>
        OpeningLetters.slide,
      _ => OpeningLetters.rise,
    };

class NotoOpening extends StatefulWidget {
  const NotoOpening({
    super.key,
    required this.store,
    required this.child,
    this.onDone,
    this.force = false,
  });

  final AppStore store;
  final Widget child;
  final VoidCallback? onDone;

  /// Toca mesmo com a abertura desligada (botão "Ver a abertura").
  final bool force;

  @override
  State<NotoOpening> createState() => _NotoOpeningState();
}

class _NotoOpeningState extends State<NotoOpening>
    with SingleTickerProviderStateMixin {
  /// Da entrada até [_reveal] toca a cena; daí ao fim, a tela aparece.
  static const _reveal = .66;

  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });

  /// A skin da abertura não muda no meio (tema por horário, por exemplo).
  late final NotoSkin _skin = NotoSkin.current;
  /// Cores do tema de chegada. As do contexto ainda estão mudando: na
  /// partida o app passa do tema padrão para o escolhido.
  late final ColorScheme _colors =
      notoTheme(widget.store, Brightness.light).colorScheme;
  List<TextPainter>? _letters;
  bool _playing = false;
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _playing = (widget.force || widget.store.openingAnimation) && !still;
    if (_playing) {
      _letters = _layout();
      _run.forward();
    } else if (widget.onDone != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone!());
    }
  }

  List<TextPainter> _layout() {
    // Fontes de pixel são muito largas: entram menores.
    final size = _skin.font == 'PressStart2P' ? 30.0 : 46.0;
    return [
      for (final letter in 'Noto'.split(''))
        TextPainter(
          text: TextSpan(
            text: letter,
            style: TextStyle(
              fontFamily: _skin.font,
              fontSize: size,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: _colors.onSurface,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
  }

  void _finish() {
    if (!mounted || !_playing) return;
    setState(() => _playing = false);
    _disposeLetters();
    widget.onDone?.call();
  }

  void _disposeLetters() {
    for (final painter in _letters ?? const <TextPainter>[]) {
      painter.dispose();
    }
    _letters = null;
  }

  void _skip() {
    if (_run.value < _reveal) _run.forward(from: _reveal);
  }

  @override
  void dispose() {
    _run.dispose();
    _disposeLetters();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_playing)
          Semantics(
            label: 'Abrindo o Noto. Toque para pular.',
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _skip,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: OpeningPainter(
                    skin: _skin,
                    run: _run,
                    revealAt: _reveal,
                    letters: _letters!,
                    surface: _colors.surface,
                    accent: _colors.primary,
                    pixel: widget.store.mascotStyle == 1,
                    stage: widget.store.petStageOf(_skin),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class OpeningPainter extends CustomPainter {
  OpeningPainter({
    required this.skin,
    required this.run,
    required this.revealAt,
    required this.letters,
    required this.surface,
    required this.accent,
    required this.pixel,
    this.stage = 0,
  }) : super(repaint: run);

  final NotoSkin skin;
  final Animation<double> run;
  final double revealAt;
  final List<TextPainter> letters;
  final Color surface;
  final Color accent;
  final bool pixel;
  final int stage;

  @override
  void paint(Canvas canvas, Size size) {
    final intro = (run.value / revealAt).clamp(0.0, 1.0);
    final out = ((run.value - revealAt) / (1 - revealAt)).clamp(0.0, 1.0);
    final area = Offset.zero & size;
    canvas.clipRect(area);
    // A tela inicial aparece pelo buraco com a forma do tema.
    if (out > 0) {
      canvas.saveLayer(
        area,
        Paint()
          ..color = Colors.black
              .withValues(alpha: revealFor(skin) == null ? 1 - out : 1),
      );
    }
    _scene(canvas, size, intro);
    _pet(canvas, size, intro);
    _name(canvas, size, intro);
    if (out <= 0) return;
    final reveal = revealFor(skin);
    if (reveal != null) {
      final path = reveal.shape(size, Curves.easeInOutCubic.transform(out));
      canvas.drawPath(path, Paint()..blendMode = BlendMode.clear);
      if (reveal.edge > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = reveal.edge
            ..strokeJoin = StrokeJoin.round
            ..color = accent.withValues(alpha: (1 - out).clamp(0.0, 1.0)),
        );
      }
    }
    canvas.restore();
    reveal?.front?.call(canvas, size, Curves.easeInOutCubic.transform(out));
  }

  void _scene(Canvas canvas, Size size, double t) {
    canvas.drawRect(Offset.zero & size, Paint()..color = surface);
    final pal = skin.palette;
    if (pal == null || skin.background.scene == SkinScene.none) return;
    SkinScenePainter(
      scene: skin.background.scene,
      // Um pedaço do ciclo, na velocidade normal da cena.
      t: (.3 + t * 1.25 / skin.background.seconds) % 1,
      accent: pal.accent,
      text: pal.text,
      surface: pal.surface,
      raised: pal.raised,
      muted: pal.muted,
    ).paint(canvas, size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = surface.withValues(alpha: .42),
    );
  }

  void _pet(Canvas canvas, Size size, double t) {
    final enter = Curves.easeOutBack.transform((t / .3).clamp(0.0, 1.0));
    final side = math.min(size.shortestSide * .46, 200.0);
    canvas.save();
    canvas.translate(size.width / 2, size.height * .47);
    canvas.scale(enter.clamp(0.0, 1.2));
    canvas.translate(-side / 2, -side * .8);
    paintPet(
      canvas,
      Size.square(side),
      pet: petFor(skin),
      pixel: pixel,
      time: .6 + t * 1.6,
      energy: .5,
      bounce: 0,
      action: t < .22 ? -1 : math.min((t - .22) / .76, 1),
      sleep: 0,
      dark: skin.palette?.dark ?? false,
      form: stage > 0 ? petFormOf(skin, stage) : null,
    );
    canvas.restore();
  }

  void _name(Canvas canvas, Size size, double t) {
    final mode = openingLettersFor(skin);
    final total = letters.fold<double>(0, (sum, l) => sum + l.width);
    var x = (size.width - total) / 2;
    final y = size.height * .56;
    for (var i = 0; i < letters.length; i++) {
      final letter = letters[i];
      final k = ((t - .16 - i * .09) / .3).clamp(0.0, 1.0);
      final ease = Curves.easeOutCubic.transform(k);
      if (k > 0) {
        var dx = 0.0, dy = 0.0, scale = 1.0, alpha = ease;
        switch (mode) {
          case OpeningLetters.rise:
            dy = (1 - ease) * 34;
          case OpeningLetters.drop:
            dy = (Curves.bounceOut.transform(k) - 1) * 90;
          case OpeningLetters.pop:
            scale = Curves.elasticOut.transform(k);
          case OpeningLetters.type:
            alpha = 1;
          case OpeningLetters.slide:
            dx = (1 - ease) * (i.isEven ? -120 : 120);
          case OpeningLetters.wave:
            dy = (1 - ease) * 26 + math.sin(t * 10 - i * .9) * 5;
          case OpeningLetters.blink:
            // Uma piscada suave antes de firmar, sem luz estourando.
            alpha = k < .3 ? .55 : (k < .5 ? .25 : 1);
        }
        final center = Offset(
          x + letter.width / 2 + dx,
          y + letter.height / 2 + dy,
        );
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(scale);
        final box = Offset(-letter.width / 2, -letter.height / 2);
        final faded = alpha < 1;
        if (faded) {
          canvas.saveLayer(
            box & letter.size,
            Paint()..color = Colors.black.withValues(alpha: alpha),
          );
        }
        letter.paint(canvas, box);
        if (faded) canvas.restore();
        canvas.restore();
      }
      x += letter.width;
    }
    // Cursor de quem digita, ou um traço que se desenha embaixo do nome.
    final paint = Paint()..color = accent;
    final height = letters.first.height;
    if (mode == OpeningLetters.type) {
      final typed = ((t - .16) / .09).floor().clamp(0, letters.length);
      final at = (size.width - total) / 2 +
          letters.take(typed).fold<double>(0, (sum, l) => sum + l.width);
      if (t < .5 || (t * 8).floor().isEven) {
        canvas.drawRect(
            Rect.fromLTWH(at + 5, y + height * .2, 12, height * .62), paint);
      }
    } else {
      final w = total * .7 * ((t - .5) / .35).clamp(0.0, 1.0);
      if (w > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(size.width / 2, y + height + 8),
              width: w,
              height: 5,
            ),
            Radius.circular(3 * skin.radius),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(OpeningPainter old) =>
      old.skin != skin || old.surface != surface || old.accent != accent;
}
