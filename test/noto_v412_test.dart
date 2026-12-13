import 'package:flutter_test/flutter_test.dart';
import 'package:bloco_personalizavel/noto_vivo.dart';

void main() {
  // Sábado, 12/12/2026.
  final now = DateTime(2026, 12, 12, 10);

  group('etiquetinha do lado da linha', () {
    test('conta e data futura e passada, cada uma na sua linha', () {
      final chips = vivoLineChips(
        'Compras\n1+1=\n@prova 20/12\n@entrega 10/12',
        now,
      );
      expect(chips[1]?.text, '= 2');
      expect(chips[2]?.text, 'faltam 8 dias');
      expect(chips[2]?.date, isTrue);
      expect(chips[3]?.text, 'foi há 2 dias');
      expect(chips.containsKey(0), isFalse);
    });
  });

  group('calculadora aceita qualquer conta', () {
    test('potência, raiz e fatorial', () {
      expect(calcLineValue('2^10='), 1024);
      expect(calcLineValue('2**10 ='), 1024);
      expect(calcLineValue('√16='), 4);
      expect(calcLineValue('raiz quadrada de 25 ='), 5);
      expect(calcLineValue('5! ='), 120);
    });

    test('constantes, trigonometria e log', () {
      expect(calcLineValue('sen 30 ='), closeTo(0.5, 1e-9));
      expect(calcLineValue('cos(60)='), closeTo(0.5, 1e-9));
      expect(calcLineValue('log 100 ='), closeTo(2, 1e-9));
      expect(calcLineValue('2pi ='), closeTo(6.283185307, 1e-9));
      expect(calcLineValue('1e3 + 1 ='), 1001);
    });

    test('resultado com mais casas', () {
      expect(formatVivoNumber(1 / 3), '0,333333');
      expect(formatVivoNumber(2.5), '2,5');
    });
  });
}
