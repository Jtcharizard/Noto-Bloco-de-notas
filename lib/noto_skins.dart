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
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF101014),
        raised: Color(0xFF1C1C22),
        text: Color(0xFFF4F4F7),
        muted: Color(0xFF9D9FAB),
        line: Color(0xFF30303A),
        accent: Color(0xFF7B61FF),
      ),
      preview: [Color(0xFF101014), Color(0xFF7B61FF), Color(0xFFF4F4F7)],
    ),
    NotoSkin(
      name: 'Pixelada',
      description: 'Cantos quadrados, bordas grossas e fonte de videogame',
      radius: 0,
      border: 2,
      hardShadow: true,
      font: 'PressStart2P',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF23232F),
        raised: Color(0xFF2E2E40),
        text: Color(0xFFE0F7FF),
        muted: Color(0xFF8EA0B5),
        line: Color(0xFF00E5FF),
        accent: Color(0xFF00E5FF),
      ),
      preview: [Color(0xFF23232F), Color(0xFF00E5FF), Color(0xFFE0F7FF)],
    ),
    NotoSkin(
      name: 'Game Boy',
      description: 'Verdinho de tela antiga, todo em pixel',
      radius: 0,
      border: 2,
      hardShadow: true,
      font: 'VT323',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFF9BBC0F),
        raised: Color(0xFF8BAC0F),
        text: Color(0xFF071F07),
        muted: Color(0xFF306230),
        line: Color(0xFF306230),
        accent: Color(0xFF306230),
      ),
      preview: [Color(0xFF9BBC0F), Color(0xFF306230), Color(0xFF0F380F)],
    ),
    NotoSkin(
      name: 'Terminal',
      description: 'Preto e verde, como um computador antigo',
      radius: 0,
      border: 1,
      font: 'JetBrainsMono',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF000800),
        raised: Color(0xFF021202),
        text: Color(0xFF33FF66),
        muted: Color(0xFF4ADE80),
        line: Color(0xFF145214),
        accent: Color(0xFF33FF66),
      ),
      preview: [Color(0xFF000800), Color(0xFF33FF66), Color(0xFF33FF66)],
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
        surface: Color(0xFF0D0221),
        raised: Color(0xFF1A0533),
        text: Color(0xFFFFFFFF),
        muted: Color(0xFFD8B4FE),
        line: Color(0xFF7E2A8F),
        accent: Color(0xFFFF2FB3),
      ),
      preview: [Color(0xFF0D0221), Color(0xFFFF2FB3), Color(0xFFFFFFFF)],
    ),
    NotoSkin(
      name: 'Brutalista',
      description: 'Bordas pretas grossas e sombra marcada',
      radius: .3,
      border: 2.5,
      hardShadow: true,
      font: 'ArchivoBlack',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF2EFE6),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF111111),
        muted: Color(0xFF55524A),
        line: Color(0xFF111111),
        accent: Color(0xFFFF4B2E),
      ),
      preview: [Color(0xFFF2EFE6), Color(0xFFFF4B2E), Color(0xFF111111)],
    ),
    NotoSkin(
      name: 'Caderno',
      description: 'Papel creme e letra de livro',
      radius: .5,
      font: 'Caveat',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF6F2E8),
        raised: Color(0xFFFFFDF5),
        text: Color(0xFF26221A),
        muted: Color(0xFF6B6350),
        line: Color(0xFFD9D2BF),
        accent: Color(0xFF2979FF),
      ),
      preview: [Color(0xFFF6F2E8), Color(0xFF2979FF), Color(0xFF26221A)],
    ),
    NotoSkin(
      name: 'Bolha',
      description: 'Tudo bem redondinho e fofo',
      radius: 2.2,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFD9F3FF),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF1E1B2E),
        muted: Color(0xFF6D6A85),
        line: Color(0xFFC4B5FD),
        accent: Color(0xFF7C4DFF),
      ),
      preview: [Color(0xFFD9F3FF), Color(0xFF7C4DFF), Color(0xFF1E1B2E)],
    ),
    NotoSkin(
      name: 'Oceano',
      description: 'Azul profundo, brilho teal',
      radius: 1.4,
      border: 1,
      glow: true,
      font: 'Raleway',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF02182E),
        raised: Color(0xFF044A6B),
        text: Color(0xFFEAFCFF),
        muted: Color(0xFF9FDCEC),
        line: Color(0xFF1A7A8C),
        accent: Color(0xFF38BDF8),
      ),
      preview: [Color(0xFF02182E), Color(0xFF38BDF8), Color(0xFFEAFCFF)],
    ),
    NotoSkin(
      name: 'Pôr do Sol',
      description: 'Quentinho, laranja e rosa',
      radius: 1.6,
      border: 1,
      font: 'Poppins',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2B0A4A),
        raised: Color(0xFF3D0F63),
        text: Color(0xFFFFF7ED),
        muted: Color(0xFFFBCFE8),
        line: Color(0xFF8F1F74),
        accent: Color(0xFFFFB300),
      ),
      preview: [Color(0xFF2B0A4A), Color(0xFFFFB300), Color(0xFFFFF7ED)],
    ),
    NotoSkin(
      name: 'Floresta',
      description: 'Verde escuro, letra de livro',
      radius: 0.8,
      border: 1,
      font: 'Lora',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B3D2E),
        raised: Color(0xFF14532D),
        text: Color(0xFFECFDF5),
        muted: Color(0xFF86EFAC),
        line: Color(0xFF166534),
        accent: Color(0xFF86EFAC),
      ),
      preview: [Color(0xFF0B3D2E), Color(0xFF86EFAC), Color(0xFFECFDF5)],
    ),
    NotoSkin(
      name: 'Espaço',
      description: 'Planetas, foguete e estrelas',
      radius: 1.4,
      border: 1,
      glow: true,
      font: 'Orbitron',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF070B1E),
        raised: Color(0xFF121836),
        text: Color(0xFFEEF1FF),
        muted: Color(0xFFA3ACD6),
        line: Color(0xFF2A3366),
        accent: Color(0xFF8B9CFF),
      ),
      preview: [Color(0xFF070B1E), Color(0xFF8B9CFF), Color(0xFFEEF1FF)],
    ),
    NotoSkin(
      name: 'Noite Estrelada',
      description: 'Azul-noite com amarelo estrela e brilho',
      radius: 1.2,
      border: 1,
      glow: true,
      font: 'Playfair',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B1E4B),
        raised: Color(0xFF1D3A7A),
        text: Color(0xFFFFFBEB),
        muted: Color(0xFFBFDBFE),
        line: Color(0xFF3556A8),
        accent: Color(0xFFFFD23E),
      ),
      preview: [Color(0xFF0B1E4B), Color(0xFFFFD23E), Color(0xFFFFFBEB)],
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
        surface: Color(0xFF04050A),
        raised: Color(0xFF0D1120),
        text: Color(0xFFE8ECF7),
        muted: Color(0xFF8B96B5),
        line: Color(0xFF232C47),
        accent: Color(0xFF93C5FD),
      ),
      preview: [Color(0xFF04050A), Color(0xFF93C5FD), Color(0xFFE8ECF7)],
    ),
    NotoSkin(
      name: 'Chiclete',
      description: 'Rosa chiclete, bem redondinho',
      radius: 1.6,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFF8AC2),
        raised: Color(0xFFFFB3D9),
        text: Color(0xFF4A042A),
        muted: Color(0xFF831843),
        line: Color(0xFFF472B6),
        accent: Color(0xFFFF2E88),
      ),
      preview: [Color(0xFFFF8AC2), Color(0xFFFF2E88), Color(0xFF4A042A)],
    ),
    NotoSkin(
      name: 'Código',
      description: 'Preto total, verde de código',
      radius: 0.25,
      border: 1,
      font: 'FiraCode',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0D1117),
        raised: Color(0xFF161B22),
        text: Color(0xFFE6EDF3),
        muted: Color(0xFF8B949E),
        line: Color(0xFF30363D),
        accent: Color(0xFF3FB950),
      ),
      preview: [Color(0xFF0D1117), Color(0xFF3FB950), Color(0xFFE6EDF3)],
    ),
    NotoSkin(
      name: 'Lavanda',
      description: 'Lilás claro, cantos redondos',
      radius: 1.6,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE9E4FB),
        raised: Color(0xFFF5F1FF),
        text: Color(0xFF2E1065),
        muted: Color(0xFF6D5AA8),
        line: Color(0xFFC4B5FD),
        accent: Color(0xFF8B5CF6),
      ),
      preview: [Color(0xFFE9E4FB), Color(0xFF8B5CF6), Color(0xFF2E1065)],
    ),
    NotoSkin(
      name: 'Café',
      description: 'Marrom de café, letra clássica',
      radius: 0.6,
      border: 1,
      font: 'LibreBaskerville',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2B1A12),
        raised: Color(0xFF4B2E20),
        text: Color(0xFFF5E6D3),
        muted: Color(0xFFD7A05A),
        line: Color(0xFF6B4226),
        accent: Color(0xFFD7A05A),
      ),
      preview: [Color(0xFF2B1A12), Color(0xFFD7A05A), Color(0xFFF5E6D3)],
    ),
    NotoSkin(
      name: 'Menta',
      description: 'Verde menta claro e redondo',
      radius: 1.6,
      border: 1,
      font: 'Nunito',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFD9FBE9),
        raised: Color(0xFFECFDF5),
        text: Color(0xFF064E3B),
        muted: Color(0xFF047857),
        line: Color(0xFF6EE7B7),
        accent: Color(0xFF10B981),
      ),
      preview: [Color(0xFFD9FBE9), Color(0xFF10B981), Color(0xFF064E3B)],
    ),
    NotoSkin(
      name: 'Cidade',
      description: 'Prédios acesos na madrugada',
      radius: 0.6,
      border: 1,
      font: 'SpaceGrotesk',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0F1226),
        raised: Color(0xFF1A1E3A),
        text: Color(0xFFF4F1E6),
        muted: Color(0xFFA9ABC4),
        line: Color(0xFF2C3158),
        accent: Color(0xFFFFC857),
      ),
      preview: [Color(0xFF0F1226), Color(0xFFFFC857), Color(0xFFF4F1E6)],
    ),
    NotoSkin(
      name: 'Gelo',
      description: 'Azul gelo, levinho',
      radius: 0.6,
      border: 1,
      font: 'Manrope',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEAF7FF),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF0C2D48),
        muted: Color(0xFF475569),
        line: Color(0xFFBAE6FD),
        accent: Color(0xFF38BDF8),
      ),
      preview: [Color(0xFFEAF7FF), Color(0xFF38BDF8), Color(0xFF0C2D48)],
    ),
    NotoSkin(
      name: 'Grafite',
      description: 'Cinza grafite, cantos retos',
      radius: 0.25,
      border: 1,
      font: 'SpaceGrotesk',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF17171A),
        raised: Color(0xFF26262B),
        text: Color(0xFFF4F4F5),
        muted: Color(0xFF9CA3AF),
        line: Color(0xFF3F3F46),
        accent: Color(0xFF9CA3AF),
      ),
      preview: [Color(0xFF17171A), Color(0xFF9CA3AF), Color(0xFFF4F4F5)],
    ),
    NotoSkin(
      name: 'Limão',
      description: 'Amarelo limão, bem redondo',
      radius: 1.6,
      border: 1,
      font: 'Rubik',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF7FF8A),
        raised: Color(0xFFFEFCE8),
        text: Color(0xFF1A2E05),
        muted: Color(0xFF4D7C0F),
        line: Color(0xFFA3E635),
        accent: Color(0xFF84CC16),
      ),
      preview: [Color(0xFFF7FF8A), Color(0xFF84CC16), Color(0xFF1A2E05)],
    ),
    // 4.5.2: mais 10 skins (brinde)
    NotoSkin(
      name: 'Vulcão',
      description: 'Lava, cinza e brasa',
      radius: 0.8,
      border: 1.5,
      glow: true,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1A0505),
        raised: Color(0xFF57150C),
        text: Color(0xFFFFF7ED),
        muted: Color(0xFFFDBA74),
        line: Color(0xFF9A3412),
        accent: Color(0xFFFF6B35),
      ),
      preview: [Color(0xFF1A0505), Color(0xFFFF6B35), Color(0xFFFFF7ED)],
    ),
    NotoSkin(
      name: 'Aurora Boreal',
      description: 'Verde e roxo dançando no céu',
      radius: 1.5,
      border: 1,
      glow: true,
      font: 'Raleway',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF02141F),
        raised: Color(0xFF063A4D),
        text: Color(0xFFECFDF5),
        muted: Color(0xFF6EE7B7),
        line: Color(0xFF065F46),
        accent: Color(0xFF3DFFB0),
      ),
      preview: [Color(0xFF02141F), Color(0xFF3DFFB0), Color(0xFFECFDF5)],
    ),
    NotoSkin(
      name: 'Deserto',
      description: 'Areia quente e sol de meio-dia',
      radius: 1.1,
      border: 1,
      font: 'JosefinSans',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF2D5A0),
        raised: Color(0xFFFDE68A),
        text: Color(0xFF451A03),
        muted: Color(0xFF92400E),
        line: Color(0xFFD97706),
        accent: Color(0xFFD97706),
      ),
      preview: [Color(0xFFF2D5A0), Color(0xFFD97706), Color(0xFF451A03)],
    ),
    NotoSkin(
      name: 'Sakura',
      description: 'Rosa de flor de cerejeira',
      radius: 1.7,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFE4EE),
        raised: Color(0xFFFFF1F2),
        text: Color(0xFF500724),
        muted: Color(0xFF9D174D),
        line: Color(0xFFF9A8D4),
        accent: Color(0xFFF472B6),
      ),
      preview: [Color(0xFFFFE4EE), Color(0xFFF472B6), Color(0xFF500724)],
    ),
    NotoSkin(
      name: 'Chuva',
      description: 'Dia cinza de chuva e trovão',
      radius: 1,
      border: 1,
      font: 'Mulish',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1B2836),
        raised: Color(0xFF243447),
        text: Color(0xFFE6F1FA),
        muted: Color(0xFF9DB3C7),
        line: Color(0xFF35495F),
        accent: Color(0xFF7FC8F8),
      ),
      preview: [Color(0xFF1B2836), Color(0xFF7FC8F8), Color(0xFFE6F1FA)],
    ),
    NotoSkin(
      name: 'Inverno',
      description: 'Neve, gelo e azul frio',
      radius: 1.4,
      border: 1,
      font: 'Montserrat',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEEF4FB),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF1E3A5F),
        muted: Color(0xFF64748B),
        line: Color(0xFFBFDBFE),
        accent: Color(0xFF60A5FA),
      ),
      preview: [Color(0xFFEEF4FB), Color(0xFF60A5FA), Color(0xFF1E3A5F)],
    ),
    NotoSkin(
      name: 'Outono',
      description: 'Folhas laranja caindo',
      radius: 1.2,
      border: 1,
      font: 'Lora',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFBE9D0),
        raised: Color(0xFFFFF6E8),
        text: Color(0xFF4A2511),
        muted: Color(0xFF8A5A3A),
        line: Color(0xFFE3C39C),
        accent: Color(0xFFD9480F),
      ),
      preview: [Color(0xFFFBE9D0), Color(0xFFD9480F), Color(0xFF4A2511)],
    ),
    NotoSkin(
      name: 'Praia',
      description: 'Areia, mar e sol de verão',
      radius: 1.8,
      border: 1,
      font: 'Outfit',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFF7DD3FC),
        raised: Color(0xFFE0F2FE),
        text: Color(0xFF082F49),
        muted: Color(0xFF0369A1),
        line: Color(0xFF38BDF8),
        accent: Color(0xFF0EA5E9),
      ),
      preview: [Color(0xFF7DD3FC), Color(0xFF0EA5E9), Color(0xFF082F49)],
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
        surface: Color(0xFF1C2410),
        raised: Color(0xFF2A3618),
        text: Color(0xFFECFCCB),
        muted: Color(0xFFA3E635),
        line: Color(0xFF3F6212),
        accent: Color(0xFFA3E635),
      ),
      preview: [Color(0xFF1C2410), Color(0xFFA3E635), Color(0xFFECFCCB)],
    ),
    NotoSkin(
      name: 'Balões',
      description: 'Balões de ar quente no céu',
      radius: 1.8,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFCDEBFF),
        raised: Color(0xFFF3FAFF),
        text: Color(0xFF12324A),
        muted: Color(0xFF4D6F88),
        line: Color(0xFFA9D4F0),
        accent: Color(0xFFFF6B6B),
      ),
      preview: [Color(0xFFCDEBFF), Color(0xFFFF6B6B), Color(0xFF12324A)],
    ),
    // Neutra (4.10.12): sem cena e sem brilho, só cinza. É a skin para
    // quem liga o preto puro: nada pinta por cima do fundo.
    NotoSkin(
      name: 'Neutra',
      description: 'Cinza neutro, sem animação: ideal para tela OLED',
      radius: 1,
      border: 1,
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF121214),
        raised: Color(0xFF1C1C1F),
        text: Color(0xFFEDEDF0),
        muted: Color(0xFF9C9CA4),
        line: Color(0xFF2C2C31),
        accent: Color(0xFFB9B9C2),
      ),
      preview: [Color(0xFF121214), Color(0xFFB9B9C2), Color(0xFFEDEDF0)],
    ),
    // 4.13: temas de festa e um claro. Entram no fim para não trocar o
    // número das skins que já estão salvas.
    NotoSkin(
      name: 'Natal',
      description: 'Pinheirinho, neve e pisca-pisca',
      radius: 1.1,
      border: 1,
      glow: true,
      font: 'Bitter',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF3A0D16),
        raised: Color(0xFF4E1621),
        text: Color(0xFFFFF4E6),
        muted: Color(0xFFE3B9B3),
        line: Color(0xFF7A2C38),
        accent: Color(0xFFFFC857),
      ),
      preview: [Color(0xFF3A0D16), Color(0xFFFFC857), Color(0xFFFFF4E6)],
    ),
    NotoSkin(
      name: 'Festa Junina',
      description: 'Bandeirinhas, fogueira e noite de São João',
      radius: 1.2,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF14213D),
        raised: Color(0xFF1F2F54),
        text: Color(0xFFFFF3DC),
        muted: Color(0xFFC3C7DC),
        line: Color(0xFF3A4E7E),
        accent: Color(0xFFFF9F1C),
      ),
      preview: [Color(0xFF14213D), Color(0xFFFF9F1C), Color(0xFFFFF3DC)],
    ),
    NotoSkin(
      name: 'Jardim',
      description: 'Flores e borboletas num dia claro',
      radius: 1.5,
      border: 1,
      font: 'Mulish',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF1F8E4),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF2B4020),
        muted: Color(0xFF55694A),
        line: Color(0xFFC9DDB4),
        accent: Color(0xFFD6336C),
      ),
      preview: [Color(0xFFF1F8E4), Color(0xFFD6336C), Color(0xFF2B4020)],
    ),
    // 4.14: mais cinco, sem festa. Também no fim, pelo mesmo motivo.
    NotoSkin(
      name: 'Cogumelos',
      description: 'Bosque encantado com cogumelos que brilham',
      radius: 1.3,
      border: 1,
      glow: true,
      font: 'Dosis',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF14302E),
        raised: Color(0xFF1D423F),
        text: Color(0xFFEAFBF3),
        muted: Color(0xFFA9CFC4),
        line: Color(0xFF2F5F59),
        accent: Color(0xFF7CF2C4),
      ),
      preview: [Color(0xFF14302E), Color(0xFF7CF2C4), Color(0xFFEAFBF3)],
    ),
    NotoSkin(
      name: 'Savana',
      description: 'Sol enorme, acácias e girafas ao longe',
      radius: 0.9,
      border: 1,
      font: 'Kanit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF47200F),
        raised: Color(0xFF5E2D17),
        text: Color(0xFFFFF0D6),
        muted: Color(0xFFEBC09A),
        line: Color(0xFF85492A),
        accent: Color(0xFFFFB627),
      ),
      preview: [Color(0xFF47200F), Color(0xFFFFB627), Color(0xFFFFF0D6)],
    ),
    NotoSkin(
      name: 'Vinil',
      description: 'Quarto à noite, vitrola e música baixinha',
      radius: 1.4,
      border: 1,
      font: 'Sora',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2A2342),
        raised: Color(0xFF382F57),
        text: Color(0xFFF8EFFF),
        muted: Color(0xFFC3B5DD),
        line: Color(0xFF51457A),
        accent: Color(0xFFFF9E7A),
      ),
      preview: [Color(0xFF2A2342), Color(0xFFFF9E7A), Color(0xFFF8EFFF)],
    ),
    NotoSkin(
      name: 'Mapa do Tesouro',
      description: 'Pergaminho, bússola e um X marcado',
      radius: 0.5,
      border: 1,
      font: 'Merriweather',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEBD8AE),
        raised: Color(0xFFF7ECCF),
        text: Color(0xFF3D2A14),
        muted: Color(0xFF6B5030),
        line: Color(0xFFC4A56F),
        accent: Color(0xFFA93424),
      ),
      preview: [Color(0xFFEBD8AE), Color(0xFFA93424), Color(0xFF3D2A14)],
    ),
    NotoSkin(
      name: 'Origami',
      description: 'Papel dobrado, limpo e geométrico',
      radius: 0.3,
      border: 1,
      font: 'Urbanist',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE8EDF7),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF243049),
        muted: Color(0xFF55617F),
        line: Color(0xFFC0CAE0),
        accent: Color(0xFFD9431E),
      ),
      preview: [Color(0xFFE8EDF7), Color(0xFFD9431E), Color(0xFF243049)],
    ),
    NotoSkin(
      name: 'Jurássico',
      description: 'Selva pré-histórica, vulcão e pescoços compridos',
      radius: 1.1,
      border: 1,
      font: 'Ubuntu',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1F3A2A),
        raised: Color(0xFF2B4E38),
        text: Color(0xFFF4F9E2),
        muted: Color(0xFFB7CFAE),
        line: Color(0xFF44705A),
        accent: Color(0xFFFFA24C),
      ),
      preview: [Color(0xFF1F3A2A), Color(0xFFFFA24C), Color(0xFFF4F9E2)],
    ),
    NotoSkin(
      name: 'Relojoaria',
      description: 'Engrenagens de latão girando no compasso',
      radius: 0.8,
      border: 1,
      font: 'RobotoSlab',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1B2A35),
        raised: Color(0xFF273B49),
        text: Color(0xFFF7EEDC),
        muted: Color(0xFFB9C3C8),
        line: Color(0xFF41586A),
        accent: Color(0xFFE9B95F),
      ),
      preview: [Color(0xFF1B2A35), Color(0xFFE9B95F), Color(0xFFF7EEDC)],
    ),
    NotoSkin(
      name: 'Biblioteca',
      description: 'Estantes antigas, velas e livros que voam',
      radius: 0.6,
      border: 1,
      font: 'CrimsonPro',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF3B1B24),
        raised: Color(0xFF502733),
        text: Color(0xFFFBEEDC),
        muted: Color(0xFFD9B7AE),
        line: Color(0xFF75414D),
        accent: Color(0xFFEFC66A),
      ),
      preview: [Color(0xFF3B1B24), Color(0xFFEFC66A), Color(0xFFFBEEDC)],
    ),
    NotoSkin(
      name: 'Trem',
      description: 'Viaduto nas montanhas e fumaça no céu da manhã',
      radius: 0.7,
      border: 1,
      font: 'Oswald',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFDCEDF2),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF1C333F),
        muted: Color(0xFF4C6673),
        line: Color(0xFFAECAD4),
        accent: Color(0xFFC22F2A),
      ),
      preview: [Color(0xFFDCEDF2), Color(0xFFC22F2A), Color(0xFF1C333F)],
    ),
    NotoSkin(
      name: 'Zen',
      description: 'Areia penteada, pedras, bambu e carpas',
      radius: 1.2,
      border: 1,
      font: 'Lexend',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEFEBDD),
        raised: Color(0xFFFBF9F1),
        text: Color(0xFF2C382C),
        muted: Color(0xFF5B6857),
        line: Color(0xFFCFCBB6),
        accent: Color(0xFF3E6B39),
      ),
      preview: [Color(0xFFEFEBDD), Color(0xFF3E6B39), Color(0xFF2C382C)],
    ),
    NotoSkin(
      name: 'Gatinhos',
      description: 'Sala quentinha com gatos por todo lado',
      radius: 1.4,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFEFE4),
        raised: Color(0xFFFFFBF7),
        text: Color(0xFF4A2C27),
        muted: Color(0xFF7A584E),
        line: Color(0xFFE9C7B2),
        accent: Color(0xFFB84A6B),
      ),
      preview: [Color(0xFFFFEFE4), Color(0xFFB84A6B), Color(0xFF4A2C27)],
    ),
    NotoSkin(
      name: 'Sorveteria',
      description: 'Casquinhas, granulado e cobertura escorrendo',
      radius: 1.5,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF4D2),
        raised: Color(0xFFFFFDF5),
        text: Color(0xFF4A2A3B),
        muted: Color(0xFF785666),
        line: Color(0xFFEAD29B),
        accent: Color(0xFFB83A74),
      ),
      preview: [Color(0xFFFFF4D2), Color(0xFFB83A74), Color(0xFF4A2A3B)],
    ),
    NotoSkin(
      name: 'Laboratório',
      description: 'Vidrinhos borbulhando e fumaça colorida',
      radius: 0.7,
      border: 1,
      font: 'Inconsolata',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF162F3C),
        raised: Color(0xFF20414F),
        text: Color(0xFFEDFBF7),
        muted: Color(0xFFA6C6CC),
        line: Color(0xFF33606F),
        accent: Color(0xFFB4F04C),
      ),
      preview: [Color(0xFF162F3C), Color(0xFFB4F04C), Color(0xFFEDFBF7)],
    ),
    NotoSkin(
      name: 'Arco-íris',
      description: 'Reino nas nuvens, castelo e arco-íris',
      radius: 1.6,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE7EDFF),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF2E2C5E),
        muted: Color(0xFF5C5A8C),
        line: Color(0xFFC3CBF0),
        accent: Color(0xFF6F45C4),
      ),
      preview: [Color(0xFFE7EDFF), Color(0xFF6F45C4), Color(0xFF2E2C5E)],
    ),
    NotoSkin(
      name: 'Cinema',
      description: 'Sessão da noite, telão e pipoca',
      radius: 0.4,
      border: 1,
      font: 'Playfair',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF18161E),
        raised: Color(0xFF25222D),
        text: Color(0xFFF8F2E9),
        muted: Color(0xFFBBB3C1),
        line: Color(0xFF474151),
        accent: Color(0xFFFF6A5E),
      ),
      preview: [Color(0xFF18161E), Color(0xFFFF6A5E), Color(0xFFF8F2E9)],
    ),
    NotoSkin(
      name: 'Fazenda',
      description: 'Celeiro, moinho e ovelhas no pasto',
      radius: 1,
      border: 1,
      font: 'ZillaSlab',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE0F0C8),
        raised: Color(0xFFF8FCEE),
        text: Color(0xFF26381C),
        muted: Color(0xFF4E623F),
        line: Color(0xFFB5D193),
        accent: Color(0xFFAF342B),
      ),
      preview: [Color(0xFFE0F0C8), Color(0xFFAF342B), Color(0xFF26381C)],
    ),
    NotoSkin(
      name: 'Abissal',
      description: 'Fundo do mar escuro com bichos que brilham',
      radius: 1.3,
      border: 1,
      glow: true,
      font: 'Outfit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF071728),
        raised: Color(0xFF11273F),
        text: Color(0xFFE6F6FF),
        muted: Color(0xFF9ABAD0),
        line: Color(0xFF274C69),
        accent: Color(0xFF5CF2E3),
      ),
      preview: [Color(0xFF071728), Color(0xFF5CF2E3), Color(0xFFE6F6FF)],
    ),
    NotoSkin(
      name: 'Acampamento',
      description: 'Barraca, fogueira e céu estrelado',
      radius: 0.9,
      border: 1,
      font: 'Rubik',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF292A40),
        raised: Color(0xFF383A55),
        text: Color(0xFFFFF2DD),
        muted: Color(0xFFC6BDCF),
        line: Color(0xFF575873),
        accent: Color(0xFFFF9A3D),
      ),
      preview: [Color(0xFF292A40), Color(0xFFFF9A3D), Color(0xFFFFF2DD)],
    ),
    NotoSkin(
      name: 'Estádio',
      description: 'Gramado, arquibancada e refletores',
      radius: 0.5,
      border: 1,
      font: 'Barlow',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF12402A),
        raised: Color(0xFF1B5238),
        text: Color(0xFFF4FFF2),
        muted: Color(0xFFB7D6C0),
        line: Color(0xFF337352),
        accent: Color(0xFFFFE14A),
      ),
      preview: [Color(0xFF12402A), Color(0xFFFFE14A), Color(0xFFF4FFF2)],
    ),
    NotoSkin(
      name: 'Padaria',
      description: 'Pão quentinho, forno e massa crescendo',
      radius: 1.3,
      border: 1,
      font: 'Nunito',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF8E6CC),
        raised: Color(0xFFFFF9EE),
        text: Color(0xFF47291A),
        muted: Color(0xFF745541),
        line: Color(0xFFE0C199),
        accent: Color(0xFFA84A16),
      ),
      preview: [Color(0xFFF8E6CC), Color(0xFFA84A16), Color(0xFF47291A)],
    ),
    NotoSkin(
      name: 'Brinquedos',
      description: 'Quarto com blocos, trenzinho e bolinhas pulando',
      radius: 1.4,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFD9F2EE),
        raised: Color(0xFFF4FCFA),
        text: Color(0xFF1F3B47),
        muted: Color(0xFF4B6770),
        line: Color(0xFFAFD9D3),
        accent: Color(0xFFC23E29),
      ),
      preview: [Color(0xFFD9F2EE), Color(0xFFC23E29), Color(0xFF1F3B47)],
    ),
    NotoSkin(
      name: 'Piquenique',
      description: 'Toalha xadrez, cesta e morangos na grama',
      radius: 1.2,
      border: 1,
      font: 'Nunito',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFDE9E4),
        raised: Color(0xFFFFF9F6),
        text: Color(0xFF47241F),
        muted: Color(0xFF7A514A),
        line: Color(0xFFF0C2B8),
        accent: Color(0xFFB92F3A),
      ),
      preview: [Color(0xFFFDE9E4), Color(0xFFB92F3A), Color(0xFF47241F)],
    ),
    NotoSkin(
      name: 'Amazônia',
      description: 'Rio, cipós e folhas enormes na chuva fina',
      radius: 1.1,
      border: 1,
      font: 'Ubuntu',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF10332B),
        raised: Color(0xFF19443A),
        text: Color(0xFFEFFBEA),
        muted: Color(0xFFB2D1BF),
        line: Color(0xFF2F6353),
        accent: Color(0xFFFFC04D),
      ),
      preview: [Color(0xFF10332B), Color(0xFFFFC04D), Color(0xFFEFFBEA)],
    ),
    NotoSkin(
      name: 'Girassol',
      description: 'Campo amarelo que segue o sol',
      radius: 1.2,
      border: 1,
      font: 'Bitter',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF1B8),
        raised: Color(0xFFFFFBE6),
        text: Color(0xFF40300B),
        muted: Color(0xFF6A5727),
        line: Color(0xFFE8D07C),
        accent: Color(0xFF9C4F08),
      ),
      preview: [Color(0xFFFFF1B8), Color(0xFF9C4F08), Color(0xFF40300B)],
    ),
    NotoSkin(
      name: 'Tempestade',
      description: 'Nuvens pesadas e raios ao longe',
      radius: 0.6,
      border: 1,
      font: 'Barlow',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1C2233),
        raised: Color(0xFF28304A),
        text: Color(0xFFF0F4FF),
        muted: Color(0xFFB4BED8),
        line: Color(0xFF47527A),
        accent: Color(0xFFFFE45C),
      ),
      preview: [Color(0xFF1C2233), Color(0xFFFFE45C), Color(0xFFF0F4FF)],
    ),
    NotoSkin(
      name: 'Nas Nuvens',
      description: 'Avião, balão e céu azul acima das nuvens',
      radius: 1.5,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFD8ECFB),
        raised: Color(0xFFF5FBFF),
        text: Color(0xFF17344D),
        muted: Color(0xFF45637B),
        line: Color(0xFFA9CDE6),
        accent: Color(0xFFB5421A),
      ),
      preview: [Color(0xFFD8ECFB), Color(0xFFB5421A), Color(0xFF17344D)],
    ),
    NotoSkin(
      name: 'Farol',
      description: 'Luz girando na noite e ondas nas pedras',
      radius: 0.9,
      border: 1,
      font: 'Raleway',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF122640),
        raised: Color(0xFF1C3556),
        text: Color(0xFFF3F7FF),
        muted: Color(0xFFAFC2DA),
        line: Color(0xFF38547D),
        accent: Color(0xFFFF8468),
      ),
      preview: [Color(0xFF122640), Color(0xFFFF8468), Color(0xFFF3F7FF)],
    ),
    NotoSkin(
      name: 'Faroeste',
      description: 'Saloon, cactos e bolas de feno rolando',
      radius: 0.5,
      border: 1,
      font: 'ZillaSlab',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3D9B0),
        raised: Color(0xFFFFF2DC),
        text: Color(0xFF43230F),
        muted: Color(0xFF704B30),
        line: Color(0xFFDDB57C),
        accent: Color(0xFF96370F),
      ),
      preview: [Color(0xFFF3D9B0), Color(0xFF96370F), Color(0xFF43230F)],
    ),
    NotoSkin(
      name: 'Área de Trabalho',
      description: 'Computador antigo com janelas e ícones',
      radius: 0.2,
      border: 1,
      font: 'PTSans',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFD3DADF),
        raised: Color(0xFFF3F6F8),
        text: Color(0xFF1B252B),
        muted: Color(0xFF48565F),
        line: Color(0xFF9FADB6),
        accent: Color(0xFF1B5FA8),
      ),
      preview: [Color(0xFFD3DADF), Color(0xFF1B5FA8), Color(0xFF1B252B)],
    ),
    NotoSkin(
      name: 'Fita Cassete',
      description: 'Anos 80, carretéis girando e equalizador',
      radius: 0.8,
      border: 1,
      font: 'SpaceMono',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2A1A38),
        raised: Color(0xFF3A264D),
        text: Color(0xFFFFF0FA),
        muted: Color(0xFFD2B8D8),
        line: Color(0xFF5B3F73),
        accent: Color(0xFF3FE0D0),
      ),
      preview: [Color(0xFF2A1A38), Color(0xFF3FE0D0), Color(0xFFFFF0FA)],
    ),
    NotoSkin(
      name: 'Papel Kraft',
      description: 'Papel pardo com costura, só o essencial',
      radius: 0.5,
      border: 1,
      font: 'RobotoSlab',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFDDBE94),
        raised: Color(0xFFEFD9B6),
        text: Color(0xFF3A2614),
        muted: Color(0xFF5A422C),
        line: Color(0xFFB99566),
        accent: Color(0xFF83290F),
      ),
      preview: [Color(0xFFDDBE94), Color(0xFF83290F), Color(0xFF3A2614)],
    ),
    NotoSkin(
      name: 'Quadro-negro',
      description: 'Lousa verde com rabiscos de giz',
      radius: 0.4,
      border: 1,
      font: 'ComicNeue',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF22352E),
        raised: Color(0xFF2E453C),
        text: Color(0xFFF5F7EF),
        muted: Color(0xFFBCCBC1),
        line: Color(0xFF4B655A),
        accent: Color(0xFFFFD777),
      ),
      preview: [Color(0xFF22352E), Color(0xFFFFD777), Color(0xFFF5F7EF)],
    ),
    NotoSkin(
      name: 'Carnaval',
      description: 'Confete, serpentina e máscaras brilhando',
      radius: 1.2,
      border: 1,
      font: 'Kanit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF3A1250),
        raised: Color(0xFF4D1D68),
        text: Color(0xFFFFF3FF),
        muted: Color(0xFFDFBCE9),
        line: Color(0xFF743B90),
        accent: Color(0xFFFFD23F),
      ),
      preview: [Color(0xFF3A1250), Color(0xFFFFD23F), Color(0xFFFFF3FF)],
    ),
    NotoSkin(
      name: 'Aniversário',
      description: 'Bolo com velas, balões e chapeuzinhos',
      radius: 1.5,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFE3EE),
        raised: Color(0xFFFFF7FB),
        text: Color(0xFF4C1E38),
        muted: Color(0xFF7D4D67),
        line: Color(0xFFF3B9D0),
        accent: Color(0xFF8438BA),
      ),
      preview: [Color(0xFFFFE3EE), Color(0xFF8438BA), Color(0xFF4C1E38)],
    ),
    NotoSkin(
      name: 'Chá da Tarde',
      description: 'Bule quente, xícaras penduradas e toalha de renda',
      radius: 1.4,
      border: 1,
      font: 'Courgette',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFBE9E2),
        raised: Color(0xFFFFF8F4),
        text: Color(0xFF4A2A2A),
        muted: Color(0xFF7A5450),
        line: Color(0xFFEBC4BB),
        accent: Color(0xFFA8475C),
      ),
      preview: [Color(0xFFFBE9E2), Color(0xFFA8475C), Color(0xFF4A2A2A)],
    ),
    NotoSkin(
      name: 'Tricô',
      description: 'Trama de lã, novelos e agulhas trabalhando',
      radius: 1.3,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF4E2D47),
        raised: Color(0xFF623A59),
        text: Color(0xFFFFF0E8),
        muted: Color(0xFFDDBFCF),
        line: Color(0xFF87587B),
        accent: Color(0xFFFFB7A0),
      ),
      preview: [Color(0xFF4E2D47), Color(0xFFFFB7A0), Color(0xFFFFF0E8)],
    ),
    NotoSkin(
      name: 'Algodão-doce',
      description: 'Parque cor de rosa com roda-gigante e nuvens no palito',
      radius: 1.7,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF6E6FA),
        raised: Color(0xFFFFF9FE),
        text: Color(0xFF43265A),
        muted: Color(0xFF73548A),
        line: Color(0xFFDEC3EA),
        accent: Color(0xFFA5328A),
      ),
      preview: [Color(0xFFF6E6FA), Color(0xFFA5328A), Color(0xFF43265A)],
    ),
    NotoSkin(
      name: 'Cachoeira',
      description: 'Água caindo, bruma e arco-íris no poço',
      radius: 1.2,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF17504F),
        raised: Color(0xFF1F625F),
        text: Color(0xFFF0FFFD),
        muted: Color(0xFFB9DEDA),
        line: Color(0xFF3A8480),
        accent: Color(0xFF8CF0E0),
      ),
      preview: [Color(0xFF17504F), Color(0xFF8CF0E0), Color(0xFFF0FFFD)],
    ),
    NotoSkin(
      name: 'Bambuzal',
      description: 'Varas de bambu, luz verde e folhas no vento',
      radius: 0.9,
      border: 1,
      font: 'Nunito',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEAF4D6),
        raised: Color(0xFFF8FCEB),
        text: Color(0xFF23361A),
        muted: Color(0xFF4E6540),
        line: Color(0xFFC3D9A6),
        accent: Color(0xFF3A6B22),
      ),
      preview: [Color(0xFFEAF4D6), Color(0xFF3A6B22), Color(0xFF23361A)],
    ),
    NotoSkin(
      name: 'Recife',
      description: 'Corais, cardume e bolhas na água clara',
      radius: 1.4,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B4463),
        raised: Color(0xFF105677),
        text: Color(0xFFEFFBFF),
        muted: Color(0xFFAFD6E6),
        line: Color(0xFF2B7C9E),
        accent: Color(0xFFFFB454),
      ),
      preview: [Color(0xFF0B4463), Color(0xFFFFB454), Color(0xFFEFFBFF)],
    ),
    NotoSkin(
      name: 'Eclipse',
      description: 'A lua na frente do sol e a coroa acesa',
      radius: 0.8,
      border: 1,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF16101F),
        raised: Color(0xFF241932),
        text: Color(0xFFFFF3E0),
        muted: Color(0xFFCDB9C6),
        line: Color(0xFF4B3350),
        accent: Color(0xFFFFB259),
      ),
      preview: [Color(0xFF16101F), Color(0xFFFFB259), Color(0xFFFFF3E0)],
    ),
    NotoSkin(
      name: 'Meteoros',
      description: 'Riscos de luz sobre o lago e o observatório',
      radius: 1,
      border: 1,
      font: 'Outfit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0E1C40),
        raised: Color(0xFF182A58),
        text: Color(0xFFF1F6FF),
        muted: Color(0xFFB7C6E6),
        line: Color(0xFF33498A),
        accent: Color(0xFF8FC4FF),
      ),
      preview: [Color(0xFF0E1C40), Color(0xFF8FC4FF), Color(0xFFF1F6FF)],
    ),
    NotoSkin(
      name: 'Neblina',
      description: 'Pinheiros na bruma e um lampião aceso',
      radius: 0.9,
      border: 1,
      font: 'EBGaramond',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE3EAEC),
        raised: Color(0xFFF6F9FA),
        text: Color(0xFF26343A),
        muted: Color(0xFF536269),
        line: Color(0xFFBECBD0),
        accent: Color(0xFF2F5F70),
      ),
      preview: [Color(0xFFE3EAEC), Color(0xFF2F5F70), Color(0xFF26343A)],
    ),
    NotoSkin(
      name: 'Museu',
      description: 'Quadros, molduras douradas e luz de galeria',
      radius: 0.5,
      border: 1,
      font: 'DMSerifDisplay',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF4B1926),
        raised: Color(0xFF612436),
        text: Color(0xFFFFF4E6),
        muted: Color(0xFFE3BFC0),
        line: Color(0xFF86414F),
        accent: Color(0xFFF0C26E),
      ),
      preview: [Color(0xFF4B1926), Color(0xFFF0C26E), Color(0xFFFFF4E6)],
    ),
    NotoSkin(
      name: 'Feira Livre',
      description: 'Barracas listradas, frutas e bandeirolas',
      radius: 1.2,
      border: 1,
      font: 'LilitaOne',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF3DA),
        raised: Color(0xFFFFFBF0),
        text: Color(0xFF43290F),
        muted: Color(0xFF75562F),
        line: Color(0xFFEBCF9B),
        accent: Color(0xFFB4371F),
      ),
      preview: [Color(0xFFFFF3DA), Color(0xFFB4371F), Color(0xFF43290F)],
    ),
    NotoSkin(
      name: 'Castelo',
      description: 'Torres com flâmulas, ponte e andorinhas',
      radius: 0.7,
      border: 1,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF332C63),
        raised: Color(0xFF433A7C),
        text: Color(0xFFF8F4FF),
        muted: Color(0xFFCCC3EA),
        line: Color(0xFF6A5EAC),
        accent: Color(0xFFFFD27A),
      ),
      preview: [Color(0xFF332C63), Color(0xFFFFD27A), Color(0xFFF8F4FF)],
    ),
    NotoSkin(
      name: 'Fliperama',
      description: 'Máquinas acesas, fichas e carpete espacial',
      radius: 0.3,
      border: 2,
      font: 'Orbitron',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF160B32),
        raised: Color(0xFF25124C),
        text: Color(0xFFFBF2FF),
        muted: Color(0xFFC9B4E6),
        line: Color(0xFF5B2FA0),
        accent: Color(0xFF27E0E8),
      ),
      preview: [Color(0xFF160B32), Color(0xFF27E0E8), Color(0xFFFBF2FF)],
    ),
    NotoSkin(
      name: 'TV de Tubo',
      description: 'Sala dos anos 70 com a tevê trocando de canal',
      radius: 1.1,
      border: 2,
      font: 'Righteous',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2E4746),
        raised: Color(0xFF3B5A58),
        text: Color(0xFFFFF6E3),
        muted: Color(0xFFCFDCD2),
        line: Color(0xFF5F8582),
        accent: Color(0xFFF5B860),
      ),
      preview: [Color(0xFF2E4746), Color(0xFFF5B860), Color(0xFFFFF6E3)],
    ),
    NotoSkin(
      name: 'Circuito',
      description: 'Trilhas de cobre, chips e pulsos de luz',
      radius: 0.3,
      border: 1,
      font: 'SpaceMono',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF062A23),
        raised: Color(0xFF0B3B31),
        text: Color(0xFFE9FFF6),
        muted: Color(0xFFA3D4C1),
        line: Color(0xFF1E7A5E),
        accent: Color(0xFF6BFFC4),
      ),
      preview: [Color(0xFF062A23), Color(0xFF6BFFC4), Color(0xFFE9FFF6)],
    ),
    NotoSkin(
      name: 'Mármore',
      description: 'Pedra branca com veios dourados',
      radius: 0.4,
      border: 1,
      font: 'Playfair',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF6F4F1),
        raised: Color(0xFFFFFFFF),
        text: Color(0xFF2B2824),
        muted: Color(0xFF625C55),
        line: Color(0xFFDAD4CB),
        accent: Color(0xFF7F5F14),
      ),
      preview: [Color(0xFFF6F4F1), Color(0xFF7F5F14), Color(0xFF2B2824)],
    ),
    NotoSkin(
      name: 'Cortiça',
      description: 'Mural com bilhetes, alfinetes e barbante',
      radius: 0.5,
      border: 1,
      font: 'PatrickHand',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF0D9B8),
        raised: Color(0xFFFBEEDB),
        text: Color(0xFF40280F),
        muted: Color(0xFF6E5030),
        line: Color(0xFFD4B081),
        accent: Color(0xFFA32A40),
      ),
      preview: [Color(0xFFF0D9B8), Color(0xFFA32A40), Color(0xFF40280F)],
    ),
    NotoSkin(
      name: 'Jeans',
      description: 'Brim azul, pesponto amarelo e bolso',
      radius: 0.7,
      border: 2,
      font: 'Barlow',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2A466B),
        raised: Color(0xFF365680),
        text: Color(0xFFF4F8FF),
        muted: Color(0xFFBFD0E6),
        line: Color(0xFF557BAC),
        accent: Color(0xFFF7C566),
      ),
      preview: [Color(0xFF2A466B), Color(0xFFF7C566), Color(0xFFF4F8FF)],
    ),
    NotoSkin(
      name: 'Lanternas',
      description: 'Lanternas de papel subindo do lago',
      radius: 0.9,
      border: 1,
      font: 'Kanit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2A1A48),
        raised: Color(0xFF3B2560),
        text: Color(0xFFFFF2E2),
        muted: Color(0xFFD3BADD),
        line: Color(0xFF5F3A80),
        accent: Color(0xFFFFB85C),
      ),
      preview: [Color(0xFF2A1A48), Color(0xFFFFB85C), Color(0xFFFFF2E2)],
    ),
    NotoSkin(
      name: 'Páscoa',
      description: 'Ovos pintados, flores e uma cesta no campo',
      radius: 1.6,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3FAE4),
        raised: Color(0xFFFFFFF6),
        text: Color(0xFF2F3F1E),
        muted: Color(0xFF5B6D45),
        line: Color(0xFFCCE0AC),
        accent: Color(0xFF8A3C9E),
      ),
      preview: [Color(0xFFF3FAE4), Color(0xFF8A3C9E), Color(0xFF2F3F1E)],
    ),
    NotoSkin(
      name: 'Ano Novo',
      description: 'Fogos sobre a baía e a cidade refletida',
      radius: 1,
      border: 1,
      font: 'Righteous',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0F1540),
        raised: Color(0xFF1B2358),
        text: Color(0xFFFBF8FF),
        muted: Color(0xFFBFC4EC),
        line: Color(0xFF3B4592),
        accent: Color(0xFFFFD66B),
      ),
      preview: [Color(0xFF0F1540), Color(0xFFFFD66B), Color(0xFFFBF8FF)],
    ),
    NotoSkin(
      name: 'Pelúcia',
      description: 'Quarto de brinquedos, costura e botões',
      radius: 1,
      border: 1,
      font: 'Baloo2',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF1E4),
        raised: Color(0xFFFFE3D0),
        text: Color(0xFF4A2E2A),
        muted: Color(0xFF755D57),
        line: Color(0xFFD4C2B7),
        accent: Color(0xFFB8455A),
      ),
      preview: [Color(0xFFFFF1E4), Color(0xFFB8455A), Color(0xFF4A2E2A)],
    ),
    NotoSkin(
      name: 'Soninho',
      description: 'Quarto à noite, móbile e lua sorrindo',
      radius: 1,
      border: 1,
      font: 'Quicksand',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2A2550),
        raised: Color(0xFF3A3468),
        text: Color(0xFFF6F1FF),
        muted: Color(0xFFC5C0D5),
        line: Color(0xFF5B567A),
        accent: Color(0xFFFFD98A),
      ),
      preview: [Color(0xFF2A2550), Color(0xFFFFD98A), Color(0xFFF6F1FF)],
    ),
    NotoSkin(
      name: 'Sushi',
      description: 'Esteira de sushi, hashis e ondas de papel',
      radius: 1,
      border: 1,
      font: 'Kalam',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF6EC),
        raised: Color(0xFFFFE7D6),
        text: Color(0xFF3A2422),
        muted: Color(0xFF695652),
        line: Color(0xFFD0C4BC),
        accent: Color(0xFFC23B3B),
      ),
      preview: [Color(0xFFFFF6EC), Color(0xFFC23B3B), Color(0xFF3A2422)],
    ),
    NotoSkin(
      name: 'Pizzaria',
      description: 'Forno a lenha, toalha xadrez e queijo derretendo',
      radius: 1,
      border: 1,
      font: 'Lobster',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF3DC),
        raised: Color(0xFFFFE2B8),
        text: Color(0xFF4A2412),
        muted: Color(0xFF755642),
        line: Color(0xFFD4C1AC),
        accent: Color(0xFFB8321F),
      ),
      preview: [Color(0xFFFFF3DC), Color(0xFFB8321F), Color(0xFF4A2412)],
    ),
    NotoSkin(
      name: 'Melancia',
      description: 'Fatias gigantes, sementes e verão',
      radius: 1,
      border: 1,
      font: 'Chewy',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFECEC),
        raised: Color(0xFFFFD9DB),
        text: Color(0xFF3D1B24),
        muted: Color(0xFF6C4D54),
        line: Color(0xFFD0BABC),
        accent: Color(0xFFC42847),
      ),
      preview: [Color(0xFFFFECEC), Color(0xFFC42847), Color(0xFF3D1B24)],
    ),
    NotoSkin(
      name: 'Chocolate',
      description: 'Barra derretendo e bombons em caixa',
      radius: 1,
      border: 1,
      font: 'Pacifico',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF3B2018),
        raised: Color(0xFF50301F),
        text: Color(0xFFFFF1E2),
        muted: Color(0xFFD0BFB2),
        line: Color(0xFF6A5248),
        accent: Color(0xFFF0B27A),
      ),
      preview: [Color(0xFF3B2018), Color(0xFFF0B27A), Color(0xFFFFF1E2)],
    ),
    NotoSkin(
      name: 'Hamburgueria',
      description: 'Chapa quente, letreiro e hambúrguer em camadas',
      radius: 1,
      border: 1,
      font: 'Bangers',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2B1B2E),
        raised: Color(0xFF40283F),
        text: Color(0xFFFFF5E0),
        muted: Color(0xFFCCC1B5),
        line: Color(0xFF5E4F59),
        accent: Color(0xFFFFC24A),
      ),
      preview: [Color(0xFF2B1B2E), Color(0xFFFFC24A), Color(0xFFFFF5E0)],
    ),
    NotoSkin(
      name: 'Churrasco',
      description: 'Brasa, espetos e fumacinha no quintal',
      radius: 1,
      border: 1,
      font: 'Oswald',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF2E1C18),
        raised: Color(0xFF452A22),
        text: Color(0xFFFFF1E0),
        muted: Color(0xFFCDBEB0),
        line: Color(0xFF604F48),
        accent: Color(0xFFFF9A4A),
      ),
      preview: [Color(0xFF2E1C18), Color(0xFFFF9A4A), Color(0xFFFFF1E0)],
    ),
    NotoSkin(
      name: 'Caverna',
      description: 'Cristais acesos, lago escuro e estalactites',
      radius: 1,
      border: 1,
      font: 'DMSerifDisplay',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF16152B),
        raised: Color(0xFF24224A),
        text: Color(0xFFF1F0FF),
        muted: Color(0xFFBCBBCC),
        line: Color(0xFF4B4A5E),
        accent: Color(0xFF7FE0E8),
      ),
      preview: [Color(0xFF16152B), Color(0xFF7FE0E8), Color(0xFFF1F0FF)],
    ),
    NotoSkin(
      name: 'Horta',
      description: 'Canteiros, regador e verdura fresquinha',
      radius: 1,
      border: 1,
      font: 'Nunito',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3F8E6),
        raised: Color(0xFFE2EEC9),
        text: Color(0xFF263A1C),
        muted: Color(0xFF576848),
        line: Color(0xFFC2CCB6),
        accent: Color(0xFF3F7A24),
      ),
      preview: [Color(0xFFF3F8E6), Color(0xFF3F7A24), Color(0xFF263A1C)],
    ),
    NotoSkin(
      name: 'Colmeia',
      description: 'Favos cheios, mel escorrendo e luz âmbar',
      radius: 1,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF4D2),
        raised: Color(0xFFFFE59C),
        text: Color(0xFF402A08),
        muted: Color(0xFF6E5A38),
        line: Color(0xFFD1C4A2),
        accent: Color(0xFF9A5B00),
      ),
      preview: [Color(0xFFFFF4D2), Color(0xFF9A5B00), Color(0xFF402A08)],
    ),
    NotoSkin(
      name: 'Tulipas',
      description: 'Fileiras coloridas até o horizonte e um canal',
      radius: 1,
      border: 1,
      font: 'Courgette',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFDF3F6),
        raised: Color(0xFFF8E1E9),
        text: Color(0xFF3B2136),
        muted: Color(0xFF6A5364),
        line: Color(0xFFCEC1C8),
        accent: Color(0xFFB02E6A),
      ),
      preview: [Color(0xFFFDF3F6), Color(0xFFB02E6A), Color(0xFF3B2136)],
    ),
    NotoSkin(
      name: 'Submarino',
      description: 'Cabine de latão com vigias para o fundo',
      radius: 1,
      border: 1,
      font: 'Righteous',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0E3140),
        raised: Color(0xFF17495C),
        text: Color(0xFFF0FBFF),
        muted: Color(0xFFBACBD1),
        line: Color(0xFF44616E),
        accent: Color(0xFFFFC65C),
      ),
      preview: [Color(0xFF0E3140), Color(0xFFFFC65C), Color(0xFFF0FBFF)],
    ),
    NotoSkin(
      name: 'Navio Pirata',
      description: 'Velas remendadas, canhão e mar bravo',
      radius: 1,
      border: 1,
      font: 'YesevaOne',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF14263C),
        raised: Color(0xFF20395A),
        text: Color(0xFFFFF4DE),
        muted: Color(0xFFC7C3B7),
        line: Color(0xFF4C5763),
        accent: Color(0xFFF0C063),
      ),
      preview: [Color(0xFF14263C), Color(0xFFF0C063), Color(0xFFFFF4DE)],
    ),
    NotoSkin(
      name: 'Atlântida',
      description: 'Templo submerso, colunas e raios de sol',
      radius: 1,
      border: 1,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B3B45),
        raised: Color(0xFF14525C),
        text: Color(0xFFEFFFFB),
        muted: Color(0xFFB8D0CF),
        line: Color(0xFF426A71),
        accent: Color(0xFF8FF0D0),
      ),
      preview: [Color(0xFF0B3B45), Color(0xFF8FF0D0), Color(0xFFEFFFFB)],
    ),
    NotoSkin(
      name: 'Iceberg',
      description: 'Gelo imenso por baixo da água calma',
      radius: 1,
      border: 1,
      font: 'Sora',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEAF6FC),
        raised: Color(0xFFD5EBF7),
        text: Color(0xFF14324A),
        muted: Color(0xFF476175),
        line: Color(0xFFB7C7D1),
        accent: Color(0xFF14668F),
      ),
      preview: [Color(0xFFEAF6FC), Color(0xFF14668F), Color(0xFF14324A)],
    ),
    NotoSkin(
      name: 'Surfe',
      description: 'Onda enorme em tubo e pranchas na areia',
      radius: 1,
      border: 1,
      font: 'PermanentMarker',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE6FAF8),
        raised: Color(0xFFC9F0EC),
        text: Color(0xFF0F3A44),
        muted: Color(0xFF43686F),
        line: Color(0xFFB2CCCD),
        accent: Color(0xFF00707A),
      ),
      preview: [Color(0xFFE6FAF8), Color(0xFF00707A), Color(0xFF0F3A44)],
    ),
    NotoSkin(
      name: 'Furacão',
      description: 'Funil gigante, celeiro voando e céu verde',
      radius: 1,
      border: 1,
      font: 'Anton',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1E2B2C),
        raised: Color(0xFF2F4142),
        text: Color(0xFFF3FAF6),
        muted: Color(0xFFC0C8C6),
        line: Color(0xFF515D5C),
        accent: Color(0xFFB7E07A),
      ),
      preview: [Color(0xFF1E2B2C), Color(0xFFB7E07A), Color(0xFFF3FAF6)],
    ),
    NotoSkin(
      name: 'Amanhecer',
      description: 'Montanhas em camadas e a primeira luz',
      radius: 1,
      border: 1,
      font: 'Raleway',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF0E6),
        raised: Color(0xFFFFDFD0),
        text: Color(0xFF44253A),
        muted: Color(0xFF715663),
        line: Color(0xFFD2BFBD),
        accent: Color(0xFFB2405A),
      ),
      preview: [Color(0xFFFFF0E6), Color(0xFFB2405A), Color(0xFF44253A)],
    ),
    NotoSkin(
      name: 'Pipas',
      description: 'Céu azul de férias, pipas e telhados',
      radius: 1,
      border: 1,
      font: 'IndieFlower',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFE8F6FF),
        raised: Color(0xFFD0EBFC),
        text: Color(0xFF16324F),
        muted: Color(0xFF486179),
        line: Color(0xFFB6C7D5),
        accent: Color(0xFF1763A6),
      ),
      preview: [Color(0xFFE8F6FF), Color(0xFF1763A6), Color(0xFF16324F)],
    ),
    NotoSkin(
      name: 'Marte',
      description: 'Planície vermelha, duas luas e um domo',
      radius: 1,
      border: 1,
      font: 'SpaceGrotesk',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF3A1712),
        raised: Color(0xFF54241A),
        text: Color(0xFFFFEFE4),
        muted: Color(0xFFD0BBB2),
        line: Color(0xFF694B44),
        accent: Color(0xFFFF9966),
      ),
      preview: [Color(0xFF3A1712), Color(0xFFFF9966), Color(0xFFFFEFE4)],
    ),
    NotoSkin(
      name: 'Saturno',
      description: 'Anéis imensos e luas passando',
      radius: 1,
      border: 1,
      font: 'Outfit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1D1838),
        raised: Color(0xFF2C2553),
        text: Color(0xFFFBF3FF),
        muted: Color(0xFFC6BECF),
        line: Color(0xFF524D68),
        accent: Color(0xFFF2C98A),
      ),
      preview: [Color(0xFF1D1838), Color(0xFFF2C98A), Color(0xFFFBF3FF)],
    ),
    NotoSkin(
      name: 'Buraco Negro',
      description: 'Disco de fogo dobrando a luz em volta',
      radius: 1,
      border: 1,
      font: 'Urbanist',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0B0910),
        raised: Color(0xFF1C1622),
        text: Color(0xFFFFF6EA),
        muted: Color(0xFFC4BDB6),
        line: Color(0xFF464244),
        accent: Color(0xFFFFB057),
      ),
      preview: [Color(0xFF0B0910), Color(0xFFFFB057), Color(0xFFFFF6EA)],
    ),
    NotoSkin(
      name: 'Constelações',
      description: 'Mapa antigo do céu, linhas e signos inventados',
      radius: 1,
      border: 1,
      font: 'LibreBaskerville',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0F1F3D),
        raised: Color(0xFF1B3059),
        text: Color(0xFFF4F1E2),
        muted: Color(0xFFBDBFBA),
        line: Color(0xFF465165),
        accent: Color(0xFFE8D28A),
      ),
      preview: [Color(0xFF0F1F3D), Color(0xFFE8D28A), Color(0xFFF4F1E2)],
    ),
    NotoSkin(
      name: 'Microscópio',
      description: 'Células, bacilos e a lente redonda',
      radius: 1,
      border: 1,
      font: 'Lexend',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEEFAF0),
        raised: Color(0xFFD9F1DF),
        text: Color(0xFF17382C),
        muted: Color(0xFF4B675B),
        line: Color(0xFFBACBC1),
        accent: Color(0xFF1F7A4D),
      ),
      preview: [Color(0xFFEEFAF0), Color(0xFF1F7A4D), Color(0xFF17382C)],
    ),
    NotoSkin(
      name: 'Egito',
      description: 'Pirâmides ao sol, palmeiras e o Nilo',
      radius: 1,
      border: 1,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFBEFD2),
        raised: Color(0xFFF3DFAE),
        text: Color(0xFF40290C),
        muted: Color(0xFF6D593C),
        line: Color(0xFFCEBFA2),
        accent: Color(0xFF8A5200),
      ),
      preview: [Color(0xFFFBEFD2), Color(0xFF8A5200), Color(0xFF40290C)],
    ),
    NotoSkin(
      name: 'Veneza',
      description: 'Canal, pontes e gôndolas ao entardecer',
      radius: 1,
      border: 1,
      font: 'Playfair',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFCEFE3),
        raised: Color(0xFFF5DCC9),
        text: Color(0xFF3C2430),
        muted: Color(0xFF6A555B),
        line: Color(0xFFCEBEB8),
        accent: Color(0xFF9C3B34),
      ),
      preview: [Color(0xFFFCEFE3), Color(0xFF9C3B34), Color(0xFF3C2430)],
    ),
    NotoSkin(
      name: 'Grécia',
      description: 'Casas brancas, cúpulas azuis e o mar',
      radius: 1,
      border: 1,
      font: 'Comfortaa',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3FAFF),
        raised: Color(0xFFDCEEFB),
        text: Color(0xFF12305A),
        muted: Color(0xFF486082),
        line: Color(0xFFBDCAD7),
        accent: Color(0xFF1B5FAE),
      ),
      preview: [Color(0xFFF3FAFF), Color(0xFF1B5FAE), Color(0xFF12305A)],
    ),
    NotoSkin(
      name: 'Rio de Janeiro',
      description: 'Morros, bondinho e a orla de ondas',
      radius: 1,
      border: 1,
      font: 'Montserrat',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF3E0),
        raised: Color(0xFFFFE1BC),
        text: Color(0xFF17363B),
        muted: Color(0xFF4F6363),
        line: Color(0xFFC7C6B8),
        accent: Color(0xFF0A6B62),
      ),
      preview: [Color(0xFFFFF3E0), Color(0xFF0A6B62), Color(0xFF17363B)],
    ),
    NotoSkin(
      name: 'Sertão',
      description: 'Chão rachado, mandacaru e lua de prata',
      radius: 1,
      border: 1,
      font: 'Bitter',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFEBD0),
        raised: Color(0xFFF9D6A6),
        text: Color(0xFF45230F),
        muted: Color(0xFF72533D),
        line: Color(0xFFD2BBA2),
        accent: Color(0xFF9C3F12),
      ),
      preview: [Color(0xFFFFEBD0), Color(0xFF9C3F12), Color(0xFF45230F)],
    ),
    NotoSkin(
      name: 'Marrocos',
      description: 'Mercado de tapetes, arcos e lampiões',
      radius: 1,
      border: 1,
      font: 'LilitaOne',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFBEBDD),
        raised: Color(0xFFF4D3BB),
        text: Color(0xFF3F1C26),
        muted: Color(0xFF6C4E52),
        line: Color(0xFFCEB9B1),
        accent: Color(0xFFA83A1E),
      ),
      preview: [Color(0xFFFBEBDD), Color(0xFFA83A1E), Color(0xFF3F1C26)],
    ),
    NotoSkin(
      name: 'Tóquio',
      description: 'Ruela à noite, letreiros e guarda-chuvas',
      radius: 1,
      border: 1,
      font: 'Kanit',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1B1433),
        raised: Color(0xFF2C2150),
        text: Color(0xFFFFF2FB),
        muted: Color(0xFFC8BDCB),
        line: Color(0xFF524963),
        accent: Color(0xFFFF7FC0),
      ),
      preview: [Color(0xFF1B1433), Color(0xFFFF7FC0), Color(0xFFFFF2FB)],
    ),
    NotoSkin(
      name: 'Metrô',
      description: 'Túnel, ladrilhos e o trem chegando',
      radius: 1,
      border: 1,
      font: 'Barlow',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1D2530),
        raised: Color(0xFF2D3846),
        text: Color(0xFFF4F8FC),
        muted: Color(0xFFC0C5CB),
        line: Color(0xFF515861),
        accent: Color(0xFFFFCB3D),
      ),
      preview: [Color(0xFF1D2530), Color(0xFFFFCB3D), Color(0xFFF4F8FC)],
    ),
    NotoSkin(
      name: 'Aeroporto',
      description: 'Vidro do saguão, pista e painel de voos',
      radius: 1,
      border: 1,
      font: 'Manrope',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEDF3FA),
        raised: Color(0xFFDAE6F3),
        text: Color(0xFF1A2C45),
        muted: Color(0xFF4D5C70),
        line: Color(0xFFBAC3CF),
        accent: Color(0xFF1F5FA8),
      ),
      preview: [Color(0xFFEDF3FA), Color(0xFF1F5FA8), Color(0xFF1A2C45)],
    ),
    NotoSkin(
      name: 'Lavanderia',
      description: 'Máquinas girando, varal e sabão',
      radius: 1,
      border: 1,
      font: 'Dosis',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEFF8FF),
        raised: Color(0xFFD9EDFB),
        text: Color(0xFF1B2F4B),
        muted: Color(0xFF4E5F76),
        line: Color(0xFFBCC8D4),
        accent: Color(0xFF2660A4),
      ),
      preview: [Color(0xFFEFF8FF), Color(0xFF2660A4), Color(0xFF1B2F4B)],
    ),
    NotoSkin(
      name: 'Fadas',
      description: 'Casinhas em tocos, pó brilhante e flores-sino',
      radius: 1,
      border: 1,
      font: 'GreatVibes',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1F2F33),
        raised: Color(0xFF2F4648),
        text: Color(0xFFF6FFEF),
        muted: Color(0xFFC2CDC2),
        line: Color(0xFF536160),
        accent: Color(0xFFBDE88A),
      ),
      preview: [Color(0xFF1F2F33), Color(0xFFBDE88A), Color(0xFFF6FFEF)],
    ),
    NotoSkin(
      name: 'Magia',
      description: 'Torre do mago, livros no ar e poção',
      radius: 1,
      border: 1,
      font: 'Cinzel',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF261A45),
        raised: Color(0xFF382863),
        text: Color(0xFFFAF3FF),
        muted: Color(0xFFC7BFD2),
        line: Color(0xFF594E72),
        accent: Color(0xFFE9B8FF),
      ),
      preview: [Color(0xFF261A45), Color(0xFFE9B8FF), Color(0xFFFAF3FF)],
    ),
    NotoSkin(
      name: 'Sereia',
      description: 'Gruta de escamas, concha e pérolas',
      radius: 1,
      border: 1,
      font: 'Sacramento',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF12304F),
        raised: Color(0xFF1D456E),
        text: Color(0xFFF2FBFF),
        muted: Color(0xFFBCCAD5),
        line: Color(0xFF486179),
        accent: Color(0xFF8FE3E0),
      ),
      preview: [Color(0xFF12304F), Color(0xFF8FE3E0), Color(0xFFF2FBFF)],
    ),
    NotoSkin(
      name: 'Ilhas Flutuantes',
      description: 'Ilhas no céu, pontes e quedas sem fim',
      radius: 1,
      border: 1,
      font: 'Fredoka',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFEAF4FF),
        raised: Color(0xFFD3E6FB),
        text: Color(0xFF22315A),
        muted: Color(0xFF526082),
        line: Color(0xFFBAC5D7),
        accent: Color(0xFF4A4DB0),
      ),
      preview: [Color(0xFFEAF4FF), Color(0xFF4A4DB0), Color(0xFF22315A)],
    ),
    NotoSkin(
      name: 'Labirinto',
      description: 'Sebes altas, tochas e um fio dourado',
      radius: 1,
      border: 1,
      font: 'EBGaramond',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF18271C),
        raised: Color(0xFF263B2B),
        text: Color(0xFFF4F9E8),
        muted: Color(0xFFBFC7B7),
        line: Color(0xFF4D594D),
        accent: Color(0xFFE5C25A),
      ),
      preview: [Color(0xFF18271C), Color(0xFFE5C25A), Color(0xFFF4F9E8)],
    ),
    NotoSkin(
      name: 'Xadrez',
      description: 'Tabuleiro sem fim e peças em jogo',
      radius: 1,
      border: 1,
      font: 'LibreBaskerville',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF5F0E6),
        raised: Color(0xFFE6DCC8),
        text: Color(0xFF2A221C),
        muted: Color(0xFF5B534C),
        line: Color(0xFFC4BFB6),
        accent: Color(0xFF6B4226),
      ),
      preview: [Color(0xFFF5F0E6), Color(0xFF6B4226), Color(0xFF2A221C)],
    ),
    NotoSkin(
      name: 'Baralho',
      description: 'Feltro verde e cartas voando',
      radius: 1,
      border: 1,
      font: 'AbrilFatface',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF0F3B2B),
        raised: Color(0xFF18543E),
        text: Color(0xFFF6FFF6),
        muted: Color(0xFFBFD0C5),
        line: Color(0xFF466A5C),
        accent: Color(0xFFF2C75C),
      ),
      preview: [Color(0xFF0F3B2B), Color(0xFFF2C75C), Color(0xFFF6FFF6)],
    ),
    NotoSkin(
      name: 'Basquete',
      description: 'Quadra de rua, tabela e muro ao sol',
      radius: 1,
      border: 1,
      font: 'ArchivoBlack',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF0E0),
        raised: Color(0xFFFFDDBB),
        text: Color(0xFF3A2015),
        muted: Color(0xFF695246),
        line: Color(0xFFD0BEAF),
        accent: Color(0xFFB2470D),
      ),
      preview: [Color(0xFFFFF0E0), Color(0xFFB2470D), Color(0xFF3A2015)],
    ),
    NotoSkin(
      name: 'Skate',
      description: 'Pista de concreto, rampa e adesivos',
      radius: 1,
      border: 1,
      font: 'Bungee',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF1F0F5),
        raised: Color(0xFFDEDCE8),
        text: Color(0xFF26213A),
        muted: Color(0xFF575367),
        line: Color(0xFFC0BEC8),
        accent: Color(0xFF5B3FB0),
      ),
      preview: [Color(0xFFF1F0F5), Color(0xFF5B3FB0), Color(0xFF26213A)],
    ),
    NotoSkin(
      name: 'Corrida',
      description: 'Curva da pista, zebra e bandeirada',
      radius: 1,
      border: 1,
      font: 'Righteous',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF20222B),
        raised: Color(0xFF313440),
        text: Color(0xFFF8F9FC),
        muted: Color(0xFFC4C5CA),
        line: Color(0xFF54565D),
        accent: Color(0xFFFF6B57),
      ),
      preview: [Color(0xFF20222B), Color(0xFFFF6B57), Color(0xFFF8F9FC)],
    ),
    NotoSkin(
      name: 'Aquarela',
      description: 'Manchas de tinta se espalhando no papel',
      radius: 1,
      border: 1,
      font: 'Satisfy',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFFDF8),
        raised: Color(0xFFF5F0EA),
        text: Color(0xFF2F2B45),
        muted: Color(0xFF615D70),
        line: Color(0xFFCDCBCD),
        accent: Color(0xFF7A4AA8),
      ),
      preview: [Color(0xFFFFFDF8), Color(0xFF7A4AA8), Color(0xFF2F2B45)],
    ),
    NotoSkin(
      name: 'Piano',
      description: 'Teclado enorme, luz de palco e partitura',
      radius: 1,
      border: 1,
      font: 'DMSerifDisplay',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF17161C),
        raised: Color(0xFF28262F),
        text: Color(0xFFFBF8F2),
        muted: Color(0xFFC4C2BF),
        line: Color(0xFF4E4C4F),
        accent: Color(0xFFE8C684),
      ),
      preview: [Color(0xFF17161C), Color(0xFFE8C684), Color(0xFFFBF8F2)],
    ),
    NotoSkin(
      name: 'Rock',
      description: 'Palco, caixas de som e luz cortando',
      radius: 1,
      border: 1,
      font: 'ArchivoBlack',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1B0F14),
        raised: Color(0xFF301A22),
        text: Color(0xFFFFF3F0),
        muted: Color(0xFFC8BCBB),
        line: Color(0xFF524649),
        accent: Color(0xFFFF5964),
      ),
      preview: [Color(0xFF1B0F14), Color(0xFFFF5964), Color(0xFFFFF3F0)],
    ),
    NotoSkin(
      name: 'Vitral',
      description: 'Rosácea colorida e luz no chão de pedra',
      radius: 1,
      border: 1,
      font: 'CrimsonPro',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1E1A33),
        raised: Color(0xFF2E294B),
        text: Color(0xFFFBF6EA),
        muted: Color(0xFFC6C1BE),
        line: Color(0xFF534F5F),
        accent: Color(0xFFF5C65B),
      ),
      preview: [Color(0xFF1E1A33), Color(0xFFF5C65B), Color(0xFFFBF6EA)],
    ),
    NotoSkin(
      name: 'Olaria',
      description: 'Prateleiras de vasos, torno e barro molhado',
      radius: 1,
      border: 1,
      font: 'Bitter',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFAEEE4),
        raised: Color(0xFFF1DCCB),
        text: Color(0xFF3F2418),
        muted: Color(0xFF6C5449),
        line: Color(0xFFCDBDB2),
        accent: Color(0xFF9A4522),
      ),
      preview: [Color(0xFFFAEEE4), Color(0xFF9A4522), Color(0xFF3F2418)],
    ),
    NotoSkin(
      name: 'Circo',
      description: 'Lona listrada, picadeiro e trapézio',
      radius: 1,
      border: 1,
      font: 'Chewy',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFFF1DD),
        raised: Color(0xFFFFDDB5),
        text: Color(0xFF431A22),
        muted: Color(0xFF704E4F),
        line: Color(0xFFD2BDB0),
        accent: Color(0xFFB3202F),
      ),
      preview: [Color(0xFFFFF1DD), Color(0xFFB3202F), Color(0xFF431A22)],
    ),
    NotoSkin(
      name: 'Synthwave',
      description: 'Sol listrado, grade infinita e palmeiras',
      radius: 1,
      border: 1,
      font: 'Orbitron',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF1C0F3A),
        raised: Color(0xFF2E1A58),
        text: Color(0xFFFFF0FF),
        muted: Color(0xFFC9BAD0),
        line: Color(0xFF524569),
        accent: Color(0xFFFF77D0),
      ),
      preview: [Color(0xFF1C0F3A), Color(0xFFFF77D0), Color(0xFFFFF0FF)],
    ),
    NotoSkin(
      name: 'Polaroid',
      description: 'Fotos no varal e luz de vazamento',
      radius: 1,
      border: 1,
      font: 'ShadowsIntoLight',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFFAF6EE),
        raised: Color(0xFFEFE6D6),
        text: Color(0xFF34302B),
        muted: Color(0xFF64605A),
        line: Color(0xFFCAC6BF),
        accent: Color(0xFF95502C),
      ),
      preview: [Color(0xFFFAF6EE), Color(0xFF95502C), Color(0xFF34302B)],
    ),
    NotoSkin(
      name: 'Máquina de Escrever',
      description: 'Teclas redondas, papel e fita vermelha',
      radius: 1,
      border: 1,
      font: 'SpecialElite',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3EEDF),
        raised: Color(0xFFE4DCC4),
        text: Color(0xFF2B2620),
        muted: Color(0xFF5B564E),
        line: Color(0xFFC3BEB1),
        accent: Color(0xFF8C2F28),
      ),
      preview: [Color(0xFFF3EEDF), Color(0xFF8C2F28), Color(0xFF2B2620)],
    ),
    NotoSkin(
      name: 'Planta Técnica',
      description: 'Papel azul, cotas e o projeto se traçando',
      radius: 1,
      border: 1,
      font: 'SpaceMono',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF12356B),
        raised: Color(0xFF1C4787),
        text: Color(0xFFF4F9FF),
        muted: Color(0xFFBECADB),
        line: Color(0xFF48648F),
        accent: Color(0xFF9FD4FF),
      ),
      preview: [Color(0xFF12356B), Color(0xFF9FD4FF), Color(0xFFF4F9FF)],
    ),
    NotoSkin(
      name: 'Madeira',
      description: 'Tábuas com nós, veios e serragem',
      radius: 1,
      border: 1,
      font: 'ZillaSlab',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF3E3CB),
        raised: Color(0xFFE6CFAC),
        text: Color(0xFF3B2412),
        muted: Color(0xFF67523E),
        line: Color(0xFFC7B59F),
        accent: Color(0xFF83460F),
      ),
      preview: [Color(0xFFF3E3CB), Color(0xFF83460F), Color(0xFF3B2412)],
    ),
    NotoSkin(
      name: 'Azulejo',
      description: 'Azulejos pintados à mão, azul e branco',
      radius: 1,
      border: 1,
      font: 'Merriweather',
      palette: SkinPalette(
        dark: false,
        surface: Color(0xFFF6FAFD),
        raised: Color(0xFFE1ECF6),
        text: Color(0xFF17305C),
        muted: Color(0xFF4D6083),
        line: Color(0xFFC0CAD6),
        accent: Color(0xFF1F4E9E),
      ),
      preview: [Color(0xFFF6FAFD), Color(0xFF1F4E9E), Color(0xFF17305C)],
    ),
    NotoSkin(
      name: 'Breu',
      description: 'Preto de verdade, que descansa a vista',
      radius: 1,
      border: 1,
      font: 'Inter',
      palette: SkinPalette(
        dark: true,
        surface: Color(0xFF000000),
        raised: Color(0xFF141416),
        text: Color(0xFFF5F5F7),
        muted: Color(0xFFBABABC),
        line: Color(0xFF3B3B3B),
        accent: Color(0xFFA9B4FF),
      ),
      preview: [Color(0xFF000000), Color(0xFFA9B4FF), Color(0xFFF5F5F7)],
    ),
  ];

  static int safeIndex(int index) =>
      index >= 0 && index < all.length ? index : 0;

  /// Skin que vale para uma nota: a dela, quando ela tem uma; senão, a do
  /// app. Nulo na nota = "seguir a skin do app", sem guardar nada a mais.
  static NotoSkin skinForNote(int? noteSkin, int appSkin) =>
      all[safeIndex(noteSkin ?? appSkin)];

  /// Skin em uso. O app tem uma loja só, então guardar aqui é seguro; a tela
  /// é reconstruída inteira quando a skin muda.
  static NotoSkin current = all.first;

  bool get isPixel => radius == 0;

  /// Plano de fundo animado da skin (4.7): uma cena própria, desenhada
  /// por código (noto_scenes.dart), que conta o tema da skin. A
  /// Brutalista e o Caderno são estáticos de propósito (blocos e papel).
  SkinBackground get background {
    switch (name) {
      case 'Padrão':
        return const SkinBackground(SkinScene.calm, 14.0);
      case 'Pixelada':
        return const SkinBackground(SkinScene.pixelSky, 30.0);
      case 'Game Boy':
        return const SkinBackground(SkinScene.lcd, 8.0);
      case 'Terminal':
        return const SkinBackground(SkinScene.codeRain, 6.0);
      case 'Neon':
        return const SkinBackground(SkinScene.neonSign, 4.0);
      case 'Brutalista':
        return const SkinBackground(SkinScene.blocks, 6.0);
      case 'Caderno':
        return const SkinBackground(SkinScene.paper, 6.0);
      case 'Bolha':
        return const SkinBackground(SkinScene.soap, 14.0);
      case 'Oceano':
        return const SkinBackground(SkinScene.sea, 9.0);
      case 'Pôr do Sol':
        return const SkinBackground(SkinScene.synthwave, 4.0);
      case 'Floresta':
        return const SkinBackground(SkinScene.forest, 12.0);
      case 'Espaço':
        return const SkinBackground(SkinScene.space, 20.0);
      case 'Noite Estrelada':
        return const SkinBackground(SkinScene.starryNight, 16.0);
      case 'Meia-noite':
        return const SkinBackground(SkinScene.moonClouds, 60.0);
      case 'Chiclete':
        return const SkinBackground(SkinScene.gum, 6.0);
      case 'Código':
        return const SkinBackground(SkinScene.editor, 30.0);
      case 'Lavanda':
        return const SkinBackground(SkinScene.lavender, 6.0);
      case 'Café':
        return const SkinBackground(SkinScene.coffee, 7.0);
      case 'Menta':
        return const SkinBackground(SkinScene.mint, 12.0);
      case 'Cidade':
        return const SkinBackground(SkinScene.city, 16.0);
      case 'Gelo':
        return const SkinBackground(SkinScene.frost, 12.0);
      case 'Grafite':
        return const SkinBackground(SkinScene.blueprint, 16.0);
      case 'Limão':
        return const SkinBackground(SkinScene.citrus, 10.0);
      case 'Vulcão':
        return const SkinBackground(SkinScene.lava, 7.0);
      case 'Aurora Boreal':
        return const SkinBackground(SkinScene.aurora, 14.0);
      case 'Deserto':
        return const SkinBackground(SkinScene.dunes, 8.0);
      case 'Sakura':
        return const SkinBackground(SkinScene.sakura, 14.0);
      case 'Chuva':
        return const SkinBackground(SkinScene.rain, 6.0);
      case 'Inverno':
        return const SkinBackground(SkinScene.snow, 16.0);
      case 'Outono':
        return const SkinBackground(SkinScene.autumn, 14.0);
      case 'Praia':
        return const SkinBackground(SkinScene.beach, 12.0);
      case 'Pântano':
        return const SkinBackground(SkinScene.swamp, 14.0);
      case 'Balões':
        return const SkinBackground(SkinScene.balloons, 24.0);
      case 'Natal':
        return const SkinBackground(SkinScene.christmas, 14.0);
      case 'Festa Junina':
        return const SkinBackground(SkinScene.juneFest, 10.0);
      case 'Jardim':
        return const SkinBackground(SkinScene.garden, 16.0);
      case 'Cogumelos':
        return const SkinBackground(SkinScene.mushrooms, 14.0);
      case 'Savana':
        return const SkinBackground(SkinScene.savanna, 18.0);
      case 'Vinil':
        return const SkinBackground(SkinScene.vinyl, 12.0);
      case 'Mapa do Tesouro':
        return const SkinBackground(SkinScene.treasure, 16.0);
      case 'Origami':
        return const SkinBackground(SkinScene.origami, 18.0);
      case 'Jurássico':
        return const SkinBackground(SkinScene.jurassic, 18.0);
      case 'Relojoaria':
        return const SkinBackground(SkinScene.clockwork, 16.0);
      case 'Biblioteca':
        return const SkinBackground(SkinScene.library, 14.0);
      case 'Trem':
        return const SkinBackground(SkinScene.train, 16.0);
      case 'Zen':
        return const SkinBackground(SkinScene.zen, 18.0);
      case 'Gatinhos':
        return const SkinBackground(SkinScene.cats, 14.0);
      case 'Sorveteria':
        return const SkinBackground(SkinScene.iceCream, 16.0);
      case 'Laboratório':
        return const SkinBackground(SkinScene.lab, 14.0);
      case 'Arco-íris':
        return const SkinBackground(SkinScene.rainbow, 18.0);
      case 'Cinema':
        return const SkinBackground(SkinScene.cinema, 12.0);
      case 'Fazenda':
        return const SkinBackground(SkinScene.farm, 16.0);
      case 'Abissal':
        return const SkinBackground(SkinScene.abyss, 16.0);
      case 'Acampamento':
        return const SkinBackground(SkinScene.camp, 14.0);
      case 'Estádio':
        return const SkinBackground(SkinScene.stadium, 14.0);
      case 'Padaria':
        return const SkinBackground(SkinScene.bakery, 14.0);
      case 'Brinquedos':
        return const SkinBackground(SkinScene.toys, 14.0);
      case 'Piquenique':
        return const SkinBackground(SkinScene.picnic, 16.0);
      case 'Amazônia':
        return const SkinBackground(SkinScene.amazon, 16.0);
      case 'Girassol':
        return const SkinBackground(SkinScene.sunflower, 16.0);
      case 'Tempestade':
        return const SkinBackground(SkinScene.storm, 14.0);
      case 'Nas Nuvens':
        return const SkinBackground(SkinScene.aloft, 18.0);
      case 'Farol':
        return const SkinBackground(SkinScene.lighthouse, 14.0);
      case 'Faroeste':
        return const SkinBackground(SkinScene.west, 16.0);
      case 'Área de Trabalho':
        return const SkinBackground(SkinScene.desktop, 16.0);
      case 'Fita Cassete':
        return const SkinBackground(SkinScene.cassette, 12.0);
      case 'Papel Kraft':
        return const SkinBackground(SkinScene.kraft, 18.0);
      case 'Quadro-negro':
        return const SkinBackground(SkinScene.chalkboard, 16.0);
      case 'Carnaval':
        return const SkinBackground(SkinScene.carnival, 14.0);
      case 'Aniversário':
        return const SkinBackground(SkinScene.birthday, 14.0);
      case 'Chá da Tarde':
        return const SkinBackground(SkinScene.teaParty, 16.0);
      case 'Tricô':
        return const SkinBackground(SkinScene.knitting, 16.0);
      case 'Algodão-doce':
        return const SkinBackground(SkinScene.candyFloss, 16.0);
      case 'Cachoeira':
        return const SkinBackground(SkinScene.waterfall, 14.0);
      case 'Bambuzal':
        return const SkinBackground(SkinScene.bamboo, 16.0);
      case 'Recife':
        return const SkinBackground(SkinScene.reef, 14.0);
      case 'Eclipse':
        return const SkinBackground(SkinScene.eclipse, 18.0);
      case 'Meteoros':
        return const SkinBackground(SkinScene.meteors, 14.0);
      case 'Neblina':
        return const SkinBackground(SkinScene.fog, 20.0);
      case 'Museu':
        return const SkinBackground(SkinScene.museum, 16.0);
      case 'Feira Livre':
        return const SkinBackground(SkinScene.market, 16.0);
      case 'Castelo':
        return const SkinBackground(SkinScene.castle, 16.0);
      case 'Fliperama':
        return const SkinBackground(SkinScene.arcade, 14.0);
      case 'TV de Tubo':
        return const SkinBackground(SkinScene.tubeTv, 15.0);
      case 'Circuito':
        return const SkinBackground(SkinScene.circuit, 14.0);
      case 'Mármore':
        return const SkinBackground(SkinScene.marble, 20.0);
      case 'Cortiça':
        return const SkinBackground(SkinScene.cork, 16.0);
      case 'Jeans':
        return const SkinBackground(SkinScene.denim, 18.0);
      case 'Lanternas':
        return const SkinBackground(SkinScene.lanterns, 16.0);
      case 'Páscoa':
        return const SkinBackground(SkinScene.easter, 16.0);
      case 'Ano Novo':
        return const SkinBackground(SkinScene.newYear, 14.0);
      case 'Pelúcia':
        return const SkinBackground(SkinScene.plush, 16.0);
      case 'Soninho':
        return const SkinBackground(SkinScene.sleepy, 18.0);
      case 'Sushi':
        return const SkinBackground(SkinScene.sushi, 14.0);
      case 'Pizzaria':
        return const SkinBackground(SkinScene.pizzeria, 14.0);
      case 'Melancia':
        return const SkinBackground(SkinScene.watermelon, 14.0);
      case 'Chocolate':
        return const SkinBackground(SkinScene.chocolate, 14.0);
      case 'Hamburgueria':
        return const SkinBackground(SkinScene.burger, 12.0);
      case 'Churrasco':
        return const SkinBackground(SkinScene.barbecue, 12.0);
      case 'Caverna':
        return const SkinBackground(SkinScene.cave, 16.0);
      case 'Horta':
        return const SkinBackground(SkinScene.veggies, 18.0);
      case 'Colmeia':
        return const SkinBackground(SkinScene.hive, 14.0);
      case 'Tulipas':
        return const SkinBackground(SkinScene.tulips, 16.0);
      case 'Submarino':
        return const SkinBackground(SkinScene.submarine, 16.0);
      case 'Navio Pirata':
        return const SkinBackground(SkinScene.pirate, 14.0);
      case 'Atlântida':
        return const SkinBackground(SkinScene.atlantis, 18.0);
      case 'Iceberg':
        return const SkinBackground(SkinScene.iceberg, 18.0);
      case 'Surfe':
        return const SkinBackground(SkinScene.surf, 10.0);
      case 'Furacão':
        return const SkinBackground(SkinScene.hurricane, 8.0);
      case 'Amanhecer':
        return const SkinBackground(SkinScene.dawn, 20.0);
      case 'Pipas':
        return const SkinBackground(SkinScene.kites, 14.0);
      case 'Marte':
        return const SkinBackground(SkinScene.mars, 18.0);
      case 'Saturno':
        return const SkinBackground(SkinScene.saturn, 20.0);
      case 'Buraco Negro':
        return const SkinBackground(SkinScene.blackHole, 16.0);
      case 'Constelações':
        return const SkinBackground(SkinScene.constellations, 22.0);
      case 'Microscópio':
        return const SkinBackground(SkinScene.microscope, 16.0);
      case 'Egito':
        return const SkinBackground(SkinScene.egypt, 18.0);
      case 'Veneza':
        return const SkinBackground(SkinScene.venice, 16.0);
      case 'Grécia':
        return const SkinBackground(SkinScene.greece, 18.0);
      case 'Rio de Janeiro':
        return const SkinBackground(SkinScene.rio, 18.0);
      case 'Sertão':
        return const SkinBackground(SkinScene.sertao, 16.0);
      case 'Marrocos':
        return const SkinBackground(SkinScene.morocco, 16.0);
      case 'Tóquio':
        return const SkinBackground(SkinScene.tokyo, 14.0);
      case 'Metrô':
        return const SkinBackground(SkinScene.subway, 10.0);
      case 'Aeroporto':
        return const SkinBackground(SkinScene.airport, 16.0);
      case 'Lavanderia':
        return const SkinBackground(SkinScene.laundry, 12.0);
      case 'Fadas':
        return const SkinBackground(SkinScene.fairies, 16.0);
      case 'Magia':
        return const SkinBackground(SkinScene.magic, 16.0);
      case 'Sereia':
        return const SkinBackground(SkinScene.mermaid, 18.0);
      case 'Ilhas Flutuantes':
        return const SkinBackground(SkinScene.skyIslands, 20.0);
      case 'Labirinto':
        return const SkinBackground(SkinScene.labyrinth, 14.0);
      case 'Xadrez':
        return const SkinBackground(SkinScene.chess, 16.0);
      case 'Baralho':
        return const SkinBackground(SkinScene.cards, 14.0);
      case 'Basquete':
        return const SkinBackground(SkinScene.basketball, 12.0);
      case 'Skate':
        return const SkinBackground(SkinScene.skate, 12.0);
      case 'Corrida':
        return const SkinBackground(SkinScene.racing, 8.0);
      case 'Aquarela':
        return const SkinBackground(SkinScene.watercolor, 18.0);
      case 'Piano':
        return const SkinBackground(SkinScene.piano, 14.0);
      case 'Rock':
        return const SkinBackground(SkinScene.rock, 10.0);
      case 'Vitral':
        return const SkinBackground(SkinScene.stainedGlass, 18.0);
      case 'Olaria':
        return const SkinBackground(SkinScene.pottery, 14.0);
      case 'Circo':
        return const SkinBackground(SkinScene.circus, 14.0);
      case 'Synthwave':
        return const SkinBackground(SkinScene.retrowave, 10.0);
      case 'Polaroid':
        return const SkinBackground(SkinScene.polaroid, 16.0);
      case 'Máquina de Escrever':
        return const SkinBackground(SkinScene.typewriter, 14.0);
      case 'Planta Técnica':
        return const SkinBackground(SkinScene.floorPlan, 16.0);
      case 'Madeira':
        return const SkinBackground(SkinScene.wood, 20.0);
      case 'Azulejo':
        return const SkinBackground(SkinScene.tiles, 18.0);
      case 'Breu':
        return const SkinBackground(SkinScene.pitch, 20.0);
      // Sem cena: fundo liso, só a cor do tema.
      case 'Neutra':
        return const SkinBackground(SkinScene.none, 10.0);
      default:
        return const SkinBackground(SkinScene.calm, 14);
    }
  }

  /// Cenas sem movimento (não precisam de animação rodando).
  bool get staticBackground =>
      background.scene == SkinScene.blocks ||
      background.scene == SkinScene.paper ||
      background.scene == SkinScene.none;
}

