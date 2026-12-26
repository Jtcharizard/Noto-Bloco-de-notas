import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'noto_extras.dart';
import 'noto_models.dart';
import 'noto_tiles.dart';

const _channel = MethodChannel('noto/audio');

/// Áudio gravado numa nota (note.editor['audios']).
class NoteAudio {
  NoteAudio({required this.path, required this.ms, this.name = ''});

  final String path;

  /// Duração em milissegundos.
  final int ms;
  String name;

  Map<String, dynamic> toJson() => {'path': path, 'ms': ms, 'name': name};

  static List<NoteAudio> listFrom(Object? raw) => [
        for (final item in raw is List ? raw : const [])
          if (item is Map && item['path'] is String)
            NoteAudio(
              path: item['path'] as String,
              ms: item['ms'] is int ? item['ms'] as int : 0,
              name: item['name'] is String ? item['name'] as String : '',
            ),
      ];
}

/// "1:05" ou "1:02:03".
String audioTime(int ms) {
  final total = ms ~/ 1000;
  final seconds = (total % 60).toString().padLeft(2, '0');
  final minutes = total ~/ 60;
  if (minutes < 60) return '$minutes:$seconds';
  return '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}:$seconds';
}

/// Tempo por extenso, para o leitor de tela.
String audioTimeSpoken(int ms) {
  final total = ms ~/ 1000, minutes = total ~/ 60, seconds = total % 60;
  return [
    if (minutes > 0) '$minutes ${minutes == 1 ? 'minuto' : 'minutos'}',
    if (seconds > 0 || minutes == 0) '$seconds ${seconds == 1 ? 'segundo' : 'segundos'}',
  ].join(' e ');
}

/// Apaga do aparelho as gravações que nenhuma nota, versão antiga ou
/// rascunho usa. As de menos de um dia ficam, por garantia.
Future<void> cleanOrphanAudios(String everythingInUse) async {
  try {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/audios');
    if (!await dir.exists()) return;
    final limit = DateTime.now().subtract(const Duration(days: 1));
    await for (final file in dir.list()) {
      if (file is! File) continue;
      if (everythingInUse.contains(file.uri.pathSegments.last)) continue;
      if ((await file.lastModified()).isBefore(limit)) await file.delete();
    }
  } catch (_) {
    /* Sem acesso à pasta: tenta na próxima abertura. */
  }
}

/// Grava um áudio; devolve null se a pessoa desistir ou não der certo.
Future<NoteAudio?> recordAudio(BuildContext context) => showModalBottomSheet<NoteAudio>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      // Tocar fora perderia a gravação sem querer.
      isDismissible: false,
      enableDrag: false,
      builder: (_) => const _RecorderSheet(),
    );

class _RecorderSheet extends StatefulWidget {
  const _RecorderSheet();

  @override
  State<_RecorderSheet> createState() => _RecorderSheetState();
}

