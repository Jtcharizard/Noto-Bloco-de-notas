import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'noto_art.dart';
import 'noto_skins.dart';

part 'noto_pets_extra.dart';
part 'noto_pets_forms.dart';
part 'noto_pets_world.dart';

/// Pets dos temas (4.12): cada skin tem o seu bichinho, com desenho, cores
/// e brincadeira próprios. Tudo é desenhado aqui no código, sem imagem.
///
/// Cada pet é desenhado numa área de 64 x 64, com o chão em y = 58, e lê
/// do [PetPen] o momento da animação: o tempo, a escrita e a brincadeira.
class NotoPet {
  const NotoPet(
    this.name,
    this.play,
    this.draw, {
    this.seconds = 1.6,
    this.floats = false,
    this.alwaysPixel = false,
  });

  /// Nome do bicho ("Patinho").
  final String name;

  /// O que ele faz na brincadeira ("gira o guarda-chuva").
  final String play;

  final void Function(PetPen p) draw;

  /// Duração da brincadeira.
  final double seconds;

  /// Voa ou boia: balança no ar em vez de pisar no chão.
  final bool floats;

  /// Skins de videogame: o pet é pixelado mesmo no estilo redondinho.
  final bool alwaysPixel;
}

/// Pet da skin. Skin sem pet próprio fica com o da Padrão.
NotoPet petFor(NotoSkin skin) => notoPets[skin.name] ?? notoPets['Padrão']!;

const notoPets = <String, NotoPet>{
  'Padrão': NotoPet('Gatinho', 'brinca com o novelo de lã', _cat),
  'Pixelada': NotoPet('Coelhinho', 'pula o bloco', _bunny, alwaysPixel: true),
  'Game Boy': NotoPet('Pintinho', 'bica o milho', _chick, alwaysPixel: true),
  'Terminal': NotoPet('Robozinho', 'roda um comando na tela', _robot),
  'Neon': NotoPet('Camaleão', 'muda de cor', _chameleon, seconds: 2),
  'Brutalista': NotoPet('Rinoceronte', 'bate o pé no chão', _rhino),
  'Caderno': NotoPet('Ratinho', 'rabisca com o lápis', _mouse, seconds: 2),
  'Bolha': NotoPet('Baiacu', 'incha como uma bolha', _puffer, floats: true),
  'Oceano': NotoPet('Polvinho', 'faz malabarismo com bolhas', _octopus,
      floats: true, seconds: 2),
  'Pôr do Sol': NotoPet('Flamingo', 'abre as asas para o sol', _flamingo),
  'Floresta': NotoPet('Raposinha', 'pega a folha com o focinho', _fox),
  'Espaço': NotoPet('ETzinho', 'puxa uma estrela com o raio', _alien,
      floats: true, seconds: 2),
  'Noite Estrelada':
      NotoPet('Corujinha', 'gira a cabeça atrás da estrela', _owl, seconds: 2),
  'Meia-noite':
      NotoPet('Morceguinho', 'dá uma cambalhota no ar', _bat, floats: true),
  'Chiclete': NotoPet('Porquinho', 'faz uma bola de chiclete', _pig),
  'Código': NotoPet('Joaninha', 'abre as asas e decola', _ladybug),
  'Lavanda': NotoPet('Abelhinha', 'dá a volta na lavanda', _bee,
      floats: true, seconds: 2),
  'Café': NotoPet('Capivara', 'toma um gole de café', _capybara, seconds: 2),
  'Menta':
      NotoPet('Lagartinha', 'come a folha de menta', _caterpillar, seconds: 2),
  'Cidade': NotoPet('Pombinho', 'bate as asas atrás do farelo', _pigeon),
  'Gelo': NotoPet('Pinguim', 'desliza de barriga', _penguin, seconds: 1.9),
  'Grafite': NotoPet('Guaxinim', 'gira a lapiseira', _raccoon),
  'Limão': NotoPet('Tucano', 'joga a rodela de limão', _toucan),
  'Vulcão': NotoPet('Dragãozinho', 'cospe fogo', _dragon),
  'Aurora Boreal':
      NotoPet('Lobinho', 'uiva e acende a aurora', _wolf, seconds: 2.2),
  'Deserto': NotoPet('Tatu', 'vira bola e rola', _armadillo, seconds: 1.8),
  'Sakura': NotoPet('Panda', 'gira a sombrinha de pétalas', _panda, seconds: 2),
  'Chuva': NotoPet('Patinho', 'gira o guarda-chuva', _duck, seconds: 1.8),
  'Inverno': NotoPet('Ursinho polar', 'joga a bola de neve', _polarBear),
  'Outono': NotoPet('Esquilo', 'joga a bolota', _squirrel),
  'Praia': NotoPet('Caranguejo', 'dança de lado e bate as garras', _crab,
      seconds: 1.8),
  'Pântano': NotoPet('Sapinho', 'pega o vagalume com a língua', _frog),
  'Balões':
      NotoPet('Elefantinho', 'sobe com os balões', _elephant, seconds: 2.2),
  'Neutra': NotoPet('Cachorrinho', 'pega a bolinha', _dog),
  'Natal': NotoPet('Rena', 'acende o nariz e o pisca-pisca', _reindeer,
      seconds: 2),
  'Festa Junina': NotoPet('Galinho', 'canta e joga o chapéu', _rooster,
      seconds: 1.8),
  'Jardim': NotoPet('Caracol', 'some no casco e volta com uma flor', _snail,
      seconds: 2.2),
  'Cogumelos': NotoPet('Ouriço', 'espeta o cogumelo nas costas', _hedgehog,
      seconds: 2),
  'Savana': NotoPet('Leãozinho', 'ruge e estufa a juba', _lion, seconds: 1.8),
  'Vinil': NotoPet('Coala', 'balança com a música no fone', _koala,
      seconds: 2.4),
  'Mapa do Tesouro': NotoPet('Papagaio', 'procura o X com a luneta', _parrot,
      seconds: 2.2),
  'Origami': NotoPet('Tsuru', 'se desdobra e dobra de novo', _crane,
      floats: true, seconds: 2.2),
  'Jurássico': NotoPet('Dinossaurinho', 'se esconde no ovo e pula fora', _dino,
      seconds: 2.2),
  'Relojoaria': NotoPet('Hamster', 'corre na engrenagem', _hamster, seconds: 2),
  'Biblioteca': NotoPet('Toupeira', 'folheia o livro e as letras voam', _mole,
      seconds: 2.4),
  'Trem': NotoPet('Texugo', 'apita e solta fumaça da locomotiva', _badger,
      seconds: 2.2),
  'Zen': NotoPet('Tartaruga', 'medita e levita com as pedrinhas', _turtle,
      seconds: 2.8),
  'Gatinhos': NotoPet('Gatinho laranja', 'se esconde na caixa e pula fora',
      _boxCat, seconds: 2.4),
  'Sorveteria': NotoPet('Vaquinha', 'lambe o sorvete', _cow, seconds: 2),
  'Laboratório': NotoPet('Axolote', 'mistura a poção e muda de cor', _axolotl,
      seconds: 2.4),
  'Arco-íris': NotoPet('Unicórnio', 'empina e solta um arco-íris', _unicorn,
      seconds: 2),
  'Cinema': NotoPet('Suricato', 'joga pipoca para o alto', _meerkat,
      seconds: 2.2),
  'Fazenda': NotoPet('Ovelhinha', 'estufa a lã e sai flutuando', _sheep,
      seconds: 2.4),
  'Abissal': NotoPet('Peixe-lanterna', 'acende a luz no escuro', _angler,
      floats: true, seconds: 2.2),
  'Acampamento': NotoPet('Ursinho', 'assa um marshmallow', _bear,
      seconds: 2.4),
  'Estádio': NotoPet('Canguru', 'faz embaixadinhas', _kangaroo, seconds: 2.4),
  'Padaria': NotoPet('Hipopótamo', 'vira a panqueca no ar', _hippo,
      seconds: 2),
  'Brinquedos': NotoPet('Girafinha', 'empilha os blocos com a cabeça', _giraffe,
      seconds: 2.4),
  'Piquenique': NotoPet('Formiguinha', 'levanta um morango gigante', _ant,
      seconds: 2),
  'Amazônia': NotoPet('Preguiça', 'balança no galho, bem devagar', _sloth,
      seconds: 3.4),
  'Girassol': NotoPet('Beija-flor', 'prova o néctar da flor', _hummingbird,
      floats: true, seconds: 2),
  'Tempestade': NotoPet('Zebrinha', 'acende as listras como raio', _zebra,
      seconds: 1.8),
  'Nas Nuvens': NotoPet('Ganso aviador', 'dá um rasante no aviãozinho', _goose,
      floats: true, seconds: 2.4),
  'Farol': NotoPet('Foca', 'equilibra a bola no focinho', _seal, seconds: 2.2),
  'Faroeste': NotoPet('Cavalinho', 'gira o laço', _horse, seconds: 2.2),
  'Área de Trabalho': NotoPet('Pato de borracha', 'faz quac e solta bolhas',
      _rubberDuck, seconds: 1.8),
  'Fita Cassete': NotoPet('Lêmure', 'dança break com o rabo listrado', _lemur,
      seconds: 2.4),
  'Papel Kraft': NotoPet('Castor', 'rói o lápis até virar toquinho', _beaver,
      seconds: 2.2),
  'Quadro-negro': NotoPet('Lhama', 'risca um coração com giz', _llama,
      seconds: 2.4),
  'Carnaval': NotoPet('Pavão', 'abre o leque de penas', _peacock,
      seconds: 2.4),
  'Aniversário': NotoPet('Miquinho', 'sopra a língua de sogra', _monkey,
      seconds: 2),
  'Chá da Tarde': NotoPet('Pintinho', 'pula para fora da xícara', _teaChick,
      seconds: 2),
  'Tricô': NotoPet('Chinchila', 'tricota um cachecol', _chinchilla,
      seconds: 2.4),
  'Algodão-doce': NotoPet('Poodle', 'estufa e vira algodão-doce', _poodle,
      seconds: 2),
  'Cachoeira': NotoPet('Lontra', 'joga a pedrinha para o alto', _otter,
      seconds: 2),
  'Bambuzal': NotoPet('Panda-vermelho', 'sobe no bambu', _redPanda,
      seconds: 2.2),
  'Recife': NotoPet('Cavalo-marinho', 'dança e solta bolhas', _seahorse,
      floats: true, seconds: 2.2),
  'Eclipse': NotoPet('Mariposa', 'dá uma volta em torno do eclipse', _moth,
      floats: true, seconds: 2.4),
  'Meteoros': NotoPet('Gambá', 'apanha uma estrela cadente', _possum,
      seconds: 2.2),
  'Neblina': NotoPet('Garça', 'troca de pé e abre a asa', _heron,
      seconds: 2.2),
  'Museu': NotoPet('Gorila', 'faz a ronda com a lanterna', _gorilla,
      seconds: 2.6),
  'Feira Livre': NotoPet('Quati', 'pega a banana e disfarça', _coati,
      seconds: 2.4),
  'Castelo': NotoPet('Bode', 'levanta a bandeira do reino', _goat,
      seconds: 2.2),
  'Fliperama': NotoPet('Furão', 'bate o recorde na máquina', _ferret,
      seconds: 2.2),
  'TV de Tubo': NotoPet('Ornitorrinco', 'acerta a antena da tevê', _platypus,
      seconds: 2.4),
  'Circuito': NotoPet('Aranhinha', 'tece uma teia de circuito', _spider,
      seconds: 2.4),
  'Mármore': NotoPet('Cisne', 'abre as asas', _swan,
      seconds: 2.2),
  'Cortiça': NotoPet('Pica-pau', 'prega o bilhete no mural', _woodpecker,
      seconds: 2),
  'Jeans': NotoPet('Salsichinha', 'se estica todo', _dachshund,
      seconds: 2),
  'Lanternas': NotoPet('Carpa', 'salta do lago e acende a lanterna', _koi,
      seconds: 2),
  'Páscoa': NotoPet('Coelha', 'pinta um ovo', _lop,
      seconds: 2.4),
  'Ano Novo': NotoPet('Vaga-lume', 'acende a estrelinha', _firefly,
      floats: true, seconds: 2.4),
  'Pelúcia': NotoPet('Monstrinho de pelúcia', 'recebe um remendo de coração', _petPlush,
      seconds: 2.4),
  'Soninho': NotoPet('Arganaz', 'se enrola no cobertor e ronca', _petSleepy,
      seconds: 2.8),
  'Sushi': NotoPet('Lula', 'gira os hashis e pega um sushi', _petSushi,
      seconds: 2.4),
  'Pizzaria': NotoPet('Porquinho-da-índia', 'gira a massa no dedo', _petPizzeria,
      seconds: 2.2),
  'Melancia': NotoPet('Cutia', 'come a fatia e cospe as sementes', _petWatermelon,
      seconds: 2.2),
  'Chocolate': NotoPet('Alce', 'molha o morango no chocolate', _petChocolate,
      seconds: 2.4),
  'Hamburgueria': NotoPet('Buldogue', 'empilha o hambúrguer e abocanha', _petBurger,
      seconds: 2.4),
  'Churrasco': NotoPet('Quero-quero', 'abana a brasa com o leque', _petBarbecue,
      seconds: 2.2),
  'Caverna': NotoPet('Golem de pedra', 'encaixa um cristal no peito', _petCave,
      seconds: 2.6),
  'Horta': NotoPet('Javali', 'arranca uma cenoura gigante', _petVeggies,
      seconds: 2.2),
  'Colmeia': NotoPet('Tamanduá', 'lambe o mel do favo', _petHive,
      seconds: 2.4),
  'Tulipas': NotoPet('Borboleta', 'pousa de tulipa em tulipa', _petTulips,
      floats: true, seconds: 2.4),
  'Submarino': NotoPet('Baleia', 'esguicha e veste o periscópio', _petSubmarine,
      seconds: 2.4),
  'Navio Pirata': NotoPet('Gaivota', 'usa o tapa-olho e ergue o sabre', _petPirate,
      seconds: 2.2),
  'Atlântida': NotoPet('Arraia', 'passa planando com o tridente', _petAtlantis,
      floats: true, seconds: 2.6),
  'Iceberg': NotoPet('Narval', 'risca o gelo com o chifre', _petIceberg,
      seconds: 2.4),
  'Surfe': NotoPet('Golfinho', 'surfa e dá um giro', _petSurf,
      seconds: 2.2),
  'Furacão': NotoPet('Touro', 'gira junto com o vento', _petHurricane,
      seconds: 2),
  'Amanhecer': NotoPet('Bem-te-vi', 'canta para o sol subir', _petDawn,
      seconds: 2.2),
  'Pipas': NotoPet('Calopsita', 'empina a pipa e dá linha', _petKites,
      seconds: 2.4),
  'Marte': NotoPet('Escorpião', 'fura o chão e acha água', _petMars,
      seconds: 2.4),
  'Saturno': NotoPet('Água-viva', 'brinca de bambolê com o anel', _petSaturn,
      floats: true, seconds: 2.6),
  'Buraco Negro': NotoPet('Corvo', 'some no buraco e volta por outro', _petBlackHole,
      seconds: 2.6),
  'Constelações': NotoPet('Lince', 'liga as estrelas com a pata', _petConstellations,
      seconds: 2.6),
  'Microscópio': NotoPet('Tardígrado', 'se divide em dois e se junta', _petMicroscope,
      floats: true, seconds: 2.6),
  'Egito': NotoPet('Naja', 'dança ao som da flauta', _petEgypt,
      seconds: 2.4),
  'Veneza': NotoPet('Galgo', 'rema a gôndola', _petVenice,
      seconds: 2.4),
  'Grécia': NotoPet('Burrinho', 'carrega as flores e dá um coice', _petGreece,
      seconds: 2.2),
  'Rio de Janeiro': NotoPet('Mico-leão-dourado', 'toma água de coco', _petRio,
      seconds: 2.2),
  'Sertão': NotoPet('Calango', 'toca um forró na sanfona', _petSertao,
      seconds: 2.2),
  'Marrocos': NotoPet('Camelo', 'voa num tapete mágico', _petMorocco,
      seconds: 2.6),
  'Tóquio': NotoPet('Shiba', 'come um lámen fumegante', _petTokyo,
      seconds: 2.4),
  'Metrô': NotoPet('Minhoca', 'sai do túnel e acena', _petSubway,
      seconds: 2.2),
  'Aeroporto': NotoPet('Pelicano', 'guarda a mala no bico', _petAirport,
      seconds: 2.4),
  'Lavanderia': NotoPet('Marmota', 'gira dentro da máquina', _petLaundry,
      seconds: 2.4),
  'Fadas': NotoPet('Libélula', 'solta pó de fada no ar', _petFairies,
      floats: true, seconds: 2.4),
  'Magia': NotoPet('Grifo', 'gira a varinha e levita', _petMagic,
      seconds: 2.6),
  'Sereia': NotoPet('Estrela-do-mar', 'abre a concha e acha a pérola', _petMermaid,
      seconds: 2.4),
  'Ilhas Flutuantes': NotoPet('Fênix', 'renasce das próprias cinzas', _petSkyIslands,
      seconds: 2.6),
  'Labirinto': NotoPet('Minotauro', 'segue o novelo dourado', _petLabyrinth,
      seconds: 2.4),
  'Xadrez': NotoPet('Jaritataca', 'dá xeque-mate', _petChess,
      seconds: 2.4),
  'Baralho': NotoPet('Cacatua', 'embaralha em arco e tira um ás', _petCards,
      seconds: 2.4),
  'Basquete': NotoPet('Avestruz', 'enterra na cesta', _petBasketball,
      seconds: 2.2),
  'Skate': NotoPet('Grilo', 'voa num giro de prancha', _petSkate,
      seconds: 2),
  'Corrida': NotoPet('Guepardo', 'acelera e deixa poeira', _petRacing,
      seconds: 2),
  'Aquarela': NotoPet('Peixe-beta', 'muda de cor nadando na tinta', _petWatercolor,
      floats: true, seconds: 2.6),
  'Piano': NotoPet('Dálmata', 'toca uma escala com as patas', _petPiano,
      seconds: 2.4),
  'Rock': NotoPet('Lagosta', 'faz um solo de guitarra', _petRock,
      seconds: 2.2),
  'Vitral': NotoPet('Besouro', 'abre as asas de vidro', _petStainedGlass,
      seconds: 2.4),
  'Olaria': NotoPet('Vombate', 'molda um vaso no torno', _petPottery,
      seconds: 2.2),
  'Circo': NotoPet('Tigre', 'salta pelo aro de fitas', _petCircus,
      seconds: 2.2),
  'Synthwave': NotoPet('Pantera', 'baixa os óculos e dirige', _petRetrowave,
      seconds: 2.2),
  'Polaroid': NotoPet('Quokka', 'tira uma foto com você', _petPolaroid,
      seconds: 2.4),
  'Máquina de Escrever': NotoPet('Centopeia', 'datilografa com todas as mãos', _petTypewriter,
      seconds: 2.2),
  'Planta Técnica': NotoPet('João-de-barro', 'constrói a casinha de barro', _petBlueprint,
      seconds: 2.6),
  'Madeira': NotoPet('Cupim', 'rói e sai do outro lado', _petWood,
      seconds: 2.2),
  'Azulejo': NotoPet('Sardinha', 'pinta uma flor no azulejo', _petTiles,
      seconds: 2.4),
  'Breu': NotoPet('Sombra', 'vira fumaça e reaparece', _petPitch,
      floats: true, seconds: 2.6),
};

const _tau = math.pi * 2;
const _ink = Color(0xFF2B2430);
const _white = Color(0xFFFFFFFF);

/// Lápis dos pets: guarda o momento da animação e sabe fazer as partes
/// que todo bicho tem (olhos, boca, bochechas, contorno).
class PetPen {
  PetPen({
    required this.canvas,
    required this.time,
    required this.energy,
    required this.action,
    required this.sleep,
    required this.crisp,
  });

  final Canvas canvas;

  /// Tempo em segundos, só anda enquanto o pet está acordado.
  final double time;

  /// Escrita recente (0 a 1).
  final double energy;

  /// Brincadeira do tema: -1 parado, 0 a 1 do começo ao fim.
  final double action;

  /// Sono (0 acordado, 1 dormindo).
  final double sleep;

  /// Sem suavizar as bordas, para o estilo pixelado.
  final bool crisp;

  /// Enfeite da evolução, desenhado junto com a cabeça uma vez só.
  VoidCallback? crest;

  bool get playing => action >= 0;
  double get a => playing ? action : 0;

  /// Sobe e desce uma vez durante a brincadeira (0, 1, 0).
  double get hump => playing ? math.sin(action * math.pi) : 0;

  /// Sobe, fica no alto e desce: para poses que precisam segurar.
  double get hold => playing ? (hump * 1.8).clamp(0.0, 1.0) : 0;

  /// Objeto da brincadeira: sai de [rest] (onde fica parado) para [live] no
  /// começo e volta no fim, sem pular de um ponto para o outro.
  Offset toss(Offset rest, Offset live) {
    if (!playing) return rest;
    final k = (math.min(action, 1 - action) / .16).clamp(0.0, 1.0);
    return Offset.lerp(rest, live, Curves.easeInOut.transform(k))!;
  }

  /// Vai e vem suave, na velocidade [speed].
  double sway(double speed, [double phase = 0]) =>
      math.sin(time * speed + phase);

  bool get blinking => sleep > .5 || (time * .36 + .2) % 1 > .95;

  Paint fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = !crisp;

  Paint stroke(Color c, [double w = 1.4]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = crisp ? math.max(w, 1.6) : w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = !crisp;

  /// Desenha [body] girado e escalado em volta do ponto ([x], [y]).
  void around(
    double x,
    double y,
    VoidCallback body, {
    double angle = 0,
    double dx = 0,
    double dy = 0,
    double sx = 1,
    double sy = 1,
  }) {
    canvas.save();
    canvas.translate(x + dx, y + dy);
    canvas.rotate(angle);
    canvas.scale(sx, sy);
    canvas.translate(-x, -y);
    body();
    canvas.restore();
  }

  void shape(Path path, Color c, {Color? edge = _ink}) {
    canvas.drawPath(path, fill(c));
    if (edge != null) canvas.drawPath(path, stroke(edge));
  }

  void oval(double x, double y, double w, double h, Color c,
      {Color? edge = _ink, double angle = 0}) {
    final rect = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);
    canvas.drawOval(rect, fill(c));
    if (edge != null) canvas.drawOval(rect, stroke(edge));
    canvas.restore();
  }

  void box(double x, double y, double w, double h, double r, Color c,
      {Color? edge = _ink}) {
    final rect =
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    canvas.drawRRect(rect, fill(c));
    if (edge != null) canvas.drawRRect(rect, stroke(edge));
  }

  /// Forma fechada por pontos (x1, y1, x2, y2...).
  void poly(List<double> xy, Color c, {Color? edge = _ink}) {
    final path = Path()..moveTo(xy[0], xy[1]);
    for (var i = 2; i < xy.length; i += 2) {
      path.lineTo(xy[i], xy[i + 1]);
    }
    shape(path..close(), c, edge: edge);
  }

  void line(double x1, double y1, double x2, double y2, Color c,
          [double w = 1.4]) =>
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke(c, w));

  /// Curva grossa com contorno: rabos, trombas, pescoços e braços.
  void tube(Path path, Color c, double w) {
    canvas.drawPath(path, stroke(_ink, w + 2.6));
    canvas.drawPath(path, stroke(c, w));
  }

  /// Olho com brilho; pisca sozinho e fecha no sono.
  void eye(double x, double y, [double r = 2.3, Color c = _ink]) {
    if (blinking) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.4, height: r * 1.6),
        0,
        math.pi,
        false,
        stroke(c, 1.5),
      );
      return;
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r * 2.4),
      fill(c),
    );
    canvas.drawCircle(Offset(x + r * .35, y - r * .5), r * .42, fill(_white));
  }

  void eyes(double x1, double x2, double y, [double r = 2.3, Color c = _ink]) {
    eye(x1, y, r, c);
    eye(x2, y, r, c);
  }

  /// Boca: sorriso quieto, aberta quando a escrita anima ou na brincadeira.
  void mouth(double x, double y, [double w = 6, Color c = _ink]) {
    if (sleep < .5 && (energy > .35 || playing)) {
      final path = Path()
        ..moveTo(x - w / 2, y)
        ..quadraticBezierTo(x, y + w * 1.1, x + w / 2, y)
        ..close();
      canvas.drawPath(path, fill(c));
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(x, y + w * .38), width: w * .42, height: w * .2),
        fill(const Color(0xFFFF8A9A)),
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: w, height: w * .7),
        .1 * math.pi,
        .8 * math.pi,
        false,
        stroke(c, 1.4),
      );
    }
  }

  void cheeks(double x1, double x2, double y, Color c) {
    for (final x in [x1, x2]) {
      oval(x, y, 5, 3, c.withValues(alpha: .6), edge: null);
    }
  }

  /// Corpo sentado de frente: tronco, barriga e pés.
  void torso(Color c, Color belly, {double w = 23}) {
    oval(32, 48, w, 20, c);
    oval(32, 50, w * .58, 13, belly, edge: null);
    oval(25.5, 57, 9, 5, c);
    oval(38.5, 57, 9, 5, c);
  }

  /// Bracinho preso no ombro ([x], [y]); [angle] 0 aponta para baixo e
  /// valores positivos levantam a mão para fora, do lado em que ela está.
  void arm(double x, double y, double angle, Color c, [double len = 10]) {
    final side = x < 32 ? 1.0 : -1.0;
    around(x, y, () => oval(x, y + len * .4, 5.5, len, c), angle: angle * side);
  }

  /// Cabeça que acompanha o corpo: tomba um pouco e cai no sono.
  void head(VoidCallback body, {double angle = 0, double dy = 0}) => around(
        32,
        40,
        () {
          body();
          final draw = crest;
          crest = null;
          draw?.call();
        },
        angle: angle + sway(1.5) * .04 + sway(9) * .03 * energy,
        dy: dy + sleep * 2,
      );

  void star(double x, double y, double r, Color c,
      {int points = 5, double angle = 0, Color? edge}) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final k = i.isEven ? r : r * .45;
      final v = angle - math.pi / 2 + i * math.pi / points;
      final at = Offset(x + math.cos(v) * k, y + math.sin(v) * k);
      i == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    shape(path..close(), c, edge: edge);
  }

  void leaf(double x, double y, double s, Color c, {double angle = 0}) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);
    canvas.scale(s);
    shape(
      Path()
        ..moveTo(-6, 0)
        ..quadraticBezierTo(0, -6, 6, 0)
        ..quadraticBezierTo(0, 6, -6, 0),
      c,
    );
    line(-6, 0, 3, 0, _ink.withValues(alpha: .5), 1);
    canvas.restore();
  }

  void ring(double x, double y, double r, Color c, [double w = 1.4]) =>
      canvas.drawCircle(Offset(x, y), r, stroke(c, w));

  void bubble(double x, double y, double r) {
    oval(x, y, r * 2, r * 2, const Color(0x66BFEFFF),
        edge: const Color(0xFF8EDBFF));
    oval(x - r * .35, y - r * .35, r * .55, r * .55, _white, edge: null);
  }
}

/// Pinta o pet inteiro: sombra no chão, pulo, respiração, desenho e sono.
void paintPet(
  Canvas canvas,
  Size size, {
  required NotoPet pet,
  required bool pixel,
  required double time,
  required double energy,
  required double bounce,
  required double action,
  required double sleep,
  required bool dark,
  PetForm? form,
}) {
  final crisp = pixel || pet.alwaysPixel;
  if (!crisp) {
    canvas.save();
    canvas.scale(size.width / 64);
    _paintScene(canvas, pet, time, energy, bounce, action, sleep, dark, false, form);
    canvas.restore();
    return;
  }
  // Pixelado: o mesmo desenho sai pequeno e é ampliado sem suavizar. Cada
  // pixel do desenho ocupa um número inteiro de pixels da tela; sem isso uns
  // saem maiores que os outros e o contorno parece serrilhado.
  final ratio = ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio;
  final (cells, side) = pixelGrid(size.width, ratio ?? 1);
  // Sobra em volta para rabos, penas e brilhos que passam da moldura.
  final margin = cells ~/ 5;
  final full = cells + margin * 2;
  final area = Rect.fromLTWH(0, 0, full.toDouble(), full.toDouble());
  final recorder = ui.PictureRecorder();
  final small = Canvas(recorder);
  void scene(bool crisp) {
    small.save();
    small.translate(margin.toDouble(), margin.toDouble());
    small.scale(cells / 64 * size.width / side);
    _paintScene(small, pet, time, energy, bounce, action, sleep, dark, crisp, form);
    small.restore();
  }

  // A primeira passada dá a silhueta de borda firme. A segunda, suavizada,
  // só pinta dentro dela: olhos, boca e contorno ficam redondos.
  scene(true);
  small.saveLayer(area, Paint()..blendMode = BlendMode.srcATop);
  scene(false);
  small.restore();
  final picture = recorder.endRecording();
  final image = picture.toImageSync(full, full);
  canvas.drawImageRect(
    image,
    area,
    Rect.fromLTWH(0, 0, side, side).inflate(side * margin / cells),
    Paint()..filterQuality = FilterQuality.none,
  );
  image.dispose();
  picture.dispose();
}

