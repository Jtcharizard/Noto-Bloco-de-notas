import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'noto_features.dart';
import 'noto_models.dart';
import 'noto_skins.dart';
import 'noto_smart.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';

/// Palavras de um texto, sem contar caixinhas e marcações.
int countWords(String text) => RegExp(r'[\p{L}\p{N}]+', unicode: true)
    .allMatches(readablePreview(text))
    .length;

DateTime _day(DateTime at) => DateTime(at.year, at.month, at.day);

/// Dias em que a pessoa escreveu: o que o app anotou e, para os dias de
/// antes da 4.15, a data em que cada nota nasceu ou foi editada.
Map<String, int> writingDays(Map<String, int> activity, List<Note> notes) {
  final days = {...activity};
  for (final note in notes) {
    if (note.deletedAt != null) continue;
    days
      ..putIfAbsent(dayKey(note.createdAt), () => 0)
      ..putIfAbsent(dayKey(note.updatedAt), () => 0);
  }
  return days;
}

/// Dias seguidos escrevendo até hoje. Quem ainda não escreveu hoje não
/// perde a sequência: ela só quebra quando o dia acaba.
int currentStreak(Set<String> days, DateTime now) {
  var day = _day(now);
  if (!days.contains(dayKey(day))) day = DateTime(day.year, day.month, day.day - 1);
  var count = 0;
  while (days.contains(dayKey(day))) {
    count++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return count;
}

/// Maior sequência já feita.
int bestStreak(Set<String> days) {
  var best = 0;
  for (final key in days) {
    final at = DateTime.tryParse(key);
    if (at == null) continue;
    if (days.contains(dayKey(DateTime(at.year, at.month, at.day - 1)))) continue;
    var length = 1;
    while (days.contains(dayKey(DateTime(at.year, at.month, at.day + length)))) {
      length++;
    }
    best = math.max(best, length);
  }
  return best;
}

/// Lembranças de hoje: notas criadas neste mesmo dia, há uma semana, um
/// mês, seis meses ou anos. Cofre, lixeira e arquivadas ficam de fora.
List<(String, Note)> memoriesFor(List<Note> notes, DateTime now) {
  final today = _day(now);
  // Dia 31 em mês mais curto não existe: não vira outro dia por engano.
  DateTime? monthsAgo(int n) {
    final at = DateTime(today.year, today.month - n, today.day);
    return at.day == today.day ? at : null;
  }

  final marks = <(String, DateTime?)>[
    ('Há uma semana', DateTime(today.year, today.month, today.day - 7)),
    ('Há um mês', monthsAgo(1)),
    ('Há seis meses', monthsAgo(6)),
    for (var years = 1; years <= 10; years++)
      (years == 1 ? 'Há um ano' : 'Há $years anos', monthsAgo(years * 12)),
  ];
  return [
    for (final (label, at) in marks)
      if (at != null)
        for (final note in _shareable(notes))
          if (_day(note.createdAt) == at) (label, note),
  ];
}

List<Note> _shareable(List<Note> notes) => [
      for (final note in notes)
        if (note.deletedAt == null && !note.locked && !note.archived) note,
    ];

/// Nota sorteada para reler: de preferência uma parada há duas semanas.
Note? randomMemory(List<Note> notes, DateTime now, math.Random random, {Note? not}) {
  final pool = [
    for (final note in _shareable(notes))
      if (!identical(note, not)) note,
  ];
  if (pool.isEmpty) return not;
  final old = [
    for (final note in pool)
      if (now.difference(note.updatedAt).inDays >= 14) note,
  ];
  final from = old.isEmpty ? pool : old;
  return from[random.nextInt(from.length)];
}

const _goals = [0, 50, 100, 250, 500];

/// Seu ritmo: sequência, palavras de hoje e o mapa dos últimos meses.
class RhythmPage extends StatelessWidget {
  const RhythmPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final cs = Theme.of(context).colorScheme;
          final now = DateTime.now();
          final days = writingDays(store.activity, store.notes);
          final streak = currentStreak(days.keys.toSet(), now);
          final best = bestStreak(days.keys.toSet());
          final words = store.activity[dayKey(now)] ?? 0;
          final goal = store.dailyGoal;
          String dayCount(int n) => n == 1 ? '1 dia' : '$n dias';
          return Scaffold(
            appBar: AppBar(title: const Text('Seu ritmo')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                NotoPanel(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Icon(
                        streak > 0
                            ? Icons.local_fire_department_rounded
                            : Icons.local_fire_department_outlined,
                        size: 46,
                        color: cs.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              streak == 0
                                  ? 'Comece hoje'
                                  : '${dayCount(streak)} ${streak == 1 ? 'seguido' : 'seguidos'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              days.containsKey(dayKey(now))
                                  ? 'Recorde: ${dayCount(best)}. Hoje já valeu!'
                                  : 'Recorde: ${dayCount(best)}. Escreva algo hoje para contar.',
                              style: TextStyle(
                                height: 1.35,
                                color: cs.onSurface.withValues(alpha: .72),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SectionTitle('Hoje'),
                NotoPanel(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal == 0
                            ? '$words ${words == 1 ? 'palavra nova' : 'palavras novas'}'
                            : words >= goal
                                ? 'Meta batida: $words palavras'
                                : '$words de $goal palavras',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (goal > 0) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: skinRadius(6),
                          child: LinearProgressIndicator(
                            value: (words / goal).clamp(0.0, 1.0),
                            minHeight: 8,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        'Meta por dia',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withValues(alpha: .72),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final value in _goals)
                            ChoiceChip(
                              label: Text(value == 0 ? 'Sem meta' : '$value'),
                              selected: goal == value,
                              onSelected: (_) {
                                store.dailyGoal = value;
                                store.save();
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SectionTitle('Últimos meses'),
                NotoPanel(
                  padding: const EdgeInsets.all(16),
                  child: WritingMap(days: days, now: now),
                ),
              ],
            ),
          );
        },
      );
}

/// Mapa dos dias: uma coluna por semana, mais forte onde teve mais texto.
class WritingMap extends StatelessWidget {
  const WritingMap({super.key, required this.days, required this.now});
  final Map<String, int> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 4.0;
        final weeks = (box.maxWidth / 20).floor().clamp(8, 26);
        final side = (box.maxWidth - gap * (weeks - 1)) / weeks;
        final today = _day(now);
        // A última coluna é a semana de hoje, começando na segunda.
        final first = DateTime(
          today.year,
          today.month,
          today.day - (today.weekday - 1) - (weeks - 1) * 7,
        );
        final active = [
          for (var i = 0; i < weeks * 7; i++)
            if (days.containsKey(
              dayKey(DateTime(first.year, first.month, first.day + i)),
            ))
              i,
        ].length;
        Color shade(DateTime day) {
          if (day.isAfter(today)) return Colors.transparent;
          final words = days[dayKey(day)];
          if (words == null) return cs.onSurface.withValues(alpha: .09);
          final power = words >= 250 ? 1.0 : words >= 100 ? .8 : words >= 25 ? .6 : .4;
          return cs.primary.withValues(alpha: power);
        }

        final columns = [
          for (var week = 0; week < weeks; week++)
            Column(
              children: [
                for (var d = 0; d < 7; d++)
                  Builder(builder: (_) {
                    final day = DateTime(first.year, first.month, first.day + week * 7 + d);
                    return Container(
                      width: side,
                      height: side,
                      margin: EdgeInsets.only(bottom: d == 6 ? 0 : gap),
                      decoration: BoxDecoration(
                        color: shade(day),
                        borderRadius: skinRadius(4),
                        border: day == today
                            ? Border.all(color: cs.onSurface, width: 1.4)
                            : null,
                      ),
                    );
                  }),
              ],
            ),
        ];
        final label = active == 1 ? '1 dia escrevendo' : '$active dias escrevendo';
        return Semantics(
          label: '$label desde ${DateFormat('dd/MM').format(first)}',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: columns,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$label desde ${DateFormat('dd/MM').format(first)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cs.onSurface.withValues(alpha: .72),
                        ),
                      ),
                    ),
                    for (final a in [.4, .6, .8, 1.0])
                      Container(
                        width: 11,
                        height: 11,
                        margin: const EdgeInsets.only(left: 3),
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: a),
                          borderRadius: skinRadius(3),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Relembrar: o que foi escrito neste dia em outros tempos, e uma sorteada.
class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key, required this.store, required this.onOpen});
  final AppStore store;
  final Future<void> Function(Note note) onOpen;

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final random = math.Random();
  late Note? picked = randomMemory(widget.store.notes, DateTime.now(), random);

  Widget _tile(Note note, String when) => NotoListTile(
        leading: note.emoji.isEmpty
            ? const Icon(Icons.sticky_note_2_outlined)
            : Text(note.emoji, style: const TextStyle(fontSize: 22)),
        title: Text(displayTitle(note)),
        subtitle: Text(
          [
            when,
            readablePreview(note.body).split('\n').where((l) => l.trim().isNotEmpty).take(2).join(' · '),
          ].where((t) => t.isNotEmpty).join('\n'),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () async {
          await widget.onOpen(note);
          if (mounted) setState(() {});
        },
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final memories = memoriesFor(widget.store.notes, DateTime.now());
    final note = picked;
    final gone = note == null || note.deletedAt != null || note.locked || note.archived;
    Widget quiet(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
          child: Text(
            text,
            style: TextStyle(height: 1.4, color: cs.onSurface.withValues(alpha: .72)),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Relembrar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const SectionTitle('Neste dia'),
          if (memories.isEmpty)
            quiet('Nada escrito neste dia em outros tempos. Volte amanhã.'),
          for (final (label, item) in memories) _tile(item, label),
          const SectionTitle('Achada na gaveta'),
          if (gone)
            quiet('Quando você tiver mais notas, uma antiga aparece aqui.')
          else ...[
            _tile(
              note,
              'Editada em ${DateFormat('dd/MM/yyyy').format(note.updatedAt)}',
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => setState(
                () => picked = randomMemory(
                  widget.store.notes,
                  DateTime.now(),
                  random,
                  not: picked,
                ),
              ),
              icon: const Icon(Icons.casino_outlined),
              label: const Text('Sortear outra'),
            ),
          ],
        ],
      ),
    );
  }
}
