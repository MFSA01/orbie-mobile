import 'package:flutter/widgets.dart';

import 'svg_path.dart';

/// Ikon garis. Delapan pertama dari Phosphor (MIT, kanvas 256), sisanya dari Framer (kanvas 24).
enum OrbieIcons {
  house(
    'M104,216V152h48v64h64V120a8,8,0,0,0-2.34-5.66l-80-80a8,8,0,0,0-11.32,0l-80,80A8,8,0,0,0,40,120v96Z',
    256,
  ),
  squaresFour(
    'M56 48h48a8 8 0 0 1 8 8v48a8 8 0 0 1-8 8H56a8 8 0 0 1-8-8V56a8 8 0 0 1 8-8zM152 48h48a8 8 0 0 1 8 8v48a8 8 0 0 1-8 8h-48a8 8 0 0 1-8-8V56a8 8 0 0 1 8-8zM56 144h48a8 8 0 0 1 8 8v48a8 8 0 0 1-8 8H56a8 8 0 0 1-8-8v-48a8 8 0 0 1 8-8zM152 144h48a8 8 0 0 1 8 8v48a8 8 0 0 1-8 8h-48a8 8 0 0 1-8-8v-48a8 8 0 0 1 8-8z',
    256,
  ),
  magicWand(
    'M216 128V176M192 152H240M80 40V88M56 64H104M168 184V216M152 200H184M144 80L176 112M42.34 192L192 42.34a8 8 0 0 1 11.32 0L223.66 52.690a8 8 0 0 1 0 11.320L64 213.660a8 8 0 0 1-11.320 0L42.340 203.320a8 8 0 0 1 0-11.320z',
    256,
  ),
  folderTab(
    'M216.89,208H39.38A7.4,7.4,0,0,1,32,200.62V80H216a8,8,0,0,1,8,8V200.89A7.11,7.11,0,0,1,216.89,208ZM32,80V56a8,8,0,0,1,8-8H92.69a8,8,0,0,1,5.65,2.34L128,80',
    256,
  ),
  user(
    'M192 96a64 64 0 1 1-128 0a64 64 0 1 1 128 0zM32,216c19.37-33.47,54.55-56,96-56s76.63,22.53,96,56',
    256,
  ),
  arrowLeft('M216 128H40M112 56L40 128L112 200', 256),
  checkMark('M40 144L96 200L224 72', 256),
  caretDown('M208 96L128 176L48 96', 256),

  back('M15 5l-7 7 7 7'),
  forward('M9 5l7 7-7 7'),
  close('M6 6l12 12M18 6L6 18'),
  add('M12 5v14M5 12h14'),
  check('M5 12.5l4.5 4.5L19 7.5'),
  undo('M8 5L4 9l4 4M4 9h10a5.5 5.5 0 010 11h-3'),
  restart('M19 12a7 7 0 11-2.05-4.95L19 9M19 4v5h-5'),
  delete('M5 7h14M10 7V4.5h4V7M7 7l.8 12.5h8.4L17 7M10.5 11v5M13.5 11v5'),
  edit('M5 19l.8-3.8L15.5 5.5l3 3L8.8 18.2 5 19zM13.5 7.5l3 3'),
  eye(
    'M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12zM12 15a3 3 0 100-6 3 3 0 000 6z',
  ),
  eyeOff(
    'M4 4l16 16M9.5 5.8A9 9 0 0112 5.5c6 0 9.5 6.5 9.5 6.5a15 15 0 01-3 3.7M6.3 7.5A15 15 0 002.5 12S6 18.5 12 18.5a9 9 0 004-1M9.9 9.9a3 3 0 004.2 4.2',
  ),
  circle('M12 19.5a7.5 7.5 0 100-15 7.5 7.5 0 000 15z'),
  info('M12 11v5.5M12 7.7v.1M12 21a9 9 0 100-18 9 9 0 000 18z'),
  alert('M12 8v5M12 16.2v.1M12 21a9 9 0 100-18 9 9 0 000 18z'),
  folder(
    'M3.5 7.5a2 2 0 012-2h4l2 2.5h7a2 2 0 012 2v7a2 2 0 01-2 2h-13a2 2 0 01-2-2z',
  ),
  person(
    'M12 12.5a4 4 0 100-8 4 4 0 000 8zM4.5 20c1-3.5 4-5 7.5-5s6.5 1.5 7.5 5',
  ),
  globe(
    'M12 21a9 9 0 100-18 9 9 0 000 18zM3 12h18M12 3c2.5 2.5 3.5 5.5 3.5 9s-1 6.5-3.5 9c-2.5-2.5-3.5-5.5-3.5-9s1-6.5 3.5-9z',
  ),
  instagram(
    'M8 3.5h8a4.5 4.5 0 014.5 4.5v8a4.5 4.5 0 01-4.5 4.5H8A4.5 4.5 0 013.5 16V8A4.5 4.5 0 018 3.5zM12 16a4 4 0 100-8 4 4 0 000 8zM16.8 7.2v.01',
  ),
  motion('M3 8h11M3 12h16M3 16h8'),
  help(
    'M9.5 9.5a2.5 2.5 0 114 2c-1 .7-1.5 1.2-1.5 2.2M12 16.7v.1M12 21a9 9 0 100-18 9 9 0 000 18z',
  ),
  logOut(
    'M10 4.5H6a1.5 1.5 0 00-1.5 1.5v12A1.5 1.5 0 006 19.5h4M10 12h10M16.5 8l4 4-4 4',
  ),
  more('M12 5v.01M12 12v.01M12 19v.01');

  const OrbieIcons(this.data, [this.viewBox = 24]);

  final String data;
  final double viewBox;
}

class OrbieIcon extends StatelessWidget {
  const OrbieIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.stroke = 1.8,
    this.color,
  });

  final OrbieIcons icon;
  final double size;

  /// Tebal garis pada kanvas 24.
  final double stroke;

  /// Bila kosong, mengikuti warna teks di sekitarnya.
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      icon,
      stroke,
      color ?? DefaultTextStyle.of(context).style.color!,
    ),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.stroke, this.color);

  static final _paths = <OrbieIcons, Path>{};

  final OrbieIcons icon;
  final double stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / icon.viewBox);
    canvas.drawPath(
      _paths[icon] ??= parseSvgPath(icon.data),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * icon.viewBox / 24
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.stroke != stroke || old.color != color;
}
