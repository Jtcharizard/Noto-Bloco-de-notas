import 'dart:io';

import 'package:flutter/material.dart';

/// Guarda se um arquivo de imagem existe, para não consultar o armazenamento
/// a cada redesenho da tela (deixava a rolagem pesada com muitas notas).
class FileCache {
  static final Map<String, bool> _exists = {};

  static bool exists(String? path) {
    if (path == null || path.isEmpty) return false;
    return _exists.putIfAbsent(path, () => File(path).existsSync());
  }

  static void forget(String? path) {
    if (path != null) _exists.remove(path);
  }

  static void clear() => _exists.clear();
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.color = 0,
    this.pinned = false,
    this.wallpaper = 0,
    this.customWallpaper,
    this.textColor = 0,
    this.font = 0,
    this.titleFont,
    this.bodyFont,
    this.favorite = false,
    this.folder = 'Geral',
    this.tags = const [],
    this.checklist = false,
    this.deletedAt,
    this.reminderAt,
    this.archived = false,
    this.wallpaperDarkness = .38,
    this.wallpaperBlur = 0,
    this.emoji = '',
    this.coverImage,
    // Skin só desta nota: null = seguir a skin do app (Ajustes).
    this.skin,
    this.cardOpacity = 1,
    this.priority = 0,
    this.dueAt,
    this.editor = const {},
    DateTime? createdAt,
    this.locked = false,
    this.reminderRepeat = 0,
  }) : createdAt = createdAt ?? updatedAt;

  final String id;
  final DateTime createdAt;

  /// Nota guardada no cofre: some de todas as listas e só abre com a senha.
  bool locked;

  /// 0 = não repete, 1 = todo dia, 2 = dias úteis, 3 = toda semana.
  int reminderRepeat;
  String title;
  String body;
  DateTime updatedAt;
  int color;
  bool pinned;
  int wallpaper;
  String? customWallpaper;
  int textColor;
  int font;
  int? titleFont;
  int? bodyFont;
  bool favorite;
  String folder;
  List<String> tags;
  bool checklist;
  DateTime? deletedAt;
  DateTime? reminderAt;
  bool archived;
  double wallpaperDarkness;
  double wallpaperBlur;
  String emoji;
  String? coverImage;
  int? skin;
  double cardOpacity;
  int priority;
  DateTime? dueAt;
  Map<String, dynamic> editor;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'color': color,
    'pinned': pinned,
    'wallpaper': wallpaper,
    'customWallpaper': customWallpaper,
    'textColor': textColor,
    'font': font,
    'titleFont': titleFont,
    'bodyFont': bodyFont,
    'favorite': favorite,
    'folder': folder,
    'tags': tags,
    'checklist': checklist,
    'deletedAt': deletedAt?.toIso8601String(),
    'reminderAt': reminderAt?.toIso8601String(),
    'archived': archived,
    'wallpaperDarkness': wallpaperDarkness,
    'wallpaperBlur': wallpaperBlur,
    'emoji': emoji,
    'coverImage': coverImage,
    'skin': skin,
    'cardOpacity': cardOpacity,
    'priority': priority,
    'dueAt': dueAt?.toIso8601String(),
    'editor': editor,
    'createdAt': createdAt.toIso8601String(),
    'locked': locked,
    'reminderRepeat': reminderRepeat,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id:
        json['id']?.toString() ??
        DateTime.now().microsecondsSinceEpoch.toString(),
    title: json['title'] ?? '',
    body: json['body'] ?? '',
    updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    color: json['color'] ?? 0,
    pinned: json['pinned'] ?? false,
    wallpaper: json['wallpaper'] ?? 0,
    customWallpaper: json['customWallpaper'],
    textColor: json['textColor'] ?? 0,
    font: json['font'] ?? 0,
    titleFont: json['titleFont'] is int ? json['titleFont'] as int : null,
    bodyFont: json['bodyFont'] is int ? json['bodyFont'] as int : null,
    favorite: json['favorite'] ?? false,
    folder: json['folder'] ?? 'Geral',
    tags: List<String>.from(json['tags'] ?? const []),
    checklist: json['checklist'] ?? false,
    deletedAt: json['deletedAt'] == null
        ? null
        : DateTime.tryParse(json['deletedAt']),
    reminderAt: json['reminderAt'] == null
        ? null
        : DateTime.tryParse(json['reminderAt']),
    archived: json['archived'] ?? false,
    wallpaperDarkness: (json['wallpaperDarkness'] ?? .38).toDouble(),
    wallpaperBlur: (json['wallpaperBlur'] ?? 0).toDouble(),
    emoji: json['emoji']?.toString() ?? '',
    coverImage: json['coverImage']?.toString(),
    // Notas antigas não têm a chave: ficam com null e seguem a skin do app.
    skin: json['skin'] is int ? json['skin'] as int : null,
    cardOpacity: (json['cardOpacity'] ?? 1).toDouble().clamp(.35, 1),
    priority: (json['priority'] ?? 0).toInt().clamp(0, 3),
    dueAt: json['dueAt'] == null ? null : DateTime.tryParse(json['dueAt']),
    editor: Map<String, dynamic>.from(json['editor'] ?? const {}),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    locked: json['locked'] == true,
    reminderRepeat: ((json['reminderRepeat'] as num?)?.toInt() ?? 0).clamp(0, 4).toInt(),
  );
}

