import 'dart:math' as math;

import 'noto_models.dart';
import 'noto_skins.dart';

/// Texto vivo (4.10.0): a nota entende três coisas escritas nela —
/// conta começando com "=", preço no fim da linha e data com "@".
/// Tudo aqui é só leitura: o texto salvo nunca muda, o resultado é
/// uma etiquetinha desenhada do lado da linha.

/// Resultado de uma linha de conta ("= 15% de 200" vira 30).
/// Devolve null quando a linha não é conta ou a conta não fecha —
/// conta errada nunca quebra a nota, só não mostra resultado.
double? calcLineValue(String line) {
  final text = line.trim();
  // Dois jeitos de escrever: "= 1 + 1" e "1 + 1 =", como na calculadora.
  final String expr;
  if (text.startsWith('=')) {
    expr = text.substring(1).trim();
  } else if (text.endsWith('=') && text.length > 1) {
    expr = text.substring(0, text.length - 1).trim();
  } else {
    return null;
  }
  if (expr.isEmpty || expr.length > 200) return null;
  final tokens = _tokenize(expr.toLowerCase());
  if (tokens == null || tokens.isEmpty) return null;
  final parser = _CalcParser(tokens);
  final value = parser.parseExpr();
  if (value == null || !parser.atEnd || !value.isFinite) return null;
  return value;
}

class _Token {
  const _Token.number(this.value) : symbol = null;
  const _Token.op(this.symbol) : value = null;

  final double? value;
  final String? symbol;
}

bool _isDigit(String ch) => ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57;

bool _isLetter(String ch) =>
    RegExp(r'[a-zà-ÿ]').hasMatch(ch);

List<_Token>? _tokenize(String expr) {
  final tokens = <_Token>[];
  var i = 0;
  while (i < expr.length) {
    final ch = expr[i];
    if (ch == ' ' || ch == '\t') {
      i++;
      continue;
    }
    if (_isDigit(ch)) {
      var j = i;
      while (j < expr.length &&
          (_isDigit(expr[j]) || expr[j] == '.' || expr[j] == ',')) {
        j++;
      }
      // Notação científica: 1e3, 2,5e-2.
      if (j < expr.length && expr[j] == 'e') {
        var k = j + 1;
        if (k < expr.length && (expr[k] == '+' || expr[k] == '-')) k++;
        if (k < expr.length && _isDigit(expr[k])) {
          while (k < expr.length && _isDigit(expr[k])) {
            k++;
          }
          j = k;
        }
      }
      final value = _parseNumber(expr.substring(i, j));
      if (value == null) return null;
      tokens.add(_Token.number(value));
      i = j;
      continue;
    }
    // Potência do jeito que se digita no teclado: 2**10.
    if (ch == '*' && i + 1 < expr.length && expr[i + 1] == '*') {
      tokens.add(const _Token.op('^'));
      i += 2;
      continue;
    }
    if ('+-*/()%^!'.contains(ch)) {
      tokens.add(_Token.op(ch));
      i++;
      continue;
    }
    if (ch == '√') {
      tokens.add(const _Token.op('raiz'));
      i++;
      continue;
    }
    if (ch == 'π') {
      tokens.add(const _Token.op('pi'));
      i++;
      continue;
    }
    // Jeito que a gente escreve conta no caderno: 3x4, 10÷2, 10:2.
    if (ch == 'x' || ch == '×') {
      tokens.add(const _Token.op('*'));
      i++;
      continue;
    }
    if (ch == '÷' || ch == ':') {
      tokens.add(const _Token.op('/'));
      i++;
      continue;
    }
    if (_isLetter(ch)) {
      var j = i;
      while (j < expr.length && _isLetter(expr[j])) {
        j++;
      }
      // Palavras da calculadora: "15% de 200", "raiz de 16", sen, log...
      const words = {
        'de': 'de',
        'pi': 'pi',
        'e': 'e',
        'sen': 'sen',
        'sin': 'sen',
        'cos': 'cos',
        'tan': 'tan',
        'tg': 'tan',
        'log': 'log',
        'ln': 'ln',
        'raiz': 'raiz',
        'quadrada': 'quadrada',
        'abs': 'abs',
      };
      final word = words[expr.substring(i, j)];
      if (word == null) return null;
      tokens.add(_Token.op(word));
      i = j;
      continue;
    }
    return null;
  }
  return tokens;
}

