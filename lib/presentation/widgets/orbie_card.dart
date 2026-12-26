import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_icons.dart';
import 'context_ext.dart';
import 'shaped_card.dart';
import 'tappable.dart';

BoxDecoration orbieCardDecoration({
  double radius = 20,
  Color color = OrbieColors.paper,
  Color line = OrbieColors.cardLine,
  double width = 1,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: line, width: width),
);

/// Judul yang bisa dibuka. Berbingkai di Beranda, polos di lembar Bantuan.
/// Isinya teks [answer], atau [child] untuk isi lain.
class QuestionTile extends StatefulWidget {
  const QuestionTile({
    super.key,
    required this.question,
    this.answer = '',
    this.child,
    this.framed = true,
  });

  final String question;
  final String answer;
  final Widget? child;
  final bool framed;

  @override
  State<QuestionTile> createState() => _QuestionTileState();
}

class _QuestionTileState extends State<QuestionTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final framed = widget.framed;
    final side = framed ? 16.0 : 0.0;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _open,
          child: Tappable(
            onTap: () => setState(() => _open = !_open),
            radius: 16,
            builder: (context, _) => ConstrainedBox(
              constraints: BoxConstraints(minHeight: framed ? 56 : 52),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: side, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: framed
                            ? context.text.titleSmall
                            : context.text.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (framed) _caretCircle() else _caret(),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 16),
            child:
                widget.child ??
                Text(
                  widget.answer,
                  style: framed
                      ? context.text.bodyMedium
                      : context.text.bodyLarge,
                ),
          ),
      ],
    );
    if (framed) {
      return ShapedCard(
        color: _open ? OrbieColors.pinkTint : OrbieColors.paper,
        line: _open ? OrbieColors.pinkLine : OrbieColors.cardLine,
        child: content,
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: OrbieColors.cardLine)),
      ),
      child: content,
    );
  }

  Widget _caret() => RotatedBox(
    quarterTurns: _open ? 2 : 0,
    child: const OrbieIcon(OrbieIcons.caretDown, color: OrbieColors.ink),
  );

  Widget _caretCircle() => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: _open ? OrbieGradients.pinkRound : OrbieGradients.caret,
    ),
    child: _caret(),
  );
}