const reminderRepeatLabels = <String>[
  'Não repete',
  'Todo dia',
  'Dias úteis (seg. a sex.)',
  'Toda semana',
  'Todo mês',
];

/// Busca sem diferenciar maiúsculas nem acentos ("quimica" acha "Química").
String foldForSearch(String input) {
  const from = 'áàâãäåéèêëíìîïóòôõöúùûüçñýÿ';
  const to = 'aaaaaaeeeeiiiiooooouuuucnyy';
  final lower = input.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    final index = from.indexOf(char);
    buffer.write(index < 0 ? char : to[index]);
  }
  return buffer.toString();
}

/// Marcador de foto dentro do texto da nota (o caractere U+FFFC, um só).
/// O editor troca esse caractere pelo cartão da foto no ponto em que ele
/// está no texto; o resto do app não deve mostrar o marcador.
const String notoPhotoMarker = '\uFFFC';

/// Texto sem os marcadores de foto (para exportar, compartilhar e prévia).
String stripPhotoMarkers(String text) => text
    .split('\n')
    .where((line) => line.trim() != notoPhotoMarker)
    .join('\n')
    .replaceAll(notoPhotoMarker, '');

/// Linha que mostra no lugar do marcador na janela popup.
const String notoPhotoPlaceholder = '[foto]';

/// Texto da nota como aparece na janela popup: cada marcador de foto vira
/// uma linha "[foto]", que o usuário vê e pode apagar.
String popupDisplayBody(String text) => text
    .split('\n')
    .map(
      (line) => line.trim() == notoPhotoMarker
          ? notoPhotoPlaceholder
          : line.replaceAll(notoPhotoMarker, notoPhotoPlaceholder),
    )
    .join('\n');

/// Caminho de volta: o que a janela popup devolve vira o texto da nota,
/// com os marcadores nos mesmos pontos, para a foto ficar onde estava.
String popupBodyToNote(String text) => text
    .split('\n')
    .map(
      (line) => line.trim() == notoPhotoPlaceholder
          ? notoPhotoMarker
          : line.replaceAll(notoPhotoPlaceholder, notoPhotoMarker),
    )
    .join('\n');