double? _parseNumber(String raw) {
  // Notação científica: separa o expoente e resolve a mantissa normal.
  final eIndex = raw.indexOf('e');
  if (eIndex > 0) {
    final mantissa = _parseNumber(raw.substring(0, eIndex));
    final exponent = int.tryParse(raw.substring(eIndex + 1));
    if (mantissa == null || exponent == null) return null;
    return mantissa * math.pow(10, exponent).toDouble();
  }
  var text = raw;
  if (text.contains(',')) {
    // 1.234,56: ponto é milhar, vírgula é decimal.
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(text)) {
    // 1.234 sozinho é mil duzentos e trinta e quatro, não 1,234.
    text = text.replaceAll('.', '');
  }
  return double.tryParse(text);
}

/// Interpretador de expressões simples: + - * / parênteses e
/// porcentagem. Sem pacote novo porque a conta da nota é básica.
class _CalcParser {
  _CalcParser(this.tokens);

  final List<_Token> tokens;
  var _pos = 0;

  bool get atEnd => _pos >= tokens.length;

  _Token? get _peek => atEnd ? null : tokens[_pos];

  bool _eatOp(String symbol) {
    final token = _peek;
    if (token != null && token.symbol == symbol) {
      _pos++;
      return true;
    }
    return false;
  }

  double? parseExpr() {
    final first = _parseTerm();
    if (first == null) return null;
    var left = first;
    while (true) {
      final plus = _eatOp('+');
      if (!plus && !_eatOp('-')) return left;
      // "200 + 15%": a porcentagem é sobre o valor da esquerda,
      // igual à calculadora do celular.
      final numToken = _peek;
      final after = _pos + 1 < tokens.length ? tokens[_pos + 1] : null;
      final afterAfter = _pos + 2 < tokens.length ? tokens[_pos + 2] : null;
      final percentOfBase = numToken?.value != null &&
          after?.symbol == '%' &&
          (afterAfter == null ||
              afterAfter.symbol == '+' ||
              afterAfter.symbol == '-' ||
              afterAfter.symbol == ')');
      double? right;
      if (percentOfBase) {
        _pos += 2;
        right = left * numToken!.value! / 100;
      } else {
        right = _parseTerm();
      }
      if (right == null) return null;
      left = plus ? left + right : left - right;
    }
  }

  double? _parseTerm() {
    final first = _parsePower();
    if (first == null) return null;
    var left = first;
    while (true) {
      // "2(3 + 4)", "2pi" e "3√4" multiplicam sem precisar do sinal.
      const implicit = {
        '(',
        'pi',
        'e',
        'sen',
        'cos',
        'tan',
        'log',
        'ln',
        'raiz',
        'abs',
      };
      if (_eatOp('*') || implicit.contains(_peek?.symbol)) {
        final right = _parsePower();
        if (right == null) return null;
        left = left * right;
      } else if (_eatOp('/')) {
        final right = _parsePower();
        if (right == null || right == 0) return null;
        left = left / right;
      } else {
        return left;
      }
    }
  }

  /// Potência: 2^10 (e 2**10). Amarra da direita pra esquerda,
  /// como na matemática: 2^3^2 é 2^(3^2).
  double? _parsePower() {
    final base = _parseFactor();
    if (base == null) return null;
    if (!_eatOp('^')) return base;
    final exponent = _parsePower();
    if (exponent == null) return null;
    return math.pow(base, exponent).toDouble();
  }

