import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'noto_pet_names.dart';
import 'noto_evolution.dart';
import 'noto_pets.dart';
import 'noto_scenes.dart';
import 'noto_skins.dart';
import 'noto_models.dart';
import 'noto_tiles.dart';

/// Grupos da galeria. Todo tema aparece em exatamente um.
const themeGroups = <String, List<String>>{
  'Fofos': [
    'Gatinhos', 'Sorveteria', 'Arco-íris', 'Bolha', 'Chiclete', 'Balões', //
    'Origami', 'Café', 'Padaria', 'Brinquedos', 'Piquenique',
    'Chá da Tarde', 'Tricô', 'Algodão-doce',
  ],
  'Natureza': [
    'Oceano', 'Abissal', 'Fazenda', 'Acampamento', 'Floresta', 'Lavanda', 'Menta', 'Limão', 'Praia', 'Pântano', //
    'Jardim', 'Savana', 'Jurássico', 'Deserto', 'Vulcão', 'Zen', 'Sakura',
    'Amazônia', 'Girassol',
    'Cachoeira', 'Bambuzal', 'Recife',
  ],
  'Céu e clima': [
    'Pôr do Sol', 'Espaço', 'Noite Estrelada', 'Meia-noite', //
    'Aurora Boreal', 'Chuva', 'Inverno', 'Outono', 'Gelo',
    'Tempestade', 'Nas Nuvens',
    'Eclipse', 'Meteoros', 'Neblina',
  ],
  'Lugares': [
    'Cidade', 'Biblioteca', 'Cinema', 'Estádio', 'Laboratório', 'Relojoaria', 'Trem', //
    'Vinil', 'Mapa do Tesouro', 'Cogumelos', 'Farol', 'Faroeste',
    'Museu', 'Feira Livre', 'Castelo',
  ],
  'Retrô e código': [
    'Pixelada', 'Game Boy', 'Terminal', 'Neon', 'Código', //
    'Área de Trabalho', 'Fita Cassete',
    'Fliperama', 'TV de Tubo', 'Circuito',
  ],
  'Simples': [
    'Padrão', 'Neutra', 'Brutalista', 'Caderno', 'Grafite', //
    'Papel Kraft', 'Quadro-negro',
    'Mármore', 'Cortiça', 'Jeans',
  ],
  'Festas': [
    'Natal', 'Festa Junina', 'Carnaval', 'Aniversário',
    'Lanternas', 'Páscoa', 'Ano Novo',
  ],
};

/// Temas que combinam com a busca e o grupo, na ordem da galeria.
/// A busca olha nome, descrição e pet, com ou sem acento.
List<int> themesFor({String query = '', String? group}) {
  final wanted = foldForSearch(query.trim());
  final order = [
    for (final entry in themeGroups.entries)
      if (group == null || group == entry.key) ...entry.value,
  ];
  final all = [for (final skin in NotoSkin.all) skin.name];
  return [
    for (final name in order)
      if (all.contains(name))
        if (wanted.isEmpty ||
            foldForSearch('$name ${NotoSkin.all[all.indexOf(name)].description} '
                    '${notoPets[name]?.name ?? ''} ${petNicknames[name] ?? ''}')
                .contains(wanted))
          all.indexOf(name),
  ];
}

/// Abre a galeria e devolve o tema escolhido.
Future<int?> showThemeGallery(
  BuildContext context, {
  required int? current,
  String title = 'Temas',
  String? subtitle,
  Widget? top,
}) =>
    showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => ThemeGallery(
        current: current,
        title: title,
        subtitle: subtitle,
        top: top,
      ),
    );

class ThemeGallery extends StatefulWidget {
  const ThemeGallery({
    super.key,
    required this.current,
    required this.title,
    this.subtitle,
    this.top,
  });

  final int? current;
  final String title;
  final String? subtitle;

  /// Opção extra no alto, como "Seguir a skin do app".
  final Widget? top;

  @override
  State<ThemeGallery> createState() => _ThemeGalleryState();
}

