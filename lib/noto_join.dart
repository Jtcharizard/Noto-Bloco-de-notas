import 'package:flutter/material.dart';

import 'noto_features.dart';
import 'noto_models.dart';
import 'noto_rich_editor.dart';
import 'noto_tiles.dart';

/// Estilos (negrito, cor…) do trecho [start]–[end], contados a partir de
/// [shift] no texto novo.
List<Map<String, dynamic>> marksWithin(Object? marks, int start, int end, int shift) => [
      for (final raw in marks is List ? marks : const [])
        if (raw is Map && raw['start'] is int && raw['end'] is int)
          if ((raw['start'] as int) < end && (raw['end'] as int) > start)
            {
              ...Map<String, dynamic>.from(raw),
              'start': (raw['start'] as int).clamp(start, end) - start + shift,
              'end': (raw['end'] as int).clamp(start, end) - start + shift,
            },
    ];

int _photosIn(String text) => notoPhotoMarker.allMatches(text).length;

/// O que a pessoa escolheu na hora de juntar.
class JoinPlan {
  const JoinPlan({
    required this.notes,
    required this.title,
    required this.headings,
    required this.trashOriginals,
  });

  /// Na ordem em que entram.
  final List<Note> notes;
  final String title;

  /// Põe o título de cada nota antes do texto dela.
  final bool headings;
  final bool trashOriginals;
}

/// Junta as notas numa só, sem perder nada: texto com os estilos, fotos no
/// lugar, tabelas, códigos, áudios e desenhos. As originais não são mexidas.
Note joinNotes(JoinPlan plan, {required String id, required DateTime now}) {
  final first = plan.notes.first;
  final body = StringBuffer();
  final marks = <Map<String, dynamic>>[];
  final photos = <String>[], tables = <dynamic>[], code = <dynamic>[], audios = <dynamic>[];
  final study = <String, dynamic>{};
  final tags = <String>[];
  String? drawing;
  final ids = <String>{};

  // Duas cópias da mesma nota têm tabelas com o mesmo id.
  Map<String, dynamic> fresh(Object? raw, int note, int index) {
    final item = Map<String, dynamic>.from(raw as Map);
    if (item['id'] != null && !ids.add('${item['id']}')) item['id'] = '${item['id']}-$note-$index';
    return item;
  }

  for (final (n, note) in plan.notes.indexed) {
    final editor = copyEditor(note.editor);
    if (body.isNotEmpty) body.write('\n\n');
    if (plan.headings && note.title.trim().isNotEmpty) body.write('## ${note.title.trim()}\n');
    // Corta só linhas vazias das pontas e leva os estilos na mesma conta.
    final text = note.body;
    final cut = text.length - text.trimLeft().length;
    final from = cut == 0 ? 0 : text.lastIndexOf('\n', cut - 1) + 1;
    final to = text.trimRight().length.clamp(from, text.length);
    marks.addAll(marksWithin(editor['styles'], from, to, body.length));
    body.write(text.substring(from, to));

    final own = [for (final path in editor['photos'] as List? ?? const []) '$path'];
    photos.addAll(own);
    // Fotos antigas sem marcador no texto ganham um no fim da parte delas.
    for (var i = _photosIn(text); i < own.length; i++) {
      body.write('\n$notoPhotoMarker');
    }
    final sketch = editor['drawing'];
    if (sketch is String && sketch.isNotEmpty) {
      if (drawing == null) {
        drawing = sketch;
      } else {
        // Só cabe um desenho por nota: os outros entram como foto.
        photos.add(sketch);
        body.write('\n$notoPhotoMarker');
      }
    }
    for (final (i, raw) in (editor['tables'] as List? ?? const []).indexed) {
      tables.add(fresh(raw, n, i));
    }
    for (final (i, raw) in (editor['code'] as List? ?? const []).indexed) {
      code.add(fresh(raw, n, i));
    }
    audios.addAll(editor['audios'] as List? ?? const []);
    if (editor['study'] is Map) study.addAll(Map<String, dynamic>.from(editor['study'] as Map));
    for (final tag in note.tags) {
      if (!tags.any((t) => t.toLowerCase() == tag.toLowerCase())) tags.add(tag);
    }
  }

  DateTime? earliest(Iterable<DateTime?> dates) => dates.whereType<DateTime>().fold<DateTime?>(
      null, (best, at) => best == null || at.isBefore(best) ? at : best);
  // Fica o lembrete que toca primeiro.
  Note? reminding;
  for (final note in plan.notes) {
    final at = note.reminderAt;
    if (at == null || (note.reminderRepeat == 0 && !at.isAfter(now))) continue;
    if (reminding == null || at.isBefore(reminding.reminderAt!)) reminding = note;
  }

  return Note(
    id: id,
    title: plan.title.trim(),
    body: body.toString(),
    createdAt: earliest(plan.notes.map((n) => n.createdAt)),
    updatedAt: now,
    folder: first.folder,
    tags: tags,
    checklist: plan.notes.any((n) => n.checklist),
    pinned: plan.notes.any((n) => n.pinned),
    favorite: plan.notes.any((n) => n.favorite),
    priority: plan.notes.map((n) => n.priority).reduce((a, b) => a > b ? a : b),
    dueAt: earliest(plan.notes.map((n) => n.dueAt)),
    reminderAt: reminding?.reminderAt,
    reminderRepeat: reminding?.reminderRepeat ?? 0,
    // A aparência é a da primeira nota.
    color: first.color,
    wallpaper: first.wallpaper,
    customWallpaper: first.customWallpaper,
    wallpaperDarkness: first.wallpaperDarkness,
    wallpaperBlur: first.wallpaperBlur,
    textColor: first.textColor,
    font: first.font,
    titleFont: first.titleFont,
    bodyFont: first.bodyFont,
    emoji: first.emoji,
    coverImage: first.coverImage,
    skin: first.skin,
    cardOpacity: first.cardOpacity,
    editor: {
      'styles': marks,
      'tables': tables,
      'code': code,
      if (photos.isNotEmpty) 'photos': photos,
      if (audios.isNotEmpty) 'audios': audios,
      if (study.isNotEmpty) 'study': study,
      if (drawing != null) 'drawing': drawing,
      if (first.editor['align'] is int) 'align': first.editor['align'],
    },
  );
}