/// Índices das fotos (na ordem dos marcadores) cujo marcador sumiu do
/// texto quando ele mudou de [oldText] para [newText].
List<int> removedPhotoIndexes(String oldText, String newText) {
  final oldCount = notoPhotoMarker.allMatches(oldText).length;
  final newCount = notoPhotoMarker.allMatches(newText).length;
  if (newCount >= oldCount) return const [];
  var a = 0;
  while (a < oldText.length && a < newText.length && oldText[a] == newText[a]) {
    a++;
  }
  var oldEnd = oldText.length;
  var newEnd = newText.length;
  while (oldEnd > a && newEnd > a && oldText[oldEnd - 1] == newText[newEnd - 1]) {
    oldEnd--;
    newEnd--;
  }
  final first = notoPhotoMarker.allMatches(oldText.substring(0, a)).length;
  final removed =
      notoPhotoMarker.allMatches(oldText.substring(a, oldEnd)).length;
  if (removed <= 0) return const [];
  final last = (first + removed).clamp(0, oldCount);
  return [for (var i = first; i < last; i++) i];
}

class NotoTemplate {
  NotoTemplate({
    required this.id,
    required this.name,
    this.title = '',
    this.body = '',
    this.checklist = false,
    this.emoji = '',
    this.editor = const {},
  });

  final String id;
  String name;
  String title;
  String body;
  bool checklist;
  String emoji;
  Map<String, dynamic> editor;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'title': title,
    'body': body,
    'checklist': checklist,
    'emoji': emoji,
    'editor': editor,
  };

  factory NotoTemplate.fromJson(Map<String, dynamic> json) => NotoTemplate(
    id:
        json['id']?.toString() ??
        DateTime.now().microsecondsSinceEpoch.toString(),
    name: json['name']?.toString() ?? 'Modelo',
    title: json['title']?.toString() ?? '',
    body: json['body']?.toString() ?? '',
    checklist: json['checklist'] ?? false,
    emoji: json['emoji']?.toString() ?? '',
    editor: Map<String, dynamic>.from(json['editor'] ?? const {}),
  );
}

class NotoAccent {
  const NotoAccent(this.name, this.color);
  final String name;
  final Color color;
}

class NotoFont {
  const NotoFont(
    this.name,
    this.family, {
    this.subtitle = 'Minha próxima grande ideia',
  });
  final String name;
  final String? family;
  final String subtitle;
}

class NotoAppearance {
  static const accents = <NotoAccent>[
    NotoAccent('Roxo Noto', Color(0xFF7C3AED)),
    NotoAccent('Azul elétrico', Color(0xFF2563EB)),
    NotoAccent('Céu', Color(0xFF0EA5E9)),
    NotoAccent('Ciano', Color(0xFF06B6D4)),
    NotoAccent('Turquesa', Color(0xFF14B8A6)),
    NotoAccent('Esmeralda', Color(0xFF10B981)),
    NotoAccent('Verde', Color(0xFF22C55E)),
    NotoAccent('Lima', Color(0xFF84CC16)),
    NotoAccent('Amarelo', Color(0xFFFACC15)),
    NotoAccent('Âmbar', Color(0xFFF59E0B)),
    NotoAccent('Laranja', Color(0xFFF97316)),
    NotoAccent('Tangerina', Color(0xFFFF5A1F)),
    NotoAccent('Vermelho', Color(0xFFEF4444)),
    NotoAccent('Morango', Color(0xFFF43F5E)),
    NotoAccent('Rosa choque', Color(0xFFEC4899)),
    NotoAccent('Magenta', Color(0xFFD946EF)),
    NotoAccent('Violeta', Color(0xFFA855F7)),
    NotoAccent('Índigo', Color(0xFF6366F1)),
    // 4.5.3: mais 13 cores vívidas (no final, para não mudar os índices salvos).
    NotoAccent('Rosa neon', Color(0xFFFF2E63)),
    NotoAccent('Verde neon', Color(0xFF00E676)),
    NotoAccent('Azul neon', Color(0xFF2979FF)),
    NotoAccent('Amarelo neon', Color(0xFFFFEA00)),
    NotoAccent('Laranja neon', Color(0xFFFF9100)),
    NotoAccent('Vermelho vivo', Color(0xFFFF1744)),
    NotoAccent('Roxo elétrico', Color(0xFF651FFF)),
    NotoAccent('Azul petróleo vivo', Color(0xFF0097A7)),
    NotoAccent('Coral', Color(0xFFFF6E40)),
    NotoAccent('Menta vivo', Color(0xFF00E5A0)),
    NotoAccent('Lilás vivo', Color(0xFFD500F9)),
    NotoAccent('Dourado', Color(0xFFFFC400)),
    NotoAccent('Pink vivo', Color(0xFFFF4081)),
  ];