  double? _parseFactor() {
    if (_eatOp('-')) {
      final value = _parseFactor();
      return value == null ? null : -value;
    }
    if (_eatOp('+')) return _parseFactor();
    double? value;
    if (_eatOp('(')) {
      value = parseExpr();
      if (value == null || !_eatOp(')')) return null;
    } else if (_eatOp('pi')) {
      value = math.pi;
    } else if (_eatOp('e')) {
      value = math.e;
    } else if (_eatOp('raiz')) {
      // "√16", "raiz de 16" e "raiz quadrada de 16".
      _eatOp('quadrada');
      _eatOp('de');
      final arg = _parseFactor();
      if (arg == null || arg < 0) return null;
      value = math.sqrt(arg);
    } else if (_peek?.symbol == 'sen' ||
        _peek?.symbol == 'cos' ||
        _peek?.symbol == 'tan' ||
        _peek?.symbol == 'log' ||
        _peek?.symbol == 'ln' ||
        _peek?.symbol == 'abs') {
      final name = _peek!.symbol!;
      _pos++;
      final arg = _parseFactor();
      if (arg == null) return null;
      // Trigonometria em graus, como na escola e na calculadora comum.
      final rad = arg * math.pi / 180;
      value = switch (name) {
        'sen' => math.sin(rad),
        'cos' => math.cos(rad),
        'tan' => math.cos(rad).abs() < 1e-12 ? null : math.tan(rad),
        'log' => arg <= 0 ? null : math.log(arg) / math.ln10,
        'ln' => arg <= 0 ? null : math.log(arg),
        _ => arg.abs(),
      };
      if (value == null) return null;
    } else {
      final token = _peek;
      if (token?.value == null) return null;
      _pos++;
      value = token!.value;
    }
    if (_eatOp('!')) {
      value = _factorial(value!);
      if (value == null) return null;
    }
    if (_eatOp('%')) {
      // "15% de 200": porcentagem de um valor.
      if (_eatOp('de')) {
        final base = _parseFactor();
        if (base == null) return null;
        return value! / 100 * base;
      }
      return value! / 100;
    }
    return value;
  }
}

/// Fatorial: 5! = 120. Aceita também número quebrado (0,5!),
/// pela função gama.
double? _factorial(double value) {
  if (value < 0 && value == value.truncateToDouble()) return null;
  if (value > 170) return null;
  if (value == value.truncateToDouble()) {
    var result = 1.0;
    for (var i = 2; i <= value; i++) {
      result *= i;
    }
    return result;
  }
  return _gamma(value + 1);
}

/// Função gama (aproximação de Lanczos), só pro fatorial quebrado.
double _gamma(double x) {
  const coefficients = [
    0.9999999999998099,
    676.5203681218851,
    -1259.1392167224028,
    771.3234287776531,
    -176.6150291621406,
    12.507343278686905,
    -0.1385710952657201,
    9.984369578019572e-6,
    1.5056327351493116e-7,
  ];
  if (x < 0.5) {
    return math.pi / (math.sin(math.pi * x) * _gamma(1 - x));
  }
  final z = x - 1;
  var sum = coefficients[0];
  for (var i = 1; i < coefficients.length; i++) {
    sum += coefficients[i] / (z + i);
  }
  final t = z + 7.5;
  return math.sqrt(2 * math.pi) *
      math.pow(t, z + 0.5).toDouble() *
      math.exp(-t) *
      sum;
}

final RegExp _pricePattern = RegExp(
  r'^(.*?)\s+(?:R\$\s*)?(\d{1,3}(?:\.\d{3})*,\d{2}|\d+,\d{2})$',
);

/// Preço no fim da linha ("arroz 25,90", "café R$ 17,90").
/// Precisa de nome antes do valor e centavos com duas casas,
/// para nota de prova ("tirei 8,5") não virar item de lista.
double? priceLineValue(String line) {
  final text = line.trim();
  if (text.startsWith('=') || text.startsWith('@')) return null;
  final match = _pricePattern.firstMatch(text);
  if (match == null) return null;
  final label = match.group(1)!.trim();
  if (!RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(label)) return null;
  return double.tryParse(
    match.group(2)!.replaceAll('.', '').replaceAll(',', '.'),
  );
}

