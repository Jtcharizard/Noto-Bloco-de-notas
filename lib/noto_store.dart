import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'noto_audio.dart';
import 'noto_features.dart';
import 'noto_habit.dart';
import 'noto_library.dart';
import 'noto_models.dart';
import 'noto_rich_editor.dart';
import 'noto_skins.dart';
import 'noto_smart.dart';
import 'noto_rhythm.dart';

final notifications = FlutterLocalNotificationsPlugin();

/// Pedidos para abrir uma nota (ex.: toque na notificação de um lembrete).
final noteOpenRequests = StreamController<String>.broadcast();

/// Notas que mudaram por uma nota popup (o editor aberto recarrega o texto).
final popupEditedNotes = StreamController<String>.broadcast();

/// Nota pedida pela notificação que abriu o app do zero.
String? pendingNoteOpen;

/// Pedidos de "Adiar" vindos da notificação: (id da nota, minutos).
final snoozeRequests = StreamController<(String, int)>.broadcast();

/// Adiar pedido pela notificação que abriu o app do zero.
(String, int)? pendingSnooze;

/// Ações que aparecem na notificação de lembrete.
const reminderActions = <AndroidNotificationAction>[
  AndroidNotificationAction('adiar10', 'Adiar 10 min', showsUserInterface: true),
  AndroidNotificationAction('adiar60', 'Adiar 1 hora', showsUserInterface: true),
];

/// Lê a resposta de uma notificação: abrir a nota ou adiar o lembrete.
void handleNotificationResponse(NotificationResponse response) {
  final id = response.payload;
  if (id == null || id.isEmpty) return;
  final minutes = switch (response.actionId) {
    'adiar10' => 10,
    'adiar60' => 60,
    _ => 0,
  };
  if (minutes > 0) {
    snoozeRequests.add((id, minutes));
  } else {
    noteOpenRequests.add(id);
  }
}

class _SavedNoteContent {
  const _SavedNoteContent(this.title, this.body, this.editor);
  final String title;
  final String body;
  final Map<String, dynamic> editor;
}

/// Notas, modelos e histórico ficam num arquivo próprio, gravado com segurança:
/// escreve num temporário, guarda a versão anterior como cópia e só então troca.
class _NoteFiles {
  _NoteFiles(this.dir);
  final Directory dir;

  File get _main => File('${dir.path}/noto_dados.json');
  File get _backup => File('${dir.path}/noto_dados.bak.json');
  File get _temp => File('${dir.path}/noto_dados.tmp');

  static Future<_NoteFiles?> open() async {
    try {
      return _NoteFiles(await getApplicationDocumentsDirectory());
    } catch (_) {
      return null; // Sem acesso a arquivos (ex.: testes): usa as preferências.
    }
  }

  Future<Map<String, dynamic>?> read() async {
    for (final file in [_main, _backup]) {
      try {
        if (!await file.exists()) continue;
        final data = jsonDecode(await file.readAsString());
        if (data is Map && data['notes'] is List) {
          return Map<String, dynamic>.from(data);
        }
      } catch (_) {
        /* Arquivo danificado: tenta a cópia anterior. */
      }
    }
    return null;
  }

  Future<void> write(Map<String, dynamic> data) async {
    await _temp.writeAsString(jsonEncode(data), flush: true);
    if (await _main.exists()) await _main.copy(_backup.path);
    await _temp.rename(_main.path);
  }
}

class AppStore extends ChangeNotifier {
  _NoteFiles? _files;

  final List<Note> notes = [];
  final List<NotoTemplate> templates = [];
  final Map<String, List<NoteRevision>> histories = {};
  final Map<String, _SavedNoteContent> _savedContent = {};

  /// Tema claro/escuro antigo, sem uso desde 4.6.3: a skin decide o
  /// claro/escuro pela paleta dela. O campo continua sendo lido e salvo
  /// para as preferências antigas continuarem abrindo, mas nada no app
  /// olha mais para ele.
  ThemeMode mode = ThemeMode.system;
  int accent = 0;

  /// O usuário já escolheu uma cor de destaque em Ajustes. Quando é true,
  /// a cor escolhida vence a cor da skin (que só vale como padrão até lá).
  /// False por padrão, então quem nunca escolheu continua vendo a cor da
  /// skin — nenhuma configuração salva muda sozinha.
  bool accentCustom = false;

  int font = 0;

  /// Fonte com que as notas novas nascem. É separada da fonte do
  /// aplicativo: mudar o padrão não muda o app inteiro, e trocar a fonte
  /// do app não muda o padrão das notas novas. A skin continua sendo a
  /// predefinição rápida que muda a fonte do app (não esta aqui).
  int defaultNoteFont = 0;

  double fontSize = 17;
  int layoutMode = 0;
  int wallpaper = 0;
  String? customWallpaper;
  double wallpaperDarkness = .25;
  double wallpaperBlur = 0;
  String? widgetNoteId;
  bool onboardingDone = false;
  bool loaded = false;
  bool homeShowToday = true;

  // Personalização
  bool pureBlack = false;

  // Acessibilidade (4.13)

  /// Tamanho das letras do app, além do ajuste do Android: um dos passos
  /// de [uiTextScales]. Até a 4.12 era só um liga/desliga de 15%.
  int uiTextSize = 0;
  static const uiTextScales = [1.0, 1.15, 1.3, 1.5];

  /// Fonte Lexend no app inteiro, no lugar das fontes das skins.
  bool readingFont = false;

  /// Mais espaço entre letras, palavras e linhas.
  bool roomyText = false;
  bool boldText = false;

  /// Fundo preto ou branco puro, com texto e bordas fortes.
  bool highContrast = false;

  /// Sem transições, pets e cenas em movimento.
  bool reduceMotion = false;

  /// Sem o desenho do tema atrás das notas.
  bool plainBackground = false;

  /// Vibração curta nos toques.
  bool haptics = true;

  /// Transição de tela de cada tema e abertura animada (4.13).
  bool themeTransitions = true;
  bool openingAnimation = true;

  int cardRadius = 16;
  int gridColumns = 2;
  int previewLines = 4;
  bool cardShowFolder = true;
  bool cardShowDate = true;
  bool cardShowTags = true;
  double editorLineHeight = 1.6;
  String homeTitle = '';

  /// Como a pessoa quer ser chamada na saudação da tela inicial.
  String userName = '';

  /// Emoji que aparece como avatar na saudação ('' = inicial do nome).
  String userAvatar = '';

  /// Frase abaixo da saudação ('' = mostra a data de hoje).
  String headerPhrase = '';

  /// Mostra o cartão de saudação no topo da tela inicial.
  bool showGreeting = true;

  /// Cards translúcidos, deixando o fundo do app aparecer.
  bool glassCards = false;

  /// Caixas de marcar redondas (como no Lembretes do iPhone).
  bool roundChecks = false;

  /// Estilo dos cards: 0 = borda, 1 = sombra, 2 = liso.
  int cardStyle = 0;

  /// Skin do app (NotoSkin.all): 0 = padrão, 1 = pixelada...
  int _skin = 0;

  /// Temas por horário: com isto ligado, a skin muda sozinha de manhã,
  /// à tarde e à noite (scheduledSkins = [manhã, tarde, noite]).
  bool skinSchedule = false;
  List<int> scheduledSkins = [0, 0, 0];
  int _lastPeriod = dayPeriod(DateTime.now());

  /// Skin escolhida nos Ajustes (sem contar o horário).
  int get chosenSkin => _skin;
  set chosenSkin(int value) => _skin = value;