  static const fonts = <NotoFont>[
    NotoFont('Moderna', null),
    NotoFont('Clássica', 'serif'),
    NotoFont('Máquina de escrever', 'monospace'),
    NotoFont('Poppins', 'Poppins'),
    NotoFont('Montserrat', 'Montserrat'),
    NotoFont('Playfair', 'Playfair'),
    NotoFont('Bebas Neue', 'BebasNeue'),
    NotoFont('Lobster', 'Lobster'),
    NotoFont('Pacifico', 'Pacifico'),
    NotoFont('Caveat', 'Caveat'),
    NotoFont('Dancing Script', 'DancingScript'),
    NotoFont('Oswald', 'Oswald'),
    NotoFont('Raleway', 'Raleway'),
    NotoFont('Lora', 'Lora'),
    NotoFont('Nunito', 'Nunito'),
    NotoFont('Quicksand', 'Quicksand'),
    NotoFont('Rubik', 'Rubik'),
    NotoFont('Cinzel', 'Cinzel'),
    NotoFont('Bangers', 'Bangers'),
    NotoFont('Comfortaa', 'Comfortaa'),
    NotoFont('Inter', 'Inter'),
    NotoFont('Fira Sans', 'FiraSans'),
    NotoFont('Fira Code', 'FiraCode'),
    NotoFont('Josefin Sans', 'JosefinSans'),
    NotoFont('Abril Fatface', 'AbrilFatface'),
    NotoFont('Fredoka', 'Fredoka'),
    NotoFont('Kalam', 'Kalam'),
    NotoFont('Satisfy', 'Satisfy'),
    NotoFont('Righteous', 'Righteous'),
    NotoFont('Space Grotesk', 'SpaceGrotesk'),
    NotoFont('Manrope', 'Manrope'),
    NotoFont('Urbanist', 'Urbanist'),
    NotoFont('DM Serif', 'DMSerifDisplay'),
    NotoFont('Libre Baskerville', 'LibreBaskerville'),
    NotoFont('Roboto Slab', 'RobotoSlab'),
    NotoFont('Merriweather', 'Merriweather'),
    NotoFont('Ubuntu', 'Ubuntu'),
    NotoFont('PT Sans', 'PTSans'),
    NotoFont('Inconsolata', 'Inconsolata'),
    NotoFont('Dosis', 'Dosis'),
    NotoFont('Anton', 'Anton'),
    NotoFont('Shadows Into Light', 'ShadowsIntoLight'),
    NotoFont('Amatic SC', 'AmaticSC'),
    NotoFont('Indie Flower', 'IndieFlower'),
    NotoFont('Sora', 'Sora'),
    NotoFont('Outfit', 'Outfit'),
    NotoFont('Lexend', 'Lexend'),
    NotoFont('Plus Jakarta', 'PlusJakartaSans'),
    NotoFont('Lato', 'Lato'),
    NotoFont('Open Sans', 'OpenSans'),
    NotoFont('Source Serif', 'SourceSerif4'),
    NotoFont('EB Garamond', 'EBGaramond'),
    NotoFont('Patrick Hand', 'PatrickHand'),
    NotoFont('Permanent Marker', 'PermanentMarker'),
    NotoFont('Press Start (pixel)', 'PressStart2P'),
    NotoFont('Orbitron', 'Orbitron'),
    NotoFont('Great Vibes', 'GreatVibes'),
    NotoFont('JetBrains Mono', 'JetBrainsMono'),
    NotoFont('Baloo', 'Baloo2'),
    NotoFont('VT323 (pixel)', 'VT323'),
    NotoFont('Silkscreen (pixel)', 'Silkscreen'),
    NotoFont('Pixelify (pixel)', 'PixelifySans'),
    NotoFont('Jersey (pixel)', 'Jersey10'),
    NotoFont('Bitter', 'Bitter'),
    NotoFont('Lilita One', 'LilitaOne'),
    NotoFont('Chewy', 'Chewy'),
    NotoFont('Gloria', 'GloriaHallelujah'),
    NotoFont('Courgette', 'Courgette'),
    NotoFont('Sacramento', 'Sacramento'),
    NotoFont('Space Mono', 'SpaceMono'),
    NotoFont('Archivo Black', 'ArchivoBlack'),
    NotoFont('Barlow', 'Barlow'),
    NotoFont('Kanit', 'Kanit'),
    NotoFont('Comic Neue', 'ComicNeue'),
    NotoFont('Special Elite', 'SpecialElite'),
    NotoFont('Bungee', 'Bungee'),
    NotoFont('Monoton', 'Monoton'),
    NotoFont('Mulish', 'Mulish'),
    NotoFont('Yeseva One', 'YesevaOne'),
    NotoFont('DM Sans', 'DMSans'),
    NotoFont('Work Sans', 'WorkSans'),
    NotoFont('Creepster', 'Creepster'),
    NotoFont('Zilla Slab', 'ZillaSlab'),
    NotoFont('Crimson Pro', 'CrimsonPro'),
  ];

