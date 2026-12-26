import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/orbie_colors.dart';
import 'core/theme/orbie_theme.dart';
import 'presentation/screens/startup/startup_gate.dart';
import 'presentation/state/settings_state.dart';

class OrbieApp extends ConsumerWidget {
  const OrbieApp({super.key});

  static const _systemBars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: OrbieColors.paper,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: OrbieColors.paper,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      title: 'ORBIÉ',
      debugShowCheckedModeBanner: false,
      theme: orbieTheme,
      themeMode: ThemeMode.light,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return AnnotatedRegion(
          value: _systemBars,
          child: MediaQuery(
            data: media.copyWith(
              disableAnimations:
                  media.disableAnimations || settings.reduceMotion,
            ),
            child: StartupGate(child: child!),
          ),
        );
      },
    );
  }
}
