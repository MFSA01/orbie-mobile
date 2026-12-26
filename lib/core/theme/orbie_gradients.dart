import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'orbie_colors.dart';

/// Memutar gradient seperti `linear-gradient(<sudut>deg, …)` di CSS.
/// Dipakai dengan arah bawaan [LinearGradient], dari kiri ke kanan.
class CssAngle extends GradientTransform {
  const CssAngle(this.degrees);

  final double degrees;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.isEmpty) return Matrix4.identity();
    final angle = degrees * math.pi / 180;
    final length =
        (bounds.width * math.sin(angle)).abs() +
        (bounds.height * math.cos(angle)).abs();
    final scale = length / bounds.width;
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..rotateZ(angle - math.pi / 2)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }

  @override
  bool operator ==(Object other) =>
      other is CssAngle && other.degrees == degrees;

  @override
  int get hashCode => degrees.hashCode;
}

const _down = Alignment.topCenter;
const _bottom = Alignment.bottomCenter;

/// Semua gradient bernama dari desain.
abstract final class OrbieGradients {
  // Teks
  static const title = LinearGradient(
    colors: [
      OrbieColors.ink,
      OrbieColors.blue,
      Color(0xFF9C76FF),
      Color(0xFFF25AA6),
    ],
    stops: [0.08, 0.52, 0.78, 1],
    transform: CssAngle(95),
  );
  static const nightTitle = LinearGradient(
    colors: [
      OrbieColors.paper,
      OrbieColors.cyan,
      OrbieColors.lilac,
      OrbieColors.pinkLine,
    ],
    stops: [0.1, 0.45, 0.75, 1],
    transform: CssAngle(95),
  );
  static const nightDigit = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [
      OrbieColors.paper,
      OrbieColors.cyan,
      OrbieColors.lilac,
      OrbieColors.pinkLine,
    ],
    stops: [0, 0.4, 0.7, 1],
  );
  static const stepNumber = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFC6D0E4), Color(0xFF8390AD)],
  );

  // Tombol
  static const pink = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFFFA3D0), Color(0xFFFF7FBE), Color(0xFFFF69B2)],
    stops: [0, 0.46, 1],
  );
  static const pinkPressed = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFF29BC6), Color(0xFFF279B5), Color(0xFFF264A9)],
    stops: [0, 0.46, 1],
  );
  static const blue = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFF6577FF), Color(0xFF4A5BFF), OrbieColors.blueDeep],
    stops: [0, 0.6, 1],
  );
  static const bluePressed = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFF5D6DEB), Color(0xFF4454EB), Color(0xFF3F4CD4)],
    stops: [0, 0.6, 1],
  );
  static const outline = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [OrbieColors.paper, Color(0xFFEEF1FB)],
  );
  static const outlinePressed = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [OrbieColors.outlinePressed, OrbieColors.outlinePressed],
  );
  static const pinkRound = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFFFA3D0), Color(0xFFFF69B2)],
  );
  static const pinkRoundPressed = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFF29BC6), Color(0xFFF264A9)],
  );

  // Pilihan
  static const badge = LinearGradient(
    colors: [OrbieColors.softPink, Color(0xFFE7D9FF), Color(0xFFD8F3F8)],
    stops: [0, 0.52, 1],
    transform: CssAngle(135),
  );
  static const track = LinearGradient(
    colors: [OrbieColors.softPink, Color(0xFFE7D9FF), Color(0xFFD8F3F8)],
    stops: [0, 0.52, 1],
  );
  static const chip = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [OrbieColors.paper, Color(0xFFF1F3FC)],
  );
  static const chipActive = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFF6577FF), OrbieColors.blueDeep],
  );
  static const switchOn = LinearGradient(
    colors: [OrbieColors.blue, OrbieColors.violet],
  );
  static const switchOff = LinearGradient(
    colors: [OrbieColors.placeholder, OrbieColors.placeholder],
  );

  // Navigasi bawah
  static const navBar = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [OrbieColors.paper, Color(0xFFFBF7FF)],
  );
  static const navLine = LinearGradient(
    colors: [OrbieColors.pinkLine, OrbieColors.lilac, OrbieColors.cyan],
  );
  static const navActive = LinearGradient(
    colors: [Color(0xFFFFC9E2), Color(0xFFE1D5FF)],
    transform: CssAngle(135),
  );

  // Kartu
  static const productArt = LinearGradient(
    colors: [Color(0xFFFFE0EF), Color(0xFFF1EAFF), Color(0xFFD6F4FA)],
    stops: [0, 0.52, 1],
    transform: CssAngle(155),
  );

  /// Alas komponen di Racik: pink kiri atas, lilac kanan bawah.
  static const componentArt = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [OrbieColors.softPink, OrbieColors.frost, Color(0xFFE4DBFF)],
    stops: [0.05, 0.5, 0.95],
  );
  static const caret = LinearGradient(
    colors: [Color(0xFFE1D5FF), Color(0xFFC9F3F8)],
    transform: CssAngle(135),
  );
  static const notice = LinearGradient(
    colors: [OrbieColors.warning, Color(0xFFFFE9F1)],
  );
  static const meter = LinearGradient(
    colors: [Color(0xFFFF8AC6), OrbieColors.lilac],
  );
  static const nightFrame = LinearGradient(
    colors: [
      OrbieColors.cyan,
      Color(0xFFD4DEEE),
      OrbieColors.lilac,
      OrbieColors.pink,
    ],
    stops: [0, 0.28, 0.58, 1],
    transform: CssAngle(135),
  );
  static const chromeFrame = LinearGradient(
    colors: [
      OrbieColors.paper,
      Color(0xFFD7DEE9),
      Color(0xFF8B98B2),
      Color(0xFFF8FAFC),
      Color(0xFFAAB6C8),
      OrbieColors.paper,
      Color(0xFF7C8AA6),
    ],
    stops: [0, 0.16, 0.34, 0.5, 0.68, 0.84, 1],
    transform: CssAngle(135),
  );

  /// Kotak ilustrasi "Cara meracik": base, rantai, lalu charm.
  static const steps = [
    LinearGradient(
      colors: [Color(0xFFFFD0E6), Color(0xFFFFF0F7)],
      transform: CssAngle(145),
    ),
    LinearGradient(
      colors: [Color(0xFFC5F2F8), Color(0xFFEFFBFD)],
      transform: CssAngle(145),
    ),
    LinearGradient(
      colors: [Color(0xFFD9CDFF), Color(0xFFF4F0FF)],
      transform: CssAngle(145),
    ),
  ];

  // Beranda
  static const windowBar = LinearGradient(
    colors: [Color(0xFFFFB9D9), Color(0xFFD5C6FF), Color(0xFFBDEFF7)],
    stops: [0, 0.52, 1],
    transform: CssAngle(135),
  );
  static const stickerPink = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFFFB3D7), Color(0xFFFF7FBE)],
  );
  static const stickerLilac = LinearGradient(
    begin: _down,
    end: _bottom,
    colors: [Color(0xFFDCD0FF), OrbieColors.lilac],
  );
  static const ribbon = LinearGradient(
    colors: [
      Color(0xFFFFD6E8),
      Color(0xFFE7D9FF),
      Color(0xFFD8F3F8),
      Color(0xFFFFE9C9),
    ],
    stops: [0, 0.38, 0.7, 1],
  );

  /// Lembar belakang folder di Koleksi, bergiliran, beserta warna garisnya.
  static const folders = [
    (
      LinearGradient(
        begin: _down,
        end: _bottom,
        colors: [Color(0xFFD9CEFF), Color(0xFFC4B3FF)],
      ),
      Color(0xFFB7A5F5),
    ),
    (
      LinearGradient(
        begin: _down,
        end: _bottom,
        colors: [Color(0xFFB9F1F8), OrbieColors.cyan],
      ),
      Color(0xFF7FD3E2),
    ),
    (
      LinearGradient(
        begin: _down,
        end: _bottom,
        colors: [Color(0xFFFFC9E2), OrbieColors.pinkLine],
      ),
      Color(0xFFF59BC7),
    ),
  ];
}