  static const noteColors = <Color>[
    Color(0x00000000),
    Color(0xFFFFE39D),
    Color(0xFFFFC8B8),
    Color(0xFFFFC6D8),
    Color(0xFFE6CBFF),
    Color(0xFFC9D8FF),
    Color(0xFFBDEAFF),
    Color(0xFFBFEDE3),
    Color(0xFFCDEBBE),
    Color(0xFFE4E7AB),
    Color(0xFFE1D5C8),
    Color(0xFFD8DDE3),
    // 4.5.3: mais 10 cores vívidas para colorir a nota (no final, para não
    // mudar os índices salvos). Vivas, mas claras o bastante para o texto
    // escuro continuar legível.
    Color(0xFFFFD600),
    Color(0xFFFFAB40),
    Color(0xFFFF8A65),
    Color(0xFFFF80AB),
    Color(0xFFB388FF),
    Color(0xFF82B1FF),
    Color(0xFF84FFFF),
    Color(0xFF69F0AE),
    Color(0xFFB2FF59),
    Color(0xFFA7FFEB),
  ];

  static const textColors = <Color>[
    Colors.transparent,
    Colors.white,
    Color(0xFF171717),
    Color(0xFFFFD54F),
    Color(0xFFFF8A80),
    Color(0xFF80DEEA),
    Color(0xFFCE93D8),
    Color(0xFFA5D6A7),
    Color(0xFFFFAB91),
    // 4.5.3: mais 6 cores vívidas para texto/marca-texto (no final, para não
    // mudar os índices salvos).
    Color(0xFFFF2E63),
    Color(0xFF00E676),
    Color(0xFF2979FF),
    Color(0xFFFFEA00),
    Color(0xFF651FFF),
    Color(0xFFFF1744),
  ];

