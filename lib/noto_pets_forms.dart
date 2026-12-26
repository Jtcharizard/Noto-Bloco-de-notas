part of 'noto_pets.dart';

/// Evoluções dos pets (4.18). O bicho continua o mesmo: cada forma soma um
/// enfeite do grupo do tema, depois asas e, no fim, coroa e aura.
///
/// [stage] vai de 0 (primeira forma) a 3. [kind] é o grupo do tema na ordem
/// da galeria e decide o enfeite e o desenho das asas.
typedef PetForm = ({int stage, int kind, Color accent, Offset top, bool headed});

const petStageCount = 4;

/// Topo da cabeça de cada pet parado, no quadro de 64 × 64, e se a cabeça
/// dele se mexe com [PetPen.head] (o enfeite vai junto).
const _petTops = <String, (double, double, bool)>{
  'Padrão': (32.5, 15.5, true),
  'Pixelada': (32.0, 16.0, true),
  'Game Boy': (39.0, 22.5, false),
  'Terminal': (32.5, 4.0, true),
  'Neon': (45.0, 18.0, false),
  'Brutalista': (40.0, 19.0, true),
  'Caderno': (32.0, 19.0, true),
  'Bolha': (36.0, 21.0, false),
  'Oceano': (32.0, 18.5, true),
  'Pôr do Sol': (48.0, 8.0, false),
  'Floresta': (32.5, 18.0, true),
  'Espaço': (32.0, 10.5, false),
  'Noite Estrelada': (32.0, 11.5, false),
  'Meia-noite': (32.0, 20.0, false),
  'Chiclete': (32.5, 15.0, true),
  'Código': (32.5, 12.0, true),
  'Lavanda': (34.5, 24.0, false),
  'Café': (32.5, 14.0, true),
  'Menta': (30.5, 22.0, false),
  'Cidade': (43.5, 9.0, false),
  'Gelo': (32.5, 18.0, false),
  'Grafite': (32.5, 15.5, true),
  'Limão': (32.0, 12.0, true),
  'Vulcão': (28.5, 13.0, false),
  'Aurora Boreal': (32.5, 18.5, false),
  'Deserto': (49.0, 19.5, false),
  'Sakura': (32.0, 15.5, false),
  'Chuva': (30.0, 20.5, true),
  'Inverno': (32.5, 14.0, true),
  'Outono': (35.5, 16.5, true),
  'Praia': (32.5, 26.5, false),
  'Pântano': (32.0, 18.5, false),
  'Balões': (26.5, 18.0, false),
  'Neutra': (32.5, 14.5, true),
  'Natal': (32.5, 15.0, true),
  'Festa Junina': (41.5, 4.5, false),
  'Jardim': (51.0, 18.0, false),
  'Cogumelos': (32.0, 13.5, true),
  'Savana': (32.5, 8.0, true),
  'Vinil': (32.5, 14.5, false),
  'Mapa do Tesouro': (36.0, 2.0, true),
  'Origami': (53.0, 18.0, false),
  'Jurássico': (37.0, 6.5, true),
  'Relojoaria': (32.0, 16.0, false),
  'Biblioteca': (33.0, 13.0, true),
  'Trem': (32.0, 5.5, false),
  'Zen': (32.5, 11.0, true),
  'Gatinhos': (32.5, 12.0, true),
  'Sorveteria': (32.5, 10.5, true),
  'Laboratório': (32.5, 11.0, true),
  'Arco-íris': (43.5, 11.0, false),
  'Cinema': (32.0, 10.0, true),
  'Fazenda': (32.0, 7.0, true),
  'Abissal': (39.0, 17.5, false),
  'Acampamento': (32.5, 11.0, true),
  'Estádio': (33.0, 4.0, true),
  'Padaria': (32.5, -3.0, true),
  'Brinquedos': (41.5, 8.0, false),
  'Piquenique': (32.5, 17.5, true),
  'Amazônia': (20.0, 27.0, false),
  'Girassol': (35.5, 11.0, false),
  'Tempestade': (32.5, 1.0, true),
  'Nas Nuvens': (39.0, 7.0, false),
  'Farol': (37.5, 13.0, false),
  'Faroeste': (33.0, -1.0, true),
  'Área de Trabalho': (43.0, 10.5, true),
  'Fita Cassete': (32.0, 10.5, true),
  'Papel Kraft': (32.5, 9.0, true),
  'Quadro-negro': (36.0, 6.0, true),
  'Carnaval': (32.5, 7.5, true),
  'Aniversário': (32.5, 0.0, true),
  'Chá da Tarde': (32.5, 8.5, true),
  'Tricô': (32.5, 14.5, true),
  'Algodão-doce': (32.5, 4.0, true),
  'Cachoeira': (19.5, 22.0, false),
  'Bambuzal': (32.5, 13.5, true),
  'Recife': (29.5, 12.0, true),
  'Eclipse': (30.5, 18.0, true),
  'Meteoros': (33.0, 11.0, true),
  'Neblina': (42.5, 8.0, false),
  'Museu': (32.5, 3.0, true),
  'Feira Livre': (32.0, 13.0, true),
  'Castelo': (32.5, 5.0, true),
  'Fliperama': (32.0, 10.0, true),
  'TV de Tubo': (31.5, 11.0, true),
  'Circuito': (32.0, 16.5, true),
  'Mármore': (45.5, 4.0, false),
  'Cortiça': (35.5, 10.5, false),
  'Jeans': (49.0, 14.5, false),
  'Lanternas': (14.0, 32.0, false),
  'Páscoa': (33.0, 5.0, true),
  'Ano Novo': (32.5, 4.0, true),
  'Pelúcia': (32.5, 14.5, true),
  'Soninho': (32.5, 10.5, true),
  'Sushi': (32.5, -2.5, true),
  'Pizzaria': (32.5, 5.5, true),
  'Melancia': (32.5, 9.5, true),
  'Chocolate': (32.5, 9.0, true),
  'Hamburgueria': (32.5, 11.5, true),
  'Churrasco': (32.5, 10.0, true),
  'Caverna': (32.5, 0.0, true),
  'Horta': (32.5, 5.0, true),
  'Colmeia': (35.5, 11.0, true),
  'Tulipas': (32.5, 6.5, false),
  'Submarino': (25.5, 15.0, false),
  'Navio Pirata': (32.5, 7.0, true),
  'Atlântida': (32.5, 13.0, false),
  'Iceberg': (28.5, 25.0, false),
  'Surfe': (29.5, 14.5, false),
  'Furacão': (32.5, 7.5, true),
  'Amanhecer': (32.5, 8.0, true),
  'Pipas': (32.5, -1.0, true),
  'Marte': (32.5, 8.0, true),
  'Saturno': (32.5, 1.0, false),
  'Buraco Negro': (32.5, 3.0, true),
  'Constelações': (32.5, 12.5, true),
  'Microscópio': (32.5, 7.5, true),
  'Egito': (32.5, 6.0, false),
  'Veneza': (33.5, 2.5, true),
  'Grécia': (19.5, 3.5, true),
  'Rio de Janeiro': (32.5, 3.0, true),
  'Sertão': (32.5, -3.5, true),
  'Marrocos': (18.5, 5.0, true),
  'Tóquio': (32.5, 11.5, true),
  'Metrô': (32.5, 4.5, true),
  'Aeroporto': (33.5, 0.0, true),
  'Lavanderia': (32.5, 8.0, true),
  'Fadas': (32.5, 6.0, true),
  'Magia': (34.0, -3.0, true),
  'Sereia': (32.5, 7.0, false),
  'Ilhas Flutuantes': (32.5, -3.0, true),
  'Labirinto': (32.5, 6.0, true),
  'Xadrez': (32.5, 11.5, true),
  'Baralho': (32.5, -2.5, true),
  'Basquete': (20.5, 0.5, true),
  'Skate': (32.5, 4.5, true),
  'Corrida': (32.5, 11.0, true),
  'Aquarela': (22.5, 10.0, false),
  'Piano': (32.5, 11.0, true),
  'Rock': (32.5, 8.5, true),
  'Vitral': (32.5, 8.0, true),
  'Olaria': (32.5, 11.0, true),
  'Circo': (32.5, 12.5, true),
  'Synthwave': (32.5, 9.0, true),
  'Polaroid': (32.5, 13.5, true),
  'Máquina de Escrever': (37.5, 3.0, true),
  'Planta Técnica': (23.5, 4.0, true),
  'Madeira': (32.5, 9.5, true),
  'Azulejo': (23.5, 0.5, false),
  'Breu': (32.5, 14.5, false),
};

