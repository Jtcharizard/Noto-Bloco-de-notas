import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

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
  });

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

  /// Balão com o nome, por dois segundos depois do toque.
  bool _saysName = false;
  Timer? _nameTimer;
  bool _reduceMotion = false;

  static const _quietLimit = 4.0;
  static const _sleepSeconds = .8;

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

  void _onTap() {
    if (widget.name != null) {
      _nameTimer?.cancel();
      _nameTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saysName = false);
      });
      setState(() => _saysName = true);
    }
    _play();
  }

  @override
  void dispose() {
    _nameTimer?.cancel();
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
      label: '${widget.name == null ? '' : '${widget.name}, '}${pet.name}, pet do tema ${widget.skin.name}: ${pet.play}',
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        onLongPress: widget.onRename,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topRight,
          children: [
            if (_saysName)
              Positioned(
                bottom: widget.size + 2,
                right: 4,
                child: ExcludeSemantics(child: _bubble(context)),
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
            ),
          )),
        ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context) {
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
        widget.name!,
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
  });

  final NotoPet pet;
  final bool pixel;
  final double time;
  final double energy;
  final double bounce;
  final double action;
  final double sleep;
  final bool dark;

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
      old.dark != dark;
}
