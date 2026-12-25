import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'noto_extras.dart';
import 'noto_features.dart';
import 'noto_skins.dart';
import 'noto_tiles.dart';

/// Cartão de estudo escrito na nota como `pergunta :: resposta`.
class StudyCard {
  const StudyCard(this.front, this.back);
  final String front;
  final String back;
}

final RegExp _cardLine = RegExp(r'^(.+?)\s+::\s+(.+)$');

/// Acha os cartões da nota. Cada linha com ` :: ` vira um; marcadores de
/// lista, tarefa e título ficam de fora. Com espaços dos dois lados, para
/// não confundir com código (`std::string`).
List<StudyCard> studyCards(String body) {
  final cards = <StudyCard>[];
  final seen = <String>{};
  for (final line in readablePreview(body).split('\n')) {
    final match =
        _cardLine.firstMatch(line.replaceFirst(RegExp(r'^[☐☑•]\s*'), '').trim());
    if (match == null) continue;
    final front = match.group(1)!.trim();
    if (seen.add(front.toLowerCase())) {
      cards.add(StudyCard(front, match.group(2)!.trim()));
    }
  }
  return cards;
}

/// Nível de cada cartão, de 0 (novo ou errado) a 4 (sabe de cor).
int nextStudyLevel(int level, bool right) =>
    right ? math.min(level + 1, 4) : 0;

/// Ordem da rodada: primeiro o que a pessoa menos sabe.
List<StudyCard> studyOrder(
  List<StudyCard> cards,
  Map<String, int> levels,
  math.Random random,
) {
  final list = [...cards]..shuffle(random);
  final position = {for (var i = 0; i < list.length; i++) list[i]: i};
  return list
    ..sort((a, b) {
      final byLevel = (levels[a.front] ?? 0).compareTo(levels[b.front] ?? 0);
      return byLevel != 0 ? byLevel : position[a]!.compareTo(position[b]!);
    });
}

class StudyPage extends StatefulWidget {
  const StudyPage({
    super.key,
    required this.title,
    required this.cards,
    required this.levels,
    required this.onLevels,
    this.still = false,
  });

  final String title;
  final List<StudyCard> cards;
  final Map<String, int> levels;
  final ValueChanged<Map<String, int>> onLevels;

  /// Sem a virada animada (menos movimento).
  final bool still;

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  late final Map<String, int> levels = {...widget.levels};
  late List<StudyCard> queue;
  final missed = <String>{};
  int total = 0;
  bool open = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    queue = studyOrder(widget.cards, levels, math.Random());
    total = queue.length;
    missed.clear();
    open = false;
  }

  void _answer(bool right) {
    NotoHaptics.selectionClick();
    setState(() {
      final card = queue.removeAt(0);
      if (right) {
        // Errou nesta rodada: acertar depois não apaga o erro.
        if (!missed.contains(card.front)) {
          levels[card.front] = nextStudyLevel(levels[card.front] ?? 0, true);
        }
      } else {
        missed.add(card.front);
        levels[card.front] = 0;
        // Volta daqui a pouco, ainda nesta rodada.
        queue.insert(math.min(3, queue.length), card);
      }
      open = false;
    });
    widget.onLevels({...levels});
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final done = total - queue.length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: queue.isEmpty
              ? _finish(cs)
              : Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: skinRadius(6),
                            child: LinearProgressIndicator(
                              value: done / total,
                              minHeight: 7,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$done de $total',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Expanded(child: _card(cs, queue.first)),
                    const SizedBox(height: 18),
                    if (open)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _answer(false),
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('Errei'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => _answer(true),
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Acertei'),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => setState(() => open = true),
                          icon: const Icon(Icons.flip_rounded),
                          label: const Text('Ver a resposta'),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _card(ColorScheme cs, StudyCard card) => Semantics(
        liveRegion: true,
        child: GestureDetector(
          onTap: () => setState(() => open = !open),
          child: TweenAnimationBuilder<double>(
            // Cartão novo começa virado para a pergunta, sem girar.
            key: ValueKey('${card.front}-$total-${missed.length}-${queue.length}'),
            tween: Tween(begin: 0, end: open ? 1 : 0),
            duration: Duration(milliseconds: widget.still ? 0 : 340),
            curve: Curves.easeInOut,
            builder: (_, k, __) {
              final back = k > .5;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0012)
                  ..rotateY((back ? k - 1 : k) * math.pi),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: back
                        ? Color.alphaBlend(
                            cs.primary.withValues(alpha: .14),
                            cs.surfaceContainerHigh,
                          )
                        : cs.surfaceContainerHigh,
                    borderRadius: skinRadius(22),
                    border: Border.all(
                      color: back ? cs.primary : cs.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        back ? 'RESPOSTA' : 'PERGUNTA',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                          color: back
                              ? cs.primary
                              : cs.onSurface.withValues(alpha: .65),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Text(
                              back ? card.back : card.front,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _levelDots(cs, levels[card.front] ?? 0),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );

  Widget _levelDots(ColorScheme cs, int level) => Semantics(
        label: 'Nível $level de 4',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 4; i++)
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < level
                      ? cs.primary
                      : cs.onSurface.withValues(alpha: .18),
                ),
              ),
          ],
        ),
      );

  Widget _finish(ColorScheme cs) {
    final right = total - missed.length;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.school_rounded, size: 64, color: cs.primary),
            const SizedBox(height: 14),
            Text(
              '$right de $total de primeira',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              missed.isEmpty
                  ? 'Nenhum erro. Arrasou!'
                  : 'Na próxima rodada, os que você errou vêm primeiro.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface.withValues(alpha: .72)),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: () => setState(_start),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Estudar de novo'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Voltar para a nota'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Explica o formato para quem ainda não tem cartões na nota.
Future<bool?> showStudyHelp(BuildContext context) => showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => NotoSheetBody(
        title: 'Estudar com cartões',
        subtitle: 'Escreva a pergunta, dois "dois-pontos" e a resposta, um '
            'cartão por linha. O Noto pergunta e você responde.',
        children: [
          const NotoPanel(
            child: SizedBox(
              width: double.infinity,
              child: Text(
                'Capital do Ceará :: Fortaleza\nH2O :: água',
                style: TextStyle(height: 1.6, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Colocar um exemplo na nota'),
            ),
          ),
        ],
      ),
    );
