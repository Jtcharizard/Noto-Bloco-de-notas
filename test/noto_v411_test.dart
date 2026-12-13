import 'package:flutter_test/flutter_test.dart';
import 'package:bloco_personalizavel/noto_vivo.dart';

void main() {
  group('calculadora com igual no fim', () {
    test('jeito calculadora de escrever', () {
      expect(calcLineValue('1+1='), 2);
      expect(calcLineValue('15% de 200 ='), 30);
      expect(calcLineValue('200 + 15% ='), 230);
    });

    test('igual no começo continua valendo', () {
      expect(calcLineValue('= 1 + 1'), 2);
    });

    test('sem igual nas pontas não é conta', () {
      expect(calcLineValue('1+1'), isNull);
      expect(calcLineValue('1+1=2'), isNull);
      expect(calcLineValue('='), isNull);
    });
  });
}
