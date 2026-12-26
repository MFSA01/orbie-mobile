import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_icons.dart';
import '../state/toast_state.dart';
import 'context_ext.dart';
import 'tappable.dart';

/// Akun dan situs ORBIÉ. Ketukan menyalin alamatnya.
class BrandLinks extends ConsumerWidget {
  const BrandLinks({super.key});

  static const handle = '@orbie.id';
  static const site = 'orbie.id';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Widget link(OrbieIcons icon, String label, String value) => Tappable(
      onTap: () async {
        final toast = ref.read(toastProvider.notifier);
        try {
          await Clipboard.setData(ClipboardData(text: value));
        } on PlatformException {
          return;
        }
        toast.show(ToastData((l) => l.copied));
      },
      label: l10n.copyValue(label),
      radius: 999,
      builder: (context, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: ShapeDecoration(
          gradient: pressed
              ? OrbieGradients.outlinePressed
              : OrbieGradients.outline,
          shape: const StadiumBorder(
            side: BorderSide(color: OrbieColors.chrome),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            OrbieIcon(icon, size: 18, color: OrbieColors.ink),
            Flexible(child: Text(label, style: context.text.labelMedium)),
          ],
        ),
      ),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        link(OrbieIcons.instagram, l10n.brandInstagram(handle), handle),
        link(OrbieIcons.globe, site, site),
      ],
    );
  }
}