/// Grade do pet pixelado para um desenho de [width]: quantos pixels ele tem
/// de lado e o tamanho final, sempre múltiplo inteiro dos pixels da tela.
(int, double) pixelGrid(double width, double ratio) {
  final screen = math.max(1.0, width * ratio);
  final block = math.max(2, (screen / 72).round());
  final cells = math.max(1, (screen / block).ceil());
  return (cells, cells * block / ratio);
}

void _paintScene(Canvas canvas, NotoPet pet, double time, double energy,
    double bounce, double action, double sleep, bool dark, bool crisp,
    PetForm? form) {
  final p = PetPen(
    canvas: canvas,
    time: time,
    energy: energy,
    action: action,
    sleep: sleep,
    crisp: crisp,
  );
  final jump = math.sin((1 - bounce) * math.pi) * 5;
  final float = pet.floats ? (p.sway(2.2) * 1.8 - 2) * (1 - sleep) : 0.0;
  final lift = (bounce > 0 ? jump : 0) - float;
  p.oval(32, 59, 30 - lift.clamp(0, 12) * .9, 4.5,
      Colors.black.withValues(alpha: dark ? .38 : .16),
      edge: null);
  // Respira parado; estica no pulo e amassa quando volta ao chão.
  final squash = p.sway(2.4) * .014 * (1 + energy) +
      (bounce > 0 ? math.cos((1 - bounce) * _tau) * -.05 * bounce : 0);
  final stage = form?.stage ?? 0;
  // Cada forma é um tiquinho maior que a anterior.
  final grow = 1 + stage * .03;
  if (stage >= 3) _paintAura(p, form!);
  p.around(32, 58, () {
    if (stage >= 2) _paintWings(p, form!);
    if (stage >= 1 && form!.headed) p.crest = () => _paintCrest(p, form);
    pet.draw(p);
    if (stage >= 1 && !form!.headed) _paintCrest(p, form);
  }, dy: -lift, sx: (1 - squash) * grow, sy: (1 + squash) * grow);
  if (stage >= 2) _paintSparks(p, form!);
  if (sleep > .5) {
    final show = ((sleep - .5) * 2).clamp(0.0, 1.0);
    for (final (x, y, s) in [(47.0, 15.0, 5.0), (54.0, 7.0, 3.6)]) {
      final c = (dark ? _white : _ink).withValues(alpha: show * .75);
      p.line(x, y, x + s, y, c, 1.3);
      p.line(x + s, y, x, y + s, c, 1.3);
      p.line(x, y + s, x + s, y + s, c, 1.3);
    }
  }
}

// ---------------------------------------------------------------------
// Os pets, na ordem das skins.
// ---------------------------------------------------------------------

/// Padrão: gatinho roxo com novelo de lã.
void _cat(PetPen p) {
  const fur = Color(0xFF9C86FF), light = Color(0xFFEDE7FF);
  const pink = Color(0xFFFF9EC4), yarn = Color(0xFFFFC857);
  final wag = p.sway(2.4) * 4 + p.sway(8) * 3 * p.energy;
  p.tube(
    Path()
      ..moveTo(23, 54)
      ..cubicTo(8, 56, 8 + wag, 44, 12 + wag, 35),
    fur,
    4,
  );
  p.torso(fur, light);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 13, 27, 32 + s * 12.5, 11, 32 + s * 3, 18], fur);
      p.poly([32 + s * 11, 22, 32 + s * 11, 15, 32 + s * 6, 18.5], pink,
          edge: null);
    }
    p.oval(32, 28, 29, 23, fur);
    p.oval(32, 33, 13, 8, light, edge: null);
    p.eyes(25, 39, 28);
    p.poly([30.4, 31, 33.6, 31, 32, 33], pink, edge: null);
    p.mouth(32, 34, 5);
    for (final s in [-1.0, 1.0]) {
      p.line(32 + s * 11, 31, 32 + s * 18, 30, light, 1);
      p.line(32 + s * 11, 33, 32 + s * 18, 34.5, light, 1);
    }
  });
  // O novelo rola para longe e volta; a pata acompanha.
  final roll = p.hump * 8;
  final x = 48 + roll, spin = roll / 6;
  p.canvas.drawPath(
    Path()
      ..moveTo(40, 58)
      ..quadraticBezierTo(44, 55, x - 4, 57),
    p.stroke(yarn),
  );
  p.arm(40, 45, .5 + p.hump * .8 + math.sin(p.a * _tau * 2).abs() * .3, fur);
  p.around(x, 53, () {
    p.oval(x, 53, 11, 11, yarn);
    p.line(x - 4, 51, x + 3, 56, const Color(0xFFD9962B), 1.1);
    p.line(x - 2, 49, x + 4, 53, const Color(0xFFD9962B), 1.1);
  }, angle: spin);
  p.arm(24, 45, .2, fur);
}

/// Pixelada: coelhinho que pula um bloco.
void _bunny(PetPen p) {
  const fur = Color(0xFFF4F7FF), pink = Color(0xFFFF7AB8);
  const cyan = Color(0xFF00E5FF);
  // O bloco passa por baixo, da direita para a esquerda.
  final bx = p.playing ? 66 - p.a * 72 : 52.0;
  p.box(bx - 5, 48, 10, 10, 0, cyan);
  p.box(bx - 2, 51, 4, 4, 0, const Color(0xFF007C91), edge: null);
  p.around(
    32,
    58,
    () {
      p.oval(20, 52, 7, 7, fur);
      p.torso(fur, const Color(0xFFDDE6FF), w: 21);
      p.arm(24, 44, .3 + p.hump, fur, 8);
      p.arm(40, 44, .3 + p.hump, fur, 8);
      p.head(() {
        for (final s in [-1.0, 1.0]) {
          final flop = p.sway(2, s) * .08 + p.hump * .35 + p.sleep * .5;
          p.around(32 + s * 6, 22, () {
            p.oval(32 + s * 6, 12, 7.5, 20, fur);
            p.oval(32 + s * 6, 13, 3, 13, pink, edge: null);
          }, angle: s * (.12 + flop));
        }
        p.oval(32, 30, 25, 20, fur);
        p.eyes(26, 38, 29, 2.4);
        p.oval(32, 32.5, 3.4, 2.4, pink, edge: null);
        p.mouth(32, 34.5, 4.5);
        p.cheeks(22.5, 41.5, 34, pink);
      });
    },
    dy: -p.hump * 12,
    dx: -7 + (p.playing ? p.hump * 3 : 0),
    sx: .82,
    sy: .82,
  );
}

/// Game Boy: pintinho nos quatro verdes da tela antiga.
void _chick(PetPen p) {
  const g0 = Color(0xFFCFE36A), g1 = Color(0xFF8BAC0F);
  const g2 = Color(0xFF306230), g3 = Color(0xFF0F380F);
  // Duas bicadas no milho por brincadeira.
  final peck = p.playing ? math.sin(p.a * _tau).abs() : 0.0;
  final eaten = p.a > .75 ? 0 : (p.a > .25 ? 1 : 2);
  for (var i = 0; i < eaten; i++) {
    p.box(49 + i * 6, 54, 4, 4, 0, g2, edge: g3);
  }
  p.line(27, 52, 27, 58, g3, 2);
  p.line(35, 52, 35, 58, g3, 2);
  p.line(27, 58, 31, 58, g3, 2);
  p.line(35, 58, 39, 58, g3, 2);
  p.around(31, 50, () {
    p.poly([14, 36, 8, 30, 10, 41], g1, edge: g3);
    p.oval(31, 37, 33, 31, g0, edge: g3);
    p.around(22, 38, () => p.oval(20, 41, 13, 10, g1, edge: g3),
        angle: p.sway(3) * .12 + p.energy * p.sway(18) * .4);
    p.line(33, 22, 31, 16, g3, 2);
    p.line(34, 22, 37, 17, g3, 2);
    p.poly([46, 32, 55, 35.5, 46, 39], g2, edge: g3);
    p.eye(39, 32, 2.8, g3);
    p.oval(35, 40, 5, 3, g1, edge: null);
  }, angle: peck * .62, dx: peck * 3);
}

/// Terminal: robozinho com a tela no rosto.
void _robot(PetPen p) {
  const steel = Color(0xFF1E3A26), edge = Color(0xFF33FF66);
  const glow = Color(0xFF33FF66), screen = Color(0xFF001A06);
  p.line(32, 15, 32, 9, edge, 1.6);
  final lit = p.playing || p.sway(4) > 0;
  p.oval(32, 7.5, 5, 5, lit ? glow : steel, edge: edge);
  p.box(22, 41, 20, 14, 3, steel, edge: edge);
  // Luzes do peito correm enquanto o comando roda.
  for (var i = 0; i < 3; i++) {
    final on = p.playing ? (p.a * 9).floor() % 3 == i : i == 0;
    p.oval(27 + i * 5, 48, 2.8, 2.8, on ? glow : const Color(0xFF145214),
        edge: null);
  }
  p.box(23, 54, 7, 4, 1, steel, edge: edge);
  p.box(34, 54, 7, 4, 1, steel, edge: edge);
  final wave = p.hold * 1.6 + p.sway(14) * .25 * p.hump;
  for (final s in [-1.0, 1.0]) {
    p.around(32 + s * 11, 44, () {
      p.box(32 + s * 13 - 2, 43, 4, 10, 2, steel, edge: edge);
    }, angle: -s * (.15 + wave + p.energy * .3));
  }
  p.head(() {
    p.box(15, 16, 34, 24, 5, steel, edge: edge);
    p.box(18.5, 19.5, 27, 17, 3, screen, edge: null);
    if (p.playing) {
      // Linhas do comando aparecendo, uma a uma.
      const lengths = [14.0, 9.0, 18.0];
      for (var i = 0; i < 3; i++) {
        final show = ((p.a * 4 - i).clamp(0.0, 1.0)) * lengths[i];
        final y = 23.5 + i * 4.6;
        if (p.a * 4 > i) {
          p.line(21, y, 22, y, const Color(0xFFB6FFC8), 1.6);
          p.line(25, y, 25 + show, y, glow, 1.6);
        }
      }
    } else {
      p.eyes(26, 38, 27, 2.4, glow);
      if (p.sleep < .5 && (p.energy > .2 || p.sway(6) > 0)) {
        p.box(29, 32, 6, 2, 0, glow, edge: null);
      }
    }
  });
}

/// Neon: camaleão que troca de cor.
void _chameleon(PetPen p) {
  // Uma volta inteira nas cores fecha na cor em que começou.
  final hue = (315 + p.a * 360) % 360;
  final skin = HSLColor.fromAHSL(1, hue, 1, .62).toColor();
  final spot = HSLColor.fromAHSL(1, (hue + 130) % 360, 1, .66).toColor();
  p.line(6, 57, 58, 57, const Color(0xFF7E2A8F), 4);
  p.line(6, 56, 58, 56, const Color(0xFF00F0FF), 1.2);
  // Rabo enrolado, que desenrola um pouco na brincadeira.
  final tail = Path();
  for (var i = 0; i <= 26; i++) {
    final k = i / 26;
    final v = math.pi * .5 + k * (_tau * 1.35 - p.hump * 1.6);
    final r = 9 * (1 - k * .8);
    final x = 13 - math.cos(v) * r * .9 + (1 - k) * 2, y = 43 + math.sin(v) * r;
    i == 0 ? tail.moveTo(x, y) : tail.lineTo(x, y);
  }
  p.tube(tail, skin, 3.2);
  for (final x in [23.0, 36.0]) {
    p.tube(
      Path()
        ..moveTo(x, 47)
        ..lineTo(x - 2, 52)
        ..lineTo(x + 1, 55),
      skin,
      3,
    );
  }
  p.shape(
    Path()
      ..moveTo(13, 51)
      ..cubicTo(14, 30, 36, 28, 43, 40)
      ..cubicTo(43, 51, 28, 53, 13, 51),
    skin,
  );
  for (final (x, y) in [(21.0, 43.0), (28.0, 38.5), (29.0, 46.0)]) {
    p.oval(x, y, 4, 4, spot, edge: null);
  }
  p.around(40, 40, () {
    p.shape(
      Path()
        ..moveTo(36, 45)
        ..quadraticBezierTo(33, 26, 41, 21)
        ..quadraticBezierTo(55, 28, 57, 38)
        ..quadraticBezierTo(50, 47, 36, 45),
      skin,
    );
    p.line(48, 41.5, 56, 39, _ink);
    // O olho saltado gira para todo lado.
    p.oval(45, 32, 11, 11, spot);
    if (p.blinking) {
      p.line(41, 32, 49, 32, _ink, 1.6);
    } else {
      final look = p.time * 1.3 + p.a * _tau;
      p.oval(
          45 + math.cos(look) * 1.8, 32 + math.sin(look) * 1.8, 4.6, 4.6, _ink,
          edge: null);
    }
  }, angle: p.sway(1.6) * .05 - p.hump * .12);
}

/// Brutalista: rinoceronte que bate o pé e treme o chão.
void _rhino(PetPen p) {
  const hide = Color(0xFFB9BEC8), dark = Color(0xFF8D93A1);
  const red = Color(0xFFFF4B2E), black = Color(0xFF111111);
  // Levanta devagar e bate de uma vez, duas vezes.
  final beat = p.playing ? (p.a * 2) % 1 : 0.0;
  final lift = beat < .7 ? beat / .7 : 1 - (beat - .7) / .1;
  final foot = p.playing ? lift.clamp(0.0, 1.0) * 9 : 0.0;
  if (p.playing && beat > .8) {
    final k = (beat - .8) / .2;
    for (final s in [-1.0, 1.0]) {
      p.line(41 + s * (9 + k * 6), 56, 41 + s * (12 + k * 9), 52 - k * 3, red,
          2.4);
    }
  }
  p.box(14, 47, 8, 11, 1, dark, edge: black);
  p.box(24, 47, 8, 11, 1, dark, edge: black);
  p.line(9, 38, 6, 45 + p.sway(3) * 2, black, 2.4);
  p.box(9, 27, 34, 24, 7, hide, edge: black);
  p.box(37, 46 - foot, 8, 12, 1, hide, edge: black);
  p.head(() {
    p.poly([30, 24, 30, 14, 38, 21], hide, edge: black);
    p.poly([42, 21, 46, 13, 48, 24], hide, edge: black);
    p.box(29, 20, 28, 22, 6, hide, edge: black);
    p.poly([48, 23, 59, 9, 57, 27], red, edge: black);
    p.eye(40, 29, 2.4, black);
    p.oval(53, 34, 2.4, 2.4, black, edge: null);
    p.line(45, 38.5, 54, 38.5, black, 2);
  }, angle: -foot * .012);
}

/// Caderno: ratinho com lápis.
void _mouse(PetPen p) {
  const fur = Color(0xFFC9BBAE), ear = Color(0xFFFFB3B8);
  const blue = Color(0xFF2979FF);
  p.tube(
    Path()
      ..moveTo(22, 55)
      ..cubicTo(8, 60, 6, 48 + p.sway(2.6) * 3, 10, 41 + p.sway(2.6) * 2),
    ear,
    1.8,
  );
  p.torso(fur, const Color(0xFFF7EFE6), w: 21);
  p.arm(24, 45, .3, fur, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 12, 19 + p.sway(5, s) * .4, 14, 14, fur);
      p.oval(32 + s * 12, 19.4, 8.5, 8.5, ear, edge: null);
    }
    p.oval(32, 30, 24, 20, fur);
    p.eyes(26.5, 37.5, 29);
    p.oval(32, 33.4, 4, 3, const Color(0xFFFF7D89), edge: null);
    p.mouth(32, 35.5, 4);
    p.cheeks(23, 41, 34, ear);
  }, angle: p.hump * .1);
  // O rabisco cresce junto com o lápis e some no fim.
  Offset at(double k) =>
      Offset(43 + k * 17, 52 + math.sin(k * _tau * 2.5) * 3.4);
  final k = (p.a * 1.35).clamp(0.0, 1.0);
  final fade = ((1 - p.a) * 5).clamp(0.0, 1.0);
  if (p.playing) {
    final trace = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 30; i++) {
      trace.lineTo(at(k * i / 30).dx, at(k * i / 30).dy);
    }
    p.canvas.drawPath(trace, p.stroke(blue.withValues(alpha: fade), 1.8));
  }
  final back = p.a > .75 ? 1 - (p.a - .75) / .25 : 1.0;
  final tip = p.playing ? at(k * back) : Offset(44 + p.sway(2), 51);
  p.tube(
    Path()
      ..moveTo(39, 45)
      ..lineTo(tip.dx - 1 + 3, tip.dy - 6),
    fur,
    3.4,
  );
  p.around(tip.dx, tip.dy, () {
    p.box(tip.dx - 2, tip.dy - 19, 4, 14, .5, const Color(0xFFFFC533));
    p.box(tip.dx - 2, tip.dy - 21.5, 4, 3, 1, const Color(0xFFFF7D89));
    p.poly([tip.dx - 2, tip.dy - 5, tip.dx + 2, tip.dy - 5, tip.dx, tip.dy],
        const Color(0xFFF3D9B1));
  }, angle: .45);
}

/// Bolha: baiacu que incha.
void _puffer(PetPen p) {
  const skin = Color(0xFFFFD166), belly = Color(0xFFFFF6DC);
  const fin = Color(0xFFFF9F5A);
  final puff = p.hold;
  for (var i = 0; i < 3; i++) {
    final k = (p.time * .35 + i / 3) % 1;
    p.bubble(54 + math.sin(k * 6 + i) * 3, 46 - k * 38, 1.6 + i * .7);
  }
  final r = 13.5 + puff * 7;
  final flap = p.sway(7) * .3;
  p.around(32 - r * .9, 36, () {
    p.poly([33 - r, 36, 23 - r, 29, 24 - r, 43], fin);
  }, angle: flap * .6);
  // Espinhos crescem quando ele incha.
  for (var i = 0; i < 14; i++) {
    final v = i * _tau / 14;
    final c = math.cos(v), s = math.sin(v);
    final o = r + 1.5 + puff * 4;
    p.poly([
      32 + c * o, 36 + s * o, //
      32 + math.cos(v + .16) * (r - 1), 36 + math.sin(v + .16) * (r - 1),
      32 + math.cos(v - .16) * (r - 1), 36 + math.sin(v - .16) * (r - 1),
    ], fin);
  }
  p.oval(32, 36, r * 2, r * 2, skin);
  p.oval(33, 36 + r * .45, r * 1.45, r * .95, belly, edge: null);
  p.around(26, 40, () => p.oval(23, 41, 9, 6, fin), angle: flap);
  final spread = 6 + puff * 2;
  p.eyes(36 - spread, 36 + spread, 32, 2.8 + puff * .5);
  p.cheeks(35 - spread * 1.3, 37 + spread * 1.3, 38, const Color(0xFFFF8FA3));
  p.oval(36, 39, 4.5, 3.2 + puff * 2, const Color(0xFFD95F4B));
}

/// Oceano: polvinho malabarista.
void _octopus(PetPen p) {
  const skin = Color(0xFFFF8FA8), dark = Color(0xFFE0607F);
  for (var i = 0; i < 6; i++) {
    final x = 18 + i * 5.6;
    final w = p.sway(3 + p.energy * 2, i * .9) * 3;
    p.tube(
      Path()
        ..moveTo(x, 42)
        ..cubicTo(x + w, 48, x - w * 1.2, 52, x + w + (i - 2.5) * 1.6, 57),
      i.isEven ? skin : dark,
      4,
    );
  }
  // Dois braços de cima sobem para o malabarismo.
  final up = p.hold;
  for (final s in [-1.0, 1.0]) {
    final wave = p.sway(9, s) * 2 * up;
    p.tube(
      Path()
        ..moveTo(32 + s * 13, 38)
        ..quadraticBezierTo(
            32 + s * 24, 40 - up * 6, 32 + s * 24, 46 - up * 20 + wave),
      skin,
      4,
    );
  }
  p.head(() {
    p.shape(
      Path()
        ..moveTo(16, 42)
        ..cubicTo(8, 12, 56, 12, 48, 42)
        ..quadraticBezierTo(32, 48, 16, 42),
      skin,
    );
    p.oval(23, 23, 5, 3.6, const Color(0xFFFFC3D0), edge: null, angle: -.5);
    p.eyes(25.5, 38.5, 33, 2.7);
    p.mouth(32, 37.5, 5.5);
    p.cheeks(20.5, 43.5, 38.5, dark);
  });
  if (p.playing) {
    for (var i = 0; i < 3; i++) {
      final v = math.pi + (p.a * 2 + i / 3) % 1 * math.pi;
      p.bubble(32 + math.cos(v) * 23, 25 + math.sin(v) * 17, 3.6 * up);
    }
  } else {
    final k = (p.time * .3) % 1;
    p.bubble(52 + p.sway(3) * 2, 34 - k * 26, 2.6);
  }
}

/// Pôr do Sol: flamingo numa perna só, com o sol atrás.
void _flamingo(PetPen p) {
  const pink = Color(0xFFFF7FA5), deep = Color(0xFFE84F80);
  const sun = Color(0xFFFFB300);
  final open = p.hold;
  for (var i = 0; i < 10; i++) {
    final v = i * _tau / 10 + p.time * .25;
    p.line(
        34 + math.cos(v) * 20,
        28 + math.sin(v) * 20,
        34 + math.cos(v) * (22 + open * 4),
        28 + math.sin(v) * (22 + open * 4),
        sun,
        2);
  }
  p.oval(34, 28, 35, 35, sun.withValues(alpha: .85), edge: null);
  p.line(30, 46, 30, 58, deep, 2.2);
  p.line(30, 58, 35, 58, deep, 2.2);
  p.line(34, 46, 40, 50, deep, 2.2);
  p.line(40, 50, 31, 52, deep, 2.2);
  p.around(30, 50, () {
    p.poly([15, 36, 9, 33, 12, 42], deep);
    p.oval(27, 39, 28, 17, pink);
    p.tube(
      Path()
        ..moveTo(38, 38)
        ..cubicTo(52, 36, 36, 24, 44, 16),
      pink,
      4.6,
    );
    p.oval(46, 14, 12, 10.5, pink);
    p.shape(
      Path()
        ..moveTo(51, 11)
        ..quadraticBezierTo(60, 13, 56, 22)
        ..quadraticBezierTo(54, 17, 50, 17)
        ..close(),
      const Color(0xFFFFF1E0),
    );
    p.poly([57.5, 16, 56, 22, 54, 17.5], _ink, edge: null);
    p.eye(47, 13, 1.7);
    // Asa: descansa no corpo e abre para cima.
    p.around(32, 37, () {
      p.shape(
        Path()
          ..moveTo(33, 34)
          ..cubicTo(26, 30, 14, 34, 11, 42)
          ..cubicTo(20, 46, 32, 44, 33, 34),
        deep,
      );
    }, angle: open * 1.25 + p.sway(14) * .15 * open, sx: 1 + open * .15);
  }, angle: p.sway(1.4) * .04);
}

/// Floresta: raposinha com folha.
void _fox(PetPen p) {
  const fur = Color(0xFFFF8A3D), white = Color(0xFFFFF4E6);
  const sock = Color(0xFF5B2E1A);
  p.around(40, 54, () {
    p.shape(
      Path()
        ..moveTo(38, 55)
        ..cubicTo(56, 60, 64, 44, 54, 30)
        ..cubicTo(50, 40, 44, 42, 38, 48),
      fur,
    );
    p.shape(
      Path()
        ..moveTo(54, 30)
        ..cubicTo(60, 38, 59, 42, 57, 44)
        ..quadraticBezierTo(52, 43, 50, 38)
        ..quadraticBezierTo(53, 35, 54, 30),
      white,
    );
  }, angle: p.sway(2.4) * .09 + p.sway(10) * .1 * p.energy);
  p.torso(fur, white);
  p.oval(25.5, 57, 9, 5, sock);
  p.oval(38.5, 57, 9, 5, sock);
  p.arm(24, 45, .2 + p.hump * .9, sock, 9);
  p.arm(40, 45, .2 + p.hump * .9, sock, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 14, 27, 32 + s * 14, 9, 32 + s * 3, 19], fur);
      p.poly([32 + s * 12, 20, 32 + s * 12, 13, 32 + s * 7, 18], sock,
          edge: null);
    }
    p.shape(
      Path()
        ..moveTo(16, 26)
        ..quadraticBezierTo(32, 12, 48, 26)
        ..quadraticBezierTo(44, 36, 32, 40)
        ..quadraticBezierTo(20, 36, 16, 26),
      fur,
    );
    for (final s in [-1.0, 1.0]) {
      p.shape(
        Path()
          ..moveTo(32 + s * 15, 27)
          ..quadraticBezierTo(32 + s * 5, 29, 32, 34)
          ..lineTo(32, 39.4)
          ..quadraticBezierTo(32 + s * 11, 35.5, 32 + s * 15, 27),
        white,
        edge: null,
      );
    }
    p.eyes(25.5, 38.5, 27);
    p.oval(32, 34.5, 4.6, 3.4, _ink, edge: null);
  }, angle: p.hump * .06, dy: p.hump * -2);
  // A folha cai em zigue-zague e pousa no focinho.
  const green = Color(0xFF86EFAC);
  if (p.playing) {
    final k = (p.a * 1.4).clamp(0.0, 1.0);
    final at = p.toss(
      const Offset(44, 14),
      Offset(32 + math.sin(k * _tau * 1.5) * 13 * (1 - k), 4 + k * 25),
    );
    p.leaf(at.dx, at.dy, 1.1, green, angle: math.sin(k * _tau * 1.5) * .8);
  } else {
    p.leaf(44, 14 + p.sway(2) * .6, .9, green, angle: -.5 + p.sway(2) * .1);
  }
}

/// Espaço: ETzinho no disco voador.
void _alien(PetPen p) {
  const skin = Color(0xFF9DF07C), hull = Color(0xFFB9C3E8);
  const lilac = Color(0xFF8B9CFF), gold = Color(0xFFFFE27A);
  final beam = p.hold;
  if (beam > 0) {
    p.poly([
      25,
      44,
      39,
      44,
      32 + 15 * beam,
      60,
      32 - 15 * beam,
      60
    ], gold.withValues(alpha: .38 * beam), edge: null);
    p.star(32, 57 - p.a * 13, 5 * (1 - p.a * .45) * beam, gold,
        angle: p.a * _tau, edge: _ink);
  } else {
    p.star(9 + p.sway(1.2), 16, 3, gold, angle: p.sway(1));
    p.star(56, 24 + p.sway(1.5), 2.3, gold, angle: p.sway(1.3));
  }
  p.around(32, 38, () {
    p.line(26, 14, 22, 7, skin, 1.8);
    p.line(38, 14, 42, 7, skin, 1.8);
    p.oval(22, 6.5 + p.sway(5) * .6, 4, 4, gold);
    p.oval(42, 6.5 - p.sway(5) * .6, 4, 4, gold);
    p.oval(32, 22, 23, 21, skin);
    p.oval(32, 35, 12, 12, skin);
    for (final s in [-1.0, 1.0]) {
      if (p.blinking) {
        p.line(32 + s * 3, 23, 32 + s * 8, 22, _ink, 1.6);
      } else {
        p.oval(32 + s * 5.4, 22, 6, 8.5, _ink, edge: null, angle: s * .35);
        p.oval(32 + s * 5.4 + 1, 20, 2, 2.4, _white, edge: null);
      }
    }
    p.mouth(32, 28, 4);
    p.shape(
      Path()
        ..addArc(const Rect.fromLTWH(17, 9, 30, 52), math.pi, math.pi)
        ..close(),
      const Color(0x338BD5FF),
      edge: const Color(0xAACFE6FF),
    );
    p.oval(32, 39, 48, 13, hull);
    p.oval(32, 36.5, 31, 6, lilac);
    for (var i = 0; i < 5; i++) {
      final on = ((p.time * 4).floor() + i) % 3 == 0;
      p.oval(14 + i * 9, 40.5 + (2 - (i - 2).abs()) * 1.1, 3.4, 3.4,
          on ? gold : const Color(0xFF5666B8));
    }
  }, angle: p.sway(1.8) * .07);
}