class _ThemeGalleryState extends State<ThemeGallery> {
  String query = '';
  String? group;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final found = themesFor(query: query, group: group);
    final growth = notoTextGrowth(context);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .88,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              sliver: SliverList.list(
                children: [
                  NotoSheetTitle(widget.title, subtitle: widget.subtitle),
                  if (widget.top != null) widget.top!,
                  const SizedBox(height: 4),
                  TextField(
                    decoration: notoSearchDecoration(
                      context,
                      hint: 'Buscar tema, bichinho ou nome',
                      prefix: const Icon(Icons.search_rounded),
                      suffix: IconButton(
                        tooltip: 'Sortear um tema',
                        icon: const Icon(Icons.casino_outlined),
                        onPressed: found.isEmpty
                            ? null
                            : () {
                                final others = [
                                  for (final i in found)
                                    if (i != widget.current) i,
                                ];
                                final from = others.isEmpty ? found : others;
                                Navigator.pop(
                                  context,
                                  from[math.Random().nextInt(from.length)],
                                );
                              },
                      ),
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                // Em linhas, com tudo à vista: nada de arrastar para o lado.
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final name in <String?>[null, ...themeGroups.keys])
                      ChoiceChip(
                        label: Text(name ?? 'Todos'),
                        showCheckmark: false,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: group == name,
                        selectedColor: cs.primary.withValues(alpha: .24),
                        onSelected: (_) => setState(() => group = name),
                      ),
                  ],
                ),
              ),
            ),
            if (found.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'Nenhum tema com esse nome.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurface.withValues(alpha: .7)),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 150,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 150 + 22 * growth,
                ),
                itemCount: found.length,
                itemBuilder: (context, i) => ThemeCard(
                  key: ValueKey(found[i]),
                  skin: NotoSkin.all[found[i]],
                  selected: found[i] == widget.current,
                  onTap: () => Navigator.pop(context, found[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Miniatura de verdade de um tema: a cena, o pet e o nome na letra dele.
class ThemeCard extends StatelessWidget {
  const ThemeCard({
    super.key,
    required this.skin,
    required this.selected,
    required this.onTap,
  });

  final NotoSkin skin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pal = skin.palette;
    final radius = skinRadius(14);
    return Semantics(
      button: true,
      selected: selected,
      label: 'Skin ${skin.name}',
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Column(
            children: [
              Expanded(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: selected
                          ? cs.primary
                          : cs.onSurface.withValues(alpha: .18),
                      width: selected ? 3 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ColoredBox(color: pal?.surface ?? cs.surface),
                        SkinSceneThumb(skin: skin, scrim: .12),
                        Align(
                          alignment: const Alignment(0, .85),
                          child: PetThumb(skin: skin, size: 62),
                        ),
                        if (selected)
                          Align(
                            alignment: const Alignment(.86, -.88),
                            child: CircleAvatar(
                              radius: 11,
                              backgroundColor: cs.primary,
                              child: Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: cs.onPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                skin.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Faixa do tema em uso. Sem [onTap] é só vitrine (tela principal dos
/// Ajustes); em Ajustes > Aparência o toque abre a galeria.
class ThemeBanner extends StatelessWidget {
  const ThemeBanner({
    super.key,
    required this.skin,
    required this.petName,
    this.petStage = 0,
    this.onTap,
  });

  final String petName;
  final int petStage;

  final NotoSkin skin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final surface = skin.palette?.surface ?? cs.surface;
    final ink = skin.palette?.text ?? cs.onSurface;
    return Semantics(
      button: onTap != null,
      image: onTap == null,
      onTap: onTap,
      label: 'Tema em uso: ${skin.name}, com $petName'
          '${onTap == null ? '' : '. Trocar'}',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: skinRadius(18),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 132,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: surface),
                  SkinSceneThumb(skin: skin, scrim: 0),
                  // O nome fica legível em qualquer cena.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          surface.withValues(alpha: .94),
                          surface.withValues(alpha: .7),
                          surface.withValues(alpha: 0),
                        ],
                        stops: const [0, .5, .85],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TEMA EM USO',
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 11,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  skin.name,
                                  style: TextStyle(
                                    color: ink,
                                    fontFamily: skin.font,
                                    fontSize: 25,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (notoPets[skin.name] != null)
                                  Text(
                                    'com $petName',
                                    style: TextStyle(color: ink, fontSize: 13),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        PetThumb(skin: skin, size: 92, stage: petStage),
                      ],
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
}

/// O pet de um tema, parado.
class PetThumb extends StatelessWidget {
  const PetThumb({
    super.key,
    required this.skin,
    required this.size,
    this.stage = 0,
  });

  /// Forma da evolução.
  final int stage;

  final NotoSkin skin;
  final double size;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          painter: _PetThumbPainter(skin, stage),
        ),
      );
}

class _PetThumbPainter extends CustomPainter {
  const _PetThumbPainter(this.skin, this.stage);
  final int stage;
  final NotoSkin skin;

  @override
  void paint(Canvas canvas, Size size) {
    final pet = notoPets[skin.name];
    if (pet == null) return;
    paintPet(
      canvas,
      size,
      pet: pet,
      pixel: false,
      time: .4,
      energy: 0,
      bounce: 0,
      action: -1,
      sleep: 0,
      dark: skin.palette?.dark ?? true,
      form: stage > 0 ? petFormOf(skin, stage) : null,
    );
  }

  @override
  bool shouldRepaint(_PetThumbPainter old) => old.skin != skin || old.stage != stage;
}
