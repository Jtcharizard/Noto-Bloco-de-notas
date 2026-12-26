import 'package:bloco_personalizavel/noto_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cartão de foto não tem teto de 360: foto vertical ocupa a largura', () {
    // Foto 9:16 numa largura de 320: altura 568.89, maior que o teto antigo.
    const width = 320.0;
    final height = notoPhotoCardHeight(width, 9 / 16);
    expect(height, closeTo(width * 16 / 9, .01));
    expect(height, greaterThan(360));
    // Foto panorâmica e quadrada também seguem o formato.
    expect(notoPhotoCardHeight(width, 2), closeTo(160, .01));
    expect(notoPhotoCardHeight(width, 1), closeTo(320, .01));
    // Sem formato conhecido: altura padrão, nunca zero ou infinito.
    expect(notoPhotoCardHeight(width, null), 200);
    expect(notoPhotoCardHeight(width, 0), 200);
  });
}