/// Noite Estrelada: corujinha que acompanha a estrela com a cabeça.
void _owl(PetPen p) {
  const feather = Color(0xFF7A6BD1), light = Color(0xFFE4DEFF);
  const gold = Color(0xFFFFD23E);
  final turn = p.playing ? math.sin(p.a * _tau) : p.sway(.9) * .12;
  p.line(8, 57, 56, 57, const Color(0xFF6B4A35), 4);
  p.oval(32, 45, 27, 25, feather);
  p.oval(32, 47, 16, 18, light, edge: null);
  for (final (x, y) in [(28.0, 43.0), (36.0, 43.0), (32.0, 48.0)]) {
    p.canvas.drawArc(Rect.fromCenter(center: Offset(x, y), width: 5, height: 4),
        0, math.pi, false, p.stroke(feather, 1.3));
  }
  final flap = p.hump * .9 + p.energy * p.sway(16).abs() * .5;
  for (final s in [-1.0, 1.0]) {
    p.around(32 + s * 12, 37, () {
      p.oval(32 + s * 14, 45, 8, 18, const Color(0xFF5B4DB0));
    }, angle: -s * flap);
    p.oval(32 + s * 5, 56.5, 6, 4, gold);
  }
  p.around(32, 34, () {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 13, 20, 32 + s * 14, 9, 32 + s * 5, 14], feather);
    }
    p.oval(32, 24, 31, 23, feather);
    // Rosto escorrega para o lado: parece girar a cabeça.
    final x = 32 + turn * 5;
    for (final s in [-1.0, 1.0]) {
      p.oval(x + s * 6.6, 24, 13, 13, light);
      if (p.blinking) {
        p.line(x + s * 6.6 - 3, 24.5, x + s * 6.6 + 3, 24.5, _ink, 1.6);
      } else {
        p.oval(x + s * 6.6 + turn * 1.5, 24, 8, 8, gold, edge: null);
        p.oval(x + s * 6.6 + turn * 2, 24, 4.6, 5, _ink, edge: null);
        p.oval(x + s * 6.6 + turn * 2 + 1, 22.8, 1.6, 1.6, _white, edge: null);
      }
    }
    p.poly([x - 2.4, 27, x + 2.4, 27, x, 32], const Color(0xFFFF9F43));
  }, angle: turn * .28, dy: p.sleep * 2);
  if (p.playing) {
    final v = -math.pi / 2 + math.sin(p.a * _tau) * 1.15;
    final at = p.toss(
      const Offset(54, 12),
      Offset(32 + math.cos(v) * 27, 33 + math.sin(v) * 28),
    );
    p.star(at.dx, at.dy, 3.2 + p.hold * 1.3, gold,
        angle: p.a * _tau, edge: _ink);
  } else {
    p.star(54, 12 + p.sway(1.8), 3.2, gold, angle: p.sway(1.2) * .3);
  }
}

/// Meia-noite: morceguinho acrobata.
void _bat(PetPen p) {
  const fur = Color(0xFF8E94D8), wing = Color(0xFF5B62A8);
  const moon = Color(0xFFFFF0B8);
  // Lua minguante ao fundo.
  p.canvas.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: const Offset(50, 13), radius: 9)),
      Path()..addOval(Rect.fromCircle(center: const Offset(46, 11), radius: 8)),
    ),
    p.fill(moon),
  );
  final flap = p.sleep > .5
      ? -.7
      : math.sin(p.time * (7 + p.energy * 5) + p.a * 30) * .42;
  final spin = p.playing ? Curves.easeInOut.transform(p.a) * _tau : 0.0;
  p.around(32, 35, () {
    for (final s in [-1.0, 1.0]) {
      p.around(32 + s * 8, 34, () {
        p.shape(
          Path()
            ..moveTo(32 + s * 7, 30)
            ..quadraticBezierTo(32 + s * 17, 18, 32 + s * 28, 25)
            ..quadraticBezierTo(32 + s * 26, 32, 32 + s * 28, 38)
            ..quadraticBezierTo(32 + s * 22, 35, 32 + s * 19, 41)
            ..quadraticBezierTo(32 + s * 14, 37, 32 + s * 7, 42)
            ..close(),
          wing,
        );
        p.line(32 + s * 9, 31, 32 + s * 19, 40, _ink, 1);
        p.line(32 + s * 11, 28, 32 + s * 26, 35, _ink, 1);
      }, angle: s * flap);
      p.poly([32 + s * 11, 26, 32 + s * 13, 13, 32 + s * 3, 21], fur);
      p.poly([
        32 + s * 9.5,
        21,
        32 + s * 11,
        16,
        32 + s * 6,
        20
      ], const Color(0xFFFFA9C6), edge: null);
      p.line(32 + s * 4, 48, 32 + s * 4, 52, _ink, 1.8);
    }
    p.oval(32, 35, 25, 28, fur);
    p.oval(32, 41, 14, 12, const Color(0xFFD5D8FF), edge: null);
    p.eyes(26.5, 37.5, 30, 2.8);
    p.mouth(32, 35, 6);
    p.poly([29.6, 35.6, 31.2, 35.6, 30.4, 38.4], _white, edge: null);
    p.poly([32.8, 35.6, 34.4, 35.6, 33.6, 38.4], _white, edge: null);
    p.cheeks(22.5, 41.5, 34.5, const Color(0xFFFF8FB8));
  }, angle: spin, dy: -p.hump * 3);
}

/// Chiclete: porquinho que sopra uma bola.
void _pig(PetPen p) {
  const skin = Color(0xFFFFC2DA), snout = Color(0xFFFF86B4);
  const gum = Color(0xFFFF2E88);
  p.canvas.drawPath(
    Path()
      ..moveTo(44, 51)
      ..cubicTo(52, 52, 52, 44, 48, 46)
      ..cubicTo(45, 48, 52, 51, 54, 45 + p.sway(6)),
    p.stroke(snout, 2.2),
  );
  p.torso(skin, const Color(0xFFFFE3EE), w: 26);
  p.arm(22, 45, .3 + p.hump * .5, skin, 9);
  p.arm(42, 45, .3 + p.hump * .5, skin, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.around(32 + s * 9, 19, () {
        p.poly([32 + s * 4, 18, 32 + s * 15, 10, 32 + s * 15, 24], snout);
      }, angle: s * (p.sway(3) * .08 + p.sleep * .3));
    }
    p.oval(32, 28, 30, 24, skin);
    p.eyes(23.5, 40.5, 26);
    p.cheeks(20.5, 43.5, 32, gum);
    p.oval(32, 30.5, 13, 9, snout);
    p.oval(29.4, 30.5, 2, 3.4, _ink, edge: null);
    p.oval(34.6, 30.5, 2, 3.4, _ink, edge: null);
    if (!p.playing) p.mouth(32, 36, 5);
  });
  // A bola cresce até .72 e estoura.
  if (p.playing) {
    if (p.a < .72) {
      final r = 1.5 + Curves.easeOut.transform(p.a / .72) * 11.5;
      p.oval(32, 36 + r * .75, r * 2, r * 1.9, gum.withValues(alpha: .88));
      p.oval(32 - r * .35, 36 + r * .35, r * .5, r * .35,
          _white.withValues(alpha: .85),
          edge: null);
    } else {
      final k = (p.a - .72) / .28;
      for (var i = 0; i < 9; i++) {
        final v = i * _tau / 9;
        final r = 9 + k * 14;
        p.oval(32 + math.cos(v) * r, 42 + math.sin(v) * r * .8, 4 * (1 - k),
            4 * (1 - k), gum,
            edge: null);
      }
    }
  }
}

/// Código: joaninha (o único "bug" bem-vindo), com < / > nas costas.
void _ladybug(PetPen p) {
  const shell = Color(0xFF3FB950), dark = Color(0xFF21303D);
  const code = Color(0xFF0D1117);
  final open = p.hold;
  p.around(32, 40, () {
    for (var i = 0; i < 3; i++) {
      for (final s in [-1.0, 1.0]) {
        final step = p.sway(10, i * 2 + s) * 1.5 * p.energy;
        p.line(32 + s * 13, 42 + i * 4.5, 32 + s * 21, 46 + i * 4.5 + step,
            const Color(0xFF8B98A5), 2);
      }
    }
    if (open > 0) {
      final beat = p.sway(40) * .25;
      for (final s in [-1.0, 1.0]) {
        p.around(32, 32, () {
          p.oval(32 + s * 16, 42, 12, 27, const Color(0x99D7F5FF),
              edge: const Color(0xCCBFEFFF), angle: -s * .75);
        }, angle: -s * (open * .5 + beat));
      }
    }
    p.oval(32, 43, 29, 29, dark);
    for (final s in [-1.0, 1.0]) {
      p.around(32, 30, () {
        p.shape(
          Path()
            ..moveTo(32, 29)
            ..cubicTo(32 + s * 21, 28, 32 + s * 20, 56, 32, 58)
            ..close(),
          shell,
        );
        // Meia chave de código em cada asa: juntas formam < >.
        p.line(32 + s * 6, 38, 32 + s * 11, 43, code, 2.2);
        p.line(32 + s * 11, 43, 32 + s * 6, 48, code, 2.2);
      }, angle: -s * open * .75);
    }
    if (open < .2) p.line(33.6, 38, 30.4, 48, code, 1.8);
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.line(32 + s * 4, 15, 32 + s * 9, 8 + p.sway(5, s),
            const Color(0xFF8B98A5), 1.7);
        p.oval(32 + s * 9, 7.5 + p.sway(5, s), 3.4, 3.4, shell, edge: null);
      }
      p.oval(32, 22, 23, 18, dark, edge: const Color(0xFF8B98A5));
      for (final x in [27.0, 37.0]) {
        p.oval(x, 21, 7, 7.6, _white, edge: null);
        p.eye(x, 21.4, 1.9);
      }
      p.mouth(32, 26, 4.5, const Color(0xFFB6F5C0));
    });
  }, dy: -p.hump * 8, angle: math.sin(p.a * _tau) * .1);
}

/// Lavanda: abelhinha em volta do ramo.
void _bee(PetPen p) {
  const yellow = Color(0xFFFFD43B), brown = Color(0xFF4A3428);
  const flower = Color(0xFF8B5CF6), stem = Color(0xFF5BA46B);
  void sprig() {
    final bend = p.sway(1.6) * 2;
    p.canvas.drawPath(
      Path()
        ..moveTo(48, 58)
        ..quadraticBezierTo(48, 42, 48 + bend, 24),
      p.stroke(stem, 2.2),
    );
    p.leaf(44, 52, .8, stem, angle: .7);
    for (var i = 0; i < 6; i++) {
      final x = 48 + bend * (i / 5), y = 41 - i * 4.4;
      p.oval(x - 2.7, y, 5.4, 5, flower, edge: null);
      p.oval(x + 2.7, y, 5.4, 5, const Color(0xFFA684FF), edge: null);
    }
  }

  // Volta em elipse: passa por trás do ramo na metade de cima.
  final v = math.pi + p.a * _tau;
  final x = 36 + math.cos(v) * 12;
  final y = 32 + math.sin(v) * 12;
  final behind = p.playing && math.sin(v) < 0;
  // Vira de lado nas pontas da volta, sem trocar de uma vez.
  final turn = p.a < .42
      ? 1.0
      : p.a < .58
          ? math.cos((p.a - .42) / .16 * math.pi)
          : p.a < .86
              ? -1.0
              : -math.cos((p.a - .86) / .14 * math.pi);
  // Nunca fica fina demais no meio da virada.
  final flip = turn < 0 ? math.min(turn, -.4) : math.max(turn, .4);
  final size = .9 + math.sin(v) * .1;
  void bee() {
    p.around(24, 32, () {
      final beat = p.sleep > .5 ? .2 : p.sway(38) * .3;
      p.around(23, 24, () {
        p.oval(18, 17, 11, 17, const Color(0xCCEAF6FF), angle: -.5);
        p.oval(26, 16, 10, 16, const Color(0xCCEAF6FF), angle: .25);
      }, angle: beat);
      p.poly([8, 31, 4, 34, 9, 36], brown);
      p.oval(21, 33, 28, 21, yellow);
      p.canvas.save();
      p.canvas.clipPath(Path()
        ..addOval(Rect.fromCenter(
            center: const Offset(21, 33), width: 27, height: 20)));
      p.box(12, 20, 5, 26, 0, brown, edge: null);
      p.box(21, 20, 5, 26, 0, brown, edge: null);
      p.canvas.restore();
      p.line(32, 22, 34, 14, brown, 1.6);
      p.line(36, 23, 41, 16, brown, 1.6);
      p.oval(34, 32, 18, 18, yellow);
      p.eyes(32, 39, 31, 2);
      p.mouth(36, 35, 4);
      p.cheeks(29.5, 41, 35.5, const Color(0xFFFF8A5C));
    },
        dx: x - 24,
        dy: y - 32,
        sx: flip * size,
        sy: size,
        angle: p.sway(3) * .06);
  }

  if (behind) bee();
  sprig();
  if (!behind) bee();
}

/// Café: capivara com xícara.
void _capybara(PetPen p) {
  const fur = Color(0xFFB07B4F), dark = Color(0xFF8A5A37);
  const cup = Color(0xFFFFF4E2), coffee = Color(0xFF5A3220);
  p.torso(fur, const Color(0xFFCB9A6B), w: 28);
  final sip = p.hold;
  p.head(() {
    p.oval(19, 16, 7, 7, dark);
    p.oval(43, 16, 7, 7, dark);
    p.box(15.5, 15, 33, 24, 10.5, fur);
    p.box(21, 26, 22, 13, 6, dark, edge: null);
    // De olhos fechados no gole, curtindo.
    if (sip > .7) {
      for (final x in [22.0, 42.0]) {
        p.canvas.drawArc(
            Rect.fromCenter(center: Offset(x, 24.5), width: 5.5, height: 4),
            math.pi,
            math.pi,
            false,
            p.stroke(_ink, 1.6));
      }
    } else {
      p.eyes(22, 42, 23.5, 2.1);
    }
    p.oval(28.5, 29.5, 2.6, 2, _ink, edge: null);
    p.oval(35.5, 29.5, 2.6, 2, _ink, edge: null);
    p.line(32, 31.5, 32, 34, _ink);
    p.canvas.drawArc(const Rect.fromLTWH(27.5, 31.5, 9, 4.6), .1, 2.9, false,
        p.stroke(_ink));
    p.cheeks(19.5, 44.5, 29, const Color(0xFFFF9B71));
  }, angle: -sip * .05);
  // Xícara com vapor, das mãos até a boca.
  p.around(32, 50, () {
    for (var i = 0; i < 2; i++) {
      final k = (p.time * .5 + i * .5) % 1;
      final x = 29.5 + i * 5 + math.sin(k * 6 + i) * 1.6;
      p.line(x, 42.5 - k * 4, x + .8, 40.5 - k * 4,
          _white.withValues(alpha: (1 - k) * .75), 1.8);
    }
    p.ring(39.5, 49, 3.2, _ink, 3.6);
    p.ring(39.5, 49, 3.2, cup, 1.6);
    p.box(24.5, 44, 14, 10.5, 3.5, cup);
    p.oval(31.5, 44.5, 12, 3, coffee);
    p.oval(24, 49.5, 6, 6, fur);
    p.oval(39.5, 50.5, 6, 6, fur);
  }, dy: -sip * 12, angle: -sip * .16);
}

/// Menta: lagartinha comilona.
void _caterpillar(PetPen p) {
  const body = Color(0xFF6EE7A8), alt = Color(0xFF34C98A);
  const leafC = Color(0xFF10B981);
  // A folha perde pedaços a cada mordida e brota de novo no fim.
  final eaten = p.a < .85 ? (p.a / .85 * 4).floor() / 4 : 0.0;
  final grow = p.a < .85 ? 1.0 : (p.a - .85) / .15;
  p.canvas.save();
  if (p.playing) {
    p.canvas.clipRect(Rect.fromLTRB(44 + eaten * 18, 0, 70, 64));
  }
  p.leaf(53.5, 34, 1.55 * grow, leafC, angle: -.35);
  p.canvas.restore();
  p.line(58, 34, 62, 58, leafC, 2);
  final wave = p.time * 4;
  for (var i = 0; i < 4; i++) {
    final x = 8 + i * 6.6;
    final y = 50 - (math.sin(wave - i * .9) * 2.4 * (.4 + p.energy)).abs();
    p.line(x - 2, y + 5, x - 2, 58, _ink, 2);
    p.line(x + 2, y + 5, x + 2, 58, _ink, 2);
    p.oval(x, y, 14, 14, i.isEven ? alt : body);
  }
  final munch = p.playing ? math.sin(p.a * _tau * 5) : 0.0;
  p.around(36, 48, () {
    p.line(32, 24, 28, 15 + p.sway(4), _ink, 1.7);
    p.line(40, 24, 44, 15 - p.sway(4), _ink, 1.7);
    p.oval(28, 14.5 + p.sway(4), 4, 4, const Color(0xFFFF8FB0));
    p.oval(44, 14.5 - p.sway(4), 4, 4, const Color(0xFFFF8FB0));
    p.oval(37, 35, 25, 24, body);
    p.eyes(33, 43, 33, 2.6);
    p.cheeks(29.5, 46, 38.5, const Color(0xFFFF8FB0));
    if (p.playing) {
      p.oval(39, 40.5, 5.5, 2 + munch.abs() * 4, _ink, edge: null);
    } else {
      p.mouth(38.5, 38.5, 5.5);
    }
  }, dx: -8 + p.hold * 4 + munch, angle: p.sway(1.8) * .05);
}

/// Cidade: pombinho atrás do farelo.
void _pigeon(PetPen p) {
  const grey = Color(0xFF9FB0D0), dark = Color(0xFF6C7DA6);
  const shine = Color(0xFF7BE0B0), orange = Color(0xFFFF9F6B);
  final up = p.hold;
  p.box(4, 56, 56, 3, 0, const Color(0xFF3A3F63), edge: null);
  p.oval(51 + p.hump * 2, 55 - math.sin(p.a * _tau).abs() * 7, 4, 3.4,
      const Color(0xFFFFC857));
  p.around(30, 50, () {
    p.line(26, 48, 26, 56 - up * 3, orange, 2);
    p.line(33, 48, 33, 56 - up * 3, orange, 2);
    p.line(26, 56 - up * 3, 30, 56 - up * 3, orange, 2);
    p.line(33, 56 - up * 3, 37, 56 - up * 3, orange, 2);
    p.poly([14, 40, 2, 43, 4, 50, 17, 48], dark);
    p.oval(28, 41, 32, 20, grey);
    // A cabeça vai e vem, como todo pombo.
    final nod = p.sway(3.4 + p.energy) * 1.6 + p.sway(12) * 1.6 * p.energy;
    p.around(38, 34, () {
      p.shape(
        Path()
          ..moveTo(29, 38)
          ..quadraticBezierTo(33, 28, 34, 20)
          ..lineTo(47, 20)
          ..quadraticBezierTo(46, 36, 42, 44)
          ..close(),
        shine,
      );
      p.oval(40, 18, 17, 16, grey);
      p.poly([47, 16, 56, 20, 47, 22], orange);
      p.oval(48, 15.6, 4, 3, _white);
      p.oval(42, 17, 6.6, 6.6, const Color(0xFFFFC857), edge: null);
      p.eye(42, 17.2, 1.8);
    }, dx: nod);
    final flap = up * (1.1 + p.sway(24) * .6);
    p.around(32, 38, () {
      p.shape(
        Path()
          ..moveTo(34, 36)
          ..cubicTo(24, 31, 14, 36, 8, 43)
          ..cubicTo(18, 49, 31, 48, 34, 36),
        dark,
      );
      p.line(16, 42, 26, 41, grey, 1.8);
    }, angle: flap);
  }, dy: -up * 8);
}

/// Gelo: pinguim que desliza de barriga.
void _penguin(PetPen p) {
  const black = Color(0xFF34466B), white = Color(0xFFF8FCFF);
  const orange = Color(0xFFFFA63D);
  p.oval(32, 58, 58, 5, const Color(0xFFBDE8FF), edge: const Color(0xFF7CCBF2));
  // Deita, desliza de um lado ao outro e levanta.
  final lie = p.hold;
  final slide = math.sin(p.a * _tau) * -6 * lie;
  if (lie > .9) {
    for (var i = 0; i < 3; i++) {
      p.line(6 + i * 3 + slide, 45 + i * 4, 1 + slide + i * 3, 45 + i * 4,
          const Color(0xFF38BDF8), 1.5);
    }
  }
  p.around(32, 46, () {
    p.oval(26, 57, 9, 4.5, orange);
    p.oval(38, 57, 9, 4.5, orange);
    final flap = .2 + lie * 1.1 + p.energy * p.sway(14).abs() * .6;
    p.arm(20, 34, flap, black, 17);
    p.arm(44, 34, flap * (1 - lie * .95), black, 17 - lie * 4);
    p.oval(32, 38, 29, 38, black);
    p.oval(32, 43, 20, 25, white, edge: null);
    p.oval(27.5, 28, 10, 11, white, edge: null);
    p.oval(36.5, 28, 10, 11, white, edge: null);
    p.eyes(27.5, 36.5, 28);
    p.poly([28.6, 31, 35.4, 31, 32, 35.5], orange);
    p.cheeks(23.5, 40.5, 33, const Color(0xFFFF9EB5));
  },
      angle: lie * 1.35 + p.sway(2) * .04 + p.sway(8) * .05 * p.energy,
      dx: slide,
      dy: -lie * 1.5);
}

/// Grafite: guaxinim com lapiseira.
void _raccoon(PetPen p) {
  const fur = Color(0xFFA9B0BC), mask = Color(0xFF3B404A);
  const light = Color(0xFFEFF2F6);
  p.around(24, 55, () {
    p.tube(
      Path()
        ..moveTo(24, 54)
        ..quadraticBezierTo(8, 54, 9, 36),
      fur,
      8,
    );
    p.line(13, 50, 18, 45, mask, 3);
    p.line(7, 45, 13, 43.5, mask, 3);
    p.line(6.5, 38, 12, 38, mask, 3);
  }, angle: p.sway(2.2) * .08);
  p.torso(fur, light);
  p.arm(24, 45, .25, mask, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 11, 16.5, 10, 11, fur);
      p.oval(32 + s * 11, 17.5, 5, 6, mask, edge: null);
    }
    p.oval(32, 28, 32, 23, fur);
    p.oval(32, 34, 14, 9, light, edge: null);
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 8, 27.5, 14, 9.5, mask, edge: null, angle: s * .35);
      p.line(32 + s * 5, 20.5, 32 + s * 11, 21, light, 2);
      p.oval(32 + s * 7, 27.5, 6.4, 7, _white, edge: null);
      p.eye(32 + s * 7, 27.8, 1.9);
    }
    p.oval(32, 32, 4.6, 3.4, _ink, edge: null);
    p.mouth(32, 34.5, 4.5);
  });
  // Lapiseira: gira no ar em volta da mão e volta para ela.
  final x = 48.0, y = 42 - p.hump * 15;
  p.arm(40, 45, 1.4 + p.hump * .7, mask, 9);
  p.around(x, y, () {
    p.box(x - 1.8, y - 11, 3.6, 18, 1, const Color(0xFFFFC857));
    p.box(x - 1.8, y - 3, 3.6, 3, 0, mask, edge: null);
    p.box(x - 1.2, y - 13.5, 2.4, 2.8, .6, light);
    p.poly([x - 1.8, y + 7, x + 1.8, y + 7, x, y + 11.5], light);
  }, angle: .35 + p.a * _tau * 2);
}

/// Limão: tucano com rodela de limão.
void _toucan(PetPen p) {
  const black = Color(0xFF2D3142), white = Color(0xFFFFFDF2);
  const beak = Color(0xFFFF9F1C);
  p.line(8, 57, 56, 57, const Color(0xFF8A6A3B), 3.6);
  // Rodela joga para o alto, gira e cai no bico.
  final toss = p.hump;
  final open = p.playing ? .1 + (toss > .25 ? .3 : 0) : p.energy * .16;
  p.around(28, 50, () {
    p.poly([15, 44, 6, 58, 13, 60, 21, 50], black);
    p.oval(26, 40, 26, 31, black);
    p.oval(28, 56.5, 9, 3.6, beak);
    p.head(() {
      p.oval(28, 23, 22, 21, black);
      p.oval(31.5, 31, 15, 15, white, edge: null);
      p.around(37, 24, () {
        p.shape(
          Path()
            ..moveTo(36, 25)
            ..lineTo(56, 26)
            ..quadraticBezierTo(46, 32, 36, 30)
            ..close(),
          const Color(0xFFE8751A),
        );
      }, angle: open);
      p.around(37, 24, () {
        p.shape(
          Path()
            ..moveTo(36, 16)
            ..cubicTo(50, 11, 61, 18, 58, 30)
            ..quadraticBezierTo(53, 25, 36, 25.5)
            ..close(),
          beak,
        );
        p.shape(
          Path()
            ..moveTo(56, 19)
            ..quadraticBezierTo(60, 23, 58, 30)
            ..quadraticBezierTo(55, 26.5, 52.5, 26)
            ..close(),
          black,
          edge: null,
        );
      }, angle: -open * .8);
      p.oval(30.5, 20, 9, 9, const Color(0xFF4CC9F0), edge: null);
      if (p.blinking) {
        p.line(28, 20.5, 33, 20.5, _ink, 1.6);
      } else {
        p.oval(30.8, 20, 4.8, 5.2, _ink, edge: null);
        p.oval(31.8, 18.9, 1.6, 1.6, _white, edge: null);
      }
    }, angle: -toss * .3);
    p.oval(20, 42, 13, 20, const Color(0xFF454B63), angle: .2 + toss * .25);
  });
  final lemon = p.toss(const Offset(51, 50), Offset(49, 22 - toss * 12));
  final lx = lemon.dx, ly = lemon.dy;
  p.around(lx, ly, () {
    p.oval(lx, ly, 12, 12, const Color(0xFF84CC16));
    p.oval(lx, ly, 9, 9, const Color(0xFFF4FF9A), edge: null);
    for (var i = 0; i < 3; i++) {
      final v = i * math.pi / 3;
      final c = math.cos(v) * 4.2, s = math.sin(v) * 4.2;
      p.line(lx - c, ly - s, lx + c, ly + s, const Color(0xFF84CC16), 1);
    }
  }, angle: p.a * _tau * 2);
}

