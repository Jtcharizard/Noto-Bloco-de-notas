import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'noto_scenes.dart';
import 'noto_skins.dart';
import 'noto_editor.dart';
import 'noto_extras.dart';
import 'noto_features.dart';
import 'noto_models.dart';
import 'noto_power_tools.dart';
import 'noto_library.dart';
import 'noto_secrets.dart';
import 'noto_settings.dart';
import 'noto_rhythm.dart';
import 'noto_evolution_page.dart';
import 'noto_habits.dart';
import 'noto_join.dart';
import 'noto_smart.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';
import 'noto_dictation.dart';
import 'noto_tasks.dart';
import 'noto_vault.dart';

enum _NoteScope { all, favorites, pinned }

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final AppStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int sortOrder = 0;

  // Saudação sorteada do período atual (manhã, tarde, noite ou madrugada):
  // uma por abertura do app, e outra quando pedir nos Ajustes.
  NotoGreeting _greeting = NotoGreeting.pick();
  final _searchFocus = FocusNode();

  final Set<String> selectedIds = {};
  void _select(Note note) => setState(() {
    NotoHaptics.selectionClick();
    if (!selectedIds.add(note.id)) selectedIds.remove(note.id);
  });
  Future<String?> _askText(String title, String label, String action) async {
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => value = v.trim(),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) Navigator.pop(ctx, v.trim());
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (value.isNotEmpty) Navigator.pop(ctx, value);
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  /// Lista para escolher uma pasta ou tag que já existe, ou criar outra.
  Future<String?> _pickFromList(
    String title,
    List<String> items,
    IconData icon,
    String createLabel,
    Future<String?> Function() create,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * .7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                children: [
                  NotoSheetTitle(title),
                  NotoListTile(
                    leading: const Icon(Icons.add_rounded),
                    title: Text(createLabel),
                    onTap: () => Navigator.pop(ctx, '\u0000novo'),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  MediaQuery.viewPaddingOf(ctx).bottom + 12,
                ),
                children: [
                  for (final item in items)
                    NotoListTile(
                      leading: Icon(icon),
                      title: Text(item),
                      onTap: () => Navigator.pop(ctx, item),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (picked == '\u0000novo') return create();
    return picked;
  }

  /// Barra que aparece ao selecionar notas: ações principais com ícone e
  /// nome, e o resto em "Mais".
  Widget _selectionBar() {
    final cs = Theme.of(context).colorScheme;
    final chosen = _active.where((n) => selectedIds.contains(n.id)).toList();
    final allPinned = chosen.isNotEmpty && chosen.every((n) => n.pinned);
    final allSelected = _visible.every((n) => selectedIds.contains(n.id));
    Widget action(String id, IconData icon, String label, {bool danger = false}) =>
        Expanded(
          child: InkWell(
            borderRadius: skinRadius(14),
            onTap: () => id == 'more' ? _moreBulk(chosen) : _bulk(id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: danger ? cs.error : cs.onSurface),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: danger ? cs.error : cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    return Material(
      color: cs.surfaceContainerHigh,
      elevation: 6,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.vertical(top: skinRad(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Cancelar seleção',
                    onPressed: () => setState(selectedIds.clear),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Text(
                      selectedIds.length == 1
                          ? '1 nota selecionada'
                          : '${selectedIds.length} notas selecionadas',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      if (allSelected) {
                        selectedIds.clear();
                      } else {
                        selectedIds.addAll(_visible.map((n) => n.id));
                      }
                    }),
                    child: Text(allSelected ? 'Desmarcar' : 'Todas'),
                  ),
                ],
              ),
              Row(
                children: [
                  action('move', Icons.drive_file_move_outline, 'Pasta'),
                  action(
                    'pin',
                    allPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    allPinned ? 'Desfixar' : 'Fixar',
                  ),
                  // Com duas ou mais, juntar vale mais que arquivar (que
                  // continua em Mais).
                  if (chosen.length >= 2)
                    action('merge', Icons.call_merge_rounded, 'Juntar')
                  else
                    action('archive', Icons.archive_outlined, 'Arquivar'),
                  action(
                    'trash',
                    Icons.delete_outline_rounded,
                    'Lixeira',
                    danger: true,
                  ),
                  action('more', Icons.more_horiz_rounded, 'Mais'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _moreBulk(List<Note> chosen) async {
    final allFavorite = chosen.isNotEmpty && chosen.every((n) => n.favorite);
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        Widget tile(String id, IconData icon, String label) => _HubTile(
          icon: icon,
          label: label,
          onTap: () => Navigator.pop(ctx, id),
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            MediaQuery.viewPaddingOf(ctx).bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NotoSheetTitle(chosen.length == 1
                    ? 'Mais para 1 nota'
                    : 'Mais para ${chosen.length} notas'),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.15 / math.sqrt(notoTextGrowth(ctx)),
                children: [
                  tile('tag', Icons.label_outline_rounded, 'Adicionar tag'),
                  tile(
                    'favorite',
                    allFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    allFavorite ? 'Desfavoritar' : 'Favoritar',
                  ),
                  tile('share', Icons.ios_share_rounded, 'Compartilhar'),
                  if (chosen.length >= 2)
                    tile('archive', Icons.archive_outlined, 'Arquivar'),
                  tile('vault', Icons.lock_outline_rounded, 'Cofre'),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (choice != null && mounted) await _bulk(choice);
  }

  /// Junta as notas escolhidas numa nova, na ordem e do jeito que a pessoa
  /// decidir na janela.
  Future<void> _mergeNotes() async {
    // Na ordem em que foram tocadas, não na da tela.
    final byId = {for (final n in _active) n.id: n};
    final chosen = [
      for (final id in selectedIds)
        if (byId[id] != null) byId[id]!,
    ];
    if (chosen.length < 2) return;
    final plan = await askJoin(context, chosen);
    if (plan == null || !mounted) return;
    final store = widget.store;
    final merged = joinNotes(
      plan,
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      now: DateTime.now(),
    );
    final before = [for (final n in plan.notes) (n, n.reminderAt, n.reminderRepeat)];
    store.addFromExisting(merged);
    if (plan.trashOriginals) {
      for (final note in plan.notes) {
        store.cancelReminder(note);
        note.deletedAt = DateTime.now();
      }
    } else {
      // As originais ficam: o lembrete toca só nelas, não em dobro.
      merged
        ..reminderAt = null
        ..reminderRepeat = 0;
    }
    await store.save();
    if (merged.reminderAt != null) await store.refreshReminder(merged);
    if (!mounted) return;
    setState(selectedIds.clear);
    await _openNote(merged);
    if (!mounted || !store.notes.contains(merged) || merged.deletedAt != null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        persist: false,
        content: Text('${plan.notes.length} notas viraram uma'),
        action: SnackBarAction(
          label: 'Separar de novo',
          onPressed: () async {
            store.cancelReminder(merged);
            // Vai para a lixeira, e não embora: ela pode ter sido editada.
            merged.deletedAt = DateTime.now();
            for (final (note, at, repeat) in before) {
              note
                ..deletedAt = null
                ..reminderAt = at
                ..reminderRepeat = repeat;
            }
            await store.save();
            for (final (note, at, _) in before) {
              if (at != null) await store.refreshReminder(note);
            }
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  Future<void> _bulk(String action) async {
    final chosen = _active.where((n) => selectedIds.contains(n.id)).toList();
    if (chosen.isEmpty) return;
    if (action == 'merge') {
      await _mergeNotes();
      return;
    }
    if (action == 'share') {
      final text = chosen
          .map((n) => '${displayTitle(n)}\n${readablePreview(n.body)}')
          .join('\n\n———\n\n');
      await Share.share(text);
      if (mounted) setState(selectedIds.clear);
      return;
    }
    final allFavorite = chosen.every((n) => n.favorite);
    final allPinned = chosen.every((n) => n.pinned);
    String? destination;
    String? newTag;
    if (action == 'move') {
      destination = await _pickFromList(
        'Mover para a pasta',
        _allFolders,
        Icons.folder_outlined,
        'Nova pasta',
        () => _askText('Nova pasta', 'Nome da pasta', 'Criar'),
      );
      if (destination == null || !mounted) return;
      destination = _cleanFolder(destination);
      if (destination.isEmpty) return;
      savedFolders.add(destination);
      await _saveCollections();
    }
    if (action == 'tag') {
      newTag = await _pickFromList(
        'Adicionar tag',
        _allTags,
        Icons.label_outline_rounded,
        'Nova tag',
        () => _askText('Nova tag', 'Nome da tag', 'Criar'),
      );
      if (newTag == null || !mounted) return;
      newTag = newTag.replaceAll('#', '').trim();
      if (newTag.isEmpty) return;
      savedTags.add(newTag);
      await _saveCollections();
    }
    if (action == 'vault') {
      final ready = await ensureVault(context, widget.store);
      if (!ready || !mounted) return;
    }

    // Guarda como estava, para o "Desfazer".
    final before = [
      for (final note in chosen)
        (note, note.archived, note.deletedAt, note.reminderAt, note.reminderRepeat),
    ];
    for (final note in chosen) {
      if (action == 'move') note.folder = destination!;
      if (action == 'favorite') note.favorite = !allFavorite;
      if (action == 'pin') note.pinned = !allPinned;
      if (action == 'archive') note.archived = true;
      if (action == 'vault') note.locked = true;
      if (action == 'tag' &&
          !note.tags.any((t) => t.toLowerCase() == newTag!.toLowerCase())) {
        note.tags = [...note.tags, newTag!];
      }
      if (action == 'trash') {
        widget.store.cancelReminder(note);
        note.deletedAt = DateTime.now();
      }
      note.updatedAt = DateTime.now();
    }
    await widget.store.save();
    if (action == 'vault') {
      for (final note in chosen) {
        await widget.store.refreshReminder(note);
      }
    }
    if (!mounted) return;
    setState(selectedIds.clear);
    final count = chosen.length;
    final message = switch (action) {
      'archive' => count == 1 ? '1 nota arquivada' : '$count notas arquivadas',
      'trash' => count == 1
          ? '1 nota na lixeira'
          : '$count notas na lixeira',
      'vault' => count == 1
          ? '1 nota guardada no cofre'
          : '$count notas guardadas no cofre',
      _ => count == 1 ? '1 nota atualizada' : '$count notas atualizadas',
    };
    final undoable = action == 'archive' || action == 'trash';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: Text(message),
        action: undoable
            ? SnackBarAction(
                label: 'Desfazer',
                onPressed: () async {
                  for (final item in before) {
                    item.$1
                      ..archived = item.$2
                      ..deletedAt = item.$3
                      ..reminderAt = item.$4
                      ..reminderRepeat = item.$5;
                  }
                  await widget.store.save();
                  for (final item in before) {
                    if (item.$4 != null) await widget.store.refreshReminder(item.$1);
                  }
                  if (mounted) setState(() {});
                },
              )
            : null,
      ),
    );
  }


  bool searching = false;
  String query = '';
  _NoteScope scope = _NoteScope.all;
  String? folder;
  String? tag;
  bool reminderOnly = false;
  bool checklistOnly = false;
  bool dueOnly = false;
  bool overdueOnly = false;
  int priorityFilter = 0;
  DateTime? updatedFrom;
  DateTime? updatedTo;

  final Set<String> savedFolders = {'Geral'};
  final Set<String> savedTags = {};

  StreamSubscription<Uri?>? _widgetClicks;

  @override
  void initState() {
    super.initState();
    _loadCollections();
    _searchFocus.addListener(() {
      if (!mounted) return;
      // A busca "abre" quando o campo ganha foco e "fecha" quando perde
      // o foco com o texto vazio: o botão Voltar fecha a busca antes de sair.
      if (_searchFocus.hasFocus) {
        if (!searching) setState(() => searching = true);
      } else if (query.isEmpty) {
        if (searching) setState(() => searching = false);
      }
    });
    _listenToQuickWidget();
    _listenToShares();
    _setupShortcuts();
    _noteRequests = noteOpenRequests.stream.listen(_openById);
    _snoozes = snoozeRequests.stream.listen(_snooze);
    final snooze = pendingSnooze;
    if (snooze != null) {
      pendingSnooze = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _snooze(snooze));
    }
    final pending = pendingNoteOpen;
    if (pending != null) {
      pendingNoteOpen = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openById(pending));
    }
  }

  StreamSubscription<String>? _noteRequests;
  StreamSubscription<(String, int)>? _snoozes;
  final _scroll = ScrollController();

  /// "Adiar" na notificação: marca de novo e avisa.
  Future<void> _snooze((String, int) request) async {
    final at = await widget.store.snoozeReminder(request.$1, request.$2);
    if (!mounted || at == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 2),
        content: Text('Lembrete adiado para ${DateFormat('HH:mm').format(at)}'),
      ),
    );
  }

  void _scrollToTop() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Note _blankNote({bool checklist = false}) => Note(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    title: '',
    body: checklist ? '- [ ] ' : '',
    updatedAt: DateTime.now(),
    checklist: checklist,
    folder: folder ?? 'Geral',
    font: widget.store.defaultNoteFont,
    color: widget.store.newNoteColor,
  );

  Future<void> _pickAvatar() async {
    final picked = await pickAvatar(
      context,
      current: widget.store.userAvatar,
    );
    if (picked == null || !mounted) return;
    setState(() => widget.store.userAvatar = picked);
    await widget.store.save();
  }

  /// Nota do dia (como no Obsidian e no Logseq): uma por dia, na pasta Diário.
  Future<void> _openToday() async {
    final now = DateTime.now();
    final key = dayKey(now);
    for (final note in widget.store.notes) {
      if (note.deletedAt == null && note.editor['daily'] == key) {
        if (note.locked) {
          final ok = await unlockVault(context, widget.store);
          if (!ok || !mounted) return;
        }
        await _openNote(note);
        return;
      }
    }
    savedFolders.add('Diário');
    await _saveCollections();
    if (!mounted) return;
    final weekday = longDatePt(now).split(',').first;
    final note = Note(
      id: now.microsecondsSinceEpoch.toString(),
      title: '${weekday[0].toUpperCase()}${weekday.substring(1)}, '
          '${DateFormat('dd/MM/yyyy').format(now)}',
      body: '',
      updatedAt: now,
      folder: 'Diário',
      font: widget.store.defaultNoteFont,
      color: widget.store.newNoteColor,
      editor: {'daily': key},
    );
    await _openNote(note, isNew: true);
  }

  /// Barra de baixo da tela inicial: um caminho só para cada coisa —
  /// Menu, Buscar, nova nota, Tarefas e Ajustes.
  Widget _homeBar({required int archived, required int trash}) {
    final cs = Theme.of(context).colorScheme;
    final skin = NotoSkin.current;
    final pending = _active
        .where((n) => !n.locked)
        .fold<int>(0, (sum, n) => sum + countPendingTasks(n.body));
    Widget item(String label, Widget icon, VoidCallback onTap) => Expanded(
      child: Tooltip(
        message: label,
        child: NotoTapScale(
          scale: .92,
          child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 28, child: Center(child: icon)),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
    final onPrimary = cs.primary.computeLuminance() > .4
        ? const Color(0xFF111111)
        : Colors.white;
    final list = widget.store.plusAction == 2;
    return Material(
      color: cs.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: skin.hardShadow || skin.glow
                  ? cs.primary
                  : cs.outlineVariant,
              width: skin.border,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            // Com letra enorme os nomes se atropelavam; os ícones e a
            // dica de toque longo continuam no tamanho cheio.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Row(
              children: [
                item(
                  'Menu',
                  const Icon(Icons.apps_rounded),
                  () => _openHub(archived: archived, trash: trash),
                ),
                item('Buscar', const Icon(Icons.search_rounded), () {
                  setState(() => searching = true);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _searchFocus.requestFocus();
                  });
                }),
                Expanded(
                  child: Center(
                    child: Tooltip(
                      message: list
                          ? 'Nova lista (segure para nota em branco)'
                          : 'Nova nota (segure para lista de tarefas)',
                      child: Material(
                        color: cs.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: skinRadius(16),
                          side: skin.hardShadow
                              ? BorderSide(
                                  color: cs.onSurface,
                                  width: skin.border,
                                )
                              : BorderSide.none,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: _createNote,
                          // Segurar o + cria direto o outro tipo de nota.
                          onLongPress: () {
                            NotoHaptics.mediumImpact();
                            _createNote(direct: list ? 'blank' : 'checklist');
                          },
                          child: SizedBox(
                            width: 60,
                            height: 48,
                            child: Icon(
                              Icons.add_rounded,
                              size: 30,
                              color: onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                item(
                  'Tarefas',
                  Badge(
                    isLabelVisible: pending > 0,
                    label: Text('$pending'),
                    child: const Icon(Icons.checklist_rounded),
                  ),
                  _openTasks,
                ),
                item(
                  'Ajustes',
                  const Icon(Icons.settings_outlined),
                  _openSettings,
                ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  void _openTasks() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AllTasksPage(store: widget.store, onOpen: _openNote),
    ),
  );

  /// Atalhos ao segurar o ícone do Noto: Nova nota, Nova lista e Buscar.
  void _setupShortcuts() {
    try {
      const actions = QuickActions();
      actions.initialize((type) {
        if (!mounted) return;
        if (type == 'buscar') {
          setState(() => searching = true);
          _searchFocus.requestFocus();
          return;
        }
        if (type == 'hoje') {
          _openToday();
          return;
        }
        if (type == 'ultima') {
          final recent = _active
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          if (recent.isNotEmpty) _openNote(recent.first);
          return;
        }
        if (type == 'ditar') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditorPage(
                store: widget.store,
                note: _blankNote(),
                isNew: true,
                startDictation: true,
              ),
            ),
          );
          return;
        }
        _openNote(_blankNote(checklist: type == 'nova-lista'), isNew: true);
      });
      actions.setShortcutItems(const [
        ShortcutItem(type: 'nova-nota', localizedTitle: 'Nova nota'),
        ShortcutItem(type: 'nova-lista', localizedTitle: 'Nova lista de tarefas'),
        ShortcutItem(type: 'hoje', localizedTitle: 'Nota de hoje'),
        ShortcutItem(type: 'ultima', localizedTitle: 'Última nota editada'),
        ShortcutItem(type: 'ditar', localizedTitle: 'Ditar uma nota'),
      ]);
    } catch (_) {
      /* Sem atalhos nesta plataforma. */
    }
  }
  final _searchController = TextEditingController();

  /// Abre a nota do lembrete tocado. Nota do cofre pede a senha antes.
  Future<void> _openById(String id) async {
    Note? note;
    for (final item in widget.store.notes) {
      if (item.id == id && item.deletedAt == null) {
        note = item;
        break;
      }
    }
    if (note == null || !mounted) return;
    // Vindo de uma nota popup: pega o texto mais novo antes de abrir.
    await widget.store.applyPopupEdits();
    if (!mounted) return;
    if (note.locked) {
      final ok = await unlockVault(context, widget.store);
      if (!ok || !mounted) return;
    }
    await _openNote(note);
  }

  static const _shareChannel = MethodChannel('noto/share');

  /// Texto compartilhado de outro app ("Compartilhar > Noto") vira uma nota.
  Future<void> _listenToShares() async {
    _shareChannel.setMethodCallHandler((call) async {
      if (call.method == 'sharedText') await _takeShared();
    });
    await _takeShared();
  }

  Future<void> _takeShared() async {
    try {
      final data = await _shareChannel.invokeMapMethod<String, dynamic>(
        'takeSharedText',
      );
      final text = (data?['text'] as String?)?.trim() ?? '';
      if (text.isEmpty || !mounted) return;
      final subject = (data?['subject'] as String?)?.trim() ?? '';
      final firstLine = text.split('\n').first.trim();
      final title = subject.isNotEmpty
          ? subject
          : firstLine.length <= 60
          ? firstLine
          : '${firstLine.substring(0, 57)}…';
      final body = subject.isNotEmpty || text.contains('\n')
          ? text
          : (firstLine.length <= 60 ? '' : text);
      final note = Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: subject.isNotEmpty ? text : body,
        updatedAt: DateTime.now(),
        folder: folder ?? 'Geral',
        font: widget.store.defaultNoteFont,
      );
      await _openNote(note, isNew: true);
    } catch (_) {
      /* Sem compartilhamento nesta plataforma. */
    }
  }

  @override
  void dispose() {
    _widgetClicks?.cancel();
    _noteRequests?.cancel();
    _snoozes?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _shareChannel.setMethodCallHandler(null);
    super.dispose();
  }

  /// O widget "Nova nota" abre o app com noto://nova-nota.
  Future<void> _listenToQuickWidget() async {
    try {
      _widgetClicks = HomeWidget.widgetClicked.listen(_handleWidgetUri);
      _handleWidgetUri(await HomeWidget.initiallyLaunchedFromHomeWidget());
    } catch (_) {
      /* Sem widgets nesta plataforma. */
    }
  }

  /// Toques nos widgets: nova nota, nova lista, abrir uma nota ou as tarefas.
  void _handleWidgetUri(Uri? uri) {
    if (uri == null || !mounted) return;
    switch (uri.host) {
      case 'nova-nota':
        _openNote(_blankNote(), isNew: true);
      case 'nova-lista':
        _openNote(_blankNote(checklist: true), isNew: true);
      case 'abrir':
        final id = uri.queryParameters['id'];
        if (id != null) _openById(id);
      case 'tarefas':
        _openTasks();
      case 'hoje':
        _openToday();
      case 'ditar':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EditorPage(
              store: widget.store,
              note: _blankNote(),
              isNew: true,
              startDictation: true,
            ),
          ),
        );
      case 'buscar':
        setState(() => searching = true);
    }
  }

  Future<void> _loadCollections() async {
    final prefs = await SharedPreferences.getInstance();
    final folders = prefs.getStringList('notoSavedFolders') ?? const <String>[];
    final tags = prefs.getStringList('notoSavedTags') ?? const <String>[];
    if (!mounted) return;
    setState(() {
      sortOrder = prefs.getInt('notoSortOrder') ?? 0;
      savedFolders.addAll(folders.where((item) => item.trim().isNotEmpty));
      savedTags.addAll(tags.where((item) => item.trim().isNotEmpty));
    });
  }

  Future<void> _saveCollections() async {
    final prefs = await SharedPreferences.getInstance();
    final folders = savedFolders.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final tags = savedTags.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    await prefs.setStringList('notoSavedFolders', folders);
    await prefs.setStringList('notoSavedTags', tags);
  }

  bool _isOverdue(Note note) {
    final due = note.dueAt;
    if (due == null) return false;
    return DateUtils.dateOnly(due).isBefore(DateUtils.dateOnly(DateTime.now()));
  }

  List<Note> get _active => widget.store.notes
      .where((note) => note.deletedAt == null && !note.archived && !note.locked)
      .toList();

  List<Note> get _visible {
    final normalized = foldForSearch(query.trim());
    final list = _active.where((note) {
      if (scope == _NoteScope.favorites && !note.favorite) return false;
      if (scope == _NoteScope.pinned && !note.pinned) return false;
      if (folder != null && !_inFolder(note.folder, folder!)) return false;
      if (tag != null &&
          !note.tags.any((item) => item.toLowerCase() == tag!.toLowerCase())) {
        return false;
      }
      if (reminderOnly && note.reminderAt == null) return false;
      if (checklistOnly && !note.checklist) return false;
      if (dueOnly && note.dueAt == null) return false;
      if (overdueOnly && !_isOverdue(note)) return false;
      if (priorityFilter > 0 && note.priority != priorityFilter) return false;
      if (updatedFrom != null) {
        final start = DateTime(
          updatedFrom!.year,
          updatedFrom!.month,
          updatedFrom!.day,
        );
        if (note.updatedAt.isBefore(start)) return false;
      }
      if (updatedTo != null) {
        final end = DateTime(
          updatedTo!.year,
          updatedTo!.month,
          updatedTo!.day,
          23,
          59,
          59,
        );
        if (note.updatedAt.isAfter(end)) return false;
      }
      if (normalized.isEmpty) return true;
      // "#escola" busca só nas tags.
      if (normalized.startsWith('#') && normalized.length > 1) {
        final wanted = normalized.substring(1);
        return note.tags.any((item) => foldForSearch(item).startsWith(wanted));
      }
      // Várias palavras: todas precisam aparecer, em qualquer ordem.
      final haystack = [
        foldForSearch(note.title),
        foldForSearch(note.body),
        foldForSearch(note.folder),
        ...note.tags.map(foldForSearch),
        _attachmentText(note),
      ].join(' ');
      return normalized
          .split(RegExp(r'\s+'))
          .where((word) => word.isNotEmpty)
          .every(haystack.contains);
    }).toList();

    // Com busca, notas que têm a palavra no título aparecem primeiro.
    final firstWord = normalized.split(RegExp(r'\s+')).first;
    bool inTitle(Note note) =>
        firstWord.isNotEmpty && foldForSearch(note.title).contains(firstWord);
    list.sort((a, b) {
      if (normalized.isNotEmpty && inTitle(a) != inTitle(b)) {
        return inTitle(a) ? -1 : 1;
      }
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      if (sortOrder == 1) return a.updatedAt.compareTo(b.updatedAt);
      if (sortOrder == 2) {
        return foldForSearch(displayTitle(a))
            .compareTo(foldForSearch(displayTitle(b)));
      }
      if (sortOrder == 3) {
        return foldForSearch(displayTitle(b))
            .compareTo(foldForSearch(displayTitle(a)));
      }
      if (sortOrder == 4) return b.createdAt.compareTo(a.createdAt);
      if (sortOrder == 6) {
        final ad = a.dueAt, bd = b.dueAt;
        if (ad == null && bd == null) return b.updatedAt.compareTo(a.updatedAt);
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      }
      if (sortOrder == 5) return a.createdAt.compareTo(b.createdAt);
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  /// Quantas arquivadas têm o que a pessoa procurou: a busca não olha lá, e
  /// parecia que a nota tinha sumido.
  int _archivedMatches() {
    final wanted = foldForSearch(query.trim());
    if (wanted.isEmpty) return 0;
    return widget.store.notes
        .where((n) => n.archived && n.deletedAt == null && !n.locked)
        .where((n) => foldForSearch('${n.title} ${n.body}').contains(wanted))
        .length;
  }

  bool get _hasFilters =>
      scope != _NoteScope.all ||
      folder != null ||
      tag != null ||
      reminderOnly ||
      checklistOnly ||
      dueOnly ||
      overdueOnly ||
      priorityFilter > 0 ||
      updatedFrom != null ||
      updatedTo != null;

  void _clearFilters() => setState(() {
    scope = _NoteScope.all;
    folder = null;
    tag = null;
    reminderOnly = false;
    checklistOnly = false;
    dueOnly = false;
    overdueOnly = false;
    priorityFilter = 0;
    updatedFrom = null;
    updatedTo = null;
  });

  bool get _hasWallpaper {
    final custom = widget.store.customWallpaper;
    return widget.store.wallpaper > 0 ||
        FileCache.exists(custom);
  }

  List<String> get _allFolders {
    final values = <String>{...savedFolders};
    for (final note in _active) {
      if (note.folder.trim().isNotEmpty) values.add(note.folder.trim());
    }
    return values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  List<String> get _allTags {
    final values = <String>{...savedTags};
    for (final note in _active) {
      for (final item in note.tags) {
        if (item.trim().isNotEmpty) values.add(item.trim());
      }
    }
    return values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> _openNote(Note note, {bool isNew = false}) async {
    if (query.trim().isNotEmpty) widget.store.rememberSearch(query);
    await Navigator.push<bool>(
      context,
      notoRoute<bool>(
        EditorPage(store: widget.store, note: note, isNew: isNew),
        skin: note.skin == null
            ? null
            : NotoSkin.skinForNote(note.skin, widget.store.skin),
      ),
    );
  }

  /// Confirma a fonte da nota nova antes de criar: mostra o padrão com
  /// uma amostra e deixa trocar na hora, entre as 84 fontes do app.
  /// A troca vale só para esta nota; o padrão continua o mesmo.
  /// Retorna null quando a pessoa desiste de criar.
  Future<int?> _confirmNewNoteFont() async {
    final store = widget.store;
    var chosen = store.defaultNoteFont;
    return showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              20,
              16,
              MediaQuery.viewPaddingOf(sheetContext).bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NotoSheetTitle('Fonte da nota nova'),
                const Text(
                  'A nota já nasce com a fonte padrão. Dá para trocar '
                  'só desta vez.',
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: skinRadius(14),
                  ),
                  child: Text(
                    'Minha próxima grande ideia',
                    style: TextStyle(
                      fontFamily: NotoAppearance.familyAt(chosen),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                NotoListTile(
                  leading: const Icon(Icons.font_download_outlined),
                  title: Text(NotoAppearance.fonts[chosen].name),
                  subtitle: chosen == store.defaultNoteFont
                      ? const Text('Fonte padrão das notas novas')
                      : const Text('Só para esta nota'),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showModalBottomSheet<int>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) =>
                            FontPickerSheet(selected: chosen),
                      );
                      if (picked != null) {
                        setModalState(() => chosen = picked);
                      }
                    },
                    child: const Text('Trocar fonte'),
                  ),
                ),
                if (chosen != store.defaultNoteFont)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () =>
                          setModalState(() => chosen = store.defaultNoteFont),
                      child: const Text('Voltar para a padrão'),
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext, chosen),
                        child: const Text('Criar nota'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createNote({String? direct}) async {
    final shortcut = direct ??
        switch (widget.store.plusAction) {
          1 => 'blank',
          2 => 'checklist',
          _ => null,
        };
    var canPaste = false;
    if (shortcut == null) {
      try {
        canPaste = await Clipboard.hasStrings();
      } catch (_) {
        /* Sem área de transferência (ex.: testes). */
      }
      if (!mounted) return;
    }
    final choice = shortcut ?? await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => NotoSheetBody(
        title: 'Nova nota',
        children: [
            
            _CreateRow(
              icon: Icons.note_add_outlined,
              title: 'Em branco',
              subtitle: folder != null
                  ? 'Vai para a pasta $folder'
                  : tag != null
                  ? 'Já vem com a tag #$tag'
                  : 'Nota vazia',
              onTap: () => Navigator.pop(sheetContext, 'blank'),
            ),
            _CreateRow(
              icon: Icons.checklist_rounded,
              title: 'Lista de tarefas',
              subtitle: 'Com caixas para marcar',
              onTap: () => Navigator.pop(sheetContext, 'checklist'),
            ),
            if (canPaste)
              _CreateRow(
                icon: Icons.content_paste_rounded,
              title: 'Colar o que copiei',
                subtitle: 'Cria a nota com o texto copiado',
                onTap: () => Navigator.pop(sheetContext, 'paste'),
              ),
            // Os modelos prontos sempre existem, então a opção aparece
            // mesmo sem nenhum modelo salvo (antes ela sumia e os modelos
            // prontos ficavam inalcançáveis).
            _CreateRow(
              icon: Icons.dashboard_customize_outlined,
              title: 'Usar um modelo',
              subtitle: widget.store.templates.isEmpty
                  ? '${starterTemplates.length} modelos prontos'
                  : '${widget.store.templates.length} ${widget.store.templates.length == 1 ? 'modelo salvo' : 'modelos salvos'} + ${starterTemplates.length} prontos',
              onTap: () => Navigator.pop(sheetContext, 'template'),
            ),
          ],
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'template') {
      await _pickTemplate();
      return;
    }

    var pasted = '';
    if (choice == 'paste') {
      pasted = ((await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '')
          .replaceAll('\r\n', '\n')
          .trim();
      if (!mounted) return;
      if (pasted.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: Duration(seconds: 2), content: Text('Não tem texto copiado.')),
        );
        return;
      }
    }
    // Texto colado: a primeira linha curta vira o título.
    var pastedTitle = '';
    if (pasted.isNotEmpty) {
      final lines = pasted.split('\n');
      if (lines.length > 1 && lines.first.trim().length <= 60) {
        pastedTitle = lines.first.trim();
        pasted = lines.skip(1).join('\n').trim();
      }
    }
    final checklist =
        choice == 'checklist' || (pasted.isNotEmpty && hasTaskLines(pasted));
    final targetFolder = folder ?? 'Geral';
    final targetTags = tag == null ? <String>[] : <String>[tag!];
    savedFolders.add(targetFolder);
    savedTags.addAll(targetTags);
    await _saveCollections();
    // Só pergunta a fonte para quem ligou isso nos Ajustes.
    final confirmedFont = widget.store.askNoteFont
        ? await _confirmNewNoteFont()
        : widget.store.defaultNoteFont;
    if (confirmedFont == null || !mounted) return;

    final note = Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: pastedTitle,
      body: pasted.isNotEmpty ? pasted : (checklist ? '- [ ] ' : ''),
      updatedAt: DateTime.now(),
      folder: targetFolder,
      tags: targetTags,
      checklist: checklist,
      font: confirmedFont,
      color: widget.store.newNoteColor,
    );
    await _openNote(note, isNew: true);
  }

  Future<void> _pickTemplate() async {
    final selected = await showModalBottomSheet<NotoTemplate>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: NotoSheetTitle('Meus modelos'),
              ),
              if (widget.store.templates.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Text('Nenhum modelo seu ainda.'),
                ),
              for (final template in widget.store.templates)
                NotoListTile(
                  leading: Text(
                    template.emoji.isEmpty ? '📄' : template.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                  title: Text(template.name),
                  subtitle: template.title.trim().isEmpty
                      ? null
                      : Text(template.title, maxLines: 1),
                  onTap: () => Navigator.pop(sheetContext, template),
                  trailing: IconButton(
                    tooltip: 'Apagar modelo',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await widget.store.deleteTemplate(template);
                      setModalState(() {});
                    },
                  ),
                ),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 6, 4, 0),
                child: Text(
                  'Para criar um modelo seu, abra uma nota e use o menu ⋮ > '
                  'Salvar como modelo.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 6),
                child: Text(
                  'Prontos para usar',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              for (final template in starterTemplates)
                NotoListTile(
                  leading: Text(
                    template.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                  title: Text(template.name),
                  subtitle: Text(
                    template.checklist ? 'Lista de tarefas' : 'Nota com seções',
                  ),
                  onTap: () => Navigator.pop(sheetContext, template),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    // O modelo também passa pela confirmação da fonte, como a nota nova.
    final confirmedFont = await _confirmNewNoteFont();
    if (confirmedFont == null || !mounted) return;
    final note = widget.store.noteFromTemplate(
      selected,
      folder: folder ?? 'Geral',
      tags: tag == null ? const [] : [tag!],
      font: confirmedFont,
    );
    await _openNote(note, isNew: true);
  }

  Future<String?> _askName(
    String title,
    String hint, {
    String initial = '',
    String action = 'Criar',
  }) async {
    final controller = TextEditingController(text: initial);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (text) {
            final clean = text.trim();
            if (clean.isNotEmpty) Navigator.pop(dialogContext, clean);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final clean = controller.text.trim();
              if (clean.isNotEmpty) Navigator.pop(dialogContext, clean);
            },
            child: Text(action),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  Future<void> _createFolder() async {
    final raw = await _askName('Nova pasta', 'Ex.: Escola/Química');
    if (raw == null) return;
    final clean = raw
        .split('/')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join('/');
    if (clean.isEmpty) return;
    savedFolders.add(clean);
    await _saveCollections();
    if (!mounted) return;
    setState(() {
      scope = _NoteScope.all;
      folder = clean;
      tag = null;
    });
  }

  Future<void> _createTag() async {
    final raw = await _askName('Nova tag', 'Ex.: prova');
    if (raw == null) return;
    final clean = raw.replaceAll('#', '').trim();
    if (clean.isEmpty) return;
    savedTags.add(clean);
    await _saveCollections();
    if (!mounted) return;
    setState(() {
      scope = _NoteScope.all;
      tag = clean;
      folder = null;
    });
  }

  String _attachmentText(Note note) {
    final parts = <String>[];
    for (final table in (note.editor['tables'] as List?) ?? const []) {
      for (final row in ((table as Map)['cells'] as List?) ?? const []) {
        parts.addAll((row as List).map((cell) => cell.toString()));
      }
    }
    for (final code in (note.editor['code'] as List?) ?? const []) {
      parts.add(((code as Map)['text'] ?? '').toString());
    }
    return foldForSearch(parts.join(' '));
  }

  String _cleanFolder(String raw) => raw
      .split('/')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('/');

  bool _inFolder(String value, String target) =>
      value == target || value.startsWith('$target/');

  Future<void> _renameFolder(String old) async {
    final raw = await _askName(
      'Renomear pasta',
      'Novo nome',
      initial: old,
      action: 'Salvar',
    );
    if (raw == null) return;
    final clean = _cleanFolder(raw);
    if (clean.isEmpty || clean == old) return;
    String swap(String value) =>
        _inFolder(value, old) ? clean + value.substring(old.length) : value;
    for (final note in widget.store.notes) {
      note.folder = swap(note.folder);
    }
    final renamed = savedFolders.map(swap).toSet();
    savedFolders
      ..clear()
      ..addAll(renamed);
    if (folder != null) folder = swap(folder!);
    final emoji = widget.store.folderEmojis.remove(old);
    if (emoji != null) widget.store.folderEmojis[clean] = emoji;
    await _saveCollections();
    await widget.store.save();
    if (mounted) setState(() {});
  }

  Future<bool> _confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(action),
            ),
          ],
        ),
      ) ==
      true;

  Future<void> _deleteFolder(String old) async {
    final ok = await _confirm(
      'Apagar a pasta "$old"?',
      'As notas não são apagadas. Elas vão para a pasta Geral.',
      'Apagar pasta',
    );
    if (!ok) return;
    for (final note in widget.store.notes) {
      if (_inFolder(note.folder, old)) note.folder = 'Geral';
    }
    savedFolders.removeWhere((value) => _inFolder(value, old));
    if (folder != null && _inFolder(folder!, old)) folder = null;
    await _saveCollections();
    await widget.store.save();
    if (mounted) setState(() {});
  }

  Future<void> _renameTag(String old) async {
    final raw = await _askName(
      'Renomear tag',
      'Novo nome',
      initial: old,
      action: 'Salvar',
    );
    if (raw == null) return;
    final clean = raw.replaceAll('#', '').trim();
    if (clean.isEmpty || clean == old) return;
    for (final note in widget.store.notes) {
      final next = <String>[];
      for (final item in note.tags) {
        final value = item.toLowerCase() == old.toLowerCase() ? clean : item;
        if (!next.any((e) => e.toLowerCase() == value.toLowerCase())) {
          next.add(value);
        }
      }
      note.tags = next;
    }
    savedTags
      ..removeWhere((value) => value.toLowerCase() == old.toLowerCase())
      ..add(clean);
    if (tag != null && tag!.toLowerCase() == old.toLowerCase()) tag = clean;
    await _saveCollections();
    await widget.store.save();
    if (mounted) setState(() {});
  }

  Future<void> _deleteTag(String old) async {
    final ok = await _confirm(
      'Apagar a tag #$old?',
      'Ela sai de todas as notas. As notas continuam.',
      'Apagar tag',
    );
    if (!ok) return;
    for (final note in widget.store.notes) {
      note.tags = note.tags
          .where((item) => item.toLowerCase() != old.toLowerCase())
          .toList();
    }
    savedTags.removeWhere((value) => value.toLowerCase() == old.toLowerCase());
    if (tag != null && tag!.toLowerCase() == old.toLowerCase()) tag = null;
    await _saveCollections();
    await widget.store.save();
    if (mounted) setState(() {});
  }

  Future<void> _manageCollection({required bool folders}) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final items = folders ? _allFolders : _allTags;
        int count(String item) => _active
            .where(
              (note) => folders
                  ? _inFolder(note.folder, item)
                  : note.tags.any((t) => t.toLowerCase() == item.toLowerCase()),
            )
            .length;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .75,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: NotoSheetTitle(folders ? 'Pastas' : 'Tags'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.pop(sheetContext, 'new'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(folders ? 'Nova pasta' : 'Nova tag'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    folders ? 'Nenhuma pasta ainda.' : 'Nenhuma tag ainda.',
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final item in items)
                NotoListTile(
                  leading: folders &&
                          (widget.store.folderEmojis[item] ?? '').isNotEmpty
                      ? SizedBox(
                          width: 24,
                          child: Text(
                            widget.store.folderEmojis[item]!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 20),
                          ),
                        )
                      : Icon(
                          folders
                              ? Icons.folder_outlined
                              : Icons.label_outline_rounded,
                        ),
                  title: Text(folders ? item : '#$item'),
                  subtitle: Text(
                    count(item) == 1 ? '1 nota' : '${count(item)} notas',
                  ),
                  onTap: () => Navigator.pop(sheetContext, 'open:$item'),
                  trailing: PopupMenuButton<String>(
                          tooltip: 'Opções',
                          onSelected: (value) =>
                              Navigator.pop(sheetContext, '$value:$item'),
                          itemBuilder: (_) => [
                            if (folders)
                              notoMenuItem(value: 'emoji', icon: Icons.emoji_emotions_outlined, label: 'Escolher emoji'),
                            if (!(folders && item == 'Geral'))
                              notoMenuItem(value: 'rename', icon: Icons.drive_file_rename_outline_rounded, label: 'Renomear'),
                            if (folders)
                              notoMenuItem(value: 'export', icon: Icons.ios_share_rounded, label: 'Exportar a pasta'),
                            if (!(folders && item == 'Geral'))
                              notoMenuItem(value: 'delete', icon: Icons.delete_outline_rounded, label: 'Apagar', danger: true),
                          ],
                        ),
                ),
            ],
          ),
        );
      },
    );
    if (action == null || !mounted) return;
    if (action == 'new') {
      await (folders ? _createFolder() : _createTag());
      return;
    }
    final split = action.indexOf(':');
    final kind = action.substring(0, split);
    final item = action.substring(split + 1);
    if (kind == 'open') {
      setState(() {
        scope = _NoteScope.all;
        folder = folders ? item : null;
        tag = folders ? null : item;
      });
    } else if (kind == 'emoji') {
      final emoji = await pickEmoji(
        context,
        title: 'Emoji da pasta $item',
        current: widget.store.folderEmojis[item],
      );
      if (emoji == null || !mounted) return;
      setState(() {
        if (emoji.isEmpty) {
          widget.store.folderEmojis.remove(item);
        } else {
          widget.store.folderEmojis[item] = emoji;
        }
      });
      await widget.store.save();
    } else if (kind == 'rename') {
      await (folders ? _renameFolder(item) : _renameTag(item));
    } else if (kind == 'export') {
      await exportAllNotes(widget.store, onlyFolder: item);
    } else if (kind == 'delete') {
      await (folders ? _deleteFolder(item) : _deleteTag(item));
    }
  }

  Future<void> _showFilters() async {
    var draftScope = scope;
    var draftFolder = folder;
    var draftTag = tag;
    var draftReminder = reminderOnly;
    var draftChecklist = checklistOnly;
    var draftDue = dueOnly;
    var draftOverdue = overdueOnly;
    var draftPriority = priorityFilter;
    var draftFrom = updatedFrom;
    var draftTo = updatedTo;

    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * .84,
          ),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              20,
              16,
              MediaQuery.viewPaddingOf(sheetContext).bottom + 28,
            ),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: NotoSheetTitle('Busca avançada'),
                  ),
                  TextButton(
                    onPressed: () => setModalState(() {
                      draftScope = _NoteScope.all;
                      draftFolder = null;
                      draftTag = null;
                      draftReminder = false;
                      draftChecklist = false;
                      draftDue = false;
                      draftOverdue = false;
                      draftPriority = 0;
                      draftFrom = null;
                      draftTo = null;
                    }),
                    child: const Text('Limpar'),
                  ),
                ],
              ),
              NotoRadioTile<_NoteScope>(
                value: _NoteScope.all,
                groupValue: draftScope,
                title: const Text('Todas'),
                onChanged: (value) =>
                    setModalState(() => draftScope = value ?? _NoteScope.all),
              ),
              NotoRadioTile<_NoteScope>(
                value: _NoteScope.favorites,
                groupValue: draftScope,
                title: const Text('Favoritas'),
                onChanged: (value) => setModalState(
                  () => draftScope = value ?? _NoteScope.favorites,
                ),
              ),
              NotoRadioTile<_NoteScope>(
                value: _NoteScope.pinned,
                groupValue: draftScope,
                title: const Text('Fixadas'),
                onChanged: (value) => setModalState(
                  () => draftScope = value ?? _NoteScope.pinned,
                ),
              ),
              if (_allFolders.length > 1) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: draftFolder,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Pasta'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Qualquer pasta'),
                    ),
                    ..._allFolders.map(
                      (value) => DropdownMenuItem<String?>(
                        value: value,
                        child: Text(value),
                      ),
                    ),
                  ],
                  onChanged: (value) =>
                      setModalState(() => draftFolder = value),
                ),
              ],
              if (_allTags.isNotEmpty) ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<String?>(
                  initialValue: draftTag,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Tag'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Qualquer tag'),
                    ),
                    ..._allTags.map(
                      (value) => DropdownMenuItem<String?>(
                        value: value,
                        child: Text('#$value'),
                      ),
                    ),
                  ],
                  onChanged: (value) => setModalState(() => draftTag = value),
                ),
              ],
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: draftPriority,
                decoration: const InputDecoration(labelText: 'Prioridade'),
                items: const [
                  DropdownMenuItem(
                    value: 0,
                    child: Text('Qualquer prioridade'),
                  ),
                  DropdownMenuItem(value: 1, child: Text('Baixa')),
                  DropdownMenuItem(value: 2, child: Text('Média')),
                  DropdownMenuItem(value: 3, child: Text('Alta')),
                ],
                onChanged: (value) =>
                    setModalState(() => draftPriority = value ?? 0),
              ),
              NotoSwitchTile(
                secondary: const Icon(Icons.notifications_none_rounded),
                title: const Text('Só com lembrete'),
                value: draftReminder,
                onChanged: (value) =>
                    setModalState(() => draftReminder = value),
              ),
              NotoSwitchTile(
                secondary: const Icon(Icons.checklist_rounded),
                title: const Text('Só listas de tarefas'),
                value: draftChecklist,
                onChanged: (value) =>
                    setModalState(() => draftChecklist = value),
              ),
              NotoSwitchTile(
                secondary: const Icon(Icons.event_outlined),
                title: const Text('Só com prazo'),
                value: draftDue,
                onChanged: (value) => setModalState(() => draftDue = value),
              ),
              NotoSwitchTile(
                secondary: const Icon(Icons.running_with_errors_rounded),
                title: const Text('Só atrasadas'),
                subtitle: const Text('Prazo já passou'),
                value: draftOverdue,
                onChanged: (value) => setModalState(() => draftOverdue = value),
              ),
              NotoListTile(
                leading: const Icon(Icons.date_range_outlined),
                title: const Text('Editadas entre'),
                subtitle: Text(
                  '${draftFrom == null ? 'qualquer data' : DateFormat('dd/MM/yy').format(draftFrom!)}  →  ${draftTo == null ? 'hoje' : DateFormat('dd/MM/yy').format(draftTo!)}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  final range = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    initialDateRange: draftFrom != null && draftTo != null
                        ? DateTimeRange(start: draftFrom!, end: draftTo!)
                        : null,
                  );
                  if (range != null) {
                    setModalState(() {
                      draftFrom = range.start;
                      draftTo = range.end;
                    });
                  }
                },
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                child: const Text('Aplicar'),
              ),
            ],
          ),
        ),
      ),
    );

    if (apply == true) {
      setState(() {
        scope = draftScope;
        folder = draftFolder;
        tag = draftTag;
        reminderOnly = draftReminder;
        checklistOnly = draftChecklist;
        dueOnly = draftDue;
        overdueOnly = draftOverdue;
        priorityFilter = draftPriority;
        updatedFrom = draftFrom;
        updatedTo = draftTo;
      });
    }
  }

  void _openRhythm() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RhythmPage(store: widget.store),
        ),
      );

  /// Guarda a busca atual (texto e filtros) com um nome.
  Future<void> _saveSearch() async {
    final name = await _askText('Guardar esta busca', 'Nome', 'Guardar');
    if (name == null || !mounted) return;
    setState(
      () => widget.store.saveSearch({
        'name': name,
        'query': query.trim(),
        'scope': scope.name,
        'folder': folder,
        'tag': tag,
        'reminder': reminderOnly,
        'checklist': checklistOnly,
        'due': dueOnly,
        'overdue': overdueOnly,
        'priority': priorityFilter,
        'from': updatedFrom?.toIso8601String(),
        'to': updatedTo?.toIso8601String(),
      }),
    );
    await widget.store.save();
  }

  void _useSearch(Map<String, dynamic> saved) {
    DateTime? date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;
    final text = saved['query'] is String ? saved['query'] as String : '';
    _searchController.text = text;
    setState(() {
      query = text;
      scope = _NoteScope.values.asNameMap()[saved['scope']] ?? _NoteScope.all;
      folder = saved['folder'] is String ? saved['folder'] as String : null;
      tag = saved['tag'] is String ? saved['tag'] as String : null;
      reminderOnly = saved['reminder'] == true;
      checklistOnly = saved['checklist'] == true;
      dueOnly = saved['due'] == true;
      overdueOnly = saved['overdue'] == true;
      priorityFilter = saved['priority'] is int ? saved['priority'] as int : 0;
      updatedFrom = date(saved['from']);
      updatedTo = date(saved['to']);
    });
  }

  /// Menu único da tela inicial: tudo que não é nota fica aqui.
  Future<void> _openHub({required int archived, required int trash}) async {
    final reminders = widget.store.notes
        .where(
          (n) =>
              n.deletedAt == null &&
              !n.locked &&
              n.reminderAt != null &&
              (n.reminderRepeat > 0 || n.reminderAt!.isAfter(DateTime.now())),
        )
        .length;
    final habits = habitsLeft(widget.store.habits, DateTime.now());
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        Widget tile(String id, IconData icon, String label, [String? badge]) =>
            _HubTile(
              icon: icon,
              label: label,
              badge: badge,
              onTap: () => Navigator.pop(ctx, id),
            );
        return NotoSheetMotion(
          child: SingleChildScrollView(
            child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.viewPaddingOf(ctx).bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NotoSheetTitle('Menu'),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.08 / math.sqrt(notoTextGrowth(ctx)),
                  children: [
                    tile('sort', Icons.sort_rounded, 'Ordenar'),
                    tile('today', Icons.today_rounded, 'Hoje'),
                    tile('reminders', Icons.notifications_active_outlined,
                        'Lembretes', reminders > 0 ? '$reminders' : null),
                    tile('calendar', Icons.calendar_month_outlined, 'Calendário'),
                    tile('folders', Icons.folder_outlined, 'Pastas'),
                    tile('tags', Icons.label_outline_rounded, 'Tags'),
                    tile('archive', Icons.archive_outlined, 'Arquivadas',
                        archived > 0 ? '$archived' : null),
                    tile('trash', Icons.delete_outline_rounded, 'Lixeira',
                        trash > 0 ? '$trash' : null),
                    tile('habits', Icons.task_alt_rounded, 'Hábitos',
                        habits > 0 ? '$habits' : null),
                    tile('pet', Icons.pets_rounded, 'Meu pet'),
                    tile('rhythm', Icons.local_fire_department_outlined, 'Seu ritmo'),
                    tile('memories', Icons.auto_stories_outlined, 'Relembrar'),
                    tile('templates', Icons.dashboard_customize_outlined, 'Modelos'),
                    tile('backup', Icons.cloud_upload_outlined, 'Backup'),
                  ],
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    switch (choice) {
      case 'sort':
        final picked = await pickSortOrderSheet(context, sortOrder);
        if (picked != null && mounted) _applySortOrder(picked);
      case 'today':
        _openToday();
      case 'tasks':
        _openTasks();
      case 'reminders':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UpcomingRemindersPage(
              store: widget.store,
              onOpen: (note) => _openNote(note),
            ),
          ),
        );
      case 'calendar':
        _openCalendar();
      case 'habits':
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => HabitsPage(store: widget.store),
          ),
        );
      case 'pet':
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => EvolutionPage(
              store: widget.store,
              skin: NotoSkin.current,
            ),
          ),
        );
      case 'rhythm':
        _openRhythm();
      case 'memories':
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => MemoriesPage(
              store: widget.store,
              onOpen: (note) => _openNote(note),
            ),
          ),
        );
      case 'folders':
        _manageCollection(folders: true);
      case 'tags':
        _manageCollection(folders: false);
      case 'archive':
        _openArchive();
      case 'trash':
        _openTrash();
      case 'templates':
        _pickTemplate();
      case 'backup':
        exportBackup(context, widget.store);
      case 'settings':
        _openSettings();
    }
  }

  /// Aplica a ordem escolhida (no menu ⋯ ou nos Ajustes) e guarda para
  /// as próximas aberturas, no mesmo lugar de antes ('notoSortOrder').
  Future<void> _applySortOrder(int value) async {
    setState(() => sortOrder = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notoSortOrder', value);
  }

  /// Sorteia outra saudação na hora (botão "Trocar a saudação" dos Ajustes).
  void _reshuffleGreeting() {
    setState(() => _greeting = NotoGreeting.pick());
  }

  /// Topo mínimo da tela inicial: avatar, saudação sorteada do horário
  /// e a frase de baixo. A saudação quebra de linha em vez de cortar.
  /// Segurar o texto por 2 segundos abre o cofre (antes era no logo).
  Widget _topGreeting() {
    final store = widget.store;
    // Halo da cor do fundo: separa a saudação do desenho do tema.
    final glow = Theme.of(context).colorScheme.surface;
    final halo = _hasWallpaper
        ? null
        : [
            for (final blur in const [2.0, 3.0, 4.0, 6.0, 9.0])
              Shadow(color: glow, blurRadius: blur),
          ];
    final name = store.userName.trim();
    final phrase = store.headerPhrase.trim();
    final subtitle = store.showGreeting
        ? (phrase.isNotEmpty ? phrase : _greeting.sub)
        : null;
    final title = store.showGreeting
        ? _greeting.line(name)
        : (store.homeTitle.trim().isEmpty ? 'Noto' : store.homeTitle.trim());
    return Row(
      children: [
        Tooltip(
          message: 'Trocar avatar',
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _pickAvatar,
            child: _avatarCircle(54),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: RawGestureDetector(
            gestures: {
              LongPressGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                    LongPressGestureRecognizer
                  >(
                    () => LongPressGestureRecognizer(
                      duration: const Duration(seconds: 2),
                    ),
                    (instance) => instance.onLongPress = () {
                      NotoHaptics.mediumImpact();
                      openVault(context, widget.store);
                    },
                  ),
            },
            child: GestureDetector(
              // Tocar na saudação volta ao começo da lista.
              onTap: _scrollToTop,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    // Maior, e quebra em duas linhas em vez de cortar
                    // (fontes largas, como a pixelada, não cabiam).
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 23,
                      height: 1.1,
                      shadows: halo,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.fontFamily,
                        fontSize: 13,
                        height: 1.25,
                        shadows: halo,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: .85),
                      ),
                    ),
                  ],
                ],
              ),
              ),
            ),
          ),
        ),
        // A logo do Noto, grande, no canto do topo. Segurar a logo abre
        // o cofre (o caminho escondido de sempre).
        const SizedBox(width: 12),
        Tooltip(
          message: 'Noto',
          child: GestureDetector(
            onTap: _scrollToTop,
            onLongPress: () {
              NotoHaptics.mediumImpact();
              openVault(context, widget.store);
            },
            child: ClipRRect(
              borderRadius: skinRadius(12),
              child: Image.asset(
                'assets/app_icon.png',
                width: 48,
                height: 48,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// O avatar redondo do topo, igual ao do cartão antigo: imagem do
  /// avatar escolhido, emoji, inicial do nome ou a mãozinha.
  Widget _avatarCircle(double size) {
    final cs = Theme.of(context).colorScheme;
    final name = widget.store.userName.trim();
    final avatar = widget.store.userAvatar.trim();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [cs.primary, Color.lerp(cs.primary, cs.tertiary, .6)!],
        ),
      ),
      child: avatarAsset(avatar) != null
          ? Padding(
              padding: const EdgeInsets.all(5),
              child: Image.asset(avatarAsset(avatar)!),
            )
          : avatar.isNotEmpty
          ? Text(avatar, style: TextStyle(fontSize: size * .5))
          : name.isNotEmpty
          ? Text(
              name.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: size * .44,
                fontWeight: FontWeight.w900,
                color: cs.onPrimary,
              ),
            )
          : Icon(
              Icons.waving_hand_rounded,
              color: cs.onPrimary,
              size: size * .5,
            ),
    );
  }

  void _openSettings() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => SettingsPage(
        store: widget.store,
        sortOrder: sortOrder,
        onSortPicked: _applySortOrder,
        onNewGreeting: _reshuffleGreeting,
      ),
    ),
  );

  void _openArchive() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ArchivePage(store: widget.store)),
  );

  void _openTrash() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => TrashPage(store: widget.store)),
  );

  void _openCalendar() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          CalendarPage(
            store: widget.store,
            onOpen: (note) => _openNote(note),
            onCreate: (note) => _openNote(note, isNew: true),
          ),
    ),
  );

  void _swipeArchive(Note note) {
    setState(() => note.archived = true);
    widget.store.save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Nota arquivada'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () {
            setState(() => note.archived = false);
            widget.store.save();
          },
        ),
      ),
    );
  }

  void _swipeDelete(Note note) {
    final previous = note.deletedAt;
    setState(() => note.deletedAt = DateTime.now());
    widget.store.save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Nota movida para a lixeira'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () {
            setState(() => note.deletedAt = previous);
            widget.store.save();
          },
        ),
      ),
    );
  }

  /// Ação de deslizar: 0 arquivar, 1 lixeira, 2 fixar, 3 favoritar, 4 nada.
  (IconData, String, Color) _swipeLook(int action) {
    final cs = Theme.of(context).colorScheme;
    return switch (action) {
      1 => (Icons.delete_outline_rounded, 'Lixeira', cs.error),
      2 => (Icons.push_pin_outlined, 'Fixar', cs.primary),
      3 => (Icons.star_outline_rounded, 'Favoritar', cs.primary),
      _ => (Icons.archive_outlined, 'Arquivar', cs.primary),
    };
  }

  /// Fixar e favoritar não tiram o card da tela: só alternam e voltam.
  /// Arquivar e lixeira deixam o card sair e agem em onDismissed.
  Future<bool> _runSwipe(Note note, int action) async {
    switch (action) {
      case 0:
      case 1:
        return true;
      case 2:
        widget.store.togglePin(note);
        NotoHaptics.selectionClick();
        return false;
      case 3:
        note.favorite = !note.favorite;
        widget.store.save();
        NotoHaptics.selectionClick();
        return false;
    }
    return false;
  }

  Widget _noteTile(Note note) {
    final right = widget.store.swipeRight;
    final left = widget.store.swipeLeft;
    final rightLook = _swipeLook(right);
    final leftLook = _swipeLook(left);
    final direction = selectedIds.isNotEmpty || (right == 4 && left == 4)
        ? DismissDirection.none
        : right == 4
        ? DismissDirection.endToStart
        : left == 4
        ? DismissDirection.startToEnd
        : DismissDirection.horizontal;
    return Dismissible(
      key: ValueKey('note-${note.id}'),
      direction: direction,
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: rightLook.$1,
        label: rightLook.$2,
        color: rightLook.$3,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        icon: leftLook.$1,
        label: leftLook.$2,
        color: leftLook.$3,
      ),
      confirmDismiss: (dir) => _runSwipe(
        note,
        dir == DismissDirection.startToEnd ? right : left,
      ),
      onDismissed: (dir) {
        final action = dir == DismissDirection.startToEnd ? right : left;
        if (action == 0) _swipeArchive(note);
        if (action == 1) _swipeDelete(note);
      },
      child: _NoteCard(
        note: note,
        onTap: () {
          if (selectedIds.isEmpty) {
            _openNote(note);
          } else {
            _select(note);
          }
        },
        onLongPress: () => _select(note),
        selected: selectedIds.contains(note.id),
        radius: widget.store.cardRadius.toDouble(),
        previewLines: widget.store.previewLines,
        showFolder: widget.store.cardShowFolder,
        showDate: widget.store.cardShowDate,
        showTags: widget.store.cardShowTags,
        highlight: foldForSearch(query.trim()),
        folderLabel: widget.store.folderLabel(note.folder),
        glass: widget.store.glassCards && _hasWallpaper,
        style: widget.store.cardStyle,
        appSkin: widget.store.skin,
      ),
    );
  }

  /// Modo lista: notas agrupadas por quando foram editadas.
  Widget _groupedList(List<Note> notes) {
    final grouping = sortOrder == 0 && query.trim().isEmpty;
    final today = DateUtils.dateOnly(DateTime.now());
    String group(Note note) {
      if (note.pinned) return 'Fixadas';
      final day = DateUtils.dateOnly(note.updatedAt);
      if (day == today) return 'Hoje';
      if (day == today.subtract(const Duration(days: 1))) return 'Ontem';
      if (today.difference(day).inDays < 7) return 'Nos últimos 7 dias';
      if (today.difference(day).inDays < 31) return 'Neste mês';
      return 'Mais antigas';
    }

    final rows = <Object>[];
    String? last;
    for (final note in notes) {
      if (grouping) {
        final name = group(note);
        if (name != last) rows.add(name);
        last = name;
      }
      rows.add(note);
    }
    final height = widget.store.compactCards ? 136.0 : 184.0;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is String) {
          return Padding(
            padding: EdgeInsets.fromLTRB(0, index == 0 ? 2 : 14, 0, 8),
            child: Align(
 alignment: Alignment.centerLeft,
 child: SceneLabel(child: Text(
              row.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: .82),
              ),
            ),)),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SizedBox(height: height, child: _noteTile(row as Note)),
        );
      },
    );
  }

  Widget _recentSearches() => SizedBox(
    height: 42,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      children: [
        for (final saved in widget.store.savedSearches)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InputChip(
              avatar: const Icon(Icons.bookmark_rounded, size: 16),
              label: Text('${saved['name']}'),
              onPressed: () => _useSearch(saved),
              deleteButtonTooltipMessage: 'Apagar busca guardada',
              onDeleted: () {
                setState(() => widget.store.savedSearches.remove(saved));
                widget.store.save();
              },
            ),
          ),
        for (final item in widget.store.recentSearches)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: const Icon(Icons.history_rounded, size: 16),
              label: Text(item),
              onPressed: () {
                _searchController.text = item;
                setState(() => query = item);
              },
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (_, __) {
      final active = _active;
      final notes = _visible;
      final snapshot = buildTodaySnapshot(active);
      final archived = widget.store.notes
          .where((note) => note.archived && note.deletedAt == null)
          .length;
      final trash = widget.store.notes
          .where((note) => note.deletedAt != null)
          .length;

      // Voltar fecha a busca ou a seleção antes de sair do app.
      return PopScope(
        canPop: !searching && selectedIds.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          setState(() {
            if (selectedIds.isNotEmpty) {
              selectedIds.clear();
            } else {
              searching = false;
              query = '';
              _searchController.clear();
              _searchFocus.unfocus();
            }
          });
        },
        child: Scaffold(
        backgroundColor: _hasWallpaper ? Colors.transparent : null,
        // Topo limpo (4.9): só avatar e saudação, sem barra sólida — o
        // fundo do tema aparece até em cima. Menu, busca, nova nota,
        // tarefas e ajustes moram na barra de baixo.
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 92 * notoTextGrowth(context),
          titleSpacing: 18,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          elevation: 0,
          flexibleSpace: _hasWallpaper
              ? const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x99000000), Color(0x00000000)],
                    ),
                  ),
                )
              : null,
          title: _topGreeting(),
        ),
        // O plano de fundo animado da skin fica atrás de tudo, sem
        // bloquear toque: é o fundo em si que se mexe.
        body: Stack(
          children: [
            // Com papel de parede na tela inicial, ele aparece no lugar
            // da cena da skin (antes a cena cobria o papel de parede).
            if (!_hasWallpaper)
              Positioned.fill(
                child: _AnimatedBackground(
                  // Preto puro ligado: nada de cena por cima do fundo.
                  oled:
                      widget.store.pureBlack &&
                      Theme.of(context).brightness == Brightness.dark,
                ),
              ),
            SafeArea(
              child: Column(
                children: [
                  // A busca abre pelo botão Buscar da barra de baixo e
                  // some quando fica vazia e sem foco.
              if (searching || query.trim().isNotEmpty || _hasFilters)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  decoration: notoSearchDecoration(
                    context,
                    hint: 'Buscar no Noto (dica: #tag)',
                    prefix: IconButton(
                      tooltip: 'Busca avançada',
                      onPressed: _showFilters,
                      icon: Badge(
                        isLabelVisible: _hasFilters,
                        smallSize: 7,
                        child: const Icon(Icons.tune_rounded),
                      ),
                    ),
                    suffix: query.isEmpty
                        ? IconButton(
                            tooltip: 'Buscar falando',
                            icon: const Icon(Icons.mic_none_rounded),
                            onPressed: () async {
                              final spoken = await showDictation(context);
                              if (spoken == null || !mounted) return;
                              _searchController.text = spoken;
                              setState(() => query = spoken);
                            },
                          )
                        : IconButton(
                            tooltip: 'Limpar busca',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => query = '');
                            },
                          ),
                  ),
                  onChanged: (value) => setState(() => query = value),
                  onSubmitted: widget.store.rememberSearch,
                ),
              ),
              if (searching &&
                  query.isEmpty &&
                  !_hasFilters &&
                  (widget.store.recentSearches.isNotEmpty ||
                      widget.store.savedSearches.isNotEmpty))
                _recentSearches(),
              // Sem cartão grande de saudação e sem atalhos de pastas
              // abaixo da busca: a saudação mora no topo, e pastas e
              // filtros moram no menu ⋯ e na busca avançada.
              if (widget.store.homeShowToday)
                _TodayLine(
                  snapshot: snapshot,
                  onTasks: _openTasks,
                  streak: currentStreak(
                    writingDays(widget.store.activity, widget.store.notes)
                        .keys
                        .toSet(),
                    DateTime.now(),
                  ),
                  onRhythm: _openRhythm,
                ),
              if (widget.store.shouldNudgeBackup)
                _TipCard(
                  text:
                      'Faz um tempo que você não faz backup. Guarde uma cópia '
                      'das notas caso troque ou perca o celular.',
                  actionLabel: 'Fazer',
                  onAction: () => exportBackup(context, widget.store),
                  onClose: () {
                    widget.store.backupNudgeDismissedAt = DateTime.now();
                    widget.store.save();
                  },
                )
              else if (active.length >= 3 &&
                  !widget.store.seenTips.contains('home-gestures'))
                _TipCard(
                  text:
                      'Dica: segure uma nota para selecionar várias. Deslize '
                      'para a direita para arquivar e para a esquerda para '
                      'mandar para a lixeira.',
                  onClose: () => setState(
                    () => widget.store.takeTip('home-gestures'),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SceneLabel(child: Text(
                        _hasFilters || query.trim().isNotEmpty
                            ? '${notes.length} ${notes.length == 1 ? 'encontrada' : 'encontradas'}'
                            : '${notes.length} ${notes.length == 1 ? 'nota' : 'notas'}',
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),)),
                    ),
                    // A ordem das notas mora no menu ⋯ e nos Ajustes,
                    // num só lugar, em vez de duplicada aqui.
                    if (folder != null)
                      Flexible(
                        child: Text(
                          folder!,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    if (tag != null)
                      Text(
                        '#$tag',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (_hasFilters || query.trim().isNotEmpty)
                      IconButton(
                        tooltip: 'Guardar esta busca',
                        onPressed: _saveSearch,
                        icon: const Icon(Icons.bookmark_add_outlined, size: 21),
                      ),
                    if (_hasFilters)
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Limpar'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? _EmptyNotes(
                        filtered: _hasFilters || query.trim().isNotEmpty,
                        query: query.trim(),
                        onCreate: _createNote,
                        archived: _archivedMatches(),
                        onArchive: _openArchive,
                        onClear: () {
                          _searchController.clear();
                          setState(() => query = '');
                          _clearFilters();
                        },
                      )
                    : widget.store.layoutMode == 1
                    ? _groupedList(notes)
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final columns =
                              widget.store.gridColumns +
                              (constraints.maxWidth >= 760 ? 1 : 0);
                          final gridDelegate =
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent:
                                    (widget.store.compactCards ? 168 : 224) *
                                    notoTextGrowth(context),
                              );
                          // Fixadas e Outras em blocos separados (como no Keep).
                          final pinnedNotes =
                              notes.where((n) => n.pinned).toList();
                          final otherNotes =
                              notes.where((n) => !n.pinned).toList();
                          if (pinnedNotes.isEmpty || otherNotes.isEmpty) {
                            return GridView.builder(
                              controller: _scroll,
                              padding:
                                  const EdgeInsets.fromLTRB(20, 0, 20, 110),
                              gridDelegate: gridDelegate,
                              itemCount: notes.length,
                              itemBuilder: (_, index) =>
                                  _noteTile(notes[index]),
                            );
                          }
                          Widget header(String text, IconData icon) =>
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 4, 20, 10),
                                  child: Align(
 alignment: Alignment.centerLeft,
 child: SceneLabel(child: Row(
 mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        icon,
                                        size: 14,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        text,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          letterSpacing: .9,
                                          fontWeight: FontWeight.w800,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                      ),
                                    ],
                                  ),)),
                                ),
                              );
                          return CustomScrollView(
                            controller: _scroll,
                            slivers: [
                              header('FIXADAS', Icons.push_pin),
                              SliverPadding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 18),
                                sliver: SliverGrid(
                                  gridDelegate: gridDelegate,
                                  delegate: SliverChildBuilderDelegate(
                                    (_, index) =>
                                        _noteTile(pinnedNotes[index]),
                                    childCount: pinnedNotes.length,
                                  ),
                                ),
                              ),
                              header('OUTRAS', Icons.notes_rounded),
                              SliverPadding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 110),
                                sliver: SliverGrid(
                                  gridDelegate: gridDelegate,
                                  delegate: SliverChildBuilderDelegate(
                                    (_, index) =>
                                        _noteTile(otherNotes[index]),
                                    childCount: otherNotes.length,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
            ),
          ],
        ),
        bottomNavigationBar: selectedIds.isEmpty
            ? _homeBar(archived: archived, trash: trash)
            : _selectionBar(),
      ),
      );
    },
  );
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = skinRadius(14);
    return NotoTapScale(
      child: Material(
        // Botão de verdade: véu do texto sobre a superfície, borda visível
        // e sombra leve, em qualquer skin.
        color: notoButtonFill(cs),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: notoButtonLine(cs), width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NotoIconBox(size: 42, child: Icon(icon)),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: FittedBox(
                        // Fonte larga (a pixelada) encolhe em vez de cortar.
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.primary,
                      borderRadius: skinRadius(10),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        color: cs.onPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayLine extends StatelessWidget {
  const _TodayLine({
    required this.snapshot,
    required this.onTasks,
    required this.streak,
    required this.onRhythm,
  });

  /// Dias seguidos escrevendo; aparece a partir de dois.
  final int streak;
  final VoidCallback onRhythm;

  final TodaySnapshot snapshot;
  final VoidCallback onTasks;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      if (snapshot.pendingTasks > 0)
        (
          Icons.check_box_outline_blank_rounded,
          snapshot.pendingTasks == 1
              ? '1 tarefa a fazer'
              : '${snapshot.pendingTasks} tarefas a fazer',
        ),
      if (snapshot.remindersToday > 0)
        (
          Icons.notifications_none_rounded,
          snapshot.remindersToday == 1
              ? '1 lembrete hoje'
              : '${snapshot.remindersToday} lembretes hoje',
        ),
      if (snapshot.touched > 0)
        (
          Icons.edit_outlined,
          snapshot.touched == 1
              ? '1 editada hoje'
              : '${snapshot.touched} editadas hoje',
        ),
      if (streak > 1)
        (Icons.local_fire_department_outlined, '$streak dias seguidos'),
    ];
    // Sem nada para mostrar, o resumo some em vez de ocupar espaço.
    if (items.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        children: [
          for (final item in items)
            GestureDetector(
              // Tocar nas tarefas abre a lista com todas elas.
              // e a sequência abre o ritmo.
              onTap: item.$1 == Icons.check_box_outline_blank_rounded
                  ? onTasks
                  : item.$1 == Icons.local_fire_department_outlined
                      ? onRhythm
                      : null,
              child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                borderRadius: skinRadius(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.$1, size: 16, color: cs.primary),
                  const SizedBox(width: 6),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: .82),
                    ),
                  ),
                  if (item.$1 == Icons.check_box_outline_blank_rounded) ...[
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: cs.onSurface.withValues(alpha: .5),
                    ),
                  ],
                ],
              ),
            ),
            ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.text,
    required this.onClose,
    this.actionLabel,
    this.onAction,
  });
  final String text;
  final VoidCallback onClose;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Na cor do texto do cartão: a de destaque sumia em alguns temas.
    final style = TextButton.styleFrom(foregroundColor: cs.onPrimaryContainer);
    final buttons = [
      if (actionLabel != null)
        TextButton(style: style, onPressed: onAction, child: Text(actionLabel!)),
      TextButton(
        style: style,
        onPressed: onClose,
        child: Text(actionLabel == null ? 'Entendi' : 'Agora não'),
      ),
    ];
    final body = Text(
      text,
      style: TextStyle(color: cs.onPrimaryContainer, height: 1.35),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 2),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .32,
      ),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: skinRadius(14),
      ),
      // Texto na largura toda e botões embaixo: do lado, ele virava uma
      // coluna fina que tomava a tela.
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 2, 10, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 21,
                    color: cs.onPrimaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: body),
                ],
              ),
            ),
            Wrap(alignment: WrapAlignment.end, children: buttons),
          ],
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.color,
  });
  final Alignment alignment;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .22),
      borderRadius: skinRadius(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
    this.radius = 16,
    this.previewLines = 4,
    this.showFolder = true,
    this.showDate = true,
    this.showTags = true,
    this.highlight = '',
    this.folderLabel,
    this.glass = false,
    this.style = 0,
    // Skin do app (Ajustes): o card usa a da nota quando ela tem uma.
    this.appSkin = 0,
  });

  /// Skin do app, para o card cair nela quando a nota não tem skin própria.
  final int appSkin;

  /// 0 = borda, 1 = sombra, 2 = liso.
  final int style;

  /// Card translúcido (opção "Cards de vidro").
  final bool glass;
  final VoidCallback? onLongPress;

  /// Nome da pasta já com o emoji, se tiver.
  final String? folderLabel;
  final bool selected;
  final double radius;
  final int previewLines;
  final bool showFolder;
  final bool showDate;
  final bool showTags;

  /// Termo da busca: o card mostra o trecho onde ele aparece.
  final String highlight;

  /// Trecho do texto em volta do termo buscado, com o termo em destaque.
  TextSpan? _snippet(String text, TextStyle base, Color strong) {
    if (highlight.isEmpty) return null;
    final folded = foldForSearch(text);
    final at = folded.indexOf(highlight);
    if (at < 0 || folded.length != text.length) return null;
    final start = (at - 30).clamp(0, text.length).toInt();
    final end = (at + highlight.length + 80).clamp(0, text.length).toInt();
    return TextSpan(
      style: base,
      children: [
        TextSpan(text: '${start > 0 ? '…' : ''}${text.substring(start, at)}'),
        TextSpan(
          text: text.substring(at, at + highlight.length),
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: strong,
            backgroundColor: strong.withValues(alpha: .16),
          ),
        ),
        TextSpan(text: text.substring(at + highlight.length, end)),
      ],
    );
  }

  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final wallpaper = noteWallpaper(note);
    final hasWallpaper = wallpaper != null;
    final noteColor = NotoAppearance
        .noteColors[NotoAppearance.safeNoteColorIndex(note.color)];
    final solid = note.color == 0
        ? (style == 2 ? cs.surfaceContainerHigh : cs.surfaceContainerLow)
        : noteColor;
    // Cards de vidro: o fundo do app aparece por trás.
    final background = glass && !hasWallpaper
        ? solid.withValues(alpha: .58)
        : solid;
    final titleFont = NotoAppearance.familyAt(note.titleFont ?? note.font);
    final bodyFont = NotoAppearance.familyAt(note.bodyFont ?? note.font);
    final customTextColor = note.textColor == 0
        ? null
        : NotoAppearance.textColors[NotoAppearance.safeTextColorIndex(
            note.textColor,
          )];
    // Nota colorida (cores claras): texto escuro, mesmo no tema escuro.
    // Nota com tema próprio: o card mostra a cena e as cores desse tema.
    final ownSkin = note.skin != null && !hasWallpaper && note.color == 0
        ? NotoSkin.skinForNote(note.skin, appSkin)
        : null;
    final contentColor =
        customTextColor ??
        (ownSkin?.palette != null
            ? ownSkin!.palette!.text
            : hasWallpaper
            ? Colors.white
            : note.color != 0 && noteColor.computeLuminance() > .45
            ? const Color(0xFF1A1A1F)
            : cs.onSurface);
    final contentSecondary = contentColor.withValues(alpha: .72);
    final metadataColor = hasWallpaper
        ? Colors.white70
        : contentColor.withValues(alpha: .58);
    // Sem título, a primeira linha vira o título; a prévia mostra o resto.
    var bodyLines = readablePreview(note.body)
        .split('\n')
        .map((line) => line.trim() == '---' ? '────────' : line)
        .where((line) => line.trim().isNotEmpty)
        .toList();
    if (note.title.trim().isEmpty && bodyLines.isNotEmpty) {
      bodyLines = bodyLines.skip(1).toList();
    }
    // Listas: um item por linha no card (como no Keep).
    final preview = bodyLines.join(hasTaskLines(note.body) ? '\n' : '  ');
    final pending = countPendingTasks(note.body);
    final done = countDoneTasks(note.body);
    final total = pending + done;
    final accentText =
        customTextColor ?? (hasWallpaper ? Colors.white : cs.primary);
    final reminder = note.reminderAt;
    final audios = (note.editor['audios'] as List? ?? const []).length;
    final showReminder =
        reminder != null &&
        (note.reminderRepeat > 0 || reminder.isAfter(DateTime.now()));
    final overdue =
        note.dueAt != null &&
        DateUtils.dateOnly(
          note.dueAt!,
        ).isBefore(DateUtils.dateOnly(DateTime.now()));
    final snippet = _snippet(
      readablePreview(note.body).replaceAll('\n', '  '),
      TextStyle(
        color: contentSecondary,
        fontFamily: bodyFont,
        fontSize: 13,
        height: 1.35,
      ),
      accentText,
    );
    final cover = note.coverImage == null ? null : File(note.coverImage!);
    final hasCover = cover != null && FileCache.exists(note.coverImage);
    // Skin do card: a da nota, quando ela tem uma; senão, a do app.
    final cardSkin = NotoSkin.skinForNote(note.skin, appSkin);

    final card = Material(
        color: Colors.transparent,
        borderRadius: skinRadiusFor(cardSkin, radius),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: skinRadiusFor(cardSkin, radius),
            border: Border.all(
              width: selected ? 2.5 : cardSkin.border,
              color: selected
                  ? cs.primary
                  : cardSkin.hardShadow || cardSkin.glow
                  ? cs.outlineVariant
                  : style != 0
                  ? Colors.transparent
                  : hasWallpaper
                  ? Colors.white.withValues(alpha: .14)
                  : cs.outlineVariant.withValues(alpha: .6),
            ),
            image: hasWallpaper
                ? DecorationImage(
                    image: wallpaper,
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withValues(
                        alpha: (note.wallpaperDarkness + .18).clamp(0.0, .85),
                      ),
                      BlendMode.darken,
                    ),
                  )
                : null,
          ),
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Stack(
              children: [
                if (ownSkin != null)
                  Positioned.fill(
                    child: SkinSceneThumb(skin: ownSkin, scrim: .5),
                  ),
                Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasCover)
                  SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: Image.file(cover, fit: BoxFit.cover),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (note.emoji.isNotEmpty) ...[
                              Text(
                                note.emoji,
                                style: const TextStyle(fontSize: 17),
                              ),
                              const SizedBox(width: 5),
                            ],
                            Expanded(
                              child: Text(
                                displayTitle(note),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: contentColor,
                                  fontFamily: titleFont,
                                  fontSize: 16.5,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (note.pinned)
                              Icon(
                                Icons.push_pin_outlined,
                                size: 14,
                                color: contentSecondary,
                              ),
                            if (note.favorite) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color:
                                    customTextColor ??
                                    (hasWallpaper ? Colors.white : cs.primary),
                              ),
                            ],
                          ],
                        ),
                        if (snippet != null) ...[
                          const SizedBox(height: 7),
                          Text.rich(
                            snippet,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ] else if (preview.isEmpty &&
                            note.title.trim().isEmpty &&
                            note.body.trim().isEmpty) ...[
                          const SizedBox(height: 7),
                          Text(
                            'Nota vazia',
                            style: TextStyle(
                              color: contentSecondary.withValues(alpha: .6),
                              fontStyle: FontStyle.italic,
                              fontSize: 13,
                            ),
                          ),
                        ] else if (preview.isNotEmpty && previewLines > 0) ...[
                          const SizedBox(height: 7),
                          Text(
                            preview,
                            maxLines: hasCover
                                ? (previewLines < 2 ? previewLines : 2)
                                : previewLines,
                            overflow: TextOverflow.ellipsis,
                            // Notas curtas aparecem com letra maior (como no Keep).
                            style: TextStyle(
                              color: contentSecondary,
                              fontFamily: bodyFont,
                              fontSize: preview.length <= 40 &&
                                      !hasTaskLines(note.body)
                                  ? 17
                                  : 13,
                              height: 1.35,
                            ),
                          ),
                        ],
                        const Spacer(),
                        Wrap(
                          spacing: 5,
                          runSpacing: 2,
                          children: [
                            if (total > 0)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 34,
                                    child: ClipRRect(
                                      borderRadius: skinRadiusFor(cardSkin, 4),
                                      child: LinearProgressIndicator(
                                        value: done / total,
                                        minHeight: 4,
                                        color: accentText,
                                        backgroundColor: accentText.withValues(
                                          alpha: .22,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '$done/$total',
                                    style: TextStyle(
                                      color: accentText,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            if (audios > 0)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.mic_none_rounded,
                                    size: 12,
                                    color: metadataColor,
                                    semanticLabel: audios == 1
                                        ? 'Com áudio'
                                        : 'Com $audios áudios',
                                  ),
                                  if (audios > 1)
                                    ExcludeSemantics(
                                      child: Text(
                                        ' $audios',
                                        style: TextStyle(
                                          color: metadataColor,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            if (showReminder)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    note.reminderRepeat > 0
                                        ? Icons.repeat_rounded
                                        : Icons.notifications_none_rounded,
                                    size: 12,
                                    color: metadataColor,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    note.reminderRepeat > 0
                                        ? DateFormat('HH:mm').format(reminder)
                                        : DateFormat('dd/MM HH:mm')
                                              .format(reminder),
                                    style: TextStyle(
                                      color: metadataColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            if (note.priority > 0)
                              Text(
                                priorityLabel(note.priority),
                                style: TextStyle(
                                  color: note.priority == 3
                                      ? cs.error
                                      : metadataColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            if (note.dueAt != null)
                              Text(
                                dueCountdown(note.dueAt!, DateTime.now()),
                                style: TextStyle(
                                  color: overdue ? cs.error : metadataColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (showFolder) folderLabel ?? note.folder,
                            if (showTags && note.tags.isNotEmpty)
                              note.tags.take(2).map((t) => '#$t').join(' '),
                            if (showDate)
                              shortWhen(note.updatedAt, DateTime.now()),
                          ].join('  ·  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: metadataColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
              ],
            ),
          ),
        ),
    );
    // Selecionado: borda na cor de destaque, card um pouco menor e um
    // selo de marcado no canto, sem empurrar o conteúdo.
    return AnimatedScale(
      scale: selected ? .96 : 1,
      duration: const Duration(milliseconds: 140),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          if (skinShadowFor(cardSkin, cs.outlineVariant, cs.primary).isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: skinRadiusFor(cardSkin, radius),
                boxShadow: skinShadowFor(
                  cardSkin,
                  cs.outlineVariant,
                  cs.primary,
                ),
              ),
              child: card,
            )
          else if (style == 1)
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: skinRadiusFor(cardSkin, radius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .16),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: card,
            )
          else
            card,
          if (selected)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: .10),
                    borderRadius: skinRadiusFor(cardSkin, radius),
                  ),
                ),
              ),
            ),
          if (selected)
            Positioned(
              top: 8,
              right: 8,
              child: IgnorePointer(
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.surface, width: 2),
                  ),
                  child: Icon(Icons.check_rounded, size: 16, color: cs.onPrimary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({
    required this.filtered,
    required this.query,
    required this.onCreate,
    required this.onClear,
    this.archived = 0,
    this.onArchive,
  });
  final int archived;
  final VoidCallback? onArchive;
  final bool filtered;
  final String query;
  final VoidCallback onCreate;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final secret = archived == 0 ? searchSecretFor(query) : null;
    final cs = Theme.of(context).colorScheme;
    // Cartão com fundo e rolagem: solto na cena, o texto sumia no desenho.
    return Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: .92),
        borderRadius: skinRadius(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (secret != null)
            SecretAnswer(key: ValueKey(secret), secret: secret)
          else ...[
          Icon(
            filtered ? Icons.search_off_rounded : Icons.edit_note_rounded,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            filtered
                ? query.isEmpty
                      ? 'Nenhuma nota com esses filtros.'
                      : 'Nada encontrado para "$query".'
                : 'Nenhuma nota ainda.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ],
          const SizedBox(height: 16),
          if (filtered && archived > 0) ...[
            FilledButton.icon(
              onPressed: onArchive,
              icon: const Icon(Icons.archive_outlined),
              label: Text(
                archived == 1
                    ? 'Tem 1 nas arquivadas'
                    : 'Tem $archived nas arquivadas',
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (filtered)
            OutlinedButton(
              onPressed: onClear,
              child: const Text('Limpar busca e filtros'),
            )
          else
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Criar primeira nota'),
            ),
        ],
      ),
    ),
    ),
  );
  }
}

class _CreateRow extends StatelessWidget {
  const _CreateRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NotoTile(
    icon: icon,
    title: title,
    subtitle: subtitle,
    onTap: onTap,
  );
}

/// Brilho ou movimento do botão +, igual ao da prévia. Só 5 skins
/// têm: Neon (brilho pulsante), Terminal (piscando), Bolha e Chiclete
/// (flutuando) e Pôr do Sol (brilho âmbar parado). Nas outras, o botão
/// passa direto, sem nada por cima. Sem movimento reduzido, some.
class _SkinFabEffect extends StatefulWidget {
  const _SkinFabEffect({required this.child});
  final Widget child;

  @override
  State<_SkinFabEffect> createState() => _SkinFabEffectState();
}

class _SkinFabEffectState extends State<_SkinFabEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _wantedDuration(),
  )..repeat();

  Duration _wantedDuration() {
    switch (NotoSkin.current.name) {
      case 'Neon':
        return const Duration(milliseconds: 1800);
      case 'Terminal':
        return const Duration(milliseconds: 1000);
      case 'Bolha':
      case 'Chiclete':
        return const Duration(milliseconds: 3000);
      default:
        return const Duration(milliseconds: 3000);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = NotoSkin.current;
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16 * skin.radius);
    switch (skin.name) {
      case 'Neon':
        // Brilho ao redor do botão, pulsando.
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final pulse =
                .25 + .20 * (0.5 + 0.5 * math.sin(_controller.value * 6.28));
            return Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: pulse),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: widget.child,
        );
      case 'Pôr do Sol':
        // Brilho âmbar parado ao redor do botão.
        return Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: cs.primary.withValues(alpha: .30),
                blurRadius: 18,
                spreadRadius: 2,
              ),
            ],
          ),
          child: widget.child,
        );
      case 'Terminal':
        // Piscando: some e aparece, como cursor de terminal.
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: (_controller.value * 2).floor() % 2 == 0 ? 1 : .45,
            child: child,
          ),
          child: widget.child,
        );
      case 'Bolha':
      case 'Chiclete':
        // Flutuando para cima e para baixo, devagar.
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, math.sin(_controller.value * 6.28) * 4),
            child: child,
          ),
          child: widget.child,
        );
      default:
        return widget.child;
    }
  }
}