/// Soma dos preços da nota. Só aparece com 2 ou mais itens:
/// um preço sozinho não precisa de total.
double? listTotal(Iterable<String> lines) {
  var total = 0.0;
  var count = 0;
  for (final line in lines) {
    final price = priceLineValue(line);
    if (price != null) {
      total += price;
      count++;
    }
  }
  return count >= 2 ? total : null;
}

/// Data viva escrita na nota: "@prova 20/12",
/// "@aniversário da mãe 15/03 todo ano".
class LivingDate {
  const LivingDate(this.label, this.days, this.text);

  final String label;

  /// Dias até a data (negativo quando já passou).
  final int days;

  /// "faltam 8 dias", "amanhã", "é hoje", "foi há 2 dias"...
  final String text;
}

final RegExp _livingDatePattern = RegExp(
  r'^@(.+?)\s+(\d{1,2})/(\d{1,2})(?:/(\d{4}))?(\s+todo ano)?\s*$',
  caseSensitive: false,
);

LivingDate? livingDateIn(String line, DateTime now) {
  final match = _livingDatePattern.firstMatch(line.trim());
  if (match == null) return null;
  final label = match.group(1)!.trim();
  if (label.isEmpty || label.contains('@')) return null;
  final day = int.parse(match.group(2)!);
  final month = int.parse(match.group(3)!);
  final yearly = match.group(5) != null;
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final today = DateTime.utc(now.year, now.month, now.day);
  var year = match.group(4) != null ? int.parse(match.group(4)!) : now.year;
  var target = _validDate(year, month, day, yearly: yearly);
  if (target == null) return null;
  var days = target.difference(today).inDays;
  if (yearly && days < 0) {
    // Aniversário que já passou este ano conta para o próximo.
    year++;
    target = _validDate(year, month, day, yearly: yearly);
    if (target == null) return null;
    days = target.difference(today).inDays;
  }
  final text = switch (days) {
    0 => 'é hoje',
    1 => 'amanhã',
    -1 => 'foi ontem',
    > 1 => 'faltam $days dias',
    _ => 'foi há ${-days} dias',
  };
  return LivingDate(label, days, text);
}

/// Data de verdade ou null (31/02 não existe). Aniversário de 29/02
/// cai em 28/02 nos anos sem ano bissexto, em vez de sumir.
DateTime? _validDate(int year, int month, int day, {required bool yearly}) {
  final date = DateTime.utc(year, month, day);
  if (date.month == month && date.day == day) return date;
  if (yearly && month == 2 && day == 29) return DateTime.utc(year, 2, 28);
  return null;
}

/// Etiquetinha do texto vivo (resultado de conta, data ou total).
class VivoChip {
  const VivoChip(this.text, {this.date = false});

  final String text;

  /// Data usa cor quente para diferenciar da conta.
  final bool date;
}

/// Etiquetinha de cada linha da nota (número da linha → etiquetinha),
/// para o editor comum desenhar do lado da linha, igual à lista de
/// tarefas. Data passada também entra: "foi há 2 dias".
Map<int, VivoChip> vivoLineChips(String body, DateTime now) {
  final chips = <int, VivoChip>{};
  final lines = body.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final calc = calcLineValue(lines[i]);
    if (calc != null) {
      chips[i] = VivoChip('= ${formatVivoNumber(calc)}');
      continue;
    }
    final date = livingDateIn(lines[i], now);
    if (date != null) chips[i] = VivoChip(date.text, date: true);
  }
  return chips;
}

