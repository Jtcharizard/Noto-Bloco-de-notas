import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'noto_skins.dart';

part 'noto_typing_fx_extra.dart';

/// Avisa a camada de desenho que uma letra foi escrita.
class TypingFxController extends ChangeNotifier {
  void pulse() => notifyListeners();
}

/// Acha o campo editável dentro de um campo de texto (para saber onde
/// fica o cursor).
RenderEditable? findEditableIn(RenderObject? node) {
  if (node == null) return null;
  if (node is RenderEditable) return node;
  RenderEditable? found;
  node.visitChildren((child) {
    found ??= findEditableIn(child);
  });
  return found;
}

/// Como a marca de escrita de cada skin é desenhada.
enum WritingFxShape {
  /// Onda suave, para skins leves.
  wave,

  /// Blocos de pixel, para skins de videogame.
  pixel,

  /// Blocos em tons de LCD verde (Game Boy).
  lcd,

  /// Cursor de bloco e varredura de tela, como um terminal.
  terminal,

  /// Tubo brilhante com halo, para skins neon.
  neon,

  /// Barra carimbada com sombra dura, para skins brutalistas.
  stamp,

  /// Traço de tinta que engrossa e afina, para skins de papel.
  ink,

  /// Cacto brotando, para a skin Deserto.
  cactus,

  /// Flor de cerejeira abrindo, para a Sakura.
  blossom,

  /// Folha de outono girando, para a skin Outono.
  autumnLeaf,

  /// Lápis riscando o papel, para o Caderno.
  pencil,

  /// Bolha macia que estica e encolhe.
  blob,

  /// Linha em zigue-zague.
  zigzag,

  /// Cantoneira de código.
  bracket,

  /// Pinguinhos de chuva, para a skin Chuva.
  rain,

  /// Moldura de letreiro de neon.
  sign,

  /// Bolha de sabão que enche e estoura.
  bubble,

  /// Ondas na água, para skins de mar.
  ripple,

  /// Sol nascendo atrás da linha do horizonte.
  sunset,

  /// Folha de samambaia abrindo, para a Floresta.
  fern,

  /// Planeta com anel em órbita, para o Espaço.
  orbit,

  /// Estrela de quatro pontas com brilho.
  star,

  /// Lua crescente se desenhando.
  crescent,

  /// Bola de chiclete que estica.
  gum,

  /// Ramo de flor balançando, para a Lavanda.
  sprig,

  /// Copo de café com vapor subindo, para o Café.
  coffee,

  /// Par de folhas, para a Menta.
  leaf,

  /// Céu de prédios com janelas acendendo, para a Cidade.
  skyline,

  /// Lasca de cristal, para o Gelo.
  crystal,

  /// Rodela de fruta cítrica, para o Limão.
  citrus,

  /// Vulcão com lava subindo.
  volcano,

  /// Floco de neve de seis pontas, para o Inverno.
  snow,

  /// Guarda-sol de praia na areia.
  beach,

  /// Junco balançando no brejo, para o Pântano.
  reed,

  /// Balão subindo com o fio balançando.
  balloon,

  /// Pinheirinho com luzes, para o Natal.
  pine,

  /// Bandeirinhas no varal, para a Festa Junina.
  pennant,

  /// Borboleta batendo as asas, para o Jardim.
  butterfly,

  /// Cogumelo brotando, para a skin Cogumelos.
  mushroom,

  /// Pegadas, para a Savana.
  paw,

  /// Disco girando com uma nota, para o Vinil.
  record,

  /// Rota pontilhada até o X, para o Mapa do Tesouro.
  route,

  /// Aviãozinho de papel, para o Origami.
  paperPlane,

  /// Três riscos de garra, para o Jurássico.
  claw,

  /// Engrenagem girando, para a Relojoaria.
  gear,

  /// Livro que se abre, para a Biblioteca.
  book,

  /// Trilho com fumaça, para o Trem.
  rails,

  /// Pedrinhas empilhadas, para o Zen.
  stones,

  /// Carinha de gato, para os Gatinhos.
  catFace,

  /// Casquinha com bolas, para a Sorveteria.
  cone,

  /// Vidrinho borbulhando, para o Laboratório.
  flask,

  /// Arco-íris, para o tema de mesmo nome.
  bow,

  /// Pipoca pulando, para o Cinema.
  popcorn,

  /// Ovelhinha, para a Fazenda.
  sheep,

  /// Água-viva, para o Abissal.
  jelly,

  /// Foguinho, para o Acampamento.
  flame,

  /// Bola quicando, para o Estádio.
  ball,

  /// Pãozinho com vapor, para a Padaria.
  bread,

  /// Bloquinhos empilhados, para os Brinquedos.
  block,

  /// Morango, para o Piquenique.
  berry,

  /// Cipó que cresce, para a Amazônia.
  vine,

  /// Girassol que abre, para o tema de mesmo nome.
  daisy,

  /// Raiozinho, para a Tempestade.
  bolt,

  /// Nuvem com aviãozinho, para Nas Nuvens.
  puffCloud,

  /// Facho de luz, para o Farol.
  beam,

  /// Laço girando, para o Faroeste.
  lasso,

  /// Setinha que clica, para a Área de Trabalho.
  cursor,

  /// Barras de som, para a Fita Cassete.
  bars,

  /// Pesponto, para o Papel Kraft.
  stitch,

  /// Risco de giz, para o Quadro-negro.
  chalk,

  /// Serpentina, para o Carnaval.
  streamer,

  /// Velinha acesa, para o Aniversário.
  candle,

  /// Xícara com vapor, para Chá da Tarde.
  teacup,

  /// Pontos de tricô, para Tricô.
  knitting,

  /// Algodão no palito, para Algodão-doce.
  floss,

  /// Fios de água, para Cachoeira.
  splash,

  /// Broto de bambu, para Bambuzal.
  shoot,

  /// Peixinhos, para Recife.
  fish,

  /// Coroa do sol, para Eclipse.
  corona,

  /// Estrela cadente, para Meteoros.
  meteor,

  /// Faixas de bruma, para Neblina.
  mist,

  /// Quadro, para Museu.
  frame,

  /// Frutas, para Feira Livre.
  fruit,

  /// Torre com bandeira, para Castelo.
  tower,

  /// Ficha, para Fliperama.
  token,

  /// Tevê com antena, para TV de Tubo.
  antenna,

  /// Trilha de circuito, para Circuito.
  trace,

  /// Veio dourado, para Mármore.
  vein,

  /// Bilhete com alfinete, para Cortiça.
  pin,

  /// Pesponto duplo, para Jeans.
  denim,

  /// Lanterna de papel, para Lanternas.
  lantern,

  /// Ovo pintado, para Páscoa.
  egg,

  /// Fogo de artifício, para Ano Novo.
  spark,

  /// Desenho próprio de cada tema da 5.0, escrito em [WritingFxStyle.glyph].
  glyph,
}

class WritingFxStyle {
  const WritingFxStyle(
    this.shape,
    this.main, {
    this.second,
    this.glow = 0,
    this.weight = 1,
    this.steps = 0,
    this.shadow,
    this.glyph = '',
  });

  /// Desenho curto do [WritingFxShape.glyph], ver [_WorldFx._glyph].
  final String glyph;

  final WritingFxShape shape;
  final Color main;
  final Color? second;

  /// Desfoque do brilho. 0 = sem brilho.
  final double glow;

  /// Espessura do traço (multiplicador).
  final double weight;

  /// Quadros da animação em blocos (0 = suave).
  final int steps;

  /// Cor da sombra dura.
  final Color? shadow;
}

