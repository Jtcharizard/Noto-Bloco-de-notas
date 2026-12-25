import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'noto_audio.dart';
import 'noto_secrets.dart';
import 'noto_skins.dart';
import 'noto_editor.dart';
import 'noto_features.dart';
import 'noto_models.dart';
import 'noto_rich_editor.dart';
import 'noto_smart.dart';
import 'noto_store.dart';
import 'noto_update.dart';
import 'noto_tiles.dart';

class FontPickerSheet extends StatefulWidget {
  const FontPickerSheet({super.key, required this.selected});
  final int selected;

  @override
  State<FontPickerSheet> createState() => _FontPickerSheetState();
}

class _FontPickerSheetState extends State<FontPickerSheet> {
  String query = '';
  String preview = 'Minha próxima grande ideia';

  @override
  Widget build(BuildContext context) {
    final visible = List.generate(NotoAppearance.fonts.length, (i) => i)
        .where(
          (i) => NotoAppearance.fonts[i].name.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .82,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NotoSheetTitle(
                    'Fontes',
                    subtitle:
                        '${NotoAppearance.fonts.length} estilos para escolher',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Pesquisar fonte',
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Texto de exemplo',
                      hintText: 'Minha próxima grande ideia',
                    ),
                    onChanged: (value) => setState(() => preview = value),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: visible.length,
                itemBuilder: (_, position) {
                  final index = visible[position];
                  final font = NotoAppearance.fonts[index];
                  final selected = widget.selected == index;
                  return NotoListTile(
                    selected: selected,
                    title: Text(
                      font.name,
                      style: TextStyle(
                        fontFamily: font.family,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      preview.trim().isEmpty ? font.subtitle : preview,
                      style: TextStyle(fontFamily: font.family),
                    ),
                    onTap: () => Navigator.pop(context, index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WallpaperSheet extends StatelessWidget {
  const WallpaperSheet({super.key, required this.store, this.note});
  final AppStore store;
  final Note? note;

  Future<void> _pickCustom(BuildContext context) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
      maxWidth: 1800,
    );
    if (picked == null || !context.mounted) return;
    final directory = await getApplicationDocumentsDirectory();
    final saved = await File(picked.path).copy(
      '${directory.path}/noto_wallpaper_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    if (note == null) {
      store.customWallpaper = saved.path;
      store.wallpaper = 0;
    } else {
      note!.customWallpaper = saved.path;
      note!.wallpaper = 0;
    }
    await store.save();
    if (context.mounted) Navigator.pop(context);
  }

  /// Tira a foto própria e volta ao fundo padrão (sem foto). O arquivo da
  /// foto continua no aparelho: só a referência é apagada, como já acontece
  /// ao escolher "Sem foto" na grade.
  void _removeCustom(BuildContext context) {
    if (note == null) {
      store.customWallpaper = null;
      store.wallpaper = 0;
    } else {
      note!.customWallpaper = null;
      note!.wallpaper = 0;
    }
    store.save();
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final selected = note?.wallpaper ?? store.wallpaper;
    // Foto própria já escolhida (vale para o app ou para a nota): o
    // escurecer e o desfoque dos Ajustes (app) e da folha da nota valem
    // para ela também, igual aos papéis de parede prontos.
    final custom = note?.customWallpaper ?? store.customWallpaper;
    final hasCustom = custom != null && FileCache.exists(custom);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NotoSheetTitle(note == null ? 'Fundo do aplicativo' : 'Fundo da nota'),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickCustom(context),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Escolher imagem da galeria'),
                ),
              ),
              // Foto própria já escolhida: mostra a miniatura e deixa
              // remover para voltar ao padrão. Antes só dava para tirar
              // escolhendo "Sem foto" na grade, o que ninguém descobria.
              if (hasCustom) ...[
                const SizedBox(height: 12),
                NotoListTile(
                  leading: ClipRRect(
                    borderRadius: skinRadius(12),
                    child: Image.file(
                      File(custom),
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: const Text('Sua foto'),
                  subtitle: const Text('Foto da galeria como fundo'),
                  trailing: TextButton.icon(
                    onPressed: () => _removeCustom(context),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Remover'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    childAspectRatio: .78,
                  ),
                  itemCount: NotoAppearance.wallpaperPaths.length,
                  itemBuilder: (_, index) {
                    final isSelected =
                        selected == index &&
                        (note?.customWallpaper ?? store.customWallpaper) ==
                            null;
                    return GestureDetector(
                      onTap: () {
                        if (note == null) {
                          store.wallpaper = index;
                          store.customWallpaper = null;
                        } else {
                          note!.wallpaper = index;
                          note!.customWallpaper = null;
                        }
                        store.save();
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: skinRadius(18),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                border: isSelected
                                    ? Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        width: 3,
                                      )
                                    : null,
                                image: index == 0
                                    ? null
                                    : DecorationImage(
                                        image: AssetImage(
                                          NotoAppearance.wallpaperPaths[index],
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                              ),
                              child: index == 0
                                  ? const Center(
                                      child: Icon(
                                        Icons.block_rounded,
                                        size: 30,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            NotoAppearance.wallpaperNames[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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
}

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, __) {
      final items = store.notes
          .where((n) => n.archived && n.deletedAt == null && !n.locked)
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Arquivadas',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        body: items.isEmpty
            ? const NotoEmptyState(
                icon: Icons.archive_outlined,
                title: 'Nenhuma nota arquivada',
                text: 'Arquivar tira a nota da tela inicial sem apagar. '
                    'Deslize um cartão para a direita ou use o menu da nota.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox.shrink(),
                itemBuilder: (_, index) {
                  final note = items[index];
                  return NotoListTile(
                      leading: const Icon(Icons.archive_outlined),
                      title: Text(
                        displayTitle(note),
                      ),
                      subtitle: Text(note.folder),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditorPage(
                            store: store,
                            note: note,
                            isNew: false,
                          ),
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Opções',
                        onSelected: (value) {
                          final back = value == 'unarchive';
                          back ? store.unarchive(note) : store.delete(note);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 6),
                                persist: false,
                                content: Text(
                                  back
                                      ? 'De volta à tela inicial'
                                      : 'Foi para a lixeira',
                                ),
                                action: SnackBarAction(
                                  label: 'Desfazer',
                                  onPressed: () => back
                                      ? store.archive(note)
                                      : store.restore(note),
                                ),
                              ),
                            );
                        },
                        itemBuilder: (_) => [
                          notoMenuItem(value: 'unarchive', icon: Icons.unarchive_outlined, label: 'Desarquivar'),
                          notoMenuItem(value: 'trash', icon: Icons.delete_outline_rounded, label: 'Mover para a lixeira', danger: true),
                        ],
                      ),
                    );
                },
              ),
      );
    },
  );
}

String _trashSubtitle(DateTime deletedAt) {
  final left = 30 - DateTime.now().difference(deletedAt).inDays;
  final when = DateFormat('dd/MM').format(deletedAt);
  if (left <= 1) return 'Apagada em $when · some amanhã';
  return 'Apagada em $when · some em $left dias';
}

/// Mostra o que tem numa nota da lixeira, para decidir se ela volta.
Future<void> _peekTrash(BuildContext context, AppStore store, Note note) async {
  final text = note.locked ? '' : readablePreview(note.body);
  final back = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => NotoSheetBody(
      title: note.locked ? 'Nota do cofre' : displayTitle(note),
      subtitle: _trashSubtitle(note.deletedAt!),
      children: [
        NotoPanel(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * .4,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Text(
                  note.locked
                      ? 'O texto só aparece com a senha do cofre. Restaure a '
                          'nota para ela voltar para lá.'
                      : text.isEmpty
                          ? 'Nota sem texto.'
                          : text,
                  style: const TextStyle(height: 1.5),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Restaurar nota'),
          ),
        ),
      ],
    ),
  );
  if (back != true || note.deletedAt == null) return;
  store.restore(note);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      duration: Duration(seconds: 2),
      content: Text('Nota restaurada'),
    ),
  );
}

class TrashPage extends StatelessWidget {
  const TrashPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, __) {
      final items = store.notes.where((n) => n.deletedAt != null).toList()
        ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Lixeira',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          actions: [
            if (items.length > 1)
              TextButton(
                onPressed: () {
                  for (final note in items) {
                    note.deletedAt = null;
                  }
                  store.save();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(duration: const Duration(seconds: 2),
                      content: Text('${items.length} notas restauradas'),
                    ),
                  );
                },
                child: const Text('Restaurar tudo'),
              ),
            if (items.isNotEmpty)
              TextButton(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Esvaziar a lixeira?'),
                      content: Text(
                        items.length == 1
                            ? 'A nota será apagada de vez. Não dá para desfazer.'
                            : 'As ${items.length} notas serão apagadas de vez. Não dá para desfazer.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Esvaziar'),
                        ),
                      ],
                    ),
                  );
                  if (ok == true) store.emptyTrash();
                },
                child: const Text('Esvaziar'),
              ),
          ],
        ),
        body: items.isEmpty
            ? const NotoEmptyState(
                icon: Icons.delete_outline_rounded,
                title: 'A lixeira está vazia',
                text: 'O que fica aqui por mais de 30 dias é apagado sozinho.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox.shrink(),
                itemBuilder: (_, index) {
                  final note = items[index];
                  return NotoListTile(
                      title: Text(
                        note.locked
                            ? 'Nota do cofre'
                            : displayTitle(note),
                      ),
                      subtitle: Text(
                        _trashSubtitle(note.deletedAt!),
                      ),
                      onTap: () => _peekTrash(context, store, note),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'restore') store.restore(note);
                          if (value == 'delete') {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Apagar de vez?'),
                                content: const Text(
                                  'Essa nota some para sempre. Não dá para desfazer.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('Cancelar'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('Apagar'),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) store.deleteForever(note);
                          }

                        },
                        itemBuilder: (_) => [
                          notoMenuItem(value: 'restore', icon: Icons.restore_rounded, label: 'Restaurar'),
                          notoMenuItem(value: 'delete', icon: Icons.delete_forever_outlined, label: 'Apagar de vez', danger: true),
                        ],
                      ),
                    );
                },
              ),
      );
    },
  );
}

