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
class StartupGate extends ConsumerStatefulWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends ConsumerState<StartupGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final current = ref.read(catalogProvider).value;
    if (current?.status == ServerStatus.problematic) {
      ref.read(catalogProvider.notifier).retryCatalog();
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    if (catalog.isLoading && !catalog.hasValue) return const _Loading();
    if (catalog.hasError && !catalog.hasValue) {
      return _Blocked(onRetry: () => ref.invalidate(catalogProvider));
    }
    final problematic = catalog.requireValue.status == ServerStatus.problematic;
    final media = MediaQuery.of(context);
    final child = MediaQuery(
      data: media.copyWith(
        padding: problematic ? media.padding.copyWith(top: 0) : media.padding,
      ),
      child: widget.child,
    );
    return Column(
      children: [
        if (problematic)
          _ServerProblemBanner(
            onRetry: () {
              ref.read(catalogProvider.notifier).retryCatalog();
            },
          )
        else
          const SizedBox.shrink(),
        Expanded(child: child),
      ],
    );
  }
}

class _ServerProblemBanner extends StatelessWidget {
  const _ServerProblemBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Material(
    color: OrbieColors.error,
    child: SafeArea(
      bottom: false,
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Row(
            children: [
              const OrbieIcon(
                OrbieIcons.alert,
                size: 18,
                color: OrbieColors.errorText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.serverProblemBanner,
                  style: context.text.bodySmall!.copyWith(
                    color: OrbieColors.errorText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: OrbieColors.errorText,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  textStyle: context.text.labelMedium!.copyWith(
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(context.l10n.serverProblemRetry),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
