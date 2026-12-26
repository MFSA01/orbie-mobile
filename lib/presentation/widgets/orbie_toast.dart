import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_theme.dart';
import '../illustration/orbie_icons.dart';
import '../state/toast_state.dart';
import 'context_ext.dart';
import 'orbie_button.dart';
import 'tappable.dart';

/// Menampilkan pesan singkat di atas [child]: di bawah layar, atau di atas untuk Racik.
class ToastHost extends ConsumerWidget {
  const ToastHost({super.key, required this.child, this.top});

  final Widget child;

  /// Jarak dari atas. Bila kosong, pesan menempel di bawah.
  final double? top;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toast = ref.watch(toastProvider);
    return Stack(
      children: [
        Positioned.fill(child: child),
        if (toast != null)
          Positioned(
            left: 20,
            right: 20,
            top: top,
            bottom: top == null
                ? MediaQuery.paddingOf(context).bottom + 4
                : null,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: _Toast(key: ObjectKey(toast), toast: toast),
              ),
            ),
          ),
      ],
    );
  }
}

class _Toast extends ConsumerWidget {
  const _Toast({super.key, required this.toast});

  final ToastData toast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(toastProvider.notifier);
    final color = toast.isError ? OrbieColors.errorText : OrbieColors.ink;
    final text = context.text.bodyMedium!.copyWith(
      color: color,
      height: 20 / 14,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: OrbieMotion.of(context, OrbieMotion.rise),
      curve: OrbieMotion.curve,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - v)),
          child: child,
        ),
      ),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          decoration: BoxDecoration(
            color: toast.isError ? OrbieColors.error : OrbieColors.success,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x1425243A), spreadRadius: 1),
              BoxShadow(
                color: Color(0x2425243A),
                offset: Offset(0, 8),
                blurRadius: 24,
              ),
            ],
          ),
          child: Row(
            children: [
              OrbieIcon(
                toast.isError ? OrbieIcons.alert : OrbieIcons.check,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(toast.message(context.l10n), style: text),
                ),
              ),
              if (toast.onAction != null)
                Tappable(
                  onTap: () {
                    notifier.hide();
                    toast.onAction!();
                  },
                  radius: 12,
                  builder: (context, _) => Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        toast.actionLabel!(context.l10n),
                        style: text.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              OrbieIconButton(
                icon: OrbieIcons.close,
                label: context.l10n.close,
                size: 18,
                color: color,
                onPressed: notifier.hide,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