/// Vulcão: dragãozinho que cospe fogo.
void _dragon(PetPen p) {
  const skin = Color(0xFFE5484D), belly = Color(0xFFFFD08A);
  const horn = Color(0xFFFFF0D0), wing = Color(0xFFFF8A3D);
  final fire = p.a > .3 && p.a < .9 ? math.sin((p.a - .3) / .6 * math.pi) : 0.0;
  // Puxa o ar antes de soprar.
  final breath = p.a < .3
      ? math.sin(p.a / .3 * math.pi / 2)
      : (1 - (p.a - .3) / .2).clamp(0.0, 1.0);
  final inhale = math.max(breath, fire * .4);
  p.tube(
    Path()
      ..moveTo(20, 54)
      ..quadraticBezierTo(4, 58, 6, 44 + p.sway(2.5) * 2),
    skin,
    4.5,
  );
  p.poly([6, 44 + p.sway(2.5) * 2, 0.5, 40, 6, 34, 11, 40], wing);
  p.around(20, 40, () {
    p.shape(
      Path()
        ..moveTo(20, 42)
        ..lineTo(4, 25)
        ..quadraticBezierTo(8, 32, 5, 37)
        ..quadraticBezierTo(11, 36, 12, 42)
        ..quadraticBezierTo(15, 41, 20, 46)
        ..close(),
      wing,
    );
  }, angle: p.sway(4) * .12 + p.sway(18) * .3 * p.energy);
  p.around(28, 57, () {
    p.oval(28, 47, 23, 21, skin);
    p.oval(30, 49, 13, 15, belly, edge: null);
    for (var i = 0; i < 3; i++) {
      p.line(
          25, 45.5 + i * 3.8, 35, 45.5 + i * 3.8, const Color(0xFFE8A85C), 1);
    }
  }, sx: 1 + inhale * .12, sy: 1 + inhale * .05);
  p.oval(22, 57, 9, 5, skin);
  p.oval(35, 57, 9, 5, skin);
  p.around(30, 38, () {
    p.poly([19, 18, 15, 7, 25, 14], horn);
    p.poly([31, 14, 33, 4, 38, 15], horn);
    p.oval(28, 26, 27, 24, skin);
    p.oval(39, 30, 19, 14, skin);
    p.line(33, 34.5, 45, 34, _ink);
    p.oval(43, 27, 2, 2, _ink, edge: null);
    p.oval(38, 26.4, 2, 2, _ink, edge: null);
    p.eyes(23, 33, 23, 2.6);
    p.cheeks(20, 20, 30, const Color(0xFFFF9F6B));
    if (fire > 0) {
      for (final (c, k) in [
        (const Color(0xFFFF6B35), 1.0),
        (const Color(0xFFFFB300), .72),
        (const Color(0xFFFFF2B0), .42),
      ]) {
        final len = 18 * fire * k, w = 7 * fire * k;
        final flick = p.sway(30, k * 3) * 1.6;
        p.shape(
          Path()
            ..moveTo(45, 33)
            ..quadraticBezierTo(48 + len * .4, 33 - w - flick, 46 + len, 31)
            ..quadraticBezierTo(48 + len * .5, 33 + w + flick, 45, 33),
          c,
          edge: null,
        );
      }
    } else if (p.sleep < .5) {
      final k = (p.time * .45) % 1;
      p.oval(46 + k * 5, 26 - k * 9, 2 + k * 3, 2 + k * 3,
          const Color(0xFFCFC3C3).withValues(alpha: (1 - k) * .7),
          edge: null);
    }
  }, angle: -inhale * .14 + p.sway(1.7) * .04, dy: p.sleep * 2);
}

/// Aurora Boreal: lobinho que uiva.
void _wolf(PetPen p) {
  const fur = Color(0xFF8FA6C4), light = Color(0xFFEAF3FF);
  const green = Color(0xFF3DFFB0), violet = Color(0xFFB07BFF);
  final howl = p.hold;
  for (var i = 0; i < 2; i++) {
    final ribbon = Path();
    for (var k = 0; k <= 20; k++) {
      final x = 2 + k * 3.0;
      final y = 9 + i * 5.5 + math.sin(k * .42 + p.time * 1.6 + i) * 3.2;
      k == 0 ? ribbon.moveTo(x, y) : ribbon.lineTo(x, y);
    }
    final c = i == 0 ? green : violet;
    p.canvas
        .drawPath(ribbon, p.stroke(c.withValues(alpha: .18 + howl * .3), 7));
    p.canvas.drawPath(ribbon, p.stroke(c.withValues(alpha: .3 + howl * .6), 2));
  }
  p.around(21, 55, () {
    p.shape(
      Path()
        ..moveTo(23, 56)
        ..cubicTo(8, 60, 3, 48, 8, 36)
        ..cubicTo(14, 40, 21, 44, 23, 50),
      fur,
    );
  }, angle: p.sway(2.3) * .1);
  p.torso(fur, light);
  p.around(32, 40, () {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 13, 28, 32 + s * 12, 11, 32 + s * 3, 20], fur);
      p.poly([32 + s * 11, 23, 32 + s * 10.6, 15.5, 32 + s * 6, 20], violet,
          edge: null);
    }
    p.shape(
      Path()
        ..moveTo(17, 26)
        ..quadraticBezierTo(32, 13, 47, 26)
        ..lineTo(49, 33)
        ..lineTo(43, 34)
        ..quadraticBezierTo(38, 41, 32, 41)
        ..quadraticBezierTo(26, 41, 21, 34)
        ..lineTo(15, 33)
        ..close(),
      fur,
    );
    p.oval(32, 34, 14, 12, light, edge: null);
    if (howl > .4) {
      p.line(23, 27, 28, 28.5, _ink, 1.7);
      p.line(41, 27, 36, 28.5, _ink, 1.7);
      p.oval(32, 36.5, 5.5, 3 + howl * 4, _ink, edge: null);
    } else {
      p.eyes(25.5, 38.5, 27);
      p.mouth(32, 35, 5);
    }
    p.oval(32, 31.5, 5, 3.6, _ink, edge: null);
  }, angle: -howl * .32 + p.sway(1.5) * .04, dy: -howl * 1.5 + p.sleep * 2);
  if (howl > .4) {
    for (var i = 0; i < 3; i++) {
      final k = (p.a * 3 + i / 3) % 1;
      p.canvas.drawArc(
        Rect.fromCircle(center: const Offset(29, 34), radius: 14 + k * 12),
        -2.5,
        1.0,
        false,
        p.stroke(green.withValues(alpha: 1 - k), 1.8),
      );
    }
  }
}

/// Deserto: tatu que vira bola e rola.
void _armadillo(PetPen p) {
  const shell = Color(0xFFC98B4E), band = Color(0xFF99602F);
  const skin = Color(0xFFF1C79A);
  // Primeiro e último quinto: enrolar e desenrolar.
  final ball = p.playing && p.a > .16 && p.a < .84;
  if (ball) {
    final k = (p.a - .16) / .68;
    final x = 32 + math.sin(k * _tau) * 15;
    p.around(x, 44, () {
      p.oval(x, 44, 27, 27, shell);
      for (var i = 0; i < 3; i++) {
        p.canvas.drawArc(
            Rect.fromCircle(center: Offset(x - 4, 44), radius: 4.0 + i * 4.5),
            -1.2,
            2.4,
            false,
            p.stroke(band, 2));
      }
      p.oval(x - 8, 44, 5, 8, skin);
    }, angle: math.sin(k * _tau) * 15 / 13.5);
    for (var i = 0; i < 3; i++) {
      p.oval(x - math.cos(k * _tau) * (15 + i * 5), 57 - i * 1.6, 4.0 - i,
          3.0 - i * .6, const Color(0xFFE3B778),
          edge: null);
    }
    return;
  }
  final curl = p.playing
      ? (p.a <= .16 ? p.a / .16 : (1 - p.a) / .16).clamp(0.0, 1.0)
      : 0.0;
  p.around(32, 46, () {
    p.tube(
      Path()
        ..moveTo(11, 50)
        ..quadraticBezierTo(3, 52, 2, 57 + p.sway(3)),
      skin,
      2.6,
    );
    for (final x in [16.0, 24.0, 32.0]) {
      p.oval(x + p.sway(10, x) * p.energy, 55.5, 7, 6, skin);
    }
    p.around(42, 46, () {
      p.around(41, 32, () => p.oval(41, 26, 6, 13, skin),
          angle: p.sway(2.6) * .1 - .15);
      p.around(46, 32, () => p.oval(47, 26, 6, 13, skin),
          angle: p.sway(2.6, 1) * .1 + .15);
      p.shape(
        Path()
          ..moveTo(37, 34)
          ..quadraticBezierTo(48, 27, 55, 40)
          ..quadraticBezierTo(62, 45, 60, 48)
          ..quadraticBezierTo(48, 54, 37, 50)
          ..close(),
        skin,
      );
      p.oval(60, 46, 4, 3.6, _ink, edge: null);
      p.eye(49, 40, 2.4);
      p.cheeks(46, 46, 46, const Color(0xFFFF9B71));
      p.canvas.drawArc(
          const Rect.fromLTWH(50, 43, 7, 6), .4, 1.8, false, p.stroke(_ink));
    }, dx: -curl * 8, dy: p.sleep * 2, angle: p.sway(1.8) * .05);
    p.shape(
      Path()
        ..moveTo(7, 54)
        ..cubicTo(5, 24, 41, 22, 43, 54)
        ..close(),
      shell,
    );
    for (var i = 0; i < 4; i++) {
      final x = 15.0 + i * 6.5;
      final top = 33.5 + (i - 1.5).abs() * 2.3;
      p.canvas.drawPath(
        Path()
          ..moveTo(x, top)
          ..quadraticBezierTo(x + 3, (top + 53) / 2, x, 53),
        p.stroke(band, 1.8),
      );
    }
  }, angle: curl * .5, sx: 1 - curl * .15, sy: 1 - curl * .05);
}

/// Sakura: panda com sombrinha.
void _panda(PetPen p) {
  const white = Color(0xFFFFFFFF), black = Color(0xFF3B3444);
  const pink = Color(0xFFF472B6), soft = Color(0xFFFFC4DF);
  final spin = p.time * .5 + p.a * _tau * 1.5;
  // Pétalas: algumas sempre caindo, uma ciranda na brincadeira.
  if (p.playing) {
    for (var i = 0; i < 7; i++) {
      final v = i * _tau / 7 + p.a * _tau;
      final r = 14 + p.hump * 14;
      p.oval(32 + math.cos(v) * r, 32 + math.sin(v) * r * .85, 5, 3.4, pink,
          edge: null, angle: v);
    }
  }
  p.line(46, 48, 50, 14, const Color(0xFF9B6A4A), 2);
  p.around(50, 14, () {
    p.shape(
      Path()
        ..moveTo(32, 19)
        ..quadraticBezierTo(37, 2, 50, 3)
        ..quadraticBezierTo(62, 4, 63.5, 21)
        ..quadraticBezierTo(48, 14, 32, 19),
      soft,
    );
    // Gomos que correm de lado: a sombrinha parece girar.
    for (var i = 0; i < 4; i++) {
      final k = math.sin((spin + i * math.pi / 4) % math.pi - math.pi / 2);
      p.canvas.drawPath(
        Path()
          ..moveTo(50, 3.5)
          ..quadraticBezierTo(48 + k * 12, 8, 48 + k * 14, 17.5),
        p.stroke(pink, 1.6),
      );
    }
    p.oval(50, 2.8, 3, 3, pink);
  }, angle: p.sway(1.6) * .04);
  p.around(32, 40, () {
    p.oval(28, 48, 25, 20, white);
    p.oval(21, 56.5, 10, 6, black);
    p.oval(35, 56.5, 10, 6, black);
    p.arm(18, 43, .25 + p.hump * .8, black, 11);
    p.tube(
      Path()
        ..moveTo(38, 44)
        ..lineTo(46, 42),
      black,
      4,
    );
    p.around(28, 40, () {
      p.oval(17, 19, 10, 10, black);
      p.oval(38, 19, 10, 10, black);
      p.oval(28, 29, 30, 24, white);
      p.oval(21.5, 29, 8, 9.5, black, edge: null, angle: .4);
      p.oval(34.5, 29, 8, 9.5, black, edge: null, angle: -.4);
      if (p.blinking) {
        p.line(19.5, 29.5, 23.5, 29.5, _white, 1.5);
        p.line(32.5, 29.5, 36.5, 29.5, _white, 1.5);
      } else {
        p.oval(22, 28.6, 3.4, 4, _white, edge: null);
        p.oval(34, 28.6, 3.4, 4, _white, edge: null);
        p.oval(22.3, 28.9, 2, 2.6, _ink, edge: null);
        p.oval(34.3, 28.9, 2, 2.6, _ink, edge: null);
      }
      p.oval(28, 33, 4, 2.8, _ink, edge: null);
      p.mouth(28, 35, 4.5);
      p.cheeks(18, 38, 35, pink);
    }, angle: p.sway(1.5) * .05 + math.sin(p.a * _tau) * .1, dy: p.sleep * 2);
  });
}

/// Chuva: patinho com guarda-chuva.
void _duck(PetPen p) {
  const yellow = Color(0xFFFFD84D), orange = Color(0xFFFF9636);
  const blue = Color(0xFF4C8DFF), pale = Color(0xFFBFE0FF);
  for (var i = 0; i < 5; i++) {
    final k = (p.time * .9 + i * .37) % 1;
    final x = 4 + i * 14.0;
    // Pingos param no guarda-chuva e só caem inteiros nas pontas.
    final end = x < 12 || x > 55 ? 54.0 : 6.0;
    final y = -2 + k * 62;
    if (y < end) p.line(x, y, x - .8, y + 4, const Color(0xFF7FC8F8), 1.6);
  }
  p.oval(32, 58.5, 34, 4.5, const Color(0xFF5AA5DE), edge: null);
  p.oval(26, 57, 9, 4.5, orange);
  p.oval(37, 57, 9, 4.5, orange);
  p.around(31, 56, () {
    p.poly([13, 48, 7, 40, 19, 43], yellow);
    p.oval(30, 48, 31, 18, yellow);
    p.line(43, 50, 43, 12, const Color(0xFF6B4A35), 2);
    p.head(() {
      p.oval(29, 32, 22, 21, yellow);
      p.canvas.drawPath(
        Path()
          ..moveTo(27, 22)
          ..quadraticBezierTo(27, 18, 31, 18.5),
        p.stroke(_ink, 1.6),
      );
      p.eyes(24.5, 34, 30.5);
      p.oval(29.5, 36, 12, 5.6 + (p.playing ? 1.8 : 0), orange);
      p.line(25, 36, 34, 36, _ink, 1.1);
      p.cheeks(21, 38, 35, orange);
    });
    p.around(39, 46, () => p.oval(39.5, 47, 11, 7, const Color(0xFFFFC21F)),
        angle: -.5 + p.sway(8) * .1 * p.energy);
    p.arm(20, 46, .5 + p.energy * p.sway(14).abs() * .8 + p.hump * .6,
        const Color(0xFFFFC21F), 11);
  }, angle: p.sway(2) * .035);
  // Cúpula: os gomos correm de lado e as gotas voam no giro.
  final spin = p.a * _tau * 1.5;
  p.around(43, 14, () {
    final dome = Path()
      ..moveTo(12, 20)
      ..cubicTo(14, -3, 56, -5, 61, 18)
      ..quadraticBezierTo(55, 14.5, 49, 19)
      ..quadraticBezierTo(43, 15, 36.5, 19.5)
      ..quadraticBezierTo(30, 15.5, 24, 20)
      ..quadraticBezierTo(18, 16, 12, 20);
    p.shape(dome, blue);
    p.canvas.save();
    p.canvas.clipPath(dome);
    for (var i = 0; i < 3; i++) {
      final k = (i / 3 + spin / _tau) % 1;
      final x = 8 + k * 50;
      p.shape(
        Path()
          ..moveTo(37, 1)
          ..quadraticBezierTo(x, 6, x, 22)
          ..lineTo(x + 8, 22)
          ..quadraticBezierTo(x + 7, 6, 37, 1),
        pale,
        edge: null,
      );
    }
    p.canvas.restore();
    p.canvas.drawPath(dome, p.stroke(_ink));
  }, angle: p.sway(2) * .03);
  if (p.playing) {
    for (var i = 0; i < 6; i++) {
      final s = i.isEven ? -1.0 : 1.0;
      final k = (p.a * 2 + i * .17) % 1;
      p.oval(36 + s * (24 + k * 6), 18 + k * k * 18 - k * 8, 2.6, 3.4,
          const Color(0xFFBFE8FF).withValues(alpha: 1 - k),
          edge: null);
    }
  }
}

/// Inverno: ursinho polar de cachecol.
void _polarBear(PetPen p) {
  const fur = Color(0xFFFFFFFF), shade = Color(0xFFDCE8F5);
  const red = Color(0xFFEF5B6B), line = Color(0xFF5B7090);
  p.oval(32, 48, 27, 20, fur, edge: line);
  p.oval(32, 50, 15, 12, shade, edge: null);
  p.oval(24.5, 57, 10, 5.4, fur, edge: line);
  p.oval(39.5, 57, 10, 5.4, fur, edge: line);
  p.around(22, 45, () => p.oval(21, 48, 7, 11, fur, edge: line),
      angle: .3 + p.hump * .5);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 11, 16.5, 9, 9, fur, edge: line);
      p.oval(32 + s * 11, 17, 4.4, 4.4, const Color(0xFFFFC2D0), edge: null);
    }
    p.oval(32, 27, 30, 24, fur, edge: line);
    p.oval(32, 32, 14, 10, shade, edge: null);
    p.eyes(25, 39, 26);
    p.oval(32, 29.6, 5, 3.6, _ink, edge: null);
    p.mouth(32, 33, 5);
    p.cheeks(21, 43, 31.5, const Color(0xFFFF9EB5));
  }, angle: p.hump * -.08);
  p.around(24, 41, () {
    p.box(20, 40, 6, 13, 2, red);
    p.line(20.5, 49.5, 25.5, 49.5, _white, 1.4);
  }, angle: .1 + p.sway(2.4) * .12 + p.energy * p.sway(9) * .15);
  p.box(19, 37.5, 26, 6, 3, red);
  // Bola de neve sobe, desce e solta floquinhos na pata.
  final y = 44 - p.hump * 32;
  p.around(43, 45, () => p.oval(45.5, 47, 7, 11, fur, edge: line),
      angle: -1.1 - p.hump * .8);
  p.oval(52, y, 10, 10, fur, edge: line);
  p.oval(53, y + 1.6, 5, 3.6, shade, edge: null);
  if (p.a > .85) {
    final k = (p.a - .85) / .15;
    for (var i = 0; i < 5; i++) {
      final v = math.pi + i * math.pi / 4;
      p.oval(52 + math.cos(v) * (6 + k * 6), 44 + math.sin(v) * (6 + k * 6),
          2.4, 2.4, const Color(0xFF9CC7F5),
          edge: null);
    }
  }
  p.star(10, 14 + p.sway(1.4) * 2, 4, const Color(0xFF7FB6F2),
      points: 6, angle: p.time * .6);
}

/// Outono: esquilo com bolota.
void _squirrel(PetPen p) {
  const fur = Color(0xFFC8662E), light = Color(0xFFFFE0BD);
  const dark = Color(0xFF7A3E1D);
  p.around(24, 54, () {
    p.shape(
      Path()
        ..moveTo(26, 56)
        ..cubicTo(4, 60, 2, 34, 9, 24)
        ..cubicTo(14, 14, 25, 18, 21, 26)
        ..cubicTo(15, 26, 19, 38, 28, 46)
        ..close(),
      fur,
    );
    p.canvas.drawPath(
      Path()
        ..moveTo(18, 51)
        ..cubicTo(8, 46, 9, 32, 14, 25),
      p.stroke(const Color(0xFFE99A5B), 3),
    );
  }, angle: p.sway(2.1) * .05 + p.sway(11) * .05 * p.energy);
  p.around(35, 40, () {
    p.around(32, 40, () {
      p.torso(fur, light, w: 21);
      p.head(() {
        for (final s in [-1.0, 1.0]) {
          p.poly([32 + s * 11, 24, 32 + s * 11, 9, 32 + s * 3, 18], fur);
          p.line(32 + s * 11, 9, 32 + s * 12, 5.5, dark, 1.8);
        }
        p.oval(32, 28, 25, 21, fur);
        p.oval(28, 33, 10, 8.6, light, edge: null);
        p.oval(36, 33, 10, 8.6, light, edge: null);
        p.eyes(26, 38, 27);
        p.oval(32, 30.6, 3.8, 2.8, _ink, edge: null);
        p.box(30.4, 34, 3.2, 3, .6, _white);
      }, angle: -p.hump * .14);
      final lift = p.hold;
      p.arm(24, 44, -.5 + lift * 2.4, fur, 10);
      p.arm(40, 44, -.5 + lift * 2.4, fur, 10);
      // A bolota sobe girando na frente e volta para as patas.
      final y = 48 - p.hump * 41;
      p.around(32, y, () {
        p.oval(32, y + 1, 9, 11, const Color(0xFFE3A24F));
        p.shape(
          Path()
            ..moveTo(26.6, y - 1)
            ..quadraticBezierTo(27, y - 7, 32, y - 7)
            ..quadraticBezierTo(37, y - 7, 37.4, y - 1)
            ..close(),
          dark,
        );
        p.line(32, y - 7, 32.6, y - 9.5, dark, 1.8);
      }, angle: p.a * _tau);
    });
  }, dx: 3);
}

/// Praia: caranguejo dançarino.
void _crab(PetPen p) {
  const shell = Color(0xFFFF6B57), dark = Color(0xFFD9432F);
  p.oval(32, 58.5, 60, 5, const Color(0xFFFFE2A6), edge: null);
  final dance = math.sin(p.a * _tau * 1.5) * 8 * p.hold;
  final step = p.time * 9 + p.a * 30;
  final moving = p.playing || p.energy > .1;
  p.around(32, 46, () {
    for (final s in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final k = moving ? math.sin(step + i * 2 + s) * 2 : 0.0;
        p.canvas.drawPath(
          Path()
            ..moveTo(32 + s * 11, 47 + i * 1.6)
            ..lineTo(32 + s * (20 + i * -1.5), 47 + i * 3 - k.abs())
            ..lineTo(32 + s * (22 - i * 2.6), 57 - k.abs()),
          p.stroke(dark, 2.6),
        );
      }
      // Garras sobem e batem na dança.
      final raise = p.hold * .5 + p.sway(3, s) * .08 + p.energy * .25;
      p.around(32 + s * 13, 42, () {
        p.tube(
          Path()
            ..moveTo(32 + s * 13, 42)
            ..quadraticBezierTo(32 + s * 22, 41, 32 + s * 21, 32),
          shell,
          3.4,
        );
        final snap = p.playing
            ? .15 + math.sin(p.a * _tau * 4).abs() * .55
            : .3 + p.sway(2.2, s) * .12;
        for (final f in [-1.0, 1.0]) {
          p.around(32 + s * 21, 31, () {
            p.shape(
              Path()
                ..moveTo(32 + s * 21, 33)
                ..quadraticBezierTo(
                    32 + s * 21 + f * 9, 28, 32 + s * 21 + f * 1.5, 17)
                ..quadraticBezierTo(32 + s * 21 + f * .5, 26, 32 + s * 21, 33),
              shell,
            );
          }, angle: f * snap);
        }
      }, angle: -s * raise * .5);
    }
    for (final s in [-1.0, 1.0]) {
      final ex = 32 + s * 6 + p.sway(2, s);
      p.line(32 + s * 5, 38, ex, 28, dark, 2.6);
      p.oval(ex, 26, 9, 9, _white);
      p.eye(ex, 26.4, 2.2);
    }
    p.oval(32, 45, 33, 20, shell);
    p.oval(25, 39.5, 6, 3, const Color(0xFFFFA596), edge: null, angle: -.3);
    p.mouth(32, 46, 8);
    p.cheeks(21.5, 42.5, 46, const Color(0xFFFFB1A6));
  }, dx: dance, angle: dance * .012);
}

/// Pântano: sapinho caçador de vagalume.
void _frog(PetPen p) {
  const skin = Color(0xFF7BC74D), light = Color(0xFFE6F7B8);
  const glow = Color(0xFFE9FF70);
  p.oval(32, 58, 56, 6, const Color(0xFF4F7A33), edge: null);
  // O vagalume chega, a língua estica e volta com ele.
  final out = p.a > .4 && p.a < .8 ? math.sin((p.a - .4) / .4 * math.pi) : 0.0;
  final caught = p.a > .6;
  var fx = 52 + p.sway(1.7) * 4, fy = 13 + p.sway(2.9) * 4;
  if (p.playing && caught) {
    fx = 34 + (52 - 34) * out;
    fy = 32 + (13 - 32) * out;
  } else if (p.playing) {
    final k = (p.a / .4).clamp(0.0, 1.0);
    fx += (52 - fx) * k;
    fy += (13 - fy) * k;
  }
  p.around(32, 56, () {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 15, 50, 13, 16, skin, angle: s * .4);
      p.oval(32 + s * 18, 57, 13, 4.4, skin);
    }
    p.oval(32, 46, 31, 23, skin);
    p.oval(32, 50, 20, 14, light, edge: null);
    p.around(32, 40, () {
      for (final s in [-1.0, 1.0]) {
        p.oval(32 + s * 9, 20, 13, 13, skin);
      }
      p.oval(32, 30, 37, 20, skin);
      for (final s in [-1.0, 1.0]) {
        p.oval(32 + s * 9, 20, 8.6, 8.6, _white, edge: null);
        if (p.blinking) {
          p.oval(32 + s * 9, 20, 9, 9, skin, edge: null);
          p.line(32 + s * 9 - 3.5, 21, 32 + s * 9 + 3.5, 21, _ink, 1.6);
        } else {
          // Olhos seguem o vagalume.
          p.oval(32 + s * 9 + 1.6, 19, 4.6, 5.4, _ink, edge: null);
          p.oval(32 + s * 9 + 2.4, 17.6, 1.6, 1.6, _white, edge: null);
        }
      }
      if (out > 0) {
        p.oval(33, 33, 10, 6, _ink, edge: null);
      } else {
        p.canvas.drawArc(const Rect.fromLTWH(20, 24, 24, 13), .25, 2.65, false,
            p.stroke(_ink, 1.6));
      }
      p.cheeks(18.5, 45.5, 33, const Color(0xFFFFA873));
    }, angle: p.sway(1.5) * .03, dy: p.sleep * 2);
    p.oval(25, 57, 9, 4.4, skin);
    p.oval(39, 57, 9, 4.4, skin);
  }, sy: 1 + p.sway(3) * .015 - out * .04);
  if (out > 0) {
    final tx = 34 + 18 * out, ty = 32 - 19 * out;
    p.line(34, 33, tx, ty, const Color(0xFFFF6F91), 3);
    p.oval(tx, ty, 5, 5, const Color(0xFFFF6F91), edge: null);
  }
  if (!p.playing || !caught || out > .15) {
    final pulse = .5 + p.sway(5).abs() * .5;
    p.oval(fx, fy, 13, 13, glow.withValues(alpha: .28 * pulse), edge: null);
    final beat = p.sway(34) * .4;
    p.oval(fx - 2, fy - 3, 3, 5, const Color(0xBBFFFFFF),
        edge: null, angle: -.6 + beat);
    p.oval(fx + 2, fy - 3, 3, 5, const Color(0xBBFFFFFF),
        edge: null, angle: .6 - beat);
    p.oval(fx, fy, 4.6, 5.6, glow, edge: _ink);
  }
}

/// Balões: elefantinho que sobe com os balões.
void _elephant(PetPen p) {
  const skin = Color(0xFF9DB4D6), ear = Color(0xFFFFB9CC);
  const colors = [Color(0xFFFF6B6B), Color(0xFFFFC94D), Color(0xFF5FD38D)];
  final up = p.hold;
  final hand = Offset(47, 37 - up * 8);
  final drift = p.sway(1.5) * 1.5;
  for (var i = 0; i < 3; i++) {
    final bx = 41.0 + i * 8.5 + drift;
    final by = [13.0, 8.5, 14.5][i] - up * 1.5 + p.sway(2, i * 1.4) * .8;
    p.line(hand.dx, hand.dy, bx, by + 7, const Color(0xFF6D7A92), 1);
    p.oval(bx, by, 10.5, 13, colors[i]);
    p.oval(bx - 2, by - 3, 2.4, 3.8, _white.withValues(alpha: .7), edge: null);
  }
  p.around(27, 40, () {
    final kick = p.sway(10) * 2 * up;
    p.oval(20.5, 56.5 + kick * .4, 9, 5.4, skin);
    p.oval(32.5, 56.5 - kick * .4, 9, 5.4, skin);
    p.oval(26.5, 48, 24, 19, skin);
    p.oval(26.5, 50, 13, 11, const Color(0xFFC8D7EC), edge: null);
    final flap = p.sway(2.4) * .07 + p.sway(16) * .16 * math.max(up, p.energy);
    for (final s in [-1.0, 1.0]) {
      p.around(26 + s * 8, 30, () {
        p.oval(26 + s * 14, 30, 16, 20, skin);
        p.oval(26 + s * 14, 30.5, 10, 13, ear, edge: null);
      }, angle: s * flap, sx: 1 - flap.abs());
    }
    p.oval(26, 30, 24, 22, skin);
    p.eyes(20.5, 31.5, 29);
    p.cheeks(17.5, 34.5, 34, const Color(0xFFFF9EB5));
    // A tromba segura os cordões.
    p.tube(
      Path()
        ..moveTo(26, 34)
        ..cubicTo(26, 46, 40, 47, 47, 37),
      skin,
      5,
    );
  }, dy: -up * 8, angle: p.sway(1.5) * .05 * (1 + up));
}