  /// Skin em uso agora.
  int get skin =>
      skinSchedule ? scheduledSkins[dayPeriod(DateTime.now())] : _skin;

  /// Escolher uma skin com o horário ligado troca a do período atual.
  set skin(int value) {
    if (skinSchedule) {
      scheduledSkins[dayPeriod(DateTime.now())] = value;
    } else {
      _skin = value;
    }
  }

  /// Chamado de minuto em minuto: quando vira manhã/tarde/noite, redesenha
  /// o app (tema programado e cenas que mudam com a hora).
  void checkDayPeriod() {
    final now = dayPeriod(DateTime.now());
    if (now == _lastPeriod) return;
    _lastPeriod = now;
    notifyListeners();
  }

  /// Estilo dos widgets (widgetStyles): 0 = igual ao app.
  int widgetStyle = 0;

  /// Confete quando a última tarefa da lista é marcada.
  bool celebrate = true;

  /// Fundo da skin reagindo à escrita no editor (4.10.0).
  bool livingBackground = true;

  /// Marca no estilo da skin que aparece a cada letra escrita (4.10.5).
  bool writingFx = true;

  /// Pet do tema no editor (mascote na 4.11): fica com a pessoa enquanto ela
  /// digita e brinca com um objeto do tema atual.
  bool mascotEnabled = true;

  /// Estilo do pet: 0 = redondinho, 1 = pixelado.
  int mascotStyle = 0;

  /// Emoji de cada pasta ("Mercado" -> "🛒").
  final Map<String, String> folderEmojis = {};

  /// "🛒 Mercado" quando a pasta tem emoji.
  String folderLabel(String folder) {
    final emoji = folderEmojis[folder];
    return emoji == null || emoji.isEmpty ? folder : '$emoji $folder';
  }

  /// O que o botão + faz: 0 = perguntar, 1 = nota em branco, 2 = lista de tarefas.
  int plusAction = 0;

  /// O que deslizar o card faz: 0 arquivar, 1 lixeira, 2 fixar, 3 favoritar, 4 nada.
  int swipeRight = 0;
  int swipeLeft = 1;

  /// Cards mais baixos, para caber mais notas na tela.
  bool compactCards = false;

  /// Mostra os atalhos de pastas e filtros rápidos na tela inicial.
  bool showFolderChips = true;

  /// Pastas fixadas no começo dos atalhos.
  final List<String> pinnedFolders = [];

  /// Calendário mostra só prazos e lembretes (sem "editada neste dia").
  bool calendarOnlyDated = false;

  /// Senhas erradas desde a última vez que o cofre foi aberto.
  int vaultWrongSinceOpen = 0;
  DateTime? vaultLastWrongAt;

  /// Cor das notas novas (índice em NotoAppearance.noteColors; 0 = sem cor).
  int newNoteColor = 0;

  /// Mostra a barra Arquivadas · Lixeira · Pastas · Tags no topo.
  bool showShortcutsBar = true;

  /// Nomes que a pessoa deu aos pets (4.16): tema -> nome.
  final Map<String, String> petNames = {};

  /// Pontos de evolução de cada pet (4.18): tema -> pontos.
  final Map<String, int> petPoints = {};

  /// Forma escolhida quando a pessoa prefere uma anterior: tema -> forma.
  final Map<String, int> petForms = {};

  /// Hábitos do dia a dia (4.18).
  final List<Habit> habits = [];

  /// Abrir o cofre com a digital. Só vale neste aparelho: não vai no backup.
  bool vaultBiometric = false;

  /// Soma [points] ao pet do tema [skinName]; nunca fica negativo.
  void addPetPoints(String skinName, int points) {
    if (points == 0) return;
    final next = (petPoints[skinName] ?? 0) + points;
    petPoints[skinName] = next < 0 ? 0 : next;
  }

  void readPetPoints(Object? raw) => _readCounts(raw, petPoints);
  void readPetForms(Object? raw) => _readCounts(raw, petForms, max: 3);

  static void _readCounts(Object? raw, Map<String, int> into, {int max = 1 << 40}) {
    if (raw is! Map) return;
    raw.forEach((key, value) {
      if (value is num && value >= 0 && value <= max) into['$key'] = value.toInt();
    });
  }

  void readHabits(Object? raw) {
    if (raw is! List) return;
    for (final item in raw) {
      final habit = Habit.tryParse(item);
      if (habit == null || habits.any((h) => h.id == habit.id)) continue;
      habits.add(habit);
    }
  }

  /// Pergunta a fonte antes de criar cada nota. Desligado: a nota já abre
  /// com a fonte padrão, e dá para trocar pela paleta.
  bool askNoteFont = false;

  /// Palavras novas escritas em cada dia (4.15): 'aaaa-mm-dd' -> total.
  final Map<String, int> activity = {};

  /// Meta de palavras por dia (0 = sem meta).
  int dailyGoal = 0;

  /// Buscas guardadas com nome: texto e filtros, prontos para repetir.
  final List<Map<String, dynamic>> savedSearches = [];

  /// Anota o que foi escrito hoje. Apagar texto não desconta.
  void _countWriting(String before, String after, Note note) {
    final today = dayKey(DateTime.now());
    final added = countWords(after) - countWords(before);
    activity[today] = (activity[today] ?? 0) + (added > 0 ? added : 0);
    // O pet do tema da nota cresce junto. Colar um texto enorme de uma vez
    // vale pouco: quem evolui o pet é a escrita.
    if (added > 0) {
      addPetPoints(NotoSkin.skinForNote(note.skin, skin).name, added.clamp(0, 120).toInt());
    }
  }

  /// Põe na lista uma nota feita de textos que já existiam (juntar, dividir):
  /// não conta como palavras novas de hoje.
  void addFromExisting(Note note) {
    notes.add(note);
    _savedContent[note.id] =
        _SavedNoteContent(note.title, note.body, copyEditor(note.editor));
  }

  /// Últimas buscas feitas (mais recente primeiro).
  final List<String> recentSearches = [];

  void rememberSearch(String query) {
    final clean = query.trim();
    if (clean.length < 2) return;
    recentSearches
      ..removeWhere((item) => item.toLowerCase() == clean.toLowerCase())
      ..insert(0, clean);
    if (recentSearches.length > 6) recentSearches.removeRange(6, recentSearches.length);
    save();
  }

  /// Nota fixada na barra de notificações (null = nenhuma).
  String? pinnedNotificationNoteId;

  /// Quantas telas do cofre estão abertas agora (para bloquear ao sair do app).
  int vaultScreensOpen = 0;

  /// Segundos fora do app até o cofre pedir a senha de novo (0 = na hora).
  int vaultLockSeconds = 30;

  /// Senhas erradas seguidas e até quando esperar para tentar de novo.
  int vaultFailedAttempts = 0;
  DateTime? vaultBlockedUntil;

  static const _secureChannel = MethodChannel('noto/share');

  /// Traz para as notas o que foi escrito nas notas popup.
  Future<void> applyPopupEdits() async {
    try {
      final raw = await _secureChannel.invokeMethod<String>('takePopupEdits');
      if (raw == null || raw.length < 3) return;
      final edits = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final changed = applyPopupEditsTo(notes, edits);
      if (changed.isEmpty) return;
      await save();
      for (final id in changed) {
        popupEditedNotes.add(id);
      }
    } catch (_) {
      /* Sem notas popup nesta plataforma. */
    }
  }

