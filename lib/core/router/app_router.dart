import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/auth/auth_screen.dart';
import '../../presentation/screens/catalog/catalog_screen.dart';
import '../../presentation/screens/catalog/product_detail_screen.dart';
import '../../presentation/screens/collection/collection_screen.dart';
import '../../presentation/screens/composer/composer_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/not_found_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/widgets/orbie_bottom_nav.dart';
import '../../presentation/widgets/orbie_toast.dart';

/// Menu yang punya cabang sendiri. Racik dibuka penuh di atasnya.
const _branches = [
  NavTab.home,
  NavTab.catalog,
  NavTab.collection,
  NavTab.profile,
];

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _NavShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/katalog',
                builder: (_, _) => const CatalogScreen(),
                routes: [
                  GoRoute(
                    path: ':productId',
                    builder: (_, state) => ProductDetailScreen(
                      key: state.pageKey,
                      productId: state.pathParameters['productId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/koleksi',
                builder: (_, _) => const CollectionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/racik', builder: (_, _) => const ComposerScreen()),
      for (final mode in AuthMode.values)
        GoRoute(
          path: mode.path,
          builder: (_, state) => ToastHost(
            child: AuthScreen(
              initialMode: mode,
              origin: AuthOrigin.parse(state.uri.queryParameters['dari']),
            ),
          ),
        ),
    ],
    errorBuilder: (_, _) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

class _NavShell extends StatelessWidget {
  const _NavShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    resizeToAvoidBottomInset: false,
    body: Builder(builder: (context) => ToastHost(child: shell)),
    bottomNavigationBar: OrbieBottomNav(
      active: _branches[shell.currentIndex],
      onTap: (tab) {
        if (tab == NavTab.composer) {
          context.push(tab.path);
          return;
        }
        final index = _branches.indexOf(tab);
        shell.goBranch(index, initialLocation: index == shell.currentIndex);
      },
    ),
  );
}