(double, double, bool) petTopOf(String skin) =>
    _petTops[skin] ?? (32, 14, false);

bool hasPetTop(String skin) => _petTops.containsKey(skin);

const _gold = Color(0xFFFFCF4A), _goldDark = Color(0xFFD9932B);

Color _soft(Color c, double k) => Color.lerp(c, _white, k)!;

/// Aura da última forma: raios que giram devagar atrás do pet.
void _paintAura(PetPen p, PetForm form) {
  const o = Offset(32, 34);
  final pulse = 1 + p.sway(1.8) * .04 + p.hold * .1;
  p.canvas.drawCircle(o, 31 * pulse, p.fill(_gold.withValues(alpha: .16)));
  p.canvas.drawCircle(o, 24 * pulse, p.fill(_gold.withValues(alpha: .2)));
  for (var i = 0; i < 10; i++) {
    final v = i * _tau / 10 + p.time * .18;
    final far = (i.isEven ? 37 : 33) * pulse;
    p.canvas.drawPath(
      Path()
        ..addPolygon([
          o + Offset.fromDirection(v - .09, 24),
          o + Offset.fromDirection(v, far),
          o + Offset.fromDirection(v + .09, 24),
        ], true),
      p.fill(_gold.withValues(alpha: .5)),
    );
  }
}