  /// Ao sair do app, as janelas abertas recebem o texto mais novo das notas.
  Future<void> refreshOpenPopups() async {
    try {
      final ids = await _secureChannel.invokeListMethod<String>('openPopupIds');
      if (ids == null || ids.isEmpty) return;
      for (final note in notes) {
        if (!ids.contains(note.id)) continue;
        if (note.locked || note.deletedAt != null) {
          await _secureChannel.invokeMethod('closePopup', {'id': note.id});
          continue;
        }
        // A janela aberta acompanha a skin da nota, se ela mudou no app.
        final noteSkin = NotoSkin.skinForNote(note.skin, skin);
        await _secureChannel.invokeMethod('refreshPopup', {
          'id': note.id,
          'title': note.title,
          'body': popupDisplayBody(note.body),
          'skinRadius': noteSkin.radius,
          'skinBorder': noteSkin.border,
          'skinHardShadow': noteSkin.hardShadow,
        });
      }
    } catch (_) {
      /* Sem notas popup nesta plataforma. */
    }
  }

  void vaultScreenOpened() {
    vaultScreensOpen++;
    if (vaultScreensOpen == 1) {
      _secureChannel.invokeMethod('setSecure', true).catchError((Object _) {});
    }
  }

  void vaultScreenClosed() {
    vaultScreensOpen = (vaultScreensOpen - 1).clamp(0, 999).toInt();
    if (vaultScreensOpen == 0) {
      _secureChannel.invokeMethod('setSecure', false).catchError((Object _) {});
    }
  }

  /// Registra uma tentativa de senha. Depois de 5 erros, espera 30 segundos.
  void registerVaultAttempt(bool ok) {
    if (ok) {
      vaultFailedAttempts = 0;
      vaultBlockedUntil = null;
      return;
    }
    vaultWrongSinceOpen++;
    vaultLastWrongAt = DateTime.now();
    save();
    vaultFailedAttempts++;
    if (vaultFailedAttempts >= 5) {
      vaultFailedAttempts = 0;
      vaultBlockedUntil = DateTime.now().add(const Duration(seconds: 30));
    }
  }

  /// Segundos que ainda faltam para poder tentar a senha (0 = pode tentar).
  int get vaultWaitSeconds {
    final until = vaultBlockedUntil;
    if (until == null) return 0;
    final left = until.difference(DateTime.now()).inSeconds;
    return left > 0 ? left + 1 : 0;
  }
  bool vaultLockRequested = false;

  void requestVaultLock() {
    if (vaultScreensOpen <= 0 || !hasVault) return;
    vaultLockRequested = true;
    notifyListeners();
  }

  void releaseVaultLock() {
    vaultLockRequested = false;
    notifyListeners();
  }
  bool _skipRevisionCapture = false;

  // Cofre: só o resumo da senha fica salvo, nunca a senha em si.
  String? vaultPinHash;
  String vaultSalt = '';
  String vaultQuestion = '';
  String? vaultAnswerHash;
  bool get hasVault => vaultPinHash != null;

  final Set<String> seenTips = {};

  DateTime? lastBackupAt;
  DateTime? backupNudgeDismissedAt;

  /// Backup automático: 0 = desligado, 1 = todo dia, 2 = toda semana.
  int autoBackup = 0;

  /// Último backup feito sozinho (o manual também atualiza lastBackupAt).
  DateTime? lastAutoBackupAt;

  /// Já passou o intervalo do backup automático desde o último backup
  /// (manual ou automático)? Só vale quando está ligado.
  bool get autoBackupDue {
    if (autoBackup == 0) return false;
    final last = lastBackupAt;
    final interval = autoBackup == 1
        ? const Duration(days: 1)
        : const Duration(days: 7);
    return last == null || DateTime.now().difference(last) >= interval;
  }

  /// Lembrar de fazer backup: com várias notas e 30 dias sem backup.
  bool get shouldNudgeBackup {
    final now = DateTime.now();
    bool old(DateTime? at) => at == null || now.difference(at).inDays >= 30;
    final active = notes.where((n) => n.deletedAt == null).length;
    return active >= 5 && old(lastBackupAt) && old(backupNudgeDismissedAt);
  }