/// Neutra: cachorrinho com bolinha.
void _dog(PetPen p) {
  const fur = Color(0xFFE7E2DA), spot = Color(0xFF8D8A94);
  const red = Color(0xFFFF6B6B);
  p.around(42, 52, () {
    p.tube(
      Path()
        ..moveTo(42, 53)
        ..quadraticBezierTo(52, 51, 53, 42),
      spot,
      3.6,
    );
  }, angle: p.sway(5) * .14 + p.sway(18) * .25 * math.max(p.energy, p.hump));
  p.torso(fur, const Color(0xFFFFFFFF));
  p.arm(24, 45, .2 + p.hump * .5, fur, 9);
  p.arm(40, 45, .2 + p.hump * .5, fur, 9);
  p.box(24, 38, 16, 4.4, 2, red);
  p.oval(32, 43, 4, 4, const Color(0xFFFFC857));
  // Bolinha quica alto; ele olha para cima e abocanha.
  final ball = p.toss(const Offset(51, 53), Offset(32, 36 - p.hump * 30));
  final x = ball.dx, y = ball.dy;
  p.head(() {
    p.oval(32, 27, 28, 23, fur);
    p.oval(39, 25, 12, 13, spot, edge: null);
    for (final s in [-1.0, 1.0]) {
      p.around(32 + s * 12, 19, () {
        p.oval(32 + s * 15, 26, 9, 18, spot);
      }, angle: s * (-.1 + p.sway(2.4, s) * .05 - p.hump * .5));
    }
    p.oval(32, 33, 15, 11, const Color(0xFFFFFFFF), edge: null);
    final look = -p.hump * 1.6;
    p.eyes(26, 38, 26 + look);
    p.oval(32, 30.4 + look, 5.6, 4, _ink, edge: null);
    if (!p.playing && p.sleep < .5) {
      // Língua de fora, ofegando.
      p.oval(33.5, 37.8 + p.sway(9) * .6, 4, 5.6, const Color(0xFFFF8FA3));
    }
    p.canvas.drawArc(const Rect.fromLTWH(27, 31.5, 5, 4.4), 0, math.pi, false,
        p.stroke(_ink));
    p.canvas.drawArc(const Rect.fromLTWH(32, 31.5, 5, 4.4), 0, math.pi, false,
        p.stroke(_ink));
  }, angle: p.hump * .08, dy: -p.hump * 2);
  p.around(x, y, () {
    p.oval(x, y, 9, 9, const Color(0xFFB8F24A));
    p.canvas.drawArc(Rect.fromCircle(center: Offset(x - 5, y), radius: 4.5), -1,
        2, false, p.stroke(_white, 1.3));
  }, angle: p.a * _tau * 2);
}

/// Natal: rena com pisca-pisca nos chifres.
void _reindeer(PetPen p) {
  const fur = Color(0xFFB8794A), light = Color(0xFFF3DCC0);
  const antler = Color(0xFFE8C79A), red = Color(0xFFFF4D4D);
  const green = Color(0xFF2F9E6B);
  const lights = [Color(0xFFFFD75E), Color(0xFF6FD3FF), Color(0xFF8CE99A)];
  final glow = p.hold;
  p.oval(45, 50, 7, 5, light, angle: -.6 + p.sway(8) * .3 * p.energy);
  p.torso(fur, light);
  p.arm(24, 45, .2 + p.hump * .5, fur, 9);
  p.arm(40, 45, .2 + p.hump * .5, fur, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.tube(
        Path()
          ..moveTo(32 + s * 6, 19)
          ..quadraticBezierTo(32 + s * 8, 10, 32 + s * 15, 5),
        antler,
        2.4,
      );
      p.tube(
        Path()
          ..moveTo(32 + s * 9, 11)
          ..lineTo(32 + s * 7, 4.5),
        antler,
        2.2,
      );
      // As luzinhas trocam de vez, devagar.
      for (var i = 0; i < 2; i++) {
        final x = 32 + s * (i == 0 ? 15 : 7), y = i == 0 ? 4.5 : 3.6;
        final turn = ((p.time * 1.5 + p.a * 4).floor() + i + (s > 0 ? 1 : 0)) % 3;
        if (glow > 0) {
          p.oval(x, y, 10, 10, lights[turn].withValues(alpha: .4 * glow),
              edge: null);
        }
        p.oval(x, y, 5, 5, lights[turn]);
      }
      p.around(32 + s * 11, 24, () {
        p.oval(32 + s * 16, 24, 12, 6.5, fur, angle: s * .25);
      }, angle: s * (p.sway(3, s) * .1 + p.sleep * .4));
    }
    p.oval(32, 28, 25, 24, fur);
    p.oval(32, 35, 17, 12, light, edge: null);
    p.eyes(26, 38, 26);
    if (glow > 0) {
      p.oval(32, 32.5, 8 + 13 * glow, 8 + 13 * glow,
          red.withValues(alpha: .35 * glow), edge: null);
    }
    p.oval(32, 32.5, 7 + glow, 6 + glow, red);
    p.oval(30.8, 31, 2, 1.6, _white, edge: null);
    p.mouth(32, 37.5, 5);
  }, angle: math.sin(p.a * _tau * 2) * .08);
  p.box(22, 40.5, 20, 5, 2.5, green);
  p.oval(32, 46.5, 5.5, 5.5, const Color(0xFFFFC857));
  p.line(32, 47, 32, 49, _ink, 1.2);
}

/// Festa Junina: galinho caipira.
void _rooster(PetPen p) {
  const white = Color(0xFFFFF6E6), red = Color(0xFFE5484D);
  const orange = Color(0xFFFFA63D), straw = Color(0xFFF2C66D);
  const tail = [Color(0xFF2E8B7A), Color(0xFF3E63C9), Color(0xFFE5484D)];
  final sing = p.hold;
  p.line(27, 52, 27, 58, orange, 2.2);
  p.line(35, 52, 35, 58, orange, 2.2);
  p.line(27, 58, 31, 58, orange, 2.2);
  p.line(35, 58, 39, 58, orange, 2.2);
  p.around(31, 52, () {
    for (var i = 0; i < 3; i++) {
      p.around(18, 44, () {
        p.tube(
          Path()
            ..moveTo(19, 44)
            ..quadraticBezierTo(8, 40 - i * 5.0, 7 + i * 3.0, 27 - i * 3.0),
          tail[i],
          4.4,
        );
      }, angle: p.sway(2.4, i * .6) * .07 + p.sway(14) * .06 * p.energy);
    }
    p.oval(29, 44, 29, 21, white);
    // Lencinho xadrez no pescoço.
    p.poly([28, 34, 45, 33, 38, 44], red);
    p.line(33, 36, 40, 40, _white, 1.2);
    p.line(41, 35.5, 36, 41, _white, 1.2);
    p.around(24, 42, () => p.oval(22, 45, 14, 10, const Color(0xFFF1DDBF)),
        angle: p.sway(3) * .1 + sing * (.8 + p.sway(22) * .3));
    p.around(37, 33, () {
      p.oval(38, 24, 18, 21, white);
      p.oval(43, 34.5, 4.5, 7, red);
      p.poly([45, 20, 55.5, 24.5 - sing * 3, 45, 27], orange);
      if (sing > .2) p.poly([45, 26.5, 53, 29 + sing * 2, 45, 31], orange);
      p.eye(41, 22.5, 2.3);
      p.cheeks(37, 37, 28, const Color(0xFFFF9B8A));
    }, angle: -sing * .3 + p.sway(1.8) * .04, dy: p.sleep * 2);
  });
  // O chapéu de palha sobe girando e volta para a cabeça.
  final y = 13.5 - p.hump * 9;
  p.around(37, y, () {
    p.oval(37, y + 2, 27, 6, straw);
    p.shape(
      Path()
        ..moveTo(29, y + 1)
        ..quadraticBezierTo(29, y - 9, 37, y - 9)
        ..quadraticBezierTo(45, y - 9, 45, y + 1)
        ..close(),
      straw,
    );
    p.line(29.5, y, 44.5, y, red, 2.2);
  }, angle: -.12 + p.a * _tau);
  if (sing > .4) {
    for (var i = 0; i < 2; i++) {
      final k = (p.a * 2.4 + i * .5) % 1;
      final x = 54 + k * 5, ny = 22 - i * 5 - k * 10;
      final c = orange.withValues(alpha: 1 - k);
      p.oval(x, ny, 4, 3.2, c, edge: null);
      p.line(x + 1.6, ny, x + 1.6, ny - 6, c, 1.3);
    }
  }
}

/// Jardim: caracol que se esconde no casco.
void _snail(PetPen p) {
  const skin = Color(0xFFFFD8A8), shell = Color(0xFFF783AC);
  const deep = Color(0xFFC2456F), leaf = Color(0xFF69B95A);
  // Entra depressa, some um instante e sai com a flor.
  final hide = !p.playing
      ? 0.0
      : p.a < .2
          ? p.a / .2
          : p.a < .42
              ? 1.0
              : (1 - (p.a - .42) / .22).clamp(0.0, 1.0);
  final out = 1 - Curves.easeInOut.transform(hide);
  final flower = p.a > .42 ? math.min(1.0, (1 - p.a) * 9) : 0.0;
  final crawl = p.sway(3) * 1.2 * (.4 + p.energy);
  p.shape(
    Path()
      ..moveTo(8 + crawl, 58)
      ..quadraticBezierTo(14, 50, 24, 51)
      ..lineTo(28 + 22 * out, 50)
      ..quadraticBezierTo(32 + 27 * out, 52, 30 + 26 * out, 58)
      ..close(),
    skin,
  );
  if (out > .05) {
    p.around(28, 47, () {
      for (final (dx, i) in [(0.0, 0), (8.0, 1)]) {
        final tip = Offset(45 + dx + p.sway(2.4, i * 1.2) * 1.5,
            21 + i * 1.5 + p.sleep * 9);
        p.tube(
          Path()
            ..moveTo(45 + dx * .6, 40)
            ..lineTo(tip.dx, tip.dy + 4),
          skin,
          2.4,
        );
        p.oval(tip.dx, tip.dy, 9, 9, _white);
        p.eye(tip.dx + .6, tip.dy + .4, 2.4);
      }
      p.oval(47, 44, 18, 18, skin);
      p.mouth(50, 45, 5.5);
      p.cheeks(43.5, 54, 47, const Color(0xFFFF9B8A));
      if (flower > 0) {
        p.line(56, 47, 60, 38, leaf, 1.8);
        for (var i = 0; i < 5; i++) {
          final v = i * _tau / 5 + p.a * 4;
          p.oval(60 + math.cos(v) * 3 * flower, 35 + math.sin(v) * 3 * flower,
              4.6 * flower, 4.6 * flower, const Color(0xFF9775FA), edge: null);
        }
        p.oval(60, 35, 3.4 * flower, 3.4 * flower, const Color(0xFFFFD43B),
            edge: null);
      }
    }, sx: out, sy: out);
  }
  p.around(24, 56, () {
    p.oval(24, 37, 34, 34, shell);
    final spiral = Path();
    for (var i = 0; i <= 44; i++) {
      final k = i / 44;
      final v = k * _tau * 2.1 + .5;
      final r = 14.5 * (1 - k * .92);
      final x = 24 + math.cos(v) * r, y = 37 + math.sin(v) * r;
      i == 0 ? spiral.moveTo(x, y) : spiral.lineTo(x, y);
    }
    p.canvas.drawPath(spiral, p.stroke(deep, 3));
    p.oval(16, 27, 6, 4, const Color(0xFFFFC2D6), edge: null, angle: -.6);
  },
      angle: hide > .9 ? math.sin(p.a * 60) * .07 : 0,
      sy: 1 + p.sway(2.4) * .015);
}

/// Cogumelos: ouriço que joga o cogumelo e pega nos espinhos.
void _hedgehog(PetPen p) {
  const spike = Color(0xFF7A5A48), tip = Color(0xFFA98468);
  const face = Color(0xFFFFE3C2), pink = Color(0xFFFF7EB6);
  final bristle = 1 + p.hold * .1 + p.sway(9) * .015 * p.energy;
  void quills(double r, int n, Color c, double turn) {
    final path = Path();
    for (var i = 0; i <= n * 2; i++) {
      final v = turn + i * math.pi / n;
      final k = (i.isEven ? 1.0 : .8) * r * bristle;
      final x = 32 + math.cos(v) * k, y = 37 + math.sin(v) * k * .95;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    p.shape(path..close(), c);
  }

  quills(26, 17, spike, 0);
  quills(21, 14, tip, .2);
  // O cogumelo sobe, dá uma volta e cai espetado no alto da cabeça.
  final y = 9 - p.hump * 6;
  final cap = p.toss(const Offset(53, 53), Offset(32 + 10 * (1 - p.hump), y + 5));
  void mushroom() => p.around(cap.dx, cap.dy, () {
        p.box(cap.dx - 2.4, cap.dy, 4.8, 6.5, 2, const Color(0xFFF6EEDC));
        p.shape(
          Path()
            ..moveTo(cap.dx - 7.5, cap.dy + 1)
            ..cubicTo(cap.dx - 7, cap.dy - 9, cap.dx + 7, cap.dy - 9,
                cap.dx + 7.5, cap.dy + 1)
            ..close(),
          pink,
        );
        p.oval(cap.dx - 2.5, cap.dy - 3, 3, 2.6, _white, edge: null);
        p.oval(cap.dx + 3, cap.dy - 2, 2.2, 2, _white, edge: null);
      }, angle: p.a * _tau);
  if (!p.playing) mushroom();
  p.oval(32, 47, 25, 21, face);
  p.oval(25, 57, 9, 5, spike);
  p.oval(39, 57, 9, 5, spike);
  p.head(() {
    p.oval(20, 28, 7, 7, spike);
    p.oval(44, 28, 7, 7, spike);
    p.shape(
      Path()
        ..moveTo(19, 36)
        ..cubicTo(18, 23, 46, 23, 45, 36)
        ..quadraticBezierTo(41, 46, 32, 46)
        ..quadraticBezierTo(23, 46, 19, 36),
      face,
    );
    p.eyes(26, 38, 34);
    p.oval(32, 38.5, 5.6, 4.4, _ink, edge: null);
    p.mouth(32, 41.5, 4.5);
    p.cheeks(22.5, 41.5, 39, const Color(0xFFFF9B8A));
  });
  p.arm(22, 46, .5 + p.hump * 1.5, face, 8);
  p.arm(42, 46, .5 + p.hump * 1.5, face, 8);
  if (p.playing) mushroom();
}

/// Savana: leãozinho que ruge.
void _lion(PetPen p) {
  const fur = Color(0xFFFFC65C), mane = Color(0xFFC8571B);
  const inner = Color(0xFFE67A2E), light = Color(0xFFFFF0D0);
  final roar = p.hold;
  final wag = p.sway(2.6) * 4 + p.sway(9) * 3 * p.energy;
  p.tube(
    Path()
      ..moveTo(41, 54)
      ..quadraticBezierTo(55, 56, 55 + wag * .4, 42),
    fur,
    2.8,
  );
  p.oval(55 + wag * .4, 39, 8, 10, mane, angle: wag * .05);
  p.torso(fur, light);
  p.arm(24, 45, .2 + roar * .6, fur, 9);
  p.arm(40, 45, .2 + roar * .6, fur, 9);
  p.head(() {
    void tufts(double r, int n, Color c, double turn) {
      final path = Path();
      for (var i = 0; i <= 72; i++) {
        final v = turn + i / 72 * _tau;
        final k = r * (1 + .1 * math.cos(v * n) + roar * .13);
        final x = 32 + math.cos(v) * k, y = 28 + math.sin(v) * k * .94;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      p.shape(path..close(), c);
    }

    tufts(19.5, 11, mane, p.sway(2) * .04);
    tufts(15.5, 10, inner, -p.sway(2) * .04);
    p.oval(21, 18, 8, 8, fur);
    p.oval(43, 18, 8, 8, fur);
    p.oval(32, 28.5, 25, 21, fur);
    p.oval(32, 34, 14, 9.5, light, edge: null);
    if (roar > .4) {
      // Olhos apertados e a boca aberta.
      p.line(23, 26, 28, 27.5, _ink, 1.8);
      p.line(41, 26, 36, 27.5, _ink, 1.8);
      p.oval(32, 36, 10, 5 + roar * 4, _ink, edge: null);
      p.oval(32, 38, 6, 3, const Color(0xFFFF8A9A), edge: null);
      p.poly([28.6, 33.4, 30.6, 33.4, 29.6, 36], _white, edge: null);
      p.poly([33.4, 33.4, 35.4, 33.4, 34.4, 36], _white, edge: null);
    } else {
      p.eyes(26, 38, 27);
      p.mouth(32, 34.5, 5.5);
    }
    p.poly([29, 30, 35, 30, 32, 33], const Color(0xFF8A4A34), edge: null);
    for (final s in [-1.0, 1.0]) {
      p.line(32 + s * 8, 33.5, 32 + s * 14, 32.5, light, 1);
    }
  }, dy: -roar * 1.5);
  if (roar > .4) {
    for (var i = 0; i < 2; i++) {
      final k = (p.a * 4 + i * .5) % 1;
      for (final s in [0.0, math.pi]) {
        p.canvas.drawArc(
          Rect.fromCircle(center: const Offset(32, 34), radius: 24 + k * 7),
          s - .35, .7, false,
          p.stroke(const Color(0xFFFFE9A8).withValues(alpha: 1 - k), 1.8),
        );
      }
    }
  }
}

/// Vinil: coala de fone de ouvido.
void _koala(PetPen p) {
  const fur = Color(0xFF9DA6BC), light = Color(0xFFE9EDF6);
  const phone = Color(0xFFFF9E7A), teal = Color(0xFF6FC3C0);
  // Balança no ritmo; na brincadeira, bem mais.
  final beat = p.sway(5) * (.05 + .05 * p.energy) + math.sin(p.a * _tau * 3) * .16 * p.hold;
  p.torso(fur, light, w: 24);
  p.arm(23, 45, .3 + p.hold * 1.1 + beat * 2, fur, 9);
  // Disco girando na mão.
  p.around(50, 50, () {
    p.oval(50, 50, 17, 17, const Color(0xFF1C1729));
    p.ring(50, 50, 6, const Color(0xFF4A4066), 1);
    p.oval(50, 50, 6, 6, phone, edge: null);
    p.oval(51.8, 50, 1.6, 1.6, _white, edge: null);
  }, angle: p.time * 2.4 + p.a * _tau);
  p.arm(41, 45, 1.1, fur, 9);
  p.around(32, 40, () {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 15, 20, 17, 17, fur);
      p.oval(32 + s * 15, 21, 10, 10, light, edge: null);
    }
    p.oval(32, 28, 29, 25, fur);
    p.canvas.drawArc(const Rect.fromLTWH(15.5, 11, 33, 34), math.pi, math.pi,
        false, p.stroke(_ink, 6));
    p.canvas.drawArc(const Rect.fromLTWH(15.5, 11, 33, 34), math.pi, math.pi,
        false, p.stroke(phone, 3.4));
    p.box(12.5, 24, 7, 13, 3.4, teal);
    p.box(44.5, 24, 7, 13, 3.4, teal);
    // De olhos fechados quando a música pega.
    if (p.hold > .5) {
      for (final x in [25.5, 38.5]) {
        p.canvas.drawArc(
            Rect.fromCenter(center: Offset(x, 27.5), width: 6, height: 4.6),
            math.pi, math.pi, false, p.stroke(_ink, 1.6));
      }
    } else {
      p.eyes(25.5, 38.5, 26.5);
    }
    p.oval(32, 30, 7.4, 9.4, _ink, edge: null);
    p.oval(30.8, 27.4, 2, 2.6, const Color(0xFF6B6478), edge: null);
    p.mouth(32, 36, 5);
    p.cheeks(23.5, 40.5, 33, const Color(0xFFFF9EB5));
  }, angle: beat, dy: p.sway(10).abs() * -1.2 * p.hold + p.sleep * 2);
  if (p.hold > .3) {
    for (var i = 0; i < 3; i++) {
      final k = (p.a * 2 + i / 3) % 1;
      final x = [7.0, 57.0, 12.0][i] + math.sin(k * 6) * 2, y = 24 - k * 18;
      final c = [phone, teal, phone][i].withValues(alpha: 1 - k);
      p.oval(x, y, 4.4, 3.4, c, edge: null);
      p.line(x + 1.8, y, x + 1.8, y - 7, c, 1.4);
    }
  }
}

/// Mapa do Tesouro: papagaio pirata com luneta.
void _parrot(PetPen p) {
  const red = Color(0xFFE2483D), blue = Color(0xFF2F7FC1);
  const yellow = Color(0xFFFFC93C), hat = Color(0xFF2F2A3A);
  const brass = Color(0xFFE0B04A);
  final look = p.hold;
  p.line(10, 57, 54, 57, const Color(0xFF8A5A34), 4);
  p.around(28, 52, () {
    p.poly([18, 46, 9, 63, 15, 64, 25, 52], blue);
    p.poly([20, 48, 15, 62, 20, 62, 27, 52], red);
    p.oval(29, 41, 25, 30, red);
    p.oval(33, 44, 14, 20, yellow, edge: null);
    p.oval(28, 56.5, 6, 4, brass);
    p.oval(35, 56.5, 6, 4, brass);
    p.head(() {
      p.oval(31, 24, 25, 22, red);
      p.oval(36, 25, 14, 13, _white, edge: null);
      p.shape(
        Path()
          ..moveTo(39, 21)
          ..cubicTo(51, 20, 53, 30, 46, 36)
          ..quadraticBezierTo(46, 29, 38, 29)
          ..close(),
        const Color(0xFFF7E3BD),
      );
      p.poly([38, 29.5, 45, 31, 40, 34], _ink, edge: null);
      p.eye(35, 24, 2.5);
      p.cheeks(28, 28, 30, const Color(0xFFFF9B8A));
      // Chapéu de pirata com um X.
      p.shape(
        Path()
          ..moveTo(12, 17)
          ..quadraticBezierTo(17, 14, 19, 6)
          ..quadraticBezierTo(31, -1, 43, 6)
          ..quadraticBezierTo(45, 14, 50, 17)
          ..quadraticBezierTo(31, 11, 12, 17),
        hat,
      );
      p.line(29, 5, 34, 10, _white, 1.8);
      p.line(34, 5, 29, 10, _white, 1.8);
    }, angle: -look * .08);
    // A asa ergue a luneta, que se estica em três partes.
    p.around(36, 27, () {
      final n = 1 + look * 2;
      for (var i = 2; i >= 0; i--) {
        final x = 37 + i * 6.5 * (n - 1) / 2;
        p.box(x, 21.5 - i * .7, 8, 6 + i * 1.4, 1.2, i.isEven ? brass : hat);
      }
    }, dx: (1 - look) * 7, dy: (1 - look) * 24,
        angle: (1 - look) * .5 + p.sway(3) * .06 * look);
    p.around(22, 36, () => p.oval(20, 44, 11, 20, blue, angle: .15),
        angle: p.sway(3) * .05 + p.energy * p.sway(16).abs() * .5);
    p.around(38, 38, () => p.oval(41, 43, 8, 16, blue, angle: -.4),
        angle: -look * 1.5);
  }, angle: p.sway(1.8) * .04);
}

/// Origami: tsuru de papel que vira folha e se dobra de novo.
void _crane(PetPen p) {
  const a = Color(0xFFFF7A52), b = Color(0xFFD9431E), c = Color(0xFFFFB79F);
  final open = p.hold;
  if (open > .5) {
    // Folha aberta, com as marcas das dobras.
    final s = (open - .5) * 2;
    p.around(32, 34, () {
      p.poly([32, 10, 56, 34, 32, 58, 8, 34], a);
      p.poly([32, 10, 56, 34, 32, 34], c, edge: null);
      p.poly([32, 58, 8, 34, 32, 34], b, edge: null);
      for (final (x1, y1, x2, y2) in [
        (32.0, 10.0, 32.0, 58.0), (8.0, 34.0, 56.0, 34.0),
        (20.0, 22.0, 44.0, 46.0), (44.0, 22.0, 20.0, 46.0),
      ]) {
        p.line(x1, y1, x2, y2, _ink.withValues(alpha: .35), 1);
      }
      p.eyes(26, 38, 32);
      p.mouth(32, 37, 5);
    }, sx: .45 + s * .5, sy: .45 + s * .5, angle: math.sin(p.a * _tau) * .5);
    return;
  }
  final fold = 1 - open * 1.1;
  final flap = p.sleep > .5
      ? 9.0
      : p.sway(4.5 + p.energy * 5) * (6 + 3 * p.energy);
  p.around(32, 38, () {
    p.poly([31, 38, 21, 14 + flap, 40, 36], b);
    p.poly([24, 40, 3, 27, 27, 46], c);
    p.poly([38, 40, 52, 18, 44, 45], c);
    p.poly([52, 18, 62, 23.5, 50, 24.5], a);
    p.poly([20, 39, 45, 39, 33, 53], a);
    p.poly([33, 53, 45, 39, 32, 40], b, edge: null);
    p.poly([25, 40, 36, 9 + flap, 42, 41], a);
    p.line(36, 9 + flap, 33, 40, _ink.withValues(alpha: .35), 1);
    p.eye(52.5, 21.6, 1.5);
    p.cheeks(50, 50, 25, const Color(0xFFFF6B8B));
  }, sx: fold, sy: fold, angle: p.sway(1.8) * .06);
}

/// Jurássico: dinossaurinho que ainda mora na casca do ovo.
void _dino(PetPen p) {
  const skin = Color(0xFF7CC65A), belly = Color(0xFFE4F3B4);
  const shell = Color(0xFFFFF4DC), spot = Color(0xFFFFA24C);
  final hide = p.hold;
  // Treme dentro do ovo, e a tampa voa quando ele sai.
  final shake = math.sin(p.a * _tau * 9) * .07 * hide;
  final lid = p.playing && p.a > .72 ? math.sin((p.a - .72) / .28 * math.pi) : 0.0;
  p.around(32, 56, () {
    if (hide < .92) {
      // Só aparece da borda da casca para cima.
      p.canvas.save();
      p.canvas.clipRect(const Rect.fromLTRB(-10, -30, 74, 53));
      p.around(32, 46, () {
        p.tube(
          Path()
            ..moveTo(42, 50)
            ..quadraticBezierTo(56, 50, 57, 40 + p.sway(3) * 2),
          skin,
          5,
        );
        for (var i = 0; i < 3; i++) {
          p.poly([16.5 + i * 1.5, 24 + i * 7, 10.5 + i * 2, 25 + i * 7,
            17 + i * 1.5, 30 + i * 7], spot);
        }
        p.oval(31, 42, 24, 26, skin);
        p.oval(33, 44, 14, 20, belly, edge: null);
        p.head(() {
          p.oval(30, 24, 28, 23, skin);
          p.oval(41, 28, 20, 14, skin);
          p.oval(40, 27, 17, 11, skin, edge: null);
          p.eye(31, 22, 2.8);
          p.eye(42, 21.5, 2.6);
          p.oval(46.5, 26, 1.5, 1.8, _ink, edge: null);
          p.line(35, 31, 47, 31, _ink, 1.4);
          p.poly([38, 31.4, 41, 31.4, 39.5, 34], _white, edge: null);
          p.cheeks(26, 48, 29, const Color(0xFFFF9B8A));
        }, dy: 1);
        p.arm(40, 40, .9 + p.sway(4) * .1, skin, 6);
      }, dy: hide * 16, sx: 1 - hide * .3, sy: 1 - hide * .3);
      p.canvas.restore();
    }
    // Metade de baixo da casca.
    final cup = Path()..moveTo(14, 44);
    for (var i = 1; i <= 6; i++) {
      cup.lineTo(14 + i * 6, i.isOdd ? 48 : 43);
    }
    cup.cubicTo(50, 62, 14, 62, 14, 44);
    p.shape(cup..close(), shell);
    p.oval(24, 53, 5, 4, spot, edge: null);
    p.oval(39, 52, 6, 4.4, spot, edge: null);
    // A tampa: chapéu quando ele está fora, ovo fechado quando está dentro.
    p.around(32, 14, () {
      final cap = Path()..moveTo(14, 14);
      for (var i = 1; i <= 6; i++) {
        cap.lineTo(14 + i * 6, i.isOdd ? 18 : 13);
      }
      cap.cubicTo(47, -10, 17, -10, 14, 14);
      p.shape(cap..close(), shell);
      p.oval(26, 4, 5, 4, spot, edge: null);
      p.oval(37, 9, 4.4, 3.6, spot, edge: null);
    }, sx: .62 + .38 * hide, sy: .62 + .38 * hide,
        dx: -3 * (1 - hide), dy: hide * 30 - lid * 7 + 1,
        angle: -.12 * (1 - hide) + lid * .5);
  }, angle: shake);
}