/// Asas atrás do corpo. Cada grupo de temas tem as suas.
void _paintWings(PetPen p, PetForm form) {
  final last = form.stage >= 3;
  final base = _soft(form.accent, .22), light = _soft(form.accent, .6);
  final size = last ? 1.16 : .96;
  final flap = p.sleep > .5 ? -.12 : p.sway(2.6) * .1 + p.sway(11) * .14 * math.max(p.hold, p.energy);
  for (final s in [-1.0, 1.0]) {
    p.around(32 + s * 6, 40, () {
      void at(Path path, Color c) => p.shape(
          path.transform((Matrix4.translationValues(32 + s * 6, 40, 0)
                ..scaleByDouble(s * size, size, 1, 1))
              .storage),
          c);
      switch (form.kind) {
        case 0: // Fofos: asas de borboleta.
          at(Path()..addOval(const Rect.fromLTWH(6, 0, 17, 14)), light);
          at(
              Path()
                ..moveTo(0, 0)
                ..cubicTo(6, -26, 30, -26, 27, -8)
                ..cubicTo(26, 2, 12, 5, 0, 2),
              base);
          at(Path()..addOval(const Rect.fromLTWH(14, -16, 7, 7)), light);
        case 1: // Natureza: folhas.
          for (final (v, k) in [(.35, .8), (-.12, .95), (-.62, 1.0)]) {
            final leaf = Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(12 * k, -9 * k, 29 * k, 0)
              ..quadraticBezierTo(12 * k, 9 * k, 0, 0);
            at(leaf.transform(Matrix4.rotationZ(v).storage), v < -.3 ? base : light);
          }
        case 2: // Céu e clima: penas.
          for (var i = 0; i < 4; i++) {
            final pen = Path()
              ..addRRect(RRect.fromRectAndRadius(
                  Rect.fromLTWH(0, -4, 28 - i * 3.6, 8), const Radius.circular(4)));
            at(pen.transform(Matrix4.rotationZ(-.75 + i * .33).storage), i.isEven ? base : light);
          }
        case 3: // Lugares: capa de viagem.
          at(
              Path()
                ..moveTo(0, -4)
                ..cubicTo(12, -8, 22, 0, 25 + p.sway(2) * 1.5, 17)
                ..quadraticBezierTo(18, 13, 15, 18)
                ..quadraticBezierTo(9, 13, 4, 18)
                ..lineTo(0, 6),
              base);
          at(
              Path()
                ..moveTo(0, -4)
                ..quadraticBezierTo(8, -14, 17, -11)
                ..quadraticBezierTo(13, -4, 0, 2),
              light);
        case 4: // Retrô e código: asas de blocos.
          for (final (x, y, w, h) in const [
            (4.0, -10.0, 8.0, 14.0), (12.0, -16.0, 8.0, 16.0), (20.0, -20.0, 7.0, 12.0),
          ]) {
            at(Path()..addRect(Rect.fromLTWH(x, y, w, h)), x == 12 ? light : base);
          }
        case 5: // Simples: asas de papel dobrado.
          at(Path()..addPolygon(const [Offset(0, 0), Offset(28, -20), Offset(21, 1)], true), light);
          at(Path()..addPolygon(const [Offset(0, 0), Offset(28, -20), Offset(9, -13)], true), base);
        default: // Festas: fitas.
          for (final (y, k) in [(-13.0, 1.0), (-2.0, .8)]) {
            at(
                Path()
                  ..moveTo(0, 0)
                  ..cubicTo(10 * k, y - 8, 20 * k, y + 8, 28 * k, y - 3)
                  ..lineTo(25 * k, y + 3)
                  ..lineTo(29 * k, y + 7)
                  ..cubicTo(18 * k, y + 15, 10 * k, y + 2, 0, 5),
                y < -5 ? base : light);
          }
      }
    }, angle: s * flap);
  }
}