  /// Devolve true só na primeira vez que a dica é pedida.
  bool takeTip(String id) {
    if (!seenTips.add(id)) return false;
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setStringList('notoSeenTips', seenTips.toList()),
    );
    return true;
  }

  bool get grid => layoutMode == 0;
  set grid(bool value) => layoutMode = value ? 0 : 1;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _files = await _NoteFiles.open();
    final fileData = await _files?.read();

    dynamic decode(String key) {
      final raw = prefs.getString(key);
      if (raw == null) return null;
      try {
        return jsonDecode(raw);
      } catch (_) {
        return null;
      }
    }

    // Versões antigas guardavam tudo nas preferências: migra na primeira vez.
    final notesData = fileData?['notes'] ?? decode('notes');
    final templatesData = fileData?['templates'] ?? decode('notoTemplates');
    final historyData = fileData?['histories'] ?? decode('noteHistories');

    notes.clear();
    if (notesData is List) {
      for (final item in notesData) {
        try {
          notes.add(Note.fromJson(Map<String, dynamic>.from(item as Map)));
        } catch (_) {
          /* Uma nota danificada não impede as outras de abrir. */
        }
      }
    }

    templates.clear();
    if (templatesData is List) {
      for (final item in templatesData) {
        try {
          templates.add(
            NotoTemplate.fromJson(Map<String, dynamic>.from(item as Map)),
          );
        } catch (_) {}
      }
    }

    histories.clear();
    if (historyData is Map) {
      for (final entry in historyData.entries) {
        try {
          final list = (entry.value as List? ?? const [])
              .map(
                (item) => NoteRevision.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList();
          if (list.isNotEmpty) histories[entry.key.toString()] = list;
        } catch (_) {}
      }
    }

    _savedContent
      ..clear()
      ..addEntries(
        notes.map(
          (note) => MapEntry(
            note.id,
            _SavedNoteContent(note.title, note.body, copyEditor(note.editor)),
          ),
        ),
      );

    final modeIndex = prefs.getInt('mode') ?? 0;
    mode = ThemeMode
        .values[modeIndex.clamp(0, ThemeMode.values.length - 1).toInt()];

    final brandMigrated = prefs.getBool('notoVioletBrandMigrated') ?? false;
    if (!brandMigrated) {
      accent = 0;
      await prefs.setInt('accent', accent);
      await prefs.setBool('notoVioletBrandMigrated', true);
    } else {
      accent = (prefs.getInt('accent') ?? 0)
          .clamp(0, NotoAppearance.accents.length - 1)
          .toInt();
    }
    accentCustom = prefs.getBool('accentCustom') ?? false;

    font = (prefs.getInt('font') ?? 0)
        .clamp(0, NotoAppearance.fonts.length - 1)
        .toInt();
    // Quem já usava o app não tem esse ajuste salvo: começa seguindo a
    // fonte do aplicativo, como antes, e só muda se a pessoa trocar.
    defaultNoteFont = (prefs.getInt('defaultNoteFont') ?? font)
        .clamp(0, NotoAppearance.fonts.length - 1)
        .toInt();
    fontSize = (prefs.getDouble('fontSize') ?? 17).clamp(14, 26).toDouble();
    final oldGrid = prefs.getBool('grid') ?? true;
    layoutMode = (prefs.getInt('layoutMode') ?? (oldGrid ? 0 : 1))
        .clamp(0, 2)
        .toInt();
    wallpaper = (prefs.getInt('wallpaper') ?? 0)
        .clamp(0, NotoAppearance.wallpaperPaths.length - 1)
        .toInt();
    customWallpaper = prefs.getString('customWallpaper');
    wallpaperDarkness = (prefs.getDouble('wallpaperDarkness') ?? .25)
        .clamp(0, .8)
        .toDouble();
    wallpaperBlur = (prefs.getDouble('wallpaperBlur') ?? 0)
        .clamp(0, 16)
        .toDouble();
    widgetNoteId = prefs.getString('widgetNoteId');
    onboardingDone = prefs.getBool('onboardingDone') ?? false;
    lastBackupAt = DateTime.tryParse(prefs.getString('lastBackupAt') ?? '');
    backupNudgeDismissedAt = DateTime.tryParse(
      prefs.getString('backupNudgeDismissedAt') ?? '',
    );
    autoBackup = (prefs.getInt('autoBackup') ?? 0).clamp(0, 2).toInt();
    lastAutoBackupAt = DateTime.tryParse(
      prefs.getString('lastAutoBackupAt') ?? '',
    );
    vaultPinHash = prefs.getString('vaultPinHash');
    vaultSalt = prefs.getString('vaultSalt') ?? '';
    vaultQuestion = prefs.getString('vaultQuestion') ?? '';
    vaultAnswerHash = prefs.getString('vaultAnswerHash');
    seenTips
      ..clear()
      ..addAll(prefs.getStringList('notoSeenTips') ?? const []);
    homeShowToday = prefs.getBool('homeShowToday') ?? true;
    pureBlack = prefs.getBool('pureBlack') ?? false;
    // Quem tinha "Letras maiores" ligado continua com 15% a mais.
    uiTextSize = (prefs.getInt('uiTextSize') ??
            ((prefs.getBool('largeText') ?? false) ? 1 : 0))
        .clamp(0, uiTextScales.length - 1)
        .toInt();
    readingFont = prefs.getBool('readingFont') ?? false;
    roomyText = prefs.getBool('roomyText') ?? false;
    boldText = prefs.getBool('boldText') ?? false;
    highContrast = prefs.getBool('highContrast') ?? false;
    reduceMotion = prefs.getBool('reduceMotion') ?? false;
    plainBackground = prefs.getBool('plainBackground') ?? false;
    haptics = prefs.getBool('haptics') ?? true;
    themeTransitions = prefs.getBool('themeTransitions') ?? true;
    openingAnimation = prefs.getBool('openingAnimation') ?? true;
    cardRadius = (prefs.getInt('cardRadius') ?? 16).clamp(0, 28).toInt();
    gridColumns = (prefs.getInt('gridColumns') ?? 2).clamp(2, 3).toInt();
    previewLines = (prefs.getInt('previewLines') ?? 4).clamp(0, 8).toInt();
    cardShowFolder = prefs.getBool('cardShowFolder') ?? true;
    cardShowDate = prefs.getBool('cardShowDate') ?? true;
    cardShowTags = prefs.getBool('cardShowTags') ?? true;
    editorLineHeight = (prefs.getDouble('editorLineHeight') ?? 1.6)
        .clamp(1.2, 2.2)
        .toDouble();
    homeTitle = prefs.getString('homeTitle') ?? '';
    userName = prefs.getString('userName') ?? '';
    userAvatar = prefs.getString('userAvatar') ?? '';
    headerPhrase = prefs.getString('headerPhrase') ?? '';
    showGreeting = prefs.getBool('showGreeting') ?? true;
    glassCards = prefs.getBool('glassCards') ?? false;
    roundChecks = prefs.getBool('roundChecks') ?? false;
    cardStyle = (prefs.getInt('cardStyle') ?? 0).clamp(0, 2).toInt();
    _skin = prefs.getInt('skin') ?? 0;
    skinSchedule = prefs.getBool('skinSchedule') ?? false;
    final scheduled = prefs.getStringList('scheduledSkins');
    if (scheduled != null && scheduled.length == 3) {
      scheduledSkins = [for (final v in scheduled) int.tryParse(v) ?? 0];
    }
    widgetStyle = prefs.getInt('widgetStyle') ?? 0;
    celebrate = prefs.getBool('celebrate') ?? true;
    livingBackground = prefs.getBool('livingBackground') ?? true;
    writingFx = prefs.getBool('writingFx') ?? true;
    mascotEnabled = prefs.getBool('mascotEnabled') ?? true;
    mascotStyle = (prefs.getInt('mascotStyle') ?? 0).clamp(0, 1).toInt();
    folderEmojis.clear();
    try {
      final raw = prefs.getString('folderEmojis');
      if (raw != null) {
        folderEmojis.addAll(Map<String, String>.from(jsonDecode(raw) as Map));
      }
    } catch (_) {
      /* Emojis estragados: começa sem. */
    }
    plusAction = (prefs.getInt('plusAction') ?? 0).clamp(0, 2).toInt();
    swipeRight = (prefs.getInt('swipeRight') ?? 0).clamp(0, 4).toInt();
    swipeLeft = (prefs.getInt('swipeLeft') ?? 1).clamp(0, 4).toInt();
    compactCards = prefs.getBool('compactCards') ?? false;
    showFolderChips = prefs.getBool('showFolderChips') ?? true;
    pinnedFolders
      ..clear()
      ..addAll(prefs.getStringList('pinnedFolders') ?? const []);
    calendarOnlyDated = prefs.getBool('calendarOnlyDated') ?? false;
    vaultWrongSinceOpen = prefs.getInt('vaultWrongSinceOpen') ?? 0;
    vaultLastWrongAt = DateTime.tryParse(prefs.getString('vaultLastWrongAt') ?? '');
    newNoteColor = (prefs.getInt('newNoteColor') ?? 0)
        .clamp(0, NotoAppearance.noteColors.length - 1)
        .toInt();
    showShortcutsBar = prefs.getBool('showShortcutsBar') ?? false;
    // 2.8: Arquivadas, Lixeira, Pastas e Tags agora ficam no menu da tela
    // inicial. A barra antiga some uma vez; dá para ligar de novo nos Ajustes.
    if (prefs.getBool('menuUnificado28') != true) {
      showShortcutsBar = false;
      await prefs.setBool('menuUnificado28', true);
    }
    recentSearches
      ..clear()
      ..addAll(prefs.getStringList('recentSearches') ?? const []);
    dailyGoal = (prefs.getInt('dailyGoal') ?? 0).clamp(0, 100000).toInt();
    readActivity(_jsonOr(prefs.getString('activity')));
    askNoteFont = prefs.getBool('askNoteFont') ?? false;
    readPetNames(_jsonOr(prefs.getString('petNames')));
    petPoints.clear();
    petForms.clear();
    habits.clear();
    if (prefs.containsKey('petPoints')) {
      readPetPoints(_jsonOr(prefs.getString('petPoints')));
    } else if (activity.isNotEmpty) {
      // Quem já escrevia antes da 4.18 não começa do zero, mas também não
      // pula direto para a última forma.
      final words = activity.values.fold(0, (a, b) => a + b);
      addPetPoints(
        NotoSkin.all[NotoSkin.safeIndex(skin)].name,
        words.clamp(0, 600).toInt(),
      );
    }
    readPetForms(_jsonOr(prefs.getString('petForms')));
    readHabits(_jsonOr(prefs.getString('habits')));
    vaultBiometric = prefs.getBool('vaultBiometric') ?? false;
    readSavedSearches(_jsonOr(prefs.getString('savedSearches')));
    vaultLockSeconds = (prefs.getInt('vaultLockSeconds') ?? 30).clamp(0, 3600).toInt();
    pinnedNotificationNoteId = prefs.getString('pinnedNotificationNoteId');
    await prefs.remove('homeShowPulse');
    await prefs.remove('editor.focus');

    // Lembretes que já tocaram não ficam pendurados na nota para sempre.
    final now = DateTime.now();
    for (final note in notes) {
      if (note.reminderAt != null &&
          note.reminderRepeat == 0 &&
          note.reminderAt!.isBefore(now)) {
        note.reminderAt = null;
      }
    }
    await prefs.remove('homeShowRecents');

    // A journal written before the first debounced save can recover a new note.
    for (final key in prefs.getKeys().where(
      (key) => key.startsWith('editor.draft.'),
    )) {
      try {
        final id = key.substring('editor.draft.'.length);
        if (notes.any((note) => note.id == id)) continue;
        final draft = Map<String, dynamic>.from(
          jsonDecode(prefs.getString(key)!) as Map,
        );
        final data = Map<String, dynamic>.from(
          jsonDecode(draft['snapshot'] as String) as Map,
        );
        notes.add(
          Note(
            id: id,
            title: data['title'] as String,
            checklist: data['checklist'] as bool? ?? false,
            body: data['body'] as String,
            updatedAt:
                DateTime.tryParse(draft['at'] as String) ?? DateTime.now(),
            editor: {
              'code': data['code'] ?? [],
              'styles': data['styles'],
              'tables': data['tables'],
              'align': data['align'],
            },
          ),
        );
      } catch (_) {
        /* A damaged journal must not block opening saved notes. */
      }
    }

    // A lixeira se esvazia sozinha: notas apagadas há mais de 30 dias somem.
    final limit = now.subtract(const Duration(days: 30));
    final expired = notes
        .where((n) => n.deletedAt != null && n.deletedAt!.isBefore(limit))
        .toList();
    for (final note in expired) {
      notes.remove(note);
      histories.remove(note.id);
      _savedContent.remove(note.id);
      // Sem isso, um rascunho esquecido trazia a nota de volta.
      _forgetDraft(note.id);
    }

    loaded = true;
    notifyListeners();
    // O widget 2x2 mostra a nota escolhida (ou a mais recente) logo ao
    // abrir o app, sem precisar editar uma nota primeiro para sincronizar.
    try {
      await _syncWidget();
    } catch (_) {
      /* Widget indisponível: as notas já foram carregadas. */
    }
    // Backup automático: roda sozinho em segundo plano, sem travar a tela.
    // Se falhar, só não marca como feito — o app continua normal.
    unawaited(maybeRunAutoBackup(this));
    unawaited(
      cleanOrphanAudios(
        jsonEncode([
          for (final note in notes) note.editor['audios'],
          for (final list in histories.values)
            for (final revision in list) revision.editor['audios'],
        ]),
      ),
    );
    runDailyResets();
  }

  /// Desmarca as listas de rotina quando o dia vira.
  void runDailyResets() {
    if (!loaded) return;
    if (applyDailyResets(notes, DateTime.now())) {
      notifyListeners();
      unawaited(save());
    }
  }

  Future<void> _saveQueue = Future<void>.value();

  Future<void> save() {
    // Nunca grava antes de ler: se a leitura falhou, gravar apagaria as notas.
    if (!loaded) return Future<void>.value();
    final next = _saveQueue.then((_) => _saveNow());
    _saveQueue = next.catchError((Object _) {});
    return next;
  }

  Future<void> _saveNow() async {
    if (_skipRevisionCapture) {
      _skipRevisionCapture = false;
      _refreshSavedContent();
    } else {
      _captureRevisions();
    }

    final prefs = await SharedPreferences.getInstance();
    final notesJson = notes.map((e) => e.toJson()).toList();
    final templatesJson = templates.map((e) => e.toJson()).toList();
    final historiesJson = histories.map(
      (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
    );
    final files = _files;
    var savedToFile = false;
    if (files != null) {
      try {
        await files.write({
          'version': 1,
          'notes': notesJson,
          'templates': templatesJson,
          'histories': historiesJson,
        });
        savedToFile = true;
      } catch (_) {
        /* Se o arquivo falhar, guarda nas preferências para não perder nada. */
      }
    }
    if (savedToFile) {
      for (final key in ['notes', 'notoTemplates', 'noteHistories']) {
        if (prefs.containsKey(key)) await prefs.remove(key);
      }
    } else {
      await prefs.setString('notes', jsonEncode(notesJson));
      await prefs.setString('notoTemplates', jsonEncode(templatesJson));
      await prefs.setString('noteHistories', jsonEncode(historiesJson));
    }
    await prefs.setInt('mode', mode.index);
    await prefs.setInt('accent', accent);
    await prefs.setBool('accentCustom', accentCustom);
    await prefs.setInt('font', font);
    await prefs.setInt('defaultNoteFont', defaultNoteFont);
    await prefs.setDouble('fontSize', fontSize);
    await prefs.setInt('layoutMode', layoutMode);
    await prefs.setBool('grid', grid);
    await prefs.setInt('wallpaper', wallpaper);
    if (customWallpaper == null) {
      await prefs.remove('customWallpaper');
    } else {
      await prefs.setString('customWallpaper', customWallpaper!);
    }
    await prefs.setDouble('wallpaperDarkness', wallpaperDarkness);
    await prefs.setDouble('wallpaperBlur', wallpaperBlur);
    if (widgetNoteId == null) {
      await prefs.remove('widgetNoteId');
    } else {
      await prefs.setString('widgetNoteId', widgetNoteId!);
    }
    await prefs.setBool('onboardingDone', onboardingDone);
    for (final entry in {
      'vaultPinHash': vaultPinHash,
      'vaultAnswerHash': vaultAnswerHash,
    }.entries) {
      if (entry.value == null) {
        await prefs.remove(entry.key);
      } else {
        await prefs.setString(entry.key, entry.value!);
      }
    }
    await prefs.setString('vaultSalt', vaultSalt);
    for (final entry in {
      'lastBackupAt': lastBackupAt,
      'backupNudgeDismissedAt': backupNudgeDismissedAt,
      'lastAutoBackupAt': lastAutoBackupAt,
    }.entries) {
      if (entry.value == null) {
        await prefs.remove(entry.key);
      } else {
        await prefs.setString(entry.key, entry.value!.toIso8601String());
      }
    }
    await prefs.setInt('autoBackup', autoBackup);
    await prefs.setString('vaultQuestion', vaultQuestion);
    await prefs.setBool('homeShowToday', homeShowToday);
    await prefs.setBool('pureBlack', pureBlack);
    await prefs.setInt('uiTextSize', uiTextSize);
    await prefs.setBool('readingFont', readingFont);
    await prefs.setBool('roomyText', roomyText);
    await prefs.setBool('boldText', boldText);
    await prefs.setBool('highContrast', highContrast);
    await prefs.setBool('reduceMotion', reduceMotion);
    await prefs.setBool('plainBackground', plainBackground);
    await prefs.setBool('haptics', haptics);
    await prefs.setBool('themeTransitions', themeTransitions);
    await prefs.setBool('openingAnimation', openingAnimation);
    await prefs.setInt('cardRadius', cardRadius);
    await prefs.setInt('gridColumns', gridColumns);
    await prefs.setInt('previewLines', previewLines);
    await prefs.setBool('cardShowFolder', cardShowFolder);
    await prefs.setBool('cardShowDate', cardShowDate);
    await prefs.setBool('cardShowTags', cardShowTags);
    await prefs.setDouble('editorLineHeight', editorLineHeight);
    await prefs.setString('homeTitle', homeTitle);
    await prefs.setString('userName', userName);
    await prefs.setString('userAvatar', userAvatar);
    await prefs.setString('headerPhrase', headerPhrase);
    await prefs.setBool('showGreeting', showGreeting);
    await prefs.setBool('glassCards', glassCards);
    await prefs.setBool('roundChecks', roundChecks);
    await prefs.setInt('cardStyle', cardStyle);
    await prefs.setInt('skin', _skin);
    await prefs.setBool('skinSchedule', skinSchedule);
    await prefs.setStringList('scheduledSkins', [
      for (final v in scheduledSkins) '$v',
    ]);
    await prefs.setInt('widgetStyle', widgetStyle);
    await prefs.setBool('celebrate', celebrate);
    await prefs.setBool('livingBackground', livingBackground);
    await prefs.setBool('writingFx', writingFx);
    await prefs.setBool('mascotEnabled', mascotEnabled);
    await prefs.setInt('mascotStyle', mascotStyle);
    await prefs.setString('folderEmojis', jsonEncode(folderEmojis));
    await prefs.setInt('plusAction', plusAction);
    await prefs.setInt('swipeRight', swipeRight);
    await prefs.setInt('swipeLeft', swipeLeft);
    await prefs.setBool('compactCards', compactCards);
    await prefs.setBool('showFolderChips', showFolderChips);
    await prefs.setStringList('pinnedFolders', pinnedFolders);
    await prefs.setBool('calendarOnlyDated', calendarOnlyDated);
    await prefs.setInt('vaultWrongSinceOpen', vaultWrongSinceOpen);
    if (vaultLastWrongAt == null) {
      await prefs.remove('vaultLastWrongAt');
    } else {
      await prefs.setString('vaultLastWrongAt', vaultLastWrongAt!.toIso8601String());
    }
    await prefs.setInt('newNoteColor', newNoteColor);
    await prefs.setBool('showShortcutsBar', showShortcutsBar);
    await prefs.setStringList('recentSearches', recentSearches);
    await prefs.setInt('dailyGoal', dailyGoal);
    await prefs.setBool('askNoteFont', askNoteFont);
    await prefs.setString('petNames', jsonEncode(petNames));
    await prefs.setString('petPoints', jsonEncode(petPoints));
    await prefs.setString('petForms', jsonEncode(petForms));
    await prefs.setString('habits', jsonEncode([for (final h in habits) h.toJson()]));
    await prefs.setBool('vaultBiometric', vaultBiometric);
    await prefs.setString('activity', jsonEncode(activity));
    await prefs.setString('savedSearches', jsonEncode(savedSearches));
    await prefs.setInt('vaultLockSeconds', vaultLockSeconds);
    if (pinnedNotificationNoteId == null) {
      await prefs.remove('pinnedNotificationNoteId');
    } else {
      await prefs.setString(
        'pinnedNotificationNoteId',
        pinnedNotificationNoteId!,
      );
    }

    // Widget e notificação fixa nunca podem impedir a tela de atualizar.
    try {
      await _syncWidget();
    } catch (_) {
      /* Widget indisponível: as notas já foram gravadas. */
    }
    try {
      await _refreshPinnedNotification();
    } catch (_) {}
    notifyListeners();
  }

  static Object? _jsonOr(String? raw) {
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  /// Lê os dias escritos (das preferências ou de um backup), ignorando o que
  /// vier estragado. Com o mesmo dia nos dois, vale o maior.
  void readActivity(Object? raw) {
    if (raw is! Map) return;
    raw.forEach((key, value) {
      if (value is! num || DateTime.tryParse('$key') == null) return;
      final words = value.toInt();
      if (words >= (activity['$key'] ?? 0)) activity['$key'] = words;
    });
  }

  void readPetNames(Object? raw) {
    if (raw is! Map) return;
    raw.forEach((key, value) {
      if (value is String && value.trim().isNotEmpty) petNames['$key'] = value;
    });
  }

  void readSavedSearches(Object? raw) {
    if (raw is! List) return;
    for (final item in raw) {
      if (item is! Map || item['name'] is! String) continue;
      saveSearch(Map<String, dynamic>.from(item));
    }
  }

  /// Guarda uma busca; outra com o mesmo nome é trocada.
  void saveSearch(Map<String, dynamic> search) {
    savedSearches
      ..removeWhere((item) => item['name'] == search['name'])
      ..add(search);
  }

  void _captureRevisions() {
    for (final note in notes) {
      final previous = _savedContent[note.id];
      if (previous == null) {
        // Nota que nasceu agora; as importadas trazem a data original.
        if (DateTime.now().difference(note.createdAt).inMinutes < 5) {
          _countWriting('', note.body, note);
        }
      } else if (previous.body != note.body) {
        _countWriting(previous.body, note.body, note);
      }
      if (previous != null &&
          (previous.title != note.title ||
              previous.body != note.body ||
              jsonEncode(previous.editor) != jsonEncode(note.editor))) {
        _addRevision(
          note.id,
          NoteRevision(
            title: previous.title,
            body: previous.body,
            editor: copyEditor(previous.editor),
            savedAt: DateTime.now(),
          ),
        );
      }
    }
    _refreshSavedContent();
  }

  void _refreshSavedContent() {
    _savedContent
      ..clear()
      ..addEntries(
        notes.map(
          (note) => MapEntry(
            note.id,
            _SavedNoteContent(note.title, note.body, copyEditor(note.editor)),
          ),
        ),
      );
  }

  void _addRevision(String noteId, NoteRevision revision) {
    final list = histories.putIfAbsent(noteId, () => <NoteRevision>[]);
    if (list.isNotEmpty &&
        list.first.title == revision.title &&
        list.first.body == revision.body &&
        jsonEncode(list.first.editor) == jsonEncode(revision.editor)) {
      return;
    }
    list.insert(0, revision);
    if (list.length > 20) list.removeRange(20, list.length);
  }

  List<NoteRevision> historyFor(Note note) =>
      List.unmodifiable(histories[note.id] ?? const <NoteRevision>[]);

  Future<void> restoreRevision(Note note, NoteRevision revision) async {
    _addRevision(
      note.id,
      NoteRevision(
        title: note.title,
        body: note.body,
        editor: copyEditor(note.editor),
        savedAt: DateTime.now(),
      ),
    );
    note.title = revision.title;
    note.body = revision.body;
    note.editor = copyEditor(revision.editor);
    note.updatedAt = DateTime.now();
    _skipRevisionCapture = true;
    await save();
  }

  Future<void> clearHistory(Note note) async {
    histories.remove(note.id);
    await save();
  }

  Future<void> addTemplateFromNote(Note note, String name) async {
    templates.insert(
      0,
      NotoTemplate(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim().isEmpty ? 'Modelo' : name.trim(),
        title: note.title,
        body: note.body,
        editor: copyEditor(note.editor),
        checklist: note.checklist,
        emoji: note.emoji,
      ),
    );
    if (templates.length > 30) templates.removeRange(30, templates.length);
    await save();
  }

  Future<void> deleteTemplate(NotoTemplate template) async {
    templates.remove(template);
    await save();
  }

  Note noteFromTemplate(
    NotoTemplate template, {
    String folder = 'Geral',
    List<String> tags = const [],
    // Fonte escolhida na hora de criar (na confirmação); sem ela, vale
    // o padrão das notas novas, não a fonte do aplicativo.
    int? font,
  }) => Note(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    title: template.title,
    body: template.body,
    editor: copyEditor(template.editor),
    updatedAt: DateTime.now(),
    checklist: template.checklist,
    emoji: template.emoji,
    folder: folder,
    tags: List.of(tags),
    font: font ?? defaultNoteFont,
  );

  Future<void> _syncWidget() async {
    final active =
        notes
            .where((n) => n.deletedAt == null && !n.archived && !n.locked)
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    Note? selected;
    for (final note in active) {
      if (note.id == widgetNoteId) {
        selected = note;
        break;
      }
    }
    selected ??= active.isEmpty ? null : active.first;

    final pending = selected == null ? 0 : countPendingTasks(selected.body);
    await HomeWidget.saveWidgetData<String>(
      'note_title',
      selected == null
          ? 'Noto'
          : pending > 0
          ? '${displayTitle(selected)} · $pending a fazer'
          : displayTitle(selected),
    );
    await HomeWidget.saveWidgetData<String>(
      'note_body',
      selected == null
          ? 'Toque para criar sua primeira nota'
          : readablePreview(selected.body),
    );
    await HomeWidget.saveWidgetData<String>('note_id', selected?.id ?? '');
    await HomeWidget.updateWidget(
      name: 'NotoWidgetProvider',
      androidName: 'NotoWidgetProvider',
    );

    // Widget 2x2 de resumo: tarefas que faltam e o próximo lembrete.
    final today = buildTodaySnapshot(active);
    (Note, DateTime)? next;
    for (final note in active) {
      final at = nextReminder(note);
      if (at == null || !at.isAfter(DateTime.now())) continue;
      if (next == null || at.isBefore(next.$2)) next = (note, at);
    }
    String nextText = 'Nenhum lembrete marcado';
    if (next != null) {
      final at = next.$2;
      final now = DateTime.now();
      final sameDay =
          at.year == now.year && at.month == now.month && at.day == now.day;
      final hour =
          '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
      final when = sameDay
          ? 'Hoje $hour'
          : '${at.day.toString().padLeft(2, '0')}/${at.month.toString().padLeft(2, '0')} $hour';
      nextText = '$when · ${displayTitle(next.$1)}';
    }
    await HomeWidget.saveWidgetData<String>(
      'summary_count',
      '${today.pendingTasks}',
    );
    await HomeWidget.saveWidgetData<String>(
      'summary_label',
      today.pendingTasks == 1 ? 'tarefa a fazer' : 'tarefas a fazer',
    );
    await HomeWidget.saveWidgetData<String>('summary_next', nextText);

    // Widget "Tarefas": as primeiras que faltam, das notas fixadas e com
    // prazo mais perto primeiro.
    final ordered = [...active]
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        final ad = a.dueAt, bd = b.dueAt;
        if (ad != null && bd != null) return ad.compareTo(bd);
        if (ad != null) return -1;
        if (bd != null) return 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    final pendingTasks = <String>[];
    final taskLine = RegExp(r'^\s*(?:[-*]\s*)?\[ \]\s?(.+)$');
    for (final note in ordered) {
      for (final line in note.body.split('\n')) {
        final m = taskLine.firstMatch(line);
        if (m != null && m.group(1)!.trim().isNotEmpty) {
          pendingTasks.add('○  ${m.group(1)!.trim()}');
        }
      }
    }
    await HomeWidget.saveWidgetData<String>(
      'tasks_preview',
      pendingTasks.isEmpty
          ? 'Nada pendente.\nTudo feito! 🎉'
          : pendingTasks.take(6).join('\n'),
    );
    await HomeWidget.saveWidgetData<String>(
      'tasks_count',
      '${today.pendingTasks}',
    );

    // Widget "Hoje": avisa se a nota do dia já existe.
    final todayKey = dayKey(DateTime.now());
    await HomeWidget.saveWidgetData<String>(
      'today_note_day',
      notes.any((n) => n.deletedAt == null && n.editor['daily'] == todayKey)
          ? todayKey
          : '',
    );

    // Visual dos widgets: estilo escolhido nos Ajustes (ou seguindo a skin).
    // A cor segue a skin da nota exibida, quando ela tem uma.
    final colors = widgetColors(this, selected);
    for (final entry in colors.entries) {
      await HomeWidget.saveWidgetData<String>(entry.key, entry.value);
    }

    for (final name in const [
      'NotoWidgetProvider',
      'NotoSummaryWidgetProvider',
      'NotoTodayWidgetProvider',
      'NotoTasksWidgetProvider',
      'NotoActionsWidgetProvider',
      'NotoQuickWidgetProvider',
    ]) {
      await HomeWidget.updateWidget(name: name, androidName: name);
    }
  }

  static int reminderId(Note note) => note.id.hashCode & 0x7fffffff;
  static int _weekdayReminderId(Note note, int weekday) =>
      ((note.id.hashCode & 0x0fffffff) << 3) | weekday;

  /// Próxima vez que o lembrete toca (para repetidos, a partir de agora).
  DateTime? nextReminder(Note note, {DateTime? from}) {
    final at = note.reminderAt;
    if (at == null) return null;
    final now = from ?? DateTime.now();
    if (note.reminderRepeat == 0 || at.isAfter(now)) return at;
    var day = DateTime(now.year, now.month, now.day, at.hour, at.minute);
    for (var i = 0; i < (note.reminderRepeat == 4 ? 32 : 8); i++) {
      final candidate = day.add(Duration(days: i));
      if (!candidate.isAfter(now)) continue;
      if (reminderOccursOn(note, candidate)) return candidate;
    }
    return null;
  }

  /// Pede permissão para notificar e, uma vez, para usar horário exato.
  /// Devolve se o horário exato está liberado.
  Future<bool> _prepareNotifications() async {
    try {
      final android = notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) return false;
      final enabled = await android.areNotificationsEnabled() ?? true;
      if (!enabled) await android.requestNotificationsPermission();
      var exact = await android.canScheduleExactNotifications() ?? false;
      if (!exact && takeTip('ask-exact-alarm')) {
        await android.requestExactAlarmsPermission();
        exact = await android.canScheduleExactNotifications() ?? false;
      }
      return exact;
    } catch (_) {
      return false;
    }
  }

  Future<void> scheduleReminder(Note note, DateTime when, int repeat) async {
    await _cancelScheduled(note);
    final exact = await _prepareNotifications();
    note.reminderAt = when;
    note.reminderRepeat = repeat;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'noto_reminders',
        'Lembretes do Noto',
        channelDescription: 'Lembretes marcados nas notas',
        importance: Importance.high,
        priority: Priority.high,
        actions: reminderActions,
      ),
    );
    final title = note.locked
        ? 'Lembrete do Noto'
        : (note.title.trim().isEmpty ? 'Lembrete do Noto' : note.title.trim());
    final preview = readablePreview(note.body);
    final text = note.locked || preview.isEmpty
        ? 'Você pediu para lembrar desta nota.'
        : preview.split('\n').first;
    Future<void> schedule(int id, DateTime at, DateTimeComponents? match) =>
        notifications.zonedSchedule(
          id,
          title,
          text,
          tz.TZDateTime.from(at, tz.local),
          details,
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: match,
          payload: note.id,
        );
    try {
      if (repeat == 2) {
        for (var weekday = 1; weekday <= 5; weekday++) {
          var at = DateTime(when.year, when.month, when.day, when.hour, when.minute);
          while (at.weekday != weekday || at.isBefore(DateTime.now())) {
            at = at.add(const Duration(days: 1));
          }
          await schedule(
            _weekdayReminderId(note, weekday),
            at,
            DateTimeComponents.dayOfWeekAndTime,
          );
        }
      } else {
        await schedule(
          reminderId(note),
          when,
          switch (repeat) {
            1 => DateTimeComponents.time,
            3 => DateTimeComponents.dayOfWeekAndTime,
            4 => DateTimeComponents.dayOfMonthAndTime,
            _ => null,
          },
        );
      }
    } catch (_) {
      /* Sem notificações (ex.: testes): o lembrete fica salvo mesmo assim. */
    }
    await save();
  }

  /// Reagenda com o texto atual (ex.: ao mover para o cofre, esconde o conteúdo).
  Future<void> refreshReminder(Note note) async {
    // Nota na lixeira não avisa (um backup pode trazer nota apagada).
    if (note.deletedAt != null) return;
    final next = nextReminder(note);
    if (next == null || !next.isAfter(DateTime.now())) return;
    await scheduleReminder(note, next, note.reminderRepeat);
  }

  Future<void> _cancelScheduled(Note note) async {
    try {
      await notifications.cancel(reminderId(note));
      for (var weekday = 1; weekday <= 5; weekday++) {
        await notifications.cancel(_weekdayReminderId(note, weekday));
      }
    } catch (_) {
      /* Sem notificações nesta plataforma. */
    }
  }

  void cancelReminder(Note note) {
    if (note.reminderAt == null) return;
    note.reminderAt = null;
    note.reminderRepeat = 0;
    _cancelScheduled(note);
  }

  static const _pinnedNotificationId = 777001;

  /// Mostra (ou atualiza) a nota fixada na barra de notificações.
  Future<void> showPinnedNotification(Note note) async {
    pinnedNotificationNoteId = note.id;
    await _prepareNotifications();
    await save(); // save() publica a notificação com o texto atual.
  }

  Future<void> hidePinnedNotification() async {
    pinnedNotificationNoteId = null;
    try {
      await notifications.cancel(_pinnedNotificationId);
    } catch (_) {}
    await save();
  }

  /// Mantém a notificação fixada em dia com o texto da nota.
  Future<void> _refreshPinnedNotification() async {
    final id = pinnedNotificationNoteId;
    if (id == null) return;
    Note? note;
    for (final item in notes) {
      if (item.id == id && item.deletedAt == null) note = item;
    }
    if (note == null) {
      pinnedNotificationNoteId = null;
      try {
        await notifications.cancel(_pinnedNotificationId);
      } catch (_) {}
      return;
    }
    final text = note.locked ? 'Nota do cofre' : readablePreview(note.body);
    try {
      await notifications.show(
        _pinnedNotificationId,
        note.locked ? 'Noto' : displayTitle(note),
        text.isEmpty ? 'Toque para abrir' : text,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'noto_pinned',
            'Nota fixada',
            channelDescription: 'Nota que fica na barra de notificações',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            showWhen: false,
            styleInformation: BigTextStyleInformation(text),
          ),
        ),
        payload: note.id,
      );
    } catch (_) {}
  }

  static int _snoozeId(Note note) => (note.id.hashCode & 0x0fffffff) | 0x10000000;

  /// Adia o lembrete: toca de novo daqui a [minutes] minutos (uma vez só).
  Future<DateTime?> snoozeReminder(String noteId, int minutes) async {
    Note? note;
    for (final item in notes) {
      if (item.id == noteId && item.deletedAt == null) note = item;
    }
    if (note == null) return null;
    final at = DateTime.now().add(Duration(minutes: minutes));
    final preview = readablePreview(note.body);
    try {
      await notifications.zonedSchedule(
        _snoozeId(note),
        note.locked ? 'Lembrete do Noto' : displayTitle(note),
        note.locked || preview.isEmpty
            ? 'Você pediu para lembrar desta nota.'
            : preview.split('\n').first,
        tz.TZDateTime.from(at, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'noto_reminders',
            'Lembretes do Noto',
            channelDescription: 'Lembretes marcados nas notas',
            importance: Importance.high,
            priority: Priority.high,
            actions: reminderActions,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: note.id,
      );
    } catch (_) {
      return null;
    }
    return at;
  }

  void delete(Note note) {
    // Só desmarca o aviso: a nota guarda o horário, para o lembrete voltar
    // se ela sair da lixeira. Antes ele se perdia no "Desfazer".
    _cancelScheduled(note);
    note.deletedAt = DateTime.now();
    save();
  }

  void restore(Note note) {
    note.deletedAt = null;
    unawaited(refreshReminder(note));
    save();
  }

  /// Apaga o rascunho de emergência da nota. Sem isso, a recuperação
  /// de rascunhos na abertura do app ressuscitava nota excluída pra
  /// sempre, achando que ela tinha se perdido num fechamento.
  void _forgetDraft(String id) {
    unawaited(
      SharedPreferences.getInstance().then(
        (prefs) => prefs.remove('editor.draft.$id'),
      ),
    );
  }

  /// Alguma nota além de [except], ou versão antiga dela, usa este arquivo.
  bool fileInUse(String path, {Note? except}) {
    bool inside(Map<String, dynamic> editor) =>
        editor['drawing'] == path ||
        (editor['photos'] as List? ?? const []).contains(path);
    return notes.any(
      (note) =>
          !identical(note, except) &&
          (inside(note.editor) ||
              (histories[note.id] ?? const <NoteRevision>[])
                  .any((r) => inside(r.editor))),
    );
  }

  void emptyTrash() {
    final trashed = notes.where((n) => n.deletedAt != null).toList();
    for (final note in trashed) {
      cancelReminder(note);
      notes.remove(note);
      histories.remove(note.id);
      _savedContent.remove(note.id);
      _forgetDraft(note.id);
    }
    save();
  }

  void deleteForever(Note note) {
    cancelReminder(note);
    notes.remove(note);
    histories.remove(note.id);
    _savedContent.remove(note.id);
    _forgetDraft(note.id);
    save();
  }

  void archive(Note note) {
    note.archived = true;
    save();
  }

  void unarchive(Note note) {
    note.archived = false;
    save();
  }

  void togglePin(Note note) {
    note.pinned = !note.pinned;
    note.updatedAt = DateTime.now();
    save();
  }

  Note duplicate(Note note) {
    final copy = Note(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: note.title.trim().isEmpty ? '' : '${note.title} (cópia)',
        body: note.body,
        editor: copyEditor(note.editor),
        updatedAt: DateTime.now(),
        color: note.color,
        wallpaper: note.wallpaper,
        customWallpaper: note.customWallpaper,
        textColor: note.textColor,
        font: note.font,
        titleFont: note.titleFont,
        bodyFont: note.bodyFont,
        favorite: note.favorite,
        locked: note.locked,
        folder: note.folder,
        tags: List.of(note.tags),
        checklist: note.checklist,
        wallpaperDarkness: note.wallpaperDarkness,
        wallpaperBlur: note.wallpaperBlur,
        emoji: note.emoji,
        coverImage: note.coverImage,
        skin: note.skin,
        cardOpacity: note.cardOpacity,
        priority: note.priority,
        dueAt: note.dueAt,
      );
    notes.add(copy);
    save();
    return copy;
  }
}

/// Cores do widget da tela inicial. Com [note], usa a skin da nota
/// exibida (ou a do app, se ela não tiver uma); sem ela, a skin do app.
Map<String, String> widgetColors(AppStore store, [Note? note]) =>
    widgetColorsFor(
      style: store.widgetStyle,
      skinIndex: note?.skin ?? store.skin,
      accentIndex: store.accent,
      accentCustom: store.accentCustom,
    );
