import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'noto_skins.dart';
import 'noto_evolution.dart';
import 'noto_features.dart';
import 'noto_gallery.dart';
import 'noto_models.dart';
import 'noto_library.dart';
import 'noto_mascot.dart';
import 'noto_pet_names.dart';
import 'noto_pets.dart';
import 'noto_store.dart';
import 'noto_theme.dart';
import 'noto_tiles.dart';
import 'noto_tutorial.dart';

/// Uma saudação sorteada: o começo, o fim e a frase de baixo.
/// O nome entra entre o começo e o fim: "Bom dia, " + "Juan" + "!"
/// vira "Bom dia, Juan!". Frases neutras, 8 para cada período do dia,
/// sem referências pessoais: é um app de produção.
class NotoGreeting {
  const NotoGreeting(this.before, this.after, this.sub);

  final String before;
  final String after;
  final String sub;

  /// Frase pronta com o nome (ou sem ele, quando o nome está vazio).
  String line(String name) {
    final clean = name.trim();
    if (clean.isEmpty) {
      // Sem nome, tira a vírgula que sobraria ("Bom dia, !").
      final head = before.replaceFirst(RegExp(r',\s*$'), '');
      return '$head$after';
    }
    return '$before$clean$after';
  }

  static const morning = [
    NotoGreeting('Bom dia, ', '!', 'Café passado e ideias no papel?'),
    NotoGreeting('Oi, ', '. Bom dia!', 'Que nota nasce hoje?'),
    NotoGreeting('Bom dia, ', '!', 'Começa o dia organizando o que importa.'),
    NotoGreeting(
      'E aí, ',
      ', bom dia!',
      'Bora tirar uma ideia da cabeça pro Noto?',
    ),
    NotoGreeting('Bom dia, ', '!', 'Dia novo, nota nova.'),
    NotoGreeting('Oi, ', '!', 'Já anotou a primeira ideia do dia?'),
    NotoGreeting(
      'Bom dia, ',
      '.',
      'Um bom dia começa com a lista pronta.',
    ),
    NotoGreeting('Bom dia, ', '!', 'Hoje tem espaço pra uma ideia nova.'),
  ];

  static const afternoon = [
    NotoGreeting('Boa tarde, ', '!', 'Metade do dia já foi — e as ideias?'),
    NotoGreeting('Oi, ', ', boa tarde!', 'Pausa pra anotar alguma coisa?'),
    NotoGreeting(
      'Boa tarde, ',
      '.',
      'Hora boa pra revisar as notas de estudos.',
    ),
    NotoGreeting('E aí, ', '!', 'A tarde rende mais com tudo anotado.'),
    NotoGreeting(
      'Boa tarde, ',
      '!',
      'Alguma coisa pra guardar antes que escape?',
    ),
    NotoGreeting('Oi, ', '!', 'Meio do dia: bom momento pra organizar.'),
    NotoGreeting('Boa tarde, ', '.', 'Uma nota de cada vez, tu chega lá.'),
    NotoGreeting(
      'Oi, ',
      '!',
      'Anota agora, agradece depois.',
    ),
  ];

  static const evening = [
    NotoGreeting('Boa noite, ', '!', 'Hora de organizar o dia de amanhã.'),
    NotoGreeting('Oi, ', ', boa noite!', 'Alguma ideia antes de dormir?'),
    NotoGreeting(
      'Boa noite, ',
      '.',
      'Que tal fechar o dia com tudo anotado?',
    ),
    NotoGreeting('E aí, ', '!', 'Fim do dia é hora de revisar e guardar.'),
    NotoGreeting(
        'Boa noite, ', '!', 'Amanhã começa com a lista de hoje pronta.'),
    NotoGreeting('Oi, ', '!', 'Última nota do dia?'),
    NotoGreeting('Boa noite, ', '.', 'Descansa — as notas guardam o resto.'),
    NotoGreeting(
      'Boa noite, ',
      '!',
      'Cuidado: ideia boa aparece bem na hora de dormir.',
    ),
  ];

