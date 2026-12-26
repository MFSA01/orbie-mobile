import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../domain/entities/catalog_product.dart';
import 'svg_path.dart';

enum ArtFill { none, body, glass }

/// Satu bentuk di ilustrasi: garis bergradien dengan isi opsional.
class ArtShape {
  const ArtShape(
    this.path,
    this.width, {
    this.fill = ArtFill.none,
    this.highlight = false,
    this.flat = false,
  });

  final Path path;
  final double width;
  final ArtFill fill;
  final bool highlight;
  final bool flat;
}

/// Jarak antarmata rantai. Satu mata rantai adalah satu slot.
const linkPitch = 23.0;

ArtShape _p(
  String d,
  double w, {
  ArtFill fill = ArtFill.none,
  bool highlight = false,
  bool flat = false,
}) =>
    ArtShape(parseSvgPath(d), w, fill: fill, highlight: highlight, flat: flat);

ArtShape _o(
  double x,
  double y,
  double r,
  double w, [
  ArtFill fill = ArtFill.none,
]) => ArtShape(
  Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
  w,
  fill: fill,
);

/// Bentuk per ID produk di kanvas 120 × 120. Ini aset gambar, bukan data katalog.
final Map<String, List<ArtShape>> _shapes = {
  'base-01-star-ring': [
    _o(60, 18, 7, 4),
    _p(
      'M60 30 L69 52 L93 54 L75 70 L81 94 L60 81 L39 94 L45 70 L27 54 L51 52 Z',
      6,
      fill: ArtFill.body,
    ),
    _p('M48 55 L57 52', 3, highlight: true),
  ],
  'base-02-round-spring-ring': [
    _p('M60 30 V21', 5, flat: true),
    _o(60, 65, 34, 8),
    _p('M84 41 L96 29', 7),
    _o(97, 28, 4, 3, ArtFill.glass),
    _p('M43 48 C49 39 58 36 68 39', 3, highlight: true),
  ],
  'base-03-heart-carabiner': [
    _p(
      'M60 98 C36 80 20 62 20 43 C20 29 31 20 43 20 C51 20 57 25 60 32 C63 25 69 20 77 20 C89 20 100 29 100 43 C100 62 84 80 60 98 Z',
      7,
      fill: ArtFill.body,
    ),
    _o(60, 22, 5, 3, ArtFill.glass),
    _p('M38 45 C44 36 52 34 60 40', 3, highlight: true),
  ],
  'base-04-lobster-clasp': [
    _p('M52 28 L52 16', 5),
    _o(52, 13, 6, 4),
    _p(
      'M52 28 C33 30 24 42 27 60 C31 80 48 96 66 93 C84 90 94 70 86 52 C80 39 68 33 58 39 L58 61',
      7,
      fill: ArtFill.body,
    ),
    _p('M64 68 L76 80', 4),
    _p('M39 58 C43 49 51 46 59 48', 3, highlight: true),
  ],
  'connector-01-jump-ring-10mm': [
    _o(60, 60, 34, 8),
    _p('M43 38 C48 34 54 32 60 32', 3, highlight: true),
  ],
  'connector-01-jump-ring-6mm': [
    _o(60, 60, 26, 6),
    _p('M47 41 C51 38 55 37 60 37', 2.5, highlight: true),
  ],
  'charm-01-double-starburst': [
    _o(52, 22, 5, 3, ArtFill.glass),
    _p(
      'M52 28 L59 49 L80 56 L59 63 L52 84 L45 63 L24 56 L45 49 Z',
      5,
      fill: ArtFill.body,
    ),
    _p(
      'M82 72 L86 83 L97 87 L86 91 L82 102 L78 91 L67 87 L78 83 Z',
      4,
      fill: ArtFill.body,
    ),
  ],
  'charm-02-crescent-moon-star': [
    _o(58, 20, 5, 3, ArtFill.glass),
    _p('M78 28 A36 36 0 1 0 78 92 A28 28 0 1 1 78 28 Z', 6, fill: ArtFill.body),
    _p(
      'M90 24 L93 31 L100 34 L93 37 L90 44 L87 37 L80 34 L87 31 Z',
      3,
      fill: ArtFill.glass,
    ),
  ],
  'charm-03-mini-star': [
    _o(60, 24, 5, 3, ArtFill.glass),
    _p(
      'M60 31 L68 50 L89 52 L73 66 L78 87 L60 76 L42 87 L47 66 L31 52 L52 50 Z',
      6,
      fill: ArtFill.body,
    ),
    _p('M52 55 L59 52', 3, highlight: true),
  ],
  'charm-lichera-letter-k': [
    _o(60, 20, 5, 3, ArtFill.glass),
    _p('M43 28 L43 94', 10),
    _p('M80 30 L47 59', 9),
    _p('M57 54 L82 94', 9),
  ],
  'charm-lichera-letter-o': [
    _o(60, 20, 5, 3, ArtFill.glass),
    _o(60, 61, 28, 12),
  ],
  'charm-lichera-letter-f': [
    _o(60, 20, 5, 3, ArtFill.glass),
    _p('M45 94 L45 28 L84 28', 10),
    _p('M45 58 L74 58', 9),
  ],
};

/// Gambar netral untuk produk yang belum punya ilustrasi.
final _unknown = [_o(60, 60, 30, 6, ArtFill.body)];