/// Monta o conteúdo do backup (.noto): notas, modelos, ajustes e imagens.
/// Usado pelo backup manual (que compartilha o arquivo) e pelo automático
/// (que grava o arquivo na pasta do app).
Future<Map<String, dynamic>> buildBackupData(
  AppStore store, {
  bool audios = true,
}) async {
  final images = <String, String>{};
  for (final note in store.notes) {
    final path = note.customWallpaper;
    if (path != null && await File(path).exists()) {
      images['note_${note.id}'] = base64Encode(await File(path).readAsBytes());
    }
    final cover = note.coverImage;
    if (cover != null && await File(cover).exists()) {
      images['cover_${note.id}'] = base64Encode(await File(cover).readAsBytes());
    }
    final drawing = note.editor['drawing'];
    if (drawing is String &&
        drawing.isNotEmpty &&
        await File(drawing).exists()) {
      images['drawing_${note.id}'] = base64Encode(
        await File(drawing).readAsBytes(),
      );
    }
    // Fotos no meio do texto e áudios: um arquivo por posição.
    for (final (i, item) in (note.editor['photos'] as List? ?? const []).indexed) {
      if (await File('$item').exists()) {
        images['photo${i}_${note.id}'] = base64Encode(await File('$item').readAsBytes());
      }
    }
    if (audios) {
      for (final (i, audio) in NoteAudio.listFrom(note.editor['audios']).indexed) {
        if (await File(audio.path).exists()) {
          images['audio${i}_${note.id}'] = base64Encode(await File(audio.path).readAsBytes());
        }
      }
    }
  }
  if (store.customWallpaper != null &&
      await File(store.customWallpaper!).exists()) {
    images['global'] = base64Encode(
      await File(store.customWallpaper!).readAsBytes(),
    );
  }

  return {
    'format': 'noto-backup',
    'version': 3,
    'createdAt': DateTime.now().toIso8601String(),
    'notes': store.notes.map((n) => n.toJson()).toList(),
    'templates': store.templates.map((t) => t.toJson()).toList(),
    'settings': {
      'mode': store.mode.index,
      'accent': store.accent,
      'accentCustom': store.accentCustom,
      'font': store.font,
      'defaultNoteFont': store.defaultNoteFont,
      'fontSize': store.fontSize,
      'grid': store.grid,
      'wallpaper': store.wallpaper,
      'wallpaperDarkness': store.wallpaperDarkness,
      'wallpaperBlur': store.wallpaperBlur,
      'widgetNoteId': store.widgetNoteId,
      'layoutMode': store.layoutMode,
      'homeShowToday': store.homeShowToday,
      'pureBlack': store.pureBlack,
      'cardRadius': store.cardRadius,
      'gridColumns': store.gridColumns,
      'previewLines': store.previewLines,
      'cardShowFolder': store.cardShowFolder,
      'cardShowDate': store.cardShowDate,
      'cardShowTags': store.cardShowTags,
      'editorLineHeight': store.editorLineHeight,
      'homeTitle': store.homeTitle,
      'userName': store.userName,
      'userAvatar': store.userAvatar,
      'headerPhrase': store.headerPhrase,
      'showGreeting': store.showGreeting,
      'glassCards': store.glassCards,
      'roundChecks': store.roundChecks,
      'cardStyle': store.cardStyle,
      'skin': store.chosenSkin,
      'skinSchedule': store.skinSchedule,
      'scheduledSkins': store.scheduledSkins,
      'widgetStyle': store.widgetStyle,
      'celebrate': store.celebrate,
      'livingBackground': store.livingBackground,
      'writingFx': store.writingFx,
      'mascotEnabled': store.mascotEnabled,
      'mascotStyle': store.mascotStyle,
      'folderEmojis': store.folderEmojis,
      'plusAction': store.plusAction,
      'swipeRight': store.swipeRight,
      'swipeLeft': store.swipeLeft,
      'compactCards': store.compactCards,
      'calendarOnlyDated': store.calendarOnlyDated,
      'autoBackup': store.autoBackup,
      'uiTextSize': store.uiTextSize,
      'readingFont': store.readingFont,
      'roomyText': store.roomyText,
      'boldText': store.boldText,
      'highContrast': store.highContrast,
      'reduceMotion': store.reduceMotion,
      'plainBackground': store.plainBackground,
      'haptics': store.haptics,
      'themeTransitions': store.themeTransitions,
      'openingAnimation': store.openingAnimation,
      'newNoteColor': store.newNoteColor,
      'dailyGoal': store.dailyGoal,
      'askNoteFont': store.askNoteFont,
      'petNames': store.petNames,
      'petPoints': store.petPoints,
      'petForms': store.petForms,
      'habits': [for (final habit in store.habits) habit.toJson()],
      'activity': store.activity,
      'savedSearches': store.savedSearches,
      'showShortcutsBar': store.showShortcutsBar,
      // Só o resumo da senha, nunca a senha: o cofre continua funcionando
      // ao restaurar em outro celular.
      'vaultPinHash': store.vaultPinHash,
      'vaultSalt': store.vaultSalt,
      'vaultQuestion': store.vaultQuestion,
      'vaultAnswerHash': store.vaultAnswerHash,
      'vaultLockSeconds': store.vaultLockSeconds,
    },
    'images': images,
  };
}