/// Resumo do texto vivo da nota inteira, para a faixa embaixo do
/// editor comum (na lista de tarefas cada linha mostra a sua).
List<VivoChip> vivoChips(String body, DateTime now) {
  final chips = <VivoChip>[];
  final lines = body.split('\n');
  for (final line in lines) {
    final calc = calcLineValue(line);
    if (calc != null) {
      chips.add(VivoChip('= ${formatVivoNumber(calc)}'));
    } else {
      final date = livingDateIn(line, now);
      if (date != null) {
        chips.add(VivoChip('${date.label} · ${date.text}', date: true));
      }
    }
    if (chips.length >= 20) break;
  }
  final total = listTotal(lines);
  if (total != null) {
    chips.add(VivoChip('Total da lista · R\$ ${formatVivoMoney(total)}'));
  }
  return chips;
}

/// Número do jeito brasileiro: 1234.5 vira "1.234,5".
/// Até 6 casas decimais (1/3 vira "0,333333"); número gigante ou
/// miudinho demais vai em notação científica.
String formatVivoNumber(double value) {
  if (value != 0 && (value.abs() >= 1e15 || value.abs() < 1e-6)) {
    return value.toStringAsExponential(4).replaceAll('.', ',');
  }
  final rounded = (value * 1000000).round() / 1000000;
  final sign = rounded < 0 ? '-' : '';
  if (rounded == rounded.truncateToDouble()) {
    return '$sign${_withThousands(rounded.abs().toInt().toString())}';
  }
  var text = rounded.abs().toStringAsFixed(6);
  text = text.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  final parts = text.split('.');
  return '$sign${_withThousands(parts[0])},${parts[1]}';
}

/// Dinheiro sempre com centavos: 52.3 vira "52,30".
String formatVivoMoney(double value) {
  final text = value.abs().toStringAsFixed(2);
  final parts = text.split('.');
  final sign = value < 0 ? '-' : '';
  return '$sign${_withThousands(parts[0])},${parts[1]}';
}