  static const night = [
    NotoGreeting(
      'Ainda acordado, ',
      '?',
      'Madrugada é fábrica de ideia boa.',
    ),
    NotoGreeting('Oi, ', '... de madrugada?', 'Anota e vai dormir, vai.'),
    NotoGreeting('E aí, ', ', insone?', 'Pelo menos a ideia não escapa.'),
    NotoGreeting(
      'Madrugada boa, ',
      '.',
      'Silêncio, café frio e uma nota nova.',
    ),
    NotoGreeting(
      'Psst, ',
      '...',
      'Ideia de madrugada também vale.',
    ),
    NotoGreeting(
      'Oi, ',
      '!',
      'Anota rápido e volta pro sono.',
    ),
    NotoGreeting('Ainda por aqui, ', '?', 'O modo noturno agradece.'),
    NotoGreeting(
      'Boa madrugada, ',
      '.',
      'Se o sono não vem, que venha uma nota boa.',
    ),
  ];

  /// Sorteia uma frase do período atual: manhã (5h–12h), tarde (12h–18h),
  /// noite (18h–0h) ou madrugada (0h–5h). Mesmos cortes do protótipo.
  static NotoGreeting pick([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    final pool = hour >= 5 && hour < 12
        ? morning
        : hour >= 12 && hour < 18
            ? afternoon
            : hour >= 18
                ? evening
                : night;
    return pool[Random().nextInt(pool.length)];
  }
}

/// As 7 ordens da grade, na mesma ordem do menu antigo da tela inicial.
/// O número é o mesmo que a tela inicial já salva em 'notoSortOrder'.
const sortOrderOptions = [
  (0, 'Editadas por último'),
  (1, 'Editadas há mais tempo'),
  (4, 'Criadas por último'),
  (5, 'Criadas há mais tempo'),
  (6, 'Prazo mais próximo'),
  (2, 'Título A–Z'),
  (3, 'Título Z–A'),
];

String sortOrderLabel(int value) {
  for (final option in sortOrderOptions) {
    if (option.$1 == value) return option.$2;
  }
  return sortOrderOptions.first.$2;
}

/// Folha inferior para escolher a ordem das notas, com check na atual.
/// Usada tanto pelo menu ⋯ da tela inicial quanto pelos Ajustes.
Future<int?> pickSortOrderSheet(BuildContext context, int current) =>
    showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
        title: 'Ordenar notas por',
        children: [
          for (final option in sortOrderOptions)
            NotoRadioTile<int>(
              value: option.$1,
              groupValue: current,
              title: Text(option.$2),
              onChanged: (value) => Navigator.pop(sheetContext, value),
            ),
        ],
      ),
    );

/// Um assunto dos Ajustes: o cartão na tela principal e os itens de dentro.
class SettingsGroup {
  const SettingsGroup(this.title, this.summary, this.icon, this.items);
  final String title;
  final String summary;
  final IconData icon;
  final List<Widget> Function(BuildContext context) items;
}

/// Texto por onde a busca dos Ajustes acha um item ('' = não entra).
String settingLabel(Widget item) {
  String read(Widget? w) => w is Text ? w.data ?? '' : '';
  return switch (item) {
    NotoTile() => '${item.title} ${item.subtitle ?? ''}',
    NotoSwitchTile() => '${read(item.title)} ${read(item.subtitle)}',
    _ => '',
  };
}

/// Tela de um assunto.
class SettingsGroupPage extends StatelessWidget {
  const SettingsGroupPage({super.key, required this.store, required this.group});
  final AppStore store;
  final SettingsGroup group;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(group.title)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: group.items(context),
          ),
        ),
      );
}

/// Tela principal dos Ajustes: tema em uso, busca e os assuntos.
class _SettingsHome extends StatefulWidget {
  const _SettingsHome({required this.page});
  final SettingsPage page;

  @override
  State<_SettingsHome> createState() => _SettingsHomeState();
}