Future<void> exportBackup(BuildContext context, AppStore store) async {
  final data = await buildBackupData(store);
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}/Noto-backup-${DateFormat('yyyy-MM-dd').format(DateTime.now())}.noto',
  );
  await file.writeAsString(jsonEncode(data));
  final result = await Share.shareXFiles(
    [XFile(file.path)],
    text: 'Backup completo do Noto',
  );
  if (result.status != ShareResultStatus.dismissed) {
    store.lastBackupAt = DateTime.now();
    await store.save();
  }
}

/// Backup automático: grava o backup num arquivo dentro da pasta do app
/// (não abre o compartilhamento, para não interromper ninguém) e mantém
/// só os 5 mais recentes. Devolve true quando conseguiu gravar.
/// O backup manual não grava em pasta nenhuma (só compartilha o arquivo),
/// então os automáticos vivem na pasta própria `noto-backups`.
Future<bool> runAutoBackup(AppStore store) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final backups = Directory('${dir.path}/noto-backups');
    if (!await backups.exists()) await backups.create(recursive: true);
    final stamp = DateFormat('yyyy-MM-dd-HHmm').format(DateTime.now());
    final file = File('${backups.path}/Noto-backup-auto-$stamp.noto');
    // Sem os áudios: eles já estão nesta mesma pasta do app, e cinco cópias
    // de cada gravação lotariam o aparelho.
    await file.writeAsString(
      jsonEncode(await buildBackupData(store, audios: false)),
    );
    // Mantém só os 5 backups automáticos mais recentes.
    final autos = (await backups.list().toList())
        .whereType<File>()
        .where(
          (f) => f.path.split('/').last.startsWith('Noto-backup-auto-'),
        )
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
    for (final old in autos.skip(5)) {
      try {
        await old.delete();
      } catch (_) {}
    }
    store.lastAutoBackupAt = DateTime.now();
    store.lastBackupAt = DateTime.now();
    await store.save();
    return true;
  } catch (_) {
    return false;
  }
}

