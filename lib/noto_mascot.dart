import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'noto_evolution.dart';
import 'noto_pets.dart';
import 'noto_skins.dart';

/// Pet do tema no canto do editor (4.12; na 4.11 era um mascote só, igual
/// em toda skin). O bicho, o desenho e a brincadeira de cada tema estão em
/// noto_pets.dart; aqui fica só o relógio da animação.
///
/// Ele se anima enquanto você digita e, a cada poucas letras ou num toque,
/// faz a brincadeira do tema. Sem escrita por alguns segundos ele dorme e
/// o relógio para: parado, não gasta bateria. Com "movimento reduzido"
/// ligado no sistema, fica quieto numa pose só.

/// Estilos do pet: redondinho e pixelado.
const mascotStyleNames = ['Redondinho', 'Pixelado'];

class NotoMascot extends StatefulWidget {
  const NotoMascot({
    super.key,
    required this.skin,
    this.typing,
    this.style = 0,
    this.size = 76,
    this.name,
    this.onRename,
    this.called,
    this.greets = false,
    this.stage = 0,
    this.cheer,
  });

  /// Forma da evolução, de 0 a 3. Subir de forma dá uma festinha.
  final int stage;

  /// Avisa que algo bom aconteceu (hábito marcado): o pet brinca.
  final Listenable? cheer;

  /// Avisa que o nome do pet foi escrito na nota.
  final Listenable? called;

  /// Já aparece brincando, sem esperar o toque.
  final bool greets;

  /// Relógio do pet; os testes trocam.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Nome do pet, que aparece num balão quando alguém toca nele.
  final String? name;

  /// Segurar o pet troca o nome.
  final VoidCallback? onRename;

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
  double _quiet = 0;

  /// Progresso da brincadeira do tema (-1 = sem brincar).
  double _action = -1;

  /// Espera entre uma brincadeira e outra.
  double _cooldown = 0;

  /// Sono (0 acordado, 1 dormindo).
  double _sleep = 0;

  int _pulses = 0;

  /// O que o balão diz, por dois segundos depois do toque.
  String? _says;

  /// Toques seguidos: muitos viram carinho, com corações.
  int _taps = 0;
  int _hearts = 0;

  /// Evoluções vistas nesta tela: cada uma solta estrelas.
  int _grown = 0;
  Timer? _nameTimer;
  bool _reduceMotion = false;

  static const _quietLimit = 4.0;
  static const _sleepSeconds = .8;