/// Plano de fundo animado da skin, atrás do conteúdo da tela inicial.
/// O fundo em si é uma cena viva em tela cheia: ou um arquivo Lottie
/// de uso livre (em assets/backgrounds/) ou uma cena desenhada por
/// código com as cores da skin. Por baixo de tudo vai o gradiente da
/// skin (fundo → superfície), para o Lottie transparente e as cenas
/// não ficarem sobre uma cor chapada. Respeita o "movimento reduzido"
/// do sistema: com ele ligado, mostra o primeiro quadro parado.
class _AnimatedBackground extends StatefulWidget {
  const _AnimatedBackground({this.oled = false});

  /// Preto puro ligado num tema escuro: fundo chapado, sem cena.
  final bool oled;

  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _wantedDuration(),
  );

  // Duração do ciclo do fundo em uso.
  Duration _wantedDuration() {
    final seconds = NotoSkin.current.background.seconds;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = NotoSkin.current;
    final cs = Theme.of(context).colorScheme;
    final bg = skin.background;
    // Tela OLED: preto de verdade, sem gradiente nem cena.
    if (widget.oled) return const ColoredBox(color: Colors.black);
    if (NotoSkinTheme.plainOf(context)) {
      _controller.stop();
      return ColoredBox(color: cs.surface);
    }
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration = _wantedDuration();
    if (_controller.duration != duration) _controller.duration = duration;
    final needsAnimation = !reduceMotion && !skin.staticBackground;
    if (needsAnimation) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Base: gradiente da skin em tela cheia.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [cs.surface, cs.surfaceContainer],
              ),
            ),
          ),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: SkinScenePainter(
                  scene: bg.scene,
                  t: reduceMotion ? 0 : _controller.value,
                  accent: cs.primary,
                  text: cs.onSurface,
                  surface: cs.surface,
                  raised: cs.surfaceContainer,
                  muted: cs.outline,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
