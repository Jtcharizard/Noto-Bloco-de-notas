import 'noto_smart.dart';

/// Um hábito e os dias em que ele foi feito.
class Habit {
  Habit({
    required this.id,
    required this.name,
    this.emoji = '',
    Set<int>? weekdays,
    Set<String>? done,
    DateTime? createdAt,
  })  : weekdays = weekdays ?? {1, 2, 3, 4, 5, 6, 7},
        done = done ?? {},
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final DateTime createdAt;
  String name;
  String emoji;

  /// Dias em que ele vale, como em [DateTime.weekday] (1 = segunda).
  Set<int> weekdays;

  /// Dias feitos, como 'aaaa-mm-dd'.
  final Set<String> done;

  static Habit? tryParse(Object? raw) {
    if (raw is! Map || raw['id'] is! String || raw['name'] is! String) return null;
    final days = {
      for (final day in raw['weekdays'] is List ? raw['weekdays'] as List : const [])
        if (day is int && day >= 1 && day <= 7) day,
    };
    return Habit(
      id: raw['id'] as String,
      name: raw['name'] as String,
      emoji: raw['emoji'] is String ? raw['emoji'] as String : '',
      weekdays: days.isEmpty ? null : days,
      done: {
        for (final day in raw['done'] is List ? raw['done'] as List : const [])
          if (day is String && DateTime.tryParse(day) != null) day,
      },
      createdAt: DateTime.tryParse('${raw['createdAt']}'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'weekdays': weekdays.toList()..sort(),
        'done': done.toList()..sort(),
        'createdAt': createdAt.toIso8601String(),
      };

  bool isFor(DateTime day) => weekdays.contains(day.weekday);
  bool isDone(DateTime day) => done.contains(dayKey(day));

  /// Marca ou desmarca o dia; devolve se ficou marcado.
  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (done.remove(key)) return false;
    done.add(key);
    return true;
  }

  /// Vezes seguidas até [now]. Dia em que o hábito não vale não quebra a
  /// sequência, e hoje só quebra quando o dia acaba.
  int streak(DateTime now) {
    var day = DateTime(now.year, now.month, now.day);
    if (!isDone(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    var gap = 0;
    while (gap < 7) {
      if (isDone(day)) {
        count++;
        gap = 0;
      } else if (isFor(day)) {
        break;
      } else {
        gap++;
      }
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }
}