/// Relojoaria: hamster que corre dentro da engrenagem.
void _hamster(PetPen p) {
  const fur = Color(0xFFF2B56B), light = Color(0xFFFFF3E0);
  const brass = Color(0xFFD9A441), dark = Color(0xFF8A6224);
  final run = p.hold;
  final turn = -p.a * _tau * 2;
  p.poly([20, 59, 32, 34, 44, 59, 39, 59, 32, 44, 25, 59], dark);
  p.around(32, 32, () {
    final rim = Path()..fillType = PathFillType.evenOdd;
    for (var i = 0; i < 14; i++) {
      for (final (d, k) in [(-.3, 26.5), (-.18, 30.0), (.18, 30.0), (.3, 26.5)]) {
        final v = (i + d) / 14 * _tau;
        final x = 32 + math.cos(v) * k, y = 32 + math.sin(v) * k;
        i == 0 && d == -.3 ? rim.moveTo(x, y) : rim.lineTo(x, y);
      }
    }
    rim.close();
    p.canvas.drawCircle(const Offset(32, 32), 23, p.fill(const Color(0x33E9B95F)));
    rim.addOval(Rect.fromCircle(center: const Offset(32, 32), radius: 22.5));
    p.shape(rim, brass);
    for (var i = 0; i < 14; i++) {
      final v = i / 14 * _tau;
      p.oval(32 + math.cos(v) * 24.8, 32 + math.sin(v) * 24.8, 1.8, 1.8, dark, edge: null);
    }
  }, angle: turn);
  final step = math.sin(p.a * _tau * 9);
  p.around(32, 50, () {
    // Pezinhos trocando de lugar.
    p.oval(26 + step * 4 * run, 53, 7, 4, const Color(0xFFFF9FA8));
    p.oval(38 - step * 4 * run, 53, 7, 4, const Color(0xFFFF9FA8));
    p.oval(32, 44, 24, 19, fur);
    p.oval(32, 46, 15, 13, light, edge: null);
    p.arm(23, 42, .6 + step * .8 * run, fur, 6);
    p.arm(41, 42, .6 - step * .8 * run, fur, 6);
    p.around(32, 32, () {
      p.oval(21, 20, 8, 8, fur);
      p.oval(43, 20, 8, 8, fur);
      p.oval(21, 20.5, 4, 4, const Color(0xFFFF9FA8), edge: null);
      p.oval(43, 20.5, 4, 4, const Color(0xFFFF9FA8), edge: null);
      p.oval(32, 28, 28, 21, fur);
      p.oval(24.5, 32, 11, 9, light, edge: null);
      p.oval(39.5, 32, 11, 9, light, edge: null);
      p.eyes(26, 38, 27);
      p.oval(32, 29.6, 3, 2.2, const Color(0xFFE2707C), edge: null);
      p.mouth(32, 32, 4.5);
      p.cheeks(21.5, 42.5, 32, const Color(0xFFFF9B8A));
    }, angle: p.sway(2) * .03 + run * .06, dy: p.sleep * 1.5);
  }, dy: -step.abs() * 2.4 * run, sy: 1 + p.sway(3) * .01);
}

/// Biblioteca: toupeira de óculos com um livro.
void _mole(PetPen p) {
  const fur = Color(0xFF6B5B7B), light = Color(0xFFB9A8C4);
  const cover = Color(0xFFC0453E), paper = Color(0xFFFFF6E3);
  const gold = Color(0xFFEFC66A), pink = Color(0xFFFF9FA8);
  p.torso(fur, light, w: 25);
  p.head(() {
    p.oval(18.5, 20, 6, 6, fur);
    p.oval(45.5, 20, 6, 6, fur);
    p.oval(32, 26, 31, 25, fur);
    p.oval(32, 32, 16, 10, light, edge: null);
    for (final x in [25.0, 39.0]) {
      p.oval(x, 25, 11.5, 11.5, _white, edge: null);
      // Acompanha as linhas do livro.
      p.eye(x + p.sway(2.4) * .8, 26 + p.hold * .8, 2.3);
      p.ring(x, 25, 5.9, _ink, 3);
      p.ring(x, 25, 5.9, gold, 1.5);
    }
    p.line(30.6, 24.5, 33.4, 24.5, gold, 1.6);
    p.oval(32, 31, 7, 5, pink);
    p.mouth(32, 34.5, 4.5);
  }, dy: p.sway(2) * .4);
  // Livro aberto, com a página virando na brincadeira.
  p.around(32, 50, () {
    for (final s in [-1.0, 1.0]) {
      p.poly([32, 44, 32 + s * 17, 41, 32 + s * 17, 55, 32, 58], cover);
      p.poly([32, 43, 32 + s * 15, 40, 32 + s * 15, 52.5, 32, 55.5], paper);
      for (var i = 0; i < 3; i++) {
        p.line(32 + s * 3.5, 45.4 + i * 3, 32 + s * 12, 43.7 + i * 3, light, 1);
      }
    }
    if (p.playing) {
      final k = (p.a * 4) % 1;
      final x = math.cos(k * math.pi) * 15, lift = math.sin(k * math.pi) * 8;
      p.poly([32, 43, 32 + x, 40 - lift, 32 + x, 52.5 - lift, 32, 55.5], paper);
    }
  }, angle: p.sway(1.6) * .02);
  p.oval(15.5, 50, 7, 6, pink);
  p.oval(48.5, 50, 7, 6, pink);
  if (p.hold > .2) {
    for (var i = 0; i < 4; i++) {
      final k = (p.a * 2 + i / 4) % 1;
      final x = 14.0 + i * 12 + math.sin(k * 6 + i) * 3, y = 38 - k * 34;
      final c = gold.withValues(alpha: (1 - k) * p.hold.clamp(0.0, 1.0));
      if (i.isEven) {
        p.line(x - 2.4, y + 3, x, y - 3, c, 1.6);
        p.line(x, y - 3, x + 2.4, y + 3, c, 1.6);
        p.line(x - 1.4, y + 1, x + 1.4, y + 1, c, 1.3);
      } else {
        p.star(x, y, 3.2, c);
      }
    }
  }
}

/// Trem: texugo maquinista na locomotiva.
void _badger(PetPen p) {
  const fur = Color(0xFF5E6675), white = Color(0xFFFFF7EC);
  const red = Color(0xFFD33A32), iron = Color(0xFF38424C);
  const brass = Color(0xFFE7B84E), cap = Color(0xFF2F6F9A);
  final puff = p.hold;
  final chug = p.sway(7).abs() * .6 + math.sin(p.a * _tau * 8).abs() * 1.6 * puff;
  // Fumaça: um fiapo parado, nuvens na brincadeira.
  final n = puff > .1 ? 5 : 2;
  for (var i = 0; i < n; i++) {
    final k = (p.time * .35 + p.a * 2 + i / n) % 1;
    p.oval(51 + math.sin(k * 5 + i) * 2.5, 28 - k * 22, 5 + k * 8, 5 + k * 7,
        _white.withValues(alpha: (.35 + .55 * puff) * (1 - k)), edge: null);
  }
  p.around(32, 56, () {
    p.around(24, 40, () {
      p.oval(12.5, 17, 7.5, 7.5, fur);
      p.oval(35.5, 17, 7.5, 7.5, fur);
      p.oval(24, 25, 29, 24, white);
      // As duas listras do texugo.
      for (final s in [-1.0, 1.0]) {
        p.shape(
          Path()
            ..moveTo(24 + s * 4, 13.6)
            ..quadraticBezierTo(24 + s * 10, 13, 24 + s * 12.4, 18.5)
            ..quadraticBezierTo(24 + s * 12, 30, 24 + s * 6, 32)
            ..quadraticBezierTo(24 + s * 3, 24, 24 + s * 4, 13.6),
          fur,
          edge: null,
        );
        if (p.blinking || p.sleep > .5) {
          p.line(24 + s * 7 - 2.4, 25.5, 24 + s * 7 + 2.4, 25.5, _white, 1.6);
        } else {
          p.oval(24 + s * 7, 25, 5.4, 6, _white, edge: null);
          p.oval(24 + s * 6.7, 25.3, 3.8, 4.6, _ink, edge: null);
          p.oval(24 + s * 6.7 + .9, 24, 1.4, 1.4, _white, edge: null);
        }
      }
      p.oval(24, 30, 6, 4.4, _ink, edge: null);
      p.mouth(24, 33, 5);
      p.box(12, 6.5, 24, 9, 4, cap);
      p.box(10, 13, 28, 4, 2, iron);
      p.oval(24, 10.5, 4.5, 4.5, brass);
    }, angle: p.sway(2) * .03, dy: p.sleep * 1.5);
    // Cabine e caldeira.
    p.box(7, 37, 32, 17, 3, red);
    p.box(34, 40, 23, 13, 5, iron);
    p.box(47, 29, 8, 12, 1.5, iron);
    p.box(45, 27, 12, 4, 1.5, brass);
    p.oval(57, 46.5, 5, 9, brass);
    p.oval(16, 45, 6, 6, brass);
    // Puxa a cordinha do apito.
    p.line(37, 20, 37, 34 + puff * 5, brass, 1.6);
    p.oval(37, 35 + puff * 5, 7, 6, fur);
    p.oval(9, 38, 7, 6, fur);
  }, dy: -chug);
  for (final x in [15.0, 30.0, 47.0]) {
    p.around(x, 54, () {
      p.oval(x, 54, 11, 11, iron);
      p.oval(x, 54, 5.5, 5.5, brass, edge: null);
      p.line(x - 4, 54, x + 4, 54, brass, 1.4);
    }, angle: p.time * .8 + p.a * _tau * 3);
  }
}

/// Zen: tartaruga que levita meditando.
void _turtle(PetPen p) {
  const skin = Color(0xFF9CCB7C), shell = Color(0xFF5F8F55);
  const plate = Color(0xFF7DAE68), belly = Color(0xFFF3E7B8);
  const stone = Color(0xFF8C958F);
  final up = p.hold;
  final lift = -up * 9 + p.sway(3) * 1.2 * up;
  // Pedrinhas: empilhadas ao lado, em órbita quando ela medita.
  void pebble(int i, bool front) {
    final v = p.a * _tau * 2 + i * _tau / 3;
    if (up > .05 && (math.sin(v) > 0) != front) return;
    if (up <= .05 && !front) return;
    final rest = Offset(55, 56.0 - i * 4.6);
    final orbit = Offset(32 + math.cos(v) * 28, 36 + math.sin(v) * 7);
    final o = Offset.lerp(rest, orbit, up)!;
    p.oval(o.dx, o.dy, 10 - i * 2.0, 5.4, i == 1 ? plate : stone);
  }

  for (var i = 0; i < 3; i++) {
    pebble(i, false);
  }
  if (up > .1) {
    for (var i = 0; i < 2; i++) {
      final k = (p.a * 2 + i / 2) % 1;
      p.canvas.drawOval(
        Rect.fromCenter(center: const Offset(32, 57), width: 16 + k * 34, height: 3 + k * 6),
        p.stroke(plate.withValues(alpha: (1 - k) * .8), 1.4),
      );
    }
  }
  p.around(32, 40, () {
    p.oval(32, 40, 36, 32, shell);
    for (final (x, y) in [(18.0, 33.0), (46.0, 33.0), (16.5, 43.0), (47.5, 43.0)]) {
      p.oval(x, y, 5.5, 6.5, plate, edge: null);
    }
    p.oval(32, 43, 25, 24, belly);
    p.line(21, 43, 43, 43, const Color(0xFFD9C98C), 1.2);
    p.line(32, 34, 32, 54, const Color(0xFFD9C98C), 1.2);
    // Perninhas cruzadas.
    p.oval(24.5, 54.5, 16, 6.5, skin, angle: .16);
    p.oval(39.5, 54.5, 16, 6.5, skin, angle: -.16);
    // Bracinhos nos joelhos; sobem para o mudra na meditação.
    p.arm(20, 42, .9 - up * .1, skin, 9);
    p.arm(44, 42, .9 - up * .1, skin, 9);
    p.head(() {
      p.oval(32, 23, 25, 22, skin);
      p.oval(26, 15.5, 4, 3, plate, edge: null);
      p.oval(33, 14.6, 4.6, 3, plate, edge: null);
      if (up > .4) {
        for (final x in [26.0, 38.0]) {
          p.canvas.drawArc(
              Rect.fromCenter(center: Offset(x, 22), width: 6, height: 5),
              0, math.pi, false, p.stroke(_ink, 1.6));
        }
      } else {
        p.eyes(26, 38, 22.5);
      }
      p.mouth(32, 27, 5.5);
      p.cheeks(22.5, 41.5, 27, const Color(0xFFFF9B8A));
    });
  }, dy: lift);
  for (var i = 0; i < 3; i++) {
    pebble(i, true);
  }
}

/// Gatinhos: gatinho laranja que não resiste a uma caixa.
void _boxCat(PetPen p) {
  const fur = Color(0xFFF5A54A), dark = Color(0xFFD9772B);
  const light = Color(0xFFFFF1DC), pink = Color(0xFFFF9FA8);
  const card = Color(0xFFD9A066), shade = Color(0xFFB97F48);
  // Some na caixa, deixa só as orelhas, e volta num pulo.
  final out = p.playing && p.a > .62 ? math.sin((p.a - .62) / .38 * math.pi) : 0.0;
  final hide = p.playing ? (p.a < .62 ? (p.a / .14).clamp(0.0, 1.0) : (1 - (p.a - .62) / .1).clamp(0.0, 1.0)) : 0.0;
  final peek = hide * (1 - .32 * math.max(0, math.sin(p.a * _tau * 2.4)));
  // Fundo da caixa, atrás do gato.
  p.poly([13, 40, 51, 40, 48, 46, 16, 46], shade);
  p.canvas.save();
  p.canvas.clipRect(const Rect.fromLTRB(-10, -40, 74, 47));
  p.around(32, 46, () {
    final wag = p.sway(2.6) * 4 + p.sway(9) * 3 * p.energy;
    if (hide < .4) {
      p.tube(
        Path()
          ..moveTo(44, 46)
          ..quadraticBezierTo(56, 40, 53 + wag, 24),
        dark,
        5,
      );
    }
    p.oval(32, 44, 24, 26, fur);
    p.oval(32, 46, 13, 20, light, edge: null);
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        final flick = s > 0 ? p.sway(5).clamp(.9, 1.0) * 3 - 2.7 : 0.0;
        p.poly([32 + s * 14, 25, 32 + s * (13 + flick), 7, 32 + s * 3, 15], fur);
        p.poly([32 + s * 11.6, 20, 32 + s * (11.4 + flick), 11.5, 32 + s * 6, 15.6], pink,
            edge: null);
      }
      p.oval(32, 25, 30, 24, fur);
      // Listras de tigrinho.
      for (final (x, h) in [(-4.5, 4.0), (0.0, 5.5), (4.5, 4.0)]) {
        p.line(32 + x, 14.4, 32 + x * .8, 14.4 + h, dark, 2);
      }
      for (final s in [-1.0, 1.0]) {
        p.line(32 + s * 14, 26, 32 + s * 10.5, 26.4, dark, 1.8);
        p.line(32 + s * 13.4, 30, 32 + s * 10.5, 29.6, dark, 1.8);
      }
      p.oval(28.6, 31, 8, 6, light, edge: null);
      p.oval(35.4, 31, 8, 6, light, edge: null);
      p.eyes(25.5, 38.5, 25, 2.7);
      p.poly([30.4, 28.2, 33.6, 28.2, 32, 30], pink, edge: null);
      p.mouth(32, 31, 5);
      p.cheeks(22, 42, 29.5, const Color(0xFFFF8E8E));
      for (final s in [-1.0, 1.0]) {
        p.line(32 + s * 9, 30.6, 32 + s * 18, 29.4, _ink.withValues(alpha: .55), .9);
        p.line(32 + s * 9, 32.4, 32 + s * 17.6, 33.2, _ink.withValues(alpha: .55), .9);
      }
    });
  }, dy: peek * 31 - out * 9, sx: 1 + hide * .02, sy: 1 + out * .06);
  p.canvas.restore();
  // Frente da caixa, com abas e um coração.
  final shake = math.sin(p.a * _tau * 8) * .035 * hide;
  p.around(32, 58, () {
    p.poly([12, 44, 52, 44, 49, 59, 15, 59], card);
    p.poly([12, 44, 4, 49, 8, 52, 15, 47], shade);
    p.poly([52, 44, 60, 49, 56, 52, 49, 47], shade);
    p.shape(
      Path()
        ..moveTo(32, 56)
        ..cubicTo(24, 51, 28, 46.5, 32, 50)
        ..cubicTo(36, 46.5, 40, 51, 32, 56)
        ..close(),
      const Color(0xFFD9697F),
      edge: null,
    );
  }, angle: shake);
  // Patinhas na borda quando ele está fora.
  if (hide < .5) {
    p.oval(23, 44, 7.5, 5.5, light);
    p.oval(41, 44, 7.5, 5.5, light);
  }
}

/// Sorveteria: vaquinha com casquinha.
void _cow(PetPen p) {
  const white = Color(0xFFFFFCF6), spot = Color(0xFF6B4A3E);
  const pink = Color(0xFFFFB3BF), horn = Color(0xFFF2DDB4);
  final lick = p.hold;
  p.tube(
    Path()
      ..moveTo(21, 50)
      ..quadraticBezierTo(9, 48, 9 + p.sway(3) * 3, 38),
    white,
    2.4,
  );
  p.oval(9 + p.sway(3) * 3, 36, 5, 6, spot);
  p.torso(white, const Color(0xFFFFE3E0), w: 25);
  p.oval(24, 45, 7, 8, spot, edge: null);
  p.arm(23, 45, .3, white, 9);
  final near = Offset(52 - lick * 4, 43 - lick * 6);
  void cone() => p.around(near.dx, near.dy, () {
        p.poly([near.dx - 5, near.dy, near.dx + 5, near.dy, near.dx, near.dy + 13],
            const Color(0xFFE2A65A));
        p.oval(near.dx, near.dy - 3, 12, 10, const Color(0xFFFF9EC0));
        // A bola de cima diminui a cada lambida e volta no fim.
        final k = 1 - .3 * lick * (.5 + .5 * math.sin(p.a * _tau * 3));
        p.oval(near.dx, near.dy - 9.5, 10 * k, 9 * k, const Color(0xFF9BDCC4));
        p.oval(near.dx, near.dy - 14.5 * (.4 + .6 * k), 3.4, 3.4, const Color(0xFFE23B4E));
      }, angle: -.12 - lick * .2);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 7, 14, 32 + s * 12, 6, 32 + s * 13, 16], horn);
      p.oval(32 + s * 17, 20, 11, 7, s < 0 ? spot : white, angle: s * .3);
      p.oval(32 + s * 17, 20.4, 6, 3.4, pink, edge: null, angle: s * .3);
    }
    p.oval(32, 24, 28, 25, white);
    p.shape(
      Path()
        ..moveTo(20, 17)
        ..quadraticBezierTo(23, 11.6, 30, 12)
        ..quadraticBezierTo(31, 22, 25, 27)
        ..quadraticBezierTo(18, 26, 20, 17),
      spot,
      edge: null,
    );
    p.eyes(25.5, 38.5, 22.5, 2.5);
    p.oval(32, 31.5, 21, 12, pink);
    p.oval(28, 30.5, 2, 2.6, const Color(0xFFB4697A), edge: null);
    p.oval(36, 30.5, 2, 2.6, const Color(0xFFB4697A), edge: null);
    if (lick > .3) {
      final reach = 4 + 3 * math.sin(p.a * _tau * 3).abs();
      p.shape(
        Path()
          ..moveTo(35, 34.4)
          ..quadraticBezierTo(39 + reach, 33, 40 + reach, 30.5)
          ..quadraticBezierTo(43 + reach, 35, 35.5, 37)
          ..close(),
        const Color(0xFFFF7E92),
      );
    } else {
      p.mouth(32, 33.4, 5);
    }
    p.cheeks(21, 43, 28, const Color(0xFFFF9B8A));
  }, angle: lick * .09);
  cone();
  p.arm(42, 45, .8 + lick * .4, white, 10);
}

/// Laboratório: axolote cientista que muda de cor com a poção.
void _axolotl(PetPen p) {
  const rose = Color(0xFFFFB6CB), gill = Color(0xFFFF6F9C);
  const coat = Color(0xFFF6FAFB);
  const potion = [Color(0xFFB4F04C), Color(0xFF6FD3FF), Color(0xFFB79CF0), Color(0xFFFFC76B)];
  final turn = p.a * 4;
  final mix = Color.lerp(potion[turn.floor() % 4], potion[(turn.floor() + 1) % 4], turn % 1)!;
  final skin = Color.lerp(rose, mix, p.hold * .75)!;
  final frill = Color.lerp(gill, Color.lerp(mix, _ink, .25), p.hold * .75)!;
  p.tube(
    Path()
      ..moveTo(40, 54)
      ..quadraticBezierTo(54, 57, 56, 46 + p.sway(3) * 3),
    skin,
    6,
  );
  p.torso(coat, const Color(0xFFE3ECEF), w: 24);
  p.line(32, 41, 32, 56, const Color(0xFF9FB4BC), 1.2);
  p.oval(35, 46, 1.6, 1.6, const Color(0xFF9FB4BC), edge: null);
  p.oval(35, 51, 1.6, 1.6, const Color(0xFF9FB4BC), edge: null);
  p.arm(42, 45, .5, coat, 8);
  p.head(() {
    // Brânquias de pluma, três de cada lado.
    for (final s in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final sway = p.sway(2.4 + i * .3, i * 1.0) * 1.6;
        final x = 32 + s * 14, y = 18.0 + i * 6;
        final ex = x + s * (11 - i * .8), ey = y - 7 + i * 5 + sway;
        p.tube(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + s * 6, y - 1, ex, ey),
          frill,
          3.2,
        );
      }
    }
    p.oval(32, 24, 33, 24, skin);
    p.eyes(21.5, 42.5, 24, 2.3);
    p.line(28.6, 29.2, 35.4, 29.2, _ink, 1.4);
    p.mouth(32, 29, 6);
    p.cheeks(20, 44, 29, gill);
    // Óculos de proteção na testa; descem na hora de misturar.
    p.around(32, 14, () {
      p.line(17, 15, 47, 15, const Color(0xFF38424C), 2.6);
      for (final x in [25.5, 38.5]) {
        p.oval(x, 14.5, 11, 9.5, const Color(0xFFBDEBFA));
        p.line(x - 2.6, 16, x + 1, 12.4, _white, 1.4);
      }
    }, dy: p.hold * 8.5, sx: 1 + p.hold * .15);
  });
  // Frasco na mão, balançando.
  final o = Offset(17, 47 - p.hold * 3);
  p.arm(24, 45, .9 + p.hold * .4, coat, 8);
  p.around(o.dx, o.dy, () {
    final glass = Path()
      ..moveTo(o.dx - 2.4, o.dy - 9)
      ..lineTo(o.dx - 2.4, o.dy - 4)
      ..lineTo(o.dx - 7.5, o.dy + 6)
      ..quadraticBezierTo(o.dx - 7.5, o.dy + 8.5, o.dx - 5, o.dy + 8.5)
      ..lineTo(o.dx + 5, o.dy + 8.5)
      ..quadraticBezierTo(o.dx + 7.5, o.dy + 8.5, o.dx + 7.5, o.dy + 6)
      ..lineTo(o.dx + 2.4, o.dy - 4)
      ..lineTo(o.dx + 2.4, o.dy - 9)
      ..close();
    p.shape(glass, const Color(0xFFE6F7F6));
    p.canvas.save();
    p.canvas.clipPath(glass);
    p.canvas.drawRect(Rect.fromLTRB(o.dx - 9, o.dy + 1, o.dx + 9, o.dy + 9), p.fill(mix));
    p.canvas.restore();
    p.shape(glass, const Color(0x00000000));
  }, angle: math.sin(p.a * _tau * 5) * .3 * p.hold);
  if (p.hold > .2) {
    for (var i = 0; i < 4; i++) {
      final k = (p.a * 2.5 + i / 4) % 1;
      p.oval(o.dx + math.sin(k * 7 + i) * 4, o.dy - 10 - k * 24, 3 + k * 6, 3 + k * 6,
          mix.withValues(alpha: (1 - k) * .9), edge: null);
    }
  }
}

/// Arco-íris: unicórnio que empina.
void _unicorn(PetPen p) {
  const coat = Color(0xFFFFFFFF), soft = Color(0xFFF1E6FF);
  const mane = [Color(0xFFFF8FB5), Color(0xFFB79CF0), Color(0xFF7CC4F5)];
  const bows = [
    Color(0xFFFF7A85), Color(0xFFFFB05C), Color(0xFFFFE07A), //
    Color(0xFF8FDE9A), Color(0xFF7CC4F5), Color(0xFFB79CF0),
  ];
  final rear = p.hold;
  // O arco-íris nasce atrás dele.
  if (rear > .02) {
    for (var i = 0; i < 6; i++) {
      p.canvas.drawArc(
        Rect.fromCircle(center: const Offset(32, 50), radius: 30 - i * 2.3),
        math.pi,
        math.pi * (p.a * 2.4).clamp(0.0, 1.0),
        false,
        p.stroke(bows[i].withValues(alpha: rear), 2.6),
      );
    }
  }
  p.around(24, 58, () {
    final wag = p.sway(2.4) * 3;
    for (var i = 0; i < 3; i++) {
      p.tube(
        Path()
          ..moveTo(19, 42)
          ..quadraticBezierTo(8 - i * 1.0, 40 + i * 4, 9 + i * 2.5 + wag, 53 - i * 1.5),
        mane[i],
        3.4,
      );
    }
    for (final (x, lift) in [(22.0, 0.0), (28.0, 0.0), (36.0, 1.0), (41.0, .7)]) {
      p.around(x, 48, () {
        p.box(x - 2.8, 46, 5.6, 12, 2.4, coat);
        p.box(x - 2.8, 55, 5.6, 3.6, 1.4, mane[1]);
      }, angle: -lift * rear * (.8 + .25 * math.sin(p.a * _tau * 5)));
    }
    p.oval(31, 43, 29, 18, coat);
    p.oval(31, 47, 18, 8, soft, edge: null);
    p.around(40, 38, () {
      p.poly([44, 11, 49, -1, 50, 12], const Color(0xFFFFD166));
      p.line(45.4, 8, 49.6, 6.6, const Color(0xFFD99A2B), 1);
      p.poly([36, 15, 35, 6, 42, 12], coat);
      p.poly([37.4, 13, 37, 8.6, 40.4, 11.8], mane[0], edge: null);
      p.oval(44, 23, 26, 23, coat);
      p.oval(53, 28, 13, 11, soft);
      p.oval(56, 27, 1.6, 2, const Color(0xFF8D7BD6), edge: null);
      p.eye(46, 22, 2.9);
      p.mouth(52, 31, 4);
      p.cheeks(41, 41, 27.5, const Color(0xFFFF9EC0));
      for (var i = 0; i < 4; i++) {
        p.oval(40 - i * 2.8, 12.5 + i * 6.5, 11, 10.5, mane[i % 3]);
      }
      p.oval(44, 12.5, 9, 7, mane[0]);
    }, angle: p.sway(2) * .03 - p.sleep * -.06);
  }, angle: -rear * .22, sx: .88, sy: .88);
  if (rear > .3) {
    for (var i = 0; i < 4; i++) {
      final k = (p.a * 2 + i / 4) % 1;
      p.star(8 + i * 16 + math.sin(k * 5) * 2, 22 - k * 18, 2.6,
          bows[i].withValues(alpha: 1 - k));
    }
  }
}

