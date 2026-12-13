import 'package:flutter_test/flutter_test.dart';
import 'package:bloco_personalizavel/noto_skins.dart';
import 'package:bloco_personalizavel/noto_vivo.dart';

void main() {
  // Sábado, 12/12/2026.
  final now = DateTime(2026, 12, 12, 10);

  group('calculadora na nota', () {
    test('contas simples', () {
      expect(calcLineValue('= 2 + 3 * 4'), 14);
      expect(calcLineValue('= (2 + 3) * 4'), 20);
      expect(calcLineValue('= 10 / 4'), 2.5);
      expect(calcLineValue('= 3x4'), 12);
      expect(calcLineValue('= -5 + 8'), 3);
    });

    test('porcentagem', () {
      expect(calcLineValue('= 15% de 200'), 30);
      expect(calcLineValue('= 200 + 15%'), 230);
      expect(calcLineValue('= 200 - 10%'), 180);
    });

    test('vírgula decimal e milhar', () {
      expect(calcLineValue('= 1,5 + 2,5'), 4);
      expect(calcLineValue('= 1.234 + 1'), 1235);
      expect(calcLineValue('= 1.234,56 * 2'), closeTo(2469.12, .001));
    });

    test('não é conta ou conta errada', () {
      expect(calcLineValue('arroz 25,90'), isNull);
      expect(calcLineValue('='), isNull);
      expect(calcLineValue('= abc'), isNull);
      expect(calcLineValue('= 10 / 0'), isNull);
      expect(calcLineValue('= 2 +'), isNull);
    });
  });

  group('preço e total da lista', () {
    test('preço no fim da linha', () {
      expect(priceLineValue('arroz 25,90'), 25.90);
      expect(priceLineValue('café R\$ 17,90'), 17.90);
      expect(priceLineValue('nota da prova 8,5'), isNull);
      expect(priceLineValue('25,90'), isNull);
      expect(priceLineValue('@prova 20/12'), isNull);
    });

    test('total só com 2 ou mais itens', () {
      expect(listTotal(['arroz 25,90']), isNull);
      expect(
        listTotal(['arroz 25,90', 'feijão 8,50', 'café 17,90']),
        closeTo(52.30, .001),
      );
    });
  });

  group('datas vivas', () {
    test('contagem de dias', () {
      expect(livingDateIn('@prova 20/12', now)?.text, 'faltam 8 dias');
      expect(livingDateIn('@prova 13/12', now)?.text, 'amanhã');
      expect(livingDateIn('@prova 12/12', now)?.text, 'é hoje');
      expect(livingDateIn('@prova 10/12', now)?.text, 'foi há 2 dias');
    });

    test('todo ano renova', () {
      expect(
        livingDateIn('@aniversário da mãe 15/03 todo ano', now)?.label,
        'aniversário da mãe',
      );
      // 15/03 já passou em 2026: conta para 2027.
      expect(
        livingDateIn('@aniversário 15/03 todo ano', now)!.days,
        DateTime.utc(2027, 3, 15)
            .difference(DateTime.utc(2026, 12, 12))
            .inDays,
      );
    });

    test('data inválida some', () {
      expect(livingDateIn('@prova 31/02', now), isNull);
      expect(livingDateIn('@prova 20/13', now), isNull);
      expect(livingDateIn('prova 20/12', now), isNull);
    });
  });

  group('formatação brasileira', () {
    test('número e dinheiro', () {
      expect(formatVivoNumber(30), '30');
      expect(formatVivoNumber(2.5), '2,5');
      expect(formatVivoNumber(1234.56), '1.234,56');
      expect(formatVivoMoney(52.3), '52,30');
      expect(formatVivoMoney(1234.5), '1.234,50');
    });
  });

  group('palavra que acorda a cena', () {
    test('chuva na skin Chuva', () {
      expect(
        sceneKeywordHit(SkinScene.rain, 'hoje caiu uma tempestade'),
        isTrue,
      );
      expect(sceneKeywordHit(SkinScene.rain, 'comprei arroz'), isFalse);
      expect(sceneKeywordHit(SkinScene.calm, 'tempestade'), isFalse);
    });
  });
}
