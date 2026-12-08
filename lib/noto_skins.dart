import 'package:flutter/material.dart';

import 'noto_models.dart';

/// Skins mudam a "cara" do app inteiro: cantos, bordas, sombras, fonte e,
/// em algumas, as cores. São o único conjunto de aparências do app (desde
/// a 4.5.2 os antigos "Temas prontos" viraram skins aqui). A cor de
/// destaque da paleta da skin é só o padrão: quando o usuário escolhe uma
/// cor em Ajustes > Cor de destaque, a escolha dele vence a da skin
/// (ver `accentCustom` em AppStore e `notoTheme`).
class NotoSkin {
  const NotoSkin({
    required this.name,
    required this.description,
    this.radius = 1,
    this.border = 1,
    this.hardShadow = false,
    this.font,
    this.palette,
    this.glow = false,
    this.preview = const [Color(0xFFF8F8FA), Color(0xFF7C3AED), Color(0xFF1A1A1F)],
  });

  final String name;
  final String description;

  /// Multiplica todos os cantos arredondados (0 = quadrado, pixelado).
  final double radius;

  /// Espessura das bordas.
  final double border;

  /// Sombra dura deslocada, sem desfoque (estilo pixel e brutalista).
  final bool hardShadow;

  /// Fonte da skin; null = usa a fonte escolhida nos Ajustes.
  final String? font;

  /// Cores próprias; null = usa o tema e a cor de destaque do usuário.
  final SkinPalette? palette;

  /// Brilho colorido nas bordas (neon).
  final bool glow;

  /// Três cores para a miniatura na escolha da skin.
  final List<Color> preview;