class _RecorderSheetState extends State<_RecorderSheet> with WidgetsBindingObserver {
  final _clock = Stopwatch();
  final _levels = <double>[];
  Timer? _timer;
  String? _path;
  String? _problem;
  bool _recording = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_recording) _channel.invokeMethod<void>('cancel').ignore();
    super.dispose();
  }

  /// O Android corta o microfone de app em segundo plano: saiu do Noto,
  /// a gravação para e fica guardada até aqui.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _recording) _finish();
  }

  Future<void> _start() async {
    setState(() => _problem = null);
    try {
      final docs = await getApplicationDocumentsDirectory();
      final path = '${docs.path}/audios/audio_${DateTime.now().microsecondsSinceEpoch}.m4a';
      final answer = await _channel.invokeMethod<String>('record', {'path': path});
      if (!mounted) {
        if (answer == 'ok') _channel.invokeMethod<void>('cancel').ignore();
        return;
      }
      if (answer != 'ok') {
        setState(() => _problem = answer == 'denied'
            ? 'Sem o microfone não dá para gravar. Libere em Configurações do '
                'Android > Apps > Noto > Permissões.'
            : 'O microfone não respondeu. Veja se outro app está usando ele.');
        return;
      }
      _path = path;
      _levels.clear();
      _clock
        ..reset()
        ..start();
      setState(() => _recording = true);
      _timer = Timer.periodic(const Duration(milliseconds: 120), (_) => _tick());
    } catch (_) {
      if (mounted) setState(() => _problem = 'Não foi possível gravar neste aparelho.');
    }
  }

  Future<void> _tick() async {
    var level = 0;
    try {
      level = await _channel.invokeMethod<int>('level') ?? 0;
    } catch (_) {
      /* Sem medidor: as barras ficam baixas. */
    }
    if (!mounted || !_recording) return;
    setState(() {
      _levels.add(math.sqrt((level / 32767).clamp(0.0, 1.0)));
      if (_levels.length > 34) _levels.removeAt(0);
    });
  }

  Future<void> _finish() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    _clock.stop();
    var ms = 0;
    try {
      ms = await _channel.invokeMethod<int>('stop') ?? 0;
    } catch (_) {
      /* Falhou ao fechar o arquivo: trata como gravação perdida. */
    }
    _recording = false;
    if (!mounted) return;
    if (ms < 400 || _path == null) {
      _closing = false;
      setState(() => _problem = 'Ficou curto demais. Grave de novo.');
      return;
    }
    Navigator.pop(context, NoteAudio(path: _path!, ms: ms));
  }

  Future<void> _cancel() async {
    if (_recording && _clock.elapsed.inSeconds >= 5) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Descartar a gravação?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Continuar gravando')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Descartar')),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ms = _clock.elapsedMilliseconds;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (done, _) {
        if (!done) _cancel();
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 22, 20, MediaQuery.viewPaddingOf(context).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const NotoSheetTitle('Gravar áudio'),
            if (_problem != null)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(_problem!, textAlign: TextAlign.center),
                ),
              )
            else ...[
              Semantics(
                label: 'Gravando',
                child: Text(
                  audioTime(ms),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(
                height: 64,
                width: double.infinity,
                child: CustomPaint(painter: _LevelsPainter(List.of(_levels), cs.primary)),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: _cancel, child: const Text('Cancelar')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _problem != null
                      ? FilledButton.icon(
                          onPressed: _start,
                          icon: const Icon(Icons.mic_rounded),
                          label: const Text('Tentar de novo'),
                        )
                      : FilledButton.icon(
                          onPressed: _recording ? _finish : null,
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Pronto'),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelsPainter extends CustomPainter {
  const _LevelsPainter(this.levels, this.color);
  final List<double> levels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 34;
    final step = size.width / count;
    final paint = Paint()
      ..color = color
      ..strokeWidth = step * .5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final at = i - (count - levels.length);
      final level = at < 0 ? 0.0 : levels[at];
      final half = 2 + level * (size.height / 2 - 6);
      final x = (i + .5) * step;
      canvas.drawLine(Offset(x, size.height / 2 - half), Offset(x, size.height / 2 + half), paint);
    }
  }

  @override
  bool shouldRepaint(_LevelsPainter old) => true;
}

/// Toca um áudio por vez no app inteiro.
class _AudioDeck extends ChangeNotifier {
  _AudioDeck._() {
    _channel.setMethodCallHandler((call) async {
      if (call.arguments != path) return;
      if (call.method == 'finished') {
        _halt(back: true);
      } else if (call.method == 'paused') {
        _halt();
      }
    });
  }
  static final instance = _AudioDeck._();

  String? path;
  int position = 0;
  bool playing = false;
  Timer? _timer;

  void _halt({bool back = false}) {
    _timer?.cancel();
    playing = false;
    if (back) position = 0;
    notifyListeners();
  }

  Future<bool> play(String next, int at) async {
    try {
      path = next;
      position = at;
      await _channel.invokeMethod<void>('play', {'path': next, 'at': at});
      if (path != next) return true;
      playing = true;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) async {
        try {
          final now = await _channel.invokeMethod<int>('position') ?? 0;
          if (!playing) return;
          position = now;
          notifyListeners();
        } catch (_) {
          _halt();
        }
      });
      notifyListeners();
      return true;
    } catch (_) {
      _halt(back: true);
      return false;
    }
  }

  Future<void> pause() async {
    _halt();
    try {
      await _channel.invokeMethod<void>('pause');
    } catch (_) {
      /* Já tinha parado. */
    }
  }

  /// Para o áudio quando a nota dele fecha ou ele é apagado.
  void leave(String gone) {
    if (path != gone) return;
    _timer?.cancel();
    path = null;
    position = 0;
    playing = false;
    _channel.invokeMethod<void>('stopPlaying', {'path': gone}).ignore();
  }
}

