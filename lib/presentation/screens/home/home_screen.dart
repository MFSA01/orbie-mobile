import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/catalog_product.dart';
import '../../state/catalog_state.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/gradient_text.dart';
import '../../widgets/marquee_ribbon.dart';
import '../../widgets/orbie_card.dart';
import '../../widgets/orbie_header.dart';
import '../../widgets/page_frame.dart';
import '../../widgets/product_card.dart';
import '../../widgets/reference_notice.dart';
import 'home_closing.dart';
import 'home_cta.dart';
import 'home_hero.dart';
import 'price_section.dart';
import 'roles_section.dart';
import 'step_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(catalogContextProvider);
    // Base dan rantai memakai warna dari contoh rangkaian di repository.
    final base = catalog.showcases.firstOrNull?.base;
    final chain = catalog.showcases.lastOrNull?.chain;
    final steps = [
      (
        catalog.rules.product(base?.productId) ??
            catalog.byRole(ProductRole.base).last,
        base?.colorId,
        l10n.how1Title,
        l10n.how1Body,
      ),
      (
        catalog.rules.product(chain?.productId) ??
            catalog.byRole(ProductRole.chain).last,
        chain?.colorId,
        l10n.how2Title,
        l10n.how2Body,
      ),
      (
        catalog.byRole(ProductRole.charm).first,
        null,
        l10n.how3Title,
        l10n.how3Body,
      ),
    ];
    final questions = [
      (l10n.faq1Q, l10n.faq1A),
      (l10n.faq2Q, l10n.faq2A),
      (l10n.faq3Q, l10n.faq3A),
      (l10n.faq4Q, l10n.faq4A),
    ];
    const gap = SizedBox(height: 40);
    return PageFrame(
      header: const OrbieHeader(),
      body: PageBody(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 40),
        children: [
          const _Side(child: HomeHero()),
          const _Side(top: 20, child: ReferenceNotice()),
          gap,
          MarqueeRibbon(words: [l10n.ribbon1, l10n.ribbon2, l10n.ribbon3]),
          gap,
          _Side(child: _SectionTitle(l10n.rolesTitle)),
          const _Side(top: 16, child: RolesSection()),
          gap,
          _Side(child: _SectionTitle(l10n.howTitle)),
          for (final (i, s) in steps.indexed)
            _Side(
              top: i == 0 ? 16 : 12,
              child: StepCard(
                number: i + 1,
                product: s.$1,
                colorId: s.$2,
                title: s.$3,
                body: s.$4,
              ),
            ),
          gap,
          _Side(child: _SectionTitle(l10n.pickedCharms)),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // Bayangan kartu tidak boleh terpotong tepi daftar.
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  for (final p in catalog.cards.where((p) => p.featured))
                    SizedBox(
                      width: 156,
                      child: ProductCard(
                        product: p,
                        onTap: () => context.go('/katalog/${p.id}'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          gap,
          _Side(child: _SectionTitle(l10n.pricesTitle)),
          const _Side(top: 16, child: PriceSection()),
          gap,
          _Side(child: _SectionTitle(l10n.faqTitle)),
          for (final (i, q) in questions.indexed)
            _Side(
              top: i == 0 ? 16 : 8,
              child: QuestionTile(question: q.$1, answer: q.$2),
            ),
          gap,
          const _Side(child: HomeCta()),
          gap,
          const _Side(child: HomeClosing()),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.child, this.top = 0});

  final Widget child;
  final double top;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.fromLTRB(20, top, 20, 0), child: child);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      GradientText(text, style: context.text.headlineMedium!);
}