  static const all = <NotoSkin>[
    NotoSkin(
      name: 'Padrão',
      description: 'O Noto de sempre',
    ),
    NotoSkin(
      name: 'Pixelada',
      description: 'Cantos quadrados, bordas grossas e fonte de videogame',
      radius: 0,
      border: 2,
      hardShadow: true,
      font: 'PixelifySans',
      preview: [Color(0xFF2B2D42), Color(0xFFFFB703), Color(0xFFFFFFFF)],
    ),
    NotoSkin(
      name: 'Game Boy',
      description: 'Verdinho de tela antiga, todo em pixel',
      radius: 0,
      border: 2,
      hardShadow: true,
      font: 'PixelifySans',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFC4CFA1),
        raised: Color(0xFFD5DEB4),
        text: Color(0xFF0F380F),
        muted: Color(0xFF306230),
        line: Color(0xFF0F380F),
        accent: Color(0xFF306230),
      ),
      preview: [Color(0xFFC4CFA1), Color(0xFF306230), Color(0xFF0F380F)],
    ),
    NotoSkin(
      name: 'Terminal',
      description: 'Preto e verde, como um computador antigo',
      radius: 0,
      border: 1,
      font: 'VT323',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF050805),
        raised: Color(0xFF0B140B),
        text: Color(0xFF7CFC7C),
        muted: Color(0xFF3FAF3F),
        line: Color(0xFF1F5F1F),
        accent: Color(0xFF39FF14),
      ),
      preview: [Color(0xFF050805), Color(0xFF39FF14), Color(0xFF7CFC7C)],
    ),
    NotoSkin(
      name: 'Neon',
      description: 'Escuro com bordas brilhando',
      radius: 1.2,
      border: 1.5,
      glow: true,
      font: 'Orbitron',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B0820),
        raised: Color(0xFF151036),
        text: Color(0xFFF2EEFF),
        muted: Color(0xFFB3A8E0),
        line: Color(0xFFFF2BD6),
        accent: Color(0xFF00F0FF),
      ),
      preview: [Color(0xFF0B0820), Color(0xFFFF2BD6), Color(0xFF00F0FF)],
    ),
    NotoSkin(
      name: 'Brutalista',
      description: 'Bordas pretas grossas e sombra marcada',
      radius: .3,
      border: 2.5,
      hardShadow: true,
      font: 'SpaceGrotesk',
      preview: [Color(0xFFFFF4D6), Color(0xFFFF5A1F), Color(0xFF111111)],
    ),
    NotoSkin(
      name: 'Caderno',
      description: 'Papel creme e letra de livro',
      radius: .5,
      font: 'Lora',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF6EEDC),
        raised: Color(0xFFFFF9EC),
        text: Color(0xFF3B2F25),
        muted: Color(0xFF7A6652),
        line: Color(0xFFD9C8A8),
        accent: Color(0xFFB4532A),
      ),
      preview: [Color(0xFFF6EEDC), Color(0xFFB4532A), Color(0xFF3B2F25)],
    ),
    NotoSkin(
      name: 'Bolha',
      description: 'Tudo bem redondinho e fofo',
      radius: 2.2,
      font: 'Fredoka',
      preview: [Color(0xFFFFF0F6), Color(0xFFFF6FB5), Color(0xFF4A2340)],
    ),
    NotoSkin(
      name: 'Oceano',
      description: 'Azul profundo, brilho teal',
      radius: 1.4,
      border: 1,
      glow: true,
      font: 'Sora',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0A1F2E),
        raised: Color(0xFF123A52),
        text: Color(0xFFE6F4F1),
        muted: Color(0xFF8FB8B3),
        line: Color(0xFF2DD4BF),
        accent: Color(0xFF2DD4BF),
      ),
      preview: [Color(0xFF0A1F2E), Color(0xFF2DD4BF), Color(0xFFE6F4F1)],
    ),
    NotoSkin(
      name: 'Pôr do Sol',
      description: 'Quentinho, laranja e rosa',
      radius: 1.6,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF1E6),
        raised: Color(0xFFFFE4C7),
        text: Color(0xFF4A2C1A),
        muted: Color(0xFF8A6A55),
        line: Color(0xFFFFB08A),
        accent: Color(0xFFFF6B35),
      ),
      preview: [Color(0xFFFFF1E6), Color(0xFFFF6B35), Color(0xFF4A2C1A)],
    ),
    NotoSkin(
      name: 'Floresta',
      description: 'Verde escuro, letra de livro',
      radius: 0.8,
      border: 1,
      font: 'Merriweather',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0E1F14),
        raised: Color(0xFF1A3324),
        text: Color(0xFFE8F5E9),
        muted: Color(0xFF9DB8A6),
        line: Color(0xFF2E5D3A),
        accent: Color(0xFF7BC47F),
      ),
      preview: [Color(0xFF0E1F14), Color(0xFF7BC47F), Color(0xFFE8F5E9)],
    ),
    NotoSkin(
      name: 'Quadrinhos',
      description: 'Amarelo, preto e rosa choque',
      radius: 0.4,
      border: 2.5,
      hardShadow: true,
      font: 'Bangers',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF3B0),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF111111),
        muted: Color(0xFF555555),
        line: Color(0xFF111111),
        accent: Color(0xFFFF2E63),
      ),
      preview: [Color(0xFFFFF3B0), Color(0xFFFF2E63), Color(0xFF111111)],
    ),
    NotoSkin(
      name: 'Noite Estrelada',
      description: 'Azul-noite com amarelo estrela e brilho',
      radius: 1.2,
      border: 1,
      glow: true,
      font: 'Outfit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B1026),
        raised: Color(0xFF1A2340),
        text: Color(0xFFF2F4FF),
        muted: Color(0xFF9AA3C7),
        line: Color(0xFFFFD166),
        accent: Color(0xFFFFD166),
      ),
      preview: [Color(0xFF0B1026), Color(0xFFFFD166), Color(0xFFF2F4FF)],
    ),
    // 4.5.2: os "Temas prontos" viraram skins — as skins agora são o único
    // conjunto de aparências do app. Cada preset antigo sem skin
    // equivalente virou uma skin aqui, com a mesma cor de destaque, fonte,
    // claro/escuro e cantos do preset. Mapa dos presets antigos:
    // Noto -> Padrão | Papel -> Caderno | Oceano -> Oceano |
    // Floresta -> Floresta | Pôr do sol -> Pôr do Sol | Neon -> Neon.
    // Os presets não guardavam nada salvo (só mudavam modo, cor, fonte,
    // preto puro e cantos na hora), então não há migração de dados: quem
    // já tinha um preset aplicado continua com os mesmos ajustes salvos,
    // e pode escolher a skin correspondente aqui.
    NotoSkin(
      name: 'Meia-noite',
      description: 'Escuro total, azul índigo',
      radius: 0.6,
      border: 1,
      font: 'Inter',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF000000),
        raised: Color(0xFF101014),
        text: Color(0xFFF2F2F5),
        muted: Color(0xFF9A9AA5),
        line: Color(0xFF2A2A33),
        accent: Color(0xFF6366F1),
      ),
      preview: [Color(0xFF000000), Color(0xFF6366F1), Color(0xFFF2F2F5)],
    ),
    NotoSkin(
      name: 'Chiclete',
      description: 'Rosa chiclete, bem redondinho',
      radius: 1.6,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF0F6),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF4A2340),
        muted: Color(0xFF9A6A8A),
        line: Color(0xFFF5C6DD),
        accent: Color(0xFFEC4899),
      ),
      preview: [Color(0xFFFFF0F6), Color(0xFFEC4899), Color(0xFF4A2340)],
    ),
    NotoSkin(
      name: 'Código',
      description: 'Preto total, verde de código',
      radius: 0.25,
      border: 1,
      font: 'FiraCode',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF000000),
        raised: Color(0xFF0B0F0B),
        text: Color(0xFFD6F5D6),
        muted: Color(0xFF7AB87A),
        line: Color(0xFF1F3D1F),
        accent: Color(0xFF22C55E),
      ),
      preview: [Color(0xFF000000), Color(0xFF22C55E), Color(0xFFD6F5D6)],
    ),
    NotoSkin(
      name: 'Lavanda',
      description: 'Lilás claro, cantos redondos',
      radius: 1.6,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3EFFA),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF33294D),
        muted: Color(0xFF7A6E99),
        line: Color(0xFFD9CFF2),
        accent: Color(0xFFA855F7),
      ),
      preview: [Color(0xFFF3EFFA), Color(0xFFA855F7), Color(0xFF33294D)],
    ),
    NotoSkin(
      name: 'Café',
      description: 'Marrom de café, letra clássica',
      radius: 0.6,
      border: 1,
      font: 'DMSerifDisplay',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF5EDE3),
        raised: Color(0xFFFFF8EF),
        text: Color(0xFF3A2A1A),
        muted: Color(0xFF8A7360),
        line: Color(0xFFD9C8B4),
        accent: Color(0xFFF97316),
      ),
      preview: [Color(0xFFF5EDE3), Color(0xFFF97316), Color(0xFF3A2A1A)],
    ),
    NotoSkin(
      name: 'Menta',
      description: 'Verde menta claro e redondo',
      radius: 1.6,
      border: 1,
      font: 'Manrope',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEAF7F0),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF123B2C),
        muted: Color(0xFF5E8570),
        line: Color(0xFFBFE3D2),
        accent: Color(0xFF14B8A6),
      ),
      preview: [Color(0xFFEAF7F0), Color(0xFF14B8A6), Color(0xFF123B2C)],
    ),
    NotoSkin(
      name: 'Cereja',
      description: 'Vermelho cereja no escuro',
      radius: 1,
      border: 1,
      font: 'Playfair',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1E0E14),
        raised: Color(0xFF2E1620),
        text: Color(0xFFFFE8EC),
        muted: Color(0xFFC08A97),
        line: Color(0xFF5C2A38),
        accent: Color(0xFFF43F5E),
      ),
      preview: [Color(0xFF1E0E14), Color(0xFFF43F5E), Color(0xFFFFE8EC)],
    ),
    NotoSkin(
      name: 'Gelo',
      description: 'Azul gelo, levinho',
      radius: 0.6,
      border: 1,
      font: 'Urbanist',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEFF7FA),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF12303A),
        muted: Color(0xFF5E7F8A),
        line: Color(0xFFC2DEE8),
        accent: Color(0xFF06B6D4),
      ),
      preview: [Color(0xFFEFF7FA), Color(0xFF06B6D4), Color(0xFF12303A)],
    ),
    NotoSkin(
      name: 'Grafite',
      description: 'Cinza grafite, cantos retos',
      radius: 0.25,
      border: 1,
      font: 'Rubik',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1A1C20),
        raised: Color(0xFF23262C),
        text: Color(0xFFEDEFF2),
        muted: Color(0xFF9AA1AB),
        line: Color(0xFF34383F),
        accent: Color(0xFF2563EB),
      ),
      preview: [Color(0xFF1A1C20), Color(0xFF2563EB), Color(0xFFEDEFF2)],
    ),
    NotoSkin(
      name: 'Limão',
      description: 'Amarelo limão, bem redondo',
      radius: 1.6,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFBFBEF),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF2E3312),
        muted: Color(0xFF7A8148),
        line: Color(0xFFE0E5B0),
        accent: Color(0xFF84CC16),
      ),
      preview: [Color(0xFFFBFBEF), Color(0xFF84CC16), Color(0xFF2E3312)],
    ),
    // 4.5.2: mais 10 skins (brinde)
    NotoSkin(
      name: 'Vulcão',
      description: 'Lava, cinza e brasa',
      radius: 0.8,
      border: 1.5,
      glow: true,
      font: 'ArchivoBlack',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1A0A08),
        raised: Color(0xFF2B120C),
        text: Color(0xFFFFE8D6),
        muted: Color(0xFFD8A08A),
        line: Color(0xFFFF4500),
        accent: Color(0xFFFF6B00),
      ),
      preview: [Color(0xFF1A0A08), Color(0xFFFF6B00), Color(0xFFFFE8D6)],
    ),
    NotoSkin(
      name: 'Aurora Boreal',
      description: 'Verde e roxo dançando no céu',
      radius: 1.5,
      border: 1,
      glow: true,
      font: 'WorkSans',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF04121F),
        raised: Color(0xFF0A2438),
        text: Color(0xFFE0FFF4),
        muted: Color(0xFF8FD8C0),
        line: Color(0xFF00E5A0),
        accent: Color(0xFF00E5A0),
      ),
      preview: [Color(0xFF04121F), Color(0xFF00E5A0), Color(0xFFE0FFF4)],
    ),
    NotoSkin(
      name: 'Deserto',
      description: 'Areia quente e sol de meio-dia',
      radius: 1.1,
      border: 1,
      font: 'ZillaSlab',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFAF0DC),
        raised: Color(0xFFFFFBF0),
        text: Color(0xFF4A2F14),
        muted: Color(0xFF8A6F4D),
        line: Color(0xFFD9A441),
        accent: Color(0xFFC97B1A),
      ),
      preview: [Color(0xFFFAF0DC), Color(0xFFC97B1A), Color(0xFF4A2F14)],
    ),
    NotoSkin(
      name: 'Sakura',
      description: 'Rosa de flor de cerejeira',
      radius: 1.7,
      border: 1,
      font: 'Courgette',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF0F5),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF4A1F2E),
        muted: Color(0xFF9A6A7A),
        line: Color(0xFFFFB7C9),
        accent: Color(0xFFFF7BAC),
      ),
      preview: [Color(0xFFFFF0F5), Color(0xFFFF7BAC), Color(0xFF4A1F2E)],
    ),
    NotoSkin(
      name: 'Abóbora',
      description: 'Halloween, laranja e arrepio',
      radius: 0.6,
      border: 2,
      hardShadow: true,
      font: 'Creepster',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF140B02),
        raised: Color(0xFF241505),
        text: Color(0xFFFFE9C9),
        muted: Color(0xFFC99A5A),
        line: Color(0xFF7A4A12),
        accent: Color(0xFFFF8C00),
      ),
      preview: [Color(0xFF140B02), Color(0xFFFF8C00), Color(0xFFFFE9C9)],
    ),
    NotoSkin(
      name: 'Inverno',
      description: 'Neve, gelo e azul frio',
      radius: 1.4,
      border: 1,
      font: 'DMSans',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF2F7FB),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF1E2E3A),
        muted: Color(0xFF6A7F8F),
        line: Color(0xFFB8D4E8),
        accent: Color(0xFF4A90D9),
      ),
      preview: [Color(0xFFF2F7FB), Color(0xFF4A90D9), Color(0xFF1E2E3A)],
    ),
    NotoSkin(
      name: 'Uva',
      description: 'Roxo profundo de uva madura',
      radius: 1.3,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1E0E2E),
        raised: Color(0xFF2E1845),
        text: Color(0xFFF0E6FF),
        muted: Color(0xFFB39DD8),
        line: Color(0xFF7B4BA6),
        accent: Color(0xFF9D4EDD),
      ),
      preview: [Color(0xFF1E0E2E), Color(0xFF9D4EDD), Color(0xFFF0E6FF)],
    ),
    NotoSkin(
      name: 'Praia',
      description: 'Areia, mar e sol de verão',
      radius: 1.8,
      border: 1,
      font: 'Caveat',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF8E7),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF1F3A3A),
        muted: Color(0xFF5F7A7A),
        line: Color(0xFF7FD1C0),
        accent: Color(0xFF00A896),
      ),
      preview: [Color(0xFFFFF8E7), Color(0xFF00A896), Color(0xFF1F3A3A)],
    ),
    NotoSkin(
      name: 'Pântano',
      description: 'Verde neon no brejo escuro',
      radius: 0.7,
      border: 1,
      glow: true,
      font: 'SpecialElite',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0E1A0C),
        raised: Color(0xFF1A2E16),
        text: Color(0xFFE2F5D0),
        muted: Color(0xFF8FAF7A),
        line: Color(0xFF3E6B2F),
        accent: Color(0xFF7CFC00),
      ),
      preview: [Color(0xFF0E1A0C), Color(0xFF7CFC00), Color(0xFFE2F5D0)],
    ),
    NotoSkin(
      name: 'Vinho',
      description: 'Vinho tinto, elegante e escuro',
      radius: 1.0,
      border: 1,
      font: 'CrimsonPro',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1F0A12),
        raised: Color(0xFF33101E),
        text: Color(0xFFF9E8EC),
        muted: Color(0xFFC08A9A),
        line: Color(0xFF722F45),
        accent: Color(0xFFB3123F),
      ),
      preview: [Color(0xFF1F0A12), Color(0xFFB3123F), Color(0xFFF9E8EC)],
    ),
  ];

  static int safeIndex(int index) =>
      index >= 0 && index < all.length ? index : 0;

  /// Skin em uso. O app tem uma loja só, então guardar aqui é seguro; a tela
  /// é reconstruída inteira quando a skin muda.
  static NotoSkin current = all.first;

  bool get isPixel => radius == 0;
}