/// Cartão do áudio na nota: tocar, pular para um ponto e opções.
class AudioCard extends StatefulWidget {
  const AudioCard({
    super.key,
    required this.audio,
    required this.index,
    required this.onChanged,
    required this.onDelete,
    this.readOnly = false,
  });

  final NoteAudio audio;

  /// Posição na nota, para "Áudio 1" quando não tem nome.
  final int index;
  final VoidCallback onChanged;
  final VoidCallback onDelete;
  final bool readOnly;

  @override
  State<AudioCard> createState() => _AudioCardState();
}

class _AudioCardState extends State<AudioCard> {
  final deck = _AudioDeck.instance;
  double? _drag;

  String get _name => widget.audio.name.trim().isEmpty ? 'Áudio ${widget.index + 1}' : widget.audio.name.trim();

  @override
  void initState() {
    super.initState();
    deck.addListener(_changed);
  }

  @override
  void dispose() {
    deck
      ..removeListener(_changed)
      ..leave(widget.audio.path);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _toggle() async {
    NotoHaptics.lightImpact();
    if (deck.playing && deck.path == widget.audio.path) return deck.pause();
    final at = deck.path == widget.audio.path ? deck.position : 0;
    final ok = await deck.play(widget.audio.path, at);
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(duration: Duration(seconds: 2), content: Text('Não foi possível tocar este áudio.')),
    );
  }

  Future<void> _options() async {
    final choice = await showNotoOptionSheet<String>(
      context,
      title: _name,
      options: [
        const NotoSheetOption(value: 'share', label: 'Enviar', icon: Icons.ios_share_rounded),
        if (!widget.readOnly) ...const [
          NotoSheetOption(value: 'name', label: 'Mudar o nome', icon: Icons.edit_outlined),
          NotoSheetOption(
            value: 'delete',
            label: 'Apagar áudio',
            icon: Icons.delete_outline_rounded,
            danger: true,
          ),
        ],
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'share':
        await Share.shareXFiles([XFile(widget.audio.path, mimeType: 'audio/mp4')], text: _name);
      case 'name':
        var value = widget.audio.name;
        final picked = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Nome do áudio'),
            content: TextFormField(
              initialValue: value,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nome'),
              onChanged: (text) => value = text,
              onFieldSubmitted: (text) => Navigator.pop(ctx, text),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(ctx, value), child: const Text('Salvar')),
            ],
          ),
        );
        if (picked == null || !mounted) return;
        setState(() => widget.audio.name = picked.trim());
        widget.onChanged();
      case 'delete':
        final sure = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Apagar este áudio?'),
            content: Text('$_name sai da nota e não dá para desfazer.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apagar')),
            ],
          ),
        );
        if (sure == true) widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = deck.path == widget.audio.path;
    final playing = mine && deck.playing;
    final total = math.max(1, widget.audio.ms);
    final at = (_drag ?? (mine ? deck.position : 0)).clamp(0, total).toDouble();
    final exists = FileCache.exists(widget.audio.path);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cs.surfaceContainerHigh.withValues(alpha: .94),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 2, 4),
          child: Row(
            children: [
              IconButton.filled(
                tooltip: playing ? 'Pausar $_name' : 'Tocar $_name',
                onPressed: exists ? _toggle : null,
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              exists ? _name : '$_name não está neste aparelho',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ExcludeSemantics(
                            child: Text(
                              at > 0 ? '${audioTime(at.round())} / ${audioTime(total)}' : audioTime(total),
                              style: TextStyle(color: cs.onSurface, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                      ),
                      child: Slider(
                        max: total.toDouble(),
                        value: at,
                        semanticFormatterCallback: (value) =>
                            '${audioTimeSpoken(value.round())} de ${audioTimeSpoken(total)}',
                        onChanged: exists ? (value) => setState(() => _drag = value) : null,
                        onChangeEnd: (value) async {
                          if (playing) {
                            await deck.play(widget.audio.path, value.round());
                          } else {
                            if (deck.playing) await deck.pause();
                            deck
                              ..path = widget.audio.path
                              ..position = value.round();
                          }
                          if (mounted) setState(() => _drag = null);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Opções de $_name',
                onPressed: _options,
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