/// Enfeite da cabeça, no topo de cada pet. Na última forma vira coroa.
void _paintCrest(PetPen p, PetForm form) {
  // Cabeça que o desenho mexe por conta própria: o enfeite flutua acima.
  final x = form.top.dx;
  final y = form.top.dy + (form.headed ? 1.6 : -1.5 + p.sway(2) * .8);
  final base = form.accent, light = _soft(form.accent, .55);
  if (form.stage >= 3) {
    final path = Path()
      ..moveTo(x - 8, y)
      ..lineTo(x - 9, y - 9)
      ..lineTo(x - 4.4, y - 5)
      ..lineTo(x, y - 11)
      ..lineTo(x + 4.4, y - 5)
      ..lineTo(x + 9, y - 9)
      ..lineTo(x + 8, y)
      ..close();
    p.shape(path, _gold, edge: _ink);
    p.line(x - 7, y - 1.6, x + 7, y - 1.6, _goldDark, 1.6);
    p.oval(x, y - 4.2, 3.4, 3.8, form.accent);
    for (final s in [-1.0, 1.0]) {
      p.oval(x + s * 9, y - 9.6, 2.8, 2.8, light);
    }
    return;
  }
  switch (form.kind) {
    case 0: // Laço.
      for (final s in [-1.0, 1.0]) {
        p.poly([x, y - 2.6, x + s * 8.4, y - 7.4, x + s * 8.4, y + 1.6], base);
      }
      p.oval(x, y - 2.6, 4.6, 4.6, light);
    case 1: // Broto com flor.
      p.line(x, y, x, y - 5, const Color(0xFF3E8F45), 2);
      p.leaf(x - 4.6, y - 3, .7, const Color(0xFF6FBF5A), angle: .5);
      for (var i = 0; i < 5; i++) {
        p.oval(x + math.cos(i * _tau / 5 - .3) * 3.2, y - 7.6 + math.sin(i * _tau / 5 - .3) * 3.2, 4.4, 4.4, light);
      }
      p.oval(x, y - 7.6, 3.6, 3.6, _gold);
    case 2: // Estrela.
      p.star(x, y - 5.4, 6.6, _gold, edge: _ink, angle: p.sway(1.6) * .14);
    case 3: // Chapéu de viagem.
      p.shape(
          Path()
            ..moveTo(x - 6, y - 1)
            ..quadraticBezierTo(x - 6, y - 9, x, y - 7.4)
            ..quadraticBezierTo(x + 6, y - 9, x + 6, y - 1),
          base);
      p.oval(x, y - .8, 19, 4.4, base);
      p.line(x - 5.4, y - 2.8, x + 5.4, y - 2.8, light, 1.7);
    case 4: // Coração de blocos.
      for (final (dx, dy, w, h) in const [
        (-6.0, -9.0, 4.6, 4.6), (1.4, -9.0, 4.6, 4.6), (-6.0, -6.6, 12.0, 3.6), (-3.8, -3.4, 7.6, 2.6), (-1.4, -1.2, 2.8, 2.2),
      ]) {
        p.box(x + dx - .9, y + dy - .9, w + 1.8, h + 1.8, 0, _ink, edge: null);
      }
      for (final (dx, dy, w, h) in const [
        (-6.0, -9.0, 4.6, 4.6), (1.4, -9.0, 4.6, 4.6), (-6.0, -6.6, 12.0, 3.6), (-3.8, -3.4, 7.6, 2.6), (-1.4, -1.2, 2.8, 2.2),
      ]) {
        p.box(x + dx, y + dy, w, h, 0, base, edge: null);
      }
      p.box(x - 4.8, y - 7.8, 2, 2, 0, _white, edge: null);
    case 5: // Chapéu de papel.
      p.poly([x - 9, y, x, y - 9.4, x + 9, y], _white);
      p.poly([x - 9, y, x + 9, y, x + 7, y - 3.4, x - 7, y - 3.4], light);
    default: // Chapéu de festa.
      p.poly([x - 5.6, y, x, y - 12, x + 5.6, y], base);
      p.line(x - 3.6, y - 3.4, x + 2, y - 6.6, light, 1.8);
      p.oval(x, y - 12, 4.4, 4.4, _gold);
  }
}

/// Brilhos na frente: poucos na segunda evolução, em órbita na última.
void _paintSparks(PetPen p, PetForm form) {
  final n = form.stage >= 3 ? 5 : 3;
  for (var i = 0; i < n; i++) {
    final v = p.time * (form.stage >= 3 ? .7 : .4) + i * _tau / n;
    final twinkle = .6 + .4 * math.sin(p.time * 3 + i * 2.1);
    p.star(32 + math.cos(v) * 30, 33 + math.sin(v) * (form.stage >= 3 ? 25 : 22),
        (form.stage >= 3 ? 3.4 : 2.4) * twinkle, i.isEven ? _gold : _soft(form.accent, .4),
        points: 4, edge: form.stage >= 3 ? _ink.withValues(alpha: .5) : null);
  }
}