/// Bayangan dengan angka blur CSS. Flutter memakai rumus sigma yang berbeda.
BoxShadow _css(double y, double blur, double spread, Color color) => BoxShadow(
  color: color,
  offset: Offset(0, y),
  blurRadius: math.max(0, (blur / 2 - 0.5) / 0.57735),
  spreadRadius: spread,
);

abstract final class OrbieShadows {
  static final stage = [_css(12, 24, -16, const Color(0x735263FF))];
  static final night = [_css(18, 30, -18, const Color(0xB325243A))];
  static final nightLarge = [_css(22, 36, -20, const Color(0xB325243A))];
  static final window = [_css(18, 32, -20, const Color(0x8C5263FF))];
  static final sticker = [_css(6, 12, -4, const Color(0x5925243A))];
  static final pink = [_css(10, 18, -8, const Color(0xBFFF5AAA))];
  static final blue = [_css(10, 18, -8, const Color(0xCC5263FF))];
  static final outline = [_css(6, 12, -8, const Color(0x4D25243A))];
  static final chip = [_css(8, 14, -8, const Color(0xCC5263FF))];
  static final tab = [_css(4, 10, -4, const Color(0x735263FF))];
  static final round = [_css(4, 10, -6, const Color(0x5925243A))];
  static final nav = [_css(-10, 24, -14, const Color(0x595263FF))];
  static final navCircle = [_css(8, 16, -4, const Color(0x99FF5AAA))];
  static final panel = [_css(-12, 24, -18, const Color(0x805263FF))];
  static final selected = [_css(8, 14, -10, const Color(0xCCFF5AAA))];
  static final plus = [_css(8, 14, -8, const Color(0xCCFF5AAA))];
  static final meter = [_css(3, 8, -3, const Color(0xB3FF5AAA))];
}
