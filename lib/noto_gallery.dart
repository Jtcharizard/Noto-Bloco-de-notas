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
    'Gatinhos', 'Pelúcia', 'Soninho', 'Arco-íris', 'Bolha', 'Chiclete',
    'Balões', 'Brinquedos', 'Tricô', 'Piquenique',
  ],
  'Comidinhas': [
    'Café', 'Padaria', 'Sorveteria', 'Chocolate', 'Sushi', 'Pizzaria',
    'Hamburgueria', 'Churrasco', 'Melancia', 'Limão', 'Chá da Tarde',
    'Algodão-doce', 'Feira Livre',
  ],
  'Natureza': [
    'Floresta', 'Jardim', 'Amazônia', 'Cachoeira', 'Bambuzal', 'Caverna',
    'Horta', 'Colmeia', 'Tulipas', 'Girassol', 'Lavanda', 'Sakura', 'Menta',
    'Cogumelos', 'Pântano', 'Savana', 'Jurássico', 'Deserto', 'Vulcão',
    'Fazenda', 'Acampamento', 'Zen',
  ],
  'Mar': [
    'Oceano', 'Abissal', 'Recife', 'Praia', 'Surfe', 'Farol', 'Submarino',
    'Navio Pirata', 'Atlântida', 'Iceberg',
  ],
  'Céu e clima': [
    'Amanhecer', 'Pôr do Sol', 'Meia-noite', 'Nas Nuvens', 'Pipas',
    'Aurora Boreal', 'Chuva', 'Tempestade', 'Furacão', 'Neblina', 'Outono',
    'Inverno', 'Gelo',
  ],
  'Espaço e ciência': [
    'Espaço', 'Noite Estrelada', 'Constelações', 'Marte', 'Saturno',
    'Buraco Negro', 'Eclipse', 'Meteoros', 'Laboratório', 'Microscópio',
  ],
  'Pelo mundo': [
    'Rio de Janeiro', 'Sertão', 'Egito', 'Veneza', 'Grécia', 'Marrocos',
    'Tóquio', 'Faroeste',
  ],
  'Lugares': [
    'Cidade', 'Metrô', 'Aeroporto', 'Trem', 'Biblioteca', 'Museu', 'Lavanderia',
    'Relojoaria',
  ],
  'Fantasia': [
    'Castelo', 'Magia', 'Fadas', 'Sereia', 'Ilhas Flutuantes', 'Labirinto',
    'Mapa do Tesouro',
  ],
  'Jogos e esportes': [
    'Estádio', 'Basquete', 'Skate', 'Corrida', 'Xadrez', 'Baralho', 'Fliperama',
  ],
  'Arte e música': [
    'Aquarela', 'Olaria', 'Vitral', 'Origami', 'Cinema', 'Circo', 'Piano',
    'Rock', 'Vinil', 'Fita Cassete',
  ],
  'Retrô e código': [
    'Pixelada', 'Game Boy', 'Synthwave', 'Neon', 'Polaroid',
    'Máquina de Escrever', 'TV de Tubo', 'Área de Trabalho', 'Terminal',
    'Código', 'Circuito', 'Planta Técnica',
  ],
  'Simples': [
    'Padrão', 'Neutra', 'Breu', 'Madeira', 'Azulejo', 'Mármore', 'Brutalista',
    'Caderno', 'Grafite', 'Papel Kraft', 'Quadro-negro', 'Cortiça', 'Jeans',
  ],
  'Festas': [
    'Natal', 'Festa Junina', 'Carnaval', 'Aniversário', 'Lanternas', 'Páscoa',
    'Ano Novo',
  ],
};

/// Ícone de cada categoria no acordeão.
const _groupIcons = <String, IconData>{
  'Fofos': Icons.favorite_rounded,
  'Comidinhas': Icons.restaurant_rounded,
  'Natureza': Icons.park_rounded,
  'Mar': Icons.waves_rounded,
  'Céu e clima': Icons.wb_sunny_rounded,
  'Espaço e ciência': Icons.rocket_launch_rounded,
  'Pelo mundo': Icons.public_rounded,
  'Lugares': Icons.location_city_rounded,
  'Fantasia': Icons.castle_rounded,
  'Jogos e esportes': Icons.sports_esports_rounded,
  'Arte e música': Icons.palette_rounded,
  'Retrô e código': Icons.memory_rounded,
  'Simples': Icons.crop_square_rounded,
  'Festas': Icons.celebration_rounded,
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

  /// Categorias abertas. Começa só com a do tema em uso.
  late final open = <String>{_groupOf(widget.current) ?? themeGroups.keys.first};

  static String? _groupOf(int? skin) {
    if (skin == null) return null;
    final name = NotoSkin.all[NotoSkin.safeIndex(skin)].name;
    for (final entry in themeGroups.entries) {
      if (entry.value.contains(name)) return entry.key;
    }
    return null;
  }

  Widget _grid(List<int> themes, double growth) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 150,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 150 + 22 * growth,
          ),
          itemCount: themes.length,
          itemBuilder: (context, i) => ThemeCard(
            key: ValueKey(themes[i]),
            skin: NotoSkin.all[themes[i]],
            selected: themes[i] == widget.current,
            onTap: () => Navigator.pop(context, themes[i]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final found = themesFor(query: query);
    final searching = query.trim().isNotEmpty;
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
            if (searching)
              _grid(found, growth)
            else
              for (final name in themeGroups.keys) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _GroupHeader(
                      name: name,
                      icon: _groupIcons[name]!,
                      themes: themesFor(group: name),
                      open: open.contains(name),
                      current: name == _groupOf(widget.current),
                      onTap: () => setState(() =>
                          open.contains(name) ? open.remove(name) : open.add(name)),
                    ),
                  ),
                ),
                if (open.contains(name)) _grid(themesFor(group: name), growth),
              ],
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}

/// Cabeçalho de uma categoria no acordeão: toque abre e fecha.
class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.name,
    required this.icon,
    required this.themes,
    required this.open,
    required this.current,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final List<int> themes;
  final bool open;

  /// O tema em uso mora aqui.
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = skinRadius(16);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      expanded: open,
      label: '$name, ${themes.length} temas${current ? ', tema em uso aqui' : ''}',
      child: Material(
        color: open
            ? Color.alphaBlend(
                cs.primary.withValues(alpha: .14), cs.surfaceContainerHigh)
            : cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: open
                ? cs.primary.withValues(alpha: .6)
                : cs.onSurface.withValues(alpha: .14),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: cs.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${themes.length} temas${current ? ' · em uso' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurface.withValues(alpha: .82),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Uma espiada em quem mora na categoria.
                  if (!open && notoTextGrowth(context) < 1.35)
                    for (final i in themes.take(3))
                      PetThumb(skin: NotoSkin.all[i], size: 32),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: open ? .5 : 0,
                    duration: Duration(milliseconds: still ? 0 : 200),
                    child: const Icon(Icons.expand_more_rounded),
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
