part of 'noto_scenes.dart';

/// Cenas dos temas da 5.0, em unidades: a tela tem sempre 100 de largura e
/// [h] de altura. Todo movimento fecha o ciclo sem pulo.
extension _WorldScenes on SkinScenePainter {
  void _art(Canvas c, Size s, List<int> colors, void Function(ArtPen p, double h) draw) {
    _bg(c, s, [for (final hex in colors) 0xFF000000 | hex]);
    if (s.width <= 0) return;
    c.save();
    c.scale(s.width / 100);
    draw(ArtPen(c), s.height * 100 / s.width);
    c.restore();
  }

  double _sn(int k, [double phase = 0]) => math.sin(t * SkinScenePainter._tau * k + phase);

  /// Fração do caminho do item [i], que recomeça sem pulo.
  double _go(int i, [int k = 1]) => (t * k + _r(i, 41)) % 1;

  // ---------------------------------------------------------------- Fofos

  void _plushScene(Canvas c, Size s) => _art(c, s, [0xFFF1E4, 0xFFE3D0, 0xF9D0BE], (p, h) {
        for (var i = 0; i < 5; i++) {
          for (var j = 0; j < h / 24; j++) {
            final x = i * 25.0 + (j.isEven ? 0 : 12), y = 10 + j * 24.0;
            p.b([x - 4, y - 2, x, y - 1, x + 4, y - 2, x + 3, y + 2, x, y + 5, x - 3, y + 2], 0xE8A08C, .22);
          }
        }
        for (var i = 0; i < 26; i++) {
          p.l(i * 4.0, h * .7, i * 4.0 + 2, h * .7, .8, 0xB8455A, .5);
        }
        p.r(0, h * .72, 100, h, 0, 0xE9B49A);
        // Urso, coelho e bola empilhados.
        void ear(double x, double y, double r, int a, int b) => p..d(x, y, r, a)..d(x, y, r * .55, b);
        final n = _sn(1) * .04;
        p.at(27, h * .74, () {
          p..o(0, -13, 27, 27, 0xC98B5E)..o(0, -11, 16, 17, 0xF0CFA4);
          ear(-9, -39, 5, 0xC98B5E, 0xF0CFA4);
          ear(9, -39, 5, 0xC98B5E, 0xF0CFA4);
          p..d(0, -31, 12, 0xC98B5E)..o(0, -27, 10, 8, 0xF0CFA4)..o(0, -29, 4, 2.6, 0x4A2E2A);
          p..d(-5, -33, 1.5, 0x4A2E2A)..d(5, -33, 1.5, 0x4A2E2A);
          p..o(-13, -14, 7, 14, 0xC98B5E)..o(13, -14, 7, 14, 0xC98B5E)..o(-8, 0, 11, 8, 0xC98B5E)..o(8, 0, 11, 8, 0xC98B5E);
          p..l(-3, -12, 3, -6, 1, 0xB8455A)..l(3, -12, -3, -6, 1, 0xB8455A);
        }, turn: n);
        p.at(71, h * .74, () {
          for (final k in [-1.0, 1.0]) {
            p..o(k * 5, -44, 7, 24, 0xF4B6C2)..o(k * 5, -43, 3.4, 17, 0xFFE3E8);
            p..o(k * 7, 0, 10, 7, 0xF4B6C2);
          }
          p..o(0, -11, 22, 23, 0xF4B6C2)..o(0, -28, 22, 19, 0xF4B6C2);
          for (final k in [-1.0, 1.0]) {
            p..ring(k * 5, -29, 2, .9, 0x5B3340)..d(k * 5, -29, .7, 0x5B3340);
          }
          p..o(0, -25, 2.6, 1.8, 0xB8455A)..r(-4, -14, 8, 8, 1, 0x7FB7B0);
        }, turn: -n);
        p.at(50, h * .8 + (_sn(2)).abs() * -5, () {
          p..d(0, 0, 9, 0x7FB7B0)..arc(0, 0, 9, .1, .3, 2, 0xFFF1E4)..star(0, 0, 4, 0xF2C95B);
        }, turn: t * SkinScenePainter._tau);
        for (var i = 0; i < 5; i++) {
          final x = 8 + i * 21.0, y = h * (.9 + _r(i, 3) * .06);
          p..d(x, y, 3, [0xB8455A, 0xF2C95B, 0x7FB7B0, 0xF4B6C2, 0x8C78B8][i])..d(x - .9, y, .5, 0xFFFFFF)..d(x + .9, y, .5, 0xFFFFFF);
        }
      });