/// Roda o backup automático se estiver ligado e já passou o intervalo.
/// Nunca joga erro para quem chamou: se falhar, tenta de novo na
/// próxima abertura do app.
Future<void> maybeRunAutoBackup(AppStore store) async {
  if (!store.autoBackupDue) return;
  await runAutoBackup(store);
}

Future<Map<String, dynamic>> _restoreAudio(
  NoteAudio audio,
  Object? encoded,
  String path,
) async {
  if (encoded is! String) return audio.toJson();
  await File(path).writeAsBytes(base64Decode(encoded));
  return NoteAudio(path: path, ms: audio.ms, name: audio.name).toJson();
}

Future<void> importBackup(BuildContext context, AppStore store) async {
  final picked = await FilePicker.platform.pickFiles(
    type: FileType.any,
    allowMultiple: false,
  );
  final path = picked?.files.single.path;
  if (path == null || !context.mounted) return;

  try {
    final data =
        jsonDecode(await File(path).readAsString()) as Map<String, dynamic>;
    if (data['format'] != 'noto-backup') throw const FormatException();
    // Um item danificado não derruba a importação inteira: cada nota e
    // cada modelo é lido sozinho; o quebrado é pulado e contado, e o
    // resto entra normal. Só o arquivo todo inválido cai no erro lá
    // embaixo ("não é um backup do Noto").
    final notes = <Note>[];
    var skippedNotes = 0;
    for (final e in (data['notes'] as List)) {
      try {
        notes.add(Note.fromJson(Map<String, dynamic>.from(e)));
      } catch (_) {
        skippedNotes++;
      }
    }
    final images = Map<String, dynamic>.from(data['images'] ?? {});
    final settings = Map<String, dynamic>.from(data['settings'] ?? {});
    final dir = await getApplicationDocumentsDirectory();

    for (final note in notes) {
      // A imagem de uma nota também pode estar danificada: pula só ela.
      try {
        final encoded = images['note_${note.id}'];
        if (encoded != null) {
          final file = File('${dir.path}/restored_${note.id}.jpg');
          await file.writeAsBytes(base64Decode(encoded));
          note.customWallpaper = file.path;
        }
        final cover = images['cover_${note.id}'];
        if (cover != null) {
          final file = File('${dir.path}/restored_cover_${note.id}.jpg');
          await file.writeAsBytes(base64Decode(cover));
          note.coverImage = file.path;
        }
        final drawing = images['drawing_${note.id}'];
        if (drawing != null) {
          final file = File('${dir.path}/restored_drawing_${note.id}.png');
          await file.writeAsBytes(base64Decode(drawing));
          note.editor['drawing'] = file.path;
        }
        final photos = note.editor['photos'];
        if (photos is List) {
          for (var i = 0; i < photos.length; i++) {
            final photo = images['photo${i}_${note.id}'];
            if (photo == null) continue;
            final file = File('${dir.path}/restored_photo${i}_${note.id}.jpg');
            await file.writeAsBytes(base64Decode(photo));
            photos[i] = file.path;
          }
        }
        final audios = NoteAudio.listFrom(note.editor['audios']);
        if (audios.isNotEmpty) {
          await Directory('${dir.path}/audios').create(recursive: true);
          note.editor['audios'] = [
            for (final (i, audio) in audios.indexed)
              await _restoreAudio(audio, images['audio${i}_${note.id}'],
                  '${dir.path}/audios/restored_${i}_${note.id}.m4a'),
          ];
        }
      } catch (_) {
        /* Imagem danificada: a nota entra sem ela. */
      }
    }
    List<NotoTemplate>? templates;
    var skippedTemplates = 0;
    if (data['templates'] is List) {
      templates = <NotoTemplate>[];
      for (final e in data['templates'] as List) {
        try {
          templates.add(NotoTemplate.fromJson(Map<String, dynamic>.from(e)));
        } catch (_) {
          skippedTemplates++;
        }
      }
    }
    final skippedTotal = skippedNotes + skippedTemplates;

    if (!context.mounted) return;
    final currentCount = store.notes.where((n) => n.deletedAt == null).length;
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restaurar este backup?'),
        content: Text(
          'O backup tem ${notes.length} ${notes.length == 1 ? 'nota' : 'notas'}. '
          'Você tem $currentCount no app agora.'
          '${skippedTotal > 0 ? '\n$skippedTotal ${skippedTotal == 1 ? 'item danificado foi ignorado' : 'itens danificados foram ignorados'}.' : ''}\n\n'
          '"Juntar" mantém as suas e adiciona as do backup (a versão mais nova '
          'de cada nota vale). "Substituir" troca tudo pelo backup, inclusive '
          'os ajustes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'replace'),
            child: const Text('Substituir'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, 'merge'),
            child: const Text('Juntar'),
          ),
        ],
      ),
    );
    if (choice == null) return;

    if (choice == 'merge') {
      final byId = {for (final note in store.notes) note.id: note};
      var added = 0;
      var updated = 0;
      for (final note in notes) {
        final current = byId[note.id];
        if (current == null) {
          store.notes.add(note);
          added++;
        } else if (note.updatedAt.isAfter(current.updatedAt)) {
          store.notes[store.notes.indexOf(current)] = note;
          updated++;
        }
      }
      for (final template in templates ?? const <NotoTemplate>[]) {
        if (!store.templates.any((t) => t.id == template.id)) {
          store.templates.add(template);
        }
      }
      // Notas do cofre vindas do backup precisam de um cofre para abrir.
      if (!store.hasVault && settings['vaultPinHash'] is String) {
        store.vaultPinHash = settings['vaultPinHash'] as String;
        store.vaultSalt = settings['vaultSalt']?.toString() ?? '';
        store.vaultQuestion = settings['vaultQuestion']?.toString() ?? '';
        store.vaultAnswerHash = settings['vaultAnswerHash']?.toString();
      }
      FileCache.clear();
      await store.save();
      for (final note in store.notes.where((n) => n.reminderAt != null)) {
        await store.refreshReminder(note);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(duration: const Duration(seconds: 2),
            content: Text(
              '${added + updated == 0
                  ? 'Nada novo: você já tinha tudo deste backup'
                  : '$added ${added == 1 ? 'nota adicionada' : 'notas adicionadas'}'
                        '${updated > 0 ? ', $updated ${updated == 1 ? 'atualizada' : 'atualizadas'}' : ''}'}'
              '${skippedTotal > 0 ? '. $skippedTotal ${skippedTotal == 1 ? 'item danificado ignorado' : 'itens danificados ignorados'}' : ''}.',
            ),
          ),
        );
      }
      return;
    }

    store.notes
      ..clear()
      ..addAll(notes);
    if (templates != null) {
      store.templates
        ..clear()
        ..addAll(templates);
    }
    T pick<T>(String key, T fallback) =>
        settings[key] is T ? settings[key] as T : fallback;
    store.layoutMode = pick<num>('layoutMode', store.layoutMode).toInt().clamp(0, 2).toInt();
    store.homeShowToday = pick('homeShowToday', store.homeShowToday);
    store.pureBlack = pick('pureBlack', store.pureBlack);
    store.cardRadius = pick<num>('cardRadius', store.cardRadius).toInt().clamp(0, 28).toInt();
    store.gridColumns = pick<num>('gridColumns', store.gridColumns).toInt().clamp(2, 3).toInt();
    store.previewLines = pick<num>('previewLines', store.previewLines).toInt().clamp(0, 8).toInt();
    store.cardShowFolder = pick('cardShowFolder', store.cardShowFolder);
    store.cardShowDate = pick('cardShowDate', store.cardShowDate);
    store.cardShowTags = pick('cardShowTags', store.cardShowTags);
    store.editorLineHeight = pick<num>('editorLineHeight', store.editorLineHeight)
        .toDouble()
        .clamp(1.2, 2.2)
        .toDouble();
    store.homeTitle = pick('homeTitle', store.homeTitle);
    store.userName = pick('userName', store.userName);
    store.userAvatar = pick('userAvatar', store.userAvatar);
    store.headerPhrase = pick('headerPhrase', store.headerPhrase);
    store.showGreeting = pick('showGreeting', store.showGreeting);
    store.glassCards = pick('glassCards', store.glassCards);
    store.roundChecks = pick('roundChecks', store.roundChecks);
    store.cardStyle = pick<num>('cardStyle', store.cardStyle).toInt().clamp(0, 2).toInt();
    store.chosenSkin = pick<num>('skin', store.chosenSkin).toInt();
    store.skinSchedule = pick<bool>('skinSchedule', store.skinSchedule);
    final scheduledSkins = settings['scheduledSkins'];
    if (scheduledSkins is List && scheduledSkins.length == 3) {
      store.scheduledSkins = [
        for (final v in scheduledSkins) v is num ? v.toInt() : 0,
      ];
    }
    store.widgetStyle = pick<num>('widgetStyle', store.widgetStyle).toInt();
    store.celebrate = pick('celebrate', store.celebrate);
    store.dailyGoal =
        pick<num>('dailyGoal', store.dailyGoal).toInt().clamp(0, 100000).toInt();
    store.readActivity(settings['activity']);
    store.askNoteFont = pick('askNoteFont', store.askNoteFont);
    store.readPetNames(settings['petNames']);
    store.readPetPoints(settings['petPoints']);
    store.readPetForms(settings['petForms']);
    store.readHabits(settings['habits']);
    store.readSavedSearches(settings['savedSearches']);
    store.livingBackground = pick('livingBackground', store.livingBackground);
    store.writingFx = pick('writingFx', store.writingFx);
    store.mascotEnabled = pick('mascotEnabled', store.mascotEnabled);
    store.mascotStyle = pick<num>('mascotStyle', store.mascotStyle)
        .toInt()
        .clamp(0, 1)
        .toInt();
    final emojis = settings['folderEmojis'];
    if (emojis is Map) {
      store.folderEmojis
        ..clear()
        ..addAll(emojis.map((k, v) => MapEntry('$k', '$v')));
    }
    store.plusAction = pick<num>('plusAction', store.plusAction).toInt().clamp(0, 2).toInt();
    store.accentCustom = pick('accentCustom', store.accentCustom);
    store.swipeRight =
        pick<num>('swipeRight', store.swipeRight).toInt().clamp(0, 4).toInt();
    store.swipeLeft =
        pick<num>('swipeLeft', store.swipeLeft).toInt().clamp(0, 4).toInt();
    store.compactCards = pick('compactCards', store.compactCards);
    store.calendarOnlyDated =
        pick('calendarOnlyDated', store.calendarOnlyDated);
    store.autoBackup =
        pick<num>('autoBackup', store.autoBackup).toInt().clamp(0, 2).toInt();
    store.uiTextSize = pick<num>('uiTextSize', store.uiTextSize)
        .toInt()
        .clamp(0, AppStore.uiTextScales.length - 1)
        .toInt();
    store.readingFont = pick('readingFont', store.readingFont);
    store.roomyText = pick('roomyText', store.roomyText);
    store.boldText = pick('boldText', store.boldText);
    store.highContrast = pick('highContrast', store.highContrast);
    store.reduceMotion = pick('reduceMotion', store.reduceMotion);
    store.plainBackground = pick('plainBackground', store.plainBackground);
    store.haptics = pick('haptics', store.haptics);
    store.themeTransitions = pick('themeTransitions', store.themeTransitions);
    store.openingAnimation = pick('openingAnimation', store.openingAnimation);
    store.newNoteColor = pick<num>('newNoteColor', store.newNoteColor)
        .toInt()
        .clamp(0, NotoAppearance.noteColors.length - 1)
        .toInt();
    store.showShortcutsBar = pick('showShortcutsBar', store.showShortcutsBar);
    if (settings['vaultPinHash'] is String) {
      store.vaultPinHash = settings['vaultPinHash'] as String;
      store.vaultSalt = pick('vaultSalt', store.vaultSalt);
      store.vaultQuestion = pick('vaultQuestion', store.vaultQuestion);
      store.vaultAnswerHash = settings['vaultAnswerHash']?.toString();
      store.vaultLockSeconds =
          pick<num>('vaultLockSeconds', store.vaultLockSeconds).toInt();
    }
    store.mode =
        ThemeMode.values[((settings['mode'] as num?)?.toInt() ?? 0).clamp(
          0,
          ThemeMode.values.length - 1,
        )];
    store.accent = ((settings['accent'] as num?)?.toInt() ?? 0).clamp(
      0,
      NotoAppearance.accents.length - 1,
    );
    store.font = ((settings['font'] as num?)?.toInt() ?? 0).clamp(
      0,
      NotoAppearance.fonts.length - 1,
    );
    // Backup antigo não tem esse ajuste: começa seguindo a fonte do app.
    store.defaultNoteFont =
        ((settings['defaultNoteFont'] as num?)?.toInt() ?? store.font).clamp(
          0,
          NotoAppearance.fonts.length - 1,
        );
    store.fontSize = ((settings['fontSize'] as num?)?.toDouble() ?? 17).clamp(
      14,
      26,
    );
    store.grid = settings['grid'] ?? true;
    store.wallpaper = ((settings['wallpaper'] as num?)?.toInt() ?? 0).clamp(
      0,
      NotoAppearance.wallpaperPaths.length - 1,
    );
    store.wallpaperDarkness =
        ((settings['wallpaperDarkness'] as num?)?.toDouble() ?? .25).clamp(
          0,
          .8,
        );
    store.wallpaperBlur = ((settings['wallpaperBlur'] as num?)?.toDouble() ?? 0)
        .clamp(0, 16);
    store.widgetNoteId = settings['widgetNoteId'];
    store.customWallpaper = null;
    if (images['global'] != null) {
      final file = File('${dir.path}/restored_global.jpg');
      await file.writeAsBytes(base64Decode(images['global']));
      store.customWallpaper = file.path;
    }
    FileCache.clear();
    await store.save();
    // Os lembretes do backup precisam ser marcados de novo neste aparelho.
    for (final note in store.notes.where((n) => n.reminderAt != null)) {
      await store.refreshReminder(note);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text('${notes.length == 1 ? '1 nota restaurada' : '${notes.length} notas restauradas'}${skippedTotal > 0 ? '. $skippedTotal ${skippedTotal == 1 ? 'item danificado ignorado' : 'itens danificados ignorados'}' : ''}.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(duration: Duration(seconds: 2),
          content: Text('Esse arquivo não é um backup do Noto.'),
        ),
      );
    }
  }
}