class _SettingsHomeState extends State<_SettingsHome> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final store = page.store;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final wanted = foldForSearch(query.trim());
        final skin = NotoSkin.all[NotoSkin.safeIndex(store.skin)];
        final found = <Widget>[
          if (wanted.isNotEmpty) ...[
            if ('tema temas skin aparencia escuro claro'.contains(wanted))
              NotoTile(
                icon: Icons.palette_outlined,
                title: 'Tema do app',
                subtitle: '${skin.name}. Toque para ver todos',
                onTap: () => page._openGallery(context),
              ),
            for (final group in page.groups)
              for (final item in group.items(context))
                if (foldForSearch(settingLabel(item)).contains(wanted)) item,
          ],
        ];
        return Scaffold(
          appBar: AppBar(title: const Text('Ajustes')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              TextField(
                decoration: notoSearchDecoration(
                  context,
                  hint: 'Buscar nos ajustes',
                  prefix: const Icon(Icons.search_rounded),
                ),
                onChanged: (value) => setState(() => query = value),
              ),
              const SizedBox(height: 12),
              if (wanted.isEmpty) ...[
                ThemeBanner(
                  skin: skin,
                  petName: store.petNameOf(skin),
                  petStage: store.petStageOf(skin),
                ),
                const SizedBox(height: 10),
                for (final group in page.groups)
                  NotoTile(
                    icon: group.icon,
                    title: group.title,
                    subtitle: group.summary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SettingsGroupPage(store: store, group: group),
                      ),
                    ),
                  ),
              ] else if (found.isEmpty)
                const NotoEmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Nada com esse nome',
                  text: 'Tente outra palavra, como "letra", "backup" ou "pet".',
                )
              else
                ...found,
            ],
          ),
        );
      },
    );
  }
}

class SettingsPage extends StatelessWidget {
  SettingsPage({
    super.key,
    required this.store,
  });

  final AppStore store;

  String _autoBackupLabel() {
    final when = store.autoBackup == 0
        ? 'Desligado'
        : store.autoBackup == 1
            ? 'Todo dia'
            : 'Toda semana';
    final last = store.lastAutoBackupAt == null
        ? 'Último backup automático: nunca'
        : 'Último backup automático: '
            '${DateFormat('dd/MM/yyyy HH:mm').format(store.lastAutoBackupAt!)}';
    return '$when · $last';
  }

  Future<void> _pickAutoBackup(BuildContext context) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
        title: 'Backup automático',
        children: [
          NotoRadioTile<int>(
            value: 0,
            groupValue: store.autoBackup,
            title: const Text('Desligado'),
            onChanged: (value) => Navigator.pop(sheetContext, value),
          ),
          NotoRadioTile<int>(
            value: 1,
            groupValue: store.autoBackup,
            title: const Text('Todo dia'),
            subtitle:
                const Text('Faz sozinho ao abrir o app, se já passou 1 dia'),
            onChanged: (value) => Navigator.pop(sheetContext, value),
          ),
          NotoRadioTile<int>(
            value: 2,
            groupValue: store.autoBackup,
            title: const Text('Toda semana'),
            subtitle:
                const Text('Faz sozinho ao abrir o app, se já passou 1 semana'),
            onChanged: (value) => Navigator.pop(sheetContext, value),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              store.lastAutoBackupAt == null
                  ? 'Último backup automático: nunca'
                  : 'Último backup automático: '
                      '${DateFormat('dd/MM/yyyy HH:mm').format(store.lastAutoBackupAt!)}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      store.autoBackup = selected;
      await store.save();
    }
  }

  Future<void> _pickAccent(BuildContext context) async {
    // Retorna o índice da cor escolhida, ou -1 para voltar a usar a cor
    // da skin (desfaz a escolha manual).
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
          title: 'Cor de destaque',
          children: [
            NotoListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Cor do tema'),
              subtitle: const Text(
                'Volta a usar a cor de destaque do tema atual',
              ),
              selected: !store.accentCustom,
              onTap: () => Navigator.pop(sheetContext, -1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(NotoAppearance.accents.length, (index) {
                  final accent = NotoAppearance.accents[index];
                  final active = store.accentCustom && index == store.accent;
                  return Tooltip(
                    message: accent.name,
                    child: InkWell(
                      borderRadius: skinRadius(8),
                      onTap: () => Navigator.pop(sheetContext, index),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.color,
                          borderRadius: skinRadius(8),
                          border: Border.all(
                            color: active
                                ? Theme.of(context).colorScheme.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: active
                            ? Icon(
                                Icons.check_rounded,
                                color: accent.color.computeLuminance() > .4
                                    ? Colors.black
                                    : Colors.white,
                                size: 19,
                              )
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
      ),
    );
    if (selected != null) {
      if (selected < 0) {
        store.accentCustom = false;
      } else {
        store.accent = selected;
        // A partir daqui a cor escolhida vence a cor da skin em todo o app.
        store.accentCustom = true;
      }
      await store.save();
    }
  }

  Future<void> _pickTextSize(BuildContext context) async {
    var value = store.fontSize;
    final selected = await showModalBottomSheet<double>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setModalState) => NotoSheetBody(
 title: 'Tamanho do texto',
 children: [
              
              Text('O texto fica assim.', style: TextStyle(fontSize: value)),
              Slider(
                value: value,
                min: 14,
                max: 26,
                divisions: 6,
                label: '${value.round()}',
                onChanged: (next) => setModalState(() => value = next),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, value),
                  child: const Text('Aplicar'),
                ),
              ),
            ],
),
      ),
    );
    if (selected != null) {
      store.fontSize = selected;
      await store.save();
    }
  }

