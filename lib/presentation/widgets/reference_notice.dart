import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_icons.dart';
import 'context_ext.dart';

/// Pengingat bahwa isi aplikasi hanya referensi desain.
class ReferenceNotice extends StatelessWidget {
  const ReferenceNotice({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      gradient: OrbieGradients.notice,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: OrbieColors.warningLine),
    ),
    child: Row(
      spacing: 10,
      children: [
        const OrbieIcon(OrbieIcons.info, color: OrbieColors.ink),
        Expanded(
          child: Text(
            context.l10n.referenceNotice,
            style: context.text.bodySmall!.copyWith(color: OrbieColors.ink),
          ),
        ),
      ],
    ),
  );
}
