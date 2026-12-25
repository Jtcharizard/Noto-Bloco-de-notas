import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'noto_features.dart';
import 'noto_tiles.dart';

/// Divide a nota em frases curtas para a voz ler uma de cada vez.
List<String> speechParts(String title, String body) {
  final parts = <String>[if (title.trim().isNotEmpty) title.trim()];
  for (final line in readablePreview(body).split('\n')) {
    final clean = line
        .replaceFirst(RegExp(r'^☑\s*'), 'Feito: ')
        .replaceFirst(RegExp(r'^[☐•]\s*'), '')
        .replaceAll(RegExp(r'\[\[|\]\]|~~|`'), '')
        .replaceAll(' :: ', ': ')
        .trim();
    if (!clean.contains(RegExp(r'[\p{L}\p{N}]', unicode: true))) continue;
    // Quebra depois de ponto seguido de espaço: "3.5" e "14h." ficam inteiros.
    for (final piece in clean.split(RegExp(r'(?<=[.!?…])\s+'))) {
      var rest = piece.trim();
      // A voz do Android recusa textos enormes de uma vez.
      while (rest.length > 400) {
        final cut = rest.lastIndexOf(' ', 400);
        final at = cut < 100 ? 400 : cut;
        parts.add(rest.substring(0, at).trim());
        rest = rest.substring(at).trim();
      }
      if (rest.isNotEmpty) parts.add(rest);
    }
  }
  return parts;
}

/// Lê [parts] com a voz do próprio Android, sem internet.
class ReadAloudSheet extends StatefulWidget {
  const ReadAloudSheet({super.key, required this.parts});
  final List<String> parts;

  @override
  State<ReadAloudSheet> createState() => _ReadAloudSheetState();
}

class _ReadAloudSheetState extends State<ReadAloudSheet> {
  static const _channel = MethodChannel('noto/speech');
  static const _rates = [.75, 1.0, 1.25, 1.5];

  int index = 0;
  int rate = 1;
  bool playing = false;
  bool failed = false;

  /// Muda a cada pedido: aviso atrasado de uma frase antiga não pula a vez.
  int turn = 0;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (!mounted || call.arguments != '$turn') return;
      if (call.method == 'done') {
        if (index + 1 < widget.parts.length) {
          index++;
          _speak();
        } else {
          setState(() {
            playing = false;
            index = 0;
          });
        }
      } else if (call.method == 'error') {
        setState(() {
          playing = false;
          failed = true;
        });
      }
    });
    _speak();
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_stop());
    super.dispose();
  }

  Future<void> _stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on Exception catch (_) {
      /* Sem voz neste aparelho: não há o que parar. */
    }
  }

  Future<void> _speak() async {
    final now = ++turn;
    setState(() {
      playing = true;
      failed = false;
    });
    var ok = false;
    try {
      ok = await _channel.invokeMethod<bool>('speak', {
            'text': widget.parts[index],
            'id': '$now',
            'rate': _rates[rate],
          }) ==
          true;
    } on Exception catch (_) {
      ok = false;
    }
    if (!ok && mounted && now == turn) {
      setState(() {
        playing = false;
        failed = true;
      });
    }
  }

  void _pause() {
    turn++;
    _stop();
    setState(() => playing = false);
  }

  void _go(int to) {
    index = to.clamp(0, widget.parts.length - 1);
    if (playing) {
      _speak();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return NotoSheetBody(
      title: 'Ler em voz alta',
      subtitle: failed
          ? 'Este celular está sem voz instalada. Procure por "conversão de '
              'texto em voz" nos ajustes do Android.'
          : 'Trecho ${index + 1} de ${widget.parts.length}',
      children: [
        NotoPanel(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: 96,
              maxHeight: MediaQuery.sizeOf(context).height * .3,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Text(
                  widget.parts[index],
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (index + 1) / widget.parts.length),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Trecho anterior',
              iconSize: 30,
              onPressed: index == 0 ? null : () => _go(index - 1),
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            const SizedBox(width: 14),
            IconButton.filled(
              tooltip: playing ? 'Pausar' : 'Ler',
              iconSize: 34,
              padding: const EdgeInsets.all(14),
              onPressed: playing ? _pause : _speak,
              icon: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
            const SizedBox(width: 14),
            IconButton(
              tooltip: 'Próximo trecho',
              iconSize: 30,
              onPressed: index + 1 >= widget.parts.length
                  ? null
                  : () => _go(index + 1),
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _rates.length; i++)
                ChoiceChip(
                  label: Text('${'${_rates[i]}'.replaceAll('.0', '').replaceAll('.', ',')}x'),
                  selected: rate == i,
                  selectedColor: cs.primary.withValues(alpha: .2),
                  onSelected: (_) {
                    rate = i;
                    if (playing) {
                      _speak();
                    } else {
                      setState(() {});
                    }
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