  @override
  void initState() {
    super.initState();
    widget.typing?.addListener(_onTyping);
    widget.called?.addListener(_onCalled);
    widget.cheer?.addListener(_play);
    if (widget.greets) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _play();
      });
    }
  }

  @override
  void didUpdateWidget(NotoMascot old) {
    super.didUpdateWidget(old);
    if (old.typing != widget.typing) {
      old.typing?.removeListener(_onTyping);
      widget.typing?.addListener(_onTyping);
    }
    if (old.called != widget.called) {
      old.called?.removeListener(_onCalled);
      widget.called?.addListener(_onCalled);
    }
    if (old.cheer != widget.cheer) {
      old.cheer?.removeListener(_play);
      widget.cheer?.addListener(_play);
    }
    if (old.skin.name == widget.skin.name && widget.stage > old.stage) {
      _grown++;
      // Depois do quadro: aqui o widget ainda está sendo montado.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _say('Evoluí!', seconds: 4);
        _play();
      });
    }
  }

  void _onTap() {
    _taps++;
    final late = NotoMascot.clock().hour < 5;
    if (_taps == 8) {
      _hearts++;
      _say('Que carinho bom!');
    } else if (_taps == 3 && late) {
      _say('Ainda acordado?');
    } else if (widget.name != null) {
      _say(widget.name!);
    }
    _play();
  }

  void _onCalled() {
    _say('Me chamou?');
    _play();
  }

  void _say(String text, {int seconds = 2}) {
    _nameTimer?.cancel();
    _nameTimer = Timer(Duration(seconds: seconds), () {
      _taps = 0;
      if (mounted) setState(() => _says = null);
    });
    setState(() => _says = text);
  }

  @override
  void dispose() {
    _nameTimer?.cancel();
    widget.typing?.removeListener(_onTyping);
    widget.called?.removeListener(_onCalled);
    widget.cheer?.removeListener(_play);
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
    // Letra no meio do pulo não recomeça o pulo: o pet não treme.
    if (_bounce < .15) _bounce = 1;
    _quiet = 0;
    if (_action < 0 && _cooldown <= 0 && _pulses % 4 == 0) _startPlay();
    if (_reduceMotion) {
      setState(() {});
      return;
    }
    _wake();
  }

  void _startPlay() {
    _action = 0;
    _cooldown = petFor(widget.skin).seconds + 2.5;
  }

  void _play() {
    _quiet = 0;
    // Toque no meio da brincadeira deixa ela terminar.
    if (_action < 0 && !_reduceMotion) {
      _bounce = 1;
      _startPlay();
    }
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
    _time += dt * (1 + _energy * .5);
    _quiet += dt;
    _energy = math.max(0, _energy - dt * .8);
    if (_bounce > 0) _bounce = math.max(0, _bounce - dt * 2.8);
    if (_action >= 0) {
      _action += dt / petFor(widget.skin).seconds;
      if (_action >= 1) _action = -1;
    }
    if (_cooldown > 0) _cooldown = math.max(0, _cooldown - dt);
    final tired =
        _quiet > _quietLimit && _bounce == 0 && _action < 0 && _energy == 0;
    // Adormece devagar e acorda depressa.
    _sleep = tired
        ? math.min(1, _sleep + dt / _sleepSeconds)
        : math.max(0, _sleep - dt * 6);
    if (!mounted) return;
    if (tired && _sleep == 1) {
      _ticker.stop();
      setState(() {});
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pet = petFor(widget.skin);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _reduceMotion = reduce;
    if (reduce && _ticker.isActive) _ticker.stop();
    return Semantics(
      label:
          '${widget.name == null ? '' : '${widget.name}, '}${pet.name}, pet do tema ${widget.skin.name}'
          '${widget.stage > 0 ? ', forma ${petStageNames[widget.stage]}' : ''}: ${pet.play}',
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        onLongPress: widget.onRename,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topRight,
          children: [
            if (_grown > 0 && !reduce)
              Positioned.fill(
                child: IgnorePointer(child: _GrowBurst(key: ValueKey(_grown))),
              ),
            if (_hearts > 0 && !reduce)
              Positioned.fill(
                child:
                    IgnorePointer(child: _HeartBurst(key: ValueKey(_hearts))),
              ),
            if (_says != null)
              Positioned(
                bottom: widget.size + 2,
                right: 4,
                // O nome já está no rótulo do pet; o resto o leitor anuncia.
                child: _says == widget.name
                    ? ExcludeSemantics(child: _bubble(context, _says!))
                    : Semantics(
                        container: true,
                        liveRegion: true,
                        child: _bubble(context, _says!),
                      ),
              ),
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: RepaintBoundary(
                  child: CustomPaint(
                painter: _MascotPainter(
                  pet: pet,
                  pixel: widget.style == 1,
                  time: reduce ? 0 : _time,
                  energy: reduce ? 0 : _energy,
                  bounce: reduce ? 0 : _bounce,
                  action: reduce ? -1 : _action,
                  sleep: reduce ? 0 : _sleep,
                  dark: Theme.of(context).brightness == Brightness.dark,
                  form: widget.stage > 0
                      ? petFormOf(widget.skin, widget.stage)
                      : null,
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context, String text) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cs.inverseSurface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          color: cs.onInverseSurface,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Estrelas que se abrem quando o pet evolui.
class _GrowBurst extends StatelessWidget {
  const _GrowBurst({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOutCubic,
        builder: (_, t, __) => t == 1
            ? const SizedBox()
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < 10; i++)
                    Align(
                      alignment: Alignment(
                        math.cos(i * math.pi / 5 + t) * (.3 + t * 1.5),
                        math.sin(i * math.pi / 5 + t) * (.3 + t * 1.5),
                      ),
                      child: Opacity(
                        opacity: 1 - t,
                        child: Icon(
                          Icons.star_rounded,
                          size: i.isEven ? 20 : 14,
                          color: i.isEven ? const Color(0xFFFFCF4A) : const Color(0xFFFF9EC4),
                        ),
                      ),
                    ),
                ],
              ),
      );
}

/// Corações que sobem quando o pet ganha bastante carinho.
class _HeartBurst extends StatelessWidget {
  const _HeartBurst({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1500),
        builder: (_, t, __) => t == 1
            ? const SizedBox()
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < 5; i++)
                    Align(
                      alignment: Alignment(
                        -.8 + i * .4 + math.sin(t * 5 + i) * .12,
                        .1 - t * (1.6 + i % 3 * .45),
                      ),
                      child: Opacity(
                        opacity: (1 - t) * (t * 8).clamp(0.0, 1.0),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 13.0 + i % 3 * 4,
                          color: const Color(0xFFFF5C8A),
                        ),
                      ),
                    ),
                ],
              ),
      );
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.pet,
    required this.pixel,
    required this.time,
    required this.energy,
    required this.bounce,
    required this.action,
    required this.sleep,
    required this.dark,
    this.form,
  });

  final NotoPet pet;
  final bool pixel;
  final double time;
  final double energy;
  final double bounce;
  final double action;
  final double sleep;
  final bool dark;
  final PetForm? form;

  @override
  void paint(Canvas canvas, Size size) => paintPet(
        canvas,
        size,
        pet: pet,
        pixel: pixel,
        time: time,
        energy: energy,
        bounce: bounce,
        action: action,
        sleep: sleep,
        dark: dark,
        form: form,
      );

  @override
  bool shouldRepaint(covariant _MascotPainter old) =>
      old.pet != pet ||
      old.pixel != pixel ||
      old.time != time ||
      old.energy != energy ||
      old.bounce != bounce ||
      old.action != action ||
      old.sleep != sleep ||
      old.dark != dark ||
      old.form != form;
}