/// A marca de escrita de cada skin. Cada uma segue o estilo da sua skin.
WritingFxStyle writingFxStyleFor(NotoSkin skin, ColorScheme cs) {
  final accent = cs.primary;
  final second = cs.tertiary;
  switch (skin.name) {
    case 'Pixelada':
      return WritingFxStyle(
        WritingFxShape.pixel,
        accent,
        second: second,
        weight: 1.1,
        steps: 5,
      );
    case 'Game Boy':
      return const WritingFxStyle(
        WritingFxShape.lcd,
        Color(0xFF0F380F),
        second: Color(0xFF306230),
        weight: 1.2,
        steps: 6,
      );
    case 'Terminal':
      return const WritingFxStyle(
        WritingFxShape.terminal,
        Color(0xFF39FF14),
        second: Color(0xFF7CFC7C),
        weight: 1,
      );
    case 'Código':
      return WritingFxStyle(
        WritingFxShape.bracket,
        accent,
        second: second,
        weight: 1,
      );
    case 'Grafite':
      return WritingFxStyle(
        WritingFxShape.bracket,
        accent,
        second: cs.outline,
        weight: .8,
      );
    case 'Meia-noite':
      return WritingFxStyle(
        WritingFxShape.crescent,
        accent,
        second: second,
        glow: 7,
      );
    case 'Chiclete':
      return const WritingFxStyle(
        WritingFxShape.gum,
        Color(0xFFFF2E88),
        second: Colors.white,
        weight: 1.1,
      );
    case 'Lavanda':
      return const WritingFxStyle(
        WritingFxShape.sprig,
        Color(0xFF8B5CF6),
        second: Color(0xFFD8B4FE),
        weight: 1,
      );
    case 'Café':
      return const WritingFxStyle(
        WritingFxShape.coffee,
        Color(0xFF7B4B26),
        second: Color(0xFFF5E6D3),
        weight: 1,
      );
    case 'Menta':
      return WritingFxStyle(
        WritingFxShape.leaf,
        accent,
        second: const Color(0xFF34D399),
        weight: 1,
      );
    case 'Cidade':
      return WritingFxStyle(
        WritingFxShape.skyline,
        accent,
        second: const Color(0xFFF4F1E6),
        weight: 1,
        steps: 4,
      );
    case 'Gelo':
      return const WritingFxStyle(
        WritingFxShape.crystal,
        Color(0xFF38BDF8),
        second: Color(0xFFEAF7FF),
        weight: .9,
      );
    case 'Limão':
      // Amarelo firme com contorno escuro: no papel claro da skin, o
      // amarelo pálido do destaque sumia.
      return const WritingFxStyle(
        WritingFxShape.citrus,
        Color(0xFFF4D03F),
        second: Color(0xFFFFFBE0),
        weight: 1.1,
      );
    case 'Vulcão':
      return WritingFxStyle(
        WritingFxShape.volcano,
        accent,
        second: const Color(0xFFFFD08A),
        glow: 12,
      );
    case 'Inverno':
      return const WritingFxStyle(
        WritingFxShape.snow,
        Color(0xFFBFDBFE),
        second: Colors.white,
        weight: .9,
      );
    case 'Praia':
      return WritingFxStyle(
        WritingFxShape.beach,
        accent,
        second: const Color(0xFF1E6F8C),
        weight: 1,
      );
    case 'Pântano':
      return WritingFxStyle(
        WritingFxShape.reed,
        const Color(0xFFA3E635),
        second: accent,
        glow: 8,
      );
    case 'Balões':
      return WritingFxStyle(
        WritingFxShape.balloon,
        accent,
        second: second,
        weight: 1,
      );
    case 'Bolha':
      return WritingFxStyle(
        WritingFxShape.bubble,
        accent,
        second: second,
        weight: 1,
      );
    case 'Oceano':
      return const WritingFxStyle(
        WritingFxShape.ripple,
        Color(0xFF38BDF8),
        second: Color(0xFFEAFCFF),
        weight: 1,
      );
    case 'Brutalista':
      return const WritingFxStyle(
        WritingFxShape.stamp,
        Color(0xFF111111),
        second: Color(0xFFFFD400),
        shadow: Color(0xFF111111),
        weight: 1.3,
      );
    case 'Floresta':
      return const WritingFxStyle(
        WritingFxShape.fern,
        Color(0xFF86EFAC),
        second: Color(0xFF166534),
        weight: 1,
      );
    case 'Caderno':
      return WritingFxStyle(
        WritingFxShape.pencil,
        accent,
        second: second,
        weight: 1.1,
      );
    case 'Deserto':
      return const WritingFxStyle(
        WritingFxShape.cactus,
        Color(0xFF4F7A3A),
        second: Color(0xFFD9964A),
        weight: 1.1,
      );
    case 'Sakura':
      return const WritingFxStyle(
        WritingFxShape.blossom,
        Color(0xFFF472B6),
        second: Color(0xFFFFF176),
        weight: 1.1,
      );
    case 'Outono':
      return const WritingFxStyle(
        WritingFxShape.autumnLeaf,
        Color(0xFFD97706),
        second: Color(0xFFB45309),
        weight: 1.1,
      );
    case 'Neon':
      return WritingFxStyle(
        WritingFxShape.sign,
        accent,
        second: const Color(0xFF00E5FF),
        glow: 14,
      );
    case 'Aurora Boreal':
      return WritingFxStyle(
        WritingFxShape.neon,
        accent,
        second: const Color(0xFF9D4EDD),
        glow: 12,
      );
    case 'Espaço':
      return WritingFxStyle(
        WritingFxShape.orbit,
        accent,
        second: const Color(0xFFE8ECFF),
        glow: 11,
      );
    case 'Noite Estrelada':
      return WritingFxStyle(
        WritingFxShape.star,
        accent,
        second: const Color(0xFFFFF3B0),
        glow: 11,
      );
    case 'Chuva':
      return WritingFxStyle(
        WritingFxShape.rain,
        accent,
        second: const Color(0xFFE6F1FA),
        weight: .9,
      );
    case 'Natal':
      return WritingFxStyle(
        WritingFxShape.pine,
        const Color(0xFF5FCF94),
        second: accent,
        glow: 6,
      );
    case 'Festa Junina':
      return WritingFxStyle(
        WritingFxShape.pennant,
        accent,
        second: const Color(0xFF3EC1D3),
      );
    case 'Jardim':
      return WritingFxStyle(
        WritingFxShape.butterfly,
        accent,
        second: const Color(0xFFFF922B),
      );
    case 'Cogumelos':
      return WritingFxStyle(
        WritingFxShape.mushroom,
        accent,
        second: const Color(0xFFFF7EB6),
        glow: 8,
      );
    case 'Savana':
      return WritingFxStyle(
        WritingFxShape.paw,
        accent,
        second: const Color(0xFFFFE9A8),
      );
    case 'Vinil':
      return WritingFxStyle(
        WritingFxShape.record,
        accent,
        second: const Color(0xFF6FC3C0),
      );
    case 'Mapa do Tesouro':
      return WritingFxStyle(
        WritingFxShape.route,
        accent,
        second: const Color(0xFF6B4526),
      );
    case 'Origami':
      return WritingFxStyle(
        WritingFxShape.paperPlane,
        accent,
        second: const Color(0xFF7C96CB),
      );
    case 'Jurássico':
      return WritingFxStyle(
        WritingFxShape.claw,
        accent,
        second: const Color(0xFF8FD16A),
      );
    case 'Relojoaria':
      return WritingFxStyle(
        WritingFxShape.gear,
        accent,
        second: const Color(0xFFB9C3C8),
      );
    case 'Biblioteca':
      return WritingFxStyle(
        WritingFxShape.book,
        accent,
        second: const Color(0xFFFBEEDC),
      );
    case 'Trem':
      return WritingFxStyle(
        WritingFxShape.rails,
        accent,
        second: const Color(0xFF4C6673),
      );
    case 'Zen':
      return WritingFxStyle(
        WritingFxShape.stones,
        accent,
        second: const Color(0xFF7D8580),
      );
    case 'Gatinhos':
      return WritingFxStyle(
        WritingFxShape.catFace,
        accent,
        second: const Color(0xFFF2B36B),
      );
    case 'Sorveteria':
      return WritingFxStyle(
        WritingFxShape.cone,
        accent,
        second: const Color(0xFFE2A65A),
      );
    case 'Laboratório':
      return WritingFxStyle(
        WritingFxShape.flask,
        accent,
        second: const Color(0xFFFF7FA8),
      );
    case 'Arco-íris':
      return WritingFxStyle(
        WritingFxShape.bow,
        accent,
        second: const Color(0xFFFF7A85),
      );
    case 'Cinema':
      return WritingFxStyle(
        WritingFxShape.popcorn,
        accent,
        second: const Color(0xFFFFF3D0),
      );
    case 'Fazenda':
      return WritingFxStyle(
        WritingFxShape.sheep,
        accent,
        second: const Color(0xFFFFFDF6),
      );
    case 'Abissal':
      return WritingFxStyle(
        WritingFxShape.jelly,
        accent,
        second: const Color(0xFFB58CFF),
      );
    case 'Acampamento':
      return WritingFxStyle(
        WritingFxShape.flame,
        accent,
        second: const Color(0xFFFFE27A),
      );
    case 'Estádio':
      return WritingFxStyle(
        WritingFxShape.ball,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Padaria':
      return WritingFxStyle(
        WritingFxShape.bread,
        accent,
        second: const Color(0xFFFFE3AE),
      );
    case 'Brinquedos':
      return WritingFxStyle(
        WritingFxShape.block,
        accent,
        second: const Color(0xFF4F9BD9),
      );
    case 'Piquenique':
      return WritingFxStyle(
        WritingFxShape.berry,
        accent,
        second: const Color(0xFF4F9A50),
      );
    case 'Amazônia':
      return WritingFxStyle(
        WritingFxShape.vine,
        accent,
        second: const Color(0xFF5FB266),
      );
    case 'Girassol':
      return WritingFxStyle(
        WritingFxShape.daisy,
        accent,
        second: const Color(0xFFFFC52E),
      );
    case 'Tempestade':
      return WritingFxStyle(
        WritingFxShape.bolt,
        accent,
        second: const Color(0xFFB9C6FF),
      );
    case 'Nas Nuvens':
      return WritingFxStyle(
        WritingFxShape.puffCloud,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Farol':
      return WritingFxStyle(
        WritingFxShape.beam,
        accent,
        second: const Color(0xFFFFF0B0),
      );
    case 'Faroeste':
      return WritingFxStyle(
        WritingFxShape.lasso,
        accent,
        second: const Color(0xFFC98B4E),
      );
    case 'Área de Trabalho':
      return WritingFxStyle(
        WritingFxShape.cursor,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Fita Cassete':
      return WritingFxStyle(
        WritingFxShape.bars,
        accent,
        second: const Color(0xFFFF5F8F),
      );
    case 'Papel Kraft':
      return WritingFxStyle(
        WritingFxShape.stitch,
        accent,
        second: const Color(0xFFFFF4E0),
      );
    case 'Quadro-negro':
      return WritingFxStyle(
        WritingFxShape.chalk,
        accent,
        second: const Color(0xFFF5F7EF),
      );
    case 'Carnaval':
      return WritingFxStyle(
        WritingFxShape.streamer,
        accent,
        second: const Color(0xFFFF5F8F),
      );
    case 'Aniversário':
      return WritingFxStyle(
        WritingFxShape.candle,
        accent,
        second: const Color(0xFFFFC24D),
      );
    case 'Chá da Tarde':
      return WritingFxStyle(
        WritingFxShape.teacup,
        accent,
        second: const Color(0xFFB8703F),
      );
    case 'Tricô':
      return WritingFxStyle(
        WritingFxShape.knitting,
        accent,
        second: const Color(0xFF9FD8CB),
      );
    case 'Algodão-doce':
      return WritingFxStyle(
        WritingFxShape.floss,
        accent,
        second: const Color(0xFF6FB8EA),
      );
    case 'Cachoeira':
      return WritingFxStyle(
        WritingFxShape.splash,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Bambuzal':
      return WritingFxStyle(
        WritingFxShape.shoot,
        accent,
        second: const Color(0xFF7BB05A),
      );
    case 'Recife':
      return WritingFxStyle(
        WritingFxShape.fish,
        accent,
        second: const Color(0xFF6FE0D2),
      );
    case 'Eclipse':
      return WritingFxStyle(
        WritingFxShape.corona,
        accent,
        second: const Color(0xFFFFE9B0),
      );
    case 'Meteoros':
      return WritingFxStyle(
        WritingFxShape.meteor,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Neblina':
      return WritingFxStyle(
        WritingFxShape.mist,
        accent,
        second: const Color(0xFF8FA7B0),
      );
    case 'Museu':
      return WritingFxStyle(
        WritingFxShape.frame,
        accent,
        second: const Color(0xFFD96A3B),
      );
    case 'Feira Livre':
      return WritingFxStyle(
        WritingFxShape.fruit,
        accent,
        second: const Color(0xFFF58A2E),
      );
    case 'Castelo':
      return WritingFxStyle(
        WritingFxShape.tower,
        accent,
        second: const Color(0xFFFF9FB4),
      );
    case 'Fliperama':
      return WritingFxStyle(
        WritingFxShape.token,
        accent,
        second: const Color(0xFFFFD23F),
      );
    case 'TV de Tubo':
      return WritingFxStyle(
        WritingFxShape.antenna,
        accent,
        second: const Color(0xFF55C8C4),
      );
    case 'Circuito':
      return WritingFxStyle(
        WritingFxShape.trace,
        accent,
        second: const Color(0xFFFFD27A),
      );
    case 'Mármore':
      return WritingFxStyle(
        WritingFxShape.vein,
        accent,
        second: const Color(0xFF9C9892),
      );
    case 'Cortiça':
      return WritingFxStyle(
        WritingFxShape.pin,
        accent,
        second: const Color(0xFFF2C94C),
      );
    case 'Jeans':
      return WritingFxStyle(
        WritingFxShape.denim,
        accent,
        second: const Color(0xFFFFFFFF),
      );
    case 'Lanternas':
      return WritingFxStyle(
        WritingFxShape.lantern,
        accent,
        second: const Color(0xFFFFF0B0),
      );
    case 'Páscoa':
      return WritingFxStyle(
        WritingFxShape.egg,
        accent,
        second: const Color(0xFFFFC94D),
      );
    case 'Ano Novo':
      return WritingFxStyle(
        WritingFxShape.spark,
        accent,
        second: const Color(0xFFFF7FAE),
      );
    case 'Pelúcia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF2A65A),
        glyph: 'D 9 9 5;l 7 7 11 11;l 11 7 7 11',
      );
    case 'Soninho':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFB9A8FF),
        glyph: 'l 2 6 7 6;l 7 6 2 11;l 2 11 7 11;L 11 3 15 3;L 15 3 11 7;L 11 7 15 7',
      );
    case 'Sushi':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF2F6B4F),
        glyph: 'R 2 6 12 7;r 2 5 12 3;R 6 5 3 8',
      );
    case 'Pizzaria':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF6B93B),
        glyph: 'P 2 5 16 5 9 15;c 7 8 1.6;c 11 8 1.6;c 9 11.5 1.4',
      );
    case 'Melancia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF2E8B57),
        glyph: 'P 1 6 17 6 9 14;p 3 6 15 6 9 12;C 9 8 .8;C 7 7.5 .7',
      );
    case 'Chocolate':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFD9774A),
        glyph: 'r 2 4 14 10;L 9 4 9 14;L 2 9 16 9',
      );
    case 'Hamburgueria':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFE4572E),
        glyph: 'r 2 4 14 4;L 2 10 16 10;r 2 12 14 2',
      );
    case 'Churrasco':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFE2432E),
        glyph: 'L 1 9 17 9;r 3 6 4 6;c 10 9 2.6;r 13 6 3 6',
      );
    case 'Caverna':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFB98CFF),
        glyph: 'P 5 14 9 2 13 14;p 1 14 4 7 7 14;p 11 14 14 6 17 14',
      );
    case 'Horta':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF2812C),
        glyph: 'P 6 5 13 8 3 17;l 11 5 12 1;l 12 6 16 4',
      );
    case 'Colmeia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF2A900),
        glyph: 'P 9 2 14 5 14 11 9 14 4 11 4 5;c 9 8 2.4',
      );
    case 'Tulipas':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF5D9C4B),
        glyph: 'p 5 3 9 6 13 3 13 9 9 11 5 9;L 9 11 9 16',
      );
    case 'Submarino':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF5FC7D8),
        glyph: 'o 9 10 14 7;l 9 6 9 3;l 9 3 12 3;C 7 10 1.4;C 12 10 1.4',
      );
    case 'Navio Pirata':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFD9534A),
        glyph: 'l 2 13 14 3;L 3 8 8 14',
      );
    case 'Atlântida':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF2D479),
        glyph: 'l 9 3 9 15;l 4 3 4 7;l 14 3 14 7;l 4 7 14 7',
      );
    case 'Iceberg':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF7CC4E8),
        glyph: 'P 3 8 9 1 14 8;p 1 9 17 9 9 17',
      );
    case 'Surfe':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFF8A5B),
        glyph: 'k 1 13 5 3 13 3 14 9 9 10;L 1 15 17 15',
      );
    case 'Furacão':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF8FA8A6),
        glyph: 'l 2 3 16 3;l 4 7 14 7;L 6 11 12 11;L 8 15 10 15',
      );
    case 'Amanhecer':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF7A85C),
        glyph: 'a 9 12 6;L 1 13 17 13;l 9 2 9 4',
      );
    case 'Pipas':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF25F4C),
        glyph: 'P 9 1 14 6 9 13 4 6;l 9 13 7 17',
      );
    case 'Marte':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF7FD0E0),
        glyph: 'c 9 9 6;C 6 7 1.4;C 12 11 1.8',
      );
    case 'Saturno':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFB79BFF),
        glyph: 'c 9 8 4.5;K 1 11 9 14 17 5',
      );
    case 'Buraco Negro':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFF6B4A),
        glyph: 'o 9 9 15 5;C 9 8.5 3.6',
      );
    case 'Constelações':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF8FB3F2),
        glyph: 'l 2 12 7 4;l 7 4 13 9;l 13 9 16 3;C 2 12 1.6;C 7 4 1.6;C 13 9 1.6;C 16 3 1.6',
      );
    case 'Microscópio':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFD96BA0),
        glyph: 'o 8 8 13 10;C 6 7 2.2;C 11 10 1.2',
      );
    case 'Egito':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF1F7F8C),
        glyph: 'P 1 14 9 2 17 14;p 9 2 17 14 11 14',
      );
    case 'Veneza':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF2B7F86),
        glyph: 'K 1 9 5 14 13 14 17 8;l 12 2 8 16',
      );
    case 'Grécia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFE0559A),
        glyph: 'r 4 9 10 6;C 9 8 4',
      );
    case 'Rio de Janeiro':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF58A3C),
        glyph: 'k 1 14 5 3 9 13 12 7 17 14;L 2 5 16 2',
      );
    case 'Sertão':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF3F7D4E),
        glyph: 'l 9 2 9 15;l 4 5 4 9;l 4 9 9 9;l 14 4 14 8;l 14 8 9 8',
      );
    case 'Marrocos':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF1C7C7D),
        glyph: 'P 9 1 11 6 16 8 11 10 9 15 7 10 2 8 7 6',
      );
    case 'Tóquio':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF58D9E8),
        glyph: 'r 3 2 5 13;L 11 3 11 14;l 14 5 14 12',
      );
    case 'Metrô':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFE5484D),
        glyph: 'r 3 3 12 9;C 6 9.5 1.2;C 12 9.5 1.2;L 5 6 13 6',
      );
    case 'Aeroporto':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF28C38),
        glyph: 'P 1 10 17 4 11 14 8 10',
      );
    case 'Lavanderia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFF8FB1),
        glyph: 'r 2 2 14 13;C 9 9 4.4;c 9 9 2.4',
      );
    case 'Fadas':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFFB3E0),
        glyph: 'c 9 9 1.6;o 5 6 6 3;o 13 6 6 3;C 4 13 1;C 13 14 1',
      );
    case 'Magia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFFD86B),
        glyph: 'l 2 14 11 6;S 13 4 4',
      );
    case 'Sereia':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFF9EC4),
        glyph: 'a 5 8 4;a 13 8 4;A 9 13 4',
      );
    case 'Ilhas Flutuantes':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF5FA85A),
        glyph: 'p 1 7 17 7 9 16;R 2 5 14 3',
      );
    case 'Labirinto':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF7DB36A),
        glyph: 'k 2 15 2 3 15 3 15 13 6 13 6 7 11 7',
      );
    case 'Xadrez':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFA98B5F),
        glyph: 'r 1 3 5 5;R 6 3 5 5;r 11 3 5 5;R 1 8 5 5;r 6 8 5 5;R 11 8 5 5',
      );
    case 'Baralho':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF0625D),
        glyph: 'p 9 2 14 8 9 14 4 8',
      );
    case 'Basquete':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF2D6CB5),
        glyph: 'c 9 9 6;K 3 6 9 9 15 6;K 9 3 9 15',
      );
    case 'Skate':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFF7A45),
        glyph: 'k 1 7 4 9 14 9 17 7;C 5 12 1.8;C 13 12 1.8',
      );
    case 'Corrida':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFFFFFF),
        glyph: 'r 2 3 4 4;R 6 3 4 4;r 10 3 4 4;R 2 7 4 4;r 6 7 4 4;R 10 7 4 4',
      );
    case 'Aquarela':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF3FA7B5),
        glyph: 'c 6 8 4.6;C 12 10 4',
      );
    case 'Piano':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFB7A9D9),
        glyph: 'R 2 2 4 13;R 7 2 4 13;R 12 2 4 13;r 5 2 2.6 8;r 10 2 2.6 8',
      );
    case 'Rock':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFF7C948),
        glyph: 'p 10 1 4 9 8 9 6 16 14 7 10 7',
      );
    case 'Vitral':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF5FB4E5),
        glyph: 'P 9 1 16 8 9 15 2 8;p 9 4 12 8 9 12 6 8',
      );
    case 'Olaria':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFD98A5C),
        glyph: 'P 5 2 13 2 12 5 15 10 12 16 6 16 3 10 6 5;l 4 10 14 10',
      );
    case 'Circo':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF1F78A8),
        glyph: 'p 1 9 9 1 17 9;R 3 9 12 6',
      );
    case 'Synthwave':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF4FE3F2),
        glyph: 'a 9 10 6;L 1 11 17 11;L 4 14 14 14',
      );
    case 'Polaroid':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF4FA3A5),
        glyph: 'r 3 2 12 13;R 5 4 8 7',
      );
    case 'Máquina de Escrever':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF4A6B62),
        glyph: 'c 5 6 3;c 12 6 3;C 8.5 11 3',
      );
    case 'Planta Técnica':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFFFD98A),
        glyph: 'l 2 4 2 14;l 2 14 16 14;L 2 14 14 4;l 2 2 14 2',
      );
    case 'Madeira':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFA9683A),
        glyph: 'k 1 5 7 3 12 7 17 5;K 1 9 7 7 12 11 17 9;k 1 13 7 11 12 15 17 13',
      );
    case 'Azulejo':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFFE0A83A),
        glyph: 'c 9 4 2.6;c 9 13 2.6;c 4.5 8.5 2.6;c 13.5 8.5 2.6;C 9 8.5 2',
      );
    case 'Breu':
      return WritingFxStyle(
        WritingFxShape.glyph,
        accent,
        second: const Color(0xFF5C5F78),
        glyph: 'C 9 9 5;c 7 8 1;c 11 8 1',
      );
    case 'Pôr do Sol':
      return WritingFxStyle(
        WritingFxShape.sunset,
        accent,
        second: const Color(0xFFFFB4A2),
        glow: 7,
      );
    default:
      return WritingFxStyle(
        WritingFxShape.wave,
        accent,
        second: second,
        glow: 6,
      );
  }
}

