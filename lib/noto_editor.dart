import 'dart:math' as math;
import 'noto_scenes.dart';
import 'noto_skins.dart';
import 'noto_code_block.dart';
import 'noto_mixed_editor.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'noto_rich_editor.dart';
import 'noto_library.dart';

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'noto_features.dart';
import 'noto_formatting.dart';
import 'noto_gallery.dart';
import 'noto_pet_names.dart';
import 'noto_models.dart';
import 'noto_power_tools.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';
import 'noto_audio.dart';
import 'noto_dictation.dart';
import 'noto_evolution.dart';
import 'noto_join.dart';
import 'noto_drawing.dart';
import 'noto_vault.dart';
import 'noto_extras.dart';
import 'noto_secrets.dart';
import 'noto_smart.dart';
import 'noto_speech.dart';
import 'noto_study.dart';
import 'noto_vivo.dart';
import 'noto_typing_fx.dart';
import 'noto_mascot.dart';

/// Tema de uma nota: a skin que ela escolheu ou, sem skin própria, a do app.
ThemeData noteThemeFor(AppStore store, Note note, Brightness brightness) =>
    notoTheme(store, brightness, skinIndex: note.skin ?? store.skin);

class EditorPage extends StatefulWidget {
  const EditorPage({
    super.key,
    required this.store,
    required this.note,
    required this.isNew,
    this.startDictation = false,
  });

  final AppStore store;
  final Note note;
  final bool isNew;