/// Trecho que sai de uma nota para virar outra.
class NoteSlice {
  const NoteSlice(this.title, this.body, this.marks, this.photos);
  final String title;
  final String body;
  final List<Map<String, dynamic>> marks;
  final List<String> photos;
}

/// Separa o trecho [start]–[end] de [text]. A primeira linha curta vira o
/// título. Null quando não há nada para levar.
NoteSlice? sliceNote(String text, Object? marks, List<String> photos, int start, int end) {
  while (start < end && text[start].trim().isEmpty) {
    start++;
  }
  while (end > start && text[end - 1].trim().isEmpty) {
    end--;
  }
  if (start >= end) return null;
  final skipped = _photosIn(text.substring(0, start));
  final inside = _photosIn(text.substring(start, end));
  final taken = photos.skip(skipped).take(inside).toList();

  final newline = text.indexOf('\n', start);
  final lineEnd = newline < 0 || newline > end ? end : newline;
  final first = text
      .substring(start, lineEnd)
      .replaceFirst(RegExp(r'^\s*(?:#{1,6}\s+|>\s*|[-*•]\s+(?:\[[ xX]\]\s*)?|\d+[.)]\s+)'), '')
      .replaceAll(RegExp(r'\[\[|\]\]'), '')
      .replaceAll(notoPhotoMarker, '')
      .trim();
  var title = first;
  var bodyStart = start;
  if (first.isNotEmpty && first.length <= 60 && !text.substring(start, lineEnd).contains(notoPhotoMarker)) {
    bodyStart = lineEnd;
    while (bodyStart < end && text[bodyStart].trim().isEmpty) {
      bodyStart++;
    }
  } else if (first.length > 60) {
    // Parágrafo comprido fica inteiro no texto; o título é o começo dele.
    final space = first.lastIndexOf(' ', 48);
    title = '${first.substring(0, space < 16 ? 48 : space)}…';
  }
  if (title.isEmpty) title = 'Parte da nota';
  return NoteSlice(title, text.substring(bodyStart, end), marksWithin(marks, bodyStart, end, 0), taken);
}

/// Título que nenhuma outra nota usa, para a ligação [[assim]] achar a certa.
String freeTitle(String title, Iterable<Note> notes) {
  final taken = {for (final n in notes) if (n.deletedAt == null) foldForSearch(n.title.trim())};
  if (!taken.contains(foldForSearch(title))) return title;
  var n = 2;
  while (taken.contains(foldForSearch('$title ($n)'))) {
    n++;
  }
  return '$title ($n)';
}

/// Pergunta ordem, título e o que fazer com as originais.
Future<JoinPlan?> askJoin(BuildContext context, List<Note> chosen) => showModalBottomSheet<JoinPlan>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _JoinSheet(chosen: chosen),
    );

class _JoinSheet extends StatefulWidget {
  const _JoinSheet({required this.chosen});
  final List<Note> chosen;

  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
  late final notes = List.of(widget.chosen);
  late final title = TextEditingController(text: displayTitle(notes.first));
  bool typed = false;
  bool headings = true;
  bool trash = true;

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  void _move(int from, int to) {
    setState(() {
      notes.insert(to, notes.removeAt(from));
      // O título segue a primeira nota até a pessoa escrever o dela.
      if (!typed) title.text = displayTitle(notes.first);
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom),
        child: CustomScrollView(
          shrinkWrap: true,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NotoSheetTitle(
                    'Juntar ${notes.length} notas',
                    subtitle: 'Arraste para mudar a ordem. A primeira dá a cor, o fundo e a pasta.',
                  ),
                  TextField(
                    controller: title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Título da nota nova'),
                    onChanged: (_) => typed = true,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            SliverReorderableList(
              itemCount: notes.length,
              onReorderItem: _move,
              itemBuilder: (context, index) {
                final note = notes[index];
                final preview = readablePreview(note.body).split('\n').first;
                return ReorderableDelayedDragStartListener(
                  key: ValueKey(note.id),
                  index: index,
                  child: NotoListTile(
                    leading: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    title: Text(displayTitle(note), maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: preview.isEmpty ? null : Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Subir ${displayTitle(note)}',
                          onPressed: index == 0 ? null : () => _move(index, index - 1),
                          icon: const Icon(Icons.arrow_upward_rounded),
                        ),
                        ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(Icons.drag_handle_rounded),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  NotoSwitchTile(
                    title: const Text('Separar com os títulos'),
                    subtitle: const Text('O título de cada nota aparece antes do texto dela'),
                    value: headings,
                    onChanged: (value) => setState(() => headings = value),
                  ),
                  NotoSwitchTile(
                    title: const Text('Mandar as originais para a lixeira'),
                    subtitle: const Text('Desligado, elas continuam onde estão'),
                    value: trash,
                    onChanged: (value) => setState(() => trash = value),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(
                        context,
                        JoinPlan(notes: notes, title: title.text, headings: headings, trashOriginals: trash),
                      ),
                      icon: const Icon(Icons.call_merge_rounded),
                      label: const Text('Juntar'),
                    ),
                  ),
                  SizedBox(height: MediaQuery.viewPaddingOf(context).bottom + 16),
                ],
              ),
            ),
          ],
        ),
      );
}
