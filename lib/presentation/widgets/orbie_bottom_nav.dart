import 'package:flutter/material.dart';

import '../../core/theme/orbie_colors.dart';
import '../../core/theme/orbie_gradients.dart';
import '../illustration/orbie_icons.dart';
import '../illustration/orbie_star.dart';
import 'context_ext.dart';
import 'gloss.dart';
import 'tappable.dart';

enum NavTab {
  home('/', OrbieIcons.house),
  catalog('/katalog', OrbieIcons.squaresFour),
  composer('/racik', OrbieIcons.magicWand),
  collection('/koleksi', OrbieIcons.folderTab),
  profile('/profil', OrbieIcons.user);

  const NavTab(this.path, this.icon);

  final String path;
  final OrbieIcons icon;
}

/// Lima menu dengan lingkaran Racik yang menonjol 18 di atas bar.
class OrbieBottomNav extends StatelessWidget {
  const OrbieBottomNav({super.key, required this.active, required this.onTap});

  /// Null di halaman 404.
  final NavTab? active;
  final ValueChanged<NavTab> onTap;

  static const _overhang = 18.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(NavTab tab) => switch (tab) {
      NavTab.home => l10n.navHome,
      NavTab.catalog => l10n.navCatalog,
      NavTab.composer => l10n.navComposer,
      NavTab.collection => l10n.navCollection,
      NavTab.profile => l10n.navProfile,
    };
    return Stack(
      children: [
        Positioned.fill(
          top: _overhang,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: OrbieGradients.navBar,
              boxShadow: OrbieShadows.nav,
            ),
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: _overhang,
          height: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: OrbieGradients.navLine),
          ),
        ),
        SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final tab in NavTab.values)
                      Expanded(
                        child: _NavItem(
                          tab: tab,
                          label: label(tab),
                          active: tab == active,
                          onTap: () => onTap(tab),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final NavTab tab;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final composer = tab == NavTab.composer;
    final color = active || composer ? OrbieColors.ink : OrbieColors.inkMuted;
    return Tappable(
      onTap: onTap,
      selected: active,
      builder: (context, pressed) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (composer)
            _circle(pressed, color)
          else
            Container(
              width: 56,
              height: 32,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                gradient: active ? OrbieGradients.navActive : null,
                shape: const StadiumBorder(),
              ),
              child: OrbieIcon(
                tab.icon,
                size: 24,
                stroke: active ? 2.25 : 1.75,
                color: color,
              ),
            ),
          SizedBox(height: composer ? 3 : 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            // Label bar dibatasi supaya lima menu tetap muat di 360.
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.2),
            style: context.text.labelSmall!.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  /// Lingkaran pink 56 bergaris putih 4, dengan bintang di kanan atasnya.
  Widget _circle(bool pressed, Color color) => Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: OrbieColors.paper,
          boxShadow: OrbieShadows.navCircle,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: pressed
                ? OrbieGradients.pinkRoundPressed
                : OrbieGradients.pinkRound,
          ),
          child: CustomPaint(
            painter: const GlossPainter(),
            child: Center(
              child: OrbieIcon(tab.icon, size: 24, stroke: 1.75, color: color),
            ),
          ),
        ),
      ),
      const Positioned(
        left: 52,
        top: -4,
        child: OrbieStar(size: 14, color: OrbieColors.violet),
      ),
    ],
  );
}