  /// Abre já ouvindo o ditado (atalho "Ditar nota").
  final bool startDictation;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage>
    with WidgetsBindingObserver {
  late final TextEditingController title = TextEditingController(
    text: widget.note.title,
  );
  late final NotoRichController body = NotoRichController(
    text: widget.note.body,
    styles: widget.note.editor['styles'] as List? ?? [],
  );

  final bodyFocus = FocusNode();
  StreamSubscription<String>? _popupEdits;

  late final ScrollController editorScroll = ScrollController(
    initialScrollOffset:
        (widget.note.editor['scroll'] as num?)?.toDouble() ?? 0,
  );
  final List<NotoTable> tables = [];
  final List<Map<String, dynamic>> codeBlocks = [];

  /// Fotos da nota (note.editor['photos']): cada uma tem um marcador
  /// no texto e aparece no ponto em que foi inserida.
  final List<String> photos = [];
  String _lastBodyText = '';

  /// Arquivos de foto que saíram do texto mas ainda podem voltar com
  /// Desfazer: só são apagados do aparelho quando nenhuma versão do
  /// texto (atual, desfazer ou refazer) usa mais a foto.
  final Set<String> _pendingPhotoDeletes = {};
  final List<String> undoStack = [];
  final List<String> redoStack = [];
  TextAlign alignment = TextAlign.left;
  bool hideDone = false;
  bool _countsAsVault = false;
  bool readOnly = false;

  /// Caminho do desenho da nota (note.editor['drawing']): null = sem desenho.
  String? _drawingPath;

  /// Áudios da nota (note.editor['audios']).
  final List<NoteAudio> audios = [];

  /// Nota protegida: abre só para ler, até tocar em "Editar".
  bool protectedNote = false;

  /// Meta de palavras desta nota (0 = sem meta).
  int wordGoal = 0;

  /// Quanto a pessoa já sabe de cada cartão de estudo da nota.
  Map<String, int> studyLevels = {};

  /// Lista que volta desmarcada todo dia (rotina, remédios, academia).
  bool resetDaily = false;
  Timer? autosaveTimer;
  SharedPreferences? editorPrefs;
  String saveLabel = 'Salvo';
  String lastSnapshot = '';
  bool restoringEditor = false;
  bool dirty = false;
  int tableEpoch = 0;

  /// Marca da skin que aparece a cada letra escrita.
  final writingFx = TypingFxController();

  /// Muda quando o nome do pet é escrito na nota.
  final petCalled = ValueNotifier(0);
  late int _titleChars = widget.note.title.length;
  late int _bodyChars = widget.note.body.length;

  /// De qual campo veio a última letra (0 = corpo, 1 = título).
  int _lastTypedField = 0;
  final titleKey = GlobalKey();
  final bodyKey = GlobalKey();

  /// Fundo reagindo à escrita (4.10.0): intensidade da cena da skin,
  /// de 0 (respirando) a 1 (auge). Repouso em 0,25, o ritmo normal.
  final ValueNotifier<double> _bgIntensity = ValueNotifier(.25);

  /// Um toque a cada letra: o fundo da skin acende e abre um anel de
  /// energia no ponto do cursor (4.10.6).
  final ValueNotifier<int> _bgKick = ValueNotifier(0);
  Timer? _bgDecay;
  int _lastBodyLength = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _popupEdits = popupEditedNotes.stream.listen((id) {
      if (id != widget.note.id || !mounted) return;
      restoringEditor = true;
      title.text = widget.note.title;
      body.restore(widget.note.body, const [], 0);
      // Foto cujo marcador sumiu no popup sai da nota aqui (e o arquivo
      // só é apagado quando nenhuma versão do texto precisa mais dele).
      _syncPhotosWithText();
      _lastBodyText = body.text;
      tableEpoch++;
      restoringEditor = false;
      setState(() {});
    });
    if (widget.note.locked) {
      widget.store.vaultScreenOpened();
      _countsAsVault = true;
    }
    final metadata = widget.note.editor;
    hideDone = metadata['hideDone'] == true;
    _drawingPath = metadata['drawing'] as String?;
    audios.addAll(NoteAudio.listFrom(metadata['audios']));
    protectedNote = metadata['protected'] == true;
    wordGoal = metadata['goal'] is int ? metadata['goal'] as int : 0;
    final levels = metadata['study'];
    studyLevels = {
      if (levels is Map)
        for (final entry in levels.entries)
          if (entry.value is int) '${entry.key}': entry.value as int,
    };
    readOnly = protectedNote;
    resetDaily = metadata['resetDaily'] == true;
    codeBlocks.addAll(
      ((metadata['code'] as List?) ?? []).map(
        (e) => Map<String, dynamic>.from(e as Map),
      ),
    );
    if (!widget.note.checklist && codeBlocks.isEmpty) {
      body.text = body.text.replaceAllMapped(
        RegExp(r'^```([^\n]*)\n([\s\S]*?)\n```[ \t]*(?:\n|$)', multiLine: true),
        (m) {
          final language = m[1]!.trim();
          codeBlocks.add({
            'id':
                'code-${DateTime.now().microsecondsSinceEpoch}-${codeBlocks.length}',
            'language':
                [
                  'dart',
                  'python',
                  'javascript',
                  'typescript',
                  'html',
                  'css',
                  'json',
                  'sql',
                  'java',
                  'c',
                  'cpp',
                  'bash',
                ].contains(language)
                ? language
                : 'texto',
            'text': m[2],
            'wrap': false,
          });
          return '';
        },
      );
    }
    photos.addAll(
      ((metadata['photos'] as List?) ?? const []).map((e) => e.toString()),
    );
    // Notas da 4.10.15 guardavam as fotos só na lista, sem marcador no
    // texto: põe os marcadores no fim para elas continuarem aparecendo.
    final markerCount = notoPhotoMarker.allMatches(body.text).length;
    if (markerCount < photos.length) {
      final missing = photos.length - markerCount;
      final markers = List.filled(missing, notoPhotoMarker).join('\n');
      body.text = body.text.isEmpty ? markers : '${body.text}\n$markers';
    }
    tables.addAll(
      ((metadata['tables'] as List?) ?? []).map(
        (e) => NotoTable.fromJson(Map<String, dynamic>.from(e as Map)),
      ),
    );
    alignment =
        TextAlign.values[((metadata['align'] as int?) ?? 0).clamp(
          0,
          TextAlign.values.length - 1,
        )];
    if (RegExp(
      r'^\s*(?:-\s*)?\[[ xX]\]',
      multiLine: true,
    ).hasMatch(body.text)) {
      widget.note.checklist = true;
    }
    if (tables.isEmpty && !widget.note.checklist) {
      final migration = migrateTables(body.text);
      if (migration.tables.isNotEmpty) {
        body.text = migration.text;
        tables.addAll(migration.tables);
      }
    }
    body.selection = TextSelection.collapsed(
      offset: ((metadata['cursor'] as int?) ?? 0).clamp(0, body.text.length),
    );
    _lastBodyText = body.text;
    lastSnapshot = _snapshot();
    title.addListener(_editorChanged);
    body.addListener(_editorChanged);
    _slashBase = body.text;
    body.addListener(_watchSlash);
    _lastBodyLength = body.text.length;
    _titleChars = title.text.length;
    _bodyChars = body.text.length;
    body.addListener(_watchTyping);
    _loadEditorPreferences();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowTaskTip();
      if (widget.startDictation) {
        _dictate();
      } else if (widget.isNew && !widget.note.checklist && body.text.isEmpty) {
        // Nota nova em branco: já abre pronta para escrever.
        bodyFocus.requestFocus();
      }
    });
  }

  void _maybeShowTaskTip() {
    if (!mounted || !widget.note.checklist) return;
    if (!widget.store.takeTip('tasks-enter')) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 4),
        // Acima dos botões de criar: a dica tapava os dois.
        margin: EdgeInsets.fromLTRB(16, 0, 16, 132),
        content: Text(
          'Dica: toque numa tarefa para ver o X de apagar. Enter cria a próxima.',
        ),
      ),
    );
  }

  Map<String, dynamic> _editorData() => {
    'checklist': widget.note.checklist,
    'code': codeBlocks,
    if (photos.isNotEmpty) 'photos': photos,
    'styles': body.marks,
    'tables': tables.map((t) => t.toJson()).toList(),
    'align': alignment.index,
    'hideDone': hideDone,
    if (protectedNote) 'protected': true,
    if (resetDaily) 'resetDaily': true,
    if (resetDaily) 'lastReset': widget.note.editor['lastReset'] ?? dayKey(DateTime.now()),
    if (widget.note.editor['daily'] != null) 'daily': widget.note.editor['daily'],
    if (wordGoal > 0) 'goal': wordGoal,
    if (studyLevels.isNotEmpty) 'study': studyLevels,
    if (_drawingPath != null) 'drawing': _drawingPath,
    if (audios.isNotEmpty) 'audios': [for (final a in audios) a.toJson()],
    'cursor': body.selection.isValid ? body.selection.extentOffset : 0,
    'scroll': editorScroll.hasClients ? editorScroll.offset : 0,
  };
  String _snapshot() => jsonEncode({
    'title': title.text,
    'body': body.text,
    'checklist': widget.note.checklist,
    'code': codeBlocks,
    'photos': photos,
    'styles': body.marks,
    'tables': tables.map((t) => t.toJson()).toList(),
    'align': alignment.index,
  });

  Future<void> _loadEditorPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    editorPrefs = prefs;
    final raw = prefs.getString('editor.draft.${widget.note.id}');
    if (!dirty && raw != null) {
      try {
        final draft = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        final time = DateTime.tryParse(draft['at'] as String? ?? '');
        if (time != null && time.isAfter(widget.note.updatedAt)) {
          _restoreSnapshot(draft['snapshot'] as String);
          saveLabel = 'Texto não salvo recuperado';
          dirty = true;
          autosaveTimer = Timer(const Duration(milliseconds: 700), _autosave);
        }
      } catch (_) {
        /* Keep the persisted note if a draft is malformed. */
      }
    }
    setState(() {});
  }

  bool _justCalledPet() {
    final field = _lastTypedField == 1 ? title : body;
    final cursor = field.selection.baseOffset;
    if (cursor < 0 || cursor > field.text.length) return false;
    return callsPet(
      field.text.substring(math.max(0, cursor - 60), cursor),
      widget.store.petNameOf(_noteSkin),
    );
  }

  void _editorChanged() {
    if (restoringEditor || !mounted) return;
    _syncPhotosWithText();
    final typed = title.text.length + body.text.length;
    if (typed > _titleChars + _bodyChars) {
      if (title.text.length > _titleChars) _lastTypedField = 1;
      if (body.text.length > _bodyChars) _lastTypedField = 0;
      // O pulso sempre avisa: a marca ao escrever só aparece se estiver
      // ligada, e o pet do tema usa o mesmo aviso para se animar.
      writingFx.pulse();
      if (_justCalledPet()) petCalled.value++;
      if (widget.store.livingBackground) _bgKick.value++;
    }
    _titleChars = title.text.length;
    _bodyChars = body.text.length;
    final next = _snapshot();
    if (next != lastSnapshot) {
      undoStack.add(lastSnapshot);
      if (undoStack.length > 100) undoStack.removeAt(0);
      redoStack.clear();
      lastSnapshot = next;
      dirty = true;
      saveLabel = 'Salvando…';
      autosaveTimer?.cancel();
      _writeDraft();
      autosaveTimer = Timer(const Duration(milliseconds: 700), _autosave);
    }
    _prunePendingPhotoDeletes();
    setState(() {});
  }

  /// Centro do cursor, para a cena do fundo reagir ali.
  Offset? _caretFocus() => _caretRect()?.center;

  /// Posição do cursor na tela, para a marca desenhar ali.
  Rect? _caretRect() {
    Rect? caretOf(RenderEditable? editable, TextSelection selection) {
      if (editable == null || !editable.hasSize || !selection.isValid) {
        return null;
      }
      final rect = editable.getLocalRectForCaret(selection.extent);
      return Rect.fromPoints(
        editable.localToGlobal(rect.topLeft),
        editable.localToGlobal(rect.bottomRight),
      );
    }

    final isTitle = _lastTypedField == 1;
    final rect = caretOf(
      findEditableIn(
        (isTitle ? titleKey : bodyKey).currentContext?.findRenderObject(),
      ),
      isTitle ? title.selection : body.selection,
    );
    if (rect != null) return rect;
    // Nas listas de tarefas o campo vem do editor misto: usa o que está
    // com o cursor agora.
    final state = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (state == null) return null;
    return caretOf(state.renderEditable, state.textEditingValue.selection);
  }

  Future<void> _writeDraft() async {
    final prefs = editorPrefs ?? await SharedPreferences.getInstance();
    if (saved) return;
    await prefs.setString(
      'editor.draft.${widget.note.id}',
      jsonEncode({
        'at': DateTime.now().toIso8601String(),
        'snapshot': _snapshot(),
      }),
    );
  }

  Future<void> _autosave() async {
    if (saved || !dirty) return;
    final snapshot = _snapshot();
    try {
      await _saveDraft();
      if (!mounted) return;
      if (snapshot == _snapshot()) {
        dirty = false;
        await editorPrefs?.remove('editor.draft.${widget.note.id}');
        if (mounted) setState(() => saveLabel = 'Salvo');
      }
    } catch (_) {
      if (mounted) setState(() => saveLabel = 'Não salvou · toque para tentar de novo');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _writeDraft();
      _autosave();
    }
  }

  void _restoreSnapshot(String raw) {
    final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    restoringEditor = true;
    widget.note.checklist = data['checklist'] as bool? ?? widget.note.checklist;
    title.text = data['title'] as String;
    body.restore(
      data['body'] as String,
      data['styles'] as List? ?? [],
      body.selection.isValid ? body.selection.extentOffset : 0,
    );
    codeBlocks
      ..clear()
      ..addAll(
        ((data['code'] as List?) ?? []).map(
          (e) => Map<String, dynamic>.from(e as Map),
        ),
      );
    tables
      ..clear()
      ..addAll(
        (data['tables'] as List).map(
          (e) => NotoTable.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      );
    final photosBefore = List<String>.from(photos);
    photos
      ..clear()
      ..addAll(
        ((data['photos'] as List?) ?? const []).map((e) => e.toString()),
      );
    // Foto que saiu na restauração (undo de uma inserção, por exemplo)
    // continua no aparelho enquanto o histórico ainda puder trazê-la.
    for (final path in photosBefore) {
      if (!photos.contains(path)) _pendingPhotoDeletes.add(path);
    }
    for (final path in photos) {
      _pendingPhotoDeletes.remove(path);
    }
    _lastBodyText = body.text;
    alignment = TextAlign.values[data['align'] as int];
    tableEpoch++;
    restoringEditor = false;
    lastSnapshot = _snapshot();
    _prunePendingPhotoDeletes();
  }

  void _historyEdit(bool redo) {
    final source = redo ? redoStack : undoStack;
    if (source.isEmpty) return;
    (redo ? undoStack : redoStack).add(_snapshot());
    _restoreSnapshot(source.removeLast());
    dirty = true;
    saveLabel = 'Salvando…';
    _writeDraft();
    autosaveTimer?.cancel();
    autosaveTimer = Timer(const Duration(milliseconds: 700), _autosave);
    setState(() {});
  }

  String get fullText => [
    stripPhotoMarkers(body.text),
    ...tables.map((t) => t.plainText),
    ...codeBlocks.map((c) => c['text'] as String),
  ].where((s) => s.isNotEmpty).join('\n\n');
  String get fullMarkdown => [
    stripPhotoMarkers(body.text),
    ...tables.map((t) => t.markdown),
    ...codeBlocks.map((c) => '```${c['language']}\n${c['text']}\n```'),
  ].where((s) => s.isNotEmpty).join('\n\n');
  int get selectedWords {
    final s = body.selection;
    if (!s.isValid || s.isCollapsed) return 0;
    final text = s.textInside(body.text).trim();
    return text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
  }

  Future<void> _copyAll() async {
    await Clipboard.setData(ClipboardData(text: '${title.text}\n\n$fullText'));
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(duration: Duration(seconds: 2), content: Text('Nota copiada')));
    }
  }

  Future<void> _findReplace() async {
    final find = TextEditingController(), replace = TextEditingController();
    var result = '';
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          void search(bool replaceOne, bool all) {
            final needle = find.text;
            if (needle.isEmpty) {
              update(() => result = 'Digite o que você quer buscar');
              return;
            }
            if (all) {
              var count = 0;
              restoringEditor = true;
              var offset = 0;
              while (true) {
                final at = body.text.indexOf(needle, offset);
                if (at < 0) break;
                body.value = TextEditingValue(
                  text: body.text.replaceRange(
                    at,
                    at + needle.length,
                    replace.text,
                  ),
                  selection: TextSelection.collapsed(
                    offset: at + replace.text.length,
                  ),
                );
                offset = at + replace.text.length;
                count++;
              }
              for (final table in tables) {
                for (final row in table.cells) {
                  for (var c = 0; c < row.length; c++) {
                    count += needle.allMatches(row[c]).length;
                    row[c] = row[c].replaceAll(needle, replace.text);
                  }
                }
                table.revision++;
              }
              restoringEditor = false;
              _editorChanged();
              update(
                () => result = count == 1
                    ? '1 trecho substituído'
                    : '$count trechos substituídos',
              );
              return;
            }
            final selection = body.selection;
            if (replaceOne &&
                selection.isValid &&
                selection.textInside(body.text) == needle) {
              body.value = TextEditingValue(
                text: body.text.replaceRange(
                  selection.start,
                  selection.end,
                  replace.text,
                ),
                selection: TextSelection.collapsed(
                  offset: selection.start + replace.text.length,
                ),
              );
            }
            final from = body.selection.isValid ? body.selection.end : 0;
            var at = body.text.indexOf(needle, from);
            if (at < 0) at = body.text.indexOf(needle);
            if (at >= 0) {
              body.selection = TextSelection(
                baseOffset: at,
                extentOffset: at + needle.length,
              );
            }
            final inTables = tables.fold<int>(
              0,
              (n, t) => n + needle.allMatches(t.plainText).length,
            );
            update(
              () => result = at >= 0
                  ? 'Encontrado e selecionado no texto'
                  : inTables > 0
                  ? 'Encontrado só nas tabelas. Use "Substituir tudo".'
                  : 'Nada encontrado',
            );
          }

          return AlertDialog(
            title: const Text('Buscar e substituir'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: find,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Buscar (maiúsculas contam)',
                    ),
                  ),
                  TextField(
                    controller: replace,
                    decoration: const InputDecoration(
                      labelText: 'Substituir por',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(result),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => search(false, false),
                        child: const Text('Próximo'),
                      ),
                      TextButton(
                        onPressed: () => search(true, false),
                        child: const Text('Substituir'),
                      ),
                      TextButton(
                        onPressed: () => search(false, true),
                        child: const Text('Substituir tudo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Fechar'),
              ),
            ],
          );
        },
      ),
    );
    // Dialog transition must finish before its text fields release controllers.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    find.dispose();
    replace.dispose();
  }

  Future<void> _pickTextColor(bool highlight) async {
    final color = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(highlight ? 'Marca-texto' : 'Cor do trecho'),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c
                in highlight
                    ? [
                        0xFFFFEB3B,
                        0xFFB9F6CA,
                        0xFFFFB3DE,
                        0xFFD1B3FF,
                        0xFF80DEEA,
                        0x00000000,
                      ]
                    : [
                        0xFF7C3AED,
                        0xFFD0187D,
                        0xFF2457F5,
                        0xFF007D63,
                        0xFFD34716,
                        0xFF161020,
                        0xFFFFFFFF,
                      ])
              Semantics(
                label: 'Cor ${c.toRadixString(16)}',
                button: true,
                child: InkWell(
                  onTap: () => Navigator.pop(ctx, c),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(c),
                      borderRadius: skinRadiusFor(_noteSkin, 12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: c == 0 ? const Icon(Icons.format_color_reset) : null,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
    if (color != null && mounted) {
      body.apply(highlight ? 'highlight' : 'color', color);
      bodyFocus.requestFocus();
    }
  }

  void _tool(String key) {
    switch (key) {
      case 'table':
        _insertTable();
        break;
      case 'datetime':
        _insertText(DateFormat("dd/MM/yyyy 'às' HH:mm").format(DateTime.now()));
        break;
      case 'dictate':
        _dictate();
        break;
      case 'wiki':
        _linkNote();
        break;
      case 'study-card':
        _insertText('Pergunta :: Resposta');
        break;
      case 'color':
        _pickTextColor(false);
        break;
      case 'highlight':
        _pickTextColor(true);
        break;
      case 'search':
        _findReplace();
        break;
      case 'copy':
        _copyAll();
        break;
      // Sem 'font': a fonte saiu do "Formatar texto" (é redundante) e a
      // escolha dela mora na "Aparência da nota".
      case 'case':
        _changeCase();
        break;
      case 'align':
        _pickAlignment();
        break;
      default:
        _format(key);
    }
  }

  Future<void> _pickAlignment() async {
    const options = [
      (TextAlign.left, 'À esquerda', Icons.format_align_left_rounded),
      (TextAlign.center, 'Centralizado', Icons.format_align_center_rounded),
      (TextAlign.right, 'À direita', Icons.format_align_right_rounded),
      (TextAlign.justify, 'Justificado', Icons.format_align_justify_rounded),
    ];
    final picked = await _noteSheet<TextAlign>(
      useSafeArea: true,
      builder: (ctx) => NotoSheetBody(
 title: 'Alinhamento',
 children: [
            
            for (final option in options)
              NotoListTile(
                leading: Icon(option.$3),
                title: Text(option.$2),
                selected: alignment == option.$1,
                onTap: () => Navigator.pop(ctx, option.$1),
              ),
          ],
),
    );
    if (picked == null || !mounted) return;
    setState(() => alignment = picked);
    _editorChanged();
  }

  /// Coloca texto no cursor (texto comum) ou numa linha nova (lista de tarefas).
  void _insertText(String text) {
    if (text.isEmpty) return;
    if (widget.note.checklist) {
      body.text = body.text.trim().isEmpty ? text : '${body.text}\n$text';
      tableEpoch++;
      _editorChanged();
      return;
    }
    final selection = body.selection;
    final at = selection.isValid ? selection.start : body.text.length;
    final end = selection.isValid ? selection.end : body.text.length;
    final before = body.text.substring(0, at);
    final spacer = before.isEmpty || before.endsWith(' ') || before.endsWith('\n')
        ? ''
        : ' ';
    final insert = '$spacer$text';
    body.value = TextEditingValue(
      text: body.text.replaceRange(at, end, insert),
      selection: TextSelection.collapsed(offset: at + insert.length),
    );
    bodyFocus.requestFocus();
  }

  Future<void> _dictate() async {
    final text = await showDictation(context);
    if (text == null || !mounted) return;
    _insertText(text);
  }

  /// Desmarca todas as tarefas ou apaga as concluídas.
  void _rewriteTasks({required bool remove}) {
    final task = RegExp(r'^(\s*(?:[-*]\s*)?)\[([xX])\](.*)$');
    final lines = <String>[];
    var changed = 0;
    for (final line in body.text.split('\n')) {
      final match = task.firstMatch(line);
      if (match == null) {
        lines.add(line);
        continue;
      }
      changed++;
      if (!remove) lines.add('${match.group(1)}[ ]${match.group(3)}');
    }
    if (changed == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Nenhuma tarefa concluída.')),
      );
      return;
    }
    body.text = lines.isEmpty ? '- [ ] ' : lines.join('\n');
    tableEpoch++;
    _editorChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: Text(
          remove
              ? (changed == 1 ? '1 tarefa apagada' : '$changed tarefas apagadas')
              : (changed == 1
                    ? '1 tarefa desmarcada'
                    : '$changed tarefas desmarcadas'),
        ),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => _historyEdit(false),
        ),
      ),
    );
  }

  void _undoSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: Text(message),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => _historyEdit(false),
        ),
      ),
    );
  }

  /// Ordena de A a Z. Nas tarefas, ordena cada bloco de tarefas e mantém
  /// as pendentes antes das feitas; no texto, ordena todas as linhas com texto.
  void _sortLines({required bool tasksOnly}) {
    final lines = body.text.split('\n');
    int compare(String a, String b) =>
        foldForSearch(a.trim()).compareTo(foldForSearch(b.trim()));
    if (!tasksOnly) {
      final filled = lines.where((l) => l.trim().isNotEmpty).toList()
        ..sort(compare);
      if (filled.length < 2) return;
      body.text = filled.join('\n');
    } else {
      final task = RegExp(r'^\s*(?:[-*]\s*)?\[([ xX])\]\s?(.*)$');
      final out = <String>[];
      var block = <String>[];
      void flush() {
        String text(String l) => task.firstMatch(l)?.group(2) ?? l;
        bool done(String l) => task.firstMatch(l)?.group(1) != ' ';
        block.sort((a, b) {
          if (done(a) != done(b)) return done(a) ? 1 : -1;
          return compare(text(a), text(b));
        });
        out.addAll(block);
        block = [];
      }
      for (final line in lines) {
        if (task.hasMatch(line)) {
          block.add(line);
        } else {
          flush();
          out.add(line);
        }
      }
      flush();
      body.text = out.join('\n');
    }
    tableEpoch++;
    _editorChanged();
    _undoSnack('Linhas ordenadas de A a Z');
  }

  Future<void> _changeCase() async {
    final selection = body.selection;
    if (!selection.isValid || selection.isCollapsed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Selecione o trecho primeiro.')),
      );
      return;
    }
    final mode = await _noteSheet<int>(
      useSafeArea: true,
      builder: (ctx) => NotoSheetBody(
 title: 'Maiúsculas e minúsculas',
 children: [
            NotoListTile(
              title: const Text('MAIÚSCULAS'),
              onTap: () => Navigator.pop(ctx, 0),
            ),
            NotoListTile(
              title: const Text('minúsculas'),
              onTap: () => Navigator.pop(ctx, 1),
            ),
            NotoListTile(
              title: const Text('Primeira Letra De Cada Palavra'),
              onTap: () => Navigator.pop(ctx, 2),
            ),
            NotoListTile(
              title: const Text('Primeira letra da frase'),
              onTap: () => Navigator.pop(ctx, 3),
            ),
          ],
),
    );
    if (mode == null || !mounted) return;
    final text = selection.textInside(body.text);
    String capital(String word) => word.isEmpty
        ? word
        : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    final changed = switch (mode) {
      0 => text.toUpperCase(),
      1 => text.toLowerCase(),
      2 => text.split(' ').map(capital).join(' '),
      _ => capital(text),
    };
    body.value = body.value.copyWith(
      text: body.text.replaceRange(selection.start, selection.end, changed),
      selection: TextSelection(
        baseOffset: selection.start,
        extentOffset: selection.start + changed.length,
      ),
    );
    bodyFocus.requestFocus();
  }

  Future<void> _addManyTasks() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Adicionar várias tarefas'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Uma tarefa por linha\nLeite\nPão\nOvos',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    controller.dispose();
    if (text == null || !mounted) return;
    final items = text
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^\s*(?:[-*•]|\d+\s?[.)\-–])\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .map((line) => '- [ ] $line')
        .toList();
    if (items.isEmpty) return;
    // Tira a tarefa vazia do fim, se houver, antes de adicionar.
    final current = body.text.replaceFirst(RegExp(r'\n?- \[ \] ?$'), '');
    body.text = [if (current.trim().isNotEmpty) current, ...items].join('\n');
    tableEpoch++;
    _editorChanged();
    _undoSnack(
      items.length == 1
          ? '1 tarefa adicionada'
          : '${items.length} tarefas adicionadas',
    );
  }

  void _checkAllTasks() {
    final pending = RegExp(r'^(\s*(?:[-*]\s*)?)\[ \](.*)$');
    var changed = 0;
    body.text = body.text.split('\n').map((line) {
      final match = pending.firstMatch(line);
      if (match == null) return line;
      changed++;
      return '${match.group(1)}[x]${match.group(2)}';
    }).join('\n');
    if (changed == 0) return;
    tableEpoch++;
    _editorChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Tudo feito! 🎉'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => _historyEdit(false),
        ),
      ),
    );
  }

  Future<void> _copyPending() async {
    final pending = RegExp(r'^\s*(?:[-*]\s*)?\[ \]\s?(.*)$');
    final items = [
      for (final line in body.text.split('\n'))
        if (pending.firstMatch(line)?.group(1)?.trim().isNotEmpty ?? false)
          '• ${pending.firstMatch(line)!.group(1)!.trim()}',
    ];
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Nada pendente nesta lista.')),
      );
      return;
    }
    final header = title.text.trim().isEmpty ? '' : '${title.text.trim()}\n';
    await Clipboard.setData(ClipboardData(text: '$header${items.join('\n')}'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 2),
        content: Text(
          items.length == 1 ? '1 item copiado' : '${items.length} itens copiados',
        ),
      ),
    );
  }

  Future<void> _readAloud() async {
    final parts = speechParts(title.text, fullText);
    if (parts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Escreva alguma coisa para o Noto ler.'),
        ),
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await _noteSheet<void>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => ReadAloudSheet(parts: parts),
    );
  }

  Future<void> _study() async {
    final cards = studyCards(body.text);
    if (cards.isEmpty) {
      final add = await showStudyHelp(context);
      if (add != true || !mounted || readOnly) return;
      final before = body.text.trimRight();
      body.text = '${before.isEmpty ? '' : '$before\n'}Pergunta :: Resposta';
      tableEpoch++;
      _editorChanged();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Theme(
          data: Theme.of(context),
          child: StudyPage(
            title: title.text.trim().isEmpty ? 'Estudar' : title.text.trim(),
            cards: cards,
            levels: studyLevels,
            still: widget.store.reduceMotion,
            onLevels: (levels) => studyLevels = levels,
          ),
        ),
      ),
    );
    if (!mounted) return;
    // Só os cartões que ainda estão na nota; estudar não conta como edição.
    final fronts = {for (final card in studyCards(body.text)) card.front};
    studyLevels.removeWhere((front, _) => !fronts.contains(front));
    widget.note.editor = {...widget.note.editor, 'study': studyLevels};
    await widget.store.save();
  }

  Future<void> _pickWordGoal() async {
    final picked = await _noteSheet<int>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => NotoSheetBody(
        title: 'Meta de palavras',
        subtitle: 'Uma barra mostra quanto falta enquanto você escreve. '
            'Esta nota tem $words ${words == 1 ? 'palavra' : 'palavras'}.',
        children: [
          for (final value in const [0, 100, 250, 500, 1000, 2000])
            NotoRadioTile<int>(
              value: value,
              groupValue: wordGoal,
              title: Text(value == 0 ? 'Sem meta' : '$value palavras'),
              onChanged: (choice) => Navigator.pop(ctx, choice),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => wordGoal = picked);
    await _saveDraft();
  }

  /// Quanto falta para a meta de palavras da nota.
  Widget _goalBar() => ValueListenableBuilder<TextEditingValue>(
        valueListenable: body,
        builder: (context, _, __) {
          final cs = Theme.of(context).colorScheme;
          final count = words;
          final done = count >= wordGoal;
          return Semantics(
            label: '$count de $wordGoal palavras',
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: skinRadius(6),
                        child: LinearProgressIndicator(
                          value: (count / wordGoal).clamp(0.0, 1.0),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      done ? 'Meta batida: $count' : '$count de $wordGoal',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: done ? cs.primary : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  /// Indeciso? O Noto escolhe por onde começar.
  Future<void> _pickRandomTask() async {
    final tasks = [
      for (final line in readablePreview(body.text).split('\n'))
        if (line.startsWith('☐') && line.substring(1).trim().isNotEmpty)
          line.substring(1).trim(),
    ];
    if (tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Nenhuma tarefa para sortear.'),
        ),
      );
      return;
    }
    final random = math.Random();
    var picked = tasks[random.nextInt(tasks.length)];
    await _noteSheet<void>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, redraw) => NotoSheetBody(
          title: 'O Noto escolheu',
          subtitle: 'Entre ${tasks.length} ${tasks.length == 1 ? 'tarefa' : 'tarefas'} por fazer',
          children: [
            NotoPanel(
              selected: true,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  picked,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (tasks.length > 1)
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => redraw(() {
                    final others = [
                      for (final task in tasks)
                        if (task != picked) task,
                    ];
                    if (others.isNotEmpty) {
                      picked = others[random.nextInt(others.length)];
                    }
                  }),
                  icon: const Icon(Icons.casino_outlined),
                  label: const Text('Sortear outra'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showNoteInfo() async {
    String date(DateTime value) =>
        DateFormat("dd/MM/yyyy 'às' HH:mm").format(value);
    final pending = countPendingTasks(body.text);
    final done = countDoneTasks(body.text);
    final rows = <(String, String)>[
      ('Criada', date(widget.note.createdAt)),
      ('Editada', date(widget.note.updatedAt)),
      ('Pasta', widget.note.folder),
      if (widget.note.tags.isNotEmpty)
        ('Tags', widget.note.tags.map((t) => '#$t').join(' ')),
      ('Palavras', '$words'),
      ('Caracteres', '$characters'),
      ('Tempo de leitura', readingMinutes <= 1 ? 'menos de 1 min' : '$readingMinutes min'),
      if (pending + done > 0) ('Tarefas', '$done de ${pending + done} feitas'),
      if (widget.note.reminderAt != null)
        ('Lembrete', date(widget.note.reminderAt!)),
      if (widget.note.dueAt != null)
        ('Prazo', DateFormat('dd/MM/yyyy').format(widget.note.dueAt!)),
      ('Versões guardadas', '${widget.store.historyFor(widget.note).length}'),
    ];
    await _noteSheet<void>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
 title: 'Informações da nota',
 children: [
              
              for (final row in rows)
                NotoListTile(
                  dense: true,
                  title: Text(row.$1),
                  trailing: Text(
                    row.$2,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
),
    );
  }

  /// Apagou a única tarefa: a nota volta a ficar em branco.
  void _lastLineDeleted() {
    widget.note.checklist = false;
    body.text = '';
    tableEpoch++;
    _editorChanged();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 6), persist: false,
          content: const Text('Tarefa apagada'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => _historyEdit(false),
          ),
        ),
      );
  }

  /// Tira a lista de tarefas da nota e deixa só o texto. Dá para desfazer.
  void _deleteTaskList() {
    if (!hasTaskLines(body.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Esta nota não tem lista.')),
      );
      return;
    }
    final rest = removeTaskLines(body.text);
    // Sem tarefas, a nota vira texto comum com o que sobrou.
    widget.note.checklist = false;
    body.text = rest;
    tableEpoch++;
    _editorChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Lista excluída da nota'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => _historyEdit(false),
        ),
      ),
    );
  }

  /// Largura do sumário: menor em tela estreita, para nunca esmagar o
  /// texto da nota.
  double _summaryWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width * .42).clamp(132.0, 174.0);

  /// Sumário flutuante: em tela estreita (celular deitado, tela pequena)
  /// ou com o teclado aberto, o painel passa por cima do texto em vez de
  /// tomar a largura dele. Em tela larga ele fica encaixado na lateral.
  bool _summaryFloats(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.size.width < 520 || media.viewInsets.bottom > 0;
  }

  /// Sumário da nota na lateral: os títulos (linhas com #) ficam à
  /// direita do texto e um toque pula para o trecho. [floating] é a
  /// versão que passa por cima do texto, com sombra.
  Widget _summaryPanel(BuildContext context, {bool floating = false}) {
    final cs = Theme.of(context).colorScheme;
    final fg = editorTextColor ?? cs.onSurface;
    final sections = extractSections(body.text);
    return Container(
      width: _summaryWidth(context),
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: floating ? .98 : .94),
        borderRadius: skinRadiusFor(_noteSkin, 14),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: floating
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 4, 6),
                  child: Text(
                    'Sumário',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: fg,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Fechar sumário',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: fg),
                onPressed: () => setState(() => summaryOpen = false),
              ),
            ],
          ),
          Expanded(
            child: sections.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                    child: Text(
                      'Sem títulos ainda. Use Formatar texto > Título.',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: fg.withValues(alpha: .7),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 10),
                    itemCount: sections.length,
                    itemBuilder: (_, index) {
                      final section = sections[index];
                      return InkWell(
                        onTap: () {
                          body.selection = TextSelection.collapsed(
                            offset: section.offset.clamp(0, body.text.length),
                          );
                          bodyFocus.requestFocus();
                        },
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            10.0 + (section.level - 1) * 10,
                            7,
                            8,
                            7,
                          ),
                          child: Text(
                            section.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: section.level == 1 ? 12.5 : 11.5,
                              fontWeight: section.level == 1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: fg,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static const _shortcutChannel = MethodChannel('noto/share');

  /// Cria um ícone da nota na tela inicial do celular.
  /// Nota popup: a nota vira uma janelinha por cima dos outros apps,
  /// editável ali mesmo. O editor fecha para não haver duas cópias abertas.
  Future<void> _openAsPopup() async {
    final messenger = ScaffoldMessenger.of(context);
    if (!canBePopup(widget.note)) {
      messenger.showSnackBar(
        const SnackBar(duration: Duration(seconds: 2),
          content: Text('Notas com tabela ou código não abrem como popup.'),
        ),
      );
      return;
    }
    final allowed =
        await _shortcutChannel.invokeMethod<bool>('popupAllowed').catchError(
          (Object _) => false,
        ) ??
        false;
    if (!mounted) return;
    if (!allowed) {
      final go = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.picture_in_picture_alt_rounded),
          title: const Text('Deixar a nota flutuando?'),
          content: const Text(
            'Para a nota aparecer por cima dos outros apps, o Android pede uma '
            'permissão. Na tela que vai abrir, ative "Noto" em '
            '"Sobrepor a outros apps" e volte aqui.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Agora não'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Permitir'),
            ),
          ],
        ),
      );
      if (go == true) {
        await _shortcutChannel
            .invokeMethod('askPopupPermission')
            .catchError((Object _) {});
      }
      return;
    }
    await _saveDraft();
    if (!mounted) return;
    final cs = Theme.of(context).colorScheme;
    final noteColor = widget.note.color == 0
        ? cs.surfaceContainerHigh
        : NotoAppearance.noteColors[NotoAppearance.safeNoteColorIndex(
            widget.note.color,
          )];
    // O popup herda o estilo da própria nota: a cor do texto escolhida
    // (ou branco, quando há papel de parede) vence o cálculo pela cor
    // de fundo, que só vale quando a nota não tem cor de texto própria.
    final ink =
        editorTextColor ??
        (noteColor.computeLuminance() > .45
            ? const Color(0xFF1A1A1F)
            : const Color(0xFFF4F4F7));
    // Papel de parede da nota, igual ao do editor: foto própria começa
    // com "file:" e o lado nativo lê o arquivo; os prontos vão como
    // caminho do asset e o lado nativo lê dentro do app. Sem papel de
    // parede vai nulo e o popup usa só a cor da nota, como antes.
    String? wallpaperArg;
    final customWallpaper = widget.note.customWallpaper;
    if (customWallpaper != null && FileCache.exists(customWallpaper)) {
      wallpaperArg = 'file:$customWallpaper';
    } else if (widget.note.wallpaper > 0 &&
        widget.note.wallpaper < NotoAppearance.wallpaperPaths.length) {
      wallpaperArg = NotoAppearance.wallpaperPaths[widget.note.wallpaper];
    }
    // A cor de destaque da skin da nota vale no popup quando o usuário
    // não escolheu uma cor própria (mesma regra do tema do app); se ele
    // escolheu, a dele vence, e cs.primary já é ela.
    final popupAccent = widget.store.accentCustom
        ? cs.primary
        : (_noteSkin.palette?.accent ?? cs.primary);
    // Fundo do popup: papel de parede da nota ou, quando ela não tem papel
    // nem cor própria, a cena da skin (a mesma do editor) vira uma imagem
    // de fundo, com o véu claro por cima.
    var popupWallpaper = wallpaperArg;
    var popupDarkness = widget.note.wallpaperDarkness;
    // A cena da skin vira o fundo do popup (a mesma do editor), como
    // uma foto parada. Com preto puro, nada de cena: o fundo tem de
    // ficar preto.
    final oledNow =
        widget.store.pureBlack &&
        (_noteSkin.palette?.dark ?? cs.brightness == Brightness.dark);
    if (!oledNow && popupWallpaper == null && widget.note.color == 0) {
      final pal = _noteSkin.palette;
      popupWallpaper = await writeSceneSnapshot(
        scene: _noteSkin.background.scene,
        accent: pal?.accent ?? cs.primary,
        text: pal?.text ?? cs.onSurface,
        surface: pal?.surface ?? cs.surface,
        raised: pal?.raised ?? cs.surfaceContainer,
        muted: pal?.muted ?? cs.outline,
        scrim: .5,
      );
      if (popupWallpaper != null) popupDarkness = .5;
    }
    if (!mounted) return;
    final ok =
        await _shortcutChannel.invokeMethod<bool>('openPopup', {
          'id': widget.note.id,
          'title': widget.note.title,
          'body': popupDisplayBody(widget.note.body),
          'bg': noteColor.toARGB32(),
          'fg': ink.toARGB32(),
          'accent': popupAccent.toARGB32(),
          'wallpaper': popupWallpaper,
          'wallpaperDarkness': popupDarkness,
          'fontTitle': NotoAppearance.familyAt(
            widget.note.titleFont ?? widget.note.font,
          ),
          'fontBody': NotoAppearance.familyAt(
            widget.note.bodyFont ?? widget.note.font,
          ),
          // Cantos, borda e sombra da skin da nota (ou da do app, se a
          // nota não tiver uma): o lado nativo desenha o popup com eles.
          'skinRadius': _noteSkin.radius,
          'skinBorder': _noteSkin.border,
          'skinHardShadow': _noteSkin.hardShadow,
          'leave': true,
        }).catchError((Object _) => false) ??
        false;
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      messenger.showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Não deu para abrir a nota popup.')),
      );
    }
  }

  Future<void> _pinToHomeScreen() async {
    if (widget.note.locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Notas do cofre não ganham atalho.')),
      );
      return;
    }
    final persisted = await _saveDraft();
    if (!mounted) return;
    if (!persisted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Escreva algo na nota primeiro.')),
      );
      return;
    }
    var ok = false;
    try {
      ok = await _shortcutChannel.invokeMethod<bool>('pinShortcut', {
            'id': widget.note.id,
            'title': displayTitle(widget.note),
          }) ??
          false;
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 2),
        content: Text(
          ok
              ? 'Confirme no aviso do celular para pôr a nota na tela inicial.'
              : 'Este celular não deixa criar atalhos de notas.',
        ),
      ),
    );
  }

  /// Links, e-mails e telefones da nota, para abrir com um toque.
  void _showLinks(List<NoteLink> links) {
    _noteSheet<void>(
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * .7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            MediaQuery.viewPaddingOf(ctx).bottom + 12,
          ),
          children: [
            const NotoSheetTitle(
              'Links da nota',
              subtitle: 'Toque para abrir. Segure para copiar.',
            ),
            for (final link in links)
              NotoListTile(
                leading: Icon(switch (link.kind) {
                  'email' => Icons.mail_outline_rounded,
                  'phone' => Icons.call_outlined,
                  _ => Icons.public_rounded,
                }),
                title: Text(
                  link.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(switch (link.kind) {
                  'email' => 'Escrever e-mail',
                  'phone' => 'Ligar',
                  _ => 'Abrir no navegador',
                }),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await launchUrl(
                    link.uri,
                    mode: LaunchMode.externalApplication,
                  ).catchError((_) => false);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(duration: Duration(seconds: 2),
                        content: Text('Nenhum app do celular abre esse link.'),
                      ),
                    );
                  }
                },
                onLongPress: () {
                  Clipboard.setData(ClipboardData(text: link.text));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(duration: Duration(seconds: 2), content: Text('Copiado')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Lista toda marcada: oferece arquivar (como no Keep e no Todoist).
  void _listFinished() {
    if (widget.store.celebrate) showConfetti(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Tudo feito! 🎉'),
        action: resetDaily
            ? null
            : SnackBarAction(label: 'Arquivar lista', onPressed: _archiveAndClose),
      ),
    );
  }

  String _slashBase = '';

  /// "/" sozinho no começo de uma linha abre o menu de inserir (como no Notion).
  void _watchSlash() {
    final text = body.text;
    final before = _slashBase;
    _slashBase = text;
    if (restoringEditor || widget.note.checklist || readOnly) return;
    if (text.length != before.length + 1) return;
    final selection = body.selection;
    if (!selection.isValid || !selection.isCollapsed) return;
    final at = selection.baseOffset;
    if (at < 1 || at > text.length || text[at - 1] != '/') return;
    if (at - 1 > 0 && text[at - 2] != '\n') return;
    if (at < text.length && text[at] != '\n') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showSlashMenu(at - 1);
    });
  }

  Future<void> _showSlashMenu(int at) async {
    final value = await _menuSheet(
      title: 'Inserir aqui',
      subtitle: 'Dica: digite / numa linha vazia para abrir este menu',
      sections: const [
        (
          'Texto',
          [
            _MenuAction('heading', Icons.title_rounded, 'Título'),
            _MenuAction('subheading', Icons.text_fields_rounded, 'Subtítulo'),
            _MenuAction('list', Icons.format_list_bulleted_rounded, 'Lista'),
            _MenuAction('numbered', Icons.format_list_numbered_rounded, 'Lista numerada'),
            _MenuAction('quote', Icons.format_quote_rounded, 'Citação'),
          ],
        ),
        (
          'Blocos',
          [
            _MenuAction('checklist', Icons.checklist_rounded, 'Tarefas'),
            _MenuAction('photo', Icons.add_photo_alternate_outlined, 'Foto da galeria'),
            _MenuAction('audio', Icons.mic_none_rounded, 'Gravar áudio'),
            _MenuAction('table', Icons.table_chart_outlined, 'Tabela'),
            _MenuAction('code', Icons.code_rounded, 'Código'),
            _MenuAction('divider', Icons.horizontal_rule_rounded, 'Separador'),
            _MenuAction('datetime', Icons.today_outlined, 'Data e hora'),
            _MenuAction('wiki', Icons.add_link_rounded, 'Ligar a outra nota'),
            _MenuAction('study-card', Icons.school_outlined, 'Cartão de estudo'),
          ],
        ),
      ],
    );
    if (value == null || !mounted) return;
    // Tira a "/" que abriu o menu.
    final text = body.text;
    if (at < text.length && text[at] == '/') {
      body.value = TextEditingValue(
        text: text.replaceRange(at, at + 1, ''),
        selection: TextSelection.collapsed(offset: at),
      );
    }
    // Linha vazia: só põe o começo da linha, sem texto de exemplo.
    const starts = {
      'heading': '## ',
      'subheading': '### ',
      'list': '- ',
      'numbered': '1. ',
      'quote': '> ',
    };
    final start = starts[value];
    if (start != null) {
      body.value = formatSelection(
        body.value,
        prefix: start,
        placeholder: '',
        eachLine: true,
      );
      bodyFocus.requestFocus();
    } else {
      await _runInsertAction(value);
    }
  }

  /// O que cada item dos menus de inserir faz. A barra ("Adicionar") e o
  /// "/" passam por aqui, então os dois caminhos inserem as mesmas coisas,
  /// do mesmo jeito — foto, tabela, código e o resto.
  Future<void> _runInsertAction(String value) async {
    switch (value) {
      case 'photo':
        await _addPhoto();
      case 'audio':
        await _recordAudio();
      case 'add-many':
        await _addManyTasks();
      default:
        _tool(value);
    }
  }

  /// Cola o texto copiado tratando Markdown: títulos viram "## ", listas
  /// viram "- " e tarefas ficam prontas para marcar. Se a nota ainda não
  /// tem título, o primeiro "# " vira o título.
  Future<void> _pasteMarkdown() async {
    var raw = '';
    try {
      raw = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } catch (_) {
      /* Sem área de transferência (ex.: testes). */
    }
    if (!mounted) return;
    if (raw.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 2),
          content: Text('Não tem texto copiado.'),
        ),
      );
      return;
    }
    final md = markdownToNote(raw);
    if (title.text.trim().isEmpty && md.title != null && md.title!.isNotEmpty) {
      title.text = md.title!;
    }
    _insertText(md.body);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 2),
        content: Text('Markdown colado'),
      ),
    );
  }

  /// Salva mudanças que não mexem no texto (proteção, rotina...).
  void _markMetaChanged() {
    dirty = true;
    autosaveTimer?.cancel();
    autosaveTimer = Timer(const Duration(milliseconds: 300), _autosave);
  }

  void _setHideDone(bool value) {
    setState(() => hideDone = value);
    dirty = true;
    autosaveTimer?.cancel();
    autosaveTimer = Timer(const Duration(milliseconds: 300), _autosave);
  }

  void _setChecklistMode(bool on) {
    if (on == widget.note.checklist) return;
    widget.note.checklist = on;
    if (on) {
      // Itens de lista ("- leite", "1- pão", "• ovos") viram tarefas.
      final item = RegExp(r'^(\s*)(?:[-*•]|\d+\s?[.)\-–])\s+(.+)$');
      var converted = 0;
      final lines = body.text.split('\n').map((line) {
        if (RegExp(r'^\s*(?:[-*]\s*)?\[[ xX]\]').hasMatch(line)) return line;
        final match = item.firstMatch(line);
        if (match == null) return line;
        converted++;
        return '${match.group(1)}- [ ] ${match.group(2)}';
      }).toList();
      body.text = lines.join('\n');
      if (converted == 0 && !hasTaskLines(body.text)) {
        body.text = body.text.trim().isEmpty
            ? '- [ ] '
            : '${body.text.trimRight()}\n- [ ] ';
      }
    } else {
      // Tarefas viram itens "- ". Tarefas vazias somem, então uma lista
      // nova sem nada volta a ser uma nota em branco.
      final task = RegExp(r'^\s*(?:[-*]\s*)?\[([ xX])\]\s?(.*)$');
      body.text = body.text
          .split('\n')
          .map((line) {
            final match = task.firstMatch(line);
            if (match == null) return line;
            final text = (match.group(2) ?? '').trim();
            return text.isEmpty ? null : '- $text';
          })
          .whereType<String>()
          .join('\n')
          .trim();
    }
    tableEpoch++;
    _editorChanged();
    if (on) _maybeShowTaskTip();
  }

  /// Tema desta nota. As folhas abrem numa rota nova e herdam o tema de
  /// quem as abre; como [context] fica acima do Theme do editor, sem isto
  /// os menus saíam com a skin do app mesmo dentro de uma nota com skin
  /// própria (fundo, texto, ícones e fonte trocados).
  ThemeData get _noteTheme =>
      noteThemeFor(widget.store, widget.note, Theme.of(context).brightness);

  /// Tema da página: igual ao da nota, menos quando ela tem uma cor clara e
  /// o tema é escuro. Aí a página usa letra escura, como o cartão da lista.
  ThemeData get _pageTheme {
    final theme = _noteTheme;
    final color = NotoAppearance.safeNoteColorIndex(widget.note.color);
    if (color == 0 ||
        theme.brightness == Brightness.light ||
        noteWallpaper(widget.note) != null) {
      return theme;
    }
    final paper = NotoAppearance.noteColors[color];
    if (paper.computeLuminance() <= .45) return theme;
    return notoTheme(widget.store, Brightness.light,
        skinIndex: widget.note.skin ?? widget.store.skin, paper: paper);
  }

  /// Folha com a cara da nota aberta, não a do app.
  Future<T?> _noteSheet<T>({
    required WidgetBuilder builder,
    bool isScrollControlled = false,
    bool useSafeArea = false,
    bool showDragHandle = false,
  }) {
    final theme = _noteTheme;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
      backgroundColor: theme.bottomSheetTheme.modalBackgroundColor,
      builder: (ctx) => Theme(
        data: theme,
        child: DefaultTextStyle(
          style: theme.textTheme.bodyMedium!,
          child: builder(ctx),
        ),
      ),
    );
  }

  /// Folha com linhas de lista, usada nos menus da nota. É o mesmo
  /// estilo dos seletores e das outras folhas do redesign (ícone à
  /// esquerda e nome); a grade antiga de botões redondos deixava esses
  /// menus com cara diferente do resto do app.
  Future<String?> _menuSheet({
    required String title,
    String? subtitle,
    Widget? top,
    required List<(String, List<_MenuAction>)> sections,
  }) {
    return _noteSheet<String>(
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .86,
          ),
          child: NotoSheetMotion(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.viewPaddingOf(ctx).bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NotoSheetTitle(title, subtitle: subtitle),
                  if (top != null) top,
                  for (final section in sections)
                    if (section.$2.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      SectionTitle(section.$1),
                      _MenuList(
                        items: section.$2,
                        onPick: (id) => Navigator.pop(ctx, id),
                      ),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInsertMenu() async {
    final value = await _menuSheet(
      title: 'Adicionar',
      sections: [
        (
          'Na nota',
          [
            if (!widget.note.checklist) ...const [
              _MenuAction('photo', Icons.add_photo_alternate_outlined, 'Foto da galeria'),
              _MenuAction('table', Icons.table_chart_outlined, 'Tabela'),
              _MenuAction('code', Icons.code_rounded, 'Bloco de código'),
              _MenuAction('divider', Icons.horizontal_rule_rounded, 'Separador'),
            ],
            const _MenuAction('audio', Icons.mic_none_rounded, 'Gravar áudio'),
            const _MenuAction('datetime', Icons.today_outlined, 'Data e hora'),
            const _MenuAction('wiki', Icons.add_link_rounded, 'Ligar a outra nota'),
            const _MenuAction('study-card', Icons.school_outlined, 'Cartão de estudo'),
            if (widget.note.checklist)
              const _MenuAction('add-many', Icons.playlist_add_rounded, 'Várias tarefas'),
          ],
        ),
      ],
    );
    if (value == null || !mounted) return;
    await _runInsertAction(value);
  }

  /// Formatação do trecho de texto (título, lista, cor...).
  Future<void> _showFormatText() async {
    final value = await _menuSheet(
      title: 'Formatar texto',
      subtitle: 'Vale para o trecho selecionado ou para onde está o cursor',
      sections: const [
        (
          'Formato',
          [
            _MenuAction('heading', Icons.title_rounded, 'Título'),
            _MenuAction('list', Icons.format_list_bulleted_rounded, 'Lista'),
            _MenuAction('quote', Icons.format_quote_rounded, 'Citação'),
            _MenuAction('case', Icons.text_fields_rounded, 'Maiúsculas'),
          ],
        ),
        (
          'Cor e letra',
          [
            // Sem "Fonte" aqui: ela é redundante, porque a fonte do
            // título e do corpo já mora na "Aparência da nota".
            _MenuAction('color', Icons.format_color_text_rounded, 'Cor do texto'),
            _MenuAction('highlight', Icons.highlight_rounded, 'Marca-texto'),
            _MenuAction('align', Icons.format_align_left_rounded, 'Alinhar'),
          ],
        ),
      ],
    );
    if (value == null || !mounted) return;
    _tool(value);
  }

  /// Menu único da nota: ações rápidas no topo e o resto por assunto.
  Future<void> _showNoteMenu() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final note = widget.note;
    final checklist = note.checklist;
    final notified = widget.store.pinnedNotificationNoteId == note.id;
    // As cores vêm da nota, não do app: antes os botões rápidos apareciam
    // com o azul do app sobre o verde da folha.
    final cs = _noteTheme.colorScheme;

    Widget quick(String id, IconData icon, String label, {bool on = false}) {
      final color = on ? cs.onPrimary : cs.onSurface;
      final radius = skinRadiusFor(_noteSkin, 14);
      return Expanded(
        child: NotoTapScale(
          child: Material(
            color: on ? cs.primary : notoButtonFill(cs),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: on ? cs.primary : notoButtonLine(cs)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.pop(context, id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                child: Column(
                  children: [
                    Icon(icon, color: color),
                    const SizedBox(height: 4),
                    // Fonte larga (a pixelada) encolhe em vez de cortar.
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(12) * 1.45,
                      child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final value = await _menuSheet(
      title: title.text.trim().isEmpty ? 'Nota sem título' : title.text.trim(),
      subtitle:
          'Editada ${DateFormat("dd/MM 'às' HH:mm").format(note.updatedAt)} · '
          '$words ${words == 1 ? 'palavra' : 'palavras'}',
      top: Row(
        spacing: 8,
        children: [
          quick(
            'pin',
            note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
            note.pinned ? 'Fixada' : 'Fixar',
            on: note.pinned,
          ),
          quick(
            'favorite',
            note.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
            note.favorite ? 'Favorita' : 'Favoritar',
            on: note.favorite,
          ),
          quick('share', Icons.ios_share_rounded, 'Enviar'),
          quick('copy', Icons.copy_all_rounded, 'Copiar'),
        ],
      ),
      sections: [
        (
          'Organizar',
          const [
            _MenuAction('organize', Icons.drive_file_move_outline, 'Pasta e tags'),
            _MenuAction('reminder', Icons.notifications_none_rounded, 'Lembrete'),
            _MenuAction('task', Icons.flag_outlined, 'Prazo e prioridade'),
            _MenuAction('connections', Icons.hub_outlined, 'Conexões'),
          ],
        ),
        if (checklist)
          (
            'Tarefas',
            [
              _MenuAction(
                'hide-done',
                hideDone
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                hideDone ? 'Mostrar feitas' : 'Esconder feitas',
              ),
              const _MenuAction('add-many', Icons.playlist_add_rounded, 'Várias de uma vez'),
              const _MenuAction('copy-pending', Icons.content_copy_rounded, 'Copiar o que falta'),
              const _MenuAction('pick-task', Icons.casino_outlined, 'Sortear uma'),
              const _MenuAction('check-all', Icons.done_all_rounded, 'Marcar todas'),
              const _MenuAction('uncheck-all', Icons.restart_alt_rounded, 'Desmarcar todas'),
              const _MenuAction('remove-done', Icons.playlist_remove_rounded, 'Apagar feitas'),
              const _MenuAction('sort-tasks', Icons.sort_by_alpha_rounded, 'Ordenar A-Z'),
              const _MenuAction('fresh-copy', Icons.copy_all_outlined, 'Cópia desmarcada'),
              const _MenuAction(
                'delete-list',
                Icons.delete_sweep_outlined,
                'Excluir lista',
                danger: true,
              ),
              _MenuAction(
                'reset-daily',
                resetDaily ? Icons.event_busy_outlined : Icons.event_repeat_outlined,
                resetDaily ? 'Parar de desmarcar' : 'Desmarcar todo dia',
              ),
            ],
          ),
        (
          'Ferramentas',
          [
            const _MenuAction('search', Icons.find_replace_rounded, 'Buscar e trocar'),
            if (!checklist)
              const _MenuAction(
                'paste-md',
                Icons.content_paste_go_rounded,
                'Colar Markdown',
              ),
            const _MenuAction('focus', Icons.fullscreen_rounded, 'Modo foco'),
            const _MenuAction('speak', Icons.volume_up_outlined, 'Ler em voz alta'),
            const _MenuAction('study', Icons.school_outlined, 'Estudar'),
            if (!checklist)
              const _MenuAction('goal', Icons.flag_circle_outlined, 'Meta de palavras'),
            const _MenuAction('draw', Icons.brush_outlined, 'Desenhar'),
            const _MenuAction('audio', Icons.mic_none_rounded, 'Gravar áudio'),
            if (!checklist)
              const _MenuAction('split', Icons.call_split_rounded, 'Dividir nota'),
            _MenuAction(
              'protect',
              protectedNote ? Icons.lock_open_rounded : Icons.edit_off_outlined,
              protectedNote ? 'Tirar proteção' : 'Proteger nota',
            ),
            if (!checklist)
              const _MenuAction(
                'preview',
                Icons.visibility_outlined,
                'Ver formatada',
              ),
            const _MenuAction('info', Icons.info_outline_rounded, 'Informações'),
          ],
        ),
        (
          'Salvar e enviar',
          [
            const _MenuAction('share-image', Icons.image_outlined, 'Como imagem'),
            const _MenuAction('export', Icons.file_upload_outlined, 'Exportar arquivo'),
            const _MenuAction('template', Icons.bookmark_add_outlined, 'Salvar como modelo'),
            const _MenuAction('duplicate', Icons.copy_outlined, 'Duplicar'),
            const _MenuAction('history', Icons.history_rounded, 'Versões antigas'),
            if (!note.locked)
              const _MenuAction('popup', Icons.picture_in_picture_alt_rounded, 'Nota popup'),
            const _MenuAction('home-shortcut', Icons.add_to_home_screen_rounded, 'Atalho na tela inicial'),
            if (!note.locked)
              _MenuAction(
                'widget-note',
                Icons.widgets_outlined,
                widget.store.widgetNoteId == note.id
                    ? 'Já está no widget'
                    : 'Mostrar no widget',
              ),
            _MenuAction(
              'pin-notification',
              notified
                  ? Icons.notifications_off_outlined
                  : Icons.notification_add_outlined,
              notified ? 'Tirar da notificação' : 'Fixar na notificação',
            ),
          ],
        ),
        (
          'Guardar',
          [
            _MenuAction(
              'vault',
              note.locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              note.locked ? 'Tirar do cofre' : 'Mover para o cofre',
            ),
            const _MenuAction('archive', Icons.archive_outlined, 'Arquivar'),
            const _MenuAction(
              'delete',
              Icons.delete_outline_rounded,
              'Lixeira',
              danger: true,
            ),
          ],
        ),
      ],
    );
    if (value == null || !mounted) return;
    await _runNoteAction(value);
  }

  Future<void> _runNoteAction(String value) async {
    switch (value) {
      case 'pin':
        setState(() => widget.store.togglePin(widget.note));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 2),
            content: Text(
              widget.note.pinned
                  ? 'Fixada no topo da tela inicial'
                  : 'Tirada do topo',
            ),
          ),
        );
      case 'favorite':
        setState(() => widget.note.favorite = !widget.note.favorite);
        widget.store.save();
      case 'share':
        await shareNote();
      case 'share-image':
        _syncModel();
        await shareNoteAsImage(
          context,
          title: title.text,
          body: fullText,
          background: NotoAppearance.safeNoteColorIndex(widget.note.color) == 0
              ? null
              : NotoAppearance.noteColors[
                  NotoAppearance.safeNoteColorIndex(widget.note.color)],
          fontFamily: NotoAppearance.familyAt(
            widget.note.bodyFont ?? widget.note.font,
          ),
        );
      case 'copy':
        await _copyAll();
      case 'organize':
        await _showOrganize();
      case 'reminder':
        await chooseReminder();
      case 'task':
        await _showTaskDetails();
      case 'connections':
        await _showConnections();
      case 'history':
        await _showHistory();
      case 'export':
        await _showExport();
      case 'template':
        await _saveAsTemplate();
      case 'draw':
        await _openDrawing();
      case 'audio':
        await _recordAudio();
      case 'split':
        await _splitNote();
      case 'duplicate':
        await _duplicate();
      case 'vault':
        await _toggleVault();
      case 'archive':
        await _archiveAndClose();
      case 'delete':
        await _deleteAndClose();
      case 'hide-done':
        _setHideDone(!hideDone);
      case 'uncheck-all' || 'remove-done':
        _rewriteTasks(remove: value == 'remove-done');
      case 'add-many':
        await _addManyTasks();
      case 'sort-tasks':
        _sortLines(tasksOnly: true);
      case 'fresh-copy':
        // Lista para usar de novo (compras da semana que vem, por exemplo).
        final persisted = await _saveDraft();
        if (!persisted || !mounted) return;
        final copy = widget.store.duplicate(widget.note);
        copy.body = uncheckAllTasks(copy.body);
        await widget.store.save();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 6), persist: false,
            content: const Text('Cópia criada com tudo desmarcado'),
            action: SnackBarAction(
              label: 'Abrir',
              onPressed: () {
                if (!mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EditorPage(store: widget.store, note: copy, isNew: false),
                  ),
                );
              },
            ),
          ),
        );
      case 'delete-list':
        _deleteTaskList();
      case 'paste-md':
        await _pasteMarkdown();
      case 'popup':
        await _openAsPopup();
      case 'home-shortcut':
        await _pinToHomeScreen();
      case 'widget-note':
        final persisted = await _saveDraft();
        if (!mounted) return;
        if (!persisted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(duration: Duration(seconds: 2), content: Text('Escreva algo na nota primeiro.')),
          );
          return;
        }
        widget.store.widgetNoteId = widget.note.id;
        await widget.store.save();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: Duration(seconds: 2),
            content: Text(
              'Pronto! Esta nota aparece no widget "Noto · Nota" da tela inicial.',
            ),
          ),
        );
      case 'check-all':
        _checkAllTasks();
      case 'copy-pending':
        await _copyPending();
      case 'info':
        await _showNoteInfo();
      case 'speak':
        await _readAloud();
      case 'study':
        await _study();
      case 'goal':
        await _pickWordGoal();
      case 'pick-task':
        await _pickRandomTask();
      case 'focus':
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() => focusMode = true);
      case 'protect':
        setState(() {
          protectedNote = !protectedNote;
          readOnly = protectedNote;
        });
        if (readOnly) FocusManager.instance.primaryFocus?.unfocus();
        _markMetaChanged();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 2),
            content: Text(
              protectedNote
                  ? 'Nota protegida: abre só para ler. Toque em "Editar" quando precisar mudar.'
                  : 'Proteção tirada.',
            ),
          ),
        );
      case 'reset-daily':
        setState(() => resetDaily = !resetDaily);
        if (resetDaily) {
          widget.note.editor = {
            ...widget.note.editor,
            'lastReset': dayKey(DateTime.now()),
          };
        }
        _markMetaChanged();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 2),
            content: Text(
              resetDaily
                  ? 'Todo dia, ao abrir o Noto, as tarefas desta lista voltam desmarcadas.'
                  : 'A lista não desmarca mais sozinha.',
            ),
          ),
        );
      case 'read-mode':
        setState(() => readOnly = !readOnly);
        if (readOnly) FocusManager.instance.primaryFocus?.unfocus();
      case 'pin-notification':
        _syncModel();
        if (widget.isNew && !widget.store.notes.contains(widget.note)) {
          if (!hasContent) return;
          widget.store.notes.add(widget.note);
        }
        final pinned = widget.store.pinnedNotificationNoteId == widget.note.id;
        if (pinned) {
          await widget.store.hidePinnedNotification();
        } else {
          await widget.store.showPinnedNotification(widget.note);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 2),
            content: Text(
              pinned
                  ? 'Nota tirada da barra de notificações'
                  : 'Nota fixada na barra de notificações',
            ),
          ),
        );
      case 'preview':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                MarkdownPreviewPage(title: title.text, markdown: fullMarkdown),
          ),
        );
      default:
        _tool(value);
    }
  }

  /// Linha de etiquetas logo abaixo do título: pasta, lembrete, prazo...
  /// [context] é o contexto de dentro do tema da nota, para os chips
  /// usarem as cores da skin dela (e não as do app).
  Widget _metaChips(BuildContext context, Color? fg) {
    final note = widget.note;
    final cs = Theme.of(context).colorScheme;
    final base = fg ?? cs.onSurface;
    final now = DateTime.now();
    final overdue =
        note.dueAt != null &&
        DateUtils.dateOnly(note.dueAt!).isBefore(DateUtils.dateOnly(now));
    Widget chip(
      IconData icon,
      String label,
      VoidCallback onTap, {
      Color? color,
      String? tooltip,
    }) {
      final tint = color ?? base.withValues(alpha: .78);
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Tooltip(
          message: tooltip ?? label,
          child: Material(
            color: (color ?? base).withValues(alpha: color == null ? .07 : .14),
            borderRadius: skinRadiusFor(_noteSkin, 20),
            child: InkWell(
              borderRadius: skinRadiusFor(_noteSkin, 20),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: tint),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: tint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final links = extractLinks(body.text);
    final tagsLabel = note.tags.isEmpty
        ? ''
        : note.tags.length == 1
        ? ' · #${note.tags.first}'
        : ' · ${note.tags.length} tags';
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (protectedNote)
            chip(
              readOnly ? Icons.edit_outlined : Icons.lock_outline_rounded,
              readOnly ? 'Editar' : 'Editando · proteger de novo',
              () => setState(() {
                readOnly = !readOnly;
                if (readOnly) FocusManager.instance.primaryFocus?.unfocus();
              }),
              color: cs.primary,
              tooltip: 'Nota protegida contra edição',
            ),
          chip(
            Icons.folder_outlined,
            '${widget.store.folderLabel(note.folder)}$tagsLabel',
            _showOrganize,
            tooltip: 'Pasta e tags',
          ),
          if (note.reminderAt != null)
            chip(
              note.reminderRepeat == 0
                  ? Icons.notifications_active_outlined
                  : Icons.repeat_rounded,
              note.reminderRepeat == 0
                  ? DateFormat("dd/MM 'às' HH:mm").format(note.reminderAt!)
                  : '${reminderRepeatLabels[note.reminderRepeat]} · ${DateFormat('HH:mm').format(note.reminderAt!)}',
              chooseReminder,
              color: cs.primary,
              tooltip: 'Lembrete',
            ),
          if (note.dueAt != null)
            chip(
              Icons.event_outlined,
              dueCountdown(note.dueAt!, now),
              _showTaskDetails,
              color: overdue ? cs.error : null,
              tooltip: 'Prazo',
            ),
          if (note.priority > 0)
            chip(
              priorityIcon(note.priority),
              priorityLabel(note.priority),
              _showTaskDetails,
              color: note.priority == 3 ? cs.error : null,
            ),
          if (links.isNotEmpty)
            chip(
              Icons.link_rounded,
              links.length == 1 ? '1 link' : '${links.length} links',
              () => _showLinks(links),
              tooltip: 'Links da nota',
            ),
          if (resetDaily && widget.note.checklist)
            chip(
              Icons.event_repeat_outlined,
              'Desmarca todo dia',
              () => _runNoteAction('reset-daily'),
              tooltip: 'Toque para parar',
            ),
          if (tables.isNotEmpty || codeBlocks.isNotEmpty)
            if (widget.note.checklist)
              chip(
                Icons.attachment_rounded,
                'Tabelas e código (${tables.length + codeBlocks.length})',
                _showAttachments,
              ),
        ],
      ),
    );
  }

  /// Barra única de edição, presa em cima do teclado. [context] é o
  /// contexto de dentro do tema da nota, para a barra usar as cores e os
  /// cantos da skin dela (e não os do app).
  /// Fundo reagindo à escrita: digitar acelera a cena da skin,
  /// parar acalma até a respiração. Palavra ligada à cena
  /// ("tempestade" na Chuva) joga a intensidade no auge.
  void _watchTyping() {
    final length = body.text.length;
    final delta = length - _lastBodyLength;
    _lastBodyLength = length;
    if (restoringEditor || !widget.store.livingBackground || delta == 0) {
      return;
    }
    var level = _bgIntensity.value + .05 + delta.abs().clamp(0, 12) * .012;
    // Só o trecho perto do cursor: barato e é onde a pessoa está
    // escrevendo agora.
    final cursor = body.selection.isValid
        ? body.selection.extentOffset.clamp(0, length).toInt()
        : length;
    final start = (cursor - 48).clamp(0, cursor).toInt();
    if (sceneKeywordHit(
      _noteSkin.background.scene,
      body.text.substring(start, cursor),
    )) {
      level = 1;
    }
    _bgIntensity.value = level.clamp(0.0, 1.0).toDouble();
    _bgDecay?.cancel();
    _bgDecay = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      final next = _bgIntensity.value + (.25 - _bgIntensity.value) * .09;
      if ((next - .25).abs() < .01) {
        _bgIntensity.value = .25;
        timer.cancel();
      } else {
        _bgIntensity.value = next;
      }
    });
  }

  /// Letra do corpo da nota. O campo e a medida das etiquetinhas usam a
  /// mesma: antes a medida ignorava o espaço entre letras do tema, e em
  /// texto comprido a etiqueta podia cair na linha errada.
  TextStyle _bodyStyle(BuildContext context, String? family) {
    final style = TextStyle(
      fontFamily: family,
      fontSize: widget.store.fontSize,
      height: widget.store.editorLineHeight,
      letterSpacing: .5,
      fontWeight:
          MediaQuery.boldTextOf(context) ? FontWeight.bold : FontWeight.w400,
    );
    return widget.store.roomyText
        ? notoRoomy(style.copyWith(
            height: math.max(1.8, widget.store.editorLineHeight),
          ))
        : style;
  }

  /// Etiquetinhas do texto vivo do lado de cada linha da nota comum,
  /// igual à lista de tarefas. São desenhadas por cima do texto, na
  /// altura da linha de cada uma, sem entrar no texto salvo.
  Widget _vivoOverlay(BuildContext context, String? family) {
    final chips = vivoLineChips(body.text, DateTime.now());
    if (chips.isEmpty) return const SizedBox.shrink();
    final lines = body.text.split('\n');
    final style = _bodyStyle(context, family);
    final scaler = MediaQuery.textScalerOf(context);
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final positioned = <Widget>[];
          var y = 0.0;
          var lineStart = 0;
          for (var i = 0; i < lines.length; i++) {
            // Mede a linha do mesmo jeito que o editor desenha,
            // contando a quebra de linha quando ela é comprida.
            final painter = TextPainter(
              text: TextSpan(
                text: lines[i].isEmpty ? ' ' : lines[i],
                style: style,
              ),
              textDirection: Directionality.of(context),
              textScaler: scaler,
            )..layout(maxWidth: constraints.maxWidth);
            final chip = chips[i];
            if (chip != null) {
              // Etiquetinha colada no fim do texto, tipo sugestão de
              // autocompletar — não lá no canto longe da escrita.
              final last = painter.computeLineMetrics().last;
              final estimated = chip.text.length * 7.5 + 28;
              var left = last.width + 8;
              if (left + estimated > constraints.maxWidth) {
                left = constraints.maxWidth - estimated;
                if (left < 0) left = 0;
              }
              final start = lineStart;
              final line = lines[i];
              positioned.add(
                Positioned(
                  top: y + painter.height - last.height,
                  left: left,
                  // Data é só aviso. Conta só entra no texto se a
                  // pessoa tocar na etiquetinha — nada é aplicado
                  // sem ela mandar (e o desfazer volta atrás).
                  child: chip.date
                      ? IgnorePointer(
                          child: VivoPill(chip.text, date: true),
                        )
                      : GestureDetector(
                          onTap: () => _applyCalcChip(start, line, chip.text),
                          child: VivoPill(chip.text, date: false),
                        ),
                ),
              );
            }
            y += painter.height;
            lineStart += lines[i].length + 1;
          }
          return Stack(children: positioned);
        },
      ),
    );
  }

  /// Toque na etiquetinha da conta: escreve o resultado no fim da
  /// linha ("1+1=" vira "1+1= 2"). Só acontece com o toque.
  void _applyCalcChip(int lineStart, String line, String chipText) {
    final result = chipText.substring(2); // tira o "= " da frente
    final insertAt = lineStart + line.length;
    final insertion = line.trimRight().endsWith('=')
        ? ' $result'
        : ' = $result';
    body.value = TextEditingValue(
      text: body.text.replaceRange(insertAt, insertAt, insertion),
      selection: TextSelection.collapsed(
        offset: insertAt + insertion.length,
      ),
    );
  }

  /// Total da lista embaixo do editor comum (conta e data agora
  /// ficam do lado da linha; o total não tem linha própria).
  Widget _vivoStrip(BuildContext context) {
    final total = listTotal(body.text.split('\n'));
    if (total == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      child: Row(
        children: [
          VivoPill('Total da lista · R\$ ${formatVivoMoney(total)}'),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Com papel de parede a barra era branca sobre fundo escuro e os
    // botões desligados (desfazer/refazer) ficavam cinza-claro quase
    // invisíveis. Agora a barra é o mesmo vidro da barra do topo: escuro
    // com papel de parede ou tema escuro, claro com tema claro, e os
    // desligados ficam num branco (ou preto) mais fraco, mas visível.
    final hasWallpaper = noteWallpaper(widget.note) != null;
    final darkBars =
        hasWallpaper || Theme.of(context).brightness == Brightness.dark;
    final glassColor = darkBars
        ? const Color(0xFF0C0814).withValues(alpha: .78)
        : Colors.white.withValues(alpha: .88);
    final checklist = widget.note.checklist;
    // Cada botão divide o espaço da barra com os outros (nada de largura
    // fixa): assim a barra cabe inteira em qualquer celular, estreito ou
    // largo, sem cobrir o microfone nem cortar o T na borda.
    Widget button(String tip, IconData icon, VoidCallback? onTap) => Expanded(
      child: IconButton(
        tooltip: tip,
        onPressed: onTap,
        icon: Icon(icon, size: 20),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: skinRadiusFor(_noteSkin, 18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Material(
                  color: glassColor,
                  child: IconButtonTheme(
                    data: IconButtonThemeData(
                      style: IconButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        minimumSize: const Size(28, 46),
                        padding: EdgeInsets.zero,
                        // Sem isso o botão insiste num alvo de toque de 48px
                        // e a barra estoura em celular estreito.
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: darkBars ? Colors.white : null,
                        disabledForegroundColor: darkBars
                            ? Colors.white54
                            : null,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Row(
                        children: [
                          button(
                            'Desfazer',
                            Icons.undo_rounded,
                            undoStack.isEmpty
                                ? null
                                : () => _historyEdit(false),
                          ),
                          button(
                            'Refazer',
                            Icons.redo_rounded,
                            redoStack.isEmpty ? null : () => _historyEdit(true),
                          ),
                          if (!checklist) ...[
                            button(
                              'Negrito',
                              Icons.format_bold_rounded,
                              readOnly ? null : () => _tool('bold'),
                            ),
                            button(
                              'Itálico',
                              Icons.format_italic_rounded,
                              readOnly ? null : () => _tool('italic'),
                            ),
                          ],
                          button(
                            checklist
                                ? 'Virar texto comum'
                                : 'Virar lista de tarefas',
                            checklist
                                ? Icons.notes_rounded
                                : Icons.checklist_rounded,
                            readOnly
                                ? null
                                : () => _setChecklistMode(!checklist),
                          ),
                          button(
                            'Ditar por voz',
                            Icons.mic_none_rounded,
                            readOnly ? null : _dictate,
                          ),
                          button(
                            'Adicionar',
                            Icons.add_box_outlined,
                            readOnly ? null : _showInsertMenu,
                          ),
                          if (!checklist)
                            button(
                              'Formatar texto',
                              Icons.text_format_rounded,
                              readOnly ? null : _showFormatText,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Estilo fica num botão próprio, fora da barra de edição.
          Tooltip(
            message: 'Estilo da nota',
            child: Material(
              color: cs.primaryContainer,
              borderRadius: skinRadiusFor(_noteSkin, 16),
              elevation: 1,
              shadowColor: Colors.black26,
              child: InkWell(
                borderRadius: skinRadiusFor(_noteSkin, 16),
                onTap: openStyleSheet,
                child: SizedBox(
                  width: 48,
                  height: 46,
                  child: Icon(
                    Icons.palette_outlined,
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool saved = false;
  bool focusMode = false;

  // Sumário aberto na lateral (botão de sumário na barra do topo).
  bool summaryOpen = false;

  // Tarefas vazias ("- [ ] " sozinho) não contam como conteúdo.
  bool get hasContent =>
      title.text.trim().isNotEmpty ||
      body.text
          .replaceAll(
            RegExp(r'^\s*(?:[-*]\s*)?\[[ xX]\]\s*$', multiLine: true),
            '',
          )
          .trim()
          .isNotEmpty ||
      tables.isNotEmpty ||
      codeBlocks.isNotEmpty ||
      audios.isNotEmpty ||
      _drawingPath != null;

  String get _countableText => body.text
      .replaceAll(RegExp(r'^\s*(?:[-*]\s*)?\[[ xX]\]', multiLine: true), '')
      .replaceAll(notoPhotoMarker, '')
      .trim();
  int get words => _countableText.isEmpty
      ? 0
      : _countableText.split(RegExp(r'\s+')).length;
  int get characters =>
      body.text.replaceAll(notoPhotoMarker, '').characters.length;
  int get readingMinutes => words == 0 ? 0 : ((words + 199) ~/ 200);

  Color? get editorTextColor {
    final wallpaper = noteWallpaper(widget.note);
    if (widget.note.textColor == 0) {
      return wallpaper == null ? null : Colors.white;
    }
    return NotoAppearance.textColors[NotoAppearance.safeTextColorIndex(
      widget.note.textColor,
    )];
  }

  /// Skin que desenha este editor: a da nota, quando ela tem uma; senão,
  /// a do app. A fonte da skin não passa por cima da fonte da nota: título
  /// e corpo usam sempre note.titleFont/note.bodyFont/note.font.
  NotoSkin get _noteSkin =>
      NotoSkin.skinForNote(widget.note.skin, widget.store.skin);

  void _syncModel() {
    widget.note.title = title.text.trim();
    widget.note.body = body.text;
    widget.note.editor = copyEditor(_editorData());
    widget.note.updatedAt = DateTime.now();
  }

  Future<bool> _saveDraft() async {
    final shouldPersist = !widget.isNew || hasContent;
    if (!shouldPersist) return false;
    _syncModel();
    if (widget.isNew && !widget.store.notes.contains(widget.note)) {
      widget.store.notes.add(widget.note);
    }
    await widget.store.save();
    return true;
  }

  Future<void> saveAndClose() async {
    if (saved) return;
    autosaveTimer?.cancel();
    // Nota que ficou vazia vai para a lixeira ao sair (como no Keep).
    if (!widget.isNew &&
        !hasContent &&
        widget.note.deletedAt == null &&
        widget.store.notes.contains(widget.note)) {
      saved = true;
      _syncModel();
      widget.store.cancelReminder(widget.note);
      widget.note.deletedAt = DateTime.now();
      await widget.store.save();
      await editorPrefs?.remove('editor.draft.${widget.note.id}');
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      _offerUndo(messenger, 'Nota vazia descartada', () {
        widget.note.deletedAt = null;
      });
      return;
    }
    saved = true;
    try {
      final persisted = await _saveDraft();
      await editorPrefs?.remove('editor.draft.${widget.note.id}');
      if (mounted) Navigator.pop(context, persisted);
    } catch (_) {
      saved = false;
      if (mounted) setState(() => saveLabel = 'Não salvou · toque para tentar de novo');
    }
  }

  Future<void> shareNote() async {
    final content =
        '${title.text.trim().isEmpty ? 'Sem título' : title.text.trim()}\n\n$fullText\n\n— Noto';
    await Share.share(content);
  }

  /// Atalhos comuns para marcar lembrete rápido.
  List<(String, DateTime)> _quickReminderTimes() {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final tomorrow = today.add(const Duration(days: 1));
    final inHour = now.add(const Duration(hours: 1));
    var monday = today.add(const Duration(days: 1));
    while (monday.weekday != DateTime.monday) {
      monday = monday.add(const Duration(days: 1));
    }
    return [
      ('Em 1 hora', DateTime(inHour.year, inHour.month, inHour.day, inHour.hour, inHour.minute)),
      if (now.hour < 19) ('Hoje às 20h', today.add(const Duration(hours: 20))),
      ('Amanhã às 9h', tomorrow.add(const Duration(hours: 9))),
      ('Segunda às 9h', monday.add(const Duration(hours: 9))),
    ];
  }

  Future<void> chooseReminder() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final current = widget.note.reminderAt;
    var date = current != null && !current.isBefore(today)
        ? DateUtils.dateOnly(current)
        : today;
    var time = TimeOfDay.fromDateTime(
      current ?? now.add(const Duration(hours: 1)),
    );
    var repeat = widget.note.reminderRepeat;
    final typed = TextEditingController();
    String? understood;
    bool past() => !DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ).isAfter(DateTime.now());

    final action = await _noteSheet<String>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => SingleChildScrollView(
          child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NotoSheetTitle('Lembrete'),
              TextField(
                controller: typed,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.edit_calendar_outlined),
                  hintText: 'Escreva: amanhã às 9, sexta 18h, em 2 horas',
                  helperText: understood,
                  helperStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onChanged: (value) => setModalState(() {
                  final parsed = parseReminderText(value, DateTime.now());
                  if (parsed == null) {
                    understood = value.trim().isEmpty
                        ? null
                        : 'Ainda não entendi. Tente "amanhã às 9".';
                    return;
                  }
                  date = DateUtils.dateOnly(parsed);
                  time = TimeOfDay.fromDateTime(parsed);
                  understood =
                      'Entendi: ${DateFormat("EEEE, dd/MM 'às' HH:mm", 'pt_BR').format(parsed)}';
                }),
                onSubmitted: (_) {
                  if (understood?.startsWith('Entendi') ?? false) {
                    Navigator.pop(sheetContext, 'save');
                  }
                },
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final quick in _quickReminderTimes())
                    ActionChip(
                      label: Text(quick.$1),
                      onPressed: () => setModalState(() {
                        date = DateUtils.dateOnly(quick.$2);
                        time = TimeOfDay.fromDateTime(quick.$2);
                      }),
                    ),
                ],
              ),
              NotoListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Dia'),
                subtitle: Text(DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(date)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: today,
                    lastDate: today.add(const Duration(days: 3650)),
                  );
                  if (picked != null) setModalState(() => date = picked);
                },
              ),
              NotoListTile(
                leading: const Icon(Icons.schedule_rounded),
                title: const Text('Hora'),
                subtitle: Text(time.format(context)),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (picked != null) setModalState(() => time = picked);
                },
              ),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: repeat,
                decoration: const InputDecoration(labelText: 'Repetir'),
                items: [
                  for (var i = 0; i < reminderRepeatLabels.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(reminderRepeatLabels[i]),
                    ),
                ],
                onChanged: (value) => setModalState(() => repeat = value ?? 0),
              ),
              if (repeat == 0 && past()) ...[
                const SizedBox(height: 12),
                Text(
                  'Esse horário já passou. Escolha outro dia ou hora.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  if (current != null)
                    TextButton.icon(
                      onPressed: () => Navigator.pop(sheetContext, 'remove'),
                      icon: const Icon(Icons.notifications_off_outlined),
                      label: const Text('Tirar lembrete'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: repeat == 0 && past()
                        ? null
                        : () => Navigator.pop(sheetContext, 'save'),
                    child: const Text('Salvar'),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), typed.dispose);
    if (action == null || !mounted) return;
    if (action == 'remove') {
      setState(() => widget.store.cancelReminder(widget.note));
      await widget.store.save();
      return;
    }

    var selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!selected.isAfter(DateTime.now())) {
      if (repeat == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(duration: Duration(seconds: 2),
            content: Text('Esse horário já passou. Escolha outro.'),
          ),
        );
        return;
      }
    }
    // Repetido: começa na próxima vez que vale, sem trocar o dia da semana.
    selected = firstReminder(selected, repeat, DateTime.now());

    _syncModel();
    await widget.store.scheduleReminder(widget.note, selected, repeat);
    if (!mounted) return;
    setState(() {});
    final when = DateFormat("dd/MM 'às' HH:mm").format(selected);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 2),
        content: Text(
          repeat == 0
              ? 'Lembrete marcado para $when'
              : 'Lembrete ${reminderRepeatLabels[repeat].toLowerCase()}, a partir de $when',
        ),
      ),
    );
  }

  void openStyleSheet() {
    _noteSheet<void>(
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => NoteAppearanceSheet(
        store: widget.store,
        note: widget.note,
        onChanged: _editorChanged,
      ),
    );
  }

  Future<void> _toggleVault() async {
    if (widget.note.locked) {
      widget.note.locked = false;
      _syncModel();
      await widget.store.save();
      await widget.store.refreshReminder(widget.note);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2), content: Text('Nota tirada do cofre.')),
      );
      return;
    }
    final ready = await ensureVault(context, widget.store);
    if (!ready || !mounted) return;
    widget.note.locked = true;
    final messenger = ScaffoldMessenger.of(context);
    await saveAndClose();
    await widget.store.refreshReminder(widget.note);
    messenger.showSnackBar(
      const SnackBar(duration: Duration(seconds: 2),
        content: Text(
          'Nota guardada no cofre. Para abrir, segure a saudação no topo da tela inicial por 2 segundos.',
        ),
      ),
    );
  }

  Future<void> _archiveAndClose() async {
    autosaveTimer?.cancel();
    await editorPrefs?.remove('editor.draft.${widget.note.id}');
    _syncModel();
    if (widget.isNew &&
        !widget.store.notes.contains(widget.note) &&
        hasContent) {
      widget.store.notes.add(widget.note);
    }
    widget.note.archived = true;
    await widget.store.save();
    saved = true;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);
    _offerUndo(messenger, 'Nota arquivada', () {
      widget.note.archived = false;
    });
  }

  /// Depois de fechar a nota, a tela anterior mostra "Desfazer".
  void _offerUndo(
    ScaffoldMessengerState messenger,
    String message,
    VoidCallback restore,
  ) {
    final store = widget.store;
    final note = widget.note;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 6), persist: false,
          content: Text(message),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () async {
              restore();
              await store.save();
              await store.refreshReminder(note);
            },
          ),
        ),
      );
  }

  Future<void> _deleteAndClose() async {
    autosaveTimer?.cancel();
    await editorPrefs?.remove('editor.draft.${widget.note.id}');
    _syncModel();
    if (widget.isNew &&
        !widget.store.notes.contains(widget.note) &&
        hasContent) {
      widget.store.notes.add(widget.note);
    }
    widget.store.cancelReminder(widget.note);
    widget.note.deletedAt = DateTime.now();
    await widget.store.save();
    saved = true;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);
    _offerUndo(messenger, 'Nota na lixeira', () {
      widget.note.deletedAt = null;
    });
  }

  /// Menu do texto selecionado, com "Virar nota" no fim.
  Widget _selectionMenu(BuildContext context, EditableTextState state) {
    final some = !readOnly && !body.selection.isCollapsed;
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: state.contextMenuAnchors,
      buttonItems: [
        ...state.contextMenuButtonItems,
        if (some)
          ContextMenuButtonItem(
            label: 'Virar nota',
            onPressed: () {
              state.hideToolbar();
              _splitNote();
            },
          ),
      ],
    );
  }

  /// Outra nota (a que veio de uma cópia, por exemplo) ainda usa a foto.
  bool _usedElsewhere(String path) => widget.store.fileInUse(path, except: widget.note);

  Future<void> _duplicate() async {
    final persisted = await _saveDraft();
    if (!persisted || !mounted) return;
    final copy = widget.store.duplicate(widget.note);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 6), persist: false,
        content: const Text('Cópia criada'),
        action: SnackBarAction(
          label: 'Abrir',
          onPressed: () {
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    EditorPage(store: widget.store, note: copy, isNew: false),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showTaskDetails() async {
    var priority = widget.note.priority;
    var due = widget.note.dueAt;
    var remindBefore = false;
    final apply = await _noteSheet<bool>(
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const NotoSheetTitle('Prioridade e prazo'),
              DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Prioridade'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Sem prioridade')),
                  DropdownMenuItem(value: 1, child: Text('Baixa')),
                  DropdownMenuItem(value: 2, child: Text('Média')),
                  DropdownMenuItem(value: 3, child: Text('Alta')),
                ],
                onChanged: (value) =>
                    setModalState(() => priority = value ?? 0),
              ),
              const SizedBox(height: 12),
              NotoListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Prazo'),
                subtitle: Text(
                  due == null
                      ? 'Sem prazo'
                      : DateFormat('dd/MM/yyyy').format(due!),
                ),
                trailing: due == null
                    ? const Icon(Icons.chevron_right_rounded)
                    : IconButton(
                        tooltip: 'Remover prazo',
                        onPressed: () => setModalState(() => due = null),
                        icon: const Icon(Icons.close_rounded),
                      ),
                onTap: () async {
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: due ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (selected != null) setModalState(() => due = selected);
                },
              ),
              if (due != null &&
                  due!
                      .subtract(const Duration(days: 1))
                      .add(const Duration(hours: 9))
                      .isAfter(DateTime.now()))
                NotoSwitchTile(
                  title: const Text('Lembrar um dia antes, às 9h'),
                  subtitle: widget.note.reminderAt != null
                      ? const Text('Troca o lembrete que a nota já tem')
                      : null,
                  value: remindBefore,
                  onChanged: (value) => setModalState(() => remindBefore = value),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (apply == true) {
      setState(() {
        widget.note.priority = priority;
        widget.note.dueAt = due;
      });
      await widget.store.save();
      if (remindBefore && due != null) {
        final at = DateUtils.dateOnly(due!)
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 9));
        if (at.isAfter(DateTime.now())) {
          _syncModel();
          if (widget.isNew && !widget.store.notes.contains(widget.note)) {
            widget.store.notes.add(widget.note);
          }
          await widget.store.scheduleReminder(widget.note, at, 0);
          if (mounted) {
            setState(() {});
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(duration: const Duration(seconds: 2),
                content: Text(
                  'Lembrete marcado para ${DateFormat("dd/MM 'às' HH:mm").format(at)}',
                ),
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _showAttachments() async {
    await _noteSheet<void>(
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .75,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.viewInsetsOf(ctx).bottom + 16,
            ),
            children: [
              const NotoSheetTitle('Tabelas e código'),
              for (final code in codeBlocks)
                NotoCodeBlock(
                  key: ValueKey(code['id']),
                  data: code,
                  onChanged: _editorChanged,
                  onDelete: () {
                    update(() => codeBlocks.remove(code));
                    _editorChanged();
                  },
                ),
              for (final table in tables)
                VisualNoteTable(
                  key: ValueKey(table.id),
                  table: table,
                  onChanged: _editorChanged,
                  onDelete: () {
                    update(() => tables.remove(table));
                    _editorChanged();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _insertCodeBlock() {
    codeBlocks.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'text': '',
      'language': 'texto',
      'wrap': false,
    });
    _editorChanged();
  }

  void _format(String kind) {
    if (kind == 'code') {
      _insertCodeBlock();
      return;
    }
    if (kind == 'checklist') {
      _setChecklistMode(true);
      return;
    }
    if (kind == 'plain') {
      _setChecklistMode(false);
      return;
    }
    if (kind == 'bold' || kind == 'italic') {
      final at = body.selection.isValid
          ? body.selection.start
          : body.text.length;
      dynamic active = body.typingStyle[kind];
      for (final mark in body.marks) {
        if (mark['key'] == kind &&
            (mark['start'] as int) <= at &&
            (mark['end'] as int) > at) {
          active = mark['value'];
        }
      }
      body.apply(kind, active != true);
      bodyFocus.requestFocus();
      return;
    }
    body.value = switch (kind) {
      'bold' => formatSelection(body.value, prefix: '**', suffix: '**'),
      'italic' => formatSelection(body.value, prefix: '*', suffix: '*'),
      'heading' => formatSelection(body.value, prefix: '## ', eachLine: true),
      'list' => formatSelection(body.value, prefix: '- ', eachLine: true),
      'checklist' => formatSelection(
        body.value,
        prefix: '- [ ] ',
        eachLine: true,
      ),
      'quote' => formatSelection(body.value, prefix: '> ', eachLine: true),
      'code' => formatSelection(
        body.value,
        prefix: '```\n',
        suffix: '\n```',
        placeholder: '// código',
        block: true,
      ),
      'divider' => formatSelection(
        body.value.copyWith(
          selection: TextSelection.collapsed(
            offset: body.selection.isValid
                ? body.selection.end
                : body.text.length,
          ),
        ),
        placeholder: '---',
        block: true,
      ),
      _ => body.value,
    };
    bodyFocus.requestFocus();
    setState(() {});
  }

  Future<void> _insertTable() async {
    var rows = 3;
    var columns = 3;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Inserir tabela'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Escolha o tamanho. Depois, toque nas células para preencher a tabela.',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                isExpanded: true,
                  initialValue: columns,
                  decoration: const InputDecoration(labelText: 'Colunas'),
                  items: List.generate(
                    6,
                    (i) =>
                        DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                  ),
                  onChanged: (value) => update(() => columns = value ?? 3),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                isExpanded: true,
                  initialValue: rows,
                  decoration: const InputDecoration(
                    labelText: 'Linhas (além do cabeçalho)',
                  ),
                  items: List.generate(
                    20,
                    (i) =>
                        DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                  ),
                  onChanged: (value) => update(() => rows = value ?? 3),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Inserir'),
            ),
          ],
        ),
      ),
    );
    if (accepted != true || !mounted) return;
    tables.add(NotoTable.create(rows, columns));
    _editorChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && editorScroll.hasClients) {
        editorScroll.animateTo(
          editorScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _showExport() async {
    final choice = await _noteSheet<String>(
      useSafeArea: true,
      builder: (sheetContext) => NotoSheetBody(
 title: 'Exportar arquivo',
 children: [
            NotoListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Exportar TXT'),
              onTap: () => Navigator.pop(sheetContext, 'txt'),
            ),
            NotoListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Exportar PDF'),
              subtitle: const Text('Bom para enviar ou imprimir'),
              onTap: () => Navigator.pop(sheetContext, 'pdf'),
            ),
            NotoListTile(
              leading: const Icon(Icons.code_rounded),
              title: const Text('Exportar Markdown'),
              onTap: () => Navigator.pop(sheetContext, 'md'),
            ),
          ],
),
    );
    if (choice == null) return;
    await _saveDraft();
    if (choice == 'pdf') {
      await exportNotePdf(widget.note);
      return;
    }
    await exportNoteFile(widget.note, markdown: choice == 'md');
  }

  Future<void> _saveAsTemplate() async {
    final persisted = await _saveDraft();
    if (!persisted || !mounted) return;
    final controller = TextEditingController(
      text: title.text.trim().isEmpty ? 'Meu modelo' : title.text.trim(),
    );
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Salvar como modelo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome do modelo'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    await widget.store.addTemplateFromNote(widget.note, name);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(duration: Duration(seconds: 2), content: Text('Modelo salvo')));
    }
  }

  /// Abre a tela de desenho. O desenho salvo vira uma imagem da nota;
  /// '' devolvido pela tela apaga o desenho que a nota já tinha.
  Future<void> _openDrawing() async {
    _syncModel();
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => DrawingPage(
          noteId: widget.note.id,
          existingPath: _drawingPath,
          accent: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
    if (result == null || !mounted) return;
    final old = _drawingPath;
    _drawingPath = result.isEmpty ? null : result;
    if (old != null && old != result && !_usedElsewhere(old)) {
      try {
        await File(old).delete();
      } catch (_) {}
      FileCache.forget(old);
    }
    _syncModel();
    await widget.store.save();
    setState(() {});
  }

  /// Pega uma foto da galeria e põe no ponto do cursor, entre os
  /// parágrafos, como um cartão no meio do texto.
  Future<void> _addPhoto() async {
    final path = await pickPersistentImage('notafoto');
    if (path == null || !mounted) return;
    final text = body.text;
    final selection = body.selection;
    final at = selection.isValid
        ? selection.extentOffset.clamp(0, text.length)
        : text.length;
    final before = text.substring(0, at);
    final after = text.substring(at);
    final prefix = before.isEmpty || before.endsWith('\n') ? '' : '\n';
    final suffix = after.isEmpty || after.startsWith('\n') ? '' : '\n';
    final insertion = '$prefix$notoPhotoMarker$suffix';
    setState(() => photos.add(path));
    body.value = TextEditingValue(
      text: before + insertion + after,
      selection: TextSelection.collapsed(
        offset: at + insertion.length + (after.startsWith('\n') ? 1 : 0),
      ),
    );
    _editorChanged();
    await widget.store.save();
  }

  /// Apaga a foto pelo X do cartão: tira o marcador do texto e a foto
  /// da lista (e o arquivo do aparelho).
  Future<void> _removePhoto(String path) async {
    final index = photos.indexOf(path);
    if (index < 0) return;
    final text = body.text;
    final all = notoPhotoMarker.allMatches(text).toList();
    if (index >= all.length) {
      photos.removeAt(index);
      _schedulePhotoDelete(path);
      _editorChanged();
      await widget.store.save();
      return;
    }
    final match = all[index];
    var start = match.start;
    var end = match.end;
    // Marcador sozinho na linha: tira também a quebra de linha que sobrou.
    if (start > 0 &&
        text[start - 1] == '\n' &&
        (end == text.length || text[end] == '\n')) {
      start--;
    } else if (end < text.length && text[end] == '\n') {
      end++;
    }
    final next = text.replaceRange(start, end, '');
    body.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(
        offset: start.clamp(0, next.length),
      ),
    );
    // As linhas da lista de tarefas são montadas do texto: monta de novo.
    if (widget.note.checklist) setState(() => tableEpoch++);
    _editorChanged();
    await widget.store.save();
  }

  /// Tira a foto do aparelho só quando nenhuma versão do texto
  /// (atual, desfazer ou refazer) precisa mais dela.
  void _schedulePhotoDelete(String path) {
    FileCache.forget(path);
    _pendingPhotoDeletes.add(path);
    _prunePendingPhotoDeletes();
  }

  void _prunePendingPhotoDeletes() {
    if (_pendingPhotoDeletes.isEmpty) return;
    final snapshots = <String>[lastSnapshot, ...undoStack, ...redoStack];
    final kept = <String>{};
    for (final path in _pendingPhotoDeletes) {
      if (photos.contains(path)) {
        kept.add(path);
        continue;
      }
      final needle = jsonEncode(path);
      if (snapshots.any((s) => s.contains(needle))) {
        kept.add(path);
        continue;
      }
      if (_usedElsewhere(path)) continue;
      File(path).delete().then((_) {}, onError: (Object _) {});
    }
    _pendingPhotoDeletes
      ..clear()
      ..addAll(kept);
  }

  /// Mantém a lista de fotos igual aos marcadores do texto: apagar o
  /// marcador com o teclado tira a foto da nota, e ela só sai do
  /// aparelho quando não dá mais para desfazer.
  void _syncPhotosWithText() {
    final text = body.text;
    final count = notoPhotoMarker.allMatches(text).length;
    if (count >= photos.length) {
      _lastBodyText = text;
      return;
    }
    final old = _lastBodyText;
    var first = -1;
    var removed = 0;
    // Apagar pelo teclado ou pelo X tira um trecho no cursor. Com fotos
    // vizinhas (marcadores iguais), o cursor diz qual delas saiu.
    final selection = body.selection;
    final lost = old.length - text.length;
    if (lost > 0 && selection.isValid && selection.isCollapsed) {
      final at = selection.extentOffset;
      if (at >= 0 &&
          at + lost <= old.length &&
          old.substring(0, at) + old.substring(at + lost) == text) {
        first = notoPhotoMarker.allMatches(old.substring(0, at)).length;
        removed = notoPhotoMarker
            .allMatches(old.substring(at, at + lost))
            .length;
      }
    }
    if (removed == 0) {
      var a = 0;
      while (a < old.length && a < text.length && old[a] == text[a]) {
        a++;
      }
      var oldEnd = old.length;
      var newEnd = text.length;
      while (oldEnd > a && newEnd > a && old[oldEnd - 1] == text[newEnd - 1]) {
        oldEnd--;
        newEnd--;
      }
      first = notoPhotoMarker.allMatches(old.substring(0, a)).length;
      removed = notoPhotoMarker
          .allMatches(old.substring(a, oldEnd))
          .length;
    }
    if (removed > 0 && first >= 0 && first < photos.length) {
      final last = (first + removed).clamp(0, photos.length);
      final gone = photos.sublist(first, last);
      photos.removeRange(first, last);
      for (final path in gone) {
        _schedulePhotoDelete(path);
      }
    }
    _lastBodyText = text;
  }

  /// Tela cheia com a foto, com pinça para dar zoom.
  void _viewPhoto(String path) {
    if (!FileCache.exists(path)) return;
    final size = MediaQuery.sizeOf(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: SizedBox(
          width: size.width - 24,
          height: size.height * .7,
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  maxScale: 5,
                  child: Image.file(File(path), fit: BoxFit.contain),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Cartão da foto desenhado no meio do texto, no lugar do marcador.
  Widget _photoInline(BuildContext context, String path) => _InlinePhoto(
        path: path,
        radius: skinRadiusFor(_noteSkin, 12),
        onTap: () => _viewPhoto(path),
        onRemove: () => _removePhoto(path),
      );

  /// Tabelas e códigos, depois do texto (na nota comum e na de tarefas).
  List<Widget> _blocks(String? bodyFamily) => [
                                      for (final code in codeBlocks)
                                        NotoCodeBlock(
                                          key: ValueKey(
                                            '${code['id']}-$tableEpoch',
                                          ),
                                          data: code,
                                          onChanged: _editorChanged,
                                          onDelete: () {
                                            codeBlocks.remove(code);
                                            _editorChanged();
                                          },
                                        ),
                                      for (final table in tables)
                                        VisualNoteTable(
                                          key: ValueKey(
                                            '${table.id}-$tableEpoch',
                                          ),
                                          table: table,
                                          fontFamily: bodyFamily,
                                          fontSize: widget.store.fontSize,
                                          onChanged: _editorChanged,
                                          onDelete: () {
                                            tables.remove(table);
                                            _editorChanged();
                                          },
                                        ),
  ];

  /// Os áudios da nota; com muitos, a faixa rola sozinha.
  Widget _audioStrip() => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(92, MediaQuery.sizeOf(context).height * .26),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final (i, audio) in audios.indexed)
                AudioCard(
                  key: ValueKey(audio.path),
                  audio: audio,
                  index: i,
                  readOnly: readOnly,
                  onChanged: _saveAudios,
                  onDelete: () {
                    setState(() => audios.remove(audio));
                    // O arquivo sai na próxima abertura do app, se nenhuma
                    // outra nota ou versão antiga usar.
                    _saveAudios();
                  },
                ),
            ],
          ),
        ),
      );

  Future<void> _saveAudios() async {
    await _saveDraft();
    if (mounted) setState(() {});
  }

  Future<void> _recordAudio() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final audio = await recordAudio(context);
    if (audio == null || !mounted) return;
    FileCache.forget(audio.path);
    setState(() => audios.add(audio));
    await _saveAudios();
  }

  /// Leva o trecho selecionado (ou do cursor até o fim) para uma nota nova
  /// e deixa uma ligação no lugar.
  Future<void> _splitNote() async {
    final text = body.text, selection = body.selection;
    void say(String message) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 3), content: Text(message)),
        );
    if (!selection.isValid || text.trim().isEmpty) {
      say('Selecione o trecho que vai virar outra nota.');
      return;
    }
    final start = selection.start;
    final end = selection.isCollapsed ? text.length : selection.end;
    if (text.substring(0, start).trim().isEmpty && text.substring(end).trim().isEmpty) {
      say('Selecione só uma parte: a nota inteira já é uma nota.');
      return;
    }
    final slice = sliceNote(text, body.marks, photos, start, end);
    if (slice == null) {
      say('Selecione o trecho que vai virar outra nota.');
      return;
    }
    final note = widget.note, store = widget.store;
    final fresh = Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: freeTitle(slice.title, store.notes),
      body: slice.body,
      updatedAt: DateTime.now(),
      folder: note.folder,
      tags: List.of(note.tags),
      locked: note.locked,
      color: note.color,
      wallpaper: note.wallpaper,
      customWallpaper: note.customWallpaper,
      wallpaperDarkness: note.wallpaperDarkness,
      wallpaperBlur: note.wallpaperBlur,
      textColor: note.textColor,
      font: note.font,
      titleFont: note.titleFont,
      bodyFont: note.bodyFont,
      skin: note.skin,
      editor: {
        'styles': slice.marks,
        if (slice.photos.isNotEmpty) 'photos': slice.photos,
        'align': alignment.index,
      },
    );
    store.addFromExisting(fresh);
    // Quebras de linha das pontas ficam na nota de origem.
    final piece = text.substring(start, end);
    final head = piece.length - piece.trimLeft().length;
    final tail = piece.length - piece.trimRight().length;
    final link = '[[${fresh.title}]]';
    body.value = TextEditingValue(
      text: text.replaceRange(start + head, end - tail, link),
      selection: TextSelection.collapsed(offset: start + head + link.length),
    );
    await _saveDraft();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 6),
        persist: false,
        content: Text('"${fresh.title}" virou outra nota'),
        action: SnackBarAction(
          label: 'Abrir',
          onPressed: () {
            if (!mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute<bool>(
                builder: (_) => EditorPage(store: store, note: fresh, isNew: false),
              ),
            );
          },
        ),
      ),
    );
  }

  /// O desenho da nota, no topo do conteúdo: toca para desenhar de novo.
  Widget _drawingPreview() {
    final path = _drawingPath!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Stack(
        children: [
          GestureDetector(
            onTap: _openDrawing,
            child: ClipRRect(
              borderRadius: skinRadiusFor(_noteSkin, 10),
              child: Container(
                color: Colors.white,
                constraints: const BoxConstraints(maxHeight: 220),
                width: double.infinity,
                child: Image.file(File(path), fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Apagar desenho',
                iconSize: 18,
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () async {
                  final old = _drawingPath;
                  _drawingPath = null;
                  if (old != null && !_usedElsewhere(old)) {
                    try {
                      await File(old).delete();
                    } catch (_) {}
                    FileCache.forget(old);
                  }
                  _syncModel();
                  await widget.store.save();
                  setState(() {});
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOrganize() async {
    final folderController = TextEditingController(text: widget.note.folder);
    final tagsController = TextEditingController(
      text: widget.note.tags.join(', '),
    );
    final existingTags = <String>{
      for (final item in widget.store.notes)
        if (item.deletedAt == null) ...item.tags,
    }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final existingFolders = <String>{
      for (final item in widget.store.notes)
        if (item.deletedAt == null && item.folder.trim().isNotEmpty)
          item.folder.trim(),
    }.toList()..sort();

    final shouldSave = await _noteSheet<bool>(
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 18,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const NotoSheetTitle('Organizar'),
            const Text('Use / para criar subpastas. Ex.: Escola/Química.'),
            const SizedBox(height: 16),
            TextField(
              controller: folderController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Pasta',
                hintText: 'Ex.: Escola/Química',
                prefixIcon: Icon(Icons.folder_outlined),
              ),
            ),
            if (existingFolders.length > 1) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: existingFolders.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 7),
                  itemBuilder: (_, index) => ActionChip(
                    label: Text(existingFolders[index]),
                    onPressed: () =>
                        folderController.text = existingFolders[index],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags',
                hintText: 'escola, química, prova',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
            ),
            if (existingTags.isNotEmpty) ...[
              const SizedBox(height: 10),
              // Toque numa tag que você já usa para adicionar.
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: existingTags.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 7),
                  itemBuilder: (_, index) => ActionChip(
                    label: Text('#${existingTags[index]}'),
                    onPressed: () {
                      final current = tagsController.text
                          .split(RegExp(r'[,#\n]'))
                          .map((item) => item.trim())
                          .where((item) => item.isNotEmpty)
                          .toList();
                      if (current.any(
                        (item) =>
                            item.toLowerCase() ==
                            existingTags[index].toLowerCase(),
                      )) {
                        return;
                      }
                      tagsController.text = [
                        ...current,
                        existingTags[index],
                      ].join(', ');
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(sheetContext, true),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );

    if (shouldSave == true) {
      final cleanFolder = folderController.text
          .split('/')
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .join('/');
      final values = tagsController.text
          .split(RegExp(r'[,#\n]'))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty);
      final seen = <String>{};
      final cleanTags = <String>[];
      for (final value in values) {
        if (seen.add(value.toLowerCase())) cleanTags.add(value);
        if (cleanTags.length == 12) break;
      }
      widget.note.folder = cleanFolder.isEmpty ? 'Geral' : cleanFolder;
      widget.note.tags = cleanTags;
      widget.note.updatedAt = DateTime.now();
      await widget.store.save();
      if (mounted) setState(() {});
    }
    folderController.dispose();
    tagsController.dispose();
  }

  /// Notas que podem ser ligadas a esta, em ordem alfabética.
  List<Note> _linkable() => widget.store.notes
      .where(
        (item) =>
            item.deletedAt == null &&
            !item.locked &&
            item.id != widget.note.id &&
            item.title.trim().isNotEmpty,
      )
      .toList()
    ..sort(
      (a, b) => foldForSearch(a.title).compareTo(foldForSearch(b.title)),
    );

  /// Escolhe outra nota, com busca.
  Future<Note?> _pickNote() {
    var wanted = '';
    return _noteSheet<Note>(
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .74,
        child: StatefulBuilder(
          builder: (context, redraw) {
            final found = [
              for (final note in _linkable())
                if (foldForSearch(note.title).contains(foldForSearch(wanted.trim())))
                  note,
            ];
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              children: [
                const NotoSheetTitle('Ligar a outra nota'),
                TextField(
                  decoration: notoSearchDecoration(
                    context,
                    hint: 'Buscar pelo título',
                    prefix: const Icon(Icons.search_rounded),
                  ),
                  onChanged: (value) => redraw(() => wanted = value),
                ),
                const SizedBox(height: 8),
                if (found.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Nenhuma nota com título para ligar.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final note in found)
                  NotoListTile(
                    leading: const Icon(Icons.note_alt_outlined),
                    title: Text(note.title),
                    subtitle: Text(note.folder),
                    onTap: () => Navigator.pop(ctx, note),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _linkNote() async {
    final target = await _pickNote();
    if (target != null && mounted) _insertText('[[${target.title.trim()}]]');
  }

  Future<void> _showConnections() async {
    await _noteSheet<void>(
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) {
          final outbound = extractWikiLinks(body.text);
          final backlinks = backlinksFor(
            widget.note,
            widget.store.notes
                .where((item) => !item.locked || widget.note.locked)
                .toList(),
          );
          final candidates = _linkable();

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .76,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            NotoSheetTitle(
                              'Conexões',
                              subtitle: 'Ligue notas usando [[Nome da nota]].',
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: candidates.isEmpty
                            ? null
                            : () async {
                                final target = await _pickNote();
                                if (target == null) return;
                                final marker = '[[${target.title.trim()}]]';
                                if (!extractWikiLinks(body.text).any(
                                  (item) =>
                                      item.toLowerCase() ==
                                      target.title.trim().toLowerCase(),
                                )) {
                                  final separator = body.text.trim().isEmpty
                                      ? ''
                                      : '\n\n';
                                  body.text = '${body.text}$separator$marker';
                                  body.selection = TextSelection.collapsed(
                                    offset: body.text.length,
                                  );
                                  tableEpoch++;
                                  setModalState(() {});
                                  if (mounted) setState(() {});
                                }
                              },
                        icon: const Icon(Icons.add_link_rounded),
                        label: const Text('Conectar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const SectionTitle('Links nesta nota'),
                  const SizedBox(height: 6),
                  if (outbound.isEmpty)
                    const NotoListTile(
                      leading: Icon(Icons.link_off_rounded),
                      title: Text('Nenhum link ainda'),
                      subtitle: Text(
                        'Toque em Conectar ou escreva [[Nome da nota]].',
                      ),
                    )
                  else
                    ...outbound.map((linkTitle) {
                      final target = noteByTitle(widget.store.notes, linkTitle);
                      return NotoListTile(
                        leading: Icon(
                          target == null
                              ? Icons.link_off_rounded
                              : Icons.arrow_outward_rounded,
                        ),
                        title: Text(linkTitle),
                        subtitle: Text(
                          target == null
                              ? 'Nota não encontrada'
                              : target.folder,
                        ),
                        onTap: target == null
                            ? null
                            : () async {
                                await _saveDraft();
                                if (!sheetContext.mounted || !mounted) return;
                                Navigator.pop(sheetContext);
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditorPage(
                                      store: widget.store,
                                      note: target,
                                      isNew: false,
                                    ),
                                  ),
                                );
                              },
                      );
                    }),
                  const Divider(height: 28),
                  const SectionTitle('Notas que apontam para esta'),
                  const SizedBox(height: 6),
                  if (backlinks.isEmpty)
                    const NotoListTile(
                      leading: Icon(Icons.call_received_rounded),
                      title: Text('Nenhuma nota aponta para esta ainda'),
                    )
                  else
                    ...backlinks.map(
                      (source) => NotoListTile(
                        leading: const Icon(Icons.call_received_rounded),
                        title: Text(
                          displayTitle(source),
                        ),
                        subtitle: Text(source.folder),
                        onTap: () async {
                          await _saveDraft();
                          if (!sheetContext.mounted || !mounted) return;
                          Navigator.pop(sheetContext);
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditorPage(
                                store: widget.store,
                                note: source,
                                isNew: false,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showHistory() async {
    final history = widget.store.historyFor(widget.note);
    await _noteSheet<void>(
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .74,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NotoSheetTitle(
                            'Versões antigas',
                            subtitle: history.length == 1
                                ? '1 versão guardada (até 20)'
                                : '${history.length} versões guardadas (até 20)',
                          ),
                        ],
                      ),
                    ),
                    if (history.isNotEmpty)
                      IconButton(
                        tooltip: 'Limpar histórico',
                        icon: const Icon(Icons.delete_sweep_outlined),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: sheetContext,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Limpar as versões antigas?'),
                              content: const Text(
                                'A nota continua como está. As versões '
                                'anteriores dela somem de vez.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Limpar'),
                                ),
                              ],
                            ),
                          );
                          if (ok != true) return;
                          await widget.store.clearHistory(widget.note);
                          if (sheetContext.mounted) Navigator.pop(sheetContext);
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: history.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Text(
                            'Nenhuma versão anterior ainda. Elas aparecem conforme você edita a nota.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                        itemCount: history.length,
                        separatorBuilder: (_, __) => const SizedBox.shrink(),
                        itemBuilder: (_, index) {
                          final revision = history[index];
                          return NotoListTile(
                            leading: const Icon(Icons.restore_page_outlined),
                            title: Text(
                              revision.title.trim().isEmpty
                                  ? 'Sem título'
                                  : revision.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${DateFormat('dd/MM/yyyy HH:mm').format(revision.savedAt)}\n${readablePreview(revision.body).isEmpty ? 'Nota vazia' : readablePreview(revision.body).replaceAll('\n', ' ')}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              tooltip: 'Restaurar esta versão',
                              icon: const Icon(Icons.history_rounded),
                              onPressed: () async {
                                await widget.store.restoreRevision(
                                  widget.note,
                                  revision,
                                );
                                // Pelo mesmo caminho do desfazer: volta tudo,
                                // inclusive fotos, tabelas e alinhamento.
                                final old = widget.note.editor;
                                undoStack.add(_snapshot());
                                redoStack.clear();
                                _restoreSnapshot(jsonEncode({
                                  'title': widget.note.title,
                                  'body': widget.note.body,
                                  'checklist': old['checklist'] is bool
                                      ? old['checklist']
                                      : widget.note.checklist,
                                  'code': old['code'] ?? const [],
                                  'photos': old['photos'] ?? const [],
                                  'styles': old['styles'] ?? const [],
                                  'tables': old['tables'] ?? const [],
                                  'align': old['align'] is int ? old['align'] : 0,
                                }));
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                if (mounted) {
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(duration: Duration(seconds: 2),
                                      content: Text('Versão restaurada'),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _popupEdits?.cancel();
    if (_countsAsVault) widget.store.vaultScreenClosed();
    WidgetsBinding.instance.removeObserver(this);
    autosaveTimer?.cancel();
    title.removeListener(_editorChanged);
    body.removeListener(_editorChanged);
    body.removeListener(_watchSlash);
    body.removeListener(_watchTyping);
    _bgDecay?.cancel();
    _bgIntensity.dispose();
    _bgKick.dispose();
    writingFx.dispose();
    petCalled.dispose();
    // Fechou a nota: a foto que saiu do texto e não está mais no
    // histórico de desfazer pode ir embora do aparelho.
    for (final path in _pendingPhotoDeletes) {
      if (!photos.contains(path) && !_usedElsewhere(path)) {
        FileCache.forget(path);
        File(path).delete().then((_) {}, onError: (Object _) {});
      }
    }
    _pendingPhotoDeletes.clear();
    editorScroll.dispose();
    title.dispose();
    body.dispose();
    bodyFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // O editor inteiro desenha com a skin desta nota (ou a do app, se a
    // nota não tiver uma): cantos, bordas e cores da paleta. A skin do app
    // não muda — só esta tela usa outro tema, por cima do tema global.
    return Theme(
      data: _pageTheme,
      child: Builder(
        builder: (context) {
    final selectedWallpaper = noteWallpaper(widget.note);
    final noteColorIndex = NotoAppearance.safeNoteColorIndex(widget.note.color);
    final noteColor = noteColorIndex == 0
        ? null
        : NotoAppearance.noteColors[noteColorIndex];
    final titleFamily = NotoAppearance.familyAt(
      widget.note.titleFont ?? widget.note.font,
    );
    final bodyFamily = NotoAppearance.familyAt(
      widget.note.bodyFont ?? widget.note.font,
    );
    final fg = editorTextColor;
    final cs = Theme.of(context).colorScheme;
    // Cada marcador de foto no texto vira o cartão da foto na hora de
    // desenhar: por isso a foto aparece no ponto em que foi inserida.
    body.photoPaths = photos;
    body.photoBuilder = _photoInline;
    // Largura da linha dos separadores ("---" vira uma linha de verdade).
    body.dividerWidth = MediaQuery.sizeOf(context).width - 72;
    body.dividerColor = (fg ?? cs.onSurface).withValues(alpha: .45);
    final failed = saveLabel.startsWith('Não salvou');
    final saving = saveLabel == 'Salvando…';
    // Barras em vidro, como no protótipo: escuras com papel de parede ou
    // tema escuro, claras com tema claro — os ícones nunca somem. A regra
    // é a mesma na barra do topo e na de formatação.
    final darkBars =
        selectedWallpaper != null ||
        Theme.of(context).brightness == Brightness.dark;
    final glassColor = darkBars
        ? const Color(0xFF0C0814).withValues(alpha: .72)
        : Colors.white.withValues(alpha: .85);

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) saveAndClose();
      },
      child: Scaffold(
        // O corpo passa por trás da barra do topo para o vidro desfocar o
        // papel de parede de verdade: sem isso o desfoque não teria o que
        // desfocar e a barra seria só um retângulo sólido.
        extendBodyBehindAppBar: true,
        backgroundColor: selectedWallpaper != null ? Colors.black : noteColor,
        // (com tema próprio, a cena cobre esse fundo)
        appBar: focusMode
            ? null
            : AppBar(
                leading: IconButton(
                  tooltip: 'Voltar',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: saveAndClose,
                ),
                titleSpacing: 0,
                // Com papel de parede a barra era clara com ícones brancos
                // (o fundo vinha do tema e o ícone era branco): os ícones
                // sumiam. Agora a barra é um vidro escuro (ou claro, no
                // tema claro) com desfoque, e o ícone segue a cor do vidro.
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                foregroundColor: darkBars ? Colors.white : null,
                systemOverlayStyle: darkBars
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: ColoredBox(color: glassColor),
                  ),
                ),
                title: InkWell(
                  borderRadius: skinRadiusFor(_noteSkin, 12),
                  onTap: failed ? _autosave : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          failed
                              ? Icons.error_outline_rounded
                              : saving
                              ? Icons.sync_rounded
                              : Icons.cloud_done_outlined,
                          size: 17,
                          color: failed ? cs.error : null,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            saveLabel,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: failed ? cs.error : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: summaryOpen ? 'Fechar sumário' : 'Sumário',
                    icon: Icon(
                      Icons.toc_rounded,
                      color: summaryOpen ? cs.primary : null,
                    ),
                    onPressed: () =>
                        setState(() => summaryOpen = !summaryOpen),
                  ),
                  IconButton(
                    tooltip: 'Lembrete',
                    icon: Icon(
                      widget.note.reminderAt == null
                          ? Icons.notifications_none_rounded
                          : Icons.notifications_active_rounded,
                    ),
                    onPressed: chooseReminder,
                  ),
                  IconButton(
                    tooltip: 'Mais opções',
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: _showNoteMenu,
                  ),
                ],
              ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            // A cena animada da skin vira o fundo da nota (a dela ou a do
            // app, quando ela segue o app). Um véu da cor do tema mantém
            // o texto legível.
            if (selectedWallpaper == null &&
                noteColor == null &&
                !(widget.store.pureBlack &&
                    (_noteSkin.palette?.dark ??
                        Theme.of(context).brightness == Brightness.dark)))
              SkinSceneBackground(
                skin: _noteSkin,
                scrim: .5,
                // Fundo reagindo à escrita: só quando ligado nos
                // Ajustes; desligado, a cena anda no ritmo de sempre.
                intensity: widget.store.livingBackground
                    ? _bgIntensity
                    : null,
                // Um toque por letra: o fundo acende no cursor e abre
                // anéis de energia na cor do tema.
                kick: widget.store.livingBackground ? _bgKick : null,
                focus: _caretFocus,
              ),
            if (selectedWallpaper != null)
              ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: widget.note.wallpaperBlur,
                  sigmaY: widget.note.wallpaperBlur,
                ),
                child: Image(image: selectedWallpaper, fit: BoxFit.cover),
              ),
            if (selectedWallpaper != null)
              ColoredBox(
                color: Colors.black.withValues(
                  alpha: widget.note.wallpaperDarkness,
                ),
              ),
            // Marca da skin atrás do texto: aparece a cada letra escrita.
            if (widget.store.writingFx && !readOnly)
              IgnorePointer(
                child: WritingFxOverlay(
                  controller: writingFx,
                  caret: _caretRect,
                  fontSize: widget.store.fontSize,
                  skin: _noteSkin,
                ),
              ),
            SafeArea(
              top: focusMode,
              child: Column(
                children: [
                  // Com o corpo atrás da barra, o conteúdo precisa começar
                  // abaixo dela (barra de status + altura da barra), senão
                  // o título ficaria escondido atrás do vidro.
                  if (!focusMode)
                    SizedBox(
                      height:
                          MediaQuery.viewPaddingOf(context).top +
                          kToolbarHeight,
                    ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        focusMode ? 24 : 20,
                        focusMode ? 22 : 4,
                        focusMode ? 24 : 20,
                        0,
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.note.emoji.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 3,
                                    right: 8,
                                  ),
                                  child: Text(
                                    widget.note.emoji,
                                    style: const TextStyle(fontSize: 25),
                                  ),
                                ),
                              Expanded(
                                child: TextField(
                                  key: titleKey,
                                  controller: title,
                                  readOnly: readOnly,
                                  textInputAction: TextInputAction.next,
                                  onSubmitted: (_) => bodyFocus.requestFocus(),
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    hintText: 'Título',
                                    hintStyle: TextStyle(
                                      color: fg?.withValues(alpha: .55),
                                    ),
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  style: TextStyle(
                                    fontFamily: titleFamily,
                                    fontSize: focusMode ? 32 : 28,
                                    height: 1.18,
                                    fontWeight: FontWeight.w900,
                                    color: fg,
                                    letterSpacing: -.65,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!focusMode) ...[
                            const SizedBox(height: 8),
                            _metaChips(context, fg),
                          ],
                          SizedBox(height: focusMode ? 18 : 12),
                          if (_drawingPath != null &&
                              FileCache.exists(_drawingPath))
                            _drawingPreview(),
                          if (audios.isNotEmpty) _audioStrip(),
                          Expanded(
                            child: widget.note.checklist
                                ? AbsorbPointer(
                                    absorbing: readOnly,
                                    child: MixedContentEditor(
                                    key: ValueKey('mixed-$tableEpoch-$hideDone'),
                                    hideDone: hideDone,
                                    onShowDone: () => _setHideDone(false),
                                    onAllDone: _listFinished,
                                    roundChecks: widget.store.roundChecks,
                                    onEmptied: _lastLineDeleted,
                                    photos: photos,
                                    photoBuilder: _photoInline,
                                    onPhotos: (order) => photos
                                      ..clear()
                                      ..addAll(order),
                                    footer: codeBlocks.isEmpty && tables.isEmpty
                                        ? null
                                        : Column(children: _blocks(bodyFamily)),
                                    // Aqui o teclado ainda aparece no MediaQuery
                                    // (dentro do Scaffold ele já foi descontado).
                                    showAddButtons:
                                        MediaQuery.viewInsetsOf(context).bottom ==
                                        0,
                                    controller: body,
                                    family: bodyFamily,
                                    fontSize: widget.store.fontSize,
                                    textColor: fg,
                                    onChanged: () => setState(() {}),
                                  ),
                                  )
                                : ListView(
                                    controller: editorScroll,
                                    padding: const EdgeInsets.only(bottom: 24),
                                    children: [
                                      Stack(
                                        children: [
                                          TextField(
                                            key: bodyKey,
                                            controller: body,
                                            focusNode: bodyFocus,
                                        readOnly: readOnly,
                                        contextMenuBuilder: _selectionMenu,
                                        inputFormatters: [
                                          ListContinuationFormatter(),
                                        ],
                                        minLines: 8,
                                        maxLines: null,
                                        // Sem altura fixa de linha: o cartão
                                        // da foto no meio do texto (WidgetSpan)
                                        // precisa de espaço, senão as linhas
                                        // seguintes passam por cima dele.
                                        strutStyle: StrutStyle.disabled,
                                        textAlign: alignment,
                                        keyboardType: TextInputType.multiline,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        decoration: InputDecoration(
                                          hintText: 'Escreva aqui...',
                                          hintStyle: TextStyle(
                                            color: fg?.withValues(alpha: .48),
                                          ),
                                          filled: false,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                            style: _bodyStyle(
                                              context,
                                              bodyFamily,
                                            ).copyWith(color: fg),
                                          ),
                                          _vivoOverlay(context, bodyFamily),
                                        ],
                                      ),
                                      ..._blocks(bodyFamily),
                                      if (selectedWords > 0)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            '$selectedWords ${selectedWords == 1 ? 'palavra selecionada' : 'palavras selecionadas'}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: fg?.withValues(alpha: .65),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                        ),
                        if (summaryOpen &&
                            !focusMode &&
                            !_summaryFloats(context))
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 8,
                              bottom: 8,
                            ),
                            child: _summaryPanel(context),
                          ),
                      ],
                    ),
                  ),
                  // Total da lista da nota comum (conta e data ficam
                  // do lado da linha, desenhadas por cima do texto).
                  if (!focusMode && !widget.note.checklist)
                    _vivoStrip(context),
                  // A meta aparece também no modo foco.
                  if (wordGoal > 0 && !widget.note.checklist) _goalBar(),
                  if (!focusMode) _bottomBar(context),
                ],
              ),
            ),
            // Pet do tema (4.12): fica no canto, acima da barra de edição, e
            // faz a brincadeira dele enquanto a pessoa escreve.
            if (widget.store.mascotEnabled && !readOnly && !focusMode)
              Positioned(
                right: 6,
                // Na lista de tarefas há mais uma linha de botões embaixo.
                bottom: widget.note.checklist ? 124 : 78,
                child: NotoMascot(
                  key: const ValueKey('noto-mascot'),
                  skin: _noteSkin,
                  typing: writingFx,
                  called: petCalled,
                  style: widget.store.mascotStyle,
                  name: widget.store.petNameOf(_noteSkin),
                  stage: widget.store.petStageOf(_noteSkin),
                  onRename: () async {
                    await askPetName(context, widget.store, _noteSkin);
                    if (mounted) setState(() {});
                  },
                ),
              ),
            // Tela estreita ou teclado aberto: o sumário flutua por cima
            // do texto, com altura limitada, sem roubar a largura da nota.
            if (summaryOpen && !focusMode && _summaryFloats(context))
              Positioned(
                top: MediaQuery.viewPaddingOf(context).top + kToolbarHeight + 8,
                right: 8,
                child: SizedBox(
                  height: (MediaQuery.sizeOf(context).height * .42).clamp(
                    190.0,
                    360.0,
                  ),
                  child: _summaryPanel(context, floating: true),
                ),
              ),
            if (focusMode)
              Positioned(
                top: 12,
                right: 12,
                child: SafeArea(
                  child: IconButton.filledTonal(
                    tooltip: 'Sair do modo foco',
                    onPressed: () {
                      setState(() => focusMode = false);
                    },
                    icon: const Icon(Icons.fullscreen_exit_rounded),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
        },
      ),
    );
  }
}

class _MenuAction {
  const _MenuAction(this.id, this.icon, this.label, {this.danger = false});
  final String id;
  final IconData icon;
  final String label;
  final bool danger;
}

/// Linhas de lista para os menus. O nome já diz o estado quando a ação
/// liga/desliga alguma coisa (ex.: "Esconder feitas" vira "Mostrar feitas").
class _MenuList extends StatelessWidget {
  const _MenuList({required this.items, required this.onPick});

  final List<_MenuAction> items;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          // Duas colunas cabem o dobro sem rolar; letra grande usa uma só.
          final two = notoTextGrowth(context) < 1.25 && box.maxWidth >= 300;
          final cs = Theme.of(context).colorScheme;
          Widget tile(_MenuAction item) {
            final color = item.danger ? cs.error : cs.onSurface;
            return Semantics(
              button: true,
              child: NotoTapScale(
                scale: .97,
                child: NotoPanel(
                  danger: item.danger,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  onTap: () => onPick(item.id),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Row(
                      children: [
                        Icon(item.icon, size: 21, color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          if (!two) return Column(children: [for (final i in items) tile(i)]);
          return Column(
            children: [
              for (var i = 0; i < items.length; i += 2)
                Row(
                  children: [
                    Expanded(child: tile(items[i])),
                    const SizedBox(width: 8),
                    Expanded(
                      child: i + 1 < items.length
                          ? tile(items[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
            ],
          );
        },
      );
}

/// Folha "Aparência da nota", aberta pela paleta ao lado da barra de
/// formatação. É a versão nova da folha de estilo da nota: traz tudo o que
/// o app já tinha (cor da nota, cor do texto, fontes do título e do corpo,
/// papel de parede com escurecer/desfocar, emoji e capa do card) e soma a
/// escolha da skin e o tamanho do texto. Não há tela de Aparência separada:
/// tudo mora aqui, como no protótipo aprovado.
///
/// Sobre a skin: ela vale só para esta nota (editor, popup e o card dela
/// na tela inicial). Sem skin própria, a nota segue a skin do app — a
/// escolha em Ajustes continua global e não muda por aqui. A skin "batata"
/// do protótipo é extra e não existe no app: ela não aparece aqui.
class NoteAppearanceSheet extends StatefulWidget {
  const NoteAppearanceSheet({
    super.key,
    required this.store,
    required this.note,
    required this.onChanged,
  });

  final AppStore store;
  final Note note;
  final VoidCallback onChanged;

  @override
  State<NoteAppearanceSheet> createState() => _NoteAppearanceSheetState();
}

class _NoteAppearanceSheetState extends State<NoteAppearanceSheet> {
  late final TextEditingController emoji = TextEditingController(
    text: widget.note.emoji,
  );

  @override
  void dispose() {
    emoji.dispose();
    super.dispose();
  }

  /// Tema desta nota (a skin dela ou a herdada dos Ajustes), o mesmo
  /// usado pela folha. Os seletores abertos daqui herdam este tema.
  ThemeData get _noteTheme =>
      noteThemeFor(widget.store, widget.note, Theme.of(context).brightness);

  /// Abre um seletor com a cara desta nota, não a do app.
  Future<T?> _noteSheet<T>({
    required WidgetBuilder builder,
    bool isScrollControlled = false,
    bool useSafeArea = false,
  }) {
    final theme = _noteTheme;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      backgroundColor: theme.bottomSheetTheme.modalBackgroundColor,
      builder: (ctx) => Theme(
        data: theme,
        child: DefaultTextStyle(
          style: theme.textTheme.bodyMedium!,
          child: builder(ctx),
        ),
      ),
    );
  }

  /// Aplica a mudança na hora, salva e avisa o editor para ele se
  /// redesenhar (é o mesmo caminho da folha antiga).
  Future<void> _save(VoidCallback change) async {
    setState(change);
    await widget.store.save();
    widget.onChanged();
  }

  Future<void> _pickFont({required bool title}) async {
    final current = title
        ? (widget.note.titleFont ?? widget.note.font)
        : (widget.note.bodyFont ?? widget.note.font);
    final selected = await _noteSheet<int>(
      isScrollControlled: true,
      builder: (_) => FontPickerSheet(
        selected: NotoAppearance.safeFontIndex(current),
      ),
    );
    if (selected == null) return;
    await _save(() {
      if (title) {
        widget.note.titleFont = selected;
      } else {
        widget.note.bodyFont = selected;
      }
    });
  }

  Future<void> _pickCover() async {
    final path = await pickPersistentImage('noto_cover');
    if (path == null) return;
    await _save(() => widget.note.coverImage = path);
  }

  /// Galeria das 92 skins do app, com a miniatura de cada uma. A escolha
  /// vale só para esta nota; -1 é "seguir a skin do app" (a nota volta a
  /// não ter skin própria).
  Future<void> _openSkinGallery() async {
    final picked = await _noteSheet<int>(
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          ThemeGallery(
        current: widget.note.skin,
        title: 'Temas',
        subtitle: 'Vale só para esta nota: editor, popup e o card dela na '
            'tela inicial.',
        top: Builder(
          builder: (context) => NotoListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: const Text('Seguir o tema do app'),
            subtitle: const Text(
              'A nota acompanha o tema escolhido nos Ajustes.',
            ),
            selected: widget.note.skin == null,
            onTap: () => Navigator.pop(context, -1),
          ),
        ),
      ),
    );
    if (picked == null) return;
    if (picked == -1) {
      await _save(() => widget.note.skin = null);
    } else {
      // O papel de parede e a cor da nota ficam por cima do tema: era
      // por isso que escolher um tema "não mudava nada" em notas que já
      // tinham um dos dois. Quem escolhe um tema quer ver o tema.
      final covered =
          noteWallpaper(widget.note) != null || widget.note.color != 0;
      await _save(() {
        widget.note.skin = picked;
        widget.note.wallpaper = 0;
        widget.note.customWallpaper = null;
        widget.note.color = 0;
        widget.note.textColor = 0;
      });
      if (covered && mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text(
              'Tirei o papel de parede e a cor da nota para o tema aparecer.',
            ),
          ),
        );
      }
    }
  }

  /// Papel de parede da nota: os 41 prontos + foto da galeria.
  Future<void> _openWallpaper() async {
    await _noteSheet<void>(
      isScrollControlled: true,
      builder: (_) =>
          WallpaperSheet(store: widget.store, note: widget.note),
    );
    // A escolha já foi salva lá dentro; aqui só atualiza o nome exibido
    // e os controles de escurecer/desfocar.
    if (mounted) setState(() {});
    widget.onChanged();
  }

  String get _wallpaperName {
    final note = widget.note;
    if (note.customWallpaper != null &&
        FileCache.exists(note.customWallpaper)) {
      return 'Foto própria';
    }
    if (note.wallpaper > 0 &&
        note.wallpaper < NotoAppearance.wallpaperNames.length) {
      return NotoAppearance.wallpaperNames[note.wallpaper];
    }
    return 'Sem foto';
  }

  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    // A folha mostra a cara desta nota, não a do app: usa a skin dela (a
    // própria ou a que ela herda dos Ajustes) no fundo, no texto e no
    // destaque. Sem isso, a folha que escolhe a cara da nota aparecia com
    // o tema do app.
    final skin = NotoSkin.skinForNote(note.skin, widget.store.skin);
    // O brilho segue a skin da nota, não o tema do app: uma skin clara
    // com o app escuro deixava o título branco no papel creme.
    final theme = _noteTheme;
    final cs = theme.colorScheme;
    return Theme(
      data: theme,
      child: Material(
        color: cs.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .82,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          children: [
            const NotoSheetTitle(
              'Aparência da nota',
              subtitle: 'Tudo o que muda a cara desta nota — o popup herda tudo. '
                  'O tema vale só para esta nota.',
            ),
            const SizedBox(height: 16),
            const _SheetSectionTitle('Tema e fundo'),
            NotoListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Tema da nota'),
              subtitle: Text(
                note.skin == null
                    ? '${skin.name} — seguindo o tema do app'
                    : '${skin.name} — ${skin.description}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _openSkinGallery,
            ),
            NotoListTile(
              leading: const Icon(Icons.wallpaper_outlined),
              title: const Text('Papel de parede'),
              subtitle: Text(_wallpaperName),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _openWallpaper,
            ),
            if (noteWallpaper(note) != null) ...[
              const SizedBox(height: 8),
              Text(
                'Escurecer fundo · ${(note.wallpaperDarkness * 100).round()}%',
              ),
              Slider(
                value: note.wallpaperDarkness,
                min: 0,
                max: .8,
                onChanged: (value) =>
                    _save(() => note.wallpaperDarkness = value),
              ),
              Text('Desfoque · ${note.wallpaperBlur.round()}'),
              Slider(
                value: note.wallpaperBlur,
                min: 0,
                max: 16,
                divisions: 16,
                onChanged: (value) => _save(() => note.wallpaperBlur = value),
              ),
            ],
            const SizedBox(height: 18),
            const _SheetSectionTitle('Cor da nota'),
            const SizedBox(height: 9),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: List.generate(NotoAppearance.noteColors.length, (
                index,
              ) {
                final color = index == 0
                    ? cs.surfaceContainerHighest
                    : NotoAppearance.noteColors[index];
                return InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _save(() => note.color = index),
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: color,
                    child: note.color == index
                        ? Icon(
                            Icons.check_rounded,
                            color: color.computeLuminance() > .45
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            const _SheetSectionTitle('Texto da nota'),
            NotoListTile(
              leading: const Icon(Icons.title_rounded),
              title: const Text('Fonte do título'),
              subtitle: Text(
                NotoAppearance
                    .fonts[NotoAppearance.safeFontIndex(
                      note.titleFont ?? note.font,
                    )]
                    .name,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickFont(title: true),
            ),
            NotoListTile(
              leading: const Icon(Icons.notes_rounded),
              title: const Text('Fonte do corpo'),
              subtitle: Text(
                NotoAppearance
                    .fonts[NotoAppearance.safeFontIndex(
                      note.bodyFont ?? note.font,
                    )]
                    .name,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickFont(title: false),
            ),
            const SizedBox(height: 18),
            const _SheetSectionTitle('Cor do texto'),
            const SizedBox(height: 9),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: List.generate(NotoAppearance.textColors.length, (
                index,
              ) {
                final color = index == 0
                    ? cs.surfaceContainerHighest
                    : NotoAppearance.textColors[index];
                return InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _save(() => note.textColor = index),
                  child: CircleAvatar(
                    radius: 19,
                    backgroundColor: color,
                    child: note.textColor == index
                        ? Icon(
                            Icons.check_rounded,
                            color: color.computeLuminance() > .45
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            const _SheetSectionTitle('Detalhes'),
            const SizedBox(height: 8),
            TextField(
              controller: emoji,
              maxLength: 4,
              decoration: const InputDecoration(
                labelText: 'Emoji da nota',
                hintText: 'Ex.: 📚',
              ),
              onChanged: (value) => _save(() => note.emoji = value.trim()),
            ),
            NotoListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Capa no card'),
              subtitle: Text(
                note.coverImage == null ? 'Sem capa' : 'Com imagem',
              ),
              trailing: note.coverImage == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : IconButton(
                      tooltip: 'Remover capa',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => _save(() => note.coverImage = null),
                    ),
              onTap: _pickCover,
            ),
          ],
        ),
          ),
        ),
      ),
    );
  }
}

/// Título pequeno de seção dentro da folha de aparência.
class _SheetSectionTitle extends StatelessWidget {
  const _SheetSectionTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => SectionTitle(label);
}

/// Grade com as 92 skins do app (miniatura + nome). Tocar numa aplica a
/// skin só nesta nota e fecha; "Seguir a skin do app" tira a skin própria
/// da nota (ela volta a acompanhar os Ajustes). A escolha em si é feita
/// por quem abriu a galeria.
/// Altura do cartão de foto para uma largura de texto e o formato da
/// imagem (largura ÷ altura). Sem teto: a foto aparece inteira e ocupa
/// toda a largura do texto, seja vertical ou panorâmica.
double notoPhotoCardHeight(double width, double? ratio) {
  if (ratio == null || !ratio.isFinite || ratio <= 0) return 200.0;
  return width / ratio;
}

/// Cartão de uma foto no meio do texto: mostra a foto inteira, com a
/// altura certa para a largura da nota e o formato da imagem.
class _InlinePhoto extends StatefulWidget {
  const _InlinePhoto({
    required this.path,
    required this.radius,
    required this.onTap,
    required this.onRemove,
  });

  final String path;
  final BorderRadius radius;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  State<_InlinePhoto> createState() => _InlinePhotoState();
}

class _InlinePhotoState extends State<_InlinePhoto> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  double? _ratio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  void _resolve() {
    if (_stream != null || !FileCache.exists(widget.path)) return;
    final stream = FileImage(File(widget.path)).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener(
      (info, _) {
        if (!mounted) return;
        final ratio = info.image.width / info.image.height;
        if (ratio.isFinite && ratio > 0) setState(() => _ratio = ratio);
      },
      onError: (Object _, StackTrace? __) {},
    );
    _stream = stream;
    _listener = listener;
    stream.addListener(listener);
  }

  @override
  void dispose() {
    final stream = _stream;
    final listener = _listener;
    if (stream != null && listener != null) stream.removeListener(listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final exists = FileCache.exists(widget.path);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final ratio = _ratio;
          // A altura acompanha o formato da foto, sem teto: a imagem
          // ocupa a largura inteira do texto e aparece inteira, seja
          // vertical, quadrada ou panorâmica.
          final height = exists
              ? notoPhotoCardHeight(width, ratio)
              : 200.0;
          return SizedBox(
            width: double.infinity,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: widget.onTap,
                    child: ClipRRect(
                      borderRadius: widget.radius,
                      child: Container(
                        color: Colors.black.withValues(alpha: .06),
                        child: exists
                            ? Image.file(File(widget.path), fit: BoxFit.contain)
                            : Center(
                                child: Text(
                                  'Foto não encontrada no aparelho',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: cs.onSurface.withValues(alpha: .7),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.black54,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Apagar foto',
                      iconSize: 18,
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: widget.onRemove,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
