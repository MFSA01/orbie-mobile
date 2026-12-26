import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../illustration/orbie_icons.dart';
import '../../../core/theme/orbie_colors.dart';
import '../../state/catalog_state.dart';
import '../../widgets/backdrops.dart';
import '../../widgets/context_ext.dart';
import '../../widgets/orbie_button.dart';
import '../../widgets/orbie_header.dart';

/// Tidak ada layar yang bisa dipakai sebelum katalog dan racikan awal valid.
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    if (catalog.isLoading) return const _Loading();
    if (catalog.hasError) {
      return _Blocked(onRetry: () => ref.invalidate(catalogProvider));
    }
    return child;
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => _StartupPage(
    children: [
      const OrbieLogo(),
      const SizedBox(height: 24),
      if (!MediaQuery.disableAnimationsOf(context)) ...[
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: OrbieColors.pink,
          ),
        ),
        const SizedBox(height: 16),
      ],
      Text(
        context.l10n.loading,
        textAlign: TextAlign.center,
        style: context.text.bodyLarge,
      ),
    ],
  );
}

class _Blocked extends StatelessWidget {
  const _Blocked({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _StartupPage(
    children: [
      const OrbieLogo(),
      const SizedBox(height: 40),
      Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: OrbieColors.error,
        ),
        child: const OrbieIcon(
          OrbieIcons.alert,
          size: 32,
          color: OrbieColors.errorText,
        ),
      ),
      const SizedBox(height: 20),
      Text(
        context.l10n.blockedTitle,
        textAlign: TextAlign.center,
        style: context.text.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        context.l10n.blockedBody,
        textAlign: TextAlign.center,
        style: context.text.bodyLarge,
      ),
      const SizedBox(height: 20),
      OrbieButton(label: context.l10n.retry, onPressed: onRetry),
    ],
  );
}

class _StartupPage extends StatelessWidget {
  const _StartupPage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Backdrop.page(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        ),
      ),
    ),
  );
}
