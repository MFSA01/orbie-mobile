import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/orbie_gradients.dart';
import '../../core/theme/orbie_theme.dart';
import '../illustration/product_art.dart';
import '../state/catalog_state.dart';
import '../widgets/backdrops.dart';
import '../widgets/context_ext.dart';
import '../widgets/gradient_text.dart';
import '../widgets/orbie_bottom_nav.dart';
import '../widgets/orbie_button.dart';
import '../widgets/orbie_header.dart';
import '../widgets/page_frame.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: const NotFoundView(),
    bottomNavigationBar: OrbieBottomNav(
      active: null,
      onTap: (tab) => tab == NavTab.composer
          ? context.push(tab.path)
          : context.go(tab.path),
    ),
  );
}

/// Isi 404, juga dipakai Detail produk untuk ID yang tidak ada.
class NotFoundView extends ConsumerWidget {
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogContextProvider);
    final base = (catalog.showcases.firstOrNull ?? catalog.starter).base;
    return PageFrame(
      header: const OrbieHeader(),
      body: PageBody(
        children: [
          NightPanel(
            height: 270,
            framed: false,
            shadow: OrbieShadows.nightLarge,
            orbit: true,
            twinkle: true,
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    spacing: 4,
                    children: [
                      const _Four(),
                      ProductArt(
                        product: catalog.rules.product(base.productId)!,
                        colorId: base.colorId,
                        size: 116,
                      ),
                      const _Four(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          GradientText(
            context.l10n.notFoundTitle,
            align: TextAlign.center,
            style: context.text.headlineMedium!,
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.notFoundBody,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 16),
          OrbieButton(
            label: context.l10n.goHome,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
    );
  }
}

class _Four extends StatelessWidget {
  const _Four();

  @override
  Widget build(BuildContext context) => MediaQuery.withNoTextScaling(
    child: GradientText(
      '4',
      header: false,
      style: orbieDigit,
      gradient: OrbieGradients.nightDigit,
    ),
  );
}