  List<Note> get _activeNotes => store.notes
      .where((n) => n.deletedAt == null && !n.archived && !n.locked)
      .toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  String _widgetNoteLabel() {
    for (final note in _activeNotes) {
      if (note.id == store.widgetNoteId) {
        return displayTitle(note);
      }
    }
    return 'A mais recente';
  }

  Future<void> _pickWidgetNote(BuildContext context) async {
    final notes = _activeNotes;
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * .7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          children: [
            const NotoSheetTitle('Nota do widget'),
            NotoRadioTile<String>(
              value: '',
              groupValue: store.widgetNoteId ?? '',
              title: const Text('Sempre a mais recente'),
              onChanged: (value) => Navigator.pop(sheetContext, value),
            ),
            for (final note in notes)
              NotoRadioTile<String>(
                value: note.id,
                groupValue: store.widgetNoteId ?? '',
                title: Text(
                  displayTitle(note),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onChanged: (value) => Navigator.pop(sheetContext, value),
              ),
          ],
        ),
      ),
    );
    if (selected == null) return;
    store.widgetNoteId = selected.isEmpty ? null : selected;
    await store.save();
  }

  static const _uiTextOptions = [
    (0, 'Normal (padrão)'),
    (1, 'Maiores (+15%)'),
    (2, 'Grandes (+30%)'),
    (3, 'Enormes (+50%)'),
  ];
  static const _swipeOptions = [
    (0, 'Arquivar'),
    (1, 'Mandar para a lixeira'),
    (2, 'Fixar no topo'),
    (3, 'Favoritar'),
    (4, 'Não fazer nada'),
  ];
  static const _previewOptions = [
    (0, 'Sem prévia, só o título'),
    (2, '2 linhas'),
    (4, '4 linhas (padrão)'),
    (6, '6 linhas'),
  ];

  String _label(List<(int, String)> options, int value) {
    for (final option in options) {
      if (option.$1 == value) return option.$2;
    }
    return options.first.$2;
  }

  /// Skins: mudam o formato, a fonte e às vezes as cores do app inteiro.
  Widget _skinRow(BuildContext context) {
    final current = NotoSkin.safeIndex(store.skin);
    final skin = NotoSkin.all[current];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ThemeBanner(
          skin: skin,
          petName: store.petNameOf(skin),
          petStage: store.petStageOf(skin),
          onTap: () => _openGallery(context),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openGallery(context),
            icon: const Icon(Icons.palette_outlined),
            label: Text('Ver os ${NotoSkin.all.length} temas'),
          ),
        ),
      ],
    );
  }

  Future<void> _openGallery(BuildContext context) async {
    final picked =
        await showThemeGallery(context, current: NotoSkin.safeIndex(store.skin));
    if (picked == null) return;
    store.skin = picked;
    await store.save();
  }

  Future<int?> _choose(
    BuildContext context,
    String title,
    List<(int, String)> options,
    int current,
  ) =>
      showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
      isScrollControlled: true,
        builder: (sheetContext) => NotoSheetBody(
          title: title,
          children: [
            for (final option in options)
              NotoRadioTile<int>(
                value: option.$1,
                groupValue: current,
                title: Text(option.$2),
                onChanged: (value) => Navigator.pop(sheetContext, value),
              ),
          ],
        ),
      );

  Future<void> _editUserName(BuildContext context) async {
    final controller = TextEditingController(text: store.userName);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Como quer ser chamado?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Seu nome ou apelido',
            helperText: 'Aparece na saudação da tela inicial',
          ),
          onSubmitted: (text) => Navigator.pop(dialogContext, text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.dispose();
    if (value == null) return;
    store.userName = value.trim();
    await store.save();
  }

  Future<void> _clearAllHistory(BuildContext context) async {
    final count =
        store.histories.values.fold<int>(0, (n, list) => n + list.length);
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            duration: Duration(seconds: 2),
            content: Text('Não há versões antigas guardadas.')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Limpar versões antigas?'),
        content: Text(
          'Apaga $count ${count == 1 ? 'versão guardada' : 'versões guardadas'} '
          'do histórico. As notas continuam como estão agora.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Limpar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    store.histories.clear();
    await store.save();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            duration: Duration(seconds: 2),
            content: Text('Histórico limpo.')),
      );
    }
  }

  Future<void> _showStats(BuildContext context) async {
    final visible = store.notes.where((n) => !n.locked).toList();
    final active = visible.where((n) => n.deletedAt == null && !n.archived);
    final archived = visible.where((n) => n.deletedAt == null && n.archived);
    var words = 0;
    var pending = 0;
    var done = 0;
    final folders = <String, int>{};
    DateTime? oldest;
    for (final note in active) {
      final text = readablePreview(note.body).trim();
      if (text.isNotEmpty) words += text.split(RegExp(r'\s+')).length;
      pending += countPendingTasks(note.body);
      done += countDoneTasks(note.body);
      folders[note.folder] = (folders[note.folder] ?? 0) + 1;
      if (oldest == null || note.createdAt.isBefore(oldest)) {
        oldest = note.createdAt;
      }
    }
    final topFolder = folders.entries.isEmpty
        ? null
        : (folders.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .first;
    final dataSize = utf8
        .encode(jsonEncode(store.notes.map((n) => n.toJson()).toList()))
        .length;
    final historySize = utf8
        .encode(
          jsonEncode(
            store.histories.map(
              (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
            ),
          ),
        )
        .length;
    String size(int bytes) => bytes < 1024 * 1024
        ? '${(bytes / 1024).toStringAsFixed(0)} KB'
        : '${(bytes / 1048576).toStringAsFixed(1)} MB';
    final rows = <(String, String)>[
      ('Notas', '${active.length}'),
      ('Espaço das notas', size(dataSize)),
      ('Espaço do histórico', size(historySize)),
      ('Arquivadas', '${archived.length}'),
      ('Palavras escritas', '$words'),
      ('Tarefas feitas', '$done de ${done + pending}'),
      if (topFolder != null)
        ('Pasta mais usada', '${topFolder.key} (${topFolder.value})'),
      if (oldest != null)
        ('Primeira nota', DateFormat('dd/MM/yyyy').format(oldest)),
    ];
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
        title: 'Estatísticas',
        children: [
          for (final row in rows)
            NotoListTile(
              dense: true,
              title: Text(row.$1),
              trailing: Text(
                row.$2,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          NotoListTile(
            leading: const Icon(Icons.history_toggle_off_rounded),
            title: const Text('Limpar versões antigas'),
            subtitle:
                const Text('Apaga o histórico das notas (as notas ficam)'),
            onTap: () {
              Navigator.pop(sheetContext);
              _clearAllHistory(context);
            },
          ),
        ],
      ),
    );
  }

  /// Interruptor que já salva. Com [enabled] falso fica apagado.
  Widget _switch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> set, {
    bool enabled = true,
  }) =>
      NotoSwitchTile(
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged:
            enabled ? (value) => store.apply(() => set(value)) : null,
      );

  /// Linha que abre as opções numa folha e já salva a escolhida.
  Widget _option(
    BuildContext context,
    IconData icon,
    String title,
    List<(int, String)> options,
    int value,
    ValueChanged<int> set,
  ) =>
      NotoTile(
        icon: icon,
        title: title,
        subtitle: _label(options, value),
        onTap: () async {
          final picked = await _choose(context, title, options, value);
          if (picked == null) return;
          await store.apply(() => set(picked));
        },
      );

  List<Widget> _themeItems(BuildContext context) {
    final skin = NotoSkin.current;
    final hasWallpaper = store.customWallpaper != null || store.wallpaper > 0;
    return [
      const SectionTitle('Tema'),
      _skinRow(context),
      const SizedBox(height: 8),
      _switch(
        Icons.schedule_rounded,
        'Temas por horário',
        'O app troca de tema sozinho de manhã, à tarde e à noite',
        store.skinSchedule,
        (value) {
          if (value && store.scheduledSkins.every((s) => s == 0)) {
            // Começa com a skin atual nos três horários.
            final now = store.chosenSkin;
            store.scheduledSkins = [now, now, now];
          }
          store.skinSchedule = value;
        },
      ),
      if (store.skinSchedule)
        for (var period = 0; period < 3; period++)
          NotoTile(
            icon: const [
              Icons.wb_twilight_rounded,
              Icons.wb_sunny_outlined,
              Icons.nightlight_outlined,
            ][period],
            title: dayPeriodNames[period],
            subtitle: NotoSkin
                .all[NotoSkin.safeIndex(store.scheduledSkins[period])].name,
            onTap: () async {
              final picked = await showThemeGallery(
                context,
                title: dayPeriodNames[period],
                current: NotoSkin.safeIndex(store.scheduledSkins[period]),
              );
              if (picked != null) {
                store.scheduledSkins[period] = picked;
                await store.save();
              }
            },
          ),
      NotoTile(
        icon: Icons.circle,
        iconColor: store.accentCustom
            ? NotoAppearance.accents[store.accent].color
            : (skin.palette?.accent ??
                NotoAppearance.accents[store.accent].color),
        title: 'Cor de destaque',
        subtitle: store.accentCustom
            ? NotoAppearance.accents[store.accent].name
            : 'Cor do tema',
        onTap: () => _pickAccent(context),
      ),
      NotoTile(
        icon: Icons.wallpaper_outlined,
        title: 'Fundo do aplicativo',
        subtitle: hasWallpaper ? 'Personalizado' : 'O do tema',
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => WallpaperSheet(store: store),
        ),
      ),
      if (hasWallpaper) _WallpaperTuning(store: store),
      _switch(
        Icons.animation_rounded,
        'Animações do tema',
        'A abertura com o pet e a troca de telas de cada tema',
        store.themeTransitions || store.openingAnimation,
        (value) => store
          ..themeTransitions = value
          ..openingAnimation = value,
        enabled: !store.reduceMotion,
      ),
      const SizedBox(height: 24),
      const SectionTitle('Pet'),
      _switch(
        Icons.pets_rounded,
        'Pet do tema',
        'O bichinho no canto da nota, que brinca enquanto você digita',
        store.mascotEnabled,
        (value) => store.mascotEnabled = value,
      ),
      if (store.mascotEnabled)
        _option(
          context,
          Icons.auto_awesome_rounded,
          'Estilo do pet',
          [for (final (i, name) in mascotStyleNames.indexed) (i, name)],
          store.mascotStyle.clamp(0, 1).toInt(),
          (value) => store.mascotStyle = value,
        ),
      NotoTile(
        icon: Icons.badge_outlined,
        title: 'Nome do pet',
        subtitle: '${store.petNameOf(skin)}, ${petFor(skin).name}',
        onTap: () => askPetName(context, store, skin),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _homeItems(BuildContext context) {
    // Um valor só para grade e colunas: 1 é lista, 2 e 3 são as colunas.
    final view = store.layoutMode == 1 ? 1 : store.gridColumns;
    return [
      const SectionTitle('Topo'),
      NotoTile(
        icon: Icons.waving_hand_outlined,
        title: 'Seu nome na saudação',
        subtitle: store.userName.trim().isEmpty
            ? 'Toque para o Noto te cumprimentar pelo nome'
            : store.userName.trim(),
        onTap: () => _editUserName(context),
      ),
      _switch(
        Icons.emoji_people_rounded,
        'Saudação',
        'O "Bom dia" e a frase no topo da tela inicial',
        store.showGreeting,
        (value) => store.showGreeting = value,
      ),
      _switch(
        Icons.today_outlined,
        'Resumo de hoje',
        'Tarefas, lembretes e notas editadas hoje',
        store.homeShowToday,
        (value) => store.homeShowToday = value,
      ),
      const SizedBox(height: 24),
      const SectionTitle('Notas'),
      _option(
        context,
        store.layoutMode == 1
            ? Icons.view_agenda_outlined
            : Icons.grid_view_rounded,
        'Visualização das notas',
        const [
          (2, 'Grade com 2 colunas'),
          (3, 'Grade com 3 colunas'),
          (1, 'Lista'),
        ],
        view,
        (value) {
          store.layoutMode = value == 1 ? 1 : 0;
          if (value > 1) store.gridColumns = value;
        },
      ),
      _option(
        context,
        Icons.short_text_rounded,
        'Texto nos cartões',
        _previewOptions,
        store.previewLines,
        (value) => store.previewLines = value,
      ),
      _switch(
        Icons.swipe_rounded,
        'Deslizar os cartões',
        'Direita: ${_label(_swipeOptions, store.swipeRight).toLowerCase()}. '
            'Esquerda: ${_label(_swipeOptions, store.swipeLeft).toLowerCase()}',
        store.swipeRight != 4 || store.swipeLeft != 4,
        (value) => store
          ..swipeRight = value ? 0 : 4
          ..swipeLeft = value ? 1 : 4,
      ),
      const SizedBox(height: 24),
      const SectionTitle('Widgets'),
      _option(
        context,
        Icons.widgets_outlined,
        'Estilo dos widgets',
        [for (final (i, name) in widgetStyles.indexed) (i, name)],
        store.widgetStyle.clamp(0, widgetStyles.length - 1).toInt(),
        (value) => store.widgetStyle = value,
      ),
      // Só faz sentido escolher quando há notas para escolher.
      if (_activeNotes.isNotEmpty)
        NotoTile(
          icon: Icons.push_pin_outlined,
          title: 'Nota do widget',
          subtitle: _widgetNoteLabel(),
          onTap: () => _pickWidgetNote(context),
        ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _readingItems(BuildContext context) {
    return [
      const SectionTitle('Escrita'),
      NotoTile(
        icon: Icons.text_fields_rounded,
        title: 'Fonte das notas novas',
        subtitle: NotoAppearance.fonts[store.defaultNoteFont].name,
        onTap: () async {
          final selected = await showModalBottomSheet<int>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => FontPickerSheet(selected: store.defaultNoteFont),
          );
          if (selected != null) {
            // Vale também para os textos do app nos temas sem fonte própria.
            store
              ..defaultNoteFont = selected
              ..font = selected;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.format_size_rounded,
        title: 'Tamanho do texto das notas',
        subtitle: '${store.fontSize.round()}',
        onTap: () => _pickTextSize(context),
      ),
      _switch(
        Icons.auto_awesome_motion_outlined,
        'Efeitos ao escrever',
        'O fundo reage e cada letra deixa uma marca do tema',
        store.livingBackground || store.writingFx,
        (value) => store
          ..livingBackground = value
          ..writingFx = value,
      ),
      const SizedBox(height: 24),
      const SectionTitle('Acessibilidade'),
      _option(
        context,
        Icons.text_increase_rounded,
        'Tamanho das letras do app',
        _uiTextOptions,
        store.uiTextSize,
        (value) => store.uiTextSize = value,
      ),
      _switch(
        Icons.spellcheck_rounded,
        'Leitura facilitada',
        'Fonte Lexend, com mais espaço entre letras, palavras e linhas',
        store.readingFont || store.roomyText,
        (value) => store
          ..readingFont = value
          ..roomyText = value,
      ),
      _switch(
        Icons.format_bold_rounded,
        'Texto em negrito',
        'Letras mais grossas em todas as telas',
        store.boldText,
        (value) => store.boldText = value,
      ),
      _switch(
        Icons.contrast_rounded,
        'Alto contraste',
        'Fundo preto ou branco puro, com texto e bordas fortes',
        store.highContrast,
        (value) => store.highContrast = value,
      ),
      _switch(
        Icons.wallpaper_rounded,
        'Fundo liso',
        'Tira o desenho do tema de trás das notas',
        store.plainBackground,
        (value) => store.plainBackground = value,
      ),
      _switch(
        Icons.motion_photos_off_outlined,
        'Menos movimento',
        'Desliga transições, abertura, confete e animações do tema',
        store.reduceMotion,
        (value) => store.reduceMotion = value,
      ),
      _switch(
        Icons.vibration_rounded,
        'Vibração ao tocar',
        'Vibra de leve ao marcar tarefas e segurar cartões',
        store.haptics,
        (value) => store.haptics = value,
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _dataItems(BuildContext context) {
    return [
      const SectionTitle('Backup'),
      NotoTile(
        icon: Icons.upload_file_outlined,
        title: 'Fazer backup',
        subtitle: store.lastBackupAt == null
            ? 'Você ainda não fez nenhum backup'
            : 'Último: ${DateFormat('dd/MM/yyyy').format(store.lastBackupAt!)}',
        onTap: () => exportBackup(context, store),
      ),
      NotoTile(
        icon: Icons.settings_backup_restore_rounded,
        title: 'Restaurar backup',
        onTap: () => importBackup(context, store),
      ),
      NotoTile(
        icon: Icons.backup_outlined,
        title: 'Backup automático',
        subtitle: _autoBackupLabel(),
        onTap: () => _pickAutoBackup(context),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Notas'),
      NotoTile(
        icon: Icons.file_open_outlined,
        title: 'Importar notas',
        subtitle:
            'Arquivos .txt e .md, ou os .json do Google Keep (Google Takeout)',
        onTap: () => importTextFiles(context, store),
      ),
      NotoTile(
        icon: Icons.ios_share_rounded,
        title: 'Exportar todas as notas',
        subtitle: 'Um arquivo de texto fácil de ler em qualquer lugar',
        onTap: () => exportAllNotes(store),
      ),
      NotoTile(
        icon: Icons.insights_outlined,
        title: 'Estatísticas e espaço',
        subtitle: 'Seus números e a limpeza das versões antigas',
        onTap: () => _showStats(context),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _helpItems(BuildContext context) {
    return [
      const SectionTitle('Ajuda'),
      NotoTile(
        icon: Icons.school_outlined,
        title: 'Ver tutorial de novo',
        subtitle: 'Como usar o Noto, passo a passo',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TutorialPage(
              onDone: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      NotoTile(
        icon: Icons.info_outline_rounded,
        title: 'Sobre o Noto',
        subtitle: 'Versão, créditos e licenças',
        onTap: () => showAboutNoto(context, store),
      ),
    ];
  }

  /// Os assuntos dos Ajustes, na ordem em que aparecem. Cada um abre a sua
  /// tela. O que mora no Menu (ordenar, lixeira, evolução do pet) não se
  /// repete aqui.
  late final List<SettingsGroup> groups = [
    SettingsGroup(
      'Aparência',
      'Tema, cores, fundo e pet',
      Icons.palette_outlined,
      _themeItems,
    ),
    SettingsGroup(
      'Tela inicial',
      'Saudação, cartões e widgets',
      Icons.home_outlined,
      _homeItems,
    ),
    SettingsGroup(
      'Escrita e leitura',
      'Fonte, letras maiores, contraste e movimento',
      Icons.edit_note_rounded,
      _readingItems,
    ),
    SettingsGroup(
      'Backup e dados',
      'Guardar, restaurar, importar e exportar',
      Icons.cloud_upload_outlined,
      _dataItems,
    ),
    SettingsGroup(
      'Ajuda',
      'Tutorial, versão e créditos',
      Icons.help_outline_rounded,
      _helpItems,
    ),
  ];

  @override
  Widget build(BuildContext context) => _SettingsHome(page: this);
}

class _WallpaperTuning extends StatefulWidget {
  const _WallpaperTuning({required this.store});
  final AppStore store;

  @override
  State<_WallpaperTuning> createState() => _WallpaperTuningState();
}

class _WallpaperTuningState extends State<_WallpaperTuning> {
  late double darkness = widget.store.wallpaperDarkness;
  late double blur = widget.store.wallpaperBlur;

  void _apply() {
    widget.store
      ..wallpaperDarkness = darkness
      ..wallpaperBlur = blur;
    widget.store.save();
  }

  @override
  Widget build(BuildContext context) => NotoPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Escurecer fundo · ${(darkness * 100).round()}%'),
            Slider(
              value: darkness,
              max: .8,
              onChanged: (value) => setState(() => darkness = value),
              onChangeEnd: (_) => _apply(),
            ),
            Text('Desfocar fundo · ${blur.round()}'),
            Slider(
              value: blur,
              max: 16,
              divisions: 16,
              onChanged: (value) => setState(() => blur = value),
              onChangeEnd: (_) => _apply(),
            ),
          ],
        ),
      );
}