String _withThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Palavras que acordam a cena da skin quando aparecem no texto
/// (sem acento, porque a comparação ignora acentos e maiúsculas).
/// Skin abstrata não tem palavra: reage só à velocidade da escrita.
const Map<SkinScene, List<String>> _sceneWords = {
  SkinScene.rain: ['chuva', 'tempestade', 'trovao', 'temporal', 'garoa'],
  SkinScene.sea: ['mar', 'onda', 'oceano', 'mare', 'praia'],
  SkinScene.beach: ['praia', 'mar', 'onda', 'areia', 'sol'],
  SkinScene.forest: ['floresta', 'mata', 'arvore', 'passarinho', 'folha'],
  SkinScene.space: ['espaco', 'estrela', 'planeta', 'galaxia', 'foguete'],
  SkinScene.starryNight: ['estrela', 'noite', 'lua', 'ceu'],
  SkinScene.moonClouds: ['lua', 'nuvem', 'noite'],
  SkinScene.city: ['cidade', 'rua', 'transito', 'onibus', 'predio'],
  SkinScene.coffee: ['cafe', 'cafeteria', 'espresso'],
  SkinScene.snow: ['neve', 'inverno', 'frio', 'gelo'],
  SkinScene.frost: ['gelo', 'frio', 'neve', 'geada'],
  SkinScene.autumn: ['outono', 'folha', 'vento'],
  SkinScene.sakura: ['sakura', 'cerejeira', 'flor', 'primavera'],
  SkinScene.lava: ['lava', 'vulcao', 'fogo', 'magma'],
  SkinScene.dunes: ['deserto', 'areia', 'duna', 'sol'],
  SkinScene.swamp: ['pantano', 'sapo', 'lago'],
  SkinScene.balloons: ['balao', 'ceu', 'voar'],
  SkinScene.christmas: ['natal', 'presente', 'ceia', 'noel', 'neve'],
  SkinScene.juneFest: ['junina', 'sao joao', 'fogueira', 'quadrilha', 'milho'],
  SkinScene.garden: ['jardim', 'flor', 'borboleta', 'primavera', 'planta'],
  SkinScene.mushrooms: ['cogumelo', 'bosque', 'fada', 'magia'],
  SkinScene.savanna: ['savana', 'girafa', 'leao', 'safari', 'africa'],
  SkinScene.vinyl: ['vinil', 'musica', 'disco', 'playlist', 'banda'],
  SkinScene.treasure: ['tesouro', 'mapa', 'pirata', 'navio', 'viagem'],
  SkinScene.origami: ['origami', 'papel', 'dobrar', 'tsuru'],
  SkinScene.jurassic: ['dinossauro', 'jurassico', 'fossil', 'selva'],
  SkinScene.clockwork: ['relogio', 'hora', 'prazo', 'engrenagem', 'atraso'],
  SkinScene.library: ['biblioteca', 'livro', 'leitura', 'capitulo', 'estudar'],
  SkinScene.train: ['trem', 'estacao', 'trilho', 'passagem'],
  SkinScene.zen: ['zen', 'calma', 'meditar', 'respirar', 'bambu'],
  SkinScene.cats: ['gato', 'gatinho', 'gata', 'miau', 'racao', 'veterinario'],
  SkinScene.iceCream: ['sorvete', 'sobremesa', 'doce', 'chocolate'],
  SkinScene.lab: ['laboratorio', 'quimica', 'ciencia', 'experimento', 'formula'],
  SkinScene.rainbow: ['arco-iris', 'sonho', 'magia', 'castelo'],
  SkinScene.cinema: ['cinema', 'filme', 'serie', 'pipoca', 'estreia'],
  SkinScene.farm: ['fazenda', 'sitio', 'ovelha', 'celeiro', 'roca'],
  SkinScene.abyss: ['abismo', 'fundo do mar', 'agua-viva', 'submarino'],
  SkinScene.camp: ['acampamento', 'barraca', 'fogueira', 'trilha'],
  SkinScene.stadium: ['futebol', 'gol', 'jogo', 'estadio', 'campeonato'],
  SkinScene.bakery: ['padaria', 'pao', 'receita', 'bolo', 'forno'],
  SkinScene.toys: ['brinquedo', 'crianca', 'brincar', 'boneca'],
  SkinScene.picnic: ['piquenique', 'parque', 'morango', 'lanche'],
  SkinScene.amazon: ['amazonia', 'rio', 'boto', 'indigena', 'mata'],
  SkinScene.sunflower: ['girassol', 'flor', 'primavera', 'campo'],
  SkinScene.storm: ['tempestade', 'raio', 'trovao', 'temporal'],
  SkinScene.aloft: ['aviao', 'voo', 'aeroporto', 'nuvem'],
  SkinScene.lighthouse: ['farol', 'porto', 'barco', 'ilha'],
  SkinScene.west: ['faroeste', 'cavalo', 'cowboy', 'deserto'],
  SkinScene.desktop: ['computador', 'janela', 'arquivo', 'pasta'],
  SkinScene.cassette: ['fita', 'cassete', 'radio', 'anos 80'],
  SkinScene.kraft: ['papel', 'carta', 'artesanato', 'costura'],
  SkinScene.chalkboard: ['aula', 'escola', 'professor', 'prova'],
  SkinScene.carnival: ['carnaval', 'bloco', 'fantasia', 'samba'],
  SkinScene.birthday: ['aniversario', 'parabens', 'festa', 'presente'],
  SkinScene.teaParty: ['cha', 'visita', 'bolo', 'xicara'],
  SkinScene.knitting: ['trico', 'croche', 'la', 'cachecol'],
  SkinScene.candyFloss: ['parque', 'doce', 'passeio', 'festa'],
  SkinScene.waterfall: ['cachoeira', 'trilha', 'banho', 'rio'],
  SkinScene.bamboo: ['bambu', 'calma', 'respirar', 'jardim'],
  SkinScene.reef: ['coral', 'mergulho', 'peixe', 'mar'],
  SkinScene.eclipse: ['eclipse', 'lua', 'sol', 'sombra'],
  SkinScene.meteors: ['meteoro', 'desejo', 'estrela', 'ceu'],
  SkinScene.fog: ['neblina', 'frio', 'manha', 'serra'],
  SkinScene.museum: ['museu', 'arte', 'quadro', 'exposicao'],
  SkinScene.market: ['feira', 'fruta', 'verdura', 'compras'],
  SkinScene.castle: ['castelo', 'reino', 'princesa', 'cavaleiro'],
  SkinScene.arcade: ['jogo', 'fliperama', 'ficha', 'placar'],
  SkinScene.tubeTv: ['televisao', 'novela', 'desenho', 'canal'],
  SkinScene.circuit: ['circuito', 'placa', 'eletronica', 'arduino'],
  SkinScene.marble: ['marmore', 'elegante', 'casa', 'reforma'],
  SkinScene.cork: ['mural', 'lembrete', 'aviso', 'recado'],
  SkinScene.denim: ['jeans', 'roupa', 'calca', 'costura'],
  SkinScene.lanterns: ['lanterna', 'lago', 'desejo', 'paz'],
  SkinScene.easter: ['pascoa', 'ovo', 'chocolate', 'coelho'],
  SkinScene.newYear: ['ano novo', 'reveillon', 'fogos', 'meta'],
  SkinScene.plush: ['pelucia', 'brinquedo', 'abraco', 'quarto'],
  SkinScene.sleepy: ['sono', 'dormir', 'cama', 'descanso'],
  SkinScene.sushi: ['sushi', 'japones', 'jantar', 'peixe'],
  SkinScene.pizzeria: ['pizza', 'queijo', 'delivery', 'jantar'],
  SkinScene.watermelon: ['melancia', 'verao', 'fruta', 'suco'],
  SkinScene.chocolate: ['chocolate', 'doce', 'cacau', 'bombom'],
  SkinScene.burger: ['hamburguer', 'lanche', 'batata', 'combo'],
  SkinScene.barbecue: ['churrasco', 'carne', 'domingo', 'carvao'],
  SkinScene.cave: ['caverna', 'pedra', 'cristal', 'explorar'],
  SkinScene.veggies: ['horta', 'verdura', 'plantar', 'cenoura'],
  SkinScene.hive: ['mel', 'favo', 'abelha', 'doce'],
  SkinScene.tulips: ['tulipa', 'flor', 'campo', 'holanda'],
  SkinScene.submarine: ['submarino', 'mergulho', 'mar', 'capitao'],
  SkinScene.pirate: ['pirata', 'navio', 'tesouro', 'mar'],
  SkinScene.atlantis: ['atlantida', 'templo', 'mar', 'lenda'],
  SkinScene.iceberg: ['iceberg', 'gelo', 'polo', 'frio'],
  SkinScene.surf: ['surfe', 'onda', 'praia', 'prancha'],
  SkinScene.hurricane: ['vento', 'furacao', 'tempestade', 'alerta'],
  SkinScene.dawn: ['manha', 'acordar', 'cedo', 'sol'],
  SkinScene.kites: ['pipa', 'ferias', 'vento', 'brincar'],
  SkinScene.mars: ['marte', 'planeta', 'foguete', 'missao'],
  SkinScene.saturn: ['saturno', 'planeta', 'anel', 'orbita'],
  SkinScene.blackHole: ['buraco', 'negro', 'gravidade', 'universo', 'tempo'],
  SkinScene.constellations: ['constelacao', 'mapa', 'signo', 'astronomia'],
  SkinScene.microscope: ['biologia', 'celula', 'microscopio', 'prova'],
  SkinScene.egypt: ['egito', 'piramide', 'historia', 'deserto'],
  SkinScene.venice: ['veneza', 'gondola', 'italia', 'canal'],
  SkinScene.greece: ['grecia', 'ilha', 'viagem', 'branco'],
  SkinScene.rio: ['rio', 'praia', 'calcadao', 'bondinho'],
  SkinScene.sertao: ['sertao', 'nordeste', 'forro', 'cordel'],
  SkinScene.morocco: ['marrocos', 'tapete', 'tempero', 'mercado'],
  SkinScene.tokyo: ['toquio', 'japao', 'noite', 'lamen'],
  SkinScene.subway: ['metro', 'estacao', 'linha', 'pressa'],
  SkinScene.airport: ['aeroporto', 'voo', 'viagem', 'mala'],
  SkinScene.laundry: ['roupa', 'lavar', 'sabao', 'faxina'],
  SkinScene.fairies: ['fada', 'magia', 'bosque', 'encanto'],
  SkinScene.magic: ['magia', 'feitico', 'varinha', 'segredo'],
  SkinScene.mermaid: ['sereia', 'concha', 'perola', 'mar'],
  SkinScene.skyIslands: ['ilha', 'aventura', 'voar', 'sonho'],
  SkinScene.labyrinth: ['labirinto', 'enigma', 'caminho', 'busca'],
  SkinScene.chess: ['xadrez', 'jogo', 'estrategia', 'torneio'],
  SkinScene.cards: ['baralho', 'cartas', 'truco', 'jogo'],
  SkinScene.basketball: ['basquete', 'treino', 'quadra', 'cesta'],
  SkinScene.skate: ['skate', 'manobra', 'pista', 'role'],
  SkinScene.racing: ['corrida', 'carro', 'velocidade', 'pista'],
  SkinScene.watercolor: ['aquarela', 'tinta', 'pintar', 'arte'],
  SkinScene.piano: ['piano', 'musica', 'nota', 'recital'],
  SkinScene.rock: ['rock', 'banda', 'guitarra', 'show'],
  SkinScene.stainedGlass: ['vitral', 'vidro', 'cor', 'igreja'],
  SkinScene.pottery: ['barro', 'ceramica', 'vaso', 'argila'],
  SkinScene.circus: ['circo', 'show', 'palhaco', 'ingresso'],
  SkinScene.retrowave: ['anos', '80', 'sintetizador', 'noite', 'estrada'],
  SkinScene.polaroid: ['foto', 'lembranca', 'viagem', 'album'],
  SkinScene.typewriter: ['escrever', 'carta', 'conto', 'roteiro'],
  SkinScene.floorPlan: ['projeto', 'obra', 'planta', 'medida'],
  SkinScene.wood: ['madeira', 'marcenaria', 'oficina', 'movel'],
  SkinScene.tiles: ['azulejo', 'cozinha', 'casa', 'ceramica'],
  SkinScene.pitch: ['preto', 'escuro', 'simples', 'bateria'],
  SkinScene.aurora: ['aurora', 'luzes', 'norte'],
  SkinScene.codeRain: ['codigo', 'programar', 'bug', 'flutter', 'dart'],
  SkinScene.editor: ['codigo', 'programar', 'texto', 'escrever'],
  SkinScene.lavender: ['lavanda', 'flor', 'roxo'],
  SkinScene.mint: ['menta', 'hortela', 'verde'],
  SkinScene.citrus: ['limao', 'laranja', 'fruta'],
  SkinScene.soap: ['bolha', 'sabao', 'banho'],
  SkinScene.gum: ['chiclete', 'doce', 'rosa'],
  SkinScene.synthwave: ['neon', 'festa', 'musica', 'noite'],
  SkinScene.neonSign: ['neon', 'letreiro', 'noite'],
  SkinScene.pixelSky: ['pixel', 'jogo', 'game', 'retro'],
  SkinScene.lcd: ['jogo', 'game', 'retro', 'console'],
};

/// A pessoa escreveu algo ligado à cena? ("tempestade" na skin Chuva)
bool sceneKeywordHit(SkinScene scene, String recentText) {
  final words = _sceneWords[scene];
  if (words == null || recentText.isEmpty) return false;
  final folded = foldForSearch(recentText);
  return words.any((word) => RegExp('\\b$word').hasMatch(folded));
}