void showAboutNoto(BuildContext context, AppStore store) => showAboutDialog(
  context: context,
  applicationName: 'Noto',
  // Manter igual à versão do pubspec.yaml (o número antes do +).
  applicationVersion: notoAppVersion,
  applicationIcon: SecretIcon(
    onFound: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => PetReunionPage(store: store)),
    ),
    child: ClipRRect(
      borderRadius: skinRadius(18),
      child: Image.asset('assets/noto_mark.png', width: 68, height: 68),
    ),
  ),
  children: const [
    Text('Um bloco de notas simples, offline e do seu jeito.'),
    SizedBox(height: 12),
    Text(
      'Ilustrações do tutorial e avatares: Fluent Emoji, da Microsoft, licença MIT. '
      'Fotos de fundo: Wikimedia Commons, em domínio público ou CC0.',
      style: TextStyle(fontSize: 12.5),
    ),
  ],
);

/// Exporta todas as notas (fora do cofre e da lixeira) num único arquivo Markdown.
Future<void> exportAllNotes(AppStore store, {String? onlyFolder}) async {
  bool inFolder(Note note) =>
      onlyFolder == null ||
      note.folder == onlyFolder ||
      note.folder.startsWith('$onlyFolder/');
  final notes = store.notes
      .where((n) => n.deletedAt == null && !n.locked && inFolder(n))
      .toList()
    ..sort((a, b) {
      final folder = a.folder.toLowerCase().compareTo(b.folder.toLowerCase());
      return folder != 0 ? folder : b.updatedAt.compareTo(a.updatedAt);
    });
  final buffer = StringBuffer()
    ..writeln(
      onlyFolder == null ? '# Minhas notas do Noto' : '# Pasta $onlyFolder',
    )
    ..writeln()
    ..writeln(
      'Exportado em ${DateFormat("dd/MM/yyyy 'às' HH:mm").format(DateTime.now())} · ${notes.length} notas',
    );
  String? folder;
  for (final note in notes) {
    if (note.folder != folder) {
      folder = note.folder;
      buffer
        ..writeln()
        ..writeln('---')
        ..writeln()
        ..writeln('# 📁 $folder');
    }
    buffer
      ..writeln()
      ..writeln('## ${displayTitle(note)}')
      ..writeln();
    final meta = [
      if (note.archived) 'arquivada',
      if (note.tags.isNotEmpty) note.tags.map((t) => '#$t').join(' '),
      'editada em ${DateFormat('dd/MM/yyyy').format(note.updatedAt)}',
    ];
    buffer
      ..writeln('_${meta.join(' · ')}_')
      ..writeln();
    final bodyText = stripPhotoMarkers(note.body).trim();
    if (bodyText.isNotEmpty) buffer.writeln(bodyText);
    for (final table in (note.editor['tables'] as List?) ?? const []) {
      buffer
        ..writeln()
        ..writeln(
          NotoTable.fromJson(Map<String, dynamic>.from(table as Map)).markdown,
        );
    }
    for (final code in (note.editor['code'] as List?) ?? const []) {
      final data = Map<String, dynamic>.from(code as Map);
      buffer
        ..writeln()
        ..writeln('```${data['language'] ?? ''}')
        ..writeln(data['text'] ?? '')
        ..writeln('```');
    }
  }
  final dir = await getTemporaryDirectory();
  final name = onlyFolder == null
      ? 'todas-as-notas'
      : 'pasta-${onlyFolder.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-')}';
  final file = File(
    '${dir.path}/Noto-$name-${DateFormat('yyyy-MM-dd').format(DateTime.now())}.md',
  );
  await file.writeAsString(buffer.toString());
  await Share.shareXFiles([XFile(file.path)], text: 'Minhas notas do Noto');
}