/// Titik gantung charm dan titik bawah base di kanvas 120.
Offset hangPoint(String productId) => switch (productId) {
  'charm-01-double-starburst' => const Offset(52, 22),
  'charm-02-crescent-moon-star' => const Offset(58, 20),
  'charm-03-mini-star' => const Offset(60, 24),
  'charm-lichera-letter-k' => const Offset(60, 20),
  'charm-lichera-letter-o' => const Offset(60, 20),
  'charm-lichera-letter-f' => const Offset(60, 20),
  _ => const Offset(60, 30),
};

double baseBottom(String productId) => switch (productId) {
  'base-01-star-ring' => 81,
  'base-02-round-spring-ring' => 99,
  'base-03-heart-carabiner' => 98,
  'base-04-lobster-clasp' => 96,
  _ => 90,
};

/// Mata rantai mulai dari titik ([x], [y]) ke bawah.
List<ArtShape> chainShapes(
  CatalogProduct p,
  double x,
  double y, {
  double pitch = linkPitch,
}) {
  if (p.id == 'chain-02-plastic-oval') {
    // Delapan anchor = empat mata rantai, masing-masing punya sisi kiri/kanan.
    final links = (p.slotCount / 2).ceil();
    return [
      for (var i = 0; i < links; i++)
        _link(p, i, Offset(x, y + pitch * (2 * i + 1))),
    ];
  }
  return [
    for (var i = 0; i < p.slotCount; i++)
      _link(p, i, Offset(x, y + pitch * (i + 0.5))),
  ];
}

ArtShape _link(CatalogProduct p, int i, Offset center) {
  final upright = i.isEven;
  if (p.id == 'chain-02-plastic-oval') {
    final size = upright ? const Size(32, 38) : const Size(54, 25);
    final rect = Rect.fromCenter(
      center: center,
      width: size.width,
      height: size.height,
    );
    return ArtShape(
      Path()..addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2)),
      ),
      6.5,
    );
  }
  return ArtShape(
    Path()..addOval(
      Rect.fromCenter(
        center: center,
        width: upright ? 17 : 28,
        height: upright ? 29 : 16,
      ),
    ),
    4.6,
  );
}

List<ArtShape> productShapes(CatalogProduct p) => p.role == ProductRole.chain
    ? chainShapes(p, 0, 0)
    : _shapes[p.id] ?? _unknown;

/// Mencampur [c] ke abu-abu [to] (0 hitam, 255 putih) sebanyak [k].
Color mixTone(Color c, int to, double k) =>
    Color.lerp(c, Color.fromARGB(255, to, to, to), k)!;

void paintShapes(
  Canvas canvas,
  List<ArtShape> shapes,
  Color color, {
  bool selected = false,
  double widthScale = 1,
}) {
  Paint line(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  if (selected) {
    for (final s in shapes.where((s) => !s.highlight)) {
      canvas.drawPath(
        s.path,
        line(s.width * widthScale + 6)..color = OrbieColors.blue,
      );
    }
  }
  // Warna hampir putih dibuat lebih gelap supaya terlihat di latar putih.
  final pale = color.g * 255 > 236;
  final metal = LinearGradient(
    begin: const Alignment(-0.8, -1),
    end: const Alignment(0.8, 1),
    stops: const [0, 0.34, 0.7, 1],
    colors: [
      pale ? mixTone(color, 60, 0.12) : mixTone(color, 255, 0.55),
      pale ? mixTone(color, 60, 0.26) : color,
      mixTone(color, 20, pale ? 0.46 : 0.36),
      mixTone(color, 255, 0.4),
    ],
  );
  final body = LinearGradient(
    begin: const Alignment(-0.6, -1),
    end: const Alignment(0.6, 1),
    colors: [mixTone(color, 255, 0.72), mixTone(color, 255, 0.18)],
  );
  for (final s in shapes) {
    final bounds = s.path.getBounds();
    if (s.fill != ArtFill.none) {
      final fill = Paint();
      if (s.fill == ArtFill.glass) {
        fill.color = OrbieColors.paper;
      } else {
        fill.shader = body.createShader(bounds);
      }
      canvas.drawPath(s.path, fill);
    }
    final stroke = line(s.width * widthScale);
    if (s.highlight) {
      stroke.color = OrbieColors.paper.withValues(alpha: 0.7);
    } else if (s.flat) {
      stroke.color = color;
    } else {
      stroke.shader = metal.createShader(bounds);
    }
    canvas.drawPath(s.path, stroke);
  }
}

/// Satu komponen saja, untuk kartu, avatar, dan detail.
class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.product,
    this.colorId,
    this.size = 64,
  });

  final CatalogProduct product;
  final String? colorId;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _ProductPainter(
        product,
        Color(product.colorOrDefault(colorId).argb),
      ),
    ),
  );
}

class _ProductPainter extends CustomPainter {
  const _ProductPainter(this.product, this.color);

  final CatalogProduct product;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (product.role == ProductRole.chain) {
      final length = product.slotCount * linkPitch;
      canvas.scale(size.width / (length + 12));
      canvas.translate(length / 2 + 6, 6);
    } else {
      canvas.scale(size.width / 120);
    }
    paintShapes(canvas, productShapes(product), color);
  }

  @override
  bool shouldRepaint(_ProductPainter old) =>
      old.product.id != product.id || old.color != color;
}