  void _sleepyScene(Canvas c, Size s) => _art(c, s, [0x1E1A44, 0x2F2A63, 0x5A4A8C], (p, h) {
        for (var i = 0; i < 30; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .7, .5 + _r(i, 3) * .6, 0xFFF2C9, .4 + .4 * _sn(2, i * 1.0).abs());
        }
        // Lua dormindo, com touca.
        p.at(50, h * .24 + _sn(1) * 1.5, () {
          p..glow(0, 0, 34, 0xFFD98A, .4)..d(0, 0, 15, 0xFFE4A3)..arc(-5, 0, 3, 0, .5, 1, 0x8A6236)..arc(5, 0, 3, 0, .5, 1, 0x8A6236);
          p..arc(0, 5, 2.6, .05, .4, 1, 0x8A6236)..o(-9, 5, 4, 2.4, 0xF7A98C, .7)..o(9, 5, 4, 2.4, 0xF7A98C, .7);
          p..p([-13, -7, 13, -9, 20, -22, 4, -20], 0x8F7BDC)..r(-15, -11, 30, 5, 2.5, 0xF6F1FF)..d(20, -22, 3, 0xF6F1FF);
        }, turn: _sn(1) * .06);
        for (var i = 0; i < 5; i++) {
          final x = 10 + i * 20.0, len = h * (i.isEven ? .13 : .07), sw = _sn(1, i * 1.2) * 1.6;
          p.l(x, 0, x + sw, len, .5, 0xB9A8FF, .7);
          i.isEven ? p.star(x + sw, len + 4, 4.4, 0xFFD98A) : p.b([x + sw - 6, len + 5, x + sw - 3, len, x + sw + 3, len, x + sw + 6, len + 5, x + sw, len + 6], 0xF6F1FF);
        }
        for (var i = 0; i < 3; i++) {
          final k = _go(i), x = 70 + math.sin(k * 7) * 3 + k * 10, y = h * (.66 - k * .24), z = 2 + k * 2;
          p..l(x, y, x + z, y, .7, 0xF6F1FF, 1 - k)..l(x + z, y, x, y + z, .7, 0xF6F1FF, 1 - k)..l(x, y + z, x + z, y + z, .7, 0xF6F1FF, 1 - k);
        }
        // Cama com travesseiro e coberta de retalhos.
        final y = h * .76, breathe = _sn(1) * 1.2;
        p..r(4, y - 16, 5, h, 2, 0x7B5EA7)..r(91, y - 8, 5, h, 2, 0x7B5EA7)..r(9, y - 6, 30, 13, 6, 0xF6F1FF);
        p.hill(h, (x) => y + 4 - (math.exp(-math.pow((x - 58) / 22, 2)) * (9 + breathe)), 0x6E8FD8);
        for (var i = 0; i < 24; i++) {
          final x = (i % 6) * 18.0 - 2, z = y + 14 + (i ~/ 6) * 14;
          p.r(x, z, 15, 11, 2, [0x8F7BDC, 0xF2A8C0, 0xFFD98A, 0x7FC8C0][(i * 3 + i ~/ 6) % 4], .55);
        }
      });

  // ---------------------------------------------------------- Comidinhas

  void _sushiScene(Canvas c, Size s) => _art(c, s, [0xFFF6EC, 0xFFEBDD, 0xF7D9C4], (p, h) {
        for (var j = 0; j < 4; j++) {
          for (var i = 0; i < 9; i++) {
            final x = i * 13.0 + (j.isEven ? 0 : 6.5), y = 6 + j * 6.5;
            for (final r in [6.4, 4.4, 2.4]) {
              p.arc(x, y + 3, r, .5, .5, .5, 0xC23B3B, .28);
            }
          }
        }
        void piece(double x, double y, int kind) => p.at(x, y, () {
              p..o(0, 5, 21, 7, 0xFFFFFF)..o(0, 4.4, 16, 4.6, 0xE3D3C6);
              if (kind == 0) {
                p..b([-8, 3, -8, -3, 0, -4, 8, -3, 8, 3, 0, 4], 0xFFFFFF)..b([-10, 0, -8, -6, 0, -8, 8, -6, 10, 0, 0, -3], 0xFA8A5F);
                p..l(-4, -6, -6, -2, .7, 0xFFD2B8)..l(1, -7, -1, -3, .7, 0xFFD2B8)..l(6, -6, 4, -2, .7, 0xFFD2B8);
              } else if (kind == 1) {
                p..r(-7, -5, 14, 9, 2, 0x24402F)..o(0, -5, 14, 6, 0xFFFFFF)..o(0, -5, 7, 3, 0xF6733F)..o(2, -5.4, 3, 1.6, 0x7DB35A);
              } else {
                p..b([-7, 4, 0, -10, 7, 4], 0xFFFFFF)..r(-3.4, -2, 6.8, 6, .6, 0x24402F);
              }
            });
        // Duas esteiras, cada uma para um lado.
        for (final (row, dir) in [(.36, 1), (.6, -1)]) {
          final y = h * row;
          p..r(-2, y + 7, 104, 7, 0, 0x8C4A36)..r(-2, y + 6, 104, 3, 0, 0xB9694A);
          for (var i = 0; i < 6; i++) {
            final x = ((i / 5 + t * dir) % 1) * 125 - 12;
            piece(x, y, i % 3);
            p.l(x + 12, y + 11, x + 12, y + 13, .8, 0xF7D9C4);
          }
        }
        p.r(0, h * .82, 100, h, 0, 0xC98B5E);
        p.r(0, h * .82, 100, 2, 0, 0xE0A878);
        p..l(56, h * .86, 94, h * .9, 1.6, 0x6B2D28)..l(56, h * .89, 94, h * .92, 1.6, 0x6B2D28);
        p..o(24, h * .9, 22, 9, 0x2F6B4F)..o(24, h * .89, 17, 6, 0x3A2422);
        for (var i = 0; i < 3; i++) {
          p.k([20.0 + i * 4, h * .87, 21 + i * 4 + _sn(1, i * 1.0) * 2, h * .83, 20.0 + i * 4, h * .79], .9, 0xFFFFFF, .7);
        }
      });

  void _pizzeriaScene(Canvas c, Size s) => _art(c, s, [0xFFE9BE, 0xF6C98C, 0xD98A55], (p, h) {
        final top = h * .08, brick = h * .62;
        for (var j = 0; j * 6.0 < brick - top; j++) {
          for (var i = 0; i < 9; i++) {
            p.r(i * 12.5 - (j.isEven ? 0 : 6), top + j * 6, 11.6, 5.2, .8, [0xC96F4A, 0xBC6040, 0xD27D55][(i + j * 2) % 3], .55);
          }
        }
        // Boca do forno e a lenha.
        final y = h * .48, f = _sn(6) * 1.4;
        p..o(50, y, 74, 62, 0x7A3A26)..o(50, y + 1, 62, 50, 0x2B120C)..glow(50, y + 10, 34, 0xFF8A2B, .8);
        for (var i = 0; i < 6; i++) {
          final x = 30 + i * 8.0, k = 11 + _r(i, 5) * 8 + _sn(5, i * 2.0) * 2.4;
          p..b([x - 5, y + 18, x - 3, y + 14 - k * .5, x + f, y + 16 - k * 1.3, x + 3, y + 14 - k * .5, x + 5, y + 18], 0xFF7A1F, .9);
          p.b([x - 3, y + 18, x, y + 16 - k * .7, x + 3, y + 18], 0xFFD34D);
        }
        p..r(12, y + 17, 76, 6, 2, 0x7A3A26)..l(28, y + 17, 60, y + 14, 3, 0x5B2B17)..l(40, y + 14, 72, y + 17, 3, 0x6B3520);
        // Mesa xadrez e a pizza girando com a fatia puxada.
        final m = h * .72;
        p.r(0, m, 100, h, 0, 0xFFF8EA);
        for (var i = 0; i < 40; i++) {
          if ((i ~/ 8 + i).isEven) p.r((i % 8) * 12.5, m + (i ~/ 8) * 12.5, 12.5, 12.5, 0, 0xD9402F, .75);
        }
        final pull = (_sn(1) + 1) * 4;
        void slice(double a) => p.at(50, h * .86, () {
              p..p([0, 0, -7, -23, 0, -25, 7, -23], 0xE0A050)..p([0, 0, -6, -20, 0, -22, 6, -20], 0xFFD35A);
              p..d(0, -16, 2.4, 0xC8381F)..d(-1.4, -9, 1.8, 0xC8381F)..o(2.4, -12, 3, 1.4, 0x4F7F3A);
            }, turn: a);
        p.o(50, h * .86, 60, 58, 0xB97A45);
        for (var i = 1; i < 11; i++) {
          slice(i * math.pi * 2 / 11);
        }
        p.at(0, -pull, () {
          p..l(47, h * .86 - 6, 46, h * .86 - 6 + pull, 1.2, 0xFFD35A)..l(53, h * .86 - 8, 54, h * .86 - 8 + pull, 1, 0xFFD35A);
          slice(0);
        });
      });

  void _watermelonScene(Canvas c, Size s) => _art(c, s, [0xFFF3E8, 0xFFDCDC, 0xFFB8BE], (p, h) {
        for (var i = 0; i < 9; i++) {
          p.p([0, 0, 200 * math.cos(i * .2 + .02), 260 * math.sin(i * .2 + .02), 200 * math.cos(i * .2 + .1), 260 * math.sin(i * .2 + .1)], 0xFFFFFF, .45);
        }
        p..glow(4, 4, 30, 0xFFD24D, .7)..d(4, 4, 13, 0xFFC93C);
        void slice(double x, double y, double k, double a) => p.at(x, y, () {
              p.c.save();
              p.c.clipRect(const Rect.fromLTRB(-40, 0, 40, 40));
              p..d(0, 0, 24, 0x2E8B57)..d(0, 0, 21.6, 0xD8F0C0)..d(0, 0, 20, 0xF2455F);
              for (var i = 0; i < 9; i++) {
                final v = .3 + (i % 5) * .64, r = i < 5 ? 15.0 : 8.5;
                p.o(math.cos(v) * r, math.sin(v) * r, 1.5, 2.6, 0x3D1B24);
              }
              for (var i = 0; i < 6; i++) {
                p.arc(0, 0, 22.8, .03 + i * .08, .02, 2, 0x1D6B40);
              }
              p.c.restore();
            }, turn: a, s: k);
        slice(70, h * .16, .8, -.35 + _sn(1) * .06);
        slice(20, h * .32, .62, .4 + _sn(1, 1) * .08);
        slice(78, h * .45, .5, .15 + _sn(1, 2) * .1);
        for (var i = 0; i < 14; i++) {
          final k = _go(i);
          p.at(_r(i, 2) * 100 + _sn(1, i * 1.0) * 2, k * h * 1.05 - 4, () => p.o(0, 0, 1.6, 2.8, 0x3D1B24, .8), turn: k * 9);
        }
        // Grama com duas melancias inteiras.
        p.hill(h, (x) => h * .84 + math.sin(x * .09) * 2, 0x8CCB6B);
        for (final (x, k) in [(24.0, 1.0), (78.0, .72)]) {
          p.at(x, h * .82, () {
            p.o(0, 0, 40, 32, 0x2E8B57);
            for (var i = -2; i <= 2; i++) {
              p.k([i * 3.0, -15, i * 9.0 + 1.4, -6, i * 9.0 - 1.4, 4, i * 3.0, 15], 2.2, 0x1D6B40);
            }
            p..k([0, -16, 3, -20, 8, -19], 1.4, 0x4E7A33)..o(-9, -8, 8, 4, 0xFFFFFF, .25);
          }, s: k, turn: _sn(1, x) * .04);
        }
        for (var i = 0; i < 30; i++) {
          p.l(i * 3.5, h, i * 3.5 + _sn(1, i * .7), h * .93 - _r(i, 8) * 5, 1.4, 0x5FAE4E);
        }
      });

  void _chocolateScene(Canvas c, Size s) => _art(c, s, [0x4A271C, 0x3B2018, 0x24110C], (p, h) {
        for (var i = 0; i < 4; i++) {
          for (var j = 0; j < h / 25 + 1; j++) {
            final x = i * 25.0 + 1.5, y = j * 25.0 + 1.5;
            p..r(x, y, 22, 22, 2.5, 0x5E3425)..p([x + 1, y + 1, x + 21, y + 1, x + 17, y + 5, x + 5, y + 5], 0x7E4B35)..p([x + 1, y + 21, x + 21, y + 21, x + 17, y + 17, x + 5, y + 17], 0x2E1710);
          }
        }
        // Calda escorrendo do alto.
        double drip(double x) => h * .1 + math.sin(x * .19) * 6 + math.sin(x * .43 + 1) * 5 + _sn(1, x * .1) * 1.6;
        final path = Path()..moveTo(-2, -2);
        for (var x = -2.0; x <= 102; x += 1.5) {
          path.lineTo(x, drip(x));
        }
        p.c.drawPath(path..lineTo(102, -2)..close(), _fill(_a(0xFFD9774A)));
        for (var x = 6.0; x < 100; x += 16) {
          p.k([x, 3, x + 1, drip(x) * .5, x, drip(x) - 4], 1.2, 0xFFD2AE, .7);
        }
        // Caixa de bombons.
        final y = h * .74;
        p..r(4, y, 92, h * .23, 3, 0xF0B27A)..r(7, y + 3, 86, h * .23 - 6, 2, 0x5B2B3A);
        for (var i = 0; i < 8; i++) {
          final x = 17 + (i % 4) * 22.0, z = y + h * (.064 + (i ~/ 4) * .1);
          p..o(x, z + 3, 18, 13, 0xF7DFC5)..o(x, z, 14, 12, [0x3B1D14, 0xF7E6D0, 0x8A4B2C, 0xC24F5E][i % 4]);
          i.isEven ? p.k([x - 5, z - 1, x - 1, z - 4, x + 1, z + 2, x + 5, z - 1], 1, i % 4 == 0 ? 0xF0B27A : 0xFFFFFF) : p.star(x, z - 1, 3, i % 4 == 1 ? 0x8A4B2C : 0xF7E6D0);
          p.d(x + 4, z - 4, .6 + .6 * _sn(2, i * 1.3).abs(), 0xFFFFFF, .8);
        }
      });

  void _burgerScene(Canvas c, Size s) => _art(c, s, [0x2B1B2E, 0x3B2236, 0x54283A], (p, h) {
        for (var i = 0; i < 48; i++) {
          if ((i + i ~/ 8).isEven) p.r((i % 8) * 12.5, h * .84 + (i ~/ 8) * 8, 12.5, 8, 0, 0xFFF5E0, .85);
        }
        // Letreiro com lâmpadas correndo.
        p..r(12, h * .06, 76, 25, 6, 0xE4572E)..r(15, h * .06 + 3, 70, 19, 4, 0x3A1420);
        for (var i = 0; i < 24; i++) {
          final x = i < 10 ? 16 + i * 7.5 : i < 12 ? 86.5 : i < 22 ? 84 - (i - 12) * 7.5 : 13.5;
          final y = i < 10 ? h * .06 + 1.5 : i < 12 ? h * .06 + 8 + (i - 10) * 8 : i < 22 ? h * .06 + 23.5 : h * .06 + 8 + (i - 22) * 8;
          final on = ((i + (t * 24).floor()) % 3) == 0;
          p.d(x, y, 1.1, on ? 0xFFF3B0 : 0xA84A30);
        }
        final glow = .75 + .25 * _sn(3);
        for (final (i, x) in [34.0, 50.0, 66.0].indexed) {
          i == 1 ? (p..star(x, h * .06 + 12.5, 6, 0xFFC24A, glow)) : (p..ring(x, h * .06 + 12.5, 4, 1.3, 0x5FD6C8, glow)..l(x, h * .06 + 8, x, h * .06 + 17, 1.3, 0x5FD6C8, glow));
        }
        // Hambúrguer gigante respirando em camadas.
        final y = h * .66, g = (_sn(1) + 1) * 1.6;
        p.at(50, y, () {
          p..o(0, 16, 74, 8, 0x000000, .3)..r(-30, 5, 60, 11, 5, 0xE0A04C);
          p..r(-32, -1 - g * .4, 64, 7, 3.5, 0x5E2F20)..p([-31, -2 - g, 31, -2 - g, 20, 5 - g, 12, -1 - g, -4, 7 - g, -14, -1 - g], 0xFFC83D);
          p..r(-30, -7 - g * 1.6, 60, 5, 2.5, 0xD93A2E);
          p.b([for (var i = 0; i < 12; i++) ...[-34 + i * 6.2, (i.isEven ? -7.0 : -11.0) - g * 2.2], 30, -13 - g * 2.2, -30, -13 - g * 2.2], 0x7CB84A);
          p.b([-31, -11 - g * 3, -31, -25 - g * 3, -14, -36 - g * 3, 14, -36 - g * 3, 31, -25 - g * 3, 31, -11 - g * 3], 0xEDB05A);
          for (var i = 0; i < 9; i++) {
            p.at(-18 + (i % 5) * 9.0 + (i > 4 ? 4 : 0), (i > 4 ? -29.0 : -23.0) - g * 3, () => p.o(0, 0, 3, 1.6, 0xFFF1CF), turn: _r(i, 3) * 2);
          }
        });
        for (final x in [8.0, 92.0]) {
          p..r(x - 4, h * .72, 8, 20, 2, x < 50 ? 0xE4572E : 0xFFC24A)..p([x - 1.4, h * .72, x + 1.4, h * .72, x, h * .72 - 7], x < 50 ? 0xE4572E : 0xFFC24A);
        }
      });

  void _barbecueScene(Canvas c, Size s) => _art(c, s, [0x2B2436, 0x4A2B2E, 0x7A3A24], (p, h) {
        for (var i = 0; i < 18; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .4, .5, 0xFFF1E0, .5);
        }
        // Varal de luz.
        p.k([0, h * .1, 25, h * .17, 50, h * .13, 75, h * .19, 100, h * .1], .5, 0x1C1210);
        for (var i = 0; i < 7; i++) {
          final x = 8 + i * 14.0, y = h * .15 + math.sin(i * 1.7) * 3;
          p..glow(x, y + 2, 7, 0xFFD27A, .4 + .2 * _sn(2, i * 1.0))..d(x, y + 2, 1.5, 0xFFE9B0);
        }
        p.hill(h, (x) => h * .58 - (x < 34 ? 10 : 0) + math.sin(x * .4) * 1.4, 0x3A2A22);
        // Fumaça.
        for (var i = 0; i < 9; i++) {
          final k = _go(i);
          p.d(50 + (_r(i, 2) - .5) * 40 + math.sin(k * 6 + i) * 5, h * (.68 - k * .5), 3 + k * 9, 0xE8D5C8, .16 * (1 - k));
        }
        // Churrasqueira com espetos girando.
        final y = h * .72;
        p..r(8, y + 6, 84, h, 3, 0x9C4F34);
        for (var i = 0; i < 24; i++) {
          p.r(9 + (i % 6) * 14.0, y + 12 + (i ~/ 6) * 7, 13, 6, .6, 0xB6613F, .7);
        }
        p..r(8, y, 84, 9, 2, 0x2A1512)..glow(50, y + 6, 46, 0xFF6A1F, .5);
        for (var i = 0; i < 26; i++) {
          p.d(11 + i * 3.1, y + 5 + _r(i, 3) * 2, 2.2, [0xFF7A2B, 0xE2432E, 0x4A1D16][i % 3], .6 + .4 * _sn(3, i * 1.0).abs());
        }
        for (var i = 0; i < 4; i++) {
          final z = y - 6 - i * 6.5, tw = _sn(1, i * 1.6);
          p.l(4, z, 96, z, 1, 0xD8CFC8);
          for (var j = 0; j < 6; j++) {
            final kind = (i + j) % 3;
            p.r(16 + j * 12.0, z - 3 - tw * .5, 9, 6 + tw, 2.4, [0x9C4326, 0xD98A3C, 0x6FA04A][kind]);
            if (kind == 0) p.l(18 + j * 12.0, z - 1.4 + tw, 22 + j * 12.0, z - 1.4 + tw, .8, 0xE9A07A);
          }
        }
      });

  // ------------------------------------------------------------ Natureza

  void _caveScene(Canvas c, Size s) => _art(c, s, [0x0E0D20, 0x1D1B3E, 0x2A2658], (p, h) {
        p.glow(52, h * .46, 60, 0x7FE0E8, .28);
        p.b([14, h * .2, 50, h * .1, 88, h * .22, 94, h * .6, 60, h * .74, 12, h * .66], 0x2F2C66, .7);
        for (var i = 0; i < 13; i++) {
          final x = i * 8.4, len = h * (.08 + _r(i, 1) * .2);
          p..p([x - 6, -1, x + 6, -1, x + 1, len], 0x14122C)..l(x - 1, 2, x + .5, len * .8, .8, 0x3D3978);
          final k = _go(i, 2);
          if (i % 4 == 1) p.o(x + 1, len + k * k * (h * .74 - len), 1.2, 2, 0x9FF0F5, 1 - k * .4);
        }
        void crystal(double x, double y, double k, int hex, double a) => p.at(x, y, () {
              p.glow(0, -9, 20, hex, .3 + .15 * _sn(1, x));
              for (final (v, l) in [(-.5, 13.0), (.45, 15.0), (0.0, 23.0)]) {
                p.at(0, 0, () {
                  p..p([-3.4, 0, -3.4, -l * .7, 0, -l, 3.4, -l * .7, 3.4, 0], hex)..p([0, 0, 0, -l, 3.4, -l * .7, 3.4, 0], 0xFFFFFF, .28)..p([-3.4, 0, -3.4, -l * .7, -1.4, -l * .8, -1.4, 0], 0x000000, .16);
                }, turn: v);
              }
            }, s: k, turn: a);
        final y = h * .74;
        crystal(14, y, 1.2, 0xB98CFF, .1);
        crystal(36, y - 3, .7, 0x7FE0E8, -.1);
        crystal(84, y, 1.5, 0x7FE0E8, -.12);
        crystal(66, y - 3, .7, 0xFF9AD0, .15);
        p..r(0, y, 100, h, 0, 0x0B2338);
        for (var i = 0; i < 16; i++) {
          final x = _r(i, 2) * 100, z = y + 3 + _r(i, 3) * (h - y);
          p.l(x + _sn(1, i * 1.0) * 3, z, x + 8 + _sn(1, i * 1.0) * 3, z, .7, [0x7FE0E8, 0xB98CFF, 0xFF9AD0][i % 3], .5);
        }
        p..b([-6, h, -4, h * .82, 14, h * .86, 26, h], 0x14122C)..b([70, h, 84, h * .87, 104, h * .8, 106, h], 0x14122C);
      });

  void _veggiesScene(Canvas c, Size s) => _art(c, s, [0x9FD8F2, 0xD8F0F5, 0xF3F8E6], (p, h) {
        p..glow(80, h * .12, 28, 0xFFF3B0, .9)..d(80, h * .12, 7, 0xFFE27A);
        for (var i = 0; i < 3; i++) {
          final x = _go(i) * 150 - 25, y = h * (.1 + i * .08);
          p..o(x, y, 28, 7, 0xFFFFFF, .9)..o(x - 4, y - 3, 13, 9, 0xFFFFFF, .9)..o(x + 6, y - 2, 11, 7, 0xFFFFFF, .9);
        }
        p..hill(h, (x) => h * .4 + math.sin(x * .06) * 5, 0xA8D67F)..hill(h, (x) => h * .46 + math.sin(x * .05 + 2) * 3, 0x86C060);
        // Galpão, cerca e varal de vagens.
        p..r(8, h * .36, 24, 16, 0, 0xB4553A)..p([5, h * .36, 13, h * .36 - 9, 27, h * .36 - 9, 35, h * .36], 0x7A3426)..r(15, h * .36 + 5, 10, 11, 0, 0xF3E6D0)..l(15, h * .36 + 5, 25, h * .36 + 16, 1, 0xB4553A)..l(25, h * .36 + 5, 15, h * .36 + 16, 1, 0xB4553A);
        for (var i = 0; i < 12; i++) {
          p..r(38 + i * 5.4, h * .44, 2.6, 11, .8, 0xFFF9EC)..p([38 + i * 5.4, h * .44, 39.3 + i * 5.4, h * .44 - 2, 40.6 + i * 5.4, h * .44], 0xFFF9EC);
        }
        p..r(37, h * .44 + 3, 65, 1.6, 0, 0xFFF9EC)..r(37, h * .44 + 7, 65, 1.6, 0, 0xFFF9EC);
        // Canteiros: terra com fileiras de couve, cenoura, tomate e abóbora-menina.
        for (var row = 0; row < 4; row++) {
          final y = h * (.57 + row * .125), k = .72 + row * .16;
          p..b([-8, y + 11 * k, -6, y - 1, 24, y - 3, 60, y - 2, 104, y - 1, 108, y + 11 * k, 50, y + 13 * k], 0x7A4E34)..b([-8, y + 4, -6, y - 2, 24, y - 4, 60, y - 3, 104, y - 2, 108, y + 3, 50, y + 3], 0x946244);
          for (var i = 0; i < 7; i++) {
            final x = (i + (row.isEven ? .5 : .1)) * 15.6, sw = _sn(1, i * .9 + row) * .05;
            p.at(x, y, () {
              switch (row) {
                case 0:
                  p..l(0, 2, 0, -20, 1, 0x8A6A44);
                  for (var j = 0; j < 4; j++) {
                    p..o((j.isEven ? -3 : 3), -3 - j * 5.0, 7, 4.4, 0x5FA047)..d((j.isEven ? 3.4 : -3.4), -4 - j * 4.6, 2.5, j == 3 ? 0xF2A03C : 0xE8402F);
                  }
                case 1:
                  for (var j = -2; j <= 2; j++) {
                    p.k([0, 0, j * 1.6, -7, j * 3.4, -12], 1.4, j.isEven ? 0x4F9A3C : 0x74B84F);
                  }
                  p..b([-3.4, 1, -3, -2.4, 3, -2.4, 3.4, 1, 0, 4], 0xF2812C)..l(-2, 0, 0, .4, .6, 0xC95F18);
                case 2:
                  for (var j = 0; j < 6; j++) {
                    p.at(0, -4, () => p.b([0, 1, -4, -4, -3, -10, 0, -11, 3, -10, 4, -4], j.isEven ? 0x6FB548 : 0x8CCB60), turn: (j - 2.5) * .5);
                  }
                  p..d(0, -5, 4.6, 0xB9E388)..k([-3, -5, 0, -8, 3, -5], .7, 0x6FB548)..k([-2, -3, 0, -6, 2, -3], .7, 0x6FB548);
                default:
                  p..k([-8, 1, 0, -3, 8, 1], 1.3, 0x4F9A3C)..o(-6, -4, 8, 6, 0x5FA047)..b([-6, 0, -5, -6, 0, -8, 5, -6, 6, 0, 0, 3], 0xA06BC0)..k([-3, -5, -3.6, -2, -3, 0], .8, 0xD9B8EC)..p([-3, -7, 0, -10, 3, -7, 0, -5.4], 0x4F9A3C);
              }
            }, s: k, turn: sw);
          }
        }
        // Regador passando com as gotas.
        final x = 50 + _sn(1) * 26, y = h * .5;
        p.at(x, y, () {
          p..r(-8, -8, 15, 13, 2, 0x4F9DC0)..o(-.5, -8, 15, 4, 0x2F7394)..k([7, 0, 13, -3, 18, -9], 2.4, 0x4F9DC0)..p([16, -8, 19, -13, 23, -9, 19, -5], 0x2F7394)..arc(-8, -2, 5, .22, .56, 1.8, 0x2F7394);
        }, turn: .34);
        for (var i = 0; i < 10; i++) {
          final k = _go(i, 3);
          p.o(x + 22 + (i % 5) * 1.4 + k * 4, y + k * 18, 1, 2.2, 0x5FB8E8, 1 - k * .7);
        }
      });

  void _hiveScene(Canvas c, Size s) => _art(c, s, [0xFFE9A0, 0xFFD566, 0xF5B233], (p, h) {
        for (var j = -1; j < h / 13 + 1; j++) {
          for (var i = -1; i < 7; i++) {
            final x = i * 17.0 + (j.isEven ? 0 : 8.5), y = j * 14.6, full = _r(i + j * 9, 5);
            p.star(x, y, 9.6, 0xE09A1A, .55, 3, 1);
            p.star(x, y, 8, full > .55 ? 0xF7B52C : 0xFFE9A8, .9, 3, 1);
            if (full > .55) p.k([x - 4, y - 3, x - 1, y - 5, x + 2, y - 5], 1, 0xFFF6D0, .4 + .4 * _sn(1, x).abs());
          }
        }
        // Mel escorrendo.
        for (var i = 0; i < 7; i++) {
          final x = 6 + i * 15.0, len = h * (.08 + _r(i, 3) * .22) + _sn(1, i * 1.4) * 5;
          p..l(x, -4, x, len, 7, 0xE8940C)..d(x, len, 5, 0xE8940C)..l(x - 1.4, 0, x - 1.4, len - 2, 1.2, 0xFFE29A);
        }
        p.hill(h, (x) => h * .88 + _sn(1, x * .09) * 1.6, 0xD97F00, .85);
        p.hill(h, (x) => h * .92 + _sn(1, x * .07 + 2) * 1.6, 0xF2A21A);
        for (var i = 0; i < 6; i++) {
          final a = (t + i / 6) * math.pi * 2, x = 50 + math.cos(a) * (28 + i * 3), y = h * (.5 + math.sin(a * 2 + i) * .14);
          p.at(x, y, () {
            p..o(-1.6, -3.4, 3.4, 5.4, 0xFFFFFF, .8)..o(1.6, -3.4, 3.4, 5.4, 0xFFFFFF, .8)..o(0, 0, 8, 5.4, 0xFFC928)..l(-1, -2.2, -1, 2.2, 1.2, 0x402A08)..l(1.6, -2.2, 1.6, 2.2, 1.2, 0x402A08)..d(-3.2, -.4, .6, 0x402A08);
          }, sx: math.sin(a) > 0 ? 1 : -1, turn: _sn(4, i * 1.0) * .12);
        }
      });

  void _tulipsScene(Canvas c, Size s) => _art(c, s, [0xBFE3F5, 0xE9F2F7, 0xFBE3EA], (p, h) {
        for (var i = 0; i < 3; i++) {
          final x = _go(i) * 140 - 20;
          p..o(x, h * (.08 + i * .07), 26, 7, 0xFFFFFF, .8)..o(x + 4, h * (.07 + i * .07), 14, 9, 0xFFFFFF, .8);
        }
        final y = h * .4;
        for (var i = 0; i < 12; i++) {
          p.o(i * 9.0, y, 11, 6, 0x7FA88C);
        }
        // Casinhas altas e ponte levadiça ao longe.
        for (var i = 0; i < 5; i++) {
          final x = 52 + i * 9.0;
          p..r(x, y - 14, 8, 15, 0, [0xC96B5A, 0xF2D9A6, 0x7E93B8, 0xE6A079, 0x9BB5A0][i])..p([x, y - 14, x + 4, y - 20, x + 8, y - 14], 0x5B4550)..r(x + 1.6, y - 10, 1.8, 3, 0, 0xFFFFFF)..r(x + 4.8, y - 10, 1.8, 3, 0, 0xFFFFFF);
        }
        // Fileiras até o horizonte.
        const colors = [0xE2466B, 0xF7B63A, 0xF08BB4, 0x9B5FC0, 0xFFFFFF, 0xE8603C];
        for (var i = 0; i < 12; i++) {
          final a = (i - 6) * 22.0, b = a + 22;
          p.p([50 + (i - 6) * 3.4, y + 2, 50 + (i - 5) * 3.4, y + 2, 50 + b, h, 50 + a, h], colors[i % 6], .75);
          p.p([50 + (i - 5.3) * 3.4, y + 2, 50 + (i - 5) * 3.4, y + 2, 50 + b, h, 50 + b - 5, h], 0x6BA05A);
        }
        for (var row = 0; row < 3; row++) {
          for (var i = 0; i < 7 - row; i++) {
            final k = .7 + row * .32, x = (i + (row.isEven ? .3 : .75)) * 100 / (6.4 - row), z = h * (.74 + row * .13);
            p.at(x, z, () {
              final hex = colors[(i * 2 + row) % 6];
              p..l(0, 0, 0, 30, 1.6, 0x4E8A42)..b([0, 24, -7, 14, -8, 4, -3, 12], 0x5D9C4B)..b([0, 26, 7, 17, 8, 8, 3, 15], 0x5D9C4B);
              p..b([-7, -9, -4, -6, 0, -12, 4, -6, 7, -9, 7, 1, 0, 6, -7, 1], hex)..b([-3, -8, 0, -11, 3, -8, 3, 3, 0, 5, -3, 3], 0x000000, .1);
            }, s: k, turn: _sn(1, i * .8 + row) * .07);
          }
        }
      });

  // ----------------------------------------------------------------- Mar

  void _submarineScene(Canvas c, Size s) => _art(c, s, [0x17495C, 0x123B4C, 0x0A2834], (p, h) {
        void porthole(double x, double y, double r, int seed) {
          p..d(x, y, r + 5, 0x8A6A2E)..d(x, y, r + 4, 0xD9A94A)..d(x, y, r, 0x0B5F7E);
          p.c.save();
          p.c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)));
          p.glow(x, y - r, r * 1.6, 0x7FE0E8, .5);
          for (var i = 0; i < 3; i++) {
            final k = (_go(i + seed) * 2.6 - 1.3) * r * (i.isEven ? 1 : -1), z = y + (i - 1) * r * .5 + _sn(2, i * 1.0) * 1.4;
            p.at(x + k, z, () {
              p..o(0, 0, 8, 4.6, [0xFF9A5A, 0xFFD85C, 0xF27FA5][i])..p([-3, 0, -7, -3, -7, 3], [0xFF9A5A, 0xFFD85C, 0xF27FA5][i])..d(2.2, -.5, .6, 0x0A2834);
            }, sx: i.isEven ? 1 : -1);
          }
          for (var i = 0; i < 6; i++) {
            final k = _go(i + seed + 9);
            p.ring(x + (_r(i, seed) - .5) * r * 1.6, y + r - k * r * 2, .8 + _r(i, 2), .5, 0xCFF7FF, .8);
          }
          p.k([x - r, y + r * .9, x - r * .4, y + r * .5, x + r * .2, y + r * .85, x + r, y + r * .6], 5, 0x0A3D4F);
          p.c.restore();
          p.arc(x, y, r - 2, .58, .14, 1.4, 0xFFFFFF, .5);
          for (var i = 0; i < 10; i++) {
            p.d(x + math.cos(i * .628) * (r + 2.6), y + math.sin(i * .628) * (r + 2.6), .8, 0x6B4E1C);
          }
        }

        for (var j = 0; j < h / 30; j++) {
          p.r(0, j * 30.0, 100, .8, 0, 0x0A2834);
          for (var i = 0; i < 13; i++) {
            p.d(4 + i * 7.8, j * 30.0 + 3, .6, 0x3F7A8C);
          }
        }
        // Canos e manômetros.
        p..k([-4, h * .05, 30, h * .05, 34, h * .12, 70, h * .12, 74, h * .04, 104, h * .04], 4, 0xB07A2E)..k([-4, h * .046, 30, h * .046, 34, h * .115, 70, h * .115], 1, 0xF2CF85);
        porthole(50, h * .36, 25, 1);
        porthole(18, h * .64, 11, 5);
        porthole(82, h * .64, 11, 8);
        for (final (i, x) in [36.0, 50.0, 64.0].indexed) {
          final v = -.6 + _sn(1, i * 2.0) * .9;
          p..d(x, h * .66, 5.6, 0xD9A94A)..d(x, h * .66, 4.6, 0xF7F1DE)..l(x, h * .66, x + math.sin(v) * 3.6, h * .66 - math.cos(v) * 3.6, .8, 0xC4402F)..d(x, h * .66, .8, 0x2A1A08);
        }
        p..r(0, h * .8, 100, h, 0, 0x0A2834)..r(0, h * .8, 100, 2, 0, 0xD9A94A);
        for (var i = 0; i < 14; i++) {
          p.d(8 + (i % 7) * 14.0, h * .85 + (i ~/ 7) * 8, 2, [0xFF6B57, 0x7DE08C, 0xFFC65C][i % 3], .35 + .65 * (_sn(2, i * 1.9) > 0 ? 1 : 0));
        }
      });

  void _pirateScene(Canvas c, Size s) => _art(c, s, [0x14263C, 0x2F4E70, 0xC9825A], (p, h) {
        p..glow(24, h * .2, 26, 0xF0E0B0, .5)..d(24, h * .2, 8, 0xF7EBC8);
        for (var i = 0; i < 20; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .34, .5, 0xFFF4DE, .6);
        }
        final sea = h * .7;
        p.at(54, sea + _sn(1) * 1.8, () {
          for (final (x, top, w) in [(-16.0, -58.0, 13.0), (8.0, -72.0, 17.0), (28.0, -50.0, 10.0)]) {
            p.l(x, 0, x, top, 1.8, 0x3B2416);
            for (var i = 0; i < 2; i++) {
              final y = top + 6 + i * 22, b = 4 + _sn(1, x) * 1.4, k = w * (i == 0 ? .8 : 1);
              p..b([x - k, y, x, y + 1, x + k, y, x + k + b, y + 9, x + k, y + 18, x, y + 16, x - k, y + 18, x - k + b, y + 9], 0xF2E4C4)..l(x - k, y, x + k, y, 1.4, 0x3B2416);
              p.r(x + b * .5 - 2, y + 8, 5, 4, .4, i == 0 ? 0xD9534A : 0xC9B48A);
            }
          }
          final w = _sn(3);
          p..b([8, -72, 14, -75 + w, 20, -72 - w, 26, -73 + w, 26, -64 + w, 20, -63 - w, 14, -65 + w, 8, -63], 0x1C1720)..d(15, -70, 2.2, 0xFFFFFF)..l(12, -66, 18, -66, .9, 0xFFFFFF);
          p..b([-34, -12, -30, -4, 30, -4, 42, -16, 36, 8, 24, 16, -22, 16, -32, 6], 0x6B3D22)..k([-33, -5, 0, 0, 38, -8], 1.8, 0xF0C063);
          for (var i = 0; i < 5; i++) {
            p..d(-20 + i * 11.0, 6, 2.6, 0x3B2416)..d(-20 + i * 11.0, 6, 1.4, 0xFFC24A, .6 + .4 * _sn(2, i * 1.0));
          }
          p.l(38, -12, 54, -24, 1.6, 0x3B2416);
        }, turn: _sn(1, 1) * .035);
        for (var i = 0; i < 4; i++) {
          p.hill(h, (x) => sea + 9 + i * h * .06 + math.sin(x * (.16 - i * .02) + t * SkinScenePainter._tau * (i.isEven ? 1 : -1) + i) * (2 + i), [0x2C5E80, 0x234E70, 0x1B3F5E, 0x142F49][i], .95);
        }
      });

  void _atlantisScene(Canvas c, Size s) => _art(c, s, [0x2A8C94, 0x14606E, 0x08303C], (p, h) {
        for (var i = 0; i < 6; i++) {
          final x = 8 + i * 18.0 + _sn(1, i * 1.0) * 4;
          p.p([x, -2, x + 7, -2, x + 22, h, x - 4, h], 0xCFFFF0, .08);
        }
        // Templo.
        final y = h * .7;
        void column(double x, double top, double w, {bool broken = false}) {
          p..r(x - w / 2, top, w, y - top, 0, 0xB9D8CC)..r(x + w * .15, top, w * .35, y - top, 0, 0x7FAAA4);
          p..l(x - w * .2, top + 1, x - w * .2, y, .6, 0x7FAAA4)..r(x - w * .7, y - 3, w * 1.4, 3, .5, 0xD6EDE0);
          broken ? p.p([x - w / 2, top, x - 1, top - 4, x + 1, top - 1, x + w / 2, top - 5, x + w / 2, top + 1], 0xB9D8CC) : p.r(x - w * .8, top - 3, w * 1.6, 3.4, .6, 0xD6EDE0);
        }

        p..r(14, y, 72, 5, .6, 0xA8CCC2)..r(8, y + 5, 84, 6, .6, 0x8DB5AE);
        for (var i = 0; i < 5; i++) {
          column(22 + i * 14.0, h * .4, 6);
        }
        p..r(15, h * .4 - 7, 70, 5, .5, 0xD6EDE0)..p([13, h * .4 - 7, 50, h * .4 - 24, 87, h * .4 - 7], 0xC4E0D4)..ring(50, h * .4 - 12, 3.4, 1, 0xF2D479);
        column(4, h * .56, 8, broken: true);
        column(97, h * .5, 8, broken: true);
        p.glow(50, h * .56, 20, 0x8FF0D0, .3 + .1 * _sn(1));
        // Cardume dourado.
        for (var i = 0; i < 9; i++) {
          final k = (t + i * .02) % 1, x = k * 130 - 15, z = h * .24 + math.sin(k * 9 + i) * 5 + (i % 3) * 4;
          p..o(x, z, 4.4, 2.2, 0xF2D479)..p([x - 1.6, z, x - 3.8, z - 1.6, x - 3.8, z + 1.6], 0xF2D479);
        }
        for (var i = 0; i < 12; i++) {
          final x = i * 9.0 + 1, k = h * (.08 + _r(i, 4) * .14);
          p.k([x, h, x + _sn(1, i * 1.0) * 4, h - k * .5, x - _sn(1, i * 1.0) * 5, h - k], 2.6, i.isEven ? 0x2F8F6E : 0x1E6B5C);
        }
        for (var i = 0; i < 14; i++) {
          final k = _go(i);
          p.ring(_r(i, 7) * 100 + _sn(2, i * 1.0), h * (1 - k), .7 + _r(i, 3) * 1.4, .4, 0xDFFFF6, .6);
        }
      });

  void _icebergScene(Canvas c, Size s) => _art(c, s, [0xCFE8F5, 0xEAF6FC, 0xF7E9E4], (p, h) {
        final y = h * .34 + _sn(1) * .8;
        p..glow(78, h * .1, 24, 0xFFFFFF, .9)..d(78, h * .1, 6, 0xFFF6DC);
        // Ponta de cima.
        p..p([26, y, 34, y - 20, 44, y - 26, 52, y - 40, 60, y - 24, 70, y - 17, 78, y], 0xFFFFFF)..p([52, y - 40, 60, y - 24, 56, y - 12, 62, y, 78, y, 70, y - 17, 60, y - 24], 0xBFDFF0)..p([34, y - 20, 44, y - 26, 40, y, 26, y], 0xDFF1FA);
        for (var i = 0; i < 3; i++) {
          final x = 100 - _go(i) * 110;
          p.k([x - 3, h * .12 + i * 7, x - 1.4, h * .12 + i * 7 - 1.6 - _sn(4, i * 1.0), x, h * .12 + i * 7, x + 1.4, h * .12 + i * 7 - 1.6 - _sn(4, i * 1.0), x + 3, h * .12 + i * 7], .7, 0x5C7C94);
        }
        final sea = h * .34;
        p.c.drawRect(Rect.fromLTRB(-1, sea, 101, h + 1), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ArtPen.color(0x7CC4E8), ArtPen.color(0x2C7FAF), ArtPen.color(0x0E3E66)]).createShader(Rect.fromLTRB(0, sea, 100, h)));
        // O gigante escondido.
        p..p([14, sea, 90, sea, 96, sea + h * .14, 82, sea + h * .3, 64, sea + h * .44, 50, sea + h * .55, 38, sea + h * .42, 20, sea + h * .3, 8, sea + h * .13], 0xBFE6F5, .8);
        p..p([50, sea, 90, sea, 96, sea + h * .14, 82, sea + h * .3, 60, sea + h * .2], 0x8FCBE4, .8)..p([60, sea + h * .2, 82, sea + h * .3, 64, sea + h * .44, 50, sea + h * .55, 48, sea + h * .3], 0x69B2D4, .8)..p([14, sea, 50, sea, 36, sea + h * .16, 20, sea + h * .3, 8, sea + h * .13], 0xE6F7FC, .7);
        p.k([for (var x = 0.0; x <= 100; x += 10) ...[x, sea + _sn(1, x * .2) * .8]], 1.2, 0xFFFFFF);
        for (var i = 0; i < 12; i++) {
          final k = _go(i);
          p.ring(_r(i, 2) * 100, h - k * (h - sea), .6 + _r(i, 3) * 1.3, .4, 0xFFFFFF, .6 * (1 - k * .5));
        }
        for (var i = 0; i < 5; i++) {
          final x = _go(i + 20) * 130 - 15;
          p.at(x, h * (.78 + i * .04), () => p..o(0, 0, 6, 2, 0x0A2F50, .6)..p([-2.4, 0, -5, -1.6, -5, 1.6], 0x0A2F50, .6));
        }
      });

  void _surfScene(Canvas c, Size s) => _art(c, s, [0xFFD9A8, 0xFFEBC9, 0xBFEDE8], (p, h) {
        p..glow(26, h * .16, 30, 0xFFF3C4, .9)..d(26, h * .16, 10, 0xFF9E5E);
        for (var i = 0; i < 3; i++) {
          p.r(14, h * .16 + 2 + i * 3.4, 24, 1.1, 0, 0xFFE3B8);
        }
        p.b([64, h * .3, 76, h * .24, 90, h * .27, 104, h * .23, 106, h * .34, 62, h * .34], 0x5E9C8E);
        p.hill(h, (x) => h * .32 + _sn(1, x * .12) * .8, 0x35A7A8);
        // Onda em tubo.
        final y = h * .34, r = _sn(1) * 1.5;
        p.b([-10, h * .8, -8, y + 30, 6, y + 4, 30, y - 6 + r, 58, y - 2 + r, 80, y + 14, 84, y + 34, 74, y + 44, 74, y + 32, 62, y + 22, 46, y + 26, 38, y + 44, 48, y + 60, 74, y + 66, 110, y + 60, 110, h * .86], 0x00808A);
        p.b([4, y + 40, 12, y + 14, 34, y + 3 + r, 58, y + 7 + r, 74, y + 20, 62, y + 14, 44, y + 16, 30, y + 34, 34, y + 58, 16, y + 60], 0x24B3B0);
        for (var i = 0; i < 6; i++) {
          p.k([28 - i * 5.0, y + 60, 20 - i * 3.0 + i * 1.6, y + 34, 34 - i * 1.0, y + 14 - i * 1.6, 56, y + 6 - i], .9, 0xBFF5EC, .7);
        }
        for (var i = 0; i < 16; i++) {
          final a = i / 15;
          p.d(30 + a * 54, y - 6 + r + a * a * 48 - math.sin(a * 3.1) * 4 + _sn(3, i * 1.0), 3 + _sn(2, i * 2.0), 0xFFFFFF);
        }
        for (var i = 0; i < 12; i++) {
          final k = _go(i, 2);
          p.d(80 + (_r(i, 2) - .4) * 22, y + 44 + k * 14 - math.sin(k * 3.1) * 16, 1.2, 0xFFFFFF, 1 - k);
        }
        p.hill(h, (x) => h * .82 + math.sin(x * .08) * 2, 0xF7DFA8);
        p.k([for (var x = 0.0; x <= 100; x += 10) ...[x, h * .82 + math.sin(x * .08) * 2 + _sn(1, x * .1) * 1.4]], 2.4, 0xFFFFFF);
        for (final (x, a, b) in [(80.0, 0xFF8A5B, 0xFFF3D6), (91.0, 0x7A5CC8, 0xFFD25C), (11.0, 0xFFD25C, 0xE0486A)]) {
          p.at(x, h * .86, () => p..o(0, 0, 9, 40, a)..l(0, -18, 0, 18, 1, b)..o(0, -8, 8.4, 5, b), turn: x < 50 ? -.1 : .1);
        }
      });

  // --------------------------------------------------------- Céu e clima

  void _hurricaneScene(Canvas c, Size s) => _art(c, s, [0x232E30, 0x47605A, 0x8FA06A], (p, h) {
        for (var i = 0; i < 9; i++) {
          p.o((_r(i, 1) * 120 + _sn(1, i * 1.0) * 5) - 10, _r(i, 2) * h * .16, 50, 16, i.isEven ? 0x2A3638 : 0x1C2527, .9);
        }
        // Funil.
        for (var i = 0; i < 26; i++) {
          final k = i / 25, w = 5 + math.pow(1 - k, 1.6) * 62, x = 52 + _sn(1, k * 5) * 7 * (.4 + k);
          p.o(x, h * (.12 + k * .68), w.toDouble(), 8 - k * 4, i.isEven ? 0x5C6F6C : 0x788C86, .85);
          p.arc(x, h * (.12 + k * .68), w * .3, (t * 4 + k * 3) % 1, .22, 1, 0xDDEBE0, .4);
        }
        // Coisas voando em volta.
        for (var i = 0; i < 9; i++) {
          final a = (t * 2 + i / 9) * math.pi * 2, k = .25 + _r(i, 6) * .5, x = 52 + math.cos(a) * (18 + (1 - k) * 34), y = h * (.14 + k * .66) + math.sin(a) * 5;
          p.at(x, y, () {
            switch (i % 4) {
              case 0:
                p..r(-5, -3, 10, 7, .5, 0xB4473A)..p([-6, -3, 0, -8, 6, -3], 0x5E2A26)..r(-1.6, 0, 3.2, 4, 0, 0xF3E6D0);
              case 1:
                p..r(-6, -.7, 12, 1.4, .4, 0xA87B4C);
              case 2:
                p..d(0, 0, 3.4, 0x5F7F43)..l(0, 0, 0, 7, 1.4, 0x6B4A2E);
              default:
                p..o(0, 0, 5, 2.4, 0xD9C08A);
            }
          }, turn: a * 2, s: math.sin(a) > 0 ? 1 : .75);
        }
        p.o(50, h * .82, 44 + _sn(4) * 3, 9, 0x9A9270, .7);
        p.hill(h, (x) => h * .82 + math.sin(x * .07) * 1.6, 0x5A6B35);
        for (var i = 0; i < 34; i++) {
          p.k([i * 3.0, h, i * 3.0 + 2, h * .93, i * 3.0 + 6 + _sn(3, i * .4) * 2, h * .88 - _r(i, 2) * 3], 1.2, i.isEven ? 0x7E8F45 : 0x46552A);
        }
        for (var i = 0; i < 4; i++) {
          p..l(4 + i * 9.0, h * .86, 4 + i * 9.0, h * .78, 1.4, 0x3B3024)..l(1, h * .81, 34, h * .81, .8, 0x3B3024);
        }
        if (t > .46 && t < .5) p.p([86, 0, 78, h * .16, 83, h * .16, 74, h * .34, 92, h * .13, 86, h * .13, 94, 0], 0xFFFFD0, .9);
      });

  void _dawnScene(Canvas c, Size s) => _art(c, s, [0x8C7BB8, 0xF2A7A0, 0xFFD9A8], (p, h) {
        for (var i = 0; i < 12; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .22, .5, 0xFFFFFF, .3 + .4 * _sn(1, i * 2.0).abs());
        }
        final y = h * .44 - _sn(1) * 2;
        for (var i = 0; i < 14; i++) {
          final a = -math.pi * i / 13 + _sn(1) * .02;
          p.p([50, y, 50 + math.cos(a - .05) * 90, y + math.sin(a - .05) * 90, 50 + math.cos(a + .05) * 90, y + math.sin(a + .05) * 90], 0xFFF3C4, .2);
        }
        p..glow(50, y, 44, 0xFFE9A8, .95)..d(50, y, 12, 0xFFF6DC);
        const hills = [0xE8A0A8, 0xC98CA8, 0x9C74A0, 0x6E5A8A, 0x46406B];
        for (final (i, hex) in hills.indexed) {
          p.hill(h, (x) => h * (.44 + i * .105) - math.sin(x * (.05 + i * .013) + i * 1.9).abs() * (13 - i) - math.sin(x * .17 + i) * 1.5, hex);
          final m = (_go(i) * 160) - 30;
          p..o(m, h * (.5 + i * .105), 60, 4, 0xFFF1E4, .28)..o(m - 80, h * (.5 + i * .105), 60, 4, 0xFFF1E4, .28);
        }
        p.k([64, h, 56, h * .93, 68, h * .9, 60, h * .86], 3, 0xF7C9A8, .7);
        for (var i = 0; i < 6; i++) {
          final x = 24 + i * 6.0 + _sn(1) * 6, z = h * .2 + (i - 2.5).abs() * 3, f = _sn(6, i * .6) * 1.4;
          p.k([x - 3, z - f, x, z, x + 3, z - f], .8, 0x46406B);
        }
      });

  void _kitesScene(Canvas c, Size s) => _art(c, s, [0x6FB9EE, 0xA9DBFA, 0xE8F6FF], (p, h) {
        for (var i = 0; i < 4; i++) {
          final x = _go(i) * 150 - 25, y = h * (.08 + i * .13);
          p..o(x, y, 30, 8, 0xFFFFFF, .9)..o(x - 5, y - 3, 14, 10, 0xFFFFFF, .9)..o(x + 6, y - 2, 12, 8, 0xFFFFFF, .9);
        }
        const kites = [(24.0, .2, 0xF25F4C, 0xFFD23F, 1.2), (70.0, .13, 0x3E9B6B, 0xFFFFFF, .95), (84.0, .38, 0x7A4FC0, 0xFF9FC4, 1.1), (48.0, .42, 0xFFB12E, 0x2C6FBF, .8), (12.0, .5, 0x1F8FA8, 0xF7F3E3, .75)];
        for (final (i, (x, y, a, b, k)) in kites.indexed) {
          final dx = _sn(1, i * 1.4) * 4, dy = _sn(2, i * 1.0) * 2.4;
          p.k([x + dx, h * y + dy, x + dx * .4 + 5, h * (y + .84) / 2, 30 + i * 10.0, h * .84], .35, 0x16324F, .6);
          p.at(x + dx, h * y + dy, () {
            for (final side in [-1.0, 1.0]) {
              for (var j = 0; j < 5; j++) {
                final z = 11 + j * 4.4, w = math.sin(t * SkinScenePainter._tau * 3 - j * .8 + i) * (1 + j * .5);
                p.r(side * 2 + w - 1.2, z, 2.4, 3.6, .3, j.isEven ? a : b);
              }
            }
            p..p([0, -12, 11, 0, 0, 12, -11, 0], a)..p([0, -12, 11, 0, 0, 0], b)..p([0, 12, -11, 0, 0, 0], b)..l(0, -12, 0, 12, .5, 0x5B4326)..l(-11, 0, 11, 0, .5, 0x5B4326);
          }, s: k, turn: _sn(1, i * 2.0) * .2 + .15);
        }
        // Telhados e antenas.
        p.hill(h, (x) => h * .84 - math.sin(x * .05) * 5, 0x7DBB6E);
        for (var i = 0; i < 6; i++) {
          final x = i * 17.0 - 2, y = h * (.86 + (i % 3) * .025);
          p..r(x, y, 17, h, 0, [0xF7E3C0, 0xF2B8A0, 0xBFE0D6, 0xF7D98C, 0xD8C8EC, 0xF7E3C0][i])..p([x - 1.4, y, x + 8.5, y - 8, x + 18.4, y], 0xC4583E)..r(x + 3, y + 4, 4, 5, .4, 0x4F86B0)..r(x + 10, y + 4, 4, 5, .4, 0x4F86B0);
          if (i.isOdd) p..l(x + 12, y - 5, x + 12, y - 13, .7, 0x5B5560)..l(x + 9, y - 12, x + 15, y - 12, .7, 0x5B5560)..l(x + 10, y - 10, x + 14, y - 10, .7, 0x5B5560);
        }
      });

  // ---------------------------------------------------- Espaço e ciência

  void _marsScene(Canvas c, Size s) => _art(c, s, [0x2A0F10, 0x7A3320, 0xE0845A], (p, h) {
        for (var i = 0; i < 26; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .4, .5, 0xFFEFE4, .3 + .4 * _sn(2, i * 1.0).abs());
        }
        p..d(26, h * .13, 6, 0xE9C9B4)..d(24, h * .13 - 1, 1.6, 0xC9A08C)..d(28, h * .13 + 2, 1, 0xC9A08C)..d(70 + _sn(1) * 5, h * .2, 3, 0xD9B39C)..d(82, h * .08, 1.4, 0x8FC7F0);
        p..p([58, h * .5, 70, h * .4, 84, h * .4, 98, h * .5], 0xB4553A)..p([70, h * .4, 84, h * .4, 80, h * .42, 74, h * .42], 0x7A2F20);
        p.hill(h, (x) => h * .48 + math.sin(x * .07) * 3, 0xC9643F);
        // Domo da base com plantinhas.
        final y = h * .64;
        p..o(28, y, 48, 6, 0x8C3A24)..d(28, y - 1, 20, 0x9FE3EA, .28)..arc(28, y - 1, 20, .5, .5, 1.2, 0xF7F2EC);
        for (var i = 1; i < 4; i++) {
          p.arc(28, y - 1, 20, .5 + i * .125, .001, 1.6, 0xF7F2EC);
        }
        for (var i = 0; i < 4; i++) {
          p..l(17 + i * 7.0, y, 17 + i * 7.0, y - 6, 1, 0x3F7D3A)..o(17 + i * 7.0 + _sn(1, i * 1.0) * .4, y - 8, 5, 7, 0x6CBF5A);
        }
        p..r(46, y - 7, 9, 8, 3, 0xF7F2EC)..r(49, y - 5, 3, 6, 1, 0x4A6A80);
        p.hill(h, (x) => h * .68 + math.sin(x * .05 + 2) * 4, 0xA8472A);
        for (final (x, k, z) in [(20.0, .82, 1.0), (72.0, .78, 1.5), (54.0, .92, 1.2)]) {
          p..o(x, h * k, 20 * z, 6 * z, 0x7A2F1C)..o(x, h * k + 1, 16 * z, 4 * z, 0x5C2014)..arc(x, h * k - .4, 9 * z, .02, .001, 1, 0xE0845A);
        }
        for (final (x, k) in [(88.0, .9), (6.0, .92), (38.0, .87)]) {
          p.p([x - 5, h * k, x - 3, h * k - 5, x + 2, h * k - 6, x + 6, h * k], 0x5C2014);
        }
        // Foguete pousando e poeira.
        final k = (math.cos(t * SkinScenePainter._tau) + 1) / 2;
        p.at(76, h * .7 - k * h * .3, () {
          p..b([-3, 0, 0, 10 + _sn(8) * 2, 3, 0], 0xFFC24A, k > .02 ? .9 : 0)..p([-6, 1, -3, -7, 3, -7, 6, 1], 0xD9402F)..b([-4, 0, -5, -12, 0, -22, 5, -12, 4, 0], 0xF7F2EC)..d(0, -10, 2, 0x4A9CC0);
        });
        for (var i = 0; i < 12; i++) {
          final q = _go(i);
          p.o(q * 120 - 10, h * (.6 + _r(i, 3) * .36), 14, 1.2, 0xFFC9A0, .3);
        }
      });

  void _saturnScene(Canvas c, Size s) => _art(c, s, [0x120E2A, 0x2A2255, 0x4A3A78], (p, h) {
        for (var i = 0; i < 50; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h, .3 + _r(i, 3) * .6, 0xFBF3FF, .3 + .5 * _sn(2, i * 1.0).abs());
        }
        final y = h * .42;
        void rings(bool front) => p.at(52, y, () {
              p.c.save();
              p.c.clipRect(front ? const Rect.fromLTRB(-90, 0, 90, 90) : const Rect.fromLTRB(-90, -90, 90, 0));
              p.c.scale(1, .27);
              for (final (r, w, hex) in [(41.0, 5.0, 0xD9B07A), (48.0, 6.0, 0xF2D9A8), (54.0, 2.0, 0xB98C68), (59.0, 4.0, 0xE8C48C)]) {
                p.ring(0, 0, r, w, hex, front ? 1 : .7);
              }
              p.c.restore();
              for (var i = 0; i < 14; i++) {
                final a = (t + i / 14) * math.pi * 2, z = math.sin(a);
                if ((z > 0) == front) p.d(math.cos(a) * (42 + i % 3 * 8), z * (42 + i % 3 * 8) * .27, .9, 0xFFFFFF, .9);
              }
            }, turn: -.32);
        p.glow(52, y, 60, 0xF2C98A, .28);
        rings(false);
        p.d(52, y, 28, 0xE9B878);
        p.c.save();
        p.c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(52, y), radius: 28)));
        p.at(52, y, () {
          for (final (i, hex) in [0xF7DCA8, 0xD9995E, 0xF2C98A, 0xC98550, 0xF7DCA8, 0xDDA468].indexed) {
            p.b([-34, -24 + i * 9.0, 0, -21 + i * 9.0, 34, -24 + i * 9.0, 34, -19 + i * 9.0, 0, -16 + i * 9.0, -34, -19 + i * 9.0], hex, .8);
          }
        }, turn: -.32);
        p..glow(74, y + 18, 38, 0x120E2A, .7);
        p.c.restore();
        rings(true);
        for (final (i, r) in [8.0, 5.0, 3.4].indexed) {
          final x = [18.0, 84.0, 30.0][i] + _sn(1, i * 2.0) * 3, z = h * [.76, .72, .13][i];
          p..d(x, z, r, [0xB79BFF, 0x7FD0D8, 0xF2A8B8][i])..d(x - r * .3, z - r * .2, r * .25, 0x2A2255, .3)..d(x + r * .35, z + r * .3, r * .18, 0x2A2255, .3);
        }
        p.hill(h, (x) => h * .9 + math.sin(x * .08) * 3, 0x1A1438);
        p..o(26, h * .95, 14, 3, 0x2F2760)..o(70, h * .97, 20, 4, 0x2F2760);
      });

  void _blackHoleScene(Canvas c, Size s) => _art(c, s, [0x07060C, 0x0F0C18, 0x1C1220], (p, h) {
        final y = h * .42;
        for (var i = 0; i < 70; i++) {
          // Estrelas espiralando para dentro.
          final k = 1 - _go(i), a = _r(i, 2) * 6.28 + (1 - k) * 5, r = 18 + k * 100;
          p.d(50 + math.cos(a) * r, y + math.sin(a) * r, .3 + k * .6, 0xFFE9D0, math.sin(k * 3.14) * .9);
        }
        p.glow(50, y, 62, 0xFF8A3C, .32);
        // Luz dobrada por cima e por baixo.
        for (var i = 0; i < 7; i++) {
          p.arc(50, y, 21 + i * 1.7, .49 - i * .004, .52 + i * .008, 1.8, [0xFFF6E0, 0xFFE0A0, 0xFFC466, 0xFF9E40, 0xF27432, 0xB9482A, 0x6B2A24][i], 1 - i * .1);
          p.arc(50, y, 20 + i * 1.1, .04, .42, 1.2, [0xFFF6E0, 0xFFC466, 0xFF9E40, 0xF27432, 0xB9482A, 0x6B2A24, 0x3A1A1C][i], .8 - i * .1);
        }
        p..d(50, y, 19.6, 0x000000)..ring(50, y, 19.8, .7, 0xFFF6E0, .9);
        p.at(50, y + 2, () {
          p.c.scale(1, .13);
          for (var i = 0; i < 12; i++) {
            p.arc(0, 0, 24 + i * 2.6, -.04, .58, 3, [0xFFFDF0, 0xFFE9B8, 0xFFC466, 0xFF9E40, 0xF27432, 0x8A3426][i ~/ 2], 1 - i * .06);
          }
          for (var i = 0; i < 16; i++) {
            final a = ((t * (1 + i % 2) + i / 16) % 1);
            if (a < .5) p.arc(0, 0, 26 + i * 1.7, a, .05, 3, 0xFFFFFF, .7);
          }
        }, turn: -.06);
        for (var i = 0; i < 5; i++) {
          final x = 10 + i * 21.0, z = h * (.82 + _r(i, 4) * .12) + _sn(1, i * 1.0) * 1.4;
          p..p([x - 5, z, x - 2, z - 4, x + 4, z - 3, x + 6, z + 2, x, z + 4], 0x2A2230)..p([x - 2, z - 4, x + 4, z - 3, x + 1, z], 0xB9603A, .7);
        }
      });

  void _constellationsScene(Canvas c, Size s) => _art(c, s, [0x0C1830, 0x152A50, 0x203B66], (p, h) {
        final y = h * .46;
        for (final r in [22.0, 34.0, 46.0, 47.4, 60.0]) {
          p.ring(50, y, r, .35, 0xE8D28A, .45);
        }
        for (var i = 0; i < 24; i++) {
          final a = i * math.pi / 12 + t * SkinScenePainter._tau / 24 * 1;
          p.l(50 + math.cos(a) * 46, y + math.sin(a) * 46, 50 + math.cos(a) * (i.isEven ? 51 : 48.6), y + math.sin(a) * (i.isEven ? 51 : 48.6), .5, 0xE8D28A, .6);
          if (i < 6) p.l(50 + math.cos(i * math.pi / 6) * 22, y + math.sin(i * math.pi / 6) * 22, 50 + math.cos(i * math.pi / 6) * 60, y + math.sin(i * math.pi / 6) * 60, .25, 0xE8D28A, .3);
        }
        for (var i = 0; i < 60; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h, .3 + _r(i, 3) * .5, 0xF4F1E2, .3 + .5 * _sn(2, i * 1.0).abs());
        }
        // Signos inventados: xícara, gato, pena, peixe, casa e chave.
        const signs = [
          (6.0, .08, [0, 0, 16, 0, 14, 12, 3, 12, 0, 0, 16, 0, 21, 3, 15, 8]),
          (62.0, .1, [0, 6, 2, 0, 7, 4, 13, 4, 18, 0, 20, 6, 18, 15, 10, 19, 3, 15, 0, 6]),
          (34.0, .4, [0, 18, 6, 9, 16, 1, 28, 0, 24, 10, 14, 16, 6, 9]),
          (4.0, .58, [0, 0, 8, 7, 20, 2, 27, 8, 20, 14, 8, 8, 0, 15, 0, 0]),
          (64.0, .6, [0, 9, 12, 0, 24, 9, 21, 9, 21, 21, 4, 21, 4, 9, 0, 9]),
          (22.0, .82, [0, 5, 5, 0, 10, 5, 5, 10, 0, 5, 10, 5, 30, 5, 30, 10, 25, 5]),
        ];
        for (final (n, (x, k, xy)) in signs.indexed) {
          final shown = ((_sn(1, n * 1.05) + 1) * .75).clamp(0.25, 1.0);
          for (var i = 0; i + 3 < xy.length; i += 2) {
            p.l(x + xy[i], h * k + xy[i + 1], x + xy[i + 2], h * k + xy[i + 3], .5, 0x8FB3F2, shown);
          }
          for (var i = 0; i < xy.length; i += 2) {
            p.star(x + xy[i], h * k + xy[i + 1], 1.7 + .5 * _sn(2, i + n * 1.0), 0xFFF3C4, 1, 4, .35);
          }
        }
      });

  void _microscopeScene(Canvas c, Size s) => _art(c, s, [0xE6F6E9, 0xD2EEDA, 0xBBE3CC], (p, h) {
        for (var i = 0; i < 40; i++) {
          p.d(_r(i, 1) * 100 + _sn(1, i * 1.0) * 1.5, _r(i, 2) * h, .7 + _r(i, 3), 0x5FAF82, .35);
        }
        void cell(double x, double y, double r, int body, int core, double ph) {
          final pts = [for (var i = 0; i < 10; i++) ...[x + math.cos(i * .628) * r * (1 + _sn(1, ph + i * 1.9) * .07), y + math.sin(i * .628) * r * (1 + _sn(1, ph + i * 2.3) * .07)]];
          p..b(pts, body, .55)..c.drawPath(ArtPen.blobPath(pts), _stroke(ArtPen.color(core, .8), 1));
          p..d(x + _sn(1, ph) * 1.2, y, r * .36, core, .8)..d(x + r * .08, y - r * .08, r * .13, 0xFFFFFF, .7);
          for (var i = 0; i < 6; i++) {
            p.o(x + math.cos(i * 1.1 + ph) * r * .64, y + math.sin(i * 1.1 + ph) * r * .64, r * .2, r * .12, core, .5);
          }
        }

        cell(26, h * .2, 21, 0xF7A8C8, 0xC2487F, 0);
        cell(78, h * .36, 17, 0xA8D8F0, 0x2F7FAF, 2);
        // Célula se dividindo.
        final k = (_sn(1) + 1) * 6;
        cell(48 - k * .7, h * .6, 13, 0xF7D98C, 0xC98A1F, 1);
        cell(48 + 8 + k * .7, h * .6, 13, 0xF7D98C, 0xC98A1F, 4);
        cell(12, h * .78, 12, 0xBFE58C, 0x5F9A2E, 3);
        cell(82, h * .86, 20, 0xD3B8F2, 0x7A4FB8, 5);
        for (var i = 0; i < 6; i++) {
          final x = _r(i, 5) * 90 + 5, y = h * (.1 + i * .15);
          p.at(x, y, () {
            p.r(-5, -1.8, 10, 3.6, 1.8, 0x3F9E6E, .85);
            p.k([5, 0, 8, _sn(3, i * 1.0) * 2, 11, -_sn(3, i * 1.0) * 2, 14, _sn(3, i * 1.0) * 2], .6, 0x3F9E6E);
          }, turn: _r(i, 6) * 6 + _sn(1, i * 1.0) * .3);
        }
        for (var i = 0; i < 3; i++) {
          // Dupla hélice passando no canto.
          for (var j = 0; j < 14; j++) {
            if (i > 0) break;
            final z = h * .93 - j * 3.4, a = t * SkinScenePainter._tau + j * .5;
            p..l(50 + math.cos(a) * 6 - 14, z, 50 - math.cos(a) * 6 - 14, z, .7, 0x1F7A4D, .5)..d(36 + math.cos(a) * 6, z, 1.4, 0xD96BA0)..d(36 - math.cos(a) * 6, z, 1.4, 0x2F7FAF);
          }
        }
        p.ring(50, h * .5, h * .56, 9, 0x17382C, .16);
      });

  // --------------------------------------------------------- Pelo mundo

  void _egyptScene(Canvas c, Size s) => _art(c, s, [0xF7C46C, 0xFBE0A0, 0xFBEFD2], (p, h) {
        p..glow(22, h * .16, 34, 0xFFFFFF, .7)..d(22, h * .16, 10, 0xFFF6D8);
        final y = h * .56;
        for (final (x, w, k) in [(82.0, 26.0, 22.0), (52.0, 42.0, 40.0), (14.0, 24.0, 20.0)]) {
          p..p([x - w, y, x, y - k, x + w, y], 0xE0B060)..p([x, y - k, x + w, y, x + w * .24, y], 0xB9843C);
          for (var j = 1; j < 8; j++) {
            final q = j / 8;
            p..l(x - w * q, y - k * (1 - q), x + w * .24 * q, y - k * (1 - q), .35, 0xA87430, .6)..l(x + w * .24 * q, y - k * (1 - q), x + w * q, y - k * (1 - q), .35, 0x8A5C22, .6);
          }
        }
        p.hill(h, (x) => y - 1 + math.sin(x * .06) * 2, 0xEBC378);
        // Caravana.
        for (var i = 0; i < 4; i++) {
          final x = ((t + i * .07) % 1) * 130 - 12, z = h * .6 + math.sin(x * .06) * 2 + _sn(6, i * 1.0) * .3;
          p..o(x, z - 5, 7, 4, 0x7A4A1E)..d(x, z - 7.4, 1.8, 0x7A4A1E)..k([x + 3, z - 5, x + 5.4, z - 5.4, x + 5.6, z - 9, x + 7.4, z - 9], 1.3, 0x7A4A1E)..l(x - 2.4, z - 4, x - 2.4, z, .8, 0x7A4A1E)..l(x + 2.4, z - 4, x + 2.4, z, .8, 0x7A4A1E);
        }
        // Nilo com junco e um barquinho.
        p.hill(h, (x) => h * .72 + math.sin(x * .05) * 2, 0x3FA0A0);
        for (var i = 0; i < 14; i++) {
          final x = _r(i, 2) * 100 + _sn(1, i * 1.0) * 3, z = h * (.76 + _r(i, 3) * .1);
          p.l(x, z, x + 7, z, .7, 0xD0F2E6, .6);
        }
        p.at(56 + _sn(1) * 10, h * .77, () => p..b([-14, -2, -10, 3, 10, 3, 14, -3, 8, 0, -8, 0], 0x8A5520)..l(0, 0, 0, -20, .9, 0x5B3714)..b([0, -20, 11, -12, 1, -3], 0xFFF9E8));
        p.hill(h, (x) => h * .89 + math.sin(x * .1 + 1) * 1.6, 0xD9A650);
        for (final (x, k) in [(8.0, 1.0), (92.0, 1.2), (80.0, .7)]) {
          p.at(x, h * .92, () {
            p.k([0, 0, 2, -14, 0, -28], 2.6, 0x8A5A2C);
            for (var i = 0; i < 7; i++) {
              final a = -math.pi * (i / 6) + _sn(1, i * 1.0) * .05;
              p.k([0, -28, math.cos(a) * 9, -28 + math.sin(a) * 9 - 3, math.cos(a) * 17, -24 + math.sin(a) * 9], 2.4, i.isEven ? 0x4E8A46 : 0x3B7038);
            }
          }, s: k);
        }
      });

  void _veniceScene(Canvas c, Size s) => _art(c, s, [0xF7B58C, 0xFBD9B8, 0xFCEFE3], (p, h) {
        final sea = h * .62;
        p..glow(50, h * .26, 34, 0xFFF3D0, .9)..d(50, h * .26, 7, 0xFFF6E0);
        p..r(44, sea - 40, 7, 40, 0, 0xC98C74, .8)..p([43, sea - 40, 47.5, sea - 50, 52, sea - 40], 0x9A6A78, .8);
        const walls = [0xE08A6A, 0xF2C48C, 0xC96A5A, 0xF7DDB0, 0xD98C94];
        for (var side = 0; side < 2; side++) {
          for (var i = 0; i < 3; i++) {
            final w = 17.0 - i * 2, x = side == 0 ? i * 14.0 - 2 : 102 - i * 14.0 - w, top = h * (.12 + i * .09);
            p..r(x, top, w, sea - top, 0, walls[(i + side * 2) % 5])..r(x - 1, top - 2, w + 2, 3, .4, 0xA85C48);
            for (var j = 0; j < 5; j++) {
              for (var q = 0; q < 2; q++) {
                final wx = x + 2.4 + q * (w * .46), wy = top + 7 + j * 12;
                if (wy > sea - 9) continue;
                p..r(wx, wy, 4, 6.4, 2, 0x5B3A44)..r(wx - .4, wy + 6.2, 4.8, .9, 0, 0xFFF3E0);
                if (j == 1) p..o(wx + 1, wy + 6, 2.4, 1.8, 0xD94A5E)..o(wx + 3, wy + 6, 2.4, 1.8, 0x5FA05A);
              }
            }
          }
        }
        // Ponte em arco.
        p..arc(50, sea + 4, 25, .5, .5, 6, 0xF2E0CC)..arc(50, sea + 4, 28.4, .52, .46, 1.2, 0xC9A890);
        p.r(0, sea, 100, h, 0, 0x2B7F86);
        for (var i = 0; i < 34; i++) {
          final z = sea + 2 + _r(i, 3) * (h - sea), x = _r(i, 2) * 100 + _sn(1, i * 1.0) * 4;
          p.l(x, z, x + 5 + _r(i, 5) * 9, z, .9, [0xF7B58C, 0x7FC8C4, 0xFBE3C8, 0x1C5F68][i % 4], .55);
        }
        for (final (x, k) in [(14.0, .78), (20.0, .8), (88.0, .84)]) {
          for (var j = 0; j < 6; j++) {
            p.r(x, h * k + j * 5, 2.6, 5, 0, j.isEven ? 0xC23B3B : 0xFFF6EC);
          }
          p.d(x + 1.3, h * k, 1.8, 0xE0B04C);
        }
        p.at(52 + _sn(1) * 7, h * .82 + _sn(2) * .6, () {
          p..b([-34, -13, -32, -2, -18, 5, 16, 5, 30, -2, 33, -15, 27, -2, 12, 0, -14, 0, -28, -4], 0x241A22)..k([33, -15, 35, -17, 33, -19], 1.4, 0xE0B04C)..r(-6, -6, 13, 6, 1.4, 0xB4303C)..k([-34, 6, 0, 8, 32, 5], .8, 0xBFEDE8, .7);
        }, turn: _sn(1, 1) * .03);
      });

  void _greeceScene(Canvas c, Size s) => _art(c, s, [0x7EC3F2, 0xBFE4FA, 0xF3FAFF], (p, h) {
        final sea = h * .4;
        p..d(80, h * .1, 7, 0xFFE9A8)..glow(80, h * .1, 22, 0xFFF6D8, .8);
        p..r(0, sea, 100, h, 0, 0x2B7FC4)..b([-6, sea, 6, sea - 8, 20, sea - 5, 32, sea, 20, sea + 2], 0x8FA8C8);
        for (var i = 0; i < 18; i++) {
          final x = _r(i, 2) * 100 + _sn(1, i * 1.0) * 3;
          p.l(x, sea + 2 + _r(i, 3) * h * .2, x + 6, sea + 2 + _r(i, 3) * h * .2, .6, 0xDFF3FF, .7);
        }
        p.at(_go(1) * 110 - 5, sea + 8, () => p..p([0, 0, 0, -11, 7, 0], 0xFFFFFF)..p([-1, 0, -1, -8, -5, 0], 0xFFFFFF)..b([-7, 0, 9, 0, 6, 3, -5, 3], 0x12305A));
        // Casinhas em degraus.
        final e = [for (var i = 0; i < 15; i++) (_r(i, 8) * 6 + (i % 5) * 21.0 - 6, h * (.52 + (i ~/ 5) * .15) - _r(i, 9) * h * .06, 22 + _r(i, 4) * 7)];
        for (final (i, (x, y, w)) in e.indexed) {
          if (i % 3 == 1) {
            p..d(x + w * .5, y, w * .32, 0x2C6FC0)..arc(x + w * .5, y, w * .24, .55, .1, 1, 0xBFE0FF)..l(x + w * .5, y - w * .32, x + w * .5, y - w * .32 - 4, .8, 0xFFFFFF);
          }
          p..r(x, y, w, h, 1.6, i.isEven ? 0xFFFFFF : 0xF1F6FC)..r(x + w * .74, y + 1, w * .26, h, 1, 0xCFDFF0);
          p..r(x + 4, y + 8, 5, 9, 2.5, 0x1B5FAE)..r(x + 12, y + 7, 3.6, 4, .6, 0x4E8FD0);
          if (i % 4 == 0) {
            for (var j = 0; j < 9; j++) {
              p.d(x + 1 + j * 1.8, y + 3 + math.sin(j * 1.3) * 2.4 + _sn(1, j * 1.0) * .3, 1.9, j.isEven ? 0xE0559A : 0xF08BC0);
            }
          }
        }
        for (var i = 0; i < 6; i++) {
          p.r(40 + i * 3.0, h * .95 - i * 4.0, 16, 4, .3, i.isEven ? 0xFFFFFF : 0xDCE8F5);
        }
      });

  void _rioScene(Canvas c, Size s) => _art(c, s, [0xFF9E6B, 0xFFCF9A, 0xFFEBC8], (p, h) {
        final sea = h * .5;
        p..glow(30, h * .24, 36, 0xFFF3C4, .9)..d(30, h * .24, 9, 0xFFF3D0);
        p..b([-10, sea + 3, -6, sea - 15, 8, sea - 22, 22, sea - 12, 36, sea + 3], 0x6E8F8A)..b([64, sea + 3, 72, sea - 10, 88, sea - 18, 108, sea - 12, 110, sea + 3], 0x6E8F8A);
        p.b([38, sea + 4, 44, sea - 16, 50, sea - 44, 60, sea - 48, 68, sea - 34, 74, sea - 10, 82, sea + 4], 0x2F6B5E);
        p..b([57, sea, 60, sea - 34, 66, sea - 36, 73, sea - 10, 80, sea + 2], 0x1F5248)..b([14, sea + 4, 20, sea - 12, 32, sea - 16, 42, sea - 8, 48, sea + 4], 0x3E8370);
        // Bondinho no cabo.
        p.l(26, sea - 13, 56, sea - 41, .5, 0x17363B);
        final k = (_sn(1) + 1) / 2, bx = 28 + k * 26, by = sea - 15 - k * 26 * .93 + .4;
        p..l(bx, by, bx, by + 2.4, .5, 0x17363B)..r(bx - 3.4, by + 2, 6.8, 4, 1.4, 0xF7F2E6)..r(bx - 2.6, by + 2.8, 5.2, 1.6, .5, 0x2F7F96);
        p.r(0, sea, 100, h * .22, 0, 0x2E9C9C);
        for (var i = 0; i < 16; i++) {
          final x = _r(i, 2) * 100 + _sn(1, i * 1.0) * 3, z = sea + 2 + _r(i, 3) * h * .14;
          p.l(x, z, x + 8, z, .7, 0xFFE9C4, .7);
        }
        p.hill(h, (x) => h * .68 + _sn(1, x * .07) * 1.4, 0xFFFFFF);
        p.hill(h, (x) => h * .69 + _sn(1, x * .07) * 1.2, 0xF7DDA8);
        for (final (x, hex) in [(16.0, 0xE8503C), (44.0, 0xFFC93C), (76.0, 0x2C8FBF)]) {
          p..l(x, h * .79, x, h * .73, .8, 0x8A5A2C)..arc(x, h * .74, 5, .5, .5, 4, hex)..arc(x, h * .74, 5, .6, .08, 4, 0xFFFFFF)..arc(x, h * .74, 5, .82, .08, 4, 0xFFFFFF);
        }
        // Calçadão com faixas curvas próprias.
        p.r(0, h * .84, 100, h, 0, 0xF7F2E6);
        for (var i = 0; i < 5; i++) {
          p.k([for (var x = -10.0; x <= 110; x += 10) ...[x, h * .865 + i * 6.4 + (((x / 10).round() + i).isEven ? 2.2 : -2.2)]], 2.6, 0x2A2A30);
        }
        for (final (x, z) in [(4.0, .9), (96.0, .86)]) {
          p.at(x, h * z, () {
            p.k([0, 0, x < 50 ? 4 : -4, -18, 0, -38], 2.4, 0x7A5230);
            for (var i = 0; i < 8; i++) {
              final a = i * .785 + _sn(1, i * 1.0) * .05;
              p.k([0, -38, math.cos(a) * 9, -41 + math.sin(a) * 6, math.cos(a) * 18, -35 + math.sin(a) * 9], 2.6, i.isEven ? 0x2F7F4E : 0x1F6240);
            }
          });
        }
      });

  void _sertaoScene(Canvas c, Size s) => _art(c, s, [0xF08A3C, 0xF9B765, 0xFDE0A8], (p, h) {
        p.d(60, h * .24, 16, 0xFFF1D0);
        for (var i = 0; i < 24; i++) {
          final a = i * math.pi / 12 + t * SkinScenePainter._tau / 12;
          p.l(60 + math.cos(a) * 18, h * .24 + math.sin(a) * 18, 60 + math.cos(a) * (i.isEven ? 25 : 22), h * .24 + math.sin(a) * (i.isEven ? 25 : 22), 1, 0xFFF1D0);
        }
        p..hill(h, (x) => h * .5 - math.exp(-math.pow((x - 22) / 16, 2)) * 16 + math.sin(x * .1), 0xB4532A)..hill(h, (x) => h * .56 + math.sin(x * .05) * 3, 0xD07A3A);
        // Casinha de taipa com fumaça.
        p..r(62, h * .52, 24, 14, 0, 0xF2DDB8)..p([59, h * .52, 66, h * .52 - 8, 82, h * .52 - 8, 89, h * .52], 0x9C4A28)..r(66, h * .52 + 5, 5, 9, 0, 0x3F6FA0)..r(76, h * .52 + 4, 5, 5, 0, 0x3F6FA0);
        for (var i = 0; i < 4; i++) {
          final k = _go(i);
          p.d(80 + math.sin(k * 5) * 3 + k * 6, h * .52 - 9 - k * 18, 1.4 + k * 3, 0xFFF6E6, .6 * (1 - k));
        }
        // Chão rachado.
        p.hill(h, (x) => h * .68 + math.sin(x * .06 + 1) * 2, 0xC96A34);
        for (var i = 0; i < 26; i++) {
          final x = (i % 6) * 19.0 + ((i ~/ 6).isEven ? 0 : 7), y = h * (.73 + (i ~/ 6) * .065), q = 1 + (i ~/ 6) * .3;
          p..k([x - 9 * q, y, x - 3, y + 2, x + 2, y - 1, x + 9 * q, y + 1], .8, 0x7A3414)..k([x + 2, y - 1, x + 1, y + 5, x + 4, y + 9 * q], .8, 0x7A3414);
        }
        void cactus(double x, double y, double k) => p.at(x, y, () {
              for (final (x1, y1, y2) in [(0.0, 0.0, -44.0), (-11.0, -16.0, -34.0), (11.0, -22.0, -40.0)]) {
                if (x1 != 0) p.k([0, y1, x1, y1, x1, y1 - 5], 6, 0x3F7D4E);
                p..l(x1, y1 - 3, x1, y2, 7, 0x3F7D4E)..l(x1 - 1.6, y1 - 3, x1 - 1.6, y2, .7, 0x86B87A)..l(x1 + 1.6, y1 - 3, x1 + 1.6, y2, .7, 0x2A5C38)..d(x1, y2 - 4, 2, 0xE8486A);
              }
            }, s: k, turn: _sn(1, x) * .012);
        cactus(16, h * .84, 1);
        cactus(90, h * .9, .8);
        // Um carcará planando.
        final a = t * math.pi * 2;
        p.at(40 + math.cos(a) * 18, h * .14 + math.sin(a) * 5, () => p.b([-9, -2 - _sn(2) * 2, -3, 0, 0, 1, 3, 0, 9, -2 - _sn(2) * 2, 3, 2.4, 0, 4, -3, 2.4], 0x45230F), turn: math.sin(a) * .2);
      });

  void _moroccoScene(Canvas c, Size s) => _art(c, s, [0xE87A4E, 0xF2A878, 0xF7D0B0], (p, h) {
        for (var j = 0; j < h * .55 / 12; j++) {
          for (var i = 0; i < 9; i++) {
            p.star(i * 12.5, j * 12.5, 5, 0xFBEBDD, .22, 8, .7);
          }
        }
        // Três arcos com o pátio atrás.
        final y = h * .62;
        p.r(0, h * .2, 100, y - h * .2, 0, 0xC2512E);
        for (final (x, w) in [(18.0, 13.0), (50.0, 16.0), (82.0, 13.0)]) {
          void arch(double k, int hex) {
            final q = w * k, top = h * .24 - (k - 1) * 14, knee = h * .4;
            p.c.drawPath(
                Path()
                  ..moveTo(x - q * .72, y + 1)
                  ..lineTo(x - q * .72, knee + 6)
                  ..cubicTo(x - q * 1.25, knee - 4, x - q * 1.05, top + 14, x - q * .5, top + 7)
                  ..quadraticBezierTo(x - q * .12, top + 3, x, top - 3)
                  ..quadraticBezierTo(x + q * .12, top + 3, x + q * .5, top + 7)
                  ..cubicTo(x + q * 1.05, top + 14, x + q * 1.25, knee - 4, x + q * .72, knee + 6)
                  ..lineTo(x + q * .72, y + 1)
                  ..close(),
                _fill(ArtPen.color(hex)));
          }
          arch(1.18, 0xF2C48C);
          arch(1, 0x1C7C7D);
          arch(.86, 0x7FC8C0);
          p..l(x, y, x, h * .42, 1.4, 0x7A5230);
          for (var i = 0; i < 6; i++) {
            final a = -math.pi * i / 5;
            p.k([x, h * .42, x + math.cos(a) * 5, h * .42 + math.sin(a) * 5, x + math.cos(a) * 9, h * .45 + math.sin(a) * 5], 1.4, 0x2F7F4E);
          }
        }
        // Lampiões vazados.
        for (final (i, x) in [10.0, 34.0, 66.0, 90.0].indexed) {
          final len = h * (.08 + (i % 3 == 0 ? .07 : 0));
          p.at(x, 0, () {
            p..glow(0, len + 7, 18, 0xFFD27A, .55 + .15 * _sn(2, i * 1.0))..l(0, 0, 0, len, .6, 0x4A2A1C);
            p..b([-6, len + 7, -3, len + 1, 0, len - 2, 3, len + 1, 6, len + 7, 3, len + 13, 0, len + 16, -3, len + 13], [0xD9A03C, 0x1C7C7D, 0xB4303C, 0xD9A03C][i])..star(0, len + 7, 3.4, 0xFFF1C4, 1, 8, .6)..d(-3, len + 3.4, .7, 0xFFF1C4)..d(3, len + 3.4, .7, 0xFFF1C4)..d(-3, len + 11, .7, 0xFFF1C4)..d(3, len + 11, .7, 0xFFF1C4);
          }, turn: _sn(1, i * 1.5) * .06);
        }
        // Tapetes e cestos de tempero.
        p.r(0, y, 100, h, 0, 0xE0B07A);
        for (final (i, x) in [2.0, 52.0].indexed) {
          final z = h * .84, a = i == 0 ? 0xA8322C : 0x1F6F78;
          p..r(x, z, 46, h * .13, 1, a)..r(x + 2, z + 2, 42, h * .13 - 4, .5, 0xF2C46C)..r(x + 3, z + 3, 40, h * .13 - 6, .5, a);
          for (var j = 0; j < 4; j++) {
            p..star(x + 8 + j * 10.0, z + h * .065, 5, 0xF7E6C8, 1, 4, .55)..star(x + 8 + j * 10.0, z + h * .065, 2.4, a, 1, 4, .55);
          }
          for (var j = 0; j < 16; j++) {
            p.l(x + 1.4 + j * 2.9, z + h * .13, x + 1.4 + j * 2.9, z + h * .13 + 3, .6, 0xF7E6C8);
          }
        }
        for (var i = 0; i < 5; i++) {
          final x = 11 + i * 19.5, z = h * .76;
          p..p([x - 7, z, x, z - 10, x + 7, z], [0xE8A02C, 0xC23B2C, 0x8A9A3C, 0xE0672C, 0x7A3A5C][i])..b([-8 + x, z - .6, 8 + x, z - .6, x + 6, z + 8, x - 6, z + 8], 0x9C6638)..l(x - 6, z + 3, x + 6, z + 3, .6, 0x6B4220);
        }
      });

  void _tokyoScene(Canvas c, Size s) => _art(c, s, [0x140F2A, 0x33205C, 0x6A2F6E], (p, h) {
        for (var i = 0; i < 9; i++) {
          p.r(i * 12.0 - 2, h * (.12 + _r(i, 1) * .2), 11, h, 0, i.isEven ? 0x1C1538 : 0x241A46);
          for (var j = 0; j < 10; j++) {
            if (_r(i * 11 + j, 2) > .5) p.r(i * 12.0 + (j % 3) * 3, h * .34 + j * 5.0, 1.8, 2.6, 0, 0xFFD98A, .5);
          }
        }
        // Prédios da ruela, em perspectiva.
        p..p([-1, -1, 34, h * .22, 34, h * .74, -1, h], 0x2A1D4A)..p([101, -1, 66, h * .22, 66, h * .74, 101, h], 0x231842);
        // Letreiros verticais com sinais inventados.
        const neon = [0xFF7FC0, 0x58D9E8, 0xFFD25C, 0x8CF0A0, 0xFF8A5C];
        for (var i = 0; i < 8; i++) {
          final left = i.isEven, d = (i ~/ 2) / 4, w = 9 - d * 5, x = left ? 6 + d * 24 : 94 - d * 24 - w, y = h * (.08 + d * .2 + (i % 3) * .03), k = h * (.26 - d * .1), hex = neon[i % 5];
          final on = _sn(3, i * 2.3) > -.92 ? 1.0 : .35;
          p..glow(x + w / 2, y + k / 2, k * .6, hex, .28 * on)..r(x, y, w, k, 1.4, 0x120C24)..c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, k), const Radius.circular(1.4)), _stroke(ArtPen.color(hex, on), .8));
          for (var j = 0; j < 4; j++) {
            final z = y + k * (.14 + j * .22), q = w * .26, m = x + w / 2;
            p..l(m - q, z, m + q, z, .8, hex, on);
            j.isEven ? (p..l(m, z - q * .7, m, z + q, .8, hex, on)..l(m - q, z + q, m + q, z + q, .8, hex, on)) : (p..l(m - q * .6, z, m - q, z + q, .8, hex, on)..l(m + q * .4, z, m + q, z + q, .8, hex, on));
          }
        }
        // Lanternas de papel na entrada.
        for (var i = 0; i < 4; i++) {
          final x = 38 + i * 8.0;
          p..glow(x, h * .5, 6, 0xFF7A4A, .5)..o(x, h * .5 + _sn(1, i * 1.0) * .5, 5, 7, 0xE8432E)..l(x - 2, h * .5, x + 2, h * .5, .5, 0xFFD98A);
        }
        p..p([34, h * .74, 66, h * .74, 104, h + 1, -4, h + 1], 0x18122E);
        for (var i = 0; i < 26; i++) {
          final z = h * (.76 + _r(i, 3) * .24);
          p.l(_r(i, 2) * 100, z, _r(i, 2) * 100 + 4 + _sn(1, i * 1.0) * 2, z, 1, neon[i % 5], .45);
        }
        // Guarda-chuvas passando e chuva fina.
        for (var i = 0; i < 5; i++) {
          final k = _go(i), x = i.isEven ? k * 130 - 15 : 115 - k * 130, z = h * (.8 + i * .035), q = .8 + i * .16;
          p.at(x, z, () => p..arc(0, 0, 7, .5, .5, 2, neon[(i + 1) % 5])..b([-8, 0, -6, -7, 0, -9, 6, -7, 8, 0, 0, -2], neon[(i + 1) % 5])..r(-3, 0, 6, 12, 2.4, 0x0D0920)..l(0, -9, 0, 3, .6, 0xF2E8FF), s: q);
        }
        for (var i = 0; i < 40; i++) {
          final k = _go(i, 4), x = _r(i, 2) * 104;
          p.l(x, k * h * 1.1 - 6, x - .8, k * h * 1.1 - 1, .35, 0xBFD8FF, .5);
        }
      });

  // ------------------------------------------------------------- Lugares

  void _subwayScene(Canvas c, Size s) => _art(c, s, [0x2D3846, 0x222C38, 0x161D26], (p, h) {
        for (var j = 0; j < h * .3 / 5; j++) {
          for (var i = -1; i < 9; i++) {
            p.r(i * 12.5 + (j.isEven ? 0 : 6), j * 5.4, 11.8, 4.8, .5, 0xDDE5EE, .16 + _r(i + j * 9, 2) * .1);
          }
        }
        // Mapa de linhas.
        final m = h * .07;
        p..r(10, m, 80, 24, 2, 0xF4F8FC)..k([14, m + 7, 34, m + 7, 46, m + 17, 86, m + 17], 1.6, 0xE5484D)..k([14, m + 17, 30, m + 17, 46, m + 7, 86, m + 7], 1.6, 0x2F7FD0)..l(62, m + 3, 62, m + 21, 1.6, 0x3FA66A);
        for (final (x, y) in [(20.0, 7.0), (40.0, 12.0), (62.0, 7.0), (62.0, 17.0), (76.0, 17.0), (22.0, 17.0), (80.0, 7.0)]) {
          p..d(x, m + y, 1.7, 0x1D2530)..d(x, m + y, 1, 0xFFFFFF);
        }
        final k = _sn(1);
        p.d(20 + (k + 1) * 28, m + (k < -.4 ? 7 : k > .1 ? 17 : 12), 1.3, 0xFFCB3D);
        // Túnel e trem chegando.
        final y = h * .56, near = .62 + .38 * (1 - math.cos(t * SkinScenePainter._tau)) / 2;
        p..d(50, y, 38, 0x4A5868)..d(50, y, 34, 0x0A0E14)..r(12, y, 76, h, 0, 0x0A0E14);
        for (var i = 1; i < 5; i++) {
          p.ring(50, y, 34 - i * 5.0, .8, 0x2D3846, .9);
        }
        p.at(50, y + 4, () {
          p..glow(0, 6, 44, 0xFFF3C4, .4)..r(-22, -24, 44, 46, 9, 0xD8DEE6)..r(-22, -8, 44, 5, 0, 0xE5484D)..r(-17, -20, 34, 15, 3, 0x1C3448)..l(0, -20, 0, -5, 1.4, 0xD8DEE6)..r(-10, -23.4, 20, 3, 1, 0xFFCB3D);
          p..d(-14, 8, 3.6, 0xFFF6D0)..d(14, 8, 3.6, 0xFFF6D0)..r(-8, 12, 16, 6, 1, 0x5A6878);
        }, s: near);
        p..p([44, y + 26, 56, y + 26, 82, h, 18, h], 0x10161E);
        for (var i = 0; i < 8; i++) {
          final q = i / 8;
          p.l(43 - q * 22, y + 28 + q * q * 60, 57 + q * 22, y + 28 + q * q * 60, 1 + q * 2, 0x5A4632);
        }
        p..l(46, y + 26, 26, h, 1.4, 0xB8C4D0)..l(54, y + 26, 74, h, 1.4, 0xB8C4D0);
        p..p([-1, y + 22, 12, y + 22, 12, h, -1, h], 0x3E4C5C)..p([101, y + 22, 88, y + 22, 88, h, 101, h], 0x3E4C5C)..r(9.6, y + 22, 2.4, h, 0, 0xFFCB3D)..r(88, y + 22, 2.4, h, 0, 0xFFCB3D);
      });

  void _airportScene(Canvas c, Size s) => _art(c, s, [0x8FC4F0, 0xCDE5F8, 0xFBE6D0], (p, h) {
        for (var i = 0; i < 4; i++) {
          p.o(_go(i) * 150 - 25, h * (.2 + i * .06), 34, 6, 0xFFFFFF, .8);
        }
        final y = h * .56;
        p..r(0, y, 100, h, 0, 0x9DB58C)..p([-4, y + 6, 104, y + 2, 104, y + 15, -4, y + 21], 0x6A7480);
        for (var i = 0; i < 9; i++) {
          p.l(i * 13.0, y + 13.6 - i * .55, i * 13.0 + 6, y + 13.4 - i * .55, .9, 0xFFFFFF);
        }
        p..r(12, y - 22, 5, 23, 0, 0xE6E0D6)..p([8, y - 22, 10, y - 29, 19, y - 29, 21, y - 22], 0x3F6F96)..d(14.5, y - 31, 1, 0xE5484D, .5 + .5 * _sn(3));
        void plane(double x, double z, double k, double a, int tail) => p.at(x, z, () {
              p..b([-20, -2, 14, -3, 22, 0, 18, 3, -18, 3], 0xFFFFFF)..p([-20, -1, -25, -12, -18, -12, -12, -2], tail)..p([-2, 1, -12, 12, -6, 12, 8, 1], 0xC4D0DC)..k([14, -1, 18, -1], 1.4, 0x2B4C6E);
              for (var i = 0; i < 8; i++) {
                p.r(-12 + i * 3.0, -1.4, 1.4, 1.6, .5, 0x4E86B8);
              }
            }, s: k, turn: a);
        final k = _go(3);
        plane(k * 150 - 25, h * .4 - k * h * .3, .8, -.22, 0xF28C38);
        plane(66, y + 6, 1.05, 0, 0x1F5FA8);
        // Vidraça do saguão.
        for (var i = 0; i <= 4; i++) {
          p.r(i * 25.0 - .8, 0, 1.6, h * .76, 0, 0xF4F8FC);
        }
        p..r(0, h * .3, 100, 1.2, 0, 0xF4F8FC)..p([4, 0, 16, 0, 2, h * .3, 0, h * .3, 0, h * .1], 0xFFFFFF, .2);
        // Painel de voos virando as letrinhas.
        p.r(8, h * .035, 84, h * .15, 2, 0x18222E);
        for (var j = 0; j < 4; j++) {
          final z = h * (.05 + j * .032);
          for (var i = 0; i < 17; i++) {
            if (i == 5 || i == 12) continue;
            final flip = ((t * 8 + i * .13 + j * .5) % 4) < .2;
            p.r(11.5 + i * 4.6, z, 3.6, h * .022, .5, i > 12 ? (j == 1 ? 0xF28C38 : 0x5FC78A) : 0xF7E6A0, flip ? .15 : .35 + _r(i + j * 17, 5) * .6);
          }
        }
        // Bancos e malas andando na esteira.
        p..r(0, h * .76, 100, h, 0, 0xDCE4EC)..r(0, h * .86, 100, h * .06, 0, 0x3A4654)..r(0, h * .86, 100, 1.2, 0, 0x8A98A8);
        for (var i = 0; i < 6; i++) {
          final x = ((t + i / 6) % 1) * 130 - 16, hex = [0xE5684C, 0x2F8F8A, 0xF2B53C, 0x7A5CB8, 0x3F7FC0, 0xD9588A][i], q = 9.0 + i % 3 * 2;
          p..r(x, h * .86 - q, 13, q, 2, hex)..r(x + 4, h * .86 - q - 2.6, 5, 3, 1.2, 0x3A4654)..r(x + 2, h * .86 - q, 1.2, q, 0, 0xFFFFFF, .5)..r(x + 9.6, h * .86 - q, 1.2, q, 0, 0xFFFFFF, .5);
        }
        for (var i = 0; i < 24; i++) {
          p.l(((i / 24 + t) % 1) * 108 - 4, h * .88, ((i / 24 + t) % 1) * 108 - 6, h * .915, .7, 0x5A6878);
        }
      });

  void _laundryScene(Canvas c, Size s) => _art(c, s, [0xCFEAFB, 0xE6F5FF, 0xFFE9F0], (p, h) {
        for (var i = 0; i < 11; i += 2) {
          p.r(i * 9.1, 0, 9.1, h * .8, 0, 0xFFFFFF, .4);
        }
        // Varal.
        p.k([-2, h * .09, 50, h * .13, 102, h * .08], .7, 0x5A7A9C);
        for (var i = 0; i < 6; i++) {
          final x = 9 + i * 16.5;
          p.at(x, h * .1 + math.sin(i / 5 * 3.14) * h * .022, () {
            final hex = [0xFF8FB1, 0x5FB4E5, 0xFFD25C, 0x8CCF9A, 0xB79BE8, 0xFF9E6B][i];
            switch (i % 3) {
              case 0:
                p..p([-5, 0, 5, 0, 9, 4, 6, 7, 5, 6, 5, 16, -5, 16, -5, 6, -6, 7, -9, 4], hex)..arc(0, 0, 2, 0, .5, 1.2, 0xE6F5FF);
              case 1:
                p..r(-2.4, 0, 5, 10, 1, hex)..b([-2.4, 8, 2.6, 8, 7, 12, 6, 15, -2, 15], hex)..r(-2.4, 1, 5, 2, 0, 0xFFFFFF);
              default:
                p..r(-6, 0, 12, 17, .6, hex)..r(-6, 13, 12, 1.6, 0, 0xFFFFFF);
            }
            p..r(-4, -1.6, 1.2, 3, .3, 0xC98B5E)..r(3, -1.6, 1.2, 3, .3, 0xC98B5E);
          }, turn: _sn(1, i * 1.1) * .09);
        }
        // Máquinas empilhadas, cada uma girando.
        for (var i = 0; i < 4; i++) {
          final x = 4 + (i % 2) * 47.0, y = h * (.3 + (i ~/ 2) * .26), k = h * .24, r = math.min(17.0, k * .34);
          final cx = x + 22.5, cy = y + k * .58;
          p..r(x, y, 45, k, 3, 0xFFFFFF)..r(x, y, 45, k * .16, 3, i.isEven ? 0x9FD0F0 : 0xFFB8CC)..d(x + 6, y + k * .08, 1.6, 0x2660A4)..r(x + 28, y + k * .04, 13, k * .08, 1, 0x1B2F4B)..l(x + 30, y + k * .08, x + 30 + 9 * _go(i), y + k * .08, 1, 0x8CF0A0);
          p..d(cx, cy, r + 3, 0xB8C8D8)..d(cx, cy, r, 0x3F7FB0);
          p.c.save();
          p.c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r)));
          p.at(cx, cy, () {
            for (var j = 0; j < 5; j++) {
              p.b([0, 0, r * .3, -r * .5, r, -r * .4, r * .9, r * .2, r * .3, r * .3].map((v) => v + j * .4).toList(), [0xFF8FB1, 0xFFD25C, 0xF7F7FF, 0x8CCF9A, 0xB79BE8][(j + i) % 5]);
              p.c.rotate(1.256);
            }
          }, turn: t * SkinScenePainter._tau * (i.isEven ? 3 : -2));
          p.b([cx - r, cy + r, cx - r, cy + r * .3, cx, cy + r * .45 + _sn(3, i * 1.0), cx + r, cy + r * .3, cx + r, cy + r], 0xDFF4FF, .6);
          p.c.restore();
          p.arc(cx, cy, r - 2, .58, .14, 1.6, 0xFFFFFF, .8);
        }
        p.r(0, h * .83, 100, h, 0, 0xBFDDF0);
        for (var i = 0; i < 24; i++) {
          if ((i + i ~/ 6).isEven) p.r((i % 6) * 16.7, h * .83 + (i ~/ 6) * 9, 16.7, 9, 0, 0xFFFFFF, .7);
        }
        for (var i = 0; i < 12; i++) {
          final k = _go(i), x = _r(i, 3) * 100 + _sn(2, i * 1.0) * 2, r = 1.4 + _r(i, 4) * 2.6;
          p..d(x, h * (1 - k), r, 0xFFFFFF, .35)..ring(x, h * (1 - k), r, .4, 0x7FC0F0, .8)..d(x - r * .3, h * (1 - k) - r * .3, r * .22, 0xFFFFFF);
        }
      });

  // ------------------------------------------------------------ Fantasia

  void _fairiesScene(Canvas c, Size s) => _art(c, s, [0x16262E, 0x24443F, 0x2F5A47], (p, h) {
        p..glow(74, h * .15, 34, 0xE6FFC4, .4)..arc(74, h * .15, 8, .12, .6, 3, 0xF6FFEF);
        for (var i = 0; i < 6; i++) {
          final x = i * 20.0 + 2;
          p.p([x - 4, h * .75, x - 2, 0, x + 3, 0, x + 6, h * .75], 0x16302E, .8);
        }
        p.hill(h, (x) => h * .7 + math.sin(x * .06) * 4, 0x2C5C40);
        // Casas nos tocos.
        void stump(double x, double y, double k, int roof) => p.at(x, y, () {
              p..b([-14, 2, -11, -10, -11, -22, 11, -22, 11, -10, 14, 2], 0x8A5F42)..k([-6, -2, -7, -10, -6, -18], .8, 0x6B4530)..k([7, -3, 8, -10, 7, -17], .8, 0x6B4530);
              p..b([-18, -20, -9, -34, 2, -44, 12, -33, 18, -20, 0, -25], roof)..o(-6, -29, 4, 3, 0xFFFFFF, .7)..o(6, -32, 3, 2.4, 0xFFFFFF, .7);
              p..r(-4, -12, 8, 14, 4, 0x4A2E22)..d(2, -5, .8, 0xF2D479);
              p..glow(0, -17, 9, 0xFFD98A, .5 + .2 * _sn(1, x))..d(0, -17.4, 2.6, 0xFFE9A8)..l(-2.6, -17.4, 2.6, -17.4, .6, 0x4A2E22)..l(0, -20, 0, -15, .6, 0x4A2E22);
            }, s: k);
        stump(24, h * .76, 1.15, 0xB06AC0);
        stump(80, h * .72, .8, 0xE07A9A);
        // Flores-sino que acendem.
        for (var i = 0; i < 7; i++) {
          final x = 4 + i * 16.0, y = h * (.9 + (i % 3) * .04), sw = _sn(1, i * 1.1) * 2;
          p.k([x, h + 2, x, y - 8, x + 4 + sw, y - 18, x + 9 + sw, y - 14], 1, 0x7DB36A);
          p.at(x + 9 + sw, y - 14, () => p..glow(0, 4, 10, 0xFFB3E0, .35 + .25 * _sn(2, i * 1.0))..b([-1, -1, -4, 3, -5, 8, -2, 7, 0, 9, 2, 7, 5, 8, 4, 3, 1, -1], i.isEven ? 0xFFB3E0 : 0xBFD0FF)..d(0, 9, 1, 0xFFF3B0), turn: sw * .06);
        }
        // Fadinhas em volta, com rastro.
        for (var i = 0; i < 4; i++) {
          for (var j = 0; j < 9; j++) {
            final a = (t - j * .008 + i / 4) * math.pi * 2, x = 50 + math.cos(a) * (18 + i * 8), y = h * (.36 + i * .07) + math.sin(a * 2) * 10;
            if (j == 0) {
              final f = _sn(8, i * 1.0) * .9;
              p..glow(x, y, 8, 0xFFF6C4, .7)..o(x - 2.4, y - 1.6, 4, 3 + f, 0xFFFFFF, .8)..o(x + 2.4, y - 1.6, 4, 3 + f, 0xFFFFFF, .8)..d(x, y, 1.3, 0xFFF9DC);
            } else {
              p.d(x + (_r(j, i) - .5) * 2, y + j * .4, .9 - j * .08, 0xFFF3B0, 1 - j / 9);
            }
          }
        }
      });

  void _magicScene(Canvas c, Size s) => _art(c, s, [0x1C1236, 0x35205E, 0x57347E], (p, h) {
        // Janela em arco com a lua.
        p..b([28, h * .5, 28, h * .2, 50, h * .02, 72, h * .2, 72, h * .5], 0x120B28)..b([31, h * .47, 31, h * .2, 50, h * .05, 69, h * .2, 69, h * .47], 0x4A5FB8)..d(56, h * .2, 8, 0xFFF3D0)..d(53, h * .19, 7, 0x4A5FB8);
        for (var i = 0; i < 9; i++) {
          p.star(35 + _r(i, 1) * 30, h * (.14 + _r(i, 2) * .28), .8 + .5 * _sn(2, i * 1.0).abs(), 0xFFF3D0, 1, 4, .3);
        }
        p..l(50, h * .06, 50, h * .47, 1, 0x120B28)..l(30, h * .3, 70, h * .3, 1, 0x120B28);
        // Estantes.
        for (final x in [-2.0, 78.0]) {
          for (var j = 0; j < 5; j++) {
            final y = h * (.16 + j * .1);
            for (var i = 0; i < 6; i++) {
              final k = h * (.05 + _r(i + j * 7, x.toInt() + 5) * .03);
              p.r(x + i * 4, y - k, 3.5, k, .4, [0x8C4A7A, 0x3F7F8C, 0xC98A3C, 0x5B5FB0, 0xA83A4A][(i + j * 2) % 5]);
            }
            p.r(x - 1, y, 27, 1.8, 0, 0x5A3A2A);
          }
        }
        // Livros voando.
        for (var i = 0; i < 3; i++) {
          final a = (t + i / 3) * math.pi * 2, f = _sn(4, i * 1.0) * 3;
          p.at(50 + math.cos(a) * 30, h * .42 + math.sin(a) * 9, () {
            p..p([0, 1, -9, -3 - f, -9, 4 - f, 0, 7], [0xB4406A, 0x2F8F8A, 0xD9973C][i])..p([0, 1, 9, -3 - f, 9, 4 - f, 0, 7], [0xB4406A, 0x2F8F8A, 0xD9973C][i])..p([0, 0, -8, -4 - f, -8, 2 - f, 0, 5], 0xFFF6E0)..p([0, 0, 8, -4 - f, 8, 2 - f, 0, 5], 0xF2E4C8);
          }, s: math.sin(a) > 0 ? 1 : .75);
        }
        // Caldeirão, mesa e fumaça de estrelas.
        final y = h * .8;
        p..r(0, y + 12, 100, h, 0, 0x4A2E2A)..r(0, y + 12, 100, 2, 0, 0x7A4E3C);
        for (var i = 0; i < 16; i++) {
          final k = _go(i), x = 50 + math.sin(k * 8 + i) * (4 + k * 14), hex = [0xE9B8FF, 0x8CF0C8, 0xFFD86B][i % 3];
          i.isEven ? p.d(x, y - 6 - k * h * .4, 2 + k * 4, hex, .35 * (1 - k)) : p.star(x, y - 6 - k * h * .4, 2.4, hex, 1 - k, 5, .45, k * 5);
        }
        p..glow(50, y - 6, 30, 0x8CF0C8, .4)..b([28, y - 8, 24, y + 6, 36, y + 17, 64, y + 17, 76, y + 6, 72, y - 8], 0x1A1424)..o(50, y - 8, 46, 10, 0x2E2540)..o(50, y - 8, 40, 7, 0x6FE0B0);
        for (var i = 0; i < 5; i++) {
          p.d(35 + i * 7.5, y - 8, 1.2 + _sn(3, i * 1.7).abs() * 1.8, 0xC8FFE4);
        }
        for (final (x, hex) in [(10.0, 0xFF7FAE), (89.0, 0x6FC8FF)]) {
          p..b([x - 6, y + 12, x - 7, y + 4, x - 2, y, x + 2, y, x + 7, y + 4, x + 6, y + 12], hex, .85)..r(x - 1.6, y - 6, 3.2, 8, .6, 0xE8E0FF, .7)..r(x - 2, y - 8, 4, 2.6, .6, 0xA8703C)..d(x - 2, y + 6 - _sn(1, x).abs() * 3, .8, 0xFFFFFF, .8);
        }
      });

  void _mermaidScene(Canvas c, Size s) => _art(c, s, [0x2A6F9C, 0x1D456E, 0x122E54], (p, h) {
        // Escamas que brilham em onda.
        for (var j = 0; j < h * .42 / 6 + 1; j++) {
          for (var i = -1; i < 9; i++) {
            final x = i * 12.5 + (j.isEven ? 0 : 6.25), y = h * .4 - j * 6.0, lit = .5 + .5 * _sn(1, x * .06 + j * .5);
            p..d(x, y, 7, [0x3FB0B8, 0x4F8FD0, 0x7A7FD8][(i + j + 9) % 3], .35 + lit * .3)..arc(x, y, 6.4, .05, .4, .6, 0xCFF7FF, .2 + lit * .5);
          }
        }
        // Boca da gruta.
        p.b([-10, h * .3, 8, h * .4, 24, h * .33, 44, h * .42, 66, h * .34, 84, h * .41, 110, h * .3, 110, h * .56, 88, h * .48, 70, h * .5, 50, h * .47, 28, h * .5, 10, h * .47, -10, h * .58], 0x0E2444);
        for (var i = 0; i < 5; i++) {
          p.p([18 + i * 14.0, h * .44, 24 + i * 14.0, h * .44, 34 + i * 14.0 + _sn(1, i * 1.0) * 4, h, 14 + i * 14.0, h], 0x8FE3E0, .07);
        }
        // Concha com pérola.
        final y = h * .84, open = 1 + _sn(1) * .06;
        p.glow(50, y - 10, 38, 0xFFD6E8, .4);
        for (var i = -4; i <= 4; i++) {
          p.at(50, y, () => p..b([-3, 0, -5.4, -26 * open, 0, -31 * open, 5.4, -26 * open, 3, 0], i.isEven ? 0xFF9EC4 : 0xFFB8D4)..l(0, -2, 0, -25 * open, .5, 0xD96A9A, .6), turn: i * .29);
        }
        p..o(50, y + 2, 44, 13, 0xE880AC)..o(50, y, 38, 8, 0xFFD6E4)..d(50, y - 5, 7, 0xFFFFFF)..d(48, y - 7.4, 2, 0xFFF0FA)..arc(50, y - 5, 5.6, .05, .25, 1, 0xC8B8E8);
        p.star(50 + _sn(1) * 4, y - 12, 2 + _sn(2).abs() * 2, 0xFFFFFF, .9, 4, .2);
        p.hill(h, (x) => h * .93 + math.sin(x * .12) * 1.6, 0xE0C9A0);
        for (final (x, hex, k) in [(9.0, 0xFF7F7F, 1.0), (90.0, 0xB07FE0, 1.2), (24.0, 0xFFC46B, .6)]) {
          for (var i = 0; i < 5; i++) {
            final a = -1.57 + (i - 2) * .38 + _sn(1, i + x) * .05;
            p..k([x, h * .95, x + math.cos(a) * 9 * k, h * .95 + math.sin(a) * 12 * k, x + math.cos(a) * 14 * k, h * .95 + math.sin(a) * 26 * k], 3.2 * k, hex)..d(x + math.cos(a) * 14 * k, h * .95 + math.sin(a) * 26 * k, 2.4 * k, hex);
          }
        }
        for (var i = 0; i < 16; i++) {
          final k = _go(i), x = _r(i, 2) * 100 + _sn(2, i * 1.0) * 1.6, r = .8 + _r(i, 3) * 1.8;
          p..ring(x, h - k * h * .55, r, .4, 0xDFFBFF, .8 * (1 - k))..d(x - r * .3, h - k * h * .55 - r * .3, r * .25, 0xFFFFFF, 1 - k);
        }
      });

  void _skyIslandsScene(Canvas c, Size s) => _art(c, s, [0x6E8FE8, 0xA8C8F8, 0xFBE0E8], (p, h) {
        for (var i = 0; i < 7; i++) {
          final x = _go(i) * 150 - 25, y = h * (.06 + i * .15);
          p..o(x, y, 36, 9, 0xFFFFFF, .7)..o(x - 6, y - 4, 16, 12, 0xFFFFFF, .7)..o(x + 7, y - 3, 14, 9, 0xFFFFFF, .7);
        }
        void island(double x, double y, double w, int seed, VoidCallback top) => p.at(x, y + _sn(1, seed * 1.3) * 1.8, () {
              p..b([-w, 0, -w * .8, w * .3, -w * .4, w * .62, -w * .1, w * 1.1, w * .15, w * .8, w * .5, w * .55, w * .85, w * .25, w, 0], 0x8A6A5C)..b([w * .1, 1, w * .15, w * .8, w * .5, w * .55, w * .85, w * .25, w, 0], 0x6B4E48, .8);
              p..b([-w * 1.06, 0, -w * .5, -w * .16, w * .5, -w * .16, w * 1.06, 0, w * .7, w * .16, w * .2, w * .1, -w * .3, w * .19, -w * .8, w * .12], 0x6FBE62)..o(0, -w * .04, w * 1.7, w * .16, 0x93D97C);
              top();
            });
        void tree(double x, double k, int hex) => p..l(x, -2, x, -9 * k, 1.8 * k, 0x6B4A34)..d(x, -13 * k, 6 * k, hex)..d(x - 4 * k, -10 * k, 4 * k, hex)..d(x + 4 * k, -10 * k, 4 * k, hex);
        // Ponte de cordas entre as duas maiores.
        final a = _sn(1, 1.3) * 1.8, b = _sn(1, 2.6) * 1.8;
        for (var i = 0; i <= 12; i++) {
          final q = i / 12, x = 42 + q * 24, y = h * .36 + a + (h * .5 + b - h * .36 - a) * q + math.sin(q * math.pi) * 6;
          p..r(x - 1, y, 2.2, 1.2, .3, 0x8A5F3C)..l(x, y, x, y - 4, .3, 0x5B4030);
        }
        island(26, h * .36, 21, 1, () {
          // Cachoeira que some no ar.
          p.b([-17, 0, -11, 0, -11, 30, -13, 50, -16, 30], 0xDFF6FF, .85);
          for (var i = 0; i < 6; i++) {
            final k = _go(i, 2);
            p..l(-14 + _r(i, 1) * 2.4, k * 40, -14 + _r(i, 1) * 2.4, k * 40 + 5, .5, 0x8FC8F0, 1 - k)..d(-14 + (_r(i, 5) - .5) * 14, 44 + k * 12, 2 + k * 3, 0xFFFFFF, .5 * (1 - k));
          }
          p..r(-3, -16, 10, 14, .6, 0xF7EBD8)..p([-5, -16, 2, -26, 9, -16], 0x4A4DB0)..r(0, -8, 4, 6, 2, 0x6B4A34)..d(2, -12, 1.4, 0x7FC0F0);
          tree(14, 1, 0x4E9F5C);
        });
        island(76, h * .5, 17, 2, () {
          tree(-7, 1.1, 0xF08BB4);
          tree(5, .8, 0xF7A8C8);
        });
        island(38, h * .76, 14, 3, () => p..l(0, 0, 0, -20, 1.6, 0xF7EBD8)..at(0, -20, () {
              for (var i = 0; i < 4; i++) {
                p..r(-1.2, 0, 2.4, 11, .4, 0xE5684C)..c.rotate(math.pi / 2);
              }
            }, turn: t * SkinScenePainter._tau));
        island(88, h * .84, 8, 4, () => tree(0, .7, 0x4E9F5C));
        island(66, h * .16, 6, 5, () => tree(0, .5, 0xFFC45C));
        for (var i = 0; i < 5; i++) {
          final x = ((t + i * .04) % 1) * 130 - 15, y = h * .24 + (i - 2).abs() * 3.0, f = _sn(6, i * 1.0) * 1.5;
          p.k([x - 3, y - f, x, y, x + 3, y - f], .7, 0x22315A);
        }
      });

  void _labyrinthScene(Canvas c, Size s) => _art(c, s, [0x14241C, 0x1C3426, 0x122018], (p, h) {
        // Labirinto visto do alto, sebes com volume.
        const n = 8;
        final rows = (h / 12.5).ceil() + 1;
        bool wall(int i, int j) => _r(i + j * 13, 7) > .5;
        for (var j = 0; j < rows; j++) {
          for (var i = 0; i < n; i++) {
            final x = i * 12.5, y = j * 12.5;
            p.r(x, y, 12.5, 12.5, 0, (i + j).isEven ? 0x3A3A2A : 0x33352A);
          }
        }
        for (var j = 0; j < rows; j++) {
          for (var i = 0; i <= n; i++) {
            final x = i * 12.5, y = j * 12.5;
            final (w, k) = wall(i, j) ? (16.0, 4.6) : (4.6, 16.0);
            p..r(x - 2.3 + 1.4, y - 2.3 + 2, w, k, 1.6, 0x0A140E, .6)..r(x - 2.3, y - 2.3, w, k, 1.6, 0x3E7A46)..r(x - 1.4, y - 1.8, w - 2.4, k > 9 ? k - 2.4 : 1.6, .8, 0x5FA05C);
            for (var q = 0; q < 3; q++) {
              p.d(x + (w > 9 ? q * 4.6 : 0), y + (k > 9 ? q * 4.6 : 0), 1.3, 0x7DBB6A, .8);
            }
          }
        }
        // Fio dourado andando pelos corredores.
        final path = <double>[];
        var gx = 0, gy = 0;
        while (gy < rows) {
          path..add(gx * 12.5 + 7.4)..add(gy * 12.5 + 7.4);
          // Vai para um lado nas linhas pares e volta nas ímpares.
          final to = gx + (gy.isEven ? 1 : -1);
          if (to >= 0 && to < n && _r(gx + gy * 13, 9) > .25) {
            gx = to;
          } else {
            gy++;
          }
        }
        for (var i = 0; i + 3 < path.length; i += 2) {
          p.l(path[i], path[i + 1], path[i + 2], path[i + 3], 1.1, 0xE5C25A, .75);
        }
        final steps = path.length ~/ 2 - 1, at = t * steps, i = at.floor() % steps, q = at - at.floor();
        final x = path[i * 2] + (path[i * 2 + 2] - path[i * 2]) * q, y = path[i * 2 + 1] + (path[i * 2 + 3] - path[i * 2 + 1]) * q;
        p..glow(x, y, 16, 0xFFE9A0, .7)..d(x, y, 3, 0xE5C25A)..arc(x, y, 1.9, t * 4, .6, .6, 0x9C7A20);
        // Tochas.
        for (var j = 0; j < 9; j++) {
          final tx = 6.6 + (_r(j, 3) * 7).floor() * 12.5, ty = 5 + (j * rows / 9).floor() * 12.5;
          p..glow(tx, ty, 13 + _sn(3, j * 1.0) * 1.5, 0xFF9A3C, .5)..b([tx - 1.6, ty + 2, tx - 2, ty - 1, tx + _sn(5, j * 2.0) * .8, ty - 5, tx + 2, ty - 1, tx + 1.6, ty + 2], 0xFFB84A)..d(tx, ty, 1, 0xFFF1B0);
        }
      });

  // ----------------------------------------------------- Jogos e esportes

  void _chessScene(Canvas c, Size s) => _art(c, s, [0xF7F1E4, 0xEBDFC8, 0xD9C6A4], (p, h) {
        final top = h * .46;
        // Tabuleiro em perspectiva, andando na direção de quem olha.
        for (var j = 0; j < 12; j++) {
          final a = (j + t * 2) / 12, b = (j + 1 + t * 2) / 12;
          final y1 = top + (h - top) * a * a * 1.02, y2 = top + (h - top) * b * b * 1.02;
          final w1 = 9 + a * a * 34, w2 = 9 + b * b * 34;
          for (var i = -6; i < 6; i++) {
            if ((i + j).isEven) p.p([50 + i * w1, y1, 50 + (i + 1) * w1, y1, 50 + (i + 1) * w2, y2, 50 + i * w2, y2], 0x6B4226, .9);
          }
        }
        p.r(0, top - 1.4, 100, 1.8, 0, 0x3B2412);
        void base(int hex) => p..r(-11, -4, 22, 5, 2, hex)..r(-8.4, -8, 16.8, 5, 2, hex)..b([-7, -7, -4, -14, -3.4, -26, 3.4, -26, 4, -14, 7, -7], hex)..r(-6, -28, 12, 3, 1.4, hex);
        void piece(double x, double y, double k, int hex, int kind) => p.at(x, y, () {
              p.o(2, 1, 28, 6, 0x2A221C, .25);
              if (kind == 3) {
                // Cavalo.
                p..r(-11, -4, 22, 5, 2, hex)..r(-8.4, -8, 16.8, 5, 2, hex)..b([-7, -7, -6, -20, 0, -27, -6, -27, -11, -24, -13, -29, -4, -39, 1, -43, 3, -39, 9, -32, 9, -18, 7, -7], hex)..d(-2, -34, 1.1, hex == 0x2A221C ? 0xF5F0E6 : 0x2A221C);
              } else {
                base(hex);
                switch (kind) {
                  case 0:
                    p.d(0, -32, 5.4, hex);
                  case 1:
                    p..p([-6, -28, -8, -41, -3.4, -36, 0, -44, 3.4, -36, 8, -41, 6, -28], hex)..d(-8, -42, 1.4, hex)..d(0, -45, 1.6, hex)..d(8, -42, 1.4, hex);
                  case 2:
                    p..r(-7, -38, 14, 11, 1, hex)..r(-8, -42, 4, 5, .4, hex)..r(-2, -42, 4, 5, .4, hex)..r(4, -42, 4, 5, .4, hex);
                  default:
                    p..b([-5, -27, -6, -34, 0, -43, 6, -34, 5, -27], hex)..d(0, -43, 1.6, hex)..l(1, -38, 3.6, -33, .9, hex == 0x2A221C ? 0xF5F0E6 : 0x2A221C);
                }
              }
              p.k([-3, -10, -2, -18, -2, -25], 1, 0xFFFFFF, hex == 0x2A221C ? .25 : .8);
            }, s: k);
        const dark = 0x2A221C, light = 0xFFFBF0;
        final hop = math.max(0.0, _sn(1)) * 16;
        piece(20, top + 9, .62, dark, 2);
        piece(48, top + 8, .62, dark, 1);
        piece(76, top + 9, .62, dark, 4);
        piece(34, top + 24, .8, dark, 0);
        piece(82, top + 30, .9, light, 0);
        piece(60, top + 40 - hop, 1.2, light, 3);
        piece(18, h * .93, 1.5, light, 1);
        piece(88, h * .96, 1.4, light, 2);
        // Relógio de xadrez no alto.
        p..r(24, h * .1, 52, 27, 5, 0x8A5A34)..r(24, h * .1 + 22, 52, 5, 2, 0x6B4226);
        for (final (i, x) in [38.0, 62.0].indexed) {
          final a = t * math.pi * 2 * (i == 0 ? 1 : 2);
          p..d(x, h * .1 + 12, 9.4, 0xFFFBF0)..ring(x, h * .1 + 12, 9.4, .9, 0xC9A04C)..l(x, h * .1 + 12, x + math.sin(a) * 7, h * .1 + 12 - math.cos(a) * 7, .8, 0xB4403A)..l(x, h * .1 + 12, x + 3, h * .1 + 9, 1.1, dark)..r(x - 3, h * .1 - 3 + (i == 0 ? 0 : 1.4), 6, 3, 1, 0xC9A04C);
        }
      });

  void _cardsScene(Canvas c, Size s) => _art(c, s, [0x1F6B4A, 0x155238, 0x0C3525], (p, h) {
        for (var i = 0; i < 90; i++) {
          p.l(_r(i, 1) * 100, _r(i, 2) * h, _r(i, 1) * 100 + 1.4, _r(i, 2) * h + .6, .3, 0xFFFFFF, .08);
        }
        p..ring(50, h * .5, 42, .8, 0xF2C75C, .5)..ring(50, h * .5, 39.6, .4, 0xF2C75C, .5);
        void suit(int kind, double r) {
          switch (kind) {
            case 0:
              p.b([0, r, -r * 1.2, -r * .1, -r * .8, -r * 1.1, 0, -r * .45, r * .8, -r * 1.1, r * 1.2, -r * .1], 0xD63A3A);
            case 1:
              p.p([0, -r * 1.2, r * .85, 0, 0, r * 1.2, -r * .85, 0], 0xD63A3A);
            case 2:
              p..d(0, -r * .55, r * .5, 0x20242C)..d(-r * .55, r * .2, r * .5, 0x20242C)..d(r * .55, r * .2, r * .5, 0x20242C)..p([0, -r * .2, r * .4, r * 1.1, -r * .4, r * 1.1], 0x20242C);
            default:
              p..b([0, -r * 1.3, -r * 1.2, r * .2, -r * .7, r * .9, 0, r * .3, r * .7, r * .9, r * 1.2, r * .2], 0x20242C)..p([0, 0, r * .4, r * 1.1, -r * .4, r * 1.1], 0x20242C);
          }
        }

        void card(double x, double y, double a, double k, int kind, {double flip = 1}) => p.at(x, y, () {
              final front = flip > 0;
              p.r(-11 + 1.4, -16 + 1.8, 22, 32, 2.4, 0x000000, .25);
              p.r(-11, -16, 22, 32, 2.4, front ? 0xFFFDF6 : 0xB4303C);
              if (front) {
                suit(kind, 5.4);
                for (final q in [-1.0, 1.0]) {
                  p.at(q * -7.6, q * -11.6, () => suit(kind, 1.7), turn: q > 0 ? 0 : math.pi);
                }
              } else {
                p.r(-9.4, -14.4, 18.8, 28.8, 1.6, 0xFFFDF6);
                p.r(-8.4, -13.4, 16.8, 26.8, 1.2, 0xB4303C);
                for (var i = 0; i < 15; i++) {
                  p.p([-5.6 + (i % 3) * 5.6, -12 + (i ~/ 3) * 6.0, -3.4 + (i % 3) * 5.6, -9.4 + (i ~/ 3) * 6.0, -5.6 + (i % 3) * 5.6, -6.8 + (i ~/ 3) * 6.0, -7.8 + (i % 3) * 5.6, -9.4 + (i ~/ 3) * 6.0], 0xF2C75C, .8);
                }
              }
            }, turn: a, s: k, sx: flip.abs().clamp(.06, 1));
        // Leque embaixo e cartas girando no ar.
        for (var i = 0; i < 5; i++) {
          final a = (i - 2) * .26 + _sn(1) * .02;
          card(50 + math.sin(a) * 58, h * .9 + 44 - math.cos(a) * 58, a, 1.25, i % 4);
        }
        for (var i = 0; i < 7; i++) {
          final x = [16.0, 80.0, 48.0, 20.0, 84.0, 34.0, 66.0][i] + _sn(1, i * 1.0) * 3, y = h * [.12, .1, .24, .38, .42, .56, .62][i] + _sn(1, i * 1.7) * 3;
          card(x, y, _sn(1, i * 2.0) * .35 + i, .72, i % 4, flip: math.cos(t * SkinScenePainter._tau * (1 + i % 2) + i));
        }
        for (final (x, k, hex) in [(10.0, .8, 0xF0625D), (90.0, .78, 0xF2C75C)]) {
          for (var j = 0; j < 4; j++) {
            p..o(x, h * k - j * 2.6 + 1, 14, 6, 0x000000, .3)..o(x, h * k - j * 2.6, 14, 6, hex)..o(x, h * k - j * 2.6, 9, 3.4, 0xFFFDF6);
          }
        }
      });

  void _basketballScene(Canvas c, Size s) => _art(c, s, [0xFFC88A, 0xFFE0B8, 0xF7B98A], (p, h) {
        final g = h * .7;
        for (var i = 0; i < 7; i++) {
          p.r(i * 15.0 - 3, g - 30 - _r(i, 1) * 34, 14, 90, 0, i.isEven ? 0xE59A6E : 0xD9865F, .7);
        }
        // Muro pintado.
        p..r(0, g - 22, 100, 24, 0, 0x2D6CB5)..b([-6, g + 2, 4, g - 16, 22, g - 20, 36, g - 8, 50, g + 2], 0xF7C948)..b([54, g + 2, 62, g - 14, 80, g - 20, 98, g - 12, 108, g + 2], 0xE5533C)..star(50, g - 11, 7, 0xFFFFFF);
        for (var i = 0; i < 15; i++) {
          p..l(i * 7.4 - 6, g - 40, i * 7.4 + 10, g - 22, .3, 0x5A4A48, .5)..l(i * 7.4 + 10, g - 40, i * 7.4 - 6, g - 22, .3, 0x5A4A48, .5);
        }
        p.l(0, g - 40, 100, g - 40, 1, 0x5A4A48);
        // Piso da quadra.
        p..r(0, g, 100, h, 0, 0xC4602F)..p([28, g, 72, g, 92, h, 8, h], 0xD9753C)..l(28, g, 8, h, 1, 0xFFF3E0)..l(72, g, 92, h, 1, 0xFFF3E0);
        p.at(50, h * .87, () => p..c.scale(1, .34)..ring(0, 0, 24, 1.6, 0xFFF3E0));
        // Tabela.
        p..r(47.6, h * .16, 4.8, g - h * .16, 0, 0x4A4E5C)..r(24, h * .1, 52, 35, 2, 0xFFFFFF)..r(26, h * .1 + 2, 48, 31, 1, 0xF1F4FA);
        p.c.drawRect(Rect.fromLTWH(40, h * .1 + 14, 20, 14), _stroke(ArtPen.color(0xE5533C), 1.4));
        // Bola quicando e entrando.
        final rim = h * .1 + 31, k = (t * 2) % 1;
        final bx = k < .5 ? 12 + k * 76 : 50.0, by = k < .5 ? h * .6 - math.sin(k * math.pi * 1.0) * (h * .6 - rim + 12) - math.sin(k * 2 * math.pi) * 20 : rim - 12 + (k - .5) * 2 * (h * .5);
        void ball() => p.at(bx, by, () {
              p..d(0, 0, 7, 0xF28A2E)..arc(0, 0, 7, 0, 1, .7, 0x3A2015)..l(-7, 0, 7, 0, .7, 0x3A2015)..l(0, -7, 0, 7, .7, 0x3A2015)..arc(-8.4, 0, 6, -.13, .26, .7, 0x3A2015)..arc(8.4, 0, 6, .37, .26, .7, 0x3A2015);
            }, turn: t * SkinScenePainter._tau * 2);
        p.o(50, rim, 20, 5, 0xB4402A);
        ball();
        final sw = k > .52 && k < .8 ? math.sin((k - .52) * 22) * 2 : 0.0;
        for (var i = 0; i < 6; i++) {
          final x = 41 + i * 3.6;
          p..l(x, rim, 50 + (x - 50) * .6 + sw, rim + 15, .5, 0xFFFFFF)..l(x + (i < 3 ? 3.6 : -3.6), rim + 3, 50 + (x - 50) * .6 + sw, rim + 15, .5, 0xFFFFFF);
        }
        p.arc(50, rim, 10, 0, .001, .1, 0xFFFFFF, 0);
        p.k([40, rim, 42, rim + 2, 50, rim + 3, 58, rim + 2, 60, rim], 1.8, 0xE5533C);
      });

  void _skateScene(Canvas c, Size s) => _art(c, s, [0xC8D8F7, 0xE8E4F7, 0xF7E0E8], (p, h) {
        for (var i = 0; i < 6; i++) {
          p.r(i * 18.0 - 4, h * (.2 + _r(i, 1) * .16), 16, h, 1, i.isEven ? 0xB8B4D8 : 0xA8A8D0, .7);
        }
        p..l(80, h * .1, 80, h * .6, 1.4, 0x6A6880)..k([80, h * .1, 76, h * .08, 70, h * .09], 1.4, 0x6A6880)..o(69, h * .092, 7, 3, 0xF7F3C8);
        // Muro com adesivos.
        final w = h * .42;
        p..r(0, w, 100, h, 0, 0x8E8AA8)..r(0, w, 100, 2.4, 0, 0xB8B4D0);
        for (var i = 0; i < 8; i++) {
          final x = 8 + (i % 4) * 27.0, y = w + 11 + (i ~/ 4) * 17;
          p.at(x, y, () {
            final hex = [0xFF7A45, 0x5FD6A8, 0xFFD23F, 0xFF6FA8, 0x5FB4F2, 0xB78BFF, 0xF25F5C, 0x8CD65F][i];
            p.d(0, 0, 8, 0xFFFFFF);
            switch (i % 4) {
              case 0:
                p..d(0, 0, 6.8, hex)..d(-2.4, -1.4, 1.2, 0x26213A)..d(2.4, -1.4, 1.2, 0x26213A)..arc(0, .8, 3, .04, .42, 1, 0x26213A);
              case 1:
                p..d(0, 0, 6.8, hex)..p([1, -5.6, -3.6, 1, -.4, 1, -1.4, 5.6, 3.6, -1, .4, -1], 0xFFFFFF);
              case 2:
                p..d(0, 0, 6.8, 0x26213A)..star(0, 0, 6, hex);
              default:
                p..d(0, 0, 6.8, hex)..ring(0, 0, 4, 1.4, 0xFFFFFF)..d(0, 0, 1.6, 0xFFFFFF);
            }
          }, turn: (_r(i, 3) - .5) * .7);
        }
        // Pista em "U".
        final path = Path()..moveTo(-2, h * .66);
        path..lineTo(12, h * .66)..cubicTo(16, h * .92, 32, h * .93, 50, h * .93)..cubicTo(68, h * .93, 84, h * .92, 88, h * .66)..lineTo(102, h * .66)..lineTo(102, h + 2)..lineTo(-2, h + 2);
        p.c.drawPath(path, _fill(ArtPen.color(0xDEDCE8)));
        p.c.drawPath(path, _stroke(ArtPen.color(0x5B3FB0), 1.6));
        for (var i = 1; i < 5; i++) {
          p.l(i * 20.0, h * .95, i * 20.0, h, .5, 0xA8A4C0);
        }
        // Skate indo de um lado ao outro e voando na borda.
        final a = _sn(1), x = 50 + a * 41, air = a.abs() > .86 ? (a.abs() - .86) * 260 : 0.0;
        final q = a.abs(), y = h * .93 - math.pow(q, 5) * h * .27 - air - 4;
        p.at(x, y, () {
          p..k([-11, -3, -8, 0, 8, 0, 11, -3], 2.2, 0xFF7A45)..l(-7, -1.4, 7, -1.4, .7, 0x26213A)..d(-6, 2.4, 1.8, 0x5FD6A8)..d(6, 2.4, 1.8, 0x5FD6A8);
        }, turn: -a * math.pow(q, 3) * 1.3 - (air > 0 ? air * .06 * a.sign : 0));
        for (var i = 1; i < 5; i++) {
          p.l(x - 14 - i * 4, y - 3 + i * 1.6, x - 11 - i * 4, y - 3 + i * 1.6, .6, 0x5B3FB0, .3);
        }
      });

  void _racingScene(Canvas c, Size s) => _art(c, s, [0x2B2F4A, 0x5A4468, 0xF28A5C], (p, h) {
        final y = h * .42;
        p..glow(50, y, 40, 0xFFD9A0, .7);
        // Arquibancada com luzinhas de celular.
        p..p([0, y - 24, 38, y - 11, 38, y, 0, y], 0x1A1C28)..p([100, y - 24, 62, y - 11, 62, y, 100, y], 0x1A1C28);
        for (var i = 0; i < 60; i++) {
          final q = _r(i, 1) * 34, z = y - 2 - _r(i, 2) * (18 - q * .4);
          p.d(i.isEven ? q : 100 - q, z, .7, [0xFFD25C, 0xFF6B57, 0x7FD0F0, 0xFFFFFF][i % 4], .3 + .7 * _sn(3, i * 1.7).abs());
        }
        // Pórtico quadriculado.
        p..r(20, y - 40, 2.4, 41, 0, 0xD8DCE8)..r(77.6, y - 40, 2.4, 41, 0, 0xD8DCE8)..r(18, y - 45, 64, 11, 1, 0xF8F9FC);
        for (var i = 0; i < 32; i++) {
          if ((i + i ~/ 16).isEven) p.r(18 + (i % 16) * 4.0, y - 45 + (i ~/ 16) * 5.5, 4, 5.5, 0, 0x20222B);
        }
        p.r(0, y, 100, h, 0, 0x3F8A4E);
        // Pista em curva com zebras correndo.
        final road = <VoidCallback>[], lines = <VoidCallback>[];
        for (var j = 0; j < 46; j++) {
          final a = j / 46, b = (j + 1.3) / 46;
          double mid(double k) => 50 + math.pow(1 - k, 3) * 24 * _sn(1);
          final y1 = y + (h - y) * a * a, y2 = y + (h - y) * b * b, w1 = 5 + a * a * 58, w2 = 5 + b * b * 58;
          final band = ((1 / (a + .12) * 3 + t * 12) % 1) < .5;
          p.p([mid(a) - w1 * 1.13, y1, mid(a) + w1 * 1.13, y1, mid(b) + w2 * 1.13, y2, mid(b) - w2 * 1.13, y2], band ? 0xE5383B : 0xFFFFFF);
          road.add(() => p.p([mid(a) - w1, y1, mid(a) + w1, y1, mid(b) + w2, math.min(h, y2 + 1), mid(b) - w2, math.min(h, y2 + 1)], 0x383B48));
          if (band) lines.add(() => p.p([mid(a) - w1 * .03, y1, mid(a) + w1 * .03, y1, mid(b) + w2 * .03, y2, mid(b) - w2 * .03, y2], 0xFFFFFF));
        }
        for (final draw in [...road, ...lines]) {
          draw();
        }
        void car(double x, double z, double k, int hex) => p.at(x, z, () {
              p..o(0, 9, 36, 5, 0x000000, .4)..r(-17, 0, 7, 10, 2, 0x14161E)..r(10, 0, 7, 10, 2, 0x14161E)..b([-12, 8, -14, 1, -7, -5, 7, -5, 14, 1, 12, 8], hex)..b([-6, -3, -4, -9, 4, -9, 6, -3], 0x14161E)..r(-16, -9, 32, 3, 1, hex)..r(-15, -8, 1.6, 9, 0, 0x14161E)..r(13.4, -8, 1.6, 9, 0, 0x14161E)..r(-3, 3, 6, 3, 1, 0xFF4040, .6 + .4 * _sn(6));
            }, s: k);
        car(58 + _sn(1, 2) * 8, h * .62, .62, 0x3FA6F2);
        car(40 + _sn(1) * 12, h * .84 + _sn(8) * .3, 1.35, 0xFF6B57);
        for (var i = 0; i < 14; i++) {
          final k = _go(i, 3);
          p.l(i.isEven ? 50 - 10 - k * 46 : 50 + 10 + k * 46, y + k * k * (h - y), i.isEven ? 50 - 12 - k * 52 : 50 + 12 + k * 52, y + k * k * (h - y) * 1.1, .7, 0xFFFFFF, k * .4);
        }
      });

  // -------------------------------------------------------- Arte e música

  void _watercolorScene(Canvas c, Size s) => _art(c, s, [0xFFFDF8, 0xFCF8F0, 0xF7F2EA], (p, h) {
        for (var i = 0; i < 70; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h, .4 + _r(i, 3) * .5, 0xC8BCA8, .18);
        }
        const inks = [0x7A4AA8, 0x3FA7B5, 0xF2797A, 0xF7B84A, 0x4F7FD0, 0x6FB56A];
        for (var n = 0; n < 7; n++) {
          final x = [14.0, 82.0, 46.0, 8.0, 92.0, 30.0, 74.0][n], y = h * [.12, .2, .36, .54, .62, .82, .94][n], hex = inks[n % 6];
          final grow = 1 + _sn(1, n * 1.3) * .08, r = (19 + _r(n, 4) * 8) * grow;
          for (var layer = 0; layer < 4; layer++) {
            final pts = [for (var i = 0; i < 14; i++) ...[
              x + math.cos(i * .4488) * r * (1.05 - layer * .16) * (.82 + _r(i + layer * 5, n) * .36),
              y + math.sin(i * .4488) * r * (1.05 - layer * .16) * (.82 + _r(i + layer * 5, n + 3) * .36),
            ]];
            p.b(pts, hex, .13 + layer * .03);
            if (layer == 0) p.c.drawPath(ArtPen.blobPath(pts), _stroke(ArtPen.color(hex, .35), .6));
          }
          for (var i = 0; i < 6; i++) {
            final a = _r(i, n + 9) * 6.28, d = r * (1.15 + _r(i, n + 5) * .5);
            p.d(x + math.cos(a) * d, y + math.sin(a) * d, .6 + _r(i, n) * 1.6, hex, .4);
          }
          // Gota que desce e seca.
          final k = _go(n);
          p.k([x, y + r * .7, x + 1, y + r * .7 + k * 12, x, y + r * .7 + k * 26], 1.4, hex, .4 * (1 - k));
        }
        // Pincel passeando e deixando um traço.
        final a = t * math.pi * 2, bx = 50 + math.cos(a) * 28, by = h * .5 + math.sin(a * 2) * h * .07;
        for (var i = 0; i < 16; i++) {
          final q = a - i * .06;
          p.d(50 + math.cos(q) * 28, h * .5 + math.sin(q * 2) * h * .07, 3.4 - i * .16, 0x4F7FD0, .26 * (1 - i / 16));
        }
        p.at(bx, by, () => p..b([-2.6, -7, 0, 1, 2.6, -7], 0x4F7FD0)..r(-2.6, -13, 5.2, 7, .6, 0xC8CCD4)..b([-2.4, -13, -2, -40, 0, -46, 2, -40, 2.4, -13], 0xC98A4C), turn: .5);
      });

  void _pianoScene(Canvas c, Size s) => _art(c, s, [0x101014, 0x1C1A22, 0x2A2530], (p, h) {
        for (final (x, a) in [(20.0, .16), (80.0, .16), (50.0, .24)]) {
          final to = 50 + (x - 50) * .2 + _sn(1, x) * 6;
          p.p([x - 2, -2, x + 2, -2, to + 26, h * .66, to - 26, h * .66], 0xFFE9B8, a);
        }
        // Partitura ondulando com notas.
        for (var i = 0; i < 5; i++) {
          p.k([for (var x = -6.0; x <= 106; x += 14) ...[x, h * .16 + i * 4.4 + _sn(1, x * .05) * 5]], .5, 0xE8C684, .8);
        }
        for (var i = 0; i < 9; i++) {
          final x = ((i / 9 + t) % 1) * 124 - 12, y = h * .16 + (_r(i, 3) * 8).floor() * 2.2 + _sn(1, x * .05) * 5;
          p..at(x, y, () => p.o(0, 0, 5, 3.6, 0xFBF8F2), turn: -.35)..l(x + 2.2, y - .6, x + 2.2, y - 13, .7, 0xFBF8F2);
          if (i.isEven) p.k([x + 2.2, y - 13, x + 5, y - 10, x + 5, y - 7], 1, 0xFBF8F2);
        }
        // Piano de cauda em silhueta.
        final y = h * .5;
        p..b([12, y, 12, y - 24, 26, y - 34, 52, y - 40, 70, y - 26, 88, y - 24, 88, y], 0x08080B)..b([16, y - 9, 22, y - 27, 50, y - 35, 66, y - 23, 82, y - 20, 82, y - 9], 0x3A2A1E);
        for (var i = 0; i < 16; i++) {
          p.l(24 + i * 3.5, y - 9, 30 + i * 2.9, y - 24 + (i > 8 ? (i - 8) * .8 : (4 - i).abs() * .7), .25, 0xE8C684, .8);
        }
        p..r(10, y - 9, 80, 10, 2, 0x111116)..r(10, y - 9, 80, .9, 0, 0xE8C684);
        // Teclado gigante, com teclas afundando.
        final k = h * .6;
        p.r(0, k - 4, 100, 4, 0, 0x7A1F2B);
        for (var i = 0; i < 8; i++) {
          final down = _sn(2, i * 2.1) > .8;
          p..r(i * 12.5 + .4, k, 11.7, h - k + 4 - (down ? 3 : 7), 2, down ? 0xFFE9B8 : 0xFBF8F2)..r(i * 12.5 + .4, h - (down ? 1 : 4), 11.7, 8, 0, 0xC8C2B6);
          if (down) p.glow(i * 12.5 + 6, h * .9, 16, 0xFFD27A, .5);
        }
        for (final i in [0, 1, 3, 4, 5, 7]) {
          final down = _sn(2, i * 1.7 + 1) > .86;
          p..r(i * 12.5 + 8.8, k, 7.6, (h - k) * .6, 1.4, 0x101014)..r(i * 12.5 + 10, k, 5.2, (h - k) * (down ? .57 : .54), 1, down ? 0x4A4250 : 0x2E2B36);
        }
      });

  void _rockScene(Canvas c, Size s) => _art(c, s, [0x12080C, 0x2C1018, 0x4A1822], (p, h) {
        // Feixes varrendo.
        for (var i = 0; i < 6; i++) {
          final x = 8 + i * 17.0, a = _sn(1, i * 1.3) * .5, hex = [0xFF5964, 0xF7C948, 0x5FA8FF][i % 3];
          p.at(x, h * .06, () => p.p([-1.4, 0, 1.4, 0, 14, h * .72, -14, h * .72], hex, .2), turn: a);
          p..r(x - 3, h * .03, 6, 5, 1, 0x20161C)..d(x, h * .06, 2, hex);
        }
        p..r(0, h * .02, 100, 1.4, 0, 0x5A4A50)..r(0, h * .045, 100, 1, 0, 0x5A4A50);
        // Muro de caixas de som.
        final beat = math.pow(math.max(0.0, _sn(4)), 2).toDouble();
        for (var i = 0; i < 6; i++) {
          final x = (i % 2) * 74.0, y = h * (.34 + (i ~/ 2) * .125), k = h * .12;
          p.r(x, y, 26, k, 1.6, 0x1A1216);
          p.c.drawRect(Rect.fromLTWH(x + 1.4, y + 1.4, 23.2, k - 2.8), _stroke(ArtPen.color(0x5A4048), .6));
          for (final q in [7.6, 18.4]) {
            p..d(x + q, y + k / 2, 4.8, 0x3A2A30)..d(x + q, y + k / 2, 3.6 + beat * .8, 0x0E0A0C)..d(x + q, y + k / 2, 1.4 + beat * .6, 0x8A7078);
          }
        }
        // Bateria no meio.
        final y = h * .7;
        p..d(50, y - 10, 14, 0xF7C948)..d(50, y - 10, 12.4, 0xFFF3E0)..star(50, y - 10, 8 + beat * 1.6, 0xFF5964, 1, 5, .42)..o(36, y - 25, 15, 8, 0xFF5964)..o(36, y - 27, 15, 5, 0xFFF3E0)..o(64, y - 25, 15, 8, 0xFF5964)..o(64, y - 27, 15, 5, 0xFFF3E0);
        for (final q in [-1.0, 1.0]) {
          p..l(50 + q * 30, y + 3, 50 + q * 27, y - 34, .8, 0xB8A8AC)..at(50 + q * 27, y - 35, () => p.o(0, 0, 20, 2.6, 0xF7C948), turn: q * .2 + beat * .14);
        }
        p..r(0, y + 3, 100, h, 0, 0x2A161C)..r(0, y + 3, 100, 2, 0, 0xFF5964);
        // Guitarra encostada.
        p.at(26, h * .93, () {
          p..r(-1.8, -52, 3.6, 38, .6, 0x5A3420)..p([-3, -52, 3, -52, 5, -62, -1, -64], 0x1A1216)..b([-6, -16, -16, -28, -13, -12, -14, 0, -8, 9, 8, 9, 14, 0, 11, -10, 13, -24, 5, -16], 0xE8384A)..b([-6, -12, -9, 0, 0, 6, 8, 0, 4, -12], 0xFFF3E0);
          for (var i = 0; i < 4; i++) {
            p.l(-1 + i * .7, 2, -1 + i * .7, -54, .18, 0xFFFFFF);
          }
          p..r(-4, -7, 8, 2, .6, 0x1A1216)..r(-4, -2, 8, 2, .6, 0x1A1216);
        }, turn: .3);
        // Plateia pulando de braço erguido.
        for (var i = 0; i < 11; i++) {
          final x = i * 10.0, z = h * .97 - math.max(0, _sn(4, i * .7)) * 3;
          p..d(x, z, 4.6, 0x0A0508)..r(x - 6, z + 3, 12, 20, 4, 0x0A0508)..l(x + 4, z + 6, x + 6 + _sn(2, i * 1.0), z - 11, 2, 0x0A0508);
        }
        for (var i = 0; i < 16; i++) {
          final k = _go(i, 2);
          p.d(_r(i, 2) * 100, h * (.75 - k * .6), .6, 0xF7C948, 1 - k);
        }
      });

  void _stainedGlassScene(Canvas c, Size s) => _art(c, s, [0x2A2540, 0x211D36, 0x17142A], (p, h) {
        const glass = [0xE0444F, 0xF5C65B, 0x3F8FD8, 0x4FB07A, 0x9A5FD0, 0xF28A3C, 0x5FC8D8];
        final y = h * .36;
        for (var j = 0; j < h / 11; j++) {
          for (var i = -1; i < 6; i++) {
            p.r(i * 20.0 + (j.isEven ? 0 : 10), j * 11.0, 19.2, 10.2, .6, 0x3A3352, .5);
          }
        }
        double lit(int i) => .62 + .38 * _sn(1, i * 1.7);
        p..glow(50, y, 60, 0xF5C65B, .3)..d(50, y, 45, 0x0E0B1A);
        // Rosácea.
        for (var i = 0; i < 12; i++) {
          p.at(50, y, () {
            p..b([-4, -15, -9.4, -30, -6, -40, 0, -43, 6, -40, 9.4, -30, 4, -15], glass[i % 7], lit(i))..b([-2, -18, -4, -28, 0, -33, 4, -28, 2, -18], 0xFFFFFF, .22);
            p.c.rotate(math.pi / 12);
            p.d(0, -39, 3.2, glass[(i + 3) % 7], lit(i + 5));
          }, turn: i * math.pi / 6);
        }
        for (var i = 0; i < 8; i++) {
          p.at(50, y, () => p.b([-1.4, -4, -5, -10, 0, -14, 5, -10, 1.4, -4], glass[(i * 2) % 7], lit(i + 9)), turn: i * math.pi / 4 + t * SkinScenePainter._tau / 8);
        }
        p..d(50, y, 4, 0xFFF3C4)..ring(50, y, 45, 2, 0x4A4266)..ring(50, y, 14.6, 1, 0x0E0B1A);
        // Duas janelas altas e a luz colorida no chão.
        for (final x in [10.0, 90.0]) {
          p.b([x - 9, h * .8, x - 9, h * .52, x, h * .45, x + 9, h * .52, x + 9, h * .8], 0x0E0B1A);
          for (var i = 0; i < 12; i++) {
            final z = h * .53 + (i ~/ 2) * h * .042, q = i.isEven ? -1 : 1;
            p.p([x, z, x + q * 6.6, z + 2, x + q * 6.6, z + h * .038, x, z + h * .034], glass[(i * 3 + x.toInt()) % 7], lit(i));
          }
        }
        p.r(0, h * .82, 100, h, 0, 0x2E294B);
        for (var i = 0; i < 6; i++) {
          p.l(i * 24.0 - 10, h, 50 + (i * 24.0 - 60) * .7, h * .82, .5, 0x17142A);
        }
        for (var i = 0; i < 12; i++) {
          final a = i * .5236 + .2;
          p.o(50 + math.cos(a) * 24 + _sn(1) * 4, h * .91 + math.sin(a) * h * .045, 15, 5.4, glass[i % 7], .45);
        }
        for (var i = 0; i < 18; i++) {
          final k = _go(i);
          p.d(20 + _r(i, 2) * 60 + _sn(1, i * 1.0) * 4, h * (.4 + k * .4), .5, 0xFFF3C4, math.sin(k * 3.14) * .8);
        }
      });

  void _potteryScene(Canvas c, Size s) => _art(c, s, [0xFBE9DA, 0xF5DAC4, 0xE9BE9E], (p, h) {
        // Luz quente entrando pela janela.
        p.p([62, 0, 100, 0, 100, h * .3, 20, h, -10, h], 0xFFFFFF, .22);
        void vase(double x, double y, double k, int shape, int hex, int trim) => p.at(x, y, () {
              final body = [
                [-4.0, -22.0, 4.0, -22.0, 3.0, -17.0, 10.0, -9.0, 6.0, 1.0, -6.0, 1.0, -10.0, -9.0, -3.0, -17.0],
                [-7.0, -14.0, 7.0, -14.0, 9.0, -6.0, 5.0, 1.0, -5.0, 1.0, -9.0, -6.0],
                [-3.0, -26.0, 3.0, -26.0, 2.4, -14.0, 8.0, -5.0, 5.0, 1.0, -5.0, 1.0, -8.0, -5.0, -2.4, -14.0],
                [-9.0, -10.0, 9.0, -10.0, 6.0, 0.0, 0.0, 2.0, -6.0, 0.0],
              ][shape];
              final top = [-20.0, -12.6, -23.0, -8.4][shape], w = [7.0, 12.0, 5.4, 15.0][shape];
              if (shape == 0) p..arc(-8, -14, 4, .2, .6, 1.4, hex)..arc(8, -14, 4, -.3, .6, 1.4, hex);
              p..b(body, hex)..o(0, top, w, 2.6, trim)..o(0, top, w * .74, 1.5, 0x4A2616);
              p.c.save();
              p.c.clipPath(ArtPen.blobPath(body));
              switch (shape) {
                case 0:
                  p.r(-12, -11, 24, 2, 0, trim);
                  for (var i = -3; i <= 3; i++) {
                    p.p([i * 3.4 - 1.7, -5, i * 3.4, -8, i * 3.4 + 1.7, -5], trim);
                  }
                case 1:
                  p.k([for (var i = -5; i <= 5; i++) ...[i * 2.4, -5.0 + (i.isEven ? 1.6 : -1.6)]], 1.2, trim);
                case 2:
                  for (var i = 0; i < 4; i++) {
                    p.r(-10, -16 + i * 4.0, 20, 1.3, 0, trim);
                  }
                default:
                  for (var i = -2; i <= 2; i++) {
                    p.d(i * 3.6, -4.4, 1, trim);
                  }
              }
              p..o(5, -6, 5, 24, 0x000000, .1)..o(-5, -8, 2, 12, 0xFFFFFF, .25);
              p.c.restore();
            }, s: k);
        const clay = [0xC96F42, 0xF2E4D2, 0x5F8F92, 0xE0A05C, 0x9A4522, 0x7C9A6A], trim = [0xF7DFC4, 0xB4552E, 0xF2D9A6, 0x7A3A1E, 0xE8B07A, 0xF7EED8];
        for (var row = 0; row < 3; row++) {
          final y = h * (.19 + row * .185);
          for (var i = 0; i < 5; i++) {
            vase(10 + i * 20.0, y - 1, .78, (i * 2 + row) % 4, clay[(i + row * 2) % 6], trim[(i + row * 2) % 6]);
          }
          p..r(-1, y, 102, 3, 0, 0xA8683F)..r(-1, y + 3, 102, 1.2, 0, 0x7A4628);
          for (final x in [16.0, 84.0]) {
            p.p([x - 1.4, y + 4, x + 1.4, y + 4, x + .6, y + 10, x - .6, y + 10], 0x7A4628);
          }
        }
        // Bancada com o vaso nascendo no torno.
        final y = h * .82, tall = 1 + _sn(1) * .16, wide = 1 - _sn(1) * .1;
        p..r(0, y + 11, 100, h, 0, 0x8A5434)..r(0, y + 11, 100, 2.4, 0, 0xB47A50);
        for (var i = 0; i < 5; i++) {
          p.l(0, y + 20 + i * 8, 100, y + 20 + i * 8, .5, 0x6B3E24);
        }
        p..o(50, y + 12, 62, 12, 0x5B3420)..o(50, y + 9, 56, 11, 0xC9B8A4)..o(50, y + 8, 52, 9, 0xE3D6C4);
        final b = [-12.0 * wide, 6.0, -19.0 * wide, -8.0 * tall, -9.0 * wide, -24.0 * tall, -12.0 * wide, -36.0 * tall, 12.0 * wide, -36.0 * tall, 9.0 * wide, -24.0 * tall, 19.0 * wide, -8.0 * tall, 12.0 * wide, 6.0];
        p.at(50, y + 4, () {
          p..b(b, 0xB9683E);
          p.c.save();
          p.c.clipPath(ArtPen.blobPath(b));
          for (var i = 0; i < 9; i++) {
            // Marcas dos dedos girando com o torno.
            final z = 4 - i * 4.8 * tall;
            p.k([-22, z, 0, z + 3, 22, z], .8, 0x8F4826, .6);
            p.o(math.sin(t * SkinScenePainter._tau * 3 + i * .5) * 13, z + 1, 5, 1.6, 0xE09A6C, .7);
          }
          p.o(11 * wide, -14, 9, 60, 0x000000, .12);
          p.c.restore();
          p..o(0, -33 * tall, 21 * wide, 5, 0xD98A5C)..o(0, -33 * tall, 15 * wide, 3, 0x6B321A);
        });
        for (var i = 0; i < 8; i++) {
          final k = _go(i, 2), a = _r(i, 3) * 6.28;
          p.d(50 + math.cos(a) * (26 + k * 16), y + 8 + math.sin(a) * 4 - math.sin(k * 3.14) * 9, 1.1, 0xB9683E, 1 - k);
        }
        p..r(84, y - 4, 11, 15, 1.4, 0x5F8F92)..l(87, y - 4, 85, y - 17, 1, 0xE0A05C)..l(90, y - 4, 91, y - 20, 1, 0xE0A05C)..l(92.6, y - 4, 96, y - 15, 1, 0xC9B8A4)..b([84, y - 16, 84, y - 21, 87, y - 20, 86, y - 15], 0x7A3A1E)..b([90, y - 19, 90, y - 25, 93, y - 24, 92, y - 19], 0x7A3A1E);
      });

  void _circusScene(Canvas c, Size s) => _art(c, s, [0xFFE9C8, 0xFFDDB5, 0xF2B98A], (p, h) {
        // Teto da lona.
        final m = h * .3;
        for (var i = 0; i < 14; i++) {
          final x1 = i * 100 / 14, x2 = (i + 1) * 100 / 14;
          p..p([50, -4, x1, m, x2, m], i.isEven ? 0xD9333F : 0xFFF6E6)..arc((x1 + x2) / 2, m, 3.57, 0, .5, 7, i.isEven ? 0xD9333F : 0xFFF6E6);
          p.o((x1 + x2) / 2, m + 2, 7.14, 10, i.isEven ? 0xD9333F : 0xFFF6E6);
        }
        p.p([50, -4, 0, m, -2, h, -2, -4], 0x000000, .07);
        // Trapezista: uma estrela balançando.
        final a = _sn(1) * .7;
        p.at(50, h * .06, () {
          final k = h * .34;
          p..l(-7, 0, -7, k, .6, 0x8A5A3C)..l(7, 0, 7, k, .6, 0x8A5A3C)..r(-9, k, 18, 2, 1, 0xF2C04C)..star(0, k + 8, 7, 0x1F78A8)..d(-2, k + 7, .8, 0xFFFFFF)..d(2, k + 7, .8, 0xFFFFFF)..l(-3, k + 3, -5, k, 1.4, 0x1F78A8)..l(3, k + 3, 5, k, 1.4, 0x1F78A8);
        }, turn: a);
        // Público em arco e picadeiro.
        for (var j = 0; j < 3; j++) {
          for (var i = 0; i < 13; i++) {
            final x = i * 8.4 + (j.isEven ? 0 : 4), y = h * (.62 + j * .035);
            p..d(x, y - math.max(0, _sn(3, i * .8 + j)) * 1.6, 3.4, [0xF7C9A0, 0xB87A54, 0x8A5638, 0xE5A87C][(i * 3 + j) % 4])..r(x - 4, y + 2.6, 8, 9, 3, [0x1F78A8, 0xF2C04C, 0x7FB56A, 0xD9588A, 0x7A5CB8][(i + j * 2) % 5]);
          }
        }
        p..o(50, h * .87, 112, h * .24, 0xB3202F)..o(50, h * .86, 104, h * .21, 0xF7E0B0)..o(50, h * .86, 90, h * .165, 0xE8C080);
        for (var i = 0; i < 14; i++) {
          final v = i * math.pi / 13;
          p.star(50 + math.cos(v) * 54, h * .865 + math.sin(v) * h * .112, 2.4, 0xFFE9A8);
        }
        // Bola, pinos girando e tambor.
        p.at(74, h * .84, () => p..d(0, 0, 9, 0x1F78A8)..star(0, 0, 6, 0xF2C04C), turn: _sn(1) * 1.2);
        p..r(14, h * .82, 20, 13, 1, 0xD9333F)..o(24, h * .82, 20, 6, 0xFFF6E6)..o(24, h * .82 + 13, 20, 6, 0xD9333F);
        for (var i = 0; i < 4; i++) {
          p.l(15.4 + i * 5.7, h * .83, 18 + i * 5.7, h * .82 + 13, .8, 0xF2C04C);
        }
        for (var i = 0; i < 4; i++) {
          final v = (t * 2 + i / 4) * math.pi * 2;
          p.at(50 + math.cos(v) * 12, h * .72 + math.sin(v) * 13, () => p..b([-1.4, 7, -2.8, -1, -1.2, -7, 1.2, -7, 2.8, -1, 1.4, 7], 0xFFF6E6)..r(-2.4, -2, 4.8, 2.4, 0, 0xD9333F), turn: v * 2);
        }
        for (var i = 0; i < 9; i++) {
          p..d(6 + i * 11.0, m + 13 + (i - 4).abs() * -.8, 1.4, 0xFFF3B0, .5 + .5 * _sn(2, i * 1.6));
        }
      });

  // -------------------------------------------------------- Retrô e código

  void _retrowaveScene(Canvas c, Size s) => _art(c, s, [0x140A2E, 0x4A1A6E, 0xF25CA8], (p, h) {
        final y = h * .56;
        for (var i = 0; i < 40; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .36, .5, 0xFFFFFF, .3 + .6 * _sn(2, i * 1.0).abs());
        }
        // Sol em faixas que descem.
        p.glow(50, y - 22, 50, 0xFF77D0, .5);
        p.c.save();
        p.c.clipPath(Path()..addOval(Rect.fromCircle(center: Offset(50, y - 20), radius: 27)));
        p.c.drawRect(Rect.fromLTWH(20, y - 50, 60, 60), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ArtPen.color(0xFFE24A), ArtPen.color(0xFF5FA0)]).createShader(Rect.fromLTWH(20, y - 47, 60, 54)));
        for (var i = 0; i < 7; i++) {
          final k = (i + t * 2) % 7 / 7;
          p.r(20, y - 28 + k * 36, 60, .6 + k * 3.6, 0, 0xA8327E);
        }
        p.c.restore();
        // Montanhas de arame.
        for (final (x, w, k) in [(6.0, 24.0, 22.0), (28.0, 18.0, 13.0), (76.0, 20.0, 15.0), (97.0, 24.0, 25.0)]) {
          p..p([x - w, y, x - w * .3, y - k * .7, x, y - k, x + w * .4, y - k * .6, x + w, y], 0x1C0F3A);
          for (final q in [-.7, -.3, 0.0, .4, .7]) {
            p.l(x, y - k, x + w * q * 1.4, y, .4, 0x4FE3F2, .8);
          }
          p..l(x - w, y, x, y - k, .6, 0x4FE3F2)..l(x, y - k, x + w, y, .6, 0x4FE3F2);
        }
        p.r(0, y, 100, h, 0, 0x140A2E);
        for (var i = -12; i <= 12; i++) {
          p.l(50 + i * 5.0, y, 50 + i * 26.0, h, .5, 0xFF77D0, .8);
        }
        for (var i = 0; i < 12; i++) {
          final k = (i + t * 3 % 1) / 12;
          p.l(0, y + k * k * (h - y), 100, y + k * k * (h - y), .3 + k * .7, 0xFF77D0, .3 + k * .7);
        }
        p..l(0, y, 100, y, .9, 0x4FE3F2)..glow(50, y, 60, 0xFF77D0, .25);
        for (final (x, k, q) in [(8.0, 1.0, 1.0), (93.0, 1.15, -1.0)]) {
          p.at(x, h * .86, () {
            p.k([0, 0, 2, -24, 6, -46], 2.4, 0x0B0520);
            for (var i = 0; i < 7; i++) {
              final a = -math.pi * i / 6 + _sn(1, i * 1.0) * .05;
              p.k([6, -46, 6 + math.cos(a) * 10, -49 + math.sin(a) * 9, 6 + math.cos(a) * 19, -40 + math.sin(a) * 9], 2.6, 0x0B0520);
            }
          }, s: k, sx: q);
        }
      });

  void _polaroidScene(Canvas c, Size s) => _art(c, s, [0xFAF6EE, 0xF5EBDA, 0xEBD9C2], (p, h) {
        p..glow(-4, h * .18, 60, 0xF7A85C, .45)..glow(104, h * .7, 60, 0xE87A6E, .35)..glow(80, 0, 40, 0xF7D98C, .5);
        void art(int kind) {
          p.c.save();
          p.c.clipRect(const Rect.fromLTRB(-11, -14, 11, 8));
          switch (kind) {
            case 0:
              p..r(-11, -14, 22, 22, 0, 0xF7B58C)..d(3, -4, 5, 0xFFF1C4)..r(-11, 0, 22, 9, 0, 0x4FA3A5)..l(-3, 3, 7, 3, .7, 0xFFF1C4);
            case 1:
              p..r(-11, -14, 22, 22, 0, 0xA8D4EC)..p([-13, 8, -3, -9, 4, 1, 8, -5, 15, 8], 0x5F8F7A)..p([-5, -5.6, -3, -9, -.6, -5.4, -3, -4], 0xFFFFFF);
            case 2:
              p..r(-11, -14, 22, 22, 0, 0xF2D9C4)..d(0, 0, 6, 0xC98A4C)..p([-6, -3, -5, -10, -1, -5.6], 0xC98A4C)..p([6, -3, 5, -10, 1, -5.6], 0xC98A4C)..d(-2.2, -.6, .8, 0x34302B)..d(2.2, -.6, .8, 0x34302B)..d(0, 1.6, .7, 0x34302B);
            case 3:
              p..r(-11, -14, 22, 22, 0, 0x2F3A5C)..d(5, -8, 3, 0xF7F0D0);
              for (var i = 0; i < 5; i++) {
                p.r(-11 + i * 4.6, -2 - _r(i, 1) * 6, 4, 14, 0, 0x4A5A86);
              }
            case 4:
              p..r(-11, -14, 22, 22, 0, 0xD8E8C4)..l(0, 8, 0, -2, 1, 0x5F8F4A);
              for (var i = 0; i < 6; i++) {
                p.d(math.cos(i * 1.047) * 3.6, -5 + math.sin(i * 1.047) * 3.6, 2.3, 0xE87A8E);
              }
              p.d(0, -5, 2, 0xF7D04C);
            default:
              p..r(-11, -14, 22, 22, 0, 0xF7E6A8)..r(-4, -3, 8, 8, 1, 0xB4553C)..arc(4, 1, 2, -.25, .5, 1.2, 0xB4553C)..k([-1, -5, 0, -8, -1, -11], .8, 0xFFFFFF)..k([2, -5, 3, -8, 2, -11], .8, 0xFFFFFF);
          }
          p.c.restore();
        }

        for (var row = 0; row < 3; row++) {
          final y = h * (.08 + row * .31);
          final sag = 9.0 - row;
          double rope(double x) => y + math.sin(x / 100 * math.pi) * sag;
          p.k([-4, y, 25, rope(25) + 1, 50, rope(50) + 1.4, 75, rope(75) + 1, 104, y], .6, 0x9C7A54);
          for (var i = 0; i < 8; i++) {
            final x = (i + .5) * 12.5;
            p..glow(x, rope(x) + 2.4, 5, 0xFFD27A, .5 + .4 * _sn(2, i * 1.6 + row))..d(x, rope(x) + 2.2, 1, 0xFFF1C4);
          }
          for (var i = 0; i < 3; i++) {
            final x = 18 + i * 32.0 + (row.isOdd ? -3 : 2);
            p.at(x, rope(x), () {
              p..r(-12.6 + 1, 3 + 1.4, 27.2, 33, .8, 0x34302B, .18)..r(-13.6, 3, 27.2, 33, .8, 0xFFFFFF);
              p.at(0, 20, () => art((i + row * 3) % 6), s: 1.06);
              p..r(-1.6, -1, 3.2, 7, .6, 0xC98B5E)..l(-7, 32.4, 6 - (i + row) % 3 * 2, 32, .6, 0x95502C, .7);
            }, turn: _sn(1, i * 1.3 + row) * .05 + (i - 1) * .03);
          }
        }
      });

  void _typewriterScene(Canvas c, Size s) => _art(c, s, [0xE8E0CC, 0xD8CCB0, 0xB8A888], (p, h) {
        // Papel com as linhas saindo.
        final top = h * .06, y = h * .5, n = (t * 90).floor();
        p..r(13, top + 2, 74, y, 0, 0x2B2620, .2)..r(12, top, 74, y, 0, 0xFFFDF4);
        for (var j = 0; j < 9; j++) {
          var x = 19.0;
          for (var i = 0; i < 12; i++) {
            final w = 2 + _r(i + j * 12, 3) * 6;
            if (x + w > 80 || (j == 8 && i > n / 9)) break;
            final z = top + 8 + j * (y - top - 16) / 8.6;
            p.r(x, z, w, 1.4, .3, j == 3 && i > 2 && i < 6 ? 0xB4352E : 0x2B2620, .55);
            x += w + 1.8;
          }
        }
        p..r(14, y - 13, 70, 8, 0, 0x8C2F28, .16);
        // Cilindro, carro e alavanca.
        final slide = (n % 9 - 4) * .8;
        p.at(slide, 0, () => p..r(2, y - 8, 96, 10, 4, 0x2E2A28)..r(2, y - 7, 96, 2.4, 1, 0x5A5450)..r(-4, y - 9, 8, 12, 3, 0x4A6B62)..r(96, y - 9, 8, 12, 3, 0x4A6B62)..k([3, y - 8, -1, y - 15, 5, y - 19], 1.6, 0xC8C4BA));
        p..b([6, y + 3, 24, y - 2, 76, y - 2, 94, y + 3, 100, h * .7, 104, h + 4, -4, h + 4, 0, h * .7], 0x4A6B62)..b([22, y + 5, 78, y + 5, 86, h * .63, 14, h * .63], 0x33302C);
        // Hastes em leque: uma sobe para bater.
        for (var i = 0; i < 15; i++) {
          final a = (i - 7) * .13, hit = n % 15 == i;
          p.l(50 + math.sin(a) * 34, h * .63 - math.cos(a) * 3, 50 + (hit ? 0 : math.sin(a) * 18), hit ? y - 5 : h * .63 - math.cos(a) * 14, .9, hit ? 0xF2EBD8 : 0xB8B4AA);
        }
        p..r(24, y + 2, 14, 7, 3, 0x1C1A18)..r(62, y + 2, 14, 7, 3, 0x1C1A18)..d(30, y + 5, 2.4, 0x8C2F28)..d(70, y + 5, 2.4, 0x8C2F28);
        // Teclas redondas.
        final gap = (h * .97 - h * .7) / 4;
        for (var j = 0; j < 4; j++) {
          final count = 9 - (j == 3 ? 0 : 0);
          for (var i = 0; i < (j == 3 ? 1 : count); i++) {
            final x = j == 3 ? 50.0 : 9 + i * 10.0 + j * 1.6, z = h * .72 + j * gap, down = j < 3 && n * 7 % 27 == i + j * 9 ? 1.6 : 0.0;
            if (j == 3) {
              p..r(22, z + 1.4, 56, 7, 3.5, 0x1C1A18)..r(22, z, 56, 7, 3.5, 0xF2EBD8);
            } else {
              p..d(x, z + 2, 4.6, 0x1C1A18)..d(x, z + down, 4.4, 0xC8C4BA)..d(x, z + down, 3.7, 0x2B2620)..l(x - 1.3, z + down + (i % 3 - 1) * .8, x + 1.3, z + down - (i % 3 - 1) * .8, .7, 0xF7F3E6)..l(x, z + down - 1.4, x, z + down + 1.4, .7, 0xF7F3E6, i.isEven ? 1 : 0);
            }
          }
        }
      });

  void _floorPlanScene(Canvas c, Size s) => _art(c, s, [0x1A4A8C, 0x143E78, 0x0F3062], (p, h) {
        for (var i = 0; i <= 25; i++) {
          p.l(i * 4.0, 0, i * 4.0, h, i % 5 == 0 ? .3 : .12, 0xBFE0FF, .4);
        }
        for (var i = 0; i * 4 < h; i++) {
          p.l(0, i * 4.0, 100, i * 4.0, i % 5 == 0 ? .3 : .12, 0xBFE0FF, .4);
        }
        // Tudo se traça sozinho e depois volta.
        final k = ((1 - math.cos(t * SkinScenePainter._tau)) / 2 * 1.3).clamp(0.0, 1.0);
        void trace(List<double> xy, double w, [int hex = 0xF4F9FF]) {
          final path = Path()..moveTo(xy[0], xy[1]);
          for (var i = 2; i < xy.length; i += 2) {
            path.lineTo(xy[i], xy[i + 1]);
          }
          for (final m in path.computeMetrics()) {
            p.c.drawPath(m.extractPath(0, m.length * (.25 + .75 * k)), _stroke(ArtPen.color(hex), w));
          }
        }

        final y = h * .4;
        // Fachada.
        trace([14, y, 14, y - 32, 50, y - 54, 86, y - 32, 86, y, 14, y], 1);
        trace([8, y - 28, 50, y - 54, 92, y - 28], 1);
        trace([43, y, 43, y - 18, 57, y - 18, 57, y], .8);
        for (final x in [21.0, 65.0]) {
          trace([x, y - 9, x, y - 22, x + 14, y - 22, x + 14, y - 9, x, y - 9], .7);
          trace([x + 7, y - 22, x + 7, y - 9, x + 7, y - 15.5, x, y - 15.5, x + 14, y - 15.5], .4);
        }
        trace([68, y - 43, 68, y - 54, 75, y - 54, 75, y - 39], .8);
        p..arc(50, y - 36, 5, 0, k, .8, 0xF4F9FF)..arc(43, y, 14, -.25 * k, .25 * k, .4, 0xFFD98A);
        // Cotas.
        for (final (x1, y1, x2, y2) in [(14.0, y + 7, 86.0, y + 7), (94.0, y, 94.0, y - 32)]) {
          p..l(x1, y1, x2, y2, .4, 0xFFD98A);
          final v = x1 == x2;
          for (final (x, z) in [(x1, y1), (x2, y2)]) {
            p.l(x - (v ? 1.6 : 0), z - (v ? 0 : 1.6), x + (v ? 1.6 : 0), z + (v ? 0 : 1.6), .7, 0xFFD98A);
          }
        }
        // Planta baixa.
        final z = h * .56, q = h * .3;
        trace([12, z, 88, z, 88, z + q, 12, z + q, 12, z], 1.6);
        trace([48, z, 48, z + q * .3, 48, z + q * .3], 1.2);
        trace([48, z + q * .55, 48, z + q], 1.2);
        trace([48, z + q * .55, 72, z + q * .55], 1.2);
        p..arc(48, z + q * .55, q * .25, -.25, .25 * k, .4, 0xFFD98A)..arc(88, z + q * .55, 16, .25, .25 * k, .4, 0xFFD98A);
        p.c
          ..drawRect(Rect.fromLTWH(18, z + 6, 18, 12), _stroke(ArtPen.color(0x9FD4FF), .5))
          ..drawRect(Rect.fromLTWH(60, z + q - 14, 20, 9), _stroke(ArtPen.color(0x9FD4FF), .5));
        p..ring(68, z + 11, 5.4, .5, 0x9FD4FF)..ring(26, z + q - 10, 4, .5, 0x9FD4FF);
        // Carimbo e compasso girando.
        p.c.drawRect(Rect.fromLTWH(58, h * .91, 38, h * .07), _stroke(ArtPen.color(0xF4F9FF), .5));
        for (var i = 1; i < 3; i++) {
          p.l(58, h * (.91 + i * .023), 96, h * (.91 + i * .023), .3, 0xF4F9FF);
        }
        p.at(24, h * .935, () => p..ring(0, 0, 9, .5, 0xFFD98A)..l(0, 0, 9, 0, .6, 0xF4F9FF)..l(0, 0, 4, -13, .8, 0xF4F9FF)..l(4, -13, 9, 0, .8, 0xF4F9FF)..d(4, -13, 1.4, 0xFFD98A), turn: t * SkinScenePainter._tau);
      });

  // -------------------------------------------------------------- Simples

  void _woodScene(Canvas c, Size s) => _art(c, s, [0xEBD2AC, 0xE6CAA0, 0xDDBD8E], (p, h) {
        for (var i = 0; i < 5; i++) {
          final x = i * 20.0;
          p.r(x, 0, 19.6, h, 0, [0xE8CDA4, 0xDDBB8C, 0xEBD4B0, 0xD9B482, 0xE4C698][i]);
          final knot = h * (.15 + _r(i, 1) * .7), kx = x + 7 + _r(i, 2) * 6;
          for (var j = 0; j < 7; j++) {
            final gx = x + 1.6 + j * 2.8, bend = (gx < kx ? -1 : 1) * 3.2;
            p.k([for (var q = 0; q <= 12; q++) ...[
              gx + math.sin(q * .9 + i * 2 + j * .4) * .5 + bend * math.exp(-math.pow((h * q / 12 - knot) / 13, 2)) * (1 - (gx - kx).abs() / 16),
              h * q / 12,
            ]], .45, 0x9C6A3C, .42);
          }
          if (i.isEven) {
            for (final (r, a) in [(4.2, .35), (2.9, .5), (1.5, .8)]) {
              p.o(kx, knot, r * 1.3, r * 2, 0x8A5830, a);
            }
          }
          p..r(x + 19.4, 0, .8, h, 0, 0x7A4E2C, .7)..d(x + 3, 6, .8, 0x7A5A44)..d(x + 16, 6, .8, 0x7A5A44)..d(x + 3, h - 6, .8, 0x7A5A44)..d(x + 16, h - 6, .8, 0x7A5A44);
        }
        // Luz da janela passando e serragem no ar.
        final x = 20 + _sn(1) * 14;
        p..p([x, 0, x + 20, 0, x + 60, h, x + 34, h], 0xFFFFFF, .16)..p([x + 26, 0, x + 34, 0, x + 76, h, x + 66, h], 0xFFFFFF, .12);
        for (var i = 0; i < 22; i++) {
          final k = _go(i);
          p.d(_r(i, 3) * 100 + _sn(1, i * 1.0) * 3, k * h, .5 + _r(i, 4) * .5, 0xFFF6E0, math.sin(k * 3.14) * .9);
        }
        p.at(80, h * .93, () => p..k([-9, 0, -10, -8, 0, -9, 7, -3, 3, 4, -4, 3, -5, -2, 0, -4], 2.6, 0xC98A54)..k([-9, 0, -10, -8, 0, -9, 7, -3, 3, 4, -4, 3], .6, 0xF7E0B8), turn: _sn(1) * .1);
      });

  void _tilesScene(Canvas c, Size s) => _art(c, s, [0xF6FAFD, 0xEEF5FB, 0xE1ECF6], (p, h) {
        const blue = 0x1F4E9E, sky = 0x7FA8DC, sun = 0xE0A83A;
        final rows = (h / 25).ceil();
        for (var j = 0; j < rows; j++) {
          for (var i = 0; i < 4; i++) {
            final x = i * 25.0 + 12.5, y = j * 25.0 + 12.5, kind = (i + j * 2) % 3;
            p..r(x - 12.1, y - 12.1, 24.2, 24.2, .8, 0xFFFFFF)..r(x - 12.1, y + 10.6, 24.2, 1.5, .6, 0xD0DEEC);
            p.at(x, y, () {
              for (var q = 0; q < 4; q++) {
                p.arc(-12, -12, 6.4, 0, .25, 1.3, blue);
                p.arc(-12, -12, 3.4, 0, .25, 1, sun);
                switch (kind) {
                  case 0:
                    p..b([0, -1.4, -3.4, -5, 0, -10, 3.4, -5], blue)..b([0, -3, -1.4, -5.4, 0, -8, 1.4, -5.4], 0xFFFFFF)..k([-2, -2, -5, -4, -7.4, -2.6], .8, sky);
                  case 1:
                    p..k([0, -2, 4, -5, 2, -9, -2, -8, -1.4, -6], 1.1, blue)..d(5.6, -5.6, 1.1, sun)..l(3, -3, 6.4, -6.4, .5, sky);
                  default:
                    p..p([0, -10, 2, -3, 0, 0, -2, -3], blue)..p([6, -6, 1.6, -2.6, 0, 0], sky)..p([6, -6, 2.6, -1.6, 0, 0], blue);
                }
                p.c.rotate(math.pi / 2);
              }
              p..d(0, 0, 2.2, sun)..d(0, 0, 1, 0xFFFFFF);
            }, turn: kind == 1 && (j * 4 + i) % 5 == (t * 5).floor() ? (1 - math.cos((t * 5 % 1) * math.pi)) * math.pi / 4 : 0);
          }
        }
        // Reflexo do esmalte correndo.
        final x = t * 260 - 80;
        p..p([x, 0, x + 14, 0, x - 26, h, x - 40, h], 0xFFFFFF, .4)..p([x + 18, 0, x + 22, 0, x - 18, h, x - 22, h], 0xFFFFFF, .4);
      });

  // Breu: o fundo é preto puro (pixel apagado); só uns fios de luz respiram.
  void _pitchScene(Canvas c, Size s) => _art(c, s, [0x000000, 0x000000], (p, h) {
        for (var i = 0; i < 5; i++) {
          final y = h * (.62 + i * .06);
          p.k([for (var x = -10.0; x <= 110; x += 10) ...[x, y + _sn(1, x * .05 + i * .7) * (5 + i * 1.4)]], .35, 0xA9B4FF, .1 + i * .05);
        }
        for (var i = 0; i < 14; i++) {
          p.d(_r(i, 1) * 100, _r(i, 2) * h * .6, .35, 0xA9B4FF, .15 + .45 * _sn(1, i * 1.7).abs());
        }
      });
}