/// Desenha, a cada letra escrita, uma marca no estilo da skin em uso.
/// Fica atrás do texto e não pega toques.
class WritingFxOverlay extends StatefulWidget {
  const WritingFxOverlay({
    super.key,
    required this.controller,
    required this.caret,
    required this.fontSize,
    required this.skin,
  });

  final TypingFxController controller;

  /// Retângulo do cursor em coordenadas da tela. null = sem cursor agora.
  final Rect? Function() caret;

  final double fontSize;

  /// Skin da nota: define o desenho da marca.
  final NotoSkin skin;

  @override
  State<WritingFxOverlay> createState() => _WritingFxOverlayState();
}

/// Uma marca viva da escrita: onde nasceu e o controlador do seu traço.
class _FxMark {
  _FxMark({required this.caret, required this.ctrl});

  final Rect caret;
  final AnimationController ctrl;
}

class _WritingFxOverlayState extends State<WritingFxOverlay>
    with TickerProviderStateMixin {
  /// Marcas na tela ao mesmo tempo. Cada letra cria a sua e as antigas
  /// terminam o traço onde nasceram. Antes havia uma só: a letra nova
  /// reiniciava a animação e a marca pulava para o cursor (teleporte).
  final List<_FxMark> _marks = [];
  static const _maxMarks = 7;
  static const _markMs = 620;
  Rect? _lastCaret;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onPulse);
  }

  @override
  void didUpdateWidget(WritingFxOverlay old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onPulse);
      widget.controller.addListener(_onPulse);
    }
  }

  void _onPulse() {
    if (!mounted) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    final next = widget.caret();
    if (next != null) _lastCaret = next;
    final caret = _lastCaret;
    if (caret == null) return;
    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _markMs),
    );
    final mark = _FxMark(caret: caret, ctrl: ctrl);
    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) _retire(mark);
    });
    setState(() {
      _marks.add(mark);
      while (_marks.length > _maxMarks) {
        final old = _marks.removeAt(0);
        old.ctrl.dispose();
      }
    });
    ctrl.forward();
  }

  void _retire(_FxMark mark) {
    if (!mounted) return;
    if (!_marks.remove(mark)) return;
    mark.ctrl.dispose();
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onPulse);
    for (final mark in _marks) {
      mark.ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = writingFxStyleFor(
      widget.skin,
      Theme.of(context).colorScheme,
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([for (final m in _marks) m.ctrl]),
        builder: (context, _) {
          final box = context.findRenderObject() as RenderBox?;
          final marks = <_FxMarkPaint>[];
          for (final mark in _marks) {
            final topLeft = box != null && box.hasSize
                ? box.globalToLocal(mark.caret.topLeft)
                : mark.caret.topLeft;
            marks.add(
              _FxMarkPaint(
                Rect.fromLTWH(
                  topLeft.dx,
                  topLeft.dy,
                  mark.caret.width,
                  mark.caret.height,
                ),
                mark.ctrl.value,
              ),
            );
          }
          return CustomPaint(
            size: Size.infinite,
            painter: _WritingFxPainter(
              style: style,
              marks: marks,
              fontSize: widget.fontSize,
            ),
          );
        },
      ),
    );
  }
}

/// Marca pronta para pintar: posição na tela e quanto do traço apareceu.
class _FxMarkPaint {
  const _FxMarkPaint(this.caret, this.t);

  final Rect caret;
  final double t;
}

class _WritingFxPainter extends CustomPainter {
  _WritingFxPainter({
    required this.style,
    required this.marks,
    required this.fontSize,
  });

  final WritingFxStyle style;
  final List<_FxMarkPaint> marks;
  final double fontSize;