  static const wallpaperPaths = <String>[
    '',
    'assets/wallpapers/stars.png',
    'assets/wallpapers/forest.png',
    'assets/wallpapers/ocean.png',
    'assets/wallpapers/flowers.png',
    'assets/wallpapers/aurora.png',
    'assets/wallpapers/waterfall.png',
    'assets/wallpapers/cherry.png',
    'assets/wallpapers/lake.png',
    'assets/wallpapers/rain.png',
    'assets/wallpapers/nebula.png',
    'assets/wallpapers/supercar.png',
    'assets/wallpapers/fire_dragon.png',
    'assets/wallpapers/eternum.png',
    'assets/wallpapers/overtake.png',
    'assets/wallpapers/pixel_valley.png',
    'assets/wallpapers/moon_knight.png',
    'assets/wallpapers/crystal_kingdom.png',
    'assets/wallpapers/black_hole.png',
    'assets/wallpapers/neon_city.png',
    'assets/wallpapers/celestial_dragon.png',
    'assets/wallpapers/por_do_sol.jpg',
    'assets/wallpapers/synthwave.jpg',
    'assets/wallpapers/noite_na_serra.jpg',
    'assets/wallpapers/ondas.jpg',
    'assets/wallpapers/bokeh.jpg',
    'assets/wallpapers/dunas.jpg',
    'assets/wallpapers/low_poly.jpg',
    'assets/wallpapers/via_lactea.jpg',
    'assets/wallpapers/fundo_do_mar.jpg',
    'assets/wallpapers/algodao_doce.jpg',
    // Fotos reais em domínio público ou CC0 (créditos em CREDITOS.txt).
    'assets/wallpapers/foto_rio_de_janeiro.jpg',
    'assets/wallpapers/foto_lago_moraine.jpg',
    'assets/wallpapers/foto_aurora_alasca.jpg',
    'assets/wallpapers/foto_lago_montanha.jpg',
    'assets/wallpapers/foto_natureza.jpg',
    'assets/wallpapers/foto_fonte_termal.jpg',
    'assets/wallpapers/foto_lava.jpg',
    'assets/wallpapers/foto_bolha_gelo.jpg',
    'assets/wallpapers/foto_arco_do_triunfo.jpg',
    'assets/wallpapers/foto_tetons.jpg',
  ];

  static const wallpaperNames = <String>[
    'Sem foto',
    'Estrelas',
    'Floresta',
    'Oceano',
    'Flores',
    'Aurora',
    'Cachoeira',
    'Cerejeiras',
    'Lago alpino',
    'Chuva',
    'Nebulosa',
    'Supercarro',
    'Dragão de fogo',
    'Reino de fantasia',
    'Ultrapassagem',
    'Vale pixelado',
    'Cavaleiro lunar',
    'Reino de cristal',
    'Buraco negro',
    'Cidade neon',
    'Dragão celestial',
    'Pôr do sol',
    'Synthwave',
    'Noite na serra',
    'Ondas',
    'Luzes',
    'Dunas',
    'Mosaico',
    'Via Láctea',
    'Fundo do mar',
    'Algodão-doce',
    'Rio de Janeiro',
    'Lago Moraine',
    'Aurora no Alasca',
    'Lago na montanha',
    'Vale verde',
    'Fonte termal',
    'Lava',
    'Bolha congelada',
    'Arco do Triunfo',
    'Tetons (P&B)',
  ];

  static int safeFontIndex(int index) =>
      index.clamp(0, fonts.length - 1).toInt();
  static int safeAccentIndex(int index) =>
      index.clamp(0, accents.length - 1).toInt();
  static int safeNoteColorIndex(int index) =>
      index.clamp(0, noteColors.length - 1).toInt();
  static int safeTextColorIndex(int index) =>
      index.clamp(0, textColors.length - 1).toInt();
  /// Acessibilidade: fonte que vence todas as outras no app (Lexend), ou
  /// null para cada lugar usar a sua. Quem liga e desliga é o tema.
  static String? readingFamily;

  static String? familyAt(int index) =>
      readingFamily ?? fonts[safeFontIndex(index)].family;
}