/// Plano de fundo de uma skin: a cena e a duração de um ciclo.
class SkinBackground {
  const SkinBackground(this.scene, this.seconds);
  final SkinScene scene;
  final double seconds;
}

/// Uma cena por skin (ver noto_scenes.dart).
enum SkinScene {
  none,
  calm,
  pixelSky,
  lcd,
  codeRain,
  neonSign,
  blocks,
  paper,
  soap,
  sea,
  synthwave,
  forest,
  space,
  starryNight,
  moonClouds,
  gum,
  editor,
  lavender,
  coffee,
  mint,
  city,
  frost,
  blueprint,
  citrus,
  lava,
  aurora,
  dunes,
  sakura,
  rain,
  snow,
  autumn,
  beach,
  swamp,
  balloons,
  christmas,
  juneFest,
  garden,
  mushrooms,
  savanna,
  vinyl,
  treasure,
  origami,
  jurassic,
  clockwork,
  library,
  train,
  zen,
  cats,
  iceCream,
  lab,
  rainbow,
  cinema,
  farm,
  abyss,
  camp,
  stadium,
  bakery,
  toys,
  picnic,
  amazon,
  sunflower,
  storm,
  aloft,
  lighthouse,
  west,
  desktop,
  cassette,
  kraft,
  chalkboard,
  carnival,
  birthday,
  teaParty,
  knitting,
  candyFloss,
  waterfall,
  bamboo,
  reef,
  eclipse,
  meteors,
  fog,
  museum,
  market,
  castle,
  arcade,
  tubeTv,
  circuit,
  marble,
  cork,
  denim,
  lanterns,
  easter,
  newYear,
  plush,
  sleepy,
  sushi,
  pizzeria,
  watermelon,
  chocolate,
  burger,
  barbecue,
  cave,
  veggies,
  hive,
  tulips,
  submarine,
  pirate,
  atlantis,
  iceberg,
  surf,
  hurricane,
  dawn,
  kites,
  mars,
  saturn,
  blackHole,
  constellations,
  microscope,
  egypt,
  venice,
  greece,
  rio,
  sertao,
  morocco,
  tokyo,
  subway,
  airport,
  laundry,
  fairies,
  magic,
  mermaid,
  skyIslands,
  labyrinth,
  chess,
  cards,
  basketball,
  skate,
  racing,
  watercolor,
  piano,
  rock,
  stainedGlass,
  pottery,
  circus,
  retrowave,
  polaroid,
  typewriter,
  floorPlan,
  wood,
  tiles,
  pitch,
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

/// Mesmo que [skinRadius], mas para uma skin passada — usado pelo card e
/// pelo editor de uma nota com skin própria, sem tocar na skin do app.
BorderRadius skinRadiusFor(NotoSkin skin, double r) =>
    BorderRadius.circular(r * skin.radius);

Radius skinRad(double r) => Radius.circular(r * NotoSkin.current.radius);

/// Mesmo que [skinRad], mas para uma skin passada.
Radius skinRadFor(NotoSkin skin, double r) =>
    Radius.circular(r * skin.radius);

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

/// Mesmo que [skinShadow], mas para uma skin passada.
List<BoxShadow> skinShadowFor(NotoSkin skin, Color line, Color accent) {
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
            // Amostra de tamanho fixo: não cresce com a letra do sistema.
            textScaler: TextScaler.noScaling,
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

/// Período do dia: 0 = manhã (5h–12h), 1 = tarde (12h–18h), 2 = noite.
/// Usado pelas cenas que mudam com a hora (Pixelada, Floresta) e pelos
/// temas programados por horário.
int dayPeriod(DateTime now) =>
    now.hour >= 5 && now.hour < 12 ? 0 : (now.hour >= 12 && now.hour < 18 ? 1 : 2);

const dayPeriodNames = ['Manhã (5h às 12h)', 'Tarde (12h às 18h)', 'Noite (18h às 5h)'];