  /// Instante da marca que está sendo pintada agora (0 a 1). Os desenhos
  /// de cada skin leem este valor.
  double t = 0;

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in marks) {
      if (mark.t > 0 && mark.t < 1) _mark(canvas, size, mark);
    }
  }

  void _mark(Canvas canvas, Size size, _FxMarkPaint mark) {
    t = mark.t;
    final caret = mark.caret;
    final s = (fontSize / 16).clamp(.8, 2.2);
    final grow = Curves.easeOutCubic.transform((t / .45).clamp(0.0, 1.0));
    final fade = t < .55 ? 1.0 : (1 - (t - .55) / .45).clamp(0.0, 1.0);
    final steps = style.steps > 0
        ? ((grow * style.steps).ceil() / style.steps).clamp(0.0, 1.0)
        : grow;
    final alpha = fade * (style.shape == WritingFxShape.terminal
        ? .7 + .3 * math.sin(t * math.pi * 6).abs()
        : 1);
    canvas.save();
    canvas.translate(caret.left, caret.bottom);
    switch (style.shape) {
      case WritingFxShape.wave:
        _wave(canvas, s, grow, alpha);
      case WritingFxShape.pixel:
        _pixel(canvas, s, steps, alpha);
      case WritingFxShape.lcd:
        _lcd(canvas, s, steps, alpha);
      case WritingFxShape.terminal:
        _terminal(canvas, size, s, alpha, t, caret.left);
      case WritingFxShape.neon:
        _neon(canvas, s, grow, alpha);
      case WritingFxShape.stamp:
        _stamp(canvas, s, grow, alpha);
      case WritingFxShape.ink:
        _ink(canvas, s, grow, alpha);
      case WritingFxShape.cactus:
        _cactus(canvas, s, grow, alpha);
      case WritingFxShape.blossom:
        _blossom(canvas, s, grow, alpha);
      case WritingFxShape.autumnLeaf:
        _autumnLeaf(canvas, s, grow, alpha);
      case WritingFxShape.pencil:
        _pencil(canvas, s, grow, alpha);
      case WritingFxShape.blob:
        _blob(canvas, s, grow, alpha);
      case WritingFxShape.zigzag:
        _zigzag(canvas, s, grow, alpha);
      case WritingFxShape.bracket:
        _bracket(canvas, s, grow, alpha);
      case WritingFxShape.rain:
        _rain(canvas, s, grow, alpha);
      case WritingFxShape.sign:
        _sign(canvas, s, grow, alpha);
      case WritingFxShape.bubble:
        _bubble(canvas, s, grow, alpha);
      case WritingFxShape.ripple:
        _ripple(canvas, s, grow, alpha);
      case WritingFxShape.sunset:
        _sunset(canvas, s, grow, alpha);
      case WritingFxShape.fern:
        _fern(canvas, s, grow, alpha);
      case WritingFxShape.orbit:
        _orbit(canvas, s, grow, alpha);
      case WritingFxShape.star:
        _star(canvas, s, grow, alpha);
      case WritingFxShape.crescent:
        _crescent(canvas, s, grow, alpha);
      case WritingFxShape.gum:
        _gum(canvas, s, grow, alpha);
      case WritingFxShape.sprig:
        _sprig(canvas, s, grow, alpha);
      case WritingFxShape.coffee:
        _coffee(canvas, s, grow, alpha);
      case WritingFxShape.leaf:
        _leaf(canvas, s, grow, alpha);
      case WritingFxShape.skyline:
        _skyline(canvas, s, steps, alpha);
      case WritingFxShape.crystal:
        _crystal(canvas, s, grow, alpha);
      case WritingFxShape.citrus:
        _citrus(canvas, s, grow, alpha);
      case WritingFxShape.volcano:
        _volcano(canvas, s, grow, alpha);
      case WritingFxShape.snow:
        _snow(canvas, s, grow, alpha);
      case WritingFxShape.beach:
        _beach(canvas, s, grow, alpha);
      case WritingFxShape.reed:
        _reed(canvas, s, grow, alpha);
      case WritingFxShape.balloon:
        _balloon(canvas, s, grow, alpha);
      case WritingFxShape.pine:
        _pine(canvas, s, grow, alpha);
      case WritingFxShape.pennant:
        _pennant(canvas, s, grow, alpha);
      case WritingFxShape.butterfly:
        _butterfly(canvas, s, grow, alpha);
      case WritingFxShape.mushroom:
        _mushroom(canvas, s, grow, alpha);
      case WritingFxShape.paw:
        _paw(canvas, s, grow, alpha);
      case WritingFxShape.record:
        _record(canvas, s, grow, alpha);
      case WritingFxShape.route:
        _route(canvas, s, grow, alpha);
      case WritingFxShape.paperPlane:
        _paperPlane(canvas, s, grow, alpha);
      case WritingFxShape.claw:
        _claw(canvas, s, grow, alpha);
      case WritingFxShape.gear:
        _gear(canvas, s, grow, alpha);
      case WritingFxShape.book:
        _book(canvas, s, grow, alpha);
      case WritingFxShape.rails:
        _rails(canvas, s, grow, alpha);
      case WritingFxShape.stones:
        _stones(canvas, s, grow, alpha);
      case WritingFxShape.catFace:
        _catFace(canvas, s, grow, alpha);
      case WritingFxShape.cone:
        _cone(canvas, s, grow, alpha);
      case WritingFxShape.flask:
        _flask(canvas, s, grow, alpha);
      case WritingFxShape.bow:
        _bow(canvas, s, grow, alpha);
      case WritingFxShape.popcorn:
        _popcorn(canvas, s, grow, alpha);
      case WritingFxShape.sheep:
        _sheep(canvas, s, grow, alpha);
      case WritingFxShape.jelly:
        _jelly(canvas, s, grow, alpha);
      case WritingFxShape.flame:
        _flame(canvas, s, grow, alpha);
      case WritingFxShape.ball:
        _ball(canvas, s, grow, alpha);
      case WritingFxShape.bread:
        _bread(canvas, s, grow, alpha);
      case WritingFxShape.block:
        _block(canvas, s, grow, alpha);
      case WritingFxShape.berry:
        _berry(canvas, s, grow, alpha);
      case WritingFxShape.vine:
        _vine(canvas, s, grow, alpha);
      case WritingFxShape.daisy:
        _daisy(canvas, s, grow, alpha);
      case WritingFxShape.bolt:
        _bolt(canvas, s, grow, alpha);
      case WritingFxShape.puffCloud:
        _puffCloud(canvas, s, grow, alpha);
      case WritingFxShape.beam:
        _beam(canvas, s, grow, alpha);
      case WritingFxShape.lasso:
        _lasso(canvas, s, grow, alpha);
      case WritingFxShape.cursor:
        _cursor(canvas, s, grow, alpha);
      case WritingFxShape.bars:
        _bars(canvas, s, grow, alpha);
      case WritingFxShape.stitch:
        _stitch(canvas, s, grow, alpha);
      case WritingFxShape.chalk:
        _chalk(canvas, s, grow, alpha);
      case WritingFxShape.streamer:
        _streamer(canvas, s, grow, alpha);
      case WritingFxShape.candle:
        _candle(canvas, s, grow, alpha);
      case WritingFxShape.teacup:
        _teacup(canvas, s, grow, alpha);
      case WritingFxShape.knitting:
        _knitting(canvas, s, grow, alpha);
      case WritingFxShape.floss:
        _floss(canvas, s, grow, alpha);
      case WritingFxShape.splash:
        _splash(canvas, s, grow, alpha);
      case WritingFxShape.shoot:
        _shoot(canvas, s, grow, alpha);
      case WritingFxShape.fish:
        _fish(canvas, s, grow, alpha);
      case WritingFxShape.corona:
        _corona(canvas, s, grow, alpha);
      case WritingFxShape.meteor:
        _meteor(canvas, s, grow, alpha);
      case WritingFxShape.mist:
        _mist(canvas, s, grow, alpha);
      case WritingFxShape.frame:
        _frame(canvas, s, grow, alpha);
      case WritingFxShape.fruit:
        _fruit(canvas, s, grow, alpha);
      case WritingFxShape.tower:
        _tower(canvas, s, grow, alpha);
      case WritingFxShape.token:
        _token(canvas, s, grow, alpha);
      case WritingFxShape.antenna:
        _antenna(canvas, s, grow, alpha);
      case WritingFxShape.trace:
        _trace(canvas, s, grow, alpha);
      case WritingFxShape.vein:
        _vein(canvas, s, grow, alpha);
      case WritingFxShape.pin:
        _pin(canvas, s, grow, alpha);
      case WritingFxShape.denim:
        _denim(canvas, s, grow, alpha);
      case WritingFxShape.lantern:
        _lantern(canvas, s, grow, alpha);
      case WritingFxShape.egg:
        _egg(canvas, s, grow, alpha);
      case WritingFxShape.glyph:
        _glyph(canvas, s, grow, alpha);
      case WritingFxShape.spark:
        _spark(canvas, s, grow, alpha);
    }
    canvas.restore();
  }

  Paint _paint(Color color, double width, double alpha, {double glow = 0}) {
    final paint = Paint()
      ..color = color.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (glow > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, glow);
    }
    return paint;
  }

  void _wave(Canvas canvas, double s, double grow, double alpha) {
    final len = (30 + 20 * grow) * s;
    final base = 6 * s;
    final amp = 2.6 * s * (1 - .5 * t);
    final path = Path()..moveTo(0, base);
    final half = len / 4;
    for (var i = 0; i < 4; i++) {
      final dir = i.isEven ? -1.0 : 1.0;
      path.quadraticBezierTo(
        half * i + half / 2,
        base + dir * amp,
        half * (i + 1),
        base,
      );
    }
    if (style.glow > 0) {
      canvas.drawPath(
        path,
        _paint(style.main, 4.5 * s, alpha * .35, glow: style.glow * s),
      );
    }
    canvas.drawPath(path, _paint(style.main, 2.2 * s * style.weight, alpha));
  }

  void _pixel(Canvas canvas, double s, double steps, double alpha) {
    final cell = 4.4 * s;
    const count = 5;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > steps) break;
      final paint = Paint()
        ..color = (i.isEven ? style.main : (style.second ?? style.main))
            .withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(i * cell * 1.5, 4 * s + (i.isEven ? 0 : cell), cell, cell),
        paint,
      );
    }
  }

  void _lcd(Canvas canvas, double s, double steps, double alpha) {
    final cell = 4.6 * s;
    const count = 5;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > steps) break;
      final paint = Paint()
        ..color = (i.isEven ? style.main : (style.second ?? style.main))
            .withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTWH(
          i * cell * 1.45,
          4 * s + (i % 3) * s * .9,
          cell,
          cell * .85,
        ),
        paint,
      );
    }
  }

  void _terminal(
    Canvas canvas,
    Size size,
    double s,
    double alpha,
    double t,
    double caretLeft,
  ) {
    final paint = Paint()
      ..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 3 * s, 8 * s, 3.2 * s), paint);
    final scan = Paint()
      ..color = (style.second ?? style.main).withValues(alpha: alpha * .35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(-caretLeft, 4 * s),
      Offset(size.width - caretLeft, 4 * s),
      scan,
    );
    final cursor = Paint()
      ..color = style.main.withValues(alpha: alpha * .5)
      ..strokeWidth = 1.4 * s;
    canvas.drawLine(
      Offset(10 * s, 2 * s - 6 * s * (1 - t)),
      Offset(10 * s, 9 * s),
      cursor,
    );
  }

  void _neon(Canvas canvas, double s, double grow, double alpha) {
    final len = (32 + 24 * grow) * s;
    final path = Path()
      ..moveTo(0, 6 * s)
      ..quadraticBezierTo(len / 2, 6 * s - 5 * s * (1 - t), len, 6 * s);
    final flicker = .75 + .25 * math.sin(t * math.pi * 8).abs();
    canvas.drawPath(
      path,
      _paint(
        style.main,
        7 * s * style.weight,
        alpha * .55 * flicker,
        glow: style.glow,
      ),
    );
    canvas.drawPath(
      path,
      _paint(style.main, 2.2 * s * style.weight, alpha * flicker),
    );
    if (style.second != null) {
      final dot = Paint()
        ..color = style.second!.withValues(alpha: alpha * .9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(len, 6 * s), 2.6 * s, dot);
    }
  }

  void _stamp(Canvas canvas, double s, double grow, double alpha) {
    final w = 34 * s * (.4 + .6 * grow);
    final rect = Rect.fromLTWH(-3 * s, 3 * s, w, 5 * s);
    final shadow = style.shadow ?? style.second;
    if (shadow != null) {
      canvas.drawRect(
        rect.shift(Offset(3 * s, 3 * s)),
        Paint()..color = shadow.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
    canvas.drawRect(
      rect,
      Paint()..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0)),
    );
    if (style.second != null && style.second != shadow) {
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.bottom - 1.8 * s, w, 1.4 * s),
        Paint()..color = style.second!.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }
  }

  void _ink(Canvas canvas, double s, double grow, double alpha) {
    final len = (26 + 26 * grow) * s;
    final center = 6 * s;
    final path = Path()
      ..moveTo(0, center)
      ..cubicTo(
        len * .3,
        center - 3 * s,
        len * .7,
        center + 2.4 * s,
        len,
        center - 1.2 * s,
      );
    final paint = _paint(style.main, 2.8 * s * style.weight, alpha * .85);
    paint.strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
    final head = Paint()
      ..color = style.main.withValues(alpha: alpha.clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(len, center - 1.2 * s), 1.7 * s, head);
  }

  void _blob(Canvas canvas, double s, double grow, double alpha) {
    final wobble = math.sin(t * math.pi * 3);
    final rx = (12 + 10 * grow) * s;
    final ry = (5.2 + 1.2 * wobble) * s;
    final center = Offset(rx * .75, 6.5 * s);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
      Paint()
        ..color = style.main.withValues(alpha: alpha * .55)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 1.5, height: ry * .8),
      Paint()
        ..color = (style.second ?? style.main).withValues(alpha: alpha * .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 * s,
    );
  }

  void _zigzag(Canvas canvas, double s, double grow, double alpha) {
    const count = 5;
    final step = 7 * s;
    final len = count * step * (.4 + .6 * grow);
    final path = Path()..moveTo(0, 6 * s);
    for (var i = 1; i <= count; i++) {
      path.lineTo(
        math.min(i * step, len),
        6 * s + (i.isEven ? 3.2 : -1.2) * s,
      );
    }
    canvas.drawPath(path, _paint(style.main, 2.2 * s * style.weight, alpha));
  }

  void _bracket(Canvas canvas, double s, double grow, double alpha) {
    final len = (10 + 10 * grow) * s;
    final path = Path()
      ..moveTo(0, -3 * s)
      ..lineTo(0, 8 * s)
      ..lineTo(len, 8 * s);
    if (style.glow > 0) {
      canvas.drawPath(
        path,
        _paint(style.main, 3 * s, alpha * .4, glow: style.glow * s),
      );
    }
    canvas.drawPath(path, _paint(style.main, 2 * s * style.weight, alpha));
    if (style.second != null) {
      canvas.drawLine(
        Offset(len + 2 * s, -3 * s),
        Offset(len + 2 * s, 8 * s),
        _paint(style.second!, 1.4 * s, alpha * .6),
      );
    }
  }

  void _rain(Canvas canvas, double s, double grow, double alpha) {
    const count = 4;
    for (var i = 0; i < count; i++) {
      if ((i + 1) / count > grow) break;
      final x = (5 + i * 6) * s;
      final drop = 4 * s * (1 - (t - i * .06).clamp(0.0, 1.0));
      canvas.drawLine(
        Offset(x, 2 * s + drop),
        Offset(x, 9 * s + drop),
        _paint(
          i.isEven ? style.main : (style.second ?? style.main),
          1.8 * s * style.weight,
          alpha,
        ),
      );
    }
  }

  // Letreiro de neon: moldura que acende com um piscar e um ponto no meio.
  void _sign(Canvas canvas, double s, double grow, double alpha) {
    final w = (14 + 14 * grow) * s;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 2 * s, w, 10 * s),
      Radius.circular(3 * s),
    );
    final flick = .7 + .3 * math.sin(t * math.pi * 9).abs();
    if (style.glow > 0) {
      canvas.drawRRect(
        rect,
        _paint(style.main, 5 * s, alpha * .35 * flick, glow: style.glow * s),
      );
    }
    canvas.drawRRect(rect, _paint(style.main, 1.8 * s, alpha * flick));
    if (style.second != null) {
      final dot = Paint()
        ..color = style.second!.withValues(alpha: alpha * flick)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(w * .5, 7 * s), 2 * s, dot);
      canvas.drawLine(
        Offset(w * .5, -1 * s),
        Offset(w * .5, 1.6 * s),
        _paint(style.second!, 1.2 * s, alpha * flick),
      );
    }
  }

  /// Bolha de sabão: anel que enche e estoura no fim.
  void _bubble(Canvas canvas, double s, double grow, double alpha) {
    final r = (3 + 7 * grow) * s;
    final center = Offset(r + 2 * s, 6 * s);
    final pop = t > .82 ? (1 - (t - .82) / .18).clamp(0.0, 1.0) : 1.0;
    final ring = _paint(style.main, 1.6 * s * style.weight, alpha * pop);
    canvas.drawCircle(center, r * (t > .82 ? 1 + (1 - pop) * .4 : 1), ring);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-r * .4, -r * .42),
        width: r * .5 * pop,
        height: r * .3 * pop,
      ),
      Paint()
        ..color = (style.second ?? Colors.white)
            .withValues(alpha: alpha * .8 * pop)
        ..style = PaintingStyle.fill,
    );
  }

  /// Ondas na água: anéis achatados que abrem e uma crista na frente.
  void _ripple(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final k = (grow - i * .2).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final w = (8 + 24 * k) * s;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * .5, 7 * s),
          width: w,
          height: (2.5 + 5 * k) * s,
        ),
        _paint(style.main, 1.4 * s, alpha * (1 - k) * .9),
      );
    }
    final crest = Path()
      ..moveTo(0, 7 * s)
      ..quadraticBezierTo(10 * s, 1.5 * s, 20 * s, 7 * s)
      ..quadraticBezierTo(28 * s, 11 * s, 36 * s, 7 * s);
    canvas.drawPath(
      crest,
      _paint(style.second ?? style.main, 2 * s * style.weight, alpha),
    );
  }

  /// Sol nascendo: metade do sol atrás da linha do horizonte.
  void _sunset(Canvas canvas, double s, double grow, double alpha) {
    final r = (4 + 5 * grow) * s;
    final center = Offset(10 * s, 9 * s);
    final sun = Paint()
      ..color = style.main.withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, 40 * s, 9 * s));
    canvas.drawCircle(center, r, sun);
    canvas.restore();
    canvas.drawLine(
      Offset(0, 9 * s),
      Offset((16 + 18 * grow) * s, 9 * s),
      _paint(style.second ?? style.main, 1.8 * s, alpha),
    );
    if (grow > .5) {
      for (var i = 0; i < 3; i++) {
        final a = math.pi + i * math.pi / 4;
        canvas.drawLine(
          center + Offset(math.cos(a), math.sin(a)) * r * 1.3,
          center + Offset(math.cos(a), math.sin(a)) * r * 1.8,
          _paint(style.main, 1.2 * s, alpha * .7),
        );
      }
    }
  }

  /// Samambaia: haste curvada com folhinhas dos dois lados.
  void _fern(Canvas canvas, double s, double grow, double alpha) {
    final len = (16 + 16 * grow) * s;
    final stem = Path()
      ..moveTo(0, 10 * s)
      ..quadraticBezierTo(len * .4, 8 * s, len, 2 * s);
    canvas.drawPath(stem, _paint(style.main, 1.4 * s, alpha));
    final leaf = _paint(style.main, 1.2 * s, alpha * .9);
    for (var i = 1; i <= 4; i++) {
      final k = i / 4;
      final x = len * k;
      final y = 10 * s - 8 * s * k * k;
      canvas.drawLine(Offset(x, y), Offset(x - 2.2 * s, y - 4.4 * s), leaf);
      canvas.drawLine(Offset(x, y), Offset(x + 3 * s, y - 3.4 * s), leaf);
      canvas.drawLine(Offset(x - 1 * s, y - 2 * s), Offset(x - 3.4 * s, y - 5 * s), leaf);
      canvas.drawLine(Offset(x + 1 * s, y - 1.6 * s), Offset(x + 3.4 * s, y - 4.4 * s), leaf);
    }
  }

  /// Planeta com anel: o anel gira e uma lua pequena o acompanha.
  void _orbit(Canvas canvas, double s, double grow, double alpha) {
    final center = Offset(12 * s, 6 * s);
    final rx = (7 + 5 * grow) * s;
    final ry = rx * .38;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
      _paint(style.second ?? style.main, 1.2 * s, alpha * .8),
    );
    canvas.drawCircle(
      center,
      (3 + 1.5 * grow) * s,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    final a = grow * math.pi * 2;
    canvas.drawCircle(
      center + Offset(math.cos(a) * rx, math.sin(a) * ry),
      1.5 * s,
      Paint()
        ..color = (style.second ?? style.main).withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
  }

  /// Estrela de quatro pontas que abre com brilho.
  void _star(Canvas canvas, double s, double grow, double alpha) {
    final r = (3 + 5 * grow) * s;
    final c = Offset(9 * s, 6 * s);
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * .18, c.dy - r * .18, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + r * .18, c.dy + r * .18, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * .18, c.dy + r * .18, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - r * .18, c.dy - r * .18, c.dx, c.dy - r)
      ..close();
    if (style.glow > 0) {
      canvas.drawPath(
        path,
        _paint(style.main, 4 * s, alpha * .4, glow: style.glow * s),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      c,
      1.2 * s,
      Paint()
        ..color = (style.second ?? Colors.white).withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
  }

  /// Lua crescente se desenhando, feito de dois círculos.
  void _crescent(Canvas canvas, double s, double grow, double alpha) {
    final r = (4 + 4 * grow) * s;
    final outer = Path()
      ..addOval(Rect.fromCircle(center: Offset(8 * s, 6 * s), radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(11 * s, 5 * s), radius: r * .92),
      );
    final moon = Path.combine(PathOperation.difference, outer, inner);
    if (style.glow > 0) {
      canvas.drawPath(
        moon,
        _paint(style.main, 3.4 * s, alpha * .45, glow: style.glow * s),
      );
    }
    canvas.drawPath(
      moon,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(11 * s, 2.4 * s),
      1.2 * s,
      Paint()
        ..color = (style.second ?? Colors.white).withValues(alpha: alpha * .9)
        ..style = PaintingStyle.fill,
    );
  }

  /// Bola de chiclete: massa macia com listra branca que estica.
  void _gum(Canvas canvas, double s, double grow, double alpha) {
    final rx = (6 + 9 * grow) * s;
    final wobble = 1 + .12 * math.sin(t * math.pi * 6);
    final rect = Rect.fromCenter(
      center: Offset(rx * .7, 6 * s),
      width: rx * 2,
      height: rx * 1.35 * wobble,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    final stripe = Path()
      ..moveTo(rect.left + rx * .4, rect.center.dy)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.top + rx * .2,
        rect.right - rx * .4,
        rect.center.dy,
      );
    canvas.drawPath(
      stripe,
      _paint(style.second ?? Colors.white, 1.6 * s, alpha * .9),
    );
  }

  /// Ramo de lavanda: haste com botões no topo, balançando.
  void _sprig(Canvas canvas, double s, double grow, double alpha) {
    final sway = math.sin(t * math.pi * 4) * 2 * s;
    final top = Offset((6 + 10 * grow) * s + sway, 1.5 * s);
    final base = Offset(2 * s, 10 * s);
    final stem = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(5 * s + sway * .4, 5 * s, top.dx, top.dy);
    canvas.drawPath(stem, _paint(style.second ?? style.main, 1.4 * s, alpha));
    for (var i = 0; i < 4; i++) {
      final k = i / 3;
      final o = Offset.lerp(Offset(5 * s, 5 * s), top, k)!;
      canvas.drawOval(
        Rect.fromCenter(center: o, width: 2.6 * s, height: 4 * s),
        Paint()
          ..color = style.main.withValues(alpha: alpha * (.7 + .3 * k))
          ..style = PaintingStyle.fill,
      );
    }
  }

  /// Xícara de café: corpo com alça, pires e vapor subindo.
  void _coffee(Canvas canvas, double s, double grow, double alpha) {
    final w = (4 + 2 * grow) * s;
    final top = 4 * s;
    final bottom = 11 * s;
    // Vapor: duas curvas acima da xícara.
    for (var i = 0; i < 2; i++) {
      final x = (1 + i * 4.5) * s;
      final path = Path()
        ..moveTo(x, top - 1.5 * s)
        ..cubicTo(
          x - 2.2 * s,
          top - 4.6 * s,
          x + 2.2 * s,
          top - 6.6 * s,
          x,
          top - 9.4 * s,
        );
      canvas.drawPath(path, _paint(style.second ?? style.main, 1.2 * s, alpha * .85));
    }
    // Corpo da xícara, mais estreito embaixo.
    final cup = Path()
      ..moveTo(-w, top)
      ..lineTo(w, top)
      ..lineTo(w * .7, bottom)
      ..lineTo(-w * .7, bottom)
      ..close();
    canvas.drawPath(
      cup,
      Paint()
        ..color = style.main.withValues(alpha: alpha * .28)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(cup, _paint(style.main, 1.5 * s, alpha));
    // Alça na direita.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w, top + 3.4 * s), radius: 2.2 * s),
      -math.pi / 2,
      math.pi * .9,
      false,
      _paint(style.main, 1.4 * s, alpha),
    );
    // Borda do café e pires.
    canvas.drawLine(
      Offset(-w * 1.25, bottom),
      Offset(w * 1.25, bottom),
      _paint(style.second ?? style.main, 1.5 * s, alpha * .9),
    );
  }

  /// Par de folhas de menta num cabinho curto.
  void _leaf(Canvas canvas, double s, double grow, double alpha) {
    final len = (6 + 8 * grow) * s;
    canvas.drawLine(
      Offset(2 * s, 10 * s),
      Offset(2 * s, 10 * s - len),
      _paint(style.second ?? style.main, 1.3 * s, alpha),
    );
    final top = Offset(2 * s, 10 * s - len);
    final leaf = Paint()
      ..color = style.main.withValues(alpha: alpha * .9)
      ..style = PaintingStyle.fill;
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(top.dx - 7 * s, top.dy - 2 * s, top.dx - 4 * s, top.dy + 4 * s)
        ..quadraticBezierTo(top.dx - 1 * s, top.dy + 3 * s, top.dx, top.dy)
        ..close(),
      leaf,
    );
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy + 4 * s)
        ..quadraticBezierTo(top.dx + 7 * s, top.dy + 2 * s, top.dx + 4 * s, top.dy + 8 * s)
        ..quadraticBezierTo(top.dx + 1 * s, top.dy + 7 * s, top.dx, top.dy + 4 * s)
        ..close(),
      Paint()..color = (style.second ?? style.main).withValues(alpha: alpha * .85)..style = PaintingStyle.fill,
    );
  }

  /// Céu da cidade: prédios surgindo e janelas acendendo em blocos.
  void _skyline(Canvas canvas, double s, double steps, double alpha) {
    const heights = [7.0, 12.0, 9.0, 5.0];
    const widths = [6.0, 7.0, 6.0, 5.0];
    var x = 0.0;
    for (var i = 0; i < heights.length; i++) {
      if ((i + 1) / heights.length > steps) break;
      final h = heights[i] * s;
      final w = widths[i] * s;
      final base = 11 * s;
      canvas.drawRect(
        Rect.fromLTWH(x, base - h, w, h),
        Paint()
          ..color = style.main.withValues(alpha: alpha * .9)
          ..style = PaintingStyle.fill,
      );
      for (var wy = 0; wy < 3; wy++) {
        for (var wx = 0; wx < 2; wx++) {
          canvas.drawRect(
            Rect.fromLTWH(x + 1.4 * s + wx * 3 * s, base - h + 1.5 * s + wy * 2.6 * s, 1.3 * s, 1.3 * s),
            Paint()
              ..color = (style.second ?? Colors.white).withValues(alpha: alpha * .85)
              ..style = PaintingStyle.fill,
          );
        }
      }
      x += w + 1.5 * s;
    }
    canvas.drawLine(
      Offset(0, 11 * s),
      Offset(x, 11 * s),
      _paint(style.main, 1.2 * s, alpha),
    );
  }

  /// Lasca de cristal: losango com facetas.
  void _crystal(Canvas canvas, double s, double grow, double alpha) {
    final r = (4 + 6 * grow) * s;
    final c = Offset(9 * s, 6 * s);
    final shard = Path()
      ..moveTo(c.dx, c.dy - r * 1.4)
      ..lineTo(c.dx + r * .8, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * .8, c.dy)
      ..close();
    canvas.drawPath(shard, _paint(style.main, 1.4 * s, alpha));
    canvas.drawLine(
      Offset(c.dx, c.dy - r * 1.4),
      Offset(c.dx, c.dy + r),
      _paint(style.second ?? style.main, 1 * s, alpha * .75),
    );
    canvas.drawLine(
      Offset(c.dx - r * .8, c.dy),
      Offset(c.dx + r * .8, c.dy),
      _paint(style.second ?? style.main, 1 * s, alpha * .75),
    );
  }

  /// Rodela de limão: casca com contorno escuro, gomos e um brilho.
  /// O contorno escuro segura a forma no papel claro da skin.
  void _citrus(Canvas canvas, double s, double grow, double alpha) {
    final r = (5 + 5 * grow) * s;
    final c = Offset(9 * s, 6 * s);
    const rind = Color(0xFF4F5A00);
    // Casca amarela cheia, com contorno grosso para não sumir no papel.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(c, r, _paint(rind, 1.6 * s, alpha));
    // Miolo claro e os gomos.
    canvas.drawCircle(
      c,
      r * .74,
      Paint()
        ..color = (style.second ?? Colors.white).withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    for (var i = 0; i < 6; i++) {
      final a = i / 6 * math.pi * 2;
      canvas.drawLine(
        c,
        c + Offset(math.cos(a), math.sin(a)) * r * .74,
        _paint(rind, .9 * s, alpha * .75),
      );
    }
    // Brilho no canto de cima.
    canvas.drawCircle(
      c.translate(-r * .32, -r * .34),
      r * .16,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * .9)
        ..style = PaintingStyle.fill,
    );
  }

  /// Vulcão: montanha com lava subindo e brilho na cratera.
  void _volcano(Canvas canvas, double s, double grow, double alpha) {
    final w = (14 + 10 * grow) * s;
    final top = 3 * s;
    final mountain = Path()
      ..moveTo(-2 * s, 11 * s)
      ..lineTo(w * .45, top)
      ..lineTo(w * .55, top)
      ..lineTo(w + 2 * s, 11 * s)
      ..close();
    canvas.drawPath(
      mountain,
      Paint()
        ..color = style.main.withValues(alpha: alpha * .35)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(mountain, _paint(style.main, 1.4 * s, alpha));
    final lava = Path()
      ..moveTo(w * .46, top)
      ..quadraticBezierTo(w * .4, 5 * s, w * .3, 9 * s);
    if (style.glow > 0) {
      canvas.drawPath(
        lava,
        _paint(style.second ?? style.main, 4 * s, alpha * .5, glow: style.glow * s),
      );
    }
    canvas.drawPath(
      lava,
      _paint(style.second ?? style.main, 1.8 * s, alpha),
    );
    canvas.drawLine(
      Offset(w * .42, top - 3 * s * grow),
      Offset(w * .5, top),
      _paint(style.second ?? style.main, 1.2 * s, alpha * .8),
    );
  }

  /// Floco de neve de seis pontas.
  void _snow(Canvas canvas, double s, double grow, double alpha) {
    final r = (3 + 6 * grow) * s;
    final c = Offset(9 * s, 6 * s);
    for (var i = 0; i < 6; i++) {
      final a = i / 6 * math.pi * 2;
      final tip = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawLine(c, tip, _paint(style.main, 1.2 * s, alpha));
      final mid = c + Offset(math.cos(a), math.sin(a)) * r * .55;
      for (final side in [-1.0, 1.0]) {
        final b = a + side * .8;
        canvas.drawLine(
          mid,
          mid + Offset(math.cos(b), math.sin(b)) * r * .35,
          _paint(style.second ?? style.main, .9 * s, alpha * .8),
        );
      }
    }
  }

  /// Guarda-sol de praia: cúpula listrada, haste e areia.
  void _beach(Canvas canvas, double s, double grow, double alpha) {
    final r = (4 + 6 * grow) * s;
    final c = Offset(1 * s, 6 * s);
    final domeRect = Rect.fromCircle(center: c, radius: r);
    // Cúpula em quatro fatias, alternando as duas cores do tema.
    for (var i = 0; i < 4; i++) {
      final wedge = Path()
        ..moveTo(c.dx, c.dy)
        ..arcTo(domeRect, math.pi + i * math.pi / 4, math.pi / 4, false)
        ..close();
      canvas.drawPath(
        wedge,
        Paint()
          ..color = (i.isEven ? style.main : (style.second ?? style.main))
              .withValues(alpha: alpha * .95)
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r, c.dy)
        ..arcTo(domeRect, math.pi, math.pi, false)
        ..close(),
      _paint(style.main, 1.3 * s, alpha),
    );
    // Haste até a areia.
    canvas.drawLine(
      c,
      Offset(c.dx, 12 * s),
      _paint(style.second ?? style.main, 1.4 * s, alpha),
    );
    // Areia: uma linha e dois grãos.
    canvas.drawLine(
      Offset(c.dx - 8 * s, 12 * s),
      Offset(c.dx + 8 * s, 12 * s),
      _paint(style.main, 1.1 * s, alpha * .75),
    );
    for (var i = 0; i < 2; i++) {
      canvas.drawCircle(
        Offset(c.dx - 4 * s + i * 7 * s, 12 * s),
        1.1 * s,
        Paint()
          ..color = (style.second ?? style.main).withValues(alpha: alpha * .8)
          ..style = PaintingStyle.fill,
      );
    }
  }

  /// Junco do brejo: duas hastes com espiga e brilho na ponta.
  void _reed(Canvas canvas, double s, double grow, double alpha) {
    final sway = math.sin(t * math.pi * 5) * 1.6 * s;
    for (var i = 0; i < 2; i++) {
      final x = (5 + i * 6) * s;
      final h = (6 + 6 * grow) * s + i * 1.5 * s;
      final top = Offset(x + sway * (i == 0 ? 1 : .7), 10 * s - h);
      canvas.drawLine(
        Offset(x, 10 * s),
        top,
        _paint(style.main, 1.3 * s, alpha),
      );
      canvas.drawOval(
        Rect.fromCenter(center: top.translate(0, -2 * s), width: 2.4 * s, height: 4.4 * s),
        Paint()
          ..color = style.main.withValues(alpha: alpha)
          ..style = PaintingStyle.fill,
      );
      if (style.glow > 0) {
        canvas.drawCircle(
          top.translate(0, -4 * s),
          1.4 * s,
          _paint(style.second ?? style.main, 2.4 * s, alpha * .8, glow: style.glow * s),
        );
      }
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(8 * s, 10.5 * s), width: 14 * s, height: 2.4 * s),
      _paint(style.second ?? style.main, 1 * s, alpha * .6),
    );
  }

  /// Balão subindo: o balão só sobe, o fio balança uma vez devagar e o
  /// cesto fica no fim do fio. Antes o fio balançava rápido e o cesto
  /// ficava fora do fio.
  void _balloon(Canvas canvas, double s, double grow, double alpha) {
    final lift = 5 * s * grow;
    final c = Offset(8 * s, 5 * s - lift);
    final r = (3.2 + 1.8 * grow) * s;
    final sway = math.sin(t * math.pi) * 1.8 * s;
    final balloon = Path()
      ..addOval(Rect.fromCenter(center: c, width: r * 1.7, height: r * 2.1));
    canvas.drawPath(balloon, _paint(style.main, 1.4 * s, alpha));
    final basket = c.translate(sway, r + 3.4 * s);
    canvas.drawLine(
      c.translate(0, r),
      basket,
      _paint(style.second ?? style.main, .9 * s, alpha * .8),
    );
    canvas.drawRect(
      Rect.fromCenter(center: basket.translate(0, s), width: 2.4 * s, height: 1.8 * s),
      Paint()
        ..color = (style.second ?? style.main).withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
  }

  Paint _solid(Color color, double alpha) =>
      Paint()..color = color.withValues(alpha: alpha.clamp(0.0, 1.0));

  /// Pinheirinho: três andares crescem e a luz do topo acende.
  void _pine(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final k = ((grow - i * .2) / .5).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final y = (11 - i * 3.6) * s, half = (6 - i * 1.4) * s * k;
      canvas.drawPath(
        Path()
          ..moveTo(7 * s - half, y)
          ..lineTo(7 * s + half, y)
          ..lineTo(7 * s, y - 5.4 * s * k)
          ..close(),
        _solid(style.main, alpha),
      );
    }
    if (grow < .7) return;
    canvas.drawCircle(
        Offset(7 * s, -1.6 * s), 1.7 * s, _solid(style.second!, alpha));
  }

  /// Varal curto com três bandeirinhas que caem uma por uma.
  void _pennant(Canvas canvas, double s, double grow, double alpha) {
    canvas.drawLine(
      Offset(0, 3 * s),
      Offset(21 * s * grow, 3 * s),
      _paint(style.main, 1.1 * s, alpha),
    );
    for (var i = 0; i < 3; i++) {
      final k = ((grow - .2 - i * .2) / .4).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final x = (1 + i * 7) * s;
      canvas.drawPath(
        Path()
          ..moveTo(x, 3 * s)
          ..lineTo(x + 5.4 * s, 3 * s)
          ..lineTo(x + 5.4 * s, (3 + 8 * k) * s)
          ..lineTo(x + 2.7 * s, (3 + 5.4 * k) * s)
          ..lineTo(x, (3 + 8 * k) * s)
          ..close(),
        _solid(i == 1 ? style.second! : style.main, alpha),
      );
    }
  }

  /// Borboleta: sai voando de lado, abrindo e fechando as asas.
  void _butterfly(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset((5 + 7 * grow) * s, (7 - 7 * grow) * s);
    final open = .35 + .65 * math.cos(t * math.pi * 5).abs();
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: o.translate(side * 2.8 * s * open, -1.2 * s),
          width: 5 * s * open,
          height: 5.4 * s,
        ),
        _solid(style.main, alpha),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: o.translate(side * 2.1 * s * open, 2.4 * s),
          width: 3.6 * s * open,
          height: 3.8 * s,
        ),
        _solid(style.second!, alpha),
      );
    }
  }

  /// Cogumelo: o pé sobe e o chapéu abre, com um brilho atrás.
  void _mushroom(Canvas canvas, double s, double grow, double alpha) {
    final base = 12 * s, x = 7 * s, h = 7 * s * grow, r = 5.6 * s * grow;
    canvas.drawCircle(
      Offset(x, base - h),
      r * 1.3,
      _solid(style.main, alpha * .25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, style.glow * s),
    );
    canvas.drawLine(
      Offset(x, base),
      Offset(x, base - h),
      _paint(const Color(0xFFE9E2CF), 2.6 * s, alpha),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(x, base - h), radius: r),
      math.pi,
      math.pi,
      true,
      _solid(style.main, alpha),
    );
    for (final dx in [-.45, .4]) {
      canvas.drawCircle(Offset(x + dx * r, base - h - r * .42), r * .17,
          _solid(style.second!, alpha));
    }
  }

  /// Pegadas: uma, depois a outra, andando com a escrita.
  void _paw(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 2; i++) {
      final k = ((grow - i * .4) / .5).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final o = Offset((5 + i * 10) * s, (9 - i * 4) * s);
      final paint = _solid(i == 0 ? style.main : style.second!, alpha * k);
      canvas.drawOval(
          Rect.fromCenter(center: o, width: 5.4 * s, height: 4.4 * s), paint);
      for (var t = 0; t < 4; t++) {
        final v = -2.6 + t * .69;
        canvas.drawCircle(
          o + Offset(math.cos(v) * 4 * s, math.sin(v) * 4.2 * s),
          1.15 * s,
          paint,
        );
      }
    }
  }

  /// Disco: gira enquanto uma notinha sobe.
  void _record(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(6 * s, 6 * s), r = 5.6 * s * (.4 + .6 * grow);
    canvas.drawCircle(o, r, _solid(const Color(0xFF15111F), alpha));
    canvas.drawCircle(o, r * .72, _paint(style.second!, .8 * s, alpha * .7));
    canvas.drawCircle(o, r * .38, _solid(style.main, alpha));
    final v = t * math.pi * 4;
    canvas.drawCircle(o + Offset(math.cos(v), math.sin(v)) * r * .72, .9 * s,
        _solid(Colors.white, alpha));
    final n = Offset(16 * s, (9 - 9 * grow) * s);
    canvas.drawOval(Rect.fromCenter(center: n, width: 3.6 * s, height: 2.8 * s),
        _solid(style.main, alpha));
    canvas.drawLine(n.translate(1.6 * s, 0), n.translate(1.6 * s, -6 * s),
        _paint(style.main, .9 * s, alpha));
  }

  /// Rota: os pontos aparecem e o X fecha no fim.
  void _route(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 5; i++) {
      if (grow < i * .14) break;
      canvas.drawCircle(
        Offset((1 + i * 3.6) * s, (9 + math.sin(i * 1.3) * 2.4) * s),
        .95 * s,
        _solid(style.second!, alpha),
      );
    }
    final k = ((grow - .6) / .4).clamp(0.0, 1.0);
    if (k <= 0) return;
    final x = Offset(21 * s, 7 * s), d = 3.4 * s * k;
    final ink = _paint(style.main, 2 * s, alpha);
    canvas.drawLine(x.translate(-d, -d), x.translate(d, d), ink);
    canvas.drawLine(x.translate(d, -d), x.translate(-d, d), ink);
  }

  /// Aviãozinho de papel: decola e deixa um rastro.
  void _paperPlane(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset((2 + 15 * grow) * s, (10 - 9 * grow) * s);
    canvas.drawPath(
      Path()
        ..moveTo(0, 11 * s)
        ..quadraticBezierTo(o.dx * .6, 12 * s, o.dx, o.dy + 2 * s),
      _paint(style.second!, 1 * s, alpha * .6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(o.dx + 7 * s, o.dy - 4 * s)
        ..lineTo(o.dx - 4 * s, o.dy)
        ..lineTo(o.dx, o.dy + 2 * s)
        ..close(),
      _solid(style.main, alpha),
    );
    canvas.drawPath(
      Path()
        ..moveTo(o.dx + 7 * s, o.dy - 4 * s)
        ..lineTo(o.dx, o.dy + 2 * s)
        ..lineTo(o.dx + 3 * s, o.dy + 4.4 * s)
        ..close(),
      _solid(style.second!, alpha),
    );
  }

  /// Garra: três riscos, um atrás do outro.
  void _claw(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final k = ((grow - i * .18) / .5).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final x = (5 + i * 5) * s, y = (i == 1 ? -1 : 1) * s;
      final ex = x - 4 * s * k, ey = y + 12 * s * k;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 1.2 * s, y + 6 * s * k, ex, ey)
          ..quadraticBezierTo(x - 2.4 * s, y + 6 * s * k, x, y),
        _solid(i == 1 ? style.main : style.second!, alpha),
      );
    }
  }

  /// Engrenagem: cresce girando, com uma menor encaixada.
  void _gear(Canvas canvas, double s, double grow, double alpha) {
    void wheel(Offset o, double r, int teeth, double turn, Color color) {
      canvas.drawCircle(o, r * .62, _paint(color, r * .4, alpha));
      for (var i = 0; i < teeth; i++) {
        final d = Offset.fromDirection(turn + i / teeth * math.pi * 2);
        canvas.drawLine(o + d * r * .7, o + d * r * 1.05,
            _paint(color, r * .3, alpha));
      }
    }

    final turn = t * math.pi * 1.5;
    wheel(Offset(6 * s, 6 * s), 5.4 * s * grow, 8, turn, style.main);
    wheel(Offset(15 * s, 10 * s), 3.4 * s * grow, 6, -turn * 1.33,
        style.second!);
  }

  /// Livro: as páginas se abrem para os lados.
  void _book(Canvas canvas, double s, double grow, double alpha) {
    final x = 10 * s, w = 9 * s * grow;
    for (final side in [-1.0, 1.0]) {
      Path page(double drop) => Path()
        ..moveTo(x, 3 * s + drop)
        ..quadraticBezierTo(x + side * w * .5, 0 + drop, x + side * w, 2 * s + drop)
        ..lineTo(x + side * w, 10 * s + drop)
        ..quadraticBezierTo(x + side * w * .5, 8 * s + drop, x, 11 * s + drop)
        ..close();
      canvas.drawPath(page(1.6 * s), _solid(style.main, alpha));
      canvas.drawPath(page(0), _solid(style.second!, alpha));
      for (var i = 0; i < 2; i++) {
        canvas.drawLine(
          Offset(x + side * w * .25, (4 + i * 2.4) * s),
          Offset(x + side * w * .8, (3.8 + i * 2.4) * s),
          _paint(style.main, .8 * s, alpha),
        );
      }
    }
  }

  /// Trilho: os dormentes aparecem e sobe uma fumacinha.
  void _rails(Canvas canvas, double s, double grow, double alpha) {
    final end = 22 * s * grow;
    for (var x = 1.5 * s; x < end; x += 4 * s) {
      canvas.drawLine(Offset(x, 8 * s), Offset(x, 13 * s),
          _paint(style.second!, 1.5 * s, alpha));
    }
    for (final y in [9.2, 11.8]) {
      canvas.drawLine(Offset(0, y * s), Offset(end, y * s),
          _paint(style.main, 1.1 * s, alpha));
    }
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(end - i * 4 * s, (5 - i * 2.2 * grow) * s),
          (1.4 + i * .7) * s, _solid(style.second!, alpha * (.7 - i * .18)));
    }
  }

  /// Pedrinhas: uma pousa em cima da outra.
  void _stones(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final k = ((grow - i * .26) / .4).clamp(0.0, 1.0);
      if (k <= 0) continue;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset((9 + (i == 1 ? .8 : 0)) * s,
              (11 - i * 3.9 - (1 - k) * 8) * s),
          width: (13 - i * 3.6) * s,
          height: 4.4 * s,
        ),
        _solid(i == 1 ? style.main : style.second!, alpha * k),
      );
    }
  }

  /// Gatinho: a cabeça aparece com orelhas, olhos e bigodes.
  void _catFace(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(9 * s, (10 - 3 * grow) * s), r = 6 * s * grow;
    final fur = _solid(style.second!, alpha);
    for (final d in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx + d * r * .98, o.dy - r * .1)
          ..lineTo(o.dx + d * r * .85, o.dy - r * 1.4)
          ..lineTo(o.dx + d * r * .15, o.dy - r * .7)
          ..close(),
        fur,
      );
    }
    canvas.drawOval(
        Rect.fromCenter(center: o, width: r * 2.1, height: r * 1.75), fur);
    final ink = _solid(style.main, alpha);
    for (final d in [-1.0, 1.0]) {
      canvas.drawCircle(o.translate(d * r * .42, -r * .08), r * .15, ink);
      canvas.drawLine(o.translate(d * r * .8, r * .3),
          o.translate(d * r * 1.5, r * .22), _paint(style.main, .7 * s, alpha));
    }
    canvas.drawCircle(o.translate(0, r * .24), r * .13, ink);
  }

  /// Casquinha: as bolas caem uma em cima da outra.
  void _cone(Canvas canvas, double s, double grow, double alpha) {
    final x = 8 * s;
    canvas.drawPath(
      Path()
        ..moveTo(x, 15 * s)
        ..lineTo(x - 3.6 * s, 7 * s)
        ..lineTo(x + 3.6 * s, 7 * s)
        ..close(),
      _solid(style.second!, alpha),
    );
    const scoops = [Color(0xFFFF9EC0), Color(0xFF9BDCC4)];
    for (var i = 0; i < 2; i++) {
      final k = ((grow - i * .35) / .5).clamp(0.0, 1.0);
      if (k <= 0) continue;
      canvas.drawCircle(Offset(x, (5.6 - i * 4.4 - (1 - k) * 7) * s),
          (4.2 - i * .6) * s, _solid(scoops[i], alpha * k));
    }
    canvas.drawCircle(
        Offset(x, -2.6 * s), 1.1 * s * grow, _solid(style.main, alpha));
  }

  /// Vidrinho: o líquido sobe e solta bolhas.
  void _flask(Canvas canvas, double s, double grow, double alpha) {
    final x = 8 * s;
    final glass = Path()
      ..moveTo(x - 1.8 * s, 0)
      ..lineTo(x - 1.8 * s, 5 * s)
      ..lineTo(x - 6 * s, 13 * s)
      ..lineTo(x + 6 * s, 13 * s)
      ..lineTo(x + 1.8 * s, 5 * s)
      ..lineTo(x + 1.8 * s, 0);
    canvas.save();
    canvas.clipPath(glass);
    canvas.drawRect(
        Rect.fromLTRB(0, (13 - 7 * grow) * s, 16 * s, 13 * s),
        _solid(style.main, alpha));
    canvas.restore();
    canvas.drawPath(glass, _paint(style.second!, 1.2 * s, alpha));
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(x + (i - 1) * 2.6 * s, (2 - grow * (4 + i * 2)) * s),
          (1 + i * .35) * s, _solid(style.main, alpha * grow));
    }
  }

  /// Arco-íris: as faixas se desenham de um lado ao outro.
  void _bow(Canvas canvas, double s, double grow, double alpha) {
    final colors = [
      style.second!, const Color(0xFFFFB05C), const Color(0xFF8FDE9A), //
      const Color(0xFF7CC4F5), style.main,
    ];
    for (var i = 0; i < colors.length; i++) {
      canvas.drawArc(
        Rect.fromCircle(
            center: Offset(11 * s, 12 * s), radius: (11 - i * 1.7) * s),
        math.pi,
        math.pi * grow,
        false,
        _paint(colors[i], 1.6 * s, alpha),
      );
    }
  }

  /// Pipoca: três pulam para lados diferentes.
  void _popcorn(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final up = math.sin(((t * 1.2 - i * .12).clamp(0.0, 1.0)) * math.pi);
      final o = Offset((5 + i * 5 + (i - 1) * 3 * grow) * s,
          (11 - up * (9 + i % 2 * 4)) * s);
      for (final (x, y) in [(-1.5, 0.0), (1.5, -.4), (0.0, -1.6), (0.0, 1.2)]) {
        canvas.drawCircle(
            o.translate(x * s, y * s), 1.8 * s, _solid(style.second!, alpha));
      }
      canvas.drawCircle(o, .9 * s, _solid(style.main, alpha));
    }
  }

  /// Ovelhinha: a lã estufa e ela dá um pulinho.
  void _sheep(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(9 * s, (8 - math.sin(grow * math.pi) * 4) * s);
    const dark = Color(0xFF4A3B3B);
    for (final x in [-2.6, 2.2]) {
      canvas.drawLine(o.translate(x * s, 3 * s), o.translate(x * s, 6 * s),
          _paint(dark, 1.3 * s, alpha));
    }
    for (var i = 0; i < 6; i++) {
      final d = Offset.fromDirection(i * math.pi / 3, 3.2 * s * grow);
      canvas.drawCircle(o + d, 2.5 * s * grow, _solid(style.second!, alpha));
    }
    canvas.drawCircle(o, 3.4 * s * grow, _solid(style.second!, alpha));
    canvas.drawOval(
        Rect.fromCenter(
            center: o.translate(6.4 * s, -1 * s), width: 5 * s, height: 4 * s),
        _solid(dark, alpha * grow));
    canvas.drawCircle(
        o.translate(5 * s, -3 * s), 1.2 * s, _solid(style.main, alpha));
  }

  /// Água-viva: sobe pulsando.
  void _jelly(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(9 * s, (12 - 9 * grow) * s);
    final w = 5.4 * s * (1 + .14 * math.sin(t * math.pi * 6));
    for (var i = 0; i < 4; i++) {
      final x = o.dx + (i - 1.5) * w * .5;
      canvas.drawPath(
        Path()
          ..moveTo(x, o.dy)
          ..quadraticBezierTo(x + math.sin(t * 14 + i) * 2.4 * s, o.dy + 4 * s, x,
              o.dy + 7.5 * s),
        _paint(style.second!, .9 * s, alpha),
      );
    }
    canvas.drawArc(
        Rect.fromCenter(center: o, width: w * 2, height: 9 * s),
        math.pi,
        math.pi,
        true,
        _solid(style.main, alpha * .8));
  }

  /// Foguinho: cresce e solta uma faísca.
  void _flame(Canvas canvas, double s, double grow, double alpha) {
    final lean = math.sin(t * 18) * 1.2 * s;
    for (final (k, color) in [(1.0, style.main), (.52, style.second!)]) {
      final h = 13 * s * k * grow, w = 4.6 * s * k;
      canvas.drawPath(
        Path()
          ..moveTo(8 * s - w, 12 * s)
          ..quadraticBezierTo(8 * s - w, 12 * s - h * .55, 8 * s + lean, 12 * s - h)
          ..quadraticBezierTo(8 * s + w * 1.3, 12 * s - h * .5, 8 * s + w, 12 * s)
          ..close(),
        _solid(color, alpha),
      );
    }
    canvas.drawCircle(Offset(13 * s, (6 - 10 * grow) * s), 1 * s,
        _solid(style.second!, alpha));
  }

  /// Bola: quica para a frente.
  void _ball(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset((3 + 15 * grow) * s,
        (9 - math.sin((t * 2 % 1) * math.pi).abs() * 9) * s);
    final r = 4.2 * s;
    canvas.drawCircle(o, r, _solid(style.second!, alpha));
    canvas.drawCircle(o, r, _paint(const Color(0xFF20303A), .8 * s, alpha));
    canvas.drawCircle(o, r * .36, _solid(const Color(0xFF20303A), alpha));
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
          o + Offset.fromDirection(i * math.pi * .4 + t * 9, r * .8),
          r * .17,
          _solid(const Color(0xFF20303A), alpha));
    }
    canvas.drawLine(Offset(0, 14 * s), Offset(22 * s * grow, 14 * s),
        _paint(style.main, 1 * s, alpha));
  }

  /// Pãozinho: assa, cresce e solta vapor.
  void _bread(Canvas canvas, double s, double grow, double alpha) {
    final w = 7 * s * (.6 + .4 * grow), h = 8.5 * s * grow, x = 9 * s;
    canvas.drawPath(
      Path()
        ..moveTo(x - w, 13 * s)
        ..cubicTo(x - w * 1.2, 13 * s - h * 1.3, x + w * 1.2, 13 * s - h * 1.3,
            x + w, 13 * s)
        ..close(),
      _solid(style.main, alpha),
    );
    for (var i = -1; i <= 1; i++) {
      canvas.drawLine(Offset(x + i * w * .5 - s, 13 * s - h * .35),
          Offset(x + i * w * .5 + s, 13 * s - h * .75),
          _paint(style.second!, 1.3 * s, alpha));
      canvas.drawPath(
        Path()
          ..moveTo(x + i * 3.4 * s, (2 - 4 * grow) * s)
          ..quadraticBezierTo(x + (i * 3.4 + 1.8) * s, (0 - 4 * grow) * s,
              x + i * 3.4 * s, (-2 - 4 * grow) * s),
        _paint(style.second!, 1 * s, alpha * grow),
      );
    }
  }

  /// Bloquinhos: caem um em cima do outro.
  void _block(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 3; i++) {
      final k = ((grow - i * .24) / .4).clamp(0.0, 1.0);
      if (k <= 0) continue;
      final y = (9 - (i == 2 ? 5.4 : 0) - (1 - k) * 8) * s;
      final x = (i == 2 ? 5.4 : 2 + i * 6.4) * s;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 5.4 * s, 5 * s), Radius.circular(1 * s)),
        _solid(i == 1 ? style.second! : style.main, alpha * k),
      );
    }
  }

  /// Morango: cresce com a folhinha em cima.
  void _berry(Canvas canvas, double s, double grow, double alpha) {
    final x = 8 * s, y = 7 * s, k = s * grow;
    canvas.drawPath(
      Path()
        ..moveTo(x, y + 7 * k)
        ..cubicTo(x - 9 * k, y + 1 * k, x - 6 * k, y - 6 * k, x, y - 4 * k)
        ..cubicTo(x + 6 * k, y - 6 * k, x + 9 * k, y + 1 * k, x, y + 7 * k),
      _solid(style.main, alpha),
    );
    for (var i = -1; i <= 1; i++) {
      canvas.drawLine(Offset(x, y - 4 * k), Offset(x + i * 4 * k, y - 6.4 * k),
          _paint(style.second!, 1.6 * s, alpha));
      canvas.drawCircle(Offset(x + i * 2.6 * k, y + (i == 0 ? 2.4 : -.6) * k),
          .6 * s, _solid(const Color(0xFFFFE8A8), alpha));
    }
  }

  /// Cipó: a linha ondula e as folhas aparecem.
  void _vine(Canvas canvas, double s, double grow, double alpha) {
    final p = Path()..moveTo(0, 9 * s);
    final n = (grow * 24).round();
    for (var i = 1; i <= n; i++) {
      p.lineTo(i * s, (9 + math.sin(i * .55) * 2.2) * s);
      if (i % 6 == 3) {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(i * s, (i % 12 == 3 ? 5.6 : 12.4) * s),
              width: 3 * s,
              height: 4.6 * s),
          _solid(style.main, alpha),
        );
      }
    }
    canvas.drawPath(p, _paint(style.second!, 1.4 * s, alpha));
  }

  /// Girassol: as pétalas abrem girando.
  void _daisy(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(8 * s, 7 * s);
    for (var i = 0; i < 10; i++) {
      canvas.drawCircle(o + Offset.fromDirection(i * .628 + grow, 4.8 * s * grow),
          1.9 * s * grow, _solid(style.second!, alpha));
    }
    canvas.drawCircle(o, 3.2 * s * grow, _solid(style.main, alpha));
  }

  /// Raio: desce em zigue-zague, sem clarão.
  void _bolt(Canvas canvas, double s, double grow, double alpha) {
    const points = [
      (9.0, -2.0), (4.0, 5.0), (8.0, 5.4), (5.0, 13.0), (13.0, 3.4), //
      (8.6, 3.0), (12.0, -2.0),
    ];
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, -4 * s, 18 * s, 18 * s * grow));
    final p = Path();
    for (final (i, (x, y)) in points.indexed) {
      i == 0 ? p.moveTo(x * s, y * s) : p.lineTo(x * s, y * s);
    }
    canvas
      ..drawPath(p..close(), _solid(style.main, alpha))
      ..restore();
    canvas.drawLine(Offset(1 * s, 14 * s), Offset((1 + 15 * grow) * s, 14 * s),
        _paint(style.second!, 1 * s, alpha * .7));
  }

  /// Nuvem: estufa, e um risquinho de avião passa por trás.
  void _puffCloud(Canvas canvas, double s, double grow, double alpha) {
    canvas.drawLine(Offset(0, 2 * s), Offset(20 * s * grow, (2 - 3 * grow) * s),
        _paint(style.main, 1.3 * s, alpha));
    for (final (x, y, r) in [(5.0, 9.0, 3.0), (9.4, 7.4, 4.0), (14.0, 9.2, 3.0)]) {
      canvas.drawCircle(Offset(x * s, y * s), (r + .8) * s * grow,
          _solid(style.main, alpha * .35));
      canvas.drawCircle(
          Offset(x * s, y * s), r * s * grow, _solid(style.second!, alpha));
    }
  }

  /// Facho: abre em leque a partir da torre.
  void _beam(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset(4 * s, 5 * s);
    canvas.drawPath(
      Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(o.dx + 19 * s * grow, o.dy - 5 * s * grow)
        ..lineTo(o.dx + 19 * s * grow, o.dy + 4 * s * grow)
        ..close(),
      _solid(style.second!, alpha * .75),
    );
    canvas.drawRect(Rect.fromLTRB(2.4 * s, 6 * s, 5.6 * s, 14 * s),
        _solid(style.main, alpha));
    canvas.drawCircle(o, 1.9 * s, _solid(style.main, alpha));
  }

  /// Laço: a volta da corda gira e abre.
  void _lasso(Canvas canvas, double s, double grow, double alpha) {
    final rope = _paint(style.second!, 1.5 * s, alpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(12 * s, 3 * s),
        width: 17 * s * grow,
        height: (5 + 2 * math.sin(t * 14)) * s * grow,
      ),
      rope,
    );
    canvas.drawPath(
      Path()
        ..moveTo(3 * s, 14 * s)
        ..quadraticBezierTo(1 * s, 7 * s, (12 - 8 * grow) * s, 3 * s),
      rope,
    );
  }

  /// Setinha: chega e clica.
  void _cursor(Canvas canvas, double s, double grow, double alpha) {
    final o = Offset((12 - 7 * grow) * s, (9 - 8 * grow) * s);
    if (t > .45) {
      final k = ((t - .45) / .3).clamp(0.0, 1.0);
      canvas.drawCircle(o, (2 + 6 * k) * s,
          _paint(style.main, 1.1 * s, alpha * (1 - k)));
    }
    final p = Path()..moveTo(o.dx, o.dy);
    for (final (x, y) in [(0.0, 10.0), (2.4, 7.8), (4.2, 11.8), (6.0, 11.0), (4.2, 7.2), (7.4, 7.0)]) {
      p.lineTo(o.dx + x * s, o.dy + y * s);
    }
    p.close();
    canvas
      ..drawPath(p, _solid(style.second!, alpha))
      ..drawPath(p, _paint(style.main, .9 * s, alpha));
  }

  /// Barras de som: cada uma no seu compasso.
  void _bars(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 6; i++) {
      final h = (2.5 + 9 * (.5 + .5 * math.sin(t * 15 + i * 1.8))) * s * grow;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(i * 3.4 * s, 13 * s - h, 2.4 * s, h),
            Radius.circular(.8 * s)),
        _solid(i.isEven ? style.main : style.second!, alpha),
      );
    }
  }

  /// Pesponto: um ponto depois do outro, com a agulha na frente.
  void _stitch(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 5; i++) {
      if (grow < i / 5) break;
      canvas.drawLine(Offset(i * 4 * s, 11 * s), Offset((i * 4 + 2.4) * s, 11 * s),
          _paint(style.second!, 1.7 * s, alpha));
    }
    final x = 20 * grow * s;
    canvas.drawLine(Offset(x, 11 * s), Offset(x + 6 * s, 7 * s),
        _paint(style.main, 1.2 * s, alpha));
  }

  /// Giz: risca duas vezes e solta pó.
  void _chalk(Canvas canvas, double s, double grow, double alpha) {
    for (var i = 0; i < 2; i++) {
      final k = ((grow - i * .35) / .6).clamp(0.0, 1.0);
      if (k <= 0) continue;
      canvas.drawLine(Offset(i * 1.6 * s, (10 + i * 2.8) * s),
          Offset((i * 1.6 + 19 * k) * s, (9.4 + i * 2.8) * s),
          _paint(i == 0 ? style.second! : style.main, 1.5 * s, alpha * .85));
    }
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset((3 + i * 4) * s, (13 + grow * (2 + i % 3 * 2)) * s),
          .7 * s, _solid(style.second!, alpha * .6));
    }
  }

  /// Serpentina: sai enrolada e se estica.
  void _streamer(Canvas canvas, double s, double grow, double alpha) {
    for (final (k, color) in [(1.0, style.main), (-1.0, style.second!)]) {
      final p = Path()..moveTo(0, 8 * s);
      for (var i = 1; i <= (22 * grow).round(); i++) {
        p.lineTo(i * s, (8 + k * math.sin(i * .75 + t * 6) * 3.4) * s);
      }
      canvas.drawPath(p, _paint(color, 1.7 * s, alpha));
    }
  }

  /// Velinha: sobe e a chama balança.
  void _candle(Canvas canvas, double s, double grow, double alpha) {
    final x = 8 * s, top = (14 - 8 * grow) * s;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(x - 1.8 * s, top, x + 1.8 * s, 14 * s), Radius.circular(.8 * s)),
      _solid(style.main, alpha),
    );
    final f = math.sin(t * 20) * .8 * s;
    canvas.drawPath(
      Path()
        ..moveTo(x + f, top - 7 * s * grow)
        ..quadraticBezierTo(x + 3.2 * s, top - 2 * s, x, top - .8 * s)
        ..quadraticBezierTo(x - 3.2 * s, top - 2 * s, x + f, top - 7 * s * grow),
      _solid(style.second!, alpha),
    );
  }

  /// Cacto: tronco subindo com dois braços e a areia embaixo.
  void _cactus(Canvas canvas, double s, double grow, double alpha) {
    final h = (5 + 6 * grow) * s;
    final base = 10 * s;
    final x = 6 * s;
    final stem = _paint(style.main, 2.2 * s * style.weight, alpha);
    canvas.drawLine(Offset(x, base), Offset(x, base - h), stem);
    // Braço esquerdo sobe um pouco e o direito desce.
    for (final side in [-1.0, 1.0]) {
      if (grow < .45) continue;
      final y = base - h * (side < 0 ? .62 : .44);
      final len = h * .26;
      final arm = Path()
        ..moveTo(x, y)
        ..lineTo(x + side * len, y)
        ..lineTo(x + side * len, y - len * side);
      canvas.drawPath(
        arm,
        _paint(style.main, 1.8 * s * style.weight, alpha),
      );
    }
    canvas.drawLine(
      Offset(x - 7 * s, base),
      Offset(x + 8 * s, base),
      _paint(style.second ?? style.main, 1.2 * s, alpha * .85),
    );
    if (grow > .7) {
      canvas.drawCircle(
        Offset(x, base - h - 1.4 * s),
        1.6 * s,
        Paint()
          ..color = (style.second ?? style.main).withValues(alpha: alpha)
          ..style = PaintingStyle.fill,
      );
    }
  }

  /// Flor de cerejeira: cinco pétalas abrindo em volta do miolo.
  void _blossom(Canvas canvas, double s, double grow, double alpha) {
    final c = Offset(8 * s, 5 * s);
    final r = (4 + 4.5 * grow) * s;
    final petal = Paint()
      ..color = style.main.withValues(alpha: alpha * .95)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 5; i++) {
      final a = i / 5 * math.pi * 2 - math.pi / 2 + t * .6;
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(math.cos(a), math.sin(a)) * r * .72,
          width: r * .95,
          height: r * .72,
        ),
        petal,
      );
    }
    canvas.drawCircle(
      c,
      r * .32,
      Paint()
        ..color = (style.second ?? Colors.white).withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
  }

  /// Folha de outono: lâmina com nervura, girando de leve ao crescer.
  void _autumnLeaf(Canvas canvas, double s, double grow, double alpha) {
    final c = Offset(8 * s, 5 * s);
    final r = (4 + 4.5 * grow) * s;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.sin(t * math.pi * 2) * .5 - .5);
    final blade = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r * .9, -r * .35, 0, r)
      ..quadraticBezierTo(-r * .9, -r * .35, 0, -r)
      ..close();
    canvas.drawPath(
      blade,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(blade, _paint(style.second ?? style.main, 1 * s, alpha * .9));
    canvas.drawLine(
      Offset(0, -r),
      Offset(0, r * 1.3),
      _paint(style.second ?? style.main, 1.1 * s, alpha * .9),
    );
    canvas.restore();
  }

  /// Lápis: o corpo inclinado risca o papel, com a ponta na frente.
  void _pencil(Canvas canvas, double s, double grow, double alpha) {
    final len = (7 + 9 * grow) * s;
    final tip = Offset(len, 8 * s);
    final body = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 4 * s, tip.dy - 1.6 * s)
      ..lineTo(tip.dx - 4 * s - len * .55, tip.dy - 6.5 * s)
      ..lineTo(tip.dx - len * .55, tip.dy - 4.9 * s)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..color = style.main.withValues(alpha: alpha * .85)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(body, _paint(style.second ?? style.main, 1 * s, alpha));
    canvas.drawLine(
      Offset(tip.dx - 4 * s, tip.dy - 1.6 * s),
      Offset(tip.dx - 2 * s, tip.dy + .6 * s),
      _paint(style.second ?? style.main, 1.2 * s, alpha),
    );
    canvas.drawCircle(
      Offset(tip.dx - 1.4 * s, tip.dy + 1 * s),
      1.1 * s,
      Paint()
        ..color = style.main.withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_WritingFxPainter old) =>
      old.marks != marks || old.style != style;
}
