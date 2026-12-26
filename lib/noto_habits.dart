import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'noto_evolution.dart';
import 'noto_extras.dart';
import 'noto_habit.dart';
import 'noto_mascot.dart';
import 'noto_pet_names.dart';
import 'noto_skins.dart';
import 'noto_smart.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';

const _letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
const _names = ['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'];
const _emojis = ['💧', '🏃', '📖', '💊', '🧘', '🎸', '🛏️', '🥗', '🧹', '✍️', '🌱', '🚭'];

/// Quantos hábitos de hoje ainda faltam.
int habitsLeft(List<Habit> habits, DateTime now) =>
    habits.where((h) => h.isFor(now) && !h.isDone(now)).length;

String habitDays(Habit habit) {
  if (habit.weekdays.length == 7) return 'Todo dia';
  if (habit.weekdays.length == 5 && !habit.weekdays.contains(6) && !habit.weekdays.contains(7)) {
    return 'De segunda a sexta';
  }
  return (habit.weekdays.toList()..sort()).map((d) => _names[d - 1].substring(0, 3)).join(', ');
}

/// Hábitos: um toque marca o dia, e o pet do tema cresce junto.
class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key, required this.store});
  final AppStore store;

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  /// Cada hábito marcado faz o pet brincar.
  final cheer = ValueNotifier(0);

  AppStore get store => widget.store;

  @override
  void dispose() {
    cheer.dispose();
    super.dispose();
  }

  void _toggle(Habit habit, DateTime day) {
    NotoHaptics.lightImpact();
    final on = habit.toggle(day);
    store.addPetPoints(NotoSkin.current.name, on ? habitPoints : -habitPoints);
    store.save();
    setState(() {});
    if (!on) return;
    cheer.value++;
    final now = DateTime.now();
    if (dayKey(day) == dayKey(now) && habitsLeft(store.habits, now) == 0 && store.celebrate) {
      showConfetti(context);
    }
  }

  Future<void> _edit([Habit? habit]) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HabitSheet(store: store, habit: habit),
    );
    if (done == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final skin = NotoSkin.current;
    final now = DateTime.now();
    final today = store.habits.where((h) => h.isFor(now)).toList();
    final rest = store.habits.where((h) => !h.isFor(now)).toList();
    final left = habitsLeft(store.habits, now);
    return Scaffold(
      appBar: AppBar(title: const Text('Hábitos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo hábito'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        children: [
          Row(
            children: [
              NotoMascot(
                skin: skin,
                style: store.mascotStyle,
                size: 84,
                name: store.petNameOf(skin),
                stage: store.petStageOf(skin),
                cheer: cheer,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    store.habits.isEmpty
                        ? 'O que você quer fazer todo dia? Beber água, ler, caminhar…'
                        : today.isEmpty
                            ? 'Hoje é folga: nenhum hábito marcado.'
                            : left == 0
                                ? 'Tudo feito hoje! ${store.petNameOf(skin)} adorou.'
                                : left == 1
                                    ? 'Falta 1 para fechar o dia.'
                                    : 'Faltam $left para fechar o dia.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final habit in today) _card(habit, now),
          if (rest.isNotEmpty) ...[
            const SizedBox(height: 12),
            const SectionTitle('Hoje não'),
            for (final habit in rest) _card(habit, now),
          ],
        ],
      ),
    );
  }

  Widget _card(Habit habit, DateTime now) {
    final cs = Theme.of(context).colorScheme;
    final done = habit.isDone(now);
    final streak = habit.streak(now);
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NotoPanel(
        onTap: () => _edit(habit),
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                if (habit.emoji.isNotEmpty) ...[
                  ExcludeSemantics(child: Text(habit.emoji, style: const TextStyle(fontSize: 26))),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(habit.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(
                        streak > 1 ? '${habitDays(habit)} · $streak seguidos' : habitDays(habit),
                        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (habit.isFor(now))
                  Semantics(
                    toggled: done,
                    child: IconButton(
                      tooltip: done ? 'Desmarcar ${habit.name} hoje' : 'Marcar ${habit.name} hoje',
                      iconSize: 34,
                      color: done ? cs.primary : cs.onSurfaceVariant,
                      onPressed: () => _toggle(habit, now),
                      icon: Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _dot(habit, DateTime(monday.year, monday.month, monday.day + i), now)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Bolinha de um dia da semana; dia que já passou dá para corrigir.
  Widget _dot(Habit habit, DateTime day, DateTime now) {
    final cs = Theme.of(context).colorScheme;
    final done = habit.isDone(day);
    final future = day.isAfter(now);
    final valid = habit.isFor(day);
    final name = _names[day.weekday - 1];
    return Semantics(
      button: valid && !future,
      toggled: valid ? done : null,
      label: valid ? '$name, ${done ? 'feito' : future ? 'ainda não chegou' : 'não feito'}' : '$name, folga',
      excludeSemantics: true,
      onTap: valid && !future ? () => _toggle(habit, day) : null,
      child: InkResponse(
        onTap: valid && !future ? () => _toggle(habit, day) : null,
        radius: 24,
        child: SizedBox(
          height: 48,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? cs.primary : null,
                border: valid
                    ? Border.all(
                        color: done || dayKey(day) == dayKey(now) ? cs.primary : cs.outlineVariant,
                        width: dayKey(day) == dayKey(now) ? 2 : 1,
                      )
                    : null,
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 18, color: cs.onPrimary)
                  : Text(
                      _letters[day.weekday - 1],
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitSheet extends StatefulWidget {
  const _HabitSheet({required this.store, this.habit});
  final AppStore store;
  final Habit? habit;

  @override
  State<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<_HabitSheet> {
  late final name = TextEditingController(text: widget.habit?.name);
  late String emoji = widget.habit?.emoji ?? '';
  late final weekdays = {...?widget.habit?.weekdays, if (widget.habit == null) for (var i = 1; i <= 7; i++) i};
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  void _save() {
    final text = name.text.trim();
    if (text.isEmpty || weekdays.isEmpty) return;
    final habit = widget.habit;
    if (habit == null) {
      widget.store.habits.add(Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: text,
        emoji: emoji,
        weekdays: weekdays,
      ));
    } else {
      habit
        ..name = text
        ..emoji = emoji
        ..weekdays = weekdays;
    }
    widget.store.save();
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Apagar "${widget.habit!.name}"?'),
        content: const Text('Os dias marcados vão junto. Não dá para desfazer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Apagar')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    widget.store.habits.remove(widget.habit);
    widget.store.save();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final habit = widget.habit;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16, 0, 16,
        MediaQuery.viewInsetsOf(context).bottom + MediaQuery.viewPaddingOf(context).bottom + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          NotoSheetTitle(habit == null ? 'Novo hábito' : 'Hábito'),
          TextField(
            controller: name,
            autofocus: habit == null,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nome', hintText: 'Beber água'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in _emojis)
                ChoiceChip(
                  label: Text(item, style: const TextStyle(fontSize: 18)),
                  showCheckmark: false,
                  selected: emoji == item,
                  onSelected: (on) => setState(() => emoji = on ? item : ''),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Em quais dias?', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 1; i <= 7; i++)
                FilterChip(
                  label: Text(_names[i - 1].substring(0, 3)),
                  showCheckmark: false,
                  selected: weekdays.contains(i),
                  onSelected: (on) => setState(() => on ? weekdays.add(i) : weekdays.remove(i)),
                ),
            ],
          ),
          if (habit != null) ...[
            const SizedBox(height: 16),
            _month(habit, cs),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              if (habit != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _delete,
                    style: OutlinedButton.styleFrom(foregroundColor: cs.error),
                    child: const Text('Apagar'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: name.text.trim().isEmpty || weekdays.isEmpty ? null : _save,
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// O mês inteiro, para ver o quanto já foi feito.
  Widget _month(Habit habit, ColorScheme cs) {
    final now = DateTime.now();
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = month.weekday - 1;
    final done = [for (var d = 1; d <= days; d++) if (habit.isDone(DateTime(month.year, month.month, d))) d];
    final title = DateFormat('MMMM yyyy', 'pt_BR').format(month);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mês anterior',
              onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                '$title: ${done.length} ${done.length == 1 ? 'dia feito' : 'dias feitos'}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: 'Próximo mês',
              onPressed: month.year == now.year && month.month == now.month
                  ? null
                  : () => setState(() => month = DateTime(month.year, month.month + 1)),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        ExcludeSemantics(
          child: GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.35,
            children: [
              for (var i = 0; i < offset; i++) const SizedBox(),
              for (var d = 1; d <= days; d++)
                Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done.contains(d) ? cs.primary : null,
                    ),
                    child: Text(
                      '$d',
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
                      style: TextStyle(fontSize: 12, color: done.contains(d) ? cs.onPrimary : cs.onSurfaceVariant),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
