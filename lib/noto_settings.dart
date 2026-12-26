import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'noto_skins.dart';
import 'noto_evolution.dart';
import 'noto_evolution_page.dart';
import 'noto_extras.dart';
import 'noto_features.dart';
import 'noto_gallery.dart';
import 'noto_models.dart';
import 'noto_library.dart';
import 'noto_mascot.dart';
import 'noto_opening.dart';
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
    this.sortOrder,
    this.onSortPicked,
    this.onNewGreeting,
  });

  final AppStore store;

  /// Ordem atual da grade, vinda da tela inicial. Sem ela, a linha
  /// "Ordenar notas por" nem aparece: a ordem mora na tela inicial,
  /// não no store, e os Ajustes só mostram o que a tela inicial passar.
  final int? sortOrder;

  /// Chamado quando o usuário escolhe outra ordem nos Ajustes.
  final ValueChanged<int>? onSortPicked;

  /// Chamado pelo botão "Trocar a saudação": a tela inicial sorteia
  /// outra frase na hora e mostra quando voltar dos Ajustes.
  final VoidCallback? onNewGreeting;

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
  static const _plusOptions = [
    (0, 'Perguntar o tipo de nota'),
    (1, 'Criar nota em branco direto'),
    (2, 'Criar lista de tarefas direto'),
  ];
  static const _radiusOptions = [
    (4, 'Retos'),
    (10, 'Suaves'),
    (16, 'Arredondados (padrão)'),
    (26, 'Bem redondos'),
  ];
  static const _previewOptions = [
    (0, 'Sem prévia, só o título'),
    (2, '2 linhas'),
    (4, '4 linhas (padrão)'),
    (6, '6 linhas'),
  ];
  static const _spacingOptions = [
    (13, 'Compacto'),
    (16, 'Normal (padrão)'),
    (20, 'Largo'),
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
        const SizedBox(height: 6),
        Text(
          'Ativa: ${skin.name} — ${skin.description}.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          skin.palette != null
              ? 'Este tema tem cores próprias para fundo, texto e bordas. A cor de destaque que você escolher vale por cima; para voltar, toque em "Cor do tema" na escolha de cor.'
              : 'A cor de destaque e a fonte dos ajustes abaixo valem com este tema.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: .6),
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

  Future<void> _pickNewNoteColor(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) => NotoSheetBody(
 title: 'Cor das notas novas',
 children: [
            
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < NotoAppearance.noteColors.length; i++)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.pop(sheetContext, i),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: i == 0
                          ? Theme.of(sheetContext)
                              .colorScheme
                              .surfaceContainerHighest
                          : NotoAppearance.noteColors[i],
                      child: store.newNoteColor == i
                          ? Icon(
                              Icons.check_rounded,
                              color: i == 0
                                  ? Theme.of(sheetContext)
                                      .colorScheme
                                      .onSurface
                                  : Colors.black87,
                            )
                          : i == 0
                              ? const Icon(Icons.block_rounded, size: 18)
                              : null,
                    ),
                  ),
              ],
            ),
          ],
),
    );
    if (picked == null) return;
    store.newNoteColor = picked;
    await store.save();
  }

  Future<void> _editHeaderPhrase(BuildContext context) async {
    final controller = TextEditingController(text: store.headerPhrase);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Frase abaixo da saudação'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Ex.: Um passo de cada vez',
            helperText: 'Deixe vazio para mostrar a frase sorteada do horário',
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
    store.headerPhrase = value.trim();
    await store.save();
  }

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

  Future<void> _editHomeTitle(BuildContext context) async {
    final controller = TextEditingController(text: store.homeTitle);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nome no topo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Ex.: Notas da Ju',
            helperText: 'Deixe vazio para mostrar "Noto"',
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
    controller.dispose();
    if (value == null) return;
    store.homeTitle = value.trim();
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
      builder: (_) => NotoSheetBody(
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
        ],
      ),
    );
  }

  /// Acesso rápido, no topo dos Ajustes: o que o Juan mexe sempre.
  /// Sem seletor de tema: a skin decide o claro/escuro pela paleta
  /// dela, então não há mais nada para escolher aqui.
  List<Widget> _quickAccessItems(BuildContext context) {
    final hasWallpaper = store.customWallpaper != null || store.wallpaper > 0;
    // Preto puro vale em qualquer skin escura (a paleta da skin decide
    // o claro/escuro); skin clara continua clara.
    final resolvedDark = NotoSkin.current.palette?.dark ??
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return [
      const SectionTitle('Cores e fundo'),
      NotoTile(
        icon: Icons.circle,
        iconColor: store.accentCustom
            ? NotoAppearance.accents[store.accent].color
            : (NotoSkin.current.palette?.accent ??
                NotoAppearance.accents[store.accent].color),
        title: 'Cor de destaque',
        subtitle: store.accentCustom
            ? NotoAppearance.accents[store.accent].name
            : 'Cor do tema',
        onTap: () => _pickAccent(context),
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.contrast_rounded),
        title: const Text('Preto puro no tema escuro'),
        subtitle: Text(
          resolvedDark
              ? 'Fundo totalmente preto, bom para telas OLED'
              : 'Só funciona nos temas escuros',
        ),
        value: store.pureBlack,
        onChanged: resolvedDark
            ? (value) {
                store.pureBlack = value;
                store.save();
              }
            : null,
      ),
      NotoTile(
        icon: Icons.wallpaper_outlined,
        title: 'Fundo do aplicativo',
        subtitle: hasWallpaper ? 'Personalizado' : 'Padrão',
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => WallpaperSheet(store: store),
        ),
      ),
      if (hasWallpaper) _WallpaperTuning(store: store),
      const SizedBox(height: 24),
    ];
  }

  /// Perfil: quem o Noto cumprimenta no topo da tela inicial.
  List<Widget> _profileItems(BuildContext context) {
    return [
      const SectionTitle('Perfil'),
      NotoTile(
        icon: Icons.face_rounded,
        title: 'Seu avatar',
        subtitle: avatarAsset(store.userAvatar) != null
            ? notoAvatars.firstWhere((a) => 'av:${a.$1}' == store.userAvatar).$2
            : store.userAvatar.trim().isEmpty
                ? 'Inicial do nome · toque para escolher'
                : store.userAvatar.trim(),
        onTap: () async {
          final picked = await pickAvatar(context, current: store.userAvatar);
          if (picked == null) return;
          store.userAvatar = picked;
          await store.save();
        },
      ),
      NotoTile(
        icon: Icons.waving_hand_outlined,
        title: 'Seu nome na saudação',
        subtitle: store.userName.trim().isEmpty
            ? 'Toque para o Noto te cumprimentar pelo nome'
            : store.userName.trim(),
        onTap: () => _editUserName(context),
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Toca a abertura por cima dos Ajustes, que reaparecem no fim.
  void _previewOpening(BuildContext context) => Navigator.push(
        context,
        PageRouteBuilder<void>(
          opaque: false,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (routeContext, _, __) => NotoOpening(
            store: store,
            force: true,
            onDone: () {
              if (routeContext.mounted) Navigator.pop(routeContext);
            },
            child: const SizedBox.expand(),
          ),
        ),
      );

  List<Widget> _appearanceItems(BuildContext context) {
    final skin = NotoSkin.current;
    // Uma só seção de aparência: a skin é o conjunto de aparências (fonte,
    // cores, cantos e claro/escuro) e os ajustes abaixo mexem por cima dela.
    return [
      const SectionTitle('Aparência'),
      _skinRow(context),
      const SizedBox(height: 8),
      NotoSwitchTile(
        secondary: const Icon(Icons.schedule_rounded),
        title: const Text('Temas por horário'),
        subtitle: const Text(
          'O app troca de tema sozinho de manhã, à tarde e à noite',
        ),
        value: store.skinSchedule,
        onChanged: (value) {
          if (value && !store.skinSchedule) {
            // Começa com a skin atual nos três horários.
            final now = store.chosenSkin;
            if (store.scheduledSkins.every((s) => s == 0)) {
              store.scheduledSkins = [now, now, now];
            }
          }
          store.skinSchedule = value;
          store.save();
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
      NotoSwitchTile(
        secondary: const Icon(Icons.animation_rounded),
        title: const Text('Transições do tema'),
        subtitle: const Text(
          'Cada tema abre as telas do seu jeito: onda, pixels, página virando…',
        ),
        value: store.themeTransitions,
        onChanged: store.reduceMotion
            ? null
            : (value) {
                store.themeTransitions = value;
                store.save();
              },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.play_circle_outline_rounded),
        title: const Text('Abertura animada'),
        subtitle: const Text('O pet do tema aparece quando o Noto abre'),
        value: store.openingAnimation,
        onChanged: store.reduceMotion
            ? null
            : (value) {
                store.openingAnimation = value;
                store.save();
              },
      ),
      if (!store.reduceMotion)
        NotoTile(
          icon: Icons.movie_outlined,
          title: 'Ver a abertura deste tema',
          subtitle: '${store.petNameOf(skin)} ${petFor(skin).play}',
          onTap: () => _previewOpening(context),
        ),
      const SizedBox(height: 24),
    ];
  }

  /// Editor: fonte, tamanho e espaço do texto das notas.
  /// "Fonte do aplicativo" muda o app; "Fonte padrão das notas novas"
  /// muda só a fonte com que as notas novas nascem. Uma não mexe na outra.
  List<Widget> _petItems(BuildContext context) {
    final skin = NotoSkin.current;
    return [
      SectionTitle('Pet do tema ${skin.name}'),
      NotoSwitchTile(
        secondary: const Icon(Icons.pets_rounded),
        title: const Text('Pet do tema'),
        subtitle: const Text(
          'Cada tema tem o seu bichinho no canto da nota. Ele brinca enquanto '
          'você digita e dorme quando você para',
        ),
        value: store.mascotEnabled,
        onChanged: (value) {
          store.mascotEnabled = value;
          store.save();
        },
      ),
      if (store.mascotEnabled)
        NotoTile(
          icon: Icons.auto_awesome_rounded,
          title: 'Estilo do pet',
          subtitle: mascotStyleNames[store.mascotStyle.clamp(0, 1).toInt()],
          onTap: () async {
            final value = await showNotoOptionSheet<int>(
              context,
              title: 'Estilo do pet',
              subtitle: 'Duas versões para escolher a que você mais gosta',
              current: store.mascotStyle,
              options: const [
                NotoSheetOption(
                  value: 0,
                  icon: Icons.face_rounded,
                  label: 'Redondinho',
                  subtitle: 'Traço liso, com contorno macio',
                ),
                NotoSheetOption(
                  value: 1,
                  icon: Icons.grid_view_rounded,
                  label: 'Pixelado',
                  subtitle: 'O mesmo bichinho em pixels, como num jogo antigo',
                ),
              ],
            );
            if (value != null) {
              store.mascotStyle = value;
              await store.save();
            }
          },
        ),
      NotoTile(
        icon: Icons.badge_outlined,
        title: 'Nome do pet',
        subtitle: '${store.petNameOf(skin)}, ${petFor(skin).name}. '
            'Na nota, segure o pet para trocar também',
        onTap: () => askPetName(context, store, skin),
      ),
      NotoTile(
        icon: Icons.auto_awesome_outlined,
        title: 'Evolução do pet',
        subtitle: '${petStageNames[store.petReachedOf(skin)]}. '
            'Ele cresce conforme você escreve e marca hábitos',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => EvolutionPage(store: store, skin: skin),
          ),
        ),
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _editorItems(BuildContext context) {
    return [
      const SectionTitle('Editor'),
      NotoTile(
        icon: Icons.text_fields_rounded,
        title: 'Fonte do aplicativo',
        subtitle: NotoAppearance.fonts[store.font].name,
        onTap: () async {
          final selected = await showModalBottomSheet<int>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => FontPickerSheet(selected: store.font),
          );
          if (selected != null) {
            store.font = selected;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.note_add_outlined,
        title: 'Fonte padrão das notas novas',
        subtitle: NotoAppearance.fonts[store.defaultNoteFont].name,
        onTap: () async {
          final selected = await showModalBottomSheet<int>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (_) => FontPickerSheet(selected: store.defaultNoteFont),
          );
          if (selected != null) {
            store.defaultNoteFont = selected;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.format_size_rounded,
        title: 'Tamanho do texto',
        subtitle: '${store.fontSize.round()}',
        onTap: () => _pickTextSize(context),
      ),
      NotoTile(
        icon: Icons.format_line_spacing_rounded,
        title: 'Espaço entre as linhas do texto',
        subtitle: _label(
          _spacingOptions,
          (store.editorLineHeight * 10).round(),
        ),
        onTap: () async {
          final value = await _choose(
            context,
            'Espaço entre as linhas',
            _spacingOptions,
            (store.editorLineHeight * 10).round(),
          );
          if (value != null) {
            store.editorLineHeight = value / 10;
            await store.save();
          }
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.auto_awesome_motion_outlined),
        title: const Text('Fundo reagindo à escrita'),
        subtitle: const Text(
          'A cena do tema acende no cursor a cada letra, acelera conforme '
          'você digita e acalma quando para',
        ),
        value: store.livingBackground,
        onChanged: (value) {
          store.livingBackground = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.draw_outlined),
        title: const Text('Marca ao escrever'),
        subtitle: const Text(
          'Uma marca a cada letra, no estilo do tema (onda, pixel, neon, tinta…)',
        ),
        value: store.writingFx,
        onChanged: (value) {
          store.writingFx = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.font_download_outlined),
        title: const Text('Perguntar a fonte ao criar nota'),
        subtitle: const Text(
          'Desligado, a nota abre na hora com a fonte padrão',
        ),
        value: store.askNoteFont,
        onChanged: (value) {
          store.askNoteFont = value;
          store.save();
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Saudação e topo: o "Oi" da tela inicial. A frase muda sozinha
  /// a cada abertura, conforme o horário; o botão sorteia outra na hora.
  /// A barra de atalhos e os atalhos de pastas não existem mais na tela
  /// inicial (tudo foi para o menu ⋯), então não há mais o que ligar
  /// ou desligar sobre eles aqui.
  List<Widget> _greetingItems(BuildContext context) {
    return [
      const SectionTitle('Saudação e topo'),
      NotoSwitchTile(
        secondary: const Icon(Icons.emoji_people_rounded),
        title: const Text('Saudação no topo'),
        subtitle: const Text('Avatar e "Bom dia" no topo da tela inicial'),
        value: store.showGreeting,
        onChanged: (value) {
          store.showGreeting = value;
          store.save();
        },
      ),
      if (onNewGreeting != null)
        NotoTile(
          icon: Icons.refresh_rounded,
          title: 'Trocar a saudação',
          subtitle: 'Sorteia outra frase na hora, conforme o horário',
          onTap: () {
            onNewGreeting!();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                duration: Duration(seconds: 2),
                content: Text('Nova saudação sorteada no topo'),
              ),
            );
          },
        ),
      NotoTile(
        icon: Icons.format_quote_rounded,
        title: 'Frase abaixo da saudação',
        subtitle: store.headerPhrase.trim().isEmpty
            ? 'Mostra a frase sorteada do horário'
            : store.headerPhrase.trim(),
        onTap: () => _editHeaderPhrase(context),
      ),
      NotoTile(
        icon: Icons.badge_outlined,
        title: 'Nome no topo da tela inicial',
        subtitle:
            store.homeTitle.trim().isEmpty ? 'Noto' : store.homeTitle.trim(),
        onTap: () => _editHomeTitle(context),
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.today_outlined),
        title: const Text('Resumo de hoje'),
        subtitle: const Text('Tarefas, lembretes e notas editadas hoje'),
        value: store.homeShowToday,
        onChanged: (value) {
          store.homeShowToday = value;
          store.save();
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Cards das notas: como cada nota aparece na grade.
  /// Visualização agora abre a folha de opções (Grade ou Lista),
  /// em vez de trocar com um toque sem mostrar as opções.
  List<Widget> _cardsItems(BuildContext context) {
    return [
      const SectionTitle('Cards das notas'),
      NotoTile(
        icon: Icons.style_outlined,
        title: 'Estilo dos cards',
        subtitle: const ['Com borda', 'Com sombra', 'Lisos'][store.cardStyle],
        onTap: () async {
          final value = await _choose(
            context,
            'Estilo dos cards',
            const [(0, 'Com borda'), (1, 'Com sombra'), (2, 'Lisos')],
            store.cardStyle,
          );
          if (value != null) {
            store.cardStyle = value;
            await store.save();
          }
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.blur_on_rounded),
        title: const Text('Cards de vidro'),
        subtitle: const Text(
          'Translúcidos, deixando o fundo do app aparecer (com um fundo escolhido)',
        ),
        value: store.glassCards,
        onChanged: (value) {
          store.glassCards = value;
          store.save();
        },
      ),
      NotoTile(
        icon: store.layoutMode == 1
            ? Icons.view_agenda_outlined
            : Icons.grid_view_rounded,
        title: 'Visualização das notas',
        subtitle: store.layoutMode == 1 ? 'Lista' : 'Grade',
        onTap: () async {
          final value = await _choose(
            context,
            'Visualização das notas',
            const [(0, 'Grade'), (1, 'Lista')],
            store.layoutMode,
          );
          if (value != null) {
            store.layoutMode = value;
            await store.save();
          }
        },
      ),
      if (store.layoutMode != 1)
        NotoTile(
          icon: Icons.view_column_outlined,
          title: 'Colunas na grade',
          subtitle: '${store.gridColumns} colunas',
          onTap: () async {
            final value = await _choose(
              context,
              'Colunas na grade',
              const [(2, '2 colunas'), (3, '3 colunas')],
              store.gridColumns,
            );
            if (value != null) {
              store.gridColumns = value;
              await store.save();
            }
          },
        ),
      NotoTile(
        icon: Icons.rounded_corner_rounded,
        title: 'Cantos dos cards',
        subtitle: _label(_radiusOptions, store.cardRadius),
        onTap: () async {
          final value = await _choose(
            context,
            'Cantos dos cards',
            _radiusOptions,
            store.cardRadius,
          );
          if (value != null) {
            store.cardRadius = value;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.short_text_rounded,
        title: 'Prévia do texto nos cards',
        subtitle: _label(_previewOptions, store.previewLines),
        onTap: () async {
          final value = await _choose(
            context,
            'Prévia do texto nos cards',
            _previewOptions,
            store.previewLines,
          );
          if (value != null) {
            store.previewLines = value;
            await store.save();
          }
        },
      ),
      NotoPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mostrar nos cards',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Pasta'),
                  selected: store.cardShowFolder,
                  onSelected: (value) {
                    store.cardShowFolder = value;
                    store.save();
                  },
                ),
                FilterChip(
                  label: const Text('Tags'),
                  selected: store.cardShowTags,
                  onSelected: (value) {
                    store.cardShowTags = value;
                    store.save();
                  },
                ),
                FilterChip(
                  label: const Text('Data'),
                  selected: store.cardShowDate,
                  onSelected: (value) {
                    store.cardShowDate = value;
                    store.save();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.density_small_rounded),
        title: const Text('Cards compactos'),
        subtitle: const Text('Mais notas na tela de uma vez'),
        value: store.compactCards,
        onChanged: (value) {
          store.compactCards = value;
          store.save();
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Notas novas, gestos e a ordem da grade. A ordem abre a mesma folha
  /// do menu ⋯ da tela inicial, com o mesmo valor.
  List<Widget> _notesItems(BuildContext context) {
    return [
      const SectionTitle('Notas'),
      if (sortOrder != null && onSortPicked != null)
        NotoTile(
          icon: Icons.sort_rounded,
          title: 'Ordenar notas por',
          subtitle: sortOrderLabel(sortOrder!),
          onTap: () async {
            final value = await pickSortOrderSheet(context, sortOrder!);
            if (value != null) onSortPicked!(value);
          },
        ),
      const SizedBox(height: 24),
      const SectionTitle('Notas novas'),
      NotoTile(
        icon: Icons.add_circle_outline_rounded,
        title: 'Botão +',
        subtitle: _label(_plusOptions, store.plusAction),
        onTap: () async {
          final value = await _choose(
            context,
            'O que o botão + faz',
            _plusOptions,
            store.plusAction,
          );
          if (value != null) {
            store.plusAction = value;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.format_color_fill_rounded,
        iconColor: store.newNoteColor == 0
            ? null
            : NotoAppearance.noteColors[store.newNoteColor],
        title: 'Cor das notas novas',
        subtitle: store.newNoteColor == 0 ? 'Sem cor' : 'Personalizada',
        onTap: () => _pickNewNoteColor(context),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Deslizar os cards'),
      NotoTile(
        icon: Icons.swipe_right_alt_rounded,
        title: 'Deslizar o card para a direita',
        subtitle: _label(_swipeOptions, store.swipeRight),
        onTap: () async {
          final value = await _choose(
            context,
            'Deslizar para a direita',
            _swipeOptions,
            store.swipeRight,
          );
          if (value != null) {
            store.swipeRight = value;
            await store.save();
          }
        },
      ),
      NotoTile(
        icon: Icons.swipe_left_alt_rounded,
        title: 'Deslizar o card para a esquerda',
        subtitle: _label(_swipeOptions, store.swipeLeft),
        onTap: () async {
          final value = await _choose(
            context,
            'Deslizar para a esquerda',
            _swipeOptions,
            store.swipeLeft,
          );
          if (value != null) {
            store.swipeLeft = value;
            await store.save();
          }
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Listas de tarefas: o visual das caixinhas e a comemoração.
  List<Widget> _tasksItems(BuildContext context) {
    return [
      const SectionTitle('Listas de tarefas'),
      NotoSwitchTile(
        secondary: const Icon(Icons.radio_button_checked_rounded),
        title: const Text('Caixas redondas'),
        subtitle: const Text(
            'Bolinhas no lugar dos quadrados, como no Lembretes do iPhone'),
        value: store.roundChecks,
        onChanged: (value) {
          store.roundChecks = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.celebration_outlined),
        title: const Text('Comemorar ao terminar a lista'),
        subtitle: const Text('Um confete quando a última tarefa é marcada'),
        value: store.celebrate,
        onChanged: (value) {
          store.celebrate = value;
          store.save();
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Widgets da tela inicial do celular.
  List<Widget> _widgetsItems(BuildContext context) {
    return [
      const SectionTitle('Widgets'),
      NotoTile(
        icon: Icons.widgets_outlined,
        title: 'Estilo dos widgets',
        subtitle:
            widgetStyles[store.widgetStyle.clamp(0, widgetStyles.length - 1)],
        onTap: () async {
          final value = await _choose(
            context,
            'Estilo dos widgets',
            [
              for (var i = 0; i < widgetStyles.length; i++) (i, widgetStyles[i])
            ],
            store.widgetStyle,
          );
          if (value != null) {
            store.widgetStyle = value;
            await store.save();
          }
        },
      ),
      // Só faz sentido escolher quando há notas para escolher.
      if (_activeNotes.isNotEmpty)
        NotoTile(
          icon: Icons.widgets_outlined,
          title: 'Nota do widget',
          subtitle: _widgetNoteLabel(),
          onTap: () => _pickWidgetNote(context),
        ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _dataItems(BuildContext context) {
    final trash = store.notes.where((n) => n.deletedAt != null).length;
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
        icon: Icons.backup_outlined,
        title: 'Backup automático',
        subtitle: _autoBackupLabel(),
        onTap: () => _pickAutoBackup(context),
      ),
      NotoTile(
        icon: Icons.settings_backup_restore_rounded,
        title: 'Restaurar backup',
        onTap: () => importBackup(context, store),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Importar e exportar'),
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
        icon: Icons.delete_outline_rounded,
        title: 'Lixeira',
        subtitle: trash == 0
            ? 'Vazia'
            : '$trash ${trash == 1 ? 'nota' : 'notas'} apagadas',
        trailing: trash == 0
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(
                        alpha: .14,
                      ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$trash',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TrashPage(store: store)),
        ),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Espaço e números'),
      NotoTile(
        icon: Icons.history_toggle_off_rounded,
        title: 'Limpar versões antigas',
        subtitle: 'Apaga o histórico de todas as notas (as notas ficam)',
        onTap: () => _clearAllHistory(context),
      ),
      NotoTile(
        icon: Icons.insights_outlined,
        title: 'Estatísticas',
        onTap: () => _showStats(context),
      ),
      const SizedBox(height: 24),
    ];
  }

  /// Acessibilidade: leitura, contraste, movimento e vibração.
  List<Widget> _accessibilityItems(BuildContext context) {
    return [
      const SectionTitle('Acessibilidade'),
      NotoTile(
        icon: Icons.format_size_rounded,
        title: 'Tamanho das letras do app',
        subtitle: _label(_uiTextOptions, store.uiTextSize),
        onTap: () async {
          final value = await _choose(
            context,
            'Tamanho das letras do app',
            _uiTextOptions,
            store.uiTextSize,
          );
          if (value != null) {
            store.uiTextSize = value;
            await store.save();
          }
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.spellcheck_rounded),
        title: const Text('Fonte fácil de ler'),
        subtitle: const Text(
          'Usa a Lexend no app e nas notas, no lugar da fonte do tema',
        ),
        value: store.readingFont,
        onChanged: (value) {
          store.readingFont = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.format_bold_rounded),
        title: const Text('Texto em negrito'),
        subtitle: const Text(
          'Letras mais grossas em todas as telas',
        ),
        value: store.boldText,
        onChanged: (value) {
          store.boldText = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.format_line_spacing_rounded),
        title: const Text('Texto mais espaçado'),
        subtitle: const Text(
          'Mais espaço entre letras, palavras e linhas',
        ),
        value: store.roomyText,
        onChanged: (value) {
          store.roomyText = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.contrast_rounded),
        title: const Text('Alto contraste'),
        subtitle: const Text(
          'Fundo preto ou branco puro, com texto e bordas fortes',
        ),
        value: store.highContrast,
        onChanged: (value) {
          store.highContrast = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.wallpaper_rounded),
        title: const Text('Fundo liso'),
        subtitle: const Text(
          'Tira o desenho do tema de trás das notas',
        ),
        value: store.plainBackground,
        onChanged: (value) {
          store.plainBackground = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.motion_photos_off_outlined),
        title: const Text('Menos movimento'),
        subtitle: const Text(
          'Desliga transições, abertura, confete e animações do tema',
        ),
        value: store.reduceMotion,
        onChanged: (value) {
          store.reduceMotion = value;
          store.save();
        },
      ),
      NotoSwitchTile(
        secondary: const Icon(Icons.vibration_rounded),
        title: const Text('Vibração ao tocar'),
        subtitle: const Text(
          'Vibra de leve ao marcar tarefas e segurar cartões',
        ),
        value: store.haptics,
        onChanged: (value) {
          store.haptics = value;
          store.save();
        },
      ),
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _helpItems(BuildContext context) {
    return [
      const SectionTitle('Ajuda'),
      NotoTile(
        icon: Icons.info_outline_rounded,
        title: 'Sobre o Noto',
        subtitle: 'Versão, créditos e licenças',
        onTap: () => showAboutNoto(context, store),
      ),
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
    ];
  }

  /// Os assuntos dos Ajustes, na ordem em que aparecem. Cada um abre a sua
  /// tela; antes eram mais de 50 itens numa página só.
  late final List<SettingsGroup> groups = [
    SettingsGroup(
      'Aparência',
      'Tema, cores, fundo e transições',
      Icons.palette_outlined,
      (context) => [..._appearanceItems(context), ..._quickAccessItems(context)],
    ),
    SettingsGroup(
      'Pet',
      'Nome, estilo, evolução e se ele aparece na nota',
      Icons.pets_rounded,
      _petItems,
    ),
    SettingsGroup(
      'Tela inicial',
      'Seu nome, avatar, saudação e resumo',
      Icons.home_outlined,
      (context) => [..._profileItems(context), ..._greetingItems(context)],
    ),
    SettingsGroup(
      'Cartões e lista',
      'Grade, ordem, prévia e gestos de deslizar',
      Icons.grid_view_rounded,
      (context) => [..._cardsItems(context), ..._notesItems(context)],
    ),
    SettingsGroup(
      'Escrita e tarefas',
      'Fonte, tamanho do texto, efeitos e listas',
      Icons.edit_note_rounded,
      (context) => [..._editorItems(context), ..._tasksItems(context)],
    ),
    SettingsGroup(
      'Acessibilidade',
      'Letras maiores, contraste e menos movimento',
      Icons.accessibility_new_rounded,
      _accessibilityItems,
    ),
    SettingsGroup(
      'Widgets',
      'Aparência e nota dos widgets',
      Icons.widgets_outlined,
      _widgetsItems,
    ),
    SettingsGroup(
      'Backup e dados',
      'Guardar, restaurar, importar e lixeira',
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
