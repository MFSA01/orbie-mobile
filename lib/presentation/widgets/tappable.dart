import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';

/// Dasar semua area ketuk: tanpa riak Material, dengan fokus dan semantik.
class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.onTap,
    required this.builder,
    this.label,
    this.selected,
    this.toggled,
    this.radius = 20,
  });

  /// Null berarti nonaktif.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool pressed) builder;

  /// Mengganti semua teks di dalam untuk pembaca layar.
  final String? label;
  final bool? selected;
  final bool? toggled;

  /// Radius cincin fokus.
  final double radius;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _pressed = false;
  bool _focused = false;

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    return MergeSemantics(
      child: Semantics(
        button: widget.toggled == null,
        enabled: onTap != null,
        selected: widget.selected,
        toggled: widget.toggled,
        label: widget.label,
        onTap: onTap,
        child: FocusableActionDetector(
          enabled: onTap != null,
          mouseCursor: onTap == null
              ? MouseCursor.defer
              : SystemMouseCursors.click,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => onTap?.call(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onTap,
            onTapDown: onTap == null ? null : (_) => _press(true),
            onTapUp: (_) => _press(false),
            onTapCancel: () => _press(false),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: _focused
                    ? Border.all(color: OrbieColors.blue, width: 2)
                    : null,
              ),
              child: ExcludeSemantics(
                excluding: widget.label != null,
                child: widget.builder(context, _pressed),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris selebar kartu yang bisa diketuk.
class TappableRow extends StatelessWidget {
  const TappableRow({
    super.key,
    required this.onTap,
    required this.children,
    this.decoration,
    this.padding = EdgeInsets.zero,
    this.minHeight = 56,
    this.toggled,
  });

  final VoidCallback? onTap;
  final List<Widget> children;
  final BoxDecoration? decoration;
  final EdgeInsets padding;
  final double minHeight;
  final bool? toggled;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    toggled: toggled,
    radius: 12,
    builder: (context, pressed) => Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: padding,
      decoration: (decoration ?? const BoxDecoration()).copyWith(
        color: pressed ? OrbieColors.frost : null,
      ),
      child: Row(spacing: 12, children: children),
    ),
  );
}