/// Importa vários arquivos .txt ou .md de uma vez, cada um vira uma nota.
Future<void> importTextFiles(BuildContext context, AppStore store) async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['txt', 'md', 'markdown', 'json'],
    allowMultiple: true,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return;
  var count = 0;
  var keep = 0;
  for (final file in result.files) {
    try {
      final content = file.bytes != null
          ? utf8.decode(file.bytes!, allowMalformed: true)
          : await File(file.path!).readAsString();
      // Notas do Google Keep (Google Takeout): um .json por nota.
      if (file.name.toLowerCase().endsWith('.json')) {
        final data = jsonDecode(content);
        if (data is! Map) continue;
        final note = noteFromKeepJson(
          Map<String, dynamic>.from(data),
          id: '${DateTime.now().microsecondsSinceEpoch}$count',
          font: store.defaultNoteFont,
        );
        if (note == null) continue;
        store.notes.add(note);
        keep++;
        count++;
        continue;
      }
      var title = file.name.replaceFirst(
        RegExp(r'\.(txt|md|markdown)$', caseSensitive: false),
        '',
      );
      var body = content;
      final lines = content.split('\n');
      if (lines.isNotEmpty && lines.first.trim().startsWith('# ')) {
        title = lines.first.trim().substring(2).trim();
        body = lines.skip(1).join('\n').trimLeft();
      }
      store.notes.add(
        Note(
          id: '${DateTime.now().microsecondsSinceEpoch}$count',
          title: title,
          body: body,
          updatedAt: DateTime.now(),
          folder: 'Importadas',
          font: store.defaultNoteFont,
          checklist: hasTaskLines(body),
        ),
      );
      count++;
    } catch (_) {
      /* Arquivo ilegível: pula e segue com os outros. */
    }
  }
  await store.save();
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(duration: const Duration(seconds: 2),
        content: Text(
          count == 0
              ? 'Não consegui ler esses arquivos.'
              : keep == count
              ? (count == 1
                    ? '1 nota do Google Keep importada'
                    : '$count notas do Google Keep importadas')
              : count == 1
              ? '1 nota importada'
              : '$count notas importadas',
        ),
      ),
    );
  }
}