class SkinPalette {
  const SkinPalette({
    required this.dark,
    required this.surface,
    required this.raised,
    required this.text,
    required this.muted,
    required this.line,
    required this.accent,
  });

  final bool dark;
  final Color surface;
  final Color raised;
  final Color text;
  final Color muted;
  final Color line;
  final Color accent;
}

/// Canto arredondado que respeita a skin (0 na pixelada).
BorderRadius skinRadius(double r) =>
    BorderRadius.circular(r * NotoSkin.current.radius);

Radius skinRad(double r) => Radius.circular(r * NotoSkin.current.radius);

/// Sombra da skin: dura e deslocada (pixel/brutal), brilho (neon) ou nenhuma.
List<BoxShadow> skinShadow(Color line, Color accent) {
  final skin = NotoSkin.current;
  if (skin.hardShadow) {
    return [BoxShadow(color: line, offset: const Offset(3, 3))];
  }
  if (skin.glow) {
    return [
      BoxShadow(color: accent.withValues(alpha: .35), blurRadius: 10),
    ];
  }
  return const [];
}

/// Miniatura de uma skin para a tela de escolha.
class SkinPreview extends StatelessWidget {
  const SkinPreview({super.key, required this.skin, this.selected = false});
  final NotoSkin skin;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final bg = skin.preview[0];
    final accent = skin.preview[1];
    final ink = skin.preview[2];
    final r = BorderRadius.circular(10 * skin.radius);
    final shadow = skin.hardShadow
        ? [BoxShadow(color: ink, offset: const Offset(3, 3))]
        : skin.glow
        ? [BoxShadow(color: accent.withValues(alpha: .6), blurRadius: 8)]
        : <BoxShadow>[];
    return Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: r,
        border: Border.all(
          color: selected ? accent : ink.withValues(alpha: .5),
          width: selected ? 3 : skin.border,
        ),
        boxShadow: shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aa',
            style: TextStyle(
              fontFamily: skin.font,
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          const Spacer(),
          Container(
            height: 8,
            width: 38,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4 * skin.radius),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estilos dos widgets da tela inicial.
const widgetStyles = <String>[
  'Igual ao app',
  'Noite',
  'Claro',
  'Cor viva',
  'Vidro',
  'Pixel',
  'Aurora',
];

/// Cores que os widgets usam (o Android só pinta, quem decide é o app).
/// [skinIndex], [accentIndex] e [style] vêm da loja; separado para testar.
Map<String, String> widgetColorsFor({
  required int style,
  required int skinIndex,
  required int accentIndex,
  bool accentCustom = false,
}) {
  final skin = NotoSkin.all[NotoSkin.safeIndex(skinIndex)];
  final pal = skin.palette;
  // Mesmo regra do app (notoTheme): a cor escolhida pelo usuário vence a
  // cor da skin quando ele já escolheu uma; até lá, vale a da skin.
  final accent = accentCustom
      ? NotoAppearance
            .accents[accentIndex.clamp(0, NotoAppearance.accents.length - 1)]
            .color
      : pal?.accent ??
          NotoAppearance
              .accents[
                  accentIndex.clamp(0, NotoAppearance.accents.length - 1)]
              .color;
  final onAccent =
      accent.computeLuminance() > .5 ? const Color(0xFF111111) : Colors.white;
  var mode = style.clamp(0, widgetStyles.length - 1);
  var square = mode == 5;
  Color bg, text, soft, tag, button, onButton, glow, edge;
  if (mode == 0 && pal != null) {
    // Segue a skin: as cores dela, quadrado se for pixelada. Mas se o
    // usuário escolheu uma cor de destaque, ela vence a da skin também aqui.
    final skinAccent = accentCustom ? accent : pal.accent;
    square = skin.isPixel;
    bg = pal.surface.withValues(alpha: .96);
    text = pal.text;
    soft = pal.muted;
    tag = skinAccent;
    button = skinAccent;
    onButton = pal.dark ? pal.surface : Colors.white;
    glow = skinAccent.withValues(alpha: pal.dark ? .30 : .18);
    edge = pal.line.withValues(alpha: square ? .9 : .45);
  } else {
    if (mode == 0) {
      square = skin.isPixel;
      mode = 1;
    }
    switch (mode) {
      case 2: // Claro
        bg = Color.alphaBlend(accent.withValues(alpha: .07), Colors.white)
            .withValues(alpha: .97);
        text = const Color(0xFF1A1A1F);
        soft = const Color(0xFF5E5E68);
        tag = accent.computeLuminance() > .3
            ? Color.lerp(accent, Colors.black, .35)!
            : accent;
        button = accent;
        onButton = onAccent;
        glow = accent.withValues(alpha: .20);
        edge = Colors.black.withValues(alpha: .10);
      case 3: // Cor viva
        bg = Color.lerp(accent, Colors.black, .12)!;
        text = onAccent;
        soft = onAccent.withValues(alpha: .78);
        tag = onAccent.withValues(alpha: .85);
        button = onAccent;
        onButton = bg;
        glow = Colors.white.withValues(alpha: .28);
        edge = Colors.white.withValues(alpha: .22);
      case 4: // Vidro
        bg = const Color(0xFF0E0E12).withValues(alpha: .42);
        text = Colors.white;
        soft = Colors.white.withValues(alpha: .80);
        tag = Color.lerp(accent, Colors.white, .55)!;
        button = accent;
        onButton = onAccent;
        glow = accent.withValues(alpha: .22);
        edge = Colors.white.withValues(alpha: .35);
      case 6: // Aurora
        bg = Color.alphaBlend(
          const Color(0xFFFF6FB5).withValues(alpha: .18),
          const Color(0xFF1B1035),
        ).withValues(alpha: .95);
        text = Colors.white;
        soft = const Color(0xFFE3D9F5);
        tag = const Color(0xFF00E5FF);
        button = const Color(0xFFFF6FB5);
        onButton = Colors.white;
        glow = const Color(0xFF9D4EDD).withValues(alpha: .45);
        edge = const Color(0xFF00E5FF).withValues(alpha: .35);
      default: // Noite (e Pixel, que é a noite quadradinha)
        bg = Color.alphaBlend(
          accent.withValues(alpha: .22),
          const Color(0xFF141218),
        ).withValues(alpha: .95);
        text = Colors.white;
        soft = const Color(0xFFE8E3ED);
        tag = Color.lerp(accent, Colors.white, .45)!;
        button = accent;
        onButton = onAccent;
        glow = accent.withValues(alpha: square ? .0 : .34);
        edge = square
            ? Color.lerp(accent, Colors.white, .3)!
            : Colors.white.withValues(alpha: .14);
    }
  }
  String argb(Color c) => '${c.toARGB32()}';
  return {
    'widget_bg': argb(bg),
    'widget_text': argb(text),
    'widget_text_soft': argb(soft),
    'widget_accent': argb(accent),
    'widget_accent_soft': argb(tag),
    'widget_on_accent': argb(onAccent),
    'widget_button': argb(button),
    'widget_on_button': argb(onButton),
    'widget_glow': argb(glow),
    'widget_edge': argb(edge),
    'widget_square': square ? '1' : '0',
  };
}
