import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/orbie_gradients.dart';
import '../../illustration/composition_art.dart';
import '../../state/catalog_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/orbie_button.dart';

/// Ajakan penutup Beranda: kartu malam di dalam bingkai krom.
class HomeCta extends ConsumerWidget {
  const HomeCta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    final art = catalog.showcases.elementAtOrNull(3);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        gradient: OrbieGradients.chromeFrame,
        borderRadius: BorderRadius.circular(30),
        boxShadow: OrbieShadows.nightLarge,
      ),
      child: NightPanel(
        framed: false,
        radius: 25,
        minHeight: 300,
        orbit: true,
        twinkle: true,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if (art != null)
              Positioned(
                right: 4,
                top: -6,
                width: 130,
                height: 232,
                child: Transform.rotate(
                  angle: 7 * math.pi / 180,
                  child: ExcludeSemantics(
                    child: CompositionArt(
                      composition: art,
                      rules: catalog.rules,
                      semanticLabel: l10n.compositionArt,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Narrow(
                    child: GradientText(
                      l10n.ctaTitle,
                      style: context.text.headlineMedium!,
                      gradient: OrbieGradients.nightTitle,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Narrow(
                    child: Text(
                      l10n.ctaBody,
                      style: context.text.bodyLarge!.copyWith(
                        color: const Color(0xFFE4E2F3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OrbieButton(
                    label: l10n.startCreating,
                    onPressed: () => context.push('/racik'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teks tetap 178 supaya tidak menimpa rangkaian di kanan.
class _Narrow extends StatelessWidget {
  const _Narrow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: SizedBox(width: 178, child: child),
  );
}
