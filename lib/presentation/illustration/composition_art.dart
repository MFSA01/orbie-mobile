import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../domain/entities/catalog_product.dart';
import '../../domain/entities/composition.dart';
import '../../domain/services/composition_rules.dart';
import 'product_art.dart';

/// Rangkaian utuh: base, ring sambung, rantai, lalu charm berselang kiri dan kanan.
class CompositionArt extends StatelessWidget {
  const CompositionArt({
    super.key,
    required this.composition,
    required this.rules,
    required this.semanticLabel,
    this.languageCode = 'id',
    this.inset = 40,
    this.selectedInstanceId,
    this.onSelect,
  });

  final Composition composition;
  final CompositionRules rules;
  final String semanticLabel;
  final String languageCode;

  /// Ruang samping yang dipotong dari kanvas selebar 300.
  final double inset;
  final String? selectedInstanceId;
  final ValueChanged<String>? onSelect;

  /// Lebar dibanding tinggi, untuk pemakaian dengan lebar tetap.
  static double aspectRatio(
    Composition c,
    CompositionRules rules,
    double inset,
  ) {
    final box = _Layout(c, rules, inset).viewBox;
    return box.width / box.height;
  }

  @override
  Widget build(BuildContext context) {
    final layout = _Layout(composition, rules, inset);
    final select = onSelect;
    final paint = CustomPaint(
      size: Size.infinite,
      painter: _CompositionPainter(
        layout: layout,
        selectedInstanceId: select == null ? null : selectedInstanceId,
        languageCode: languageCode,
        onSelect: select,
      ),
    );
    if (select == null) {
      return Semantics(image: true, label: semanticLabel, child: paint);
    }
    return LayoutBuilder(
      builder: (context, constraints) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) {
          final id = layout.hitTest(details.localPosition, constraints.biggest);
          if (id != null) select(id);
        },
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: semanticLabel,
          child: paint,
        ),
      ),
    );
  }
}

class _Part {
  const _Part(this.instance, this.product, this.touch, this.paint);

  final DesignInstance instance;
  final CatalogProduct product;

  /// Area sentuh di koordinat gambar.
  /// Untuk base, rantai, dan ring, dirapikan lagi oleh [_Layout.touches].
  final Rect touch;
  final void Function(Canvas canvas, Color color, bool selected) paint;

  Color get color => Color(product.colorOrDefault(instance.colorId).argb);
}

class _Layout {
  _Layout(this.composition, CompositionRules rules, double inset) {
    final basePart = composition.base;
    final base = rules.product(basePart.productId)!;
    final ringPart = composition.connector;
    final ring = rules.product(ringPart.productId)!;
    final chainPart = composition.chain;
    final chain = rules.product(chainPart.productId)!;

    final bottom = baseBottom(base.id) * _baseScale;
    final ringY = bottom + 9;
    final chainY = ringY + 6;
    pitch = chain.slotCount >= 14 ? 16.0 : linkPitch;
    final chainLength = chain.slotCount * pitch;
    viewBox = Rect.fromLTWH(
      inset,
      -4,
      300 - 2 * inset,
      chainY + chainLength + 30,
    );

    parts = [
      _Part(basePart, base, Rect.fromLTWH(_x - 48, 8, 96, bottom - 8), (
        canvas,
        color,
        selected,
      ) {
        canvas.translate(_x - 60 * _baseScale, 0);
        canvas.scale(_baseScale);
        paintShapes(canvas, productShapes(base), color, selected: selected);
      }),
      _Part(
        chainPart,
        chain,
        Rect.fromLTWH(_x - 24, chainY + 10, 48, chainLength),
        (canvas, color, selected) => paintShapes(
          canvas,
          chainShapes(chain, _x, chainY, pitch: pitch),
          color,
          selected: selected,
        ),
      ),
      _Part(
        ringPart,
        ring,
        Rect.fromCircle(center: Offset(_x, ringY), radius: 20),
        (canvas, color, selected) {
          canvas.translate(_x - 60 * _ringScale, ringY - 60 * _ringScale);
          canvas.scale(_ringScale);
          paintShapes(
            canvas,
            productShapes(ring),
            color,
            selected: selected,
            widthScale: 1.25,
          );
        },
      ),
      for (final placement in composition.placements(
        rules.capacityAnchors(chain),
      ))
        _charm(placement, rules, placement.slot - 1, chainY, chain.id),
    ];
  }

  static const _x = 150.0;
  static const _baseScale = 0.92;
  static const _ringScale = 0.34;

  final Composition composition;
  late final double pitch;
  late final Rect viewBox;

  /// Urut dari belakang ke depan.
  late final List<_Part> parts;