/// Cinema: suricato de óculos 3D com um baldão de pipoca.
void _meerkat(PetPen p) {
  const fur = Color(0xFFD9B07A), light = Color(0xFFFFF0D6);
  const dark = Color(0xFF6B4A34), red = Color(0xFFE2483D);
  const corn = Color(0xFFFFF3D0);
  final fun = p.hold;
  p.tube(
    Path()
      ..moveTo(38, 55)
      ..quadraticBezierTo(52, 57, 55, 47 + p.sway(3) * 3),
    fur,
    3.4,
  );
  p.oval(26, 57, 9, 5, fur);
  p.oval(38, 57, 9, 5, fur);
  p.oval(32, 44, 20, 28, fur);
  p.oval(32, 46, 11, 21, light, edge: null);
  p.head(() {
    p.oval(20, 20, 7, 7, dark);
    p.oval(44, 20, 7, 7, dark);
    p.shape(
      Path()
        ..moveTo(19, 22)
        ..cubicTo(19, 7, 45, 7, 45, 22)
        ..quadraticBezierTo(43, 32, 32, 33.5)
        ..quadraticBezierTo(21, 32, 19, 22),
      fur,
    );
    p.oval(32, 28, 13, 9, light, edge: null);
    // Óculos 3D; os olhos aparecem por trás das lentes.
    p.line(18, 20, 46, 20, _white, 3);
    p.box(20, 16, 11.4, 8.6, 1.8, const Color(0xFFE85C5C));
    p.box(32.6, 16, 11.4, 8.6, 1.8, const Color(0xFF54A8E8));
    if (p.blinking || p.sleep > .5) {
      p.line(23, 20.6, 28, 20.6, _ink, 1.5);
      p.line(36, 20.6, 41, 20.6, _ink, 1.5);
    } else {
      p.oval(25.8, 20.4 - fun, 3.6, 4.4, _ink, edge: null);
      p.oval(38.2, 20.4 - fun, 3.6, 4.4, _ink, edge: null);
      p.oval(26.6, 19.2 - fun, 1.3, 1.3, _white, edge: null);
      p.oval(39, 19.2 - fun, 1.3, 1.3, _white, edge: null);
    }
    p.oval(32, 26.6, 4.6, 3.2, _ink, edge: null);
    p.mouth(32, 29, 5);
    p.cheeks(23, 41, 27.5, const Color(0xFFFF9B8A));
  }, angle: p.sway(1.6) * .05, dy: -fun * 1.5);
  void kernel(double x, double y) {
    // Uma volta só de contorno, por fora das quatro bolinhas.
    for (final (w, c) in [(6.0, const Color(0xFFB98A4A)), (4.0, corn)]) {
      for (final (dx, dy) in [(-1.7, .4), (1.7, .2), (0.0, -1.6), (0.0, 1.4)]) {
        p.oval(x + dx, y + dy, w, w, c, edge: null);
      }
    }
    p.oval(x, y, 1.6, 1.6, const Color(0xFFF2C14E), edge: null);
  }

  // Pipoca voando em arco e caindo de volta no balde.
  if (p.playing) {
    for (var i = 0; i < 7; i++) {
      final k = ((p.a - i * .04) / .74).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final up = math.sin(k * math.pi);
      kernel(32 + (i - 3) * 6.5 * up, 42 - up * (28 + (i * 5) % 11));
    }
  }
  for (final (x, y) in [(25.0, 41.5), (32.0, 39.5), (39.0, 41.5), (28.5, 41.0), (35.5, 41.0)]) {
    kernel(x, y);
  }
  p.around(32, 56, () {
    p.poly([20.5, 42, 43.5, 42, 40.5, 57.5, 23.5, 57.5], _white);
    for (var i = 0; i < 3; i++) {
      final x = 21.8 + i * 7.6;
      p.poly([x, 42.6, x + 3.8, 42.6, x + 3.5 - i * .3, 57, x + 1.4 - i * .3, 57], red, edge: null);
    }
  }, sy: 1 - math.sin(p.a * _tau * 3).abs() * .06 * fun);
  p.arm(22, 44, -.55, fur, 7);
  p.arm(42, 44, -.55, fur, 7);
}

/// Fazenda: ovelhinha que vira uma nuvem.
void _sheep(PetPen p) {
  const wool = Color(0xFFFFFDF6), face = Color(0xFF5B4A4F);
  const pink = Color(0xFFFFB0B8), bell = Color(0xFFFFC93C);
  final puff = p.hold;
  final up = -puff * 9 + math.sin(p.a * _tau * 2) * 1.6 * puff;
  p.around(32, 42, () {
    // Perninhas; balançam soltas quando ela flutua.
    for (final (x, ph) in [(24.0, 0.0), (29.0, 1.0), (36.0, 2.0), (41.0, 3.0)]) {
      p.around(x, 50, () => p.box(x - 2.2, 48, 4.4, 10, 2, face),
          angle: math.sin(p.a * _tau * 4 + ph) * .3 * puff);
    }
    void fleece(double r) {
      final path = Path();
      for (var i = 0; i <= 72; i++) {
        final v = i / 72 * _tau;
        final k = r * (1 + .09 * math.cos(v * 9 + .3));
        final x = 32 + math.cos(v) * k * 1.12, y = 41 + math.sin(v) * k * .86;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      p.shape(path..close(), wool);
    }

    fleece(18.5 + puff * 4.5 + p.sway(2) * .3);
    for (final (x, y) in [(20.0, 45.0), (43.0, 47.0), (38.0, 52.0)]) {
      p.canvas.drawArc(Rect.fromCircle(center: Offset(x, y), radius: 3), .4, 2.6,
          false, p.stroke(const Color(0xFFDCD2C6), 1.4));
    }
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.oval(32 + s * 14, 24, 11, 6, face, angle: s * (.35 - puff * .5));
        p.oval(32 + s * 14, 24.4, 6, 2.8, pink, edge: null, angle: s * (.35 - puff * .5));
      }
      p.oval(32, 26, 22, 22, face);
      final path = Path();
      for (var i = 0; i <= 60; i++) {
        final v = i / 60 * _tau;
        final k = 1 + .12 * math.cos(v * 7);
        final x = 32 + math.cos(v) * 11.5 * k, y = 15 + math.sin(v) * 6.4 * k;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      p.shape(path..close(), wool);
      if (p.blinking || p.sleep > .5) {
        p.line(25.4, 26, 29.4, 26, _white, 1.6);
        p.line(34.6, 26, 38.6, 26, _white, 1.6);
      } else {
        for (final x in [27.2, 36.8]) {
          p.oval(x, 25.6, 6, 6.8, _white, edge: null);
          p.oval(x + .3, 26, 3.8, 4.8, _ink, edge: null);
          p.oval(x + 1.2, 24.6, 1.5, 1.5, _white, edge: null);
        }
      }
      p.oval(32, 31, 4, 2.6, pink, edge: null);
      p.mouth(32, 32.6, 4.4, const Color(0xFF2B2028));
      p.cheeks(24.6, 39.4, 30.6, const Color(0xFFFF8E9E));
    });
    p.oval(32, 40.5, 5.4, 5.8, bell);
    p.line(32, 41.4, 32, 43, _ink, 1.2);
  }, dy: up);
}

/// Abissal: peixinho com a lanterna na testa.
void _angler(PetPen p) {
  const skin = Color(0xFF4C7FB8), belly = Color(0xFFBFE4F5);
  const fin = Color(0xFF355F94), light = Color(0xFFFFF2A6);
  final lit = .35 + .65 * p.hold + p.sway(3) * .06;
  final wag = p.sway(5 + p.energy * 6) * 4;
  final bulb = Offset(50 + p.sway(2) * 1.5, 12 - p.hold * 2);
  for (final (r, a) in [(11.5, .16), (9.0, .22), (6.8, .34)]) {
    p.canvas.drawCircle(bulb, r * (.55 + .6 * lit), p.fill(light.withValues(alpha: a * lit)));
  }
  p.poly([15, 36, 3, 25 + wag, 7, 36 + wag, 3, 47 + wag], fin);
  p.poly([24, 20, 32, 11 + p.sway(3), 38, 20], fin);
  p.tube(
    Path()
      ..moveTo(33, 19)
      ..quadraticBezierTo(37, 5, bulb.dx, bulb.dy),
    fin,
    2,
  );
  p.oval(bulb.dx, bulb.dy, 8.5, 8.5, light);
  p.oval(32, 36, 43, 37, skin);
  p.oval(35, 44, 30, 18, belly, edge: null);
  // Pintinhas que acendem junto com a lanterna.
  for (final (x, y, i) in [(17.0, 34.0, 0), (21.0, 26.0, 1), (22.0, 42.0, 2)]) {
    p.oval(x, y, 3.4, 3.4,
        Color.lerp(fin, const Color(0xFF5CF2E3), (lit + .2 * math.sin(p.time * 3 + i)).clamp(0.0, 1.0))!,
        edge: null);
  }
  p.around(27, 41, () => p.oval(24, 43, 10, 7, fin, angle: -.5), angle: p.sway(4) * .25);
  p.eye(33, 30, 3.4);
  p.eye(45, 30, 3.2);
  // Boca grande, com dois dentinhos.
  if (p.hold > .3) {
    p.shape(
      Path()
        ..moveTo(31, 39)
        ..quadraticBezierTo(39.5, 37.5, 48, 39)
        ..quadraticBezierTo(40, 53, 31, 39),
      const Color(0xFF223A5C),
    );
    p.oval(39.6, 44, 6, 3.4, const Color(0xFFFF8A9A), edge: null);
  } else {
    p.canvas.drawArc(const Rect.fromLTWH(31, 32, 17, 12), .35, 2.4, false, p.stroke(_ink, 1.6));
  }
  p.poly([33.5, 39.4, 37, 39.8, 35.2, 43.4], _white, edge: null);
  p.poly([42.5, 39.8, 46, 39.4, 44.2, 43.4], _white, edge: null);
  p.cheeks(28.5, 49, 36, const Color(0xFFFF9EB5));
}

/// Acampamento: ursinho com marshmallow.
void _bear(PetPen p) {
  const fur = Color(0xFFA8693E), light = Color(0xFFF0CFA2);
  const scarf = Color(0xFFE2483D), stick = Color(0xFF7A5236);
  final roast = p.hold;
  // Fogueirinha acende na hora de assar.
  if (roast > .05) {
    for (final (k, c) in [(1.0, const Color(0xFFFF7A2C)), (.55, const Color(0xFFFFE27A))]) {
      final h = 17 * k * roast * (.85 + .15 * math.sin(p.a * 70));
      p.shape(
        Path()
          ..moveTo(54 - 6 * k, 56)
          ..quadraticBezierTo(53 - 6 * k, 56 - h * .5, 54 + math.sin(p.a * 40) * 1.4, 56 - h)
          ..quadraticBezierTo(55 + 7 * k, 56 - h * .5, 54 + 6 * k, 56)
          ..close(),
        c,
        edge: k == 1 ? _ink : null,
      );
    }
  }
  p.line(47, 57.4, 61, 57.4, stick, 3.2);
  p.torso(fur, light, w: 26);
  p.arm(22, 45, .35, fur, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 12.5, 14, 11, 11, fur);
      p.oval(32 + s * 12.5, 14.6, 5.6, 5.6, light, edge: null);
    }
    p.oval(32, 25, 31, 26, fur);
    p.oval(32, 30.5, 14, 11, light, edge: null);
    p.eyes(24.5, 39.5, 24, 2.5);
    p.oval(32, 27.6, 5.6, 4, _ink, edge: null);
    p.mouth(32, 31, 5);
    p.cheeks(21, 43, 29.5, const Color(0xFFFF8E7E));
  }, angle: roast * .06);
  // Cachecol.
  p.box(21.5, 36.6, 21, 5.4, 2.6, scarf);
  p.box(24, 39.6, 5.4, 9.5, 2, scarf);
  // Espeto: desce para o fogo e o marshmallow vai dourando.
  final done = p.playing ? (p.a * 1.5).clamp(0.0, 1.0) : 0.0;
  p.around(42, 46, () {
    p.line(41, 47, 56, 34, stick, 1.8);
    p.around(56, 34, () {
      p.box(51.6, 30, 9, 8, 2.6,
          Color.lerp(_white, const Color(0xFFD98B3E), done)!);
    }, angle: -.7);
  }, angle: roast * .34 + p.sway(2) * .03);
  p.arm(42, 45, -.9 + roast * .35, fur, 7);
}

/// Estádio: canguru bom de bola.
void _kangaroo(PetPen p) {
  const fur = Color(0xFFD08A52), light = Color(0xFFF8DDB8);
  const shirt = Color(0xFFFFDD3C), green = Color(0xFF1F8A4C);
  const beats = 4;
  final beat = p.playing ? (p.a * beats) % 1 : 0.0;
  final kick = p.playing ? math.pow(1 - math.min(beat, 1 - beat) * 2, 4).toDouble() : 0.0;
  p.tube(
    Path()
      ..moveTo(23, 50)
      ..quadraticBezierTo(8, 58, 4 + p.sway(2.4) * 2, 47),
    fur,
    5,
  );
  p.around(30, 56, () {
    p.oval(24, 57, 14, 5.4, fur);
    p.oval(28, 43, 22, 28, shirt);
    p.box(17.5, 46, 21, 5, 2, green);
    p.oval(28, 54, 18, 9, light);
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.around(29 + s * 5, 14, () {
          p.oval(29 + s * 6.5, 7, 7, 16, fur, angle: s * .22);
          p.oval(29 + s * 6.5, 7.6, 3.2, 10.5, const Color(0xFFFFB6A8), edge: null, angle: s * .22);
        }, angle: p.sway(3, s) * .07);
      }
      p.oval(30, 23, 25, 21, fur);
      p.oval(38, 27, 15, 11.5, light);
      p.eye(27, 21, 2.5);
      p.eye(38, 20.4, 2.5);
      p.oval(44, 25, 4.6, 3.6, _ink, edge: null);
      p.mouth(38, 29.4, 5);
      p.cheeks(23.6, 23.6, 26.4, const Color(0xFFFF9B8A));
    }, angle: -kick * .06);
    p.arm(20, 41, .3 + kick * .4, fur, 8);
    p.arm(36, 41, -.6 - kick * .3, fur, 7);
    // O pé que chuta.
    p.around(34, 53, () => p.oval(39, 56.4, 16, 5.6, fur), angle: -kick * .5);
  }, dy: -kick * 1.5);
  final y = 52 - (p.playing ? math.sin(beat * math.pi) * 34 : 0.0);
  final o = p.toss(const Offset(55, 53), Offset(51, y));
  p.around(o.dx, o.dy, () {
    p.oval(o.dx, o.dy, 13, 13, _white);
    p.oval(o.dx, o.dy, 4.8, 4.8, _ink, edge: null);
    for (var i = 0; i < 5; i++) {
      final d = Offset.fromDirection(i * _tau / 5, 5);
      p.oval(o.dx + d.dx, o.dy + d.dy, 2.3, 2.3, _ink, edge: null);
    }
  }, angle: p.a * _tau * 3);
}

/// Padaria: hipopótamo padeiro.
void _hippo(PetPen p) {
  const skin = Color(0xFFB39AC9), light = Color(0xFFDCC9EA);
  const apron = Color(0xFFFFF9EE), pan = Color(0xFF454B57);
  final flip = p.hump;
  p.torso(skin, light, w: 28);
  p.box(21.5, 43, 21, 13, 4, apron);
  p.oval(32, 50, 5, 4, const Color(0xFFE79AA8), edge: null);
  p.arm(20, 45, .4 + flip * .6, skin, 9);
  p.head(() {
    p.oval(20.5, 16, 7, 7, skin);
    p.oval(43.5, 16, 7, 7, skin);
    p.oval(32, 22, 27, 20, skin);
    p.oval(32, 30, 33, 18, light);
    p.eyes(26, 38, 20.4, 2.4);
    p.oval(25.6, 26, 3, 3.6, const Color(0xFF7E6596), edge: null);
    p.oval(38.4, 26, 3, 3.6, const Color(0xFF7E6596), edge: null);
    p.mouth(32, 33, 9);
    p.poly([28.2, 33.6, 30.8, 33.6, 29.5, 36], _white, edge: null);
    p.poly([33.2, 33.6, 35.8, 33.6, 34.5, 36], _white, edge: null);
    p.cheeks(19.5, 44.5, 31, const Color(0xFFFF9EB5));
    // Chapéu de padeiro.
    p.oval(25, 6.5, 13, 10, _white);
    p.oval(39, 6.5, 13, 10, _white);
    p.oval(32, 3.6, 15, 11, _white);
    p.box(23, 7, 18, 7, 1.6, _white);
  }, angle: -flip * .07);
  // Frigideira: a panqueca sobe girando e volta certinha.
  p.around(42, 46, () {
    p.line(42, 46, 48, 45, pan, 3.4);
    p.oval(55, 45, 16, 5.6, pan);
  }, angle: -flip * .16 + (p.playing && p.a > .86 ? .1 : 0));
  final y = 42.4 - flip * 34;
  p.around(55, y, () {
    p.oval(55, y, 14, 5, const Color(0xFFE9A84E));
    p.oval(55, y - 1, 9, 2.4, const Color(0xFFFFDC96), edge: null);
  }, angle: p.a * _tau * 2);
  p.arm(42, 45, -.9 - flip * .2, skin, 6);
}

/// Brinquedos: girafinha de pelúcia com blocos.
void _giraffe(PetPen p) {
  const fur = Color(0xFFFFCB5C), spot = Color(0xFFC97B3A), light = Color(0xFFFFF1D2);
  const tones = [Color(0xFFE8604C), Color(0xFF4F9BD9), Color(0xFF6DBE6B)];
  final up = p.hold;
  p.tube(
      Path()
        ..moveTo(14, 48)
        ..quadraticBezierTo(7, 50, 8 + p.sway(3) * 2, 57),
      fur, 2.4);
  for (final x in [17.0, 23.0, 32.0, 38.0]) {
    p.box(x - 2.6, 48, 5.2, 10, 2, fur);
    p.box(x - 2.6, 55, 5.2, 3.4, 1.4, spot);
  }
  p.oval(27, 46, 28, 16, fur);
  for (final (x, y) in [(20.0, 43.0), (27.0, 48.0), (33.0, 42.0)]) {
    p.oval(x, y, 5, 4, spot, edge: null);
  }
  p.around(36, 44, () {
    p.poly([31, 44, 34, 20, 43, 20, 42, 46], fur);
    for (final (x, y) in [(37.0, 28.0), (39.5, 34.0), (35.6, 38.5)]) {
      p.oval(x, y, 4, 4, spot, edge: null);
    }
    for (final s in [-1.0, 1.0]) {
      p.line(40 + s * 3.6, 12, 40 + s * 4.6, 5.4, spot, 2.2);
      p.oval(40 + s * 4.6, 5, 4, 4, spot);
      p.oval(40 + s * 11, 13, 8, 5, fur, angle: s * .4);
    }
    p.oval(40, 17, 21, 17, fur);
    p.oval(42.5, 21.5, 15, 10.5, light);
    p.oval(39.6, 20.6, 1.6, 2, spot, edge: null);
    p.oval(45.4, 20.6, 1.6, 2, spot, edge: null);
    p.eyes(35.5, 45.5, 14.6, 2.3);
    p.mouth(42.5, 23.6, 4.5);
    p.cheeks(33, 49, 19.4, const Color(0xFFFF9B8A));
  }, angle: p.sway(1.8) * .04 + up * .1);
  // Os blocos sobem um em cima do outro e balançam.
  for (var i = 0; i < 3; i++) {
    final k = p.playing
        ? (math.min(p.a, 1 - p.a) * 4.6 - i * .42).clamp(0.0, 1.0)
        : 0.0;
    final rest = Offset(50.0 + (i % 2) * 7, 53.5 - (i ~/ 2) * 8);
    final live = Offset(54 + math.sin(p.a * _tau * 3) * i * 1.3, 53.5 - i * 9.2);
    final o = Offset.lerp(rest, live, k)!;
    p.around(o.dx, o.dy, () {
      p.box(o.dx - 4.4, o.dy - 4.4, 8.8, 8.8, 1.6, tones[i]);
      p.box(o.dx - 2.4, o.dy - 2.4, 4.8, 4.8, .8, _white.withValues(alpha: .8));
    }, angle: math.sin(k * math.pi) * .5);
  }
}

/// Piquenique: formiguinha fortona.
void _ant(PetPen p) {
  const body = Color(0xFFB5442F), dark = Color(0xFF7A2A20), red = Color(0xFFE2333F);
  final lift = p.hold;
  for (final s in [-1.0, 1.0]) {
    p.line(32 + s * 6, 49, 32 + s * 13, 57, dark, 2.6);
    p.line(32 + s * 5, 46, 32 + s * 16, 50, dark, 2.4);
  }
  p.oval(32, 52, 17, 12, body);
  p.oval(32, 43, 12, 10, body);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      final tip = Offset(32 + s * 12 + p.sway(3, s) * 1.5, 11 + lift * 5);
      p.tube(
          Path()
            ..moveTo(32 + s * 5, 21)
            ..quadraticBezierTo(32 + s * 6, 13, tip.dx, tip.dy),
          dark, 1.8);
      p.oval(tip.dx, tip.dy, 4.4, 4.4, dark);
    }
    p.oval(32, 29, 28, 23, body);
    p.eyes(25.6, 38.4, 28, 3);
    p.mouth(32, 34, 6);
    p.cheeks(21.5, 42.5, 33, const Color(0xFFFF9B8A));
  }, dy: 1);
  // O morango descansa ao lado ou sobe acima da cabeça.
  final wob = math.sin(p.a * _tau * 5) * .1 * lift;
  final o = Offset.lerp(const Offset(54, 50), const Offset(32, 10), lift)!;
  p.around(o.dx, o.dy, () {
    p.shape(
        Path()
          ..moveTo(o.dx, o.dy + 9.5)
          ..cubicTo(o.dx - 13, o.dy + 2, o.dx - 9, o.dy - 8, o.dx, o.dy - 5.5)
          ..cubicTo(o.dx + 9, o.dy - 8, o.dx + 13, o.dy + 2, o.dx, o.dy + 9.5),
        red);
    p.star(o.dx, o.dy - 5.6, 5, const Color(0xFF4F9A50));
    for (final (x, y) in [(-3.6, 0.0), (3.4, .4), (0.0, 4.0)]) {
      p.oval(o.dx + x, o.dy + y, 1.3, 1.6, const Color(0xFFFFE8A8), edge: null);
    }
  }, angle: wob, sx: 1 + lift * .35, sy: 1 + lift * .35);
  for (final s in [-1.0, 1.0]) {
    // Por fora do rosto quando sobe.
    p.tube(
        Path()
          ..moveTo(32 + s * 5, 42)
          ..quadraticBezierTo(32 + s * (10 + lift * 13), 43 - lift * 8,
              32 + s * (12 - lift * 2), 47 - lift * 31),
        dark, 2.6);
  }
}

/// Amazônia: preguiça pendurada, na velocidade dela.
void _sloth(PetPen p) {
  const fur = Color(0xFFA48A6B), light = Color(0xFFF0DFC2), mask = Color(0xFF6A5440);
  // Balança de um lado ao outro, sem pressa nenhuma.
  final turn = math.sin(p.a * _tau) * .24;
  p.tube(
      Path()
        ..moveTo(2, 12)
        ..quadraticBezierTo(32, 6, 62, 11),
      const Color(0xFF7A5236), 5);
  p.leaf(8, 7, .8, const Color(0xFF6DBE6B), angle: -.6);
  p.leaf(57, 6, .8, const Color(0xFF6DBE6B), angle: .5);
  p.around(32, 10, () {
    // Braços e pernas compridos segurando o galho.
    for (final (x, tx) in [(20.0, 13.0), (27.0, 23.0), (37.0, 41.0), (44.0, 51.0)]) {
      p.tube(
          Path()
            ..moveTo(x, 34)
            ..quadraticBezierTo(tx - 2, 24, tx, 11),
          fur, 5);
      for (final d in [-1.6, 0.0, 1.6]) {
        p.line(tx + d, 12, tx + d, 7.6, light, 1.2);
      }
    }
    p.oval(32, 39, 33, 22, fur);
    p.oval(34, 42, 20, 13, light, edge: null);
    p.around(26, 40, () {
      p.oval(24, 43, 24, 22, fur);
      p.oval(24, 44, 19, 16, light, edge: null);
      for (final s in [-1.0, 1.0]) {
        p.oval(24 + s * 5.4, 43.6, 6, 8, mask, edge: null, angle: s * .5);
      }
      if (p.blinking || p.sleep > .3) {
        p.line(17, 43.6, 21, 44.2, _white, 1.4);
        p.line(27, 44.2, 31, 43.6, _white, 1.4);
      } else {
        for (final s in [-1.0, 1.0]) {
          p.oval(24 + s * 5, 43.4, 3.4, 4, _ink, edge: null);
          p.oval(24 + s * 5 + .7, 42.4, 1.2, 1.2, _white, edge: null);
        }
      }
      p.oval(24, 47, 4, 2.8, _ink, edge: null);
      p.mouth(24, 49, 6);
      p.cheeks(16, 32, 48.4, const Color(0xFFFFA79A));
    }, angle: p.sway(1) * .07);
  }, angle: turn + p.sway(1.1) * .05 * (1 - p.hold));
}

/// Girassol: beija-flor parado no ar.
void _hummingbird(PetPen p) {
  const green = Color(0xFF2FA873), teal = Color(0xFF1B7F78);
  const throat = Color(0xFFE23B6E), light = Color(0xFFF2FFF4);
  final sip = p.hold;
  final flap = p.sleep > .5 ? .3 : math.sin(p.time * 26);
  // A flor.
  p.tube(
      Path()
        ..moveTo(56, 60)
        ..quadraticBezierTo(58, 48, 54, 38),
      const Color(0xFF4F8A36), 2.6);
  for (var i = 0; i < 9; i++) {
    final d = Offset.fromDirection(i * _tau / 9 + p.a * .8, 6.6);
    p.oval(54 + d.dx, 34 + d.dy, 6.4, 6.4, const Color(0xFFFFC52E));
  }
  p.oval(54, 34, 8.4, 8.4, const Color(0xFF7A431B));
  p.around(26, 32, () {
    p.poly([12, 41, 1, 54, 7, 55, 9, 59, 20, 46], teal);
    p.around(22, 32, () => p.oval(12, 20, 11, 27, const Color(0xFF9BE3CF), angle: -.7),
        sy: .35 + .65 * flap.abs(), angle: flap * .25);
    p.shape(
        Path()
          ..moveTo(34, 22)
          ..cubicTo(38, 38, 28, 50, 11, 45)
          ..cubicTo(14, 32, 20, 24, 34, 22),
        green);
    p.shape(
        Path()
          ..moveTo(34, 28)
          ..cubicTo(36, 38, 28, 47, 18, 44.6)
          ..cubicTo(24, 40, 26, 33, 34, 28),
        light, edge: null);
    p.line(39, 20.4, 53, 24, _ink, 2);
    p.oval(33, 20, 18, 16.5, green);
    p.oval(35, 26, 11.5, 6.6, throat, edge: null);
    p.eye(35.4, 18.8, 2.9);
    p.cheeks(30, 30, 23, const Color(0xFFFF9EB5));
    p.around(24, 32, () => p.oval(16, 22, 12, 28, const Color(0xFFBFF3E2), angle: -.45),
        sy: .35 + .65 * flap.abs(), angle: -flap * .3);
  }, dx: sip * 3, dy: math.sin(p.a * _tau * 3) * 2 * sip + sip * 5, angle: sip * .22);
  if (sip > .3) {
    for (var i = 0; i < 3; i++) {
      final k = (p.a * 3 + i / 3) % 1;
      p.star(50 + i * 5, 24 - k * 16, 2.2, const Color(0xFFFFD84F).withValues(alpha: 1 - k));
    }
  }
}