  _Part _charm(
    CharmPlacement placement,
    CompositionRules rules,
    int slotIndex,
    double chainY,
    String chainId,
  ) {
    final instance = placement.charm;
    final ringInstance = placement.ring;
    final product = rules.product(instance.productId)!;
    final ringProduct = rules.product(ringInstance.productId)!;
    final ringColor = Color(
      ringProduct.colorOrDefault(ringInstance.colorId).argb,
    );
    final side = slotIndex.isOdd ? 1.0 : -1.0;
    final linkY = chainId == 'chain-02-plastic-oval'
        ? chainY + pitch * (2 * (slotIndex ~/ 2) + 1)
        : chainY + pitch * (slotIndex + 0.5);
    final ringCenter = Offset(_x + side * 15, linkY + 2);
    final y = linkY + 10;
    final x = _x + side * 36;
    final hang = hangPoint(product.id);
    final ringScale = ringInstance.productId == CatalogIds.topRing
        ? 0.22
        : 0.18;
    return _Part(
      instance,
      product,
      Rect.fromLTRB(
        (ringCenter.dx - 12) < (x - 22) ? ringCenter.dx - 12 : x - 22,
        y - 12,
        (ringCenter.dx + 12) > (x + 22) ? ringCenter.dx + 12 : x + 22,
        y + 40,
      ),
      (canvas, color, selected) {
        canvas.save();
        canvas.translate(ringCenter.dx, ringCenter.dy);
        canvas.scale(ringScale);
        canvas.translate(-60, -60);
        paintShapes(
          canvas,
          productShapes(ringProduct),
          ringColor,
          widthScale: 1.1,
        );
        canvas.restore();
        canvas.translate(x, y + 2);
        canvas.rotate(side * -13 * 3.1415926535 / 180);
        canvas.scale(0.5);
        canvas.translate(-hang.dx, -hang.dy);
        paintShapes(canvas, productShapes(product), color, selected: selected);
      },
    );
  }

  /// Skala dan geser supaya seluruh gambar muat dan berada di tengah.
  (double, Offset) fit(Size size) {
    final scale = (size.width / viewBox.width) < (size.height / viewBox.height)
        ? size.width / viewBox.width
        : size.height / viewBox.height;
    return (
      scale,
      Offset(
        (size.width - viewBox.width * scale) / 2 - viewBox.left * scale,
        (size.height - viewBox.height * scale) / 2 - viewBox.top * scale,
      ),
    );
  }

  /// Area sentuh ring sambung minimal, dalam piksel layar.
  static const _minTouch = 44.0;

  /// Area sentuh tiap bagian pada [scale], seurut [parts]. Ring yang kecil
  /// dibesarkan, lalu base dan rantai dirapatkan supaya tidak saling menutupi.
  List<Rect> touches(double scale) {
    final [base, chain, ring, ...charms] = [for (final p in parts) p.touch];
    final min = _minTouch / scale;
    final size = ring.width > min ? ring.width : min;
    // Bila ruangnya sempit, ring bergeser ke arah rantai agar base tetap
    // setinggi area minimal.
    var top = ring.center.dy - size / 2;
    if (top < viewBox.top + min) top = viewBox.top + min;
    if (top > ring.top + 10) top = ring.top + 10;
    final area = Rect.fromLTWH(ring.center.dx - size / 2, top, size, size);
    final baseBottom = base.bottom < area.top ? base.bottom : area.top;
    final baseTop = baseBottom - min < base.top ? baseBottom - min : base.top;
    final baseWidth = base.width < min ? min : base.width;
    return [
      Rect.fromLTRB(
        base.center.dx - baseWidth / 2,
        baseTop,
        base.center.dx + baseWidth / 2,
        baseBottom,
      ),
      Rect.fromLTRB(
        chain.left,
        chain.top > area.bottom ? chain.top : area.bottom,
        chain.right,
        chain.bottom,
      ),
      area,
      ...charms,
    ];
  }

  String? hitTest(Offset position, Size size) {
    final (scale, shift) = fit(size);
    final p = (position - shift) / scale;
    final areas = touches(scale);
    for (var i = parts.length - 1; i >= 0; i--) {
      if (areas[i].contains(p)) return parts[i].instance.id;
    }
    return null;
  }
}

class _CompositionPainter extends CustomPainter {
  const _CompositionPainter({
    required this.layout,
    required this.selectedInstanceId,
    required this.languageCode,
    required this.onSelect,
  });

  final _Layout layout;
  final String? selectedInstanceId;
  final String languageCode;
  final ValueChanged<String>? onSelect;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final (scale, shift) = layout.fit(size);
    canvas.translate(shift.dx, shift.dy);
    canvas.scale(scale);
    for (final part in layout.parts) {
      canvas.save();
      part.paint(canvas, part.color, part.instance.id == selectedInstanceId);
      canvas.restore();
    }
  }

  @override
  SemanticsBuilderCallback? get semanticsBuilder {
    final select = onSelect;
    if (select == null) return null;
    return (size) {
      final (scale, shift) = layout.fit(size);
      final areas = layout.touches(scale);
      return [
        for (final (i, part) in layout.parts.indexed)
          CustomPainterSemantics(
            rect: Rect.fromLTWH(
              areas[i].left * scale + shift.dx,
              areas[i].top * scale + shift.dy,
              areas[i].width * scale,
              areas[i].height * scale,
            ),
            properties: SemanticsProperties(
              button: true,
              selected: part.instance.id == selectedInstanceId,
              textDirection: TextDirection.ltr,
              label:
                  '${part.product.name.of(languageCode)}, '
                  '${part.product.colorOrDefault(part.instance.colorId).label.of(languageCode)}',
              onTap: () => select(part.instance.id),
            ),
          ),
      ];
    };
  }

  @override
  bool shouldRepaint(_CompositionPainter old) =>
      old.layout.composition != layout.composition ||
      old.layout.viewBox != layout.viewBox ||
      old.selectedInstanceId != selectedInstanceId;

  @override
  bool shouldRebuildSemantics(_CompositionPainter old) =>
      shouldRepaint(old) || old.languageCode != languageCode;
}