/// Tempestade: zebrinha elétrica.
void _zebra(PetPen p) {
  const coat = Color(0xFFFDFDFF), dark = Color(0xFF2B2F45), volt = Color(0xFFFFE45C);
  // A luz corre pelas listras; vai e volta sem piscar forte.
  Color stripe(double at) => Color.lerp(dark, volt,
      p.hold * (.35 + .65 * (.5 + .5 * math.sin(p.a * _tau * 2 - at))))!;
  p.tube(
      Path()
        ..moveTo(44, 50)
        ..quadraticBezierTo(55, 48, 54 + p.sway(3) * 2, 58),
      coat, 2.6);
  p.torso(coat, coat, w: 24);
  for (var i = 0; i < 3; i++) {
    for (final s in [-1.0, 1.0]) {
      p.line(32 + s * 11, 42.0 + i * 4.6, 32 + s * 6, 43.6 + i * 4.6, stripe(i * 1.0), 2.2);
    }
  }
  p.arm(22, 45, .4 + p.hold * 1.3, coat, 9);
  p.arm(42, 45, .4 + p.hold * 1.3, coat, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 10.5, 11, 8, 13, coat, angle: s * .3);
      p.oval(32 + s * 10.5, 11.6, 3.6, 8, const Color(0xFFFFB6C4), edge: null, angle: s * .3);
    }
    for (var i = 0; i < 4; i++) {
      p.oval(32 + (i - 1.5) * 4.2, 8 - (i == 1 || i == 2 ? 2 : 0), 5.4, 10, stripe(3.0 + i));
    }
    p.oval(32, 23, 27, 25, coat);
    for (final s in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        p.line(32 + s * 13.2, 17.0 + i * 4.4, 32 + s * (8.4 + i * .6), 18.4 + i * 4, stripe(4.0 + i), 2.2);
      }
    }
    p.line(32, 11.8, 32, 17.4, stripe(5), 2.4);
    p.oval(32, 31.5, 19, 12.5, const Color(0xFF6B708C));
    p.eyes(26, 38, 22.4, 2.6);
    p.oval(28.6, 30, 1.8, 2.4, _ink, edge: null);
    p.oval(35.4, 30, 1.8, 2.4, _ink, edge: null);
    p.mouth(32, 33.6, 5);
    p.cheeks(21.6, 42.4, 27.6, const Color(0xFFFF9EB5));
  });
  if (p.hold > .3) {
    for (final (x, y, s) in [(6.0, 20.0, 1.0), (56.0, 16.0, -1.0), (57.0, 42.0, -1.0)]) {
      final o = math.sin(p.a * _tau * 2 + x) * 2;
      p.poly([x, y + o, x + s * 5, y - 1 + o, x + s * 2.6, y + 4 + o, x + s * 7, y + 3.4 + o, x - s, y + 12 + o, x + s * 1.4, y + 6 + o, x - s * 2, y + 6.4 + o], volt);
    }
  }
}

/// Nas Nuvens: ganso aviador no monomotor.
void _goose(PetPen p) {
  const white = Color(0xFFFDFEFF), beak = Color(0xFFFFA43A), red = Color(0xFFE2584F);
  const brown = Color(0xFF7A4E34), glass = Color(0xFFBDEBFA);
  // Rasante: um looping inteiro.
  final loop = p.playing ? Curves.easeInOut.transform(p.a) * _tau : 0.0;
  final r = p.hold * 7;
  p.around(32, 36, () {
    p.poly([6, 38, 0, 24, 9, 25, 17, 37], red);
    p.around(33, 21, () {
      p.tube(
          Path()
            ..moveTo(32, 38)
            ..quadraticBezierTo(29, 28, 33, 20),
          white, 8);
      p.oval(34, 17, 19, 17, white);
      p.poly([41, 14.6, 53, 18, 41, 22], beak);
      p.line(42, 18.4, 50, 18.2, _ink, 1);
      p.shape(
          Path()
            ..moveTo(24.6, 18)
            ..quadraticBezierTo(25, 6.4, 35, 7)
            ..quadraticBezierTo(42, 8, 43, 13)
            ..close(),
          brown);
      p.oval(26.4, 20, 5.6, 9, brown);
      p.oval(38, 16.6, 9.6, 8.6, glass);
      p.eye(38.4, 17, 2.1);
      // Cachecol no vento.
      final w = p.sway(6) * 3;
      p.tube(
          Path()
            ..moveTo(28, 28)
            ..quadraticBezierTo(18, 24 + w, 8, 27 - w),
          const Color(0xFFFFD23F), 4);
      p.box(26, 25.6, 12, 5, 2.4, const Color(0xFFFFD23F));
    }, angle: p.sway(2) * .05);
    p.shape(
        Path()
          ..moveTo(7, 38)
          ..quadraticBezierTo(20, 33, 48, 34)
          ..quadraticBezierTo(57, 37, 56, 44)
          ..quadraticBezierTo(50, 53, 34, 52)
          ..quadraticBezierTo(15, 50, 7, 38),
        red);
    p.line(14, 41.4, 50, 42.6, _white.withValues(alpha: .85), 2.4);
    p.poly([26, 44, 42, 44, 33, 58, 19, 58], const Color(0xFFC23F38));
    p.around(57, 42, () {
      p.oval(57, 42 - 8, 3.6, 15, const Color(0xFF4A5A66));
      p.oval(57, 42 + 8, 3.6, 15, const Color(0xFF4A5A66));
    }, sy: .3 + .7 * math.cos(p.time * 22).abs());
    p.oval(57, 42, 5, 6, const Color(0xFFFFD23F));
  }, angle: -loop + p.sway(1.7) * .04, dx: math.sin(loop) * r, dy: (math.cos(loop) - 1) * r * .5,
      sx: 1 - p.hold * .12, sy: 1 - p.hold * .12);
}

/// Farol: foca equilibrista.
void _seal(PetPen p) {
  const coat = Color(0xFF8FA6BE), light = Color(0xFFE2EBF3);
  final show = p.hold;
  final sway = p.sway(3) * .05 + math.sin(p.a * _tau * 3) * .1 * show;
  p.poly([15, 52, 4, 46 - p.sway(4) * 2, 6, 54, 3, 59, 16, 58], coat);
  p.around(30, 56, () {
    p.shape(
        Path()
          ..moveTo(10, 57)
          ..cubicTo(12, 46, 22, 44, 25, 32)
          ..cubicTo(26, 22, 47, 22, 46, 34)
          ..cubicTo(46, 46, 50, 52, 47, 58)
          ..close(),
        coat);
    p.shape(
        Path()
          ..moveTo(24, 57)
          ..cubicTo(28, 48, 30, 42, 33, 38)
          ..cubicTo(44, 38, 46, 50, 44, 57)
          ..close(),
        light, edge: null);
    p.oval(21, 57, 15, 5, coat, angle: -.12);
    p.oval(48, 57, 14, 5, coat, angle: .12);
    p.around(36, 34, () {
      p.oval(36, 26, 27, 24, coat);
      p.oval(32, 32, 8.6, 7, light, edge: null);
      p.oval(40, 32, 8.6, 7, light, edge: null);
      p.eyes(29, 43, 25, 3);
      p.oval(36, 28.6, 5.4, 4, _ink, edge: null);
      p.mouth(36, 32.6, 5);
      for (final s in [-1.0, 1.0]) {
        p.line(36 + s * 7, 31.6, 36 + s * 15, 30, _ink.withValues(alpha: .5), .9);
        p.line(36 + s * 7, 33.4, 36 + s * 14.6, 34.2, _ink.withValues(alpha: .5), .9);
      }
      p.cheeks(25.6, 46.4, 30.4, const Color(0xFFFF9EB5));
    }, angle: -show * .2);
  }, angle: sway);
  final live = Offset(33 + math.sin(p.a * _tau * 3) * 4, 8 - math.sin(p.a * _tau * 3).abs() * 2);
  final o = Offset.lerp(const Offset(57, 50.5), live, show)!;
  p.around(o.dx, o.dy, () {
    p.oval(o.dx, o.dy, 14, 14, const Color(0xFFFFF6E8));
    for (var i = 0; i < 3; i++) {
      p.canvas.drawArc(Rect.fromCircle(center: o, radius: 6.2), i * _tau / 3, 1.05, true,
          p.fill(const [Color(0xFFE2584F), Color(0xFFFFC93C), Color(0xFF4F9BD9)][i]));
    }
    p.oval(o.dx, o.dy, 3.4, 3.4, _white, edge: null);
  }, angle: p.a * _tau * 3 + p.time * .2);
}

/// Faroeste: cavalinho laçador.
void _horse(PetPen p) {
  const coat = Color(0xFFB9723F), mane = Color(0xFF5A3420), light = Color(0xFFF6DDB8);
  const hat = Color(0xFF8A5530), rope = Color(0xFFE9C98A);
  final spin = p.hold;
  p.tube(
      Path()
        ..moveTo(21, 50)
        ..quadraticBezierTo(9, 48, 9 + p.sway(3) * 3, 59),
      mane, 5);
  p.torso(coat, light, w: 25);
  p.poly([23, 40, 41, 40, 32, 49], const Color(0xFFD9503F));
  p.arm(23, 45, .4, coat, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.poly([32 + s * 6, 14, 32 + s * 13, 3, 32 + s * 14, 15], coat);
    }
    p.oval(32, 22, 25, 24, coat);
    p.poly([30, 11, 34, 11, 34.6, 23, 32, 27, 29.4, 23], light, edge: null);
    p.oval(32, 31.6, 20, 13, light);
    p.eyes(25.4, 38.6, 21.6, 2.6);
    p.oval(28, 30, 2, 2.6, mane, edge: null);
    p.oval(36, 30, 2, 2.6, mane, edge: null);
    p.mouth(32, 33.6, 6);
    p.cheeks(21, 43, 27, const Color(0xFFFF9B8A));
    p.oval(32, 11, 37, 7.5, hat);
    p.shape(
        Path()
          ..moveTo(22, 11)
          ..cubicTo(21, -3, 29, -2, 32, 1)
          ..cubicTo(35, -2, 43, -3, 42, 11)
          ..close(),
        hat);
    p.box(21.8, 8, 20.4, 3, 1, const Color(0xFFD9503F));
  }, angle: p.sway(2) * .03);
  p.arm(42, 45, .8 - spin * 2.7, coat, 9);
  if (spin > .05) {
    final hand = Offset(47, 45 - spin * 9);
    final v = p.a * _tau * 5;
    p.tube(
        Path()
          ..moveTo(hand.dx, hand.dy)
          ..quadraticBezierTo(54 + math.cos(v) * 3, 22, 44 + math.cos(v) * 10, 8 + math.sin(v) * 2),
        rope, 1.6);
    p.canvas.drawOval(
        Rect.fromCenter(center: Offset(34, 5 + math.sin(v) * 1.2), width: 48 * spin, height: 10 * spin),
        p.stroke(_ink, 3.6));
    p.canvas.drawOval(
        Rect.fromCenter(center: Offset(34, 5 + math.sin(v) * 1.2), width: 48 * spin, height: 10 * spin),
        p.stroke(rope, 1.8));
  } else {
    for (var i = 0; i < 3; i++) {
      p.canvas.drawOval(Rect.fromCenter(center: Offset(51, 52.0 + i * 1.8), width: 13, height: 7), p.stroke(_ink, 3));
      p.canvas.drawOval(Rect.fromCenter(center: Offset(51, 52.0 + i * 1.8), width: 13, height: 7), p.stroke(rope, 1.6));
    }
  }
}

/// Área de Trabalho: pato de borracha, o melhor ouvinte de código.
void _rubberDuck(PetPen p) {
  const yellow = Color(0xFFFFD43B), shade = Color(0xFFF0B429), beak = Color(0xFFFF8A3D);
  final squeeze = math.sin(p.a * _tau * 3).abs() * p.hold;
  p.around(32, 58, () {
    p.shape(
        Path()
          ..moveTo(6, 38)
          ..cubicTo(6, 62, 56, 64, 57, 42)
          ..cubicTo(50, 36, 40, 40, 32, 40)
          ..cubicTo(20, 42, 14, 40, 6, 32)
          ..close(),
        yellow);
    p.shape(
        Path()
          ..moveTo(15, 45)
          ..cubicTo(22, 41, 34, 43, 36, 47)
          ..cubicTo(32, 56, 20, 55, 15, 45),
        shade);
    p.head(() {
      p.oval(40, 25, 29, 28, yellow);
      p.tube(
          Path()
            ..moveTo(37, 11.4)
            ..quadraticBezierTo(38, 5, 44, 6 + p.sway(3)),
          shade, 2.6);
      p.eye(36.6, 23, 3);
      p.eye(47.4, 23, 2.8);
      p.cheeks(31.6, 50.4, 28.6, const Color(0xFFFF9B6A));
      final open = squeeze * 5;
      p.shape(
          Path()
            ..moveTo(37, 29)
            ..quadraticBezierTo(45, 25.4 - open * .3, 55, 29.4)
            ..quadraticBezierTo(46, 32, 37, 29),
          beak);
      p.shape(
          Path()
            ..moveTo(38.6, 30.4)
            ..quadraticBezierTo(45, 32.6 + open, 52, 30.8 + open * .4)
            ..quadraticBezierTo(45, 36 + open, 38.6, 30.4),
          beak);
    });
  }, sx: 1 + squeeze * .1, sy: 1 - squeeze * .15, angle: p.sway(1.8) * .03);
  if (p.hold > .2) {
    for (var i = 0; i < 4; i++) {
      final k = (p.a * 2 + i / 4) % 1;
      p.bubble(58 - i * 3 + math.sin(k * 6 + i) * 3, 24 - k * 22, 1.6 + i % 2 + k * 1.6);
    }
    for (final (x1, y1, x2, y2) in [(59.0, 27.0, 63.0, 25.0), (59.6, 31.0, 63.6, 31.0), (59.0, 35.0, 63.0, 37.0)]) {
      p.line(x1, y1, x2, y2, _ink.withValues(alpha: squeeze), 1.5);
    }
  }
}

/// Fita Cassete: lêmure dançarino.
void _lemur(PetPen p) {
  const fur = Color(0xFFB7AEC2), white = Color(0xFFFCF8FF), dark = Color(0xFF3B3148);
  const pink = Color(0xFFFF5F8F), teal = Color(0xFF3FE0D0);
  final beat = math.sin(p.a * _tau * 4) * p.hold;
  final wag = p.sway(2.4) * 3 + beat * 6;
  // Rabo listrado, em anéis.
  for (var i = 0; i < 9; i++) {
    final k = i / 8;
    final x = 44 + math.sin(k * 2.6) * 13 + wag * k * k, y = 52 - k * 42;
    p.oval(x, y, 7.6 + k * 1.6, 7.4, i.isEven ? dark : white);
  }
  p.around(32, 57, () {
    p.torso(fur, white, w: 22);
    p.arm(23, 45, .4 + p.hold * 1.4 + beat, fur, 10);
    p.arm(41, 45, .4 + p.hold * 1.4 - beat, fur, 10);
    p.head(() {
      for (final s in [-1.0, 1.0]) {
        p.poly([32 + s * 5, 14, 32 + s * 14, 5, 32 + s * 14.4, 18], white);
      }
      p.oval(32, 24, 28, 23, white);
      p.shape(
          Path()
            ..moveTo(20, 17)
            ..quadraticBezierTo(32, 9, 44, 17)
            ..quadraticBezierTo(32, 16, 20, 17),
          fur, edge: null);
      for (final s in [-1.0, 1.0]) {
        p.oval(32 + s * 6.6, 23, 11, 11, dark, edge: null);
        if (p.blinking || p.sleep > .5) {
          p.line(32 + s * 6.6 - 2.6, 23.4, 32 + s * 6.6 + 2.6, 23.4, _white, 1.6);
        } else {
          p.oval(32 + s * 6.6, 23, 7, 7, const Color(0xFFFFB84D), edge: null);
          p.oval(32 + s * 6.4, 23, 3.4, 4.4, _ink, edge: null);
          p.oval(32 + s * 6.4 + 1, 21.8, 1.4, 1.4, _white, edge: null);
        }
      }
      p.oval(32, 30, 5.4, 4, _ink, edge: null);
      p.mouth(32, 32.4, 4.6);
      p.cheeks(21.6, 42.4, 30, const Color(0xFFFF9EB5));
      // Faixa na testa, bem anos 80.
      p.box(18.4, 11.4, 27.2, 7, 2.6, pink);
      p.box(19.4, 13.9, 25.2, 2, .8, teal, edge: null);
    }, angle: beat * .16 + p.sway(2) * .03);
  }, angle: -beat * .14, dy: -beat.abs() * 3);
  if (p.hold > .3) {
    for (var i = 0; i < 2; i++) {
      final k = (p.a * 3 + i / 2) % 1, x = 6.0 + i * 5, y = 26 - k * 18;
      final c = [teal, pink][i].withValues(alpha: 1 - k);
      p.oval(x, y, 4, 3.2, c, edge: null);
      p.line(x + 1.6, y, x + 1.6, y - 6.4, c, 1.3);
    }
  }
}

/// Papel Kraft: castor que não larga o lápis.
void _beaver(PetPen p) {
  const fur = Color(0xFF9A6640), light = Color(0xFFE9C79C), tail = Color(0xFF6B4630);
  final chew = p.hold;
  p.around(44, 52, () {
    p.oval(52, 46, 13, 21, tail, angle: .5);
    for (final d in [-5.0, 0.0, 5.0]) {
      p.line(48 + d * .4, 46 + d, 57 + d * .4, 44 + d, const Color(0xFF8C6248), 1.1);
    }
  }, angle: p.sway(3) * .07 + math.sin(p.a * _tau * 6).abs() * .22 * chew);
  p.torso(fur, light, w: 27);
  p.head(() {
    p.oval(20, 14, 8, 8, fur);
    p.oval(44, 14, 8, 8, fur);
    p.oval(32, 23, 31, 26, fur);
    p.oval(26.6, 29, 13, 10, light, edge: null);
    p.oval(37.4, 29, 13, 10, light, edge: null);
    p.eyes(25, 39, 20.6, 2.6);
    p.oval(32, 24.6, 7, 5, _ink, edge: null);
    p.box(28.6, 31.4, 3.4, 5.6, .8, _white);
    p.box(32, 31.4, 3.4, 5.6, .8, _white);
    p.cheeks(20, 44, 28, const Color(0xFFFF9B8A));
  }, dy: math.sin(p.a * _tau * 8).abs() * 1.6 * chew);
  // O lápis encolhe enquanto ele rói; no fim aparece outro.
  final left = p.playing ? (1 - (p.a * 1.25).clamp(0.0, .8)) : 1.0;
  p.around(32, 42, () {
    final start = 32 - 17 * left, end = 32 + 17 * left;
    p.box(start + 3.4, 39.6, (end - start - 7) * 1.0, 6, .6, const Color(0xFFFFC93C));
    p.line(start + 4, 42.6, end - 5, 42.6, const Color(0xFFE0A52B), 1);
    p.poly([end - 4, 39.6, end + 3, 42.6, end - 4, 45.6], const Color(0xFFF2DDB4));
    p.poly([end + .4, 41.4, end + 3, 42.6, end + .4, 43.8], _ink, edge: null);
    p.box(start, 39.6, 4, 6, 1, const Color(0xFFFF8FA3));
  }, angle: p.sway(2) * .03 - .06, dy: -chew * 4.6);
  p.oval(23.4, 44.6 - chew * 4.6, 7, 6, fur);
  p.oval(40.6, 44.6 - chew * 4.6, 7, 6, fur);
  if (chew > .3) {
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 4 + i / 6) % 1;
      p.box(32 + (i - 2.5) * 6 * k, 38 + k * 18 - math.sin(k * math.pi) * 8, 2.6, 1.8, .4,
          (i.isEven ? const Color(0xFFFFC93C) : const Color(0xFFF2DDB4)).withValues(alpha: 1 - k),
          edge: null);
    }
  }
}

/// Quadro-negro: lhama professora.
void _llama(PetPen p) {
  const wool = Color(0xFFFFF7E6), face = Color(0xFFF2DDBB), pink = Color(0xFFFF9FB2);
  final write = p.hold;
  for (final x in [17.0, 23.0, 32.0, 37.0]) {
    p.box(x - 2.4, 49, 4.8, 9.4, 2, face);
  }
  void fluff(double cx, double cy, double rx, double ry, int n) {
    final path = Path();
    for (var i = 0; i <= 60; i++) {
      final v = i / 60 * _tau, k = 1 + .08 * math.cos(v * n);
      final x = cx + math.cos(v) * rx * k, y = cy + math.sin(v) * ry * k;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    p.shape(path..close(), wool);
  }

  fluff(11 + p.sway(3), 42, 4.4, 4.4, 5);
  fluff(26, 45, 15.5, 9.5, 10);
  p.box(17, 37.6, 17, 6.4, 1.6, const Color(0xFFE2584F));
  p.line(18, 40.8, 33, 40.8, const Color(0xFFFFD777), 1.5);
  fluff(33, 33, 7, 13, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(34 + s * 6.6, 6.5, 5.4, 13, face, angle: s * .14);
      p.oval(34 + s * 6.6, 7, 2.4, 8, pink, edge: null, angle: s * .14);
    }
    p.oval(34, 19, 21, 19, face);
    fluff(34, 11.4, 9, 5, 7);
    p.oval(36, 24, 13, 9, _white);
    p.oval(36, 22.4, 4.4, 2.8, _ink, edge: null);
    p.mouth(36, 25.4, 4.4);
    p.eyes(29, 40.6, 18.4, 2.4);
    p.cheeks(27, 43.4, 23, const Color(0xFFFF9B8A));
    // Óculos de professora.
    p.ring(29, 18.4, 4.6, const Color(0xFFD9503F), 1.4);
    p.ring(40.6, 18.4, 4.6, const Color(0xFFD9503F), 1.4);
    p.line(33.6, 18, 36, 18, const Color(0xFFD9503F), 1.4);
  }, angle: p.sway(1.6) * .04 + write * .05);
  // Coração de giz que se desenha no ar.
  final heart = Path()
    ..moveTo(53, 27)
    ..cubicTo(42, 17, 47, 7, 53, 13)
    ..cubicTo(59, 7, 64, 17, 53, 27);
  if (write > .02) {
    for (final m in heart.computeMetrics()) {
      final part = m.extractPath(0, m.length * (p.a * 1.7).clamp(0.0, 1.0));
      p.canvas.drawPath(part, p.stroke(pink.withValues(alpha: write), 2.6));
    }
  }
  var tip = const Offset(52, 45);
  if (p.playing) {
    for (final m in heart.computeMetrics()) {
      final at = m.getTangentForOffset(m.length * (p.a * 1.7).clamp(0.0, .999))!.position;
      tip = Offset.lerp(tip, at.translate(1, 2), write)!;
    }
  }
  p.around(tip.dx, tip.dy, () => p.box(tip.dx - 1.8, tip.dy, 3.6, 10, 1.4, _white), angle: -.5);
}

/// Carnaval: pavão destaque de escola.
void _peacock(PetPen p) {
  const body = Color(0xFF2F6FD0), light = Color(0xFF7CC4F5), gold = Color(0xFFFFD23F);
  const feather = [Color(0xFF1FA97A), Color(0xFF8E3FC0), Color(0xFFE23B8E)];
  // Leque fechado atrás; abre inteiro e treme na brincadeira.
  final open = .28 + .72 * p.hold + p.sway(1.6) * .02;
  for (var ring = 0; ring < 2; ring++) {
    final n = 9 - ring * 2;
    for (var i = 0; i < n; i++) {
      final v = -math.pi / 2 + (i - (n - 1) / 2) * .36 * open + math.sin(p.a * _tau * 9 + i) * .02 * p.hold;
      final len = 30.0 - ring * 8;
      final end = const Offset(32, 44) + Offset.fromDirection(v, len);
      p.line(32, 44, end.dx, end.dy, feather[(i + ring) % 3], 3.4);
      p.oval(end.dx, end.dy, 9.4, 11, feather[(i + ring) % 3], angle: v + math.pi / 2);
      p.oval(end.dx, end.dy, 5, 6, gold, edge: null, angle: v + math.pi / 2);
      p.oval(end.dx, end.dy, 2.4, 3, body, edge: null);
    }
  }
  p.line(28, 54, 27, 59, const Color(0xFFD98B2B), 2.2);
  p.line(36, 54, 37, 59, const Color(0xFFD98B2B), 2.2);
  p.around(32, 56, () {
    p.oval(32, 47, 20, 21, body);
    p.oval(32, 50, 12, 13, light, edge: null);
    p.around(22, 44, () => p.oval(20, 48, 8, 14, const Color(0xFF1FA97A), angle: .2), angle: p.hold * .9);
    p.around(42, 44, () => p.oval(44, 48, 8, 14, const Color(0xFF1FA97A), angle: -.2), angle: -p.hold * .9);
    p.head(() {
      for (var i = -1; i <= 1; i++) {
        p.line(32 + i * 2.0, 21, 32 + i * 5.4, 11.4 + i.abs() * 1.6, gold, 1.5);
        p.oval(32 + i * 5.4, 10.6 + i.abs() * 1.6, 4.2, 4.2, feather[i + 1]);
      }
      p.oval(32, 29, 22, 20, body);
      p.eyes(27, 37, 28, 2.5);
      p.poly([29, 31.4, 35, 31.4, 32, 36], gold);
      p.cheeks(24, 40, 32.4, const Color(0xFFFF8FB5));
    }, angle: math.sin(p.a * _tau * 3) * .1 * p.hold);
  }, angle: math.sin(p.a * _tau * 3) * .06 * p.hold + p.sway(1.8) * .02);
}

/// Aniversário: miquinho com chapéu de festa.
void _monkey(PetPen p) {
  const fur = Color(0xFF9A6A48), face = Color(0xFFFFE0BF), hat = Color(0xFF8E6BE0);
  const horn = Color(0xFFFF5F8F);
  final blow = p.hold;
  p.tube(
      Path()
        ..moveTo(42, 53)
        ..cubicTo(56, 56, 60, 42, 53, 38)
        ..cubicTo(47, 36, 47, 45, 52, 44 + p.sway(3)),
      fur, 3);
  p.torso(fur, face, w: 23);
  p.arm(23, 45, .4 + blow * 1.1, fur, 9);
  p.head(() {
    for (final s in [-1.0, 1.0]) {
      p.oval(32 + s * 15, 24, 11, 12, fur);
      p.oval(32 + s * 15, 24, 6, 7, face, edge: null);
    }
    p.oval(32, 24, 28, 25, fur);
    p.shape(
        Path()
          ..moveTo(32, 17)
          ..cubicTo(37, 11.6, 45, 17, 42, 24)
          ..cubicTo(46, 33, 38, 36, 32, 36)
          ..cubicTo(26, 36, 18, 33, 22, 24)
          ..cubicTo(19, 17, 27, 11.6, 32, 17),
        face, edge: null);
    p.eyes(26.6, 37.4, 23.4, 2.6);
    p.oval(32, 27.4, 3.6, 2.2, fur, edge: null);
    if (blow < .3) p.mouth(32, 30, 5);
    p.cheeks(23.4, 40.6, 28.6, const Color(0xFFFF9B8A));
    p.around(32, 13, () {
      p.poly([24, 13.4, 40, 13.4, 32, -3], hat);
      p.oval(29.4, 9, 2.6, 2.6, const Color(0xFFFFC24D), edge: null);
      p.oval(34, 5.6, 2.6, 2.6, const Color(0xFF5CC6C0), edge: null);
      p.oval(35, 10.6, 2.4, 2.4, horn, edge: null);
      p.oval(32, -2.6, 5, 5, const Color(0xFFFFC24D));
    }, angle: .12);
  }, angle: p.sway(2) * .03);
  // Língua de sogra: estica com o sopro e enrola de novo.
  if (blow > .02) {
    final puff = blow * (.72 + .28 * math.sin(p.a * _tau * 4));
    p.box(34, 30, 6, 3.6, 1.4, const Color(0xFFFFC24D));
    p.around(40, 31.8, () {
      p.box(40, 29.8, 4 + 17 * puff, 4.4, 1.6, horn);
      for (var i = 0; i < 3; i++) {
        if (puff > .3 + i * .2) p.box(44.0 + i * 5, 30.4, 2, 3.2, .4, _white, edge: null);
      }
      p.ring(45 + 17 * puff, 30, 3 * (1.3 - puff), horn, 2.4);
    }, angle: math.sin(p.a * _tau * 4) * .1);
    p.arm(42, 45, -1.1, fur, 8);
    for (var i = 0; i < 6; i++) {
      final k = (p.a * 2 + i / 6) % 1;
      p.around(8.0 + i * 10, 4 + k * 40, () => p.box(6.6 + i * 10, 3 + k * 40, 3, 2, .4,
          [hat, horn, const Color(0xFF5CC6C0)][i % 3].withValues(alpha: 1 - k), edge: null), angle: k * 9);
    }
  } else {
    p.arm(41, 45, .4, fur, 9);
  }
}
