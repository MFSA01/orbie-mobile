import 'package:flutter/material.dart';

import 'orbie_colors.dart';

TextStyle _style(
  String family,
  FontWeight weight,
  double size,
  double line, {
  double em = 0,
  Color color = OrbieColors.ink,
}) => TextStyle(
  fontFamily: family,
  fontWeight: weight,
  fontSize: size,
  height: line / size,
  letterSpacing: em * size,
  color: color,
  leadingDistribution: TextLeadingDistribution.even,
);

TextStyle _heading(
  double size,
  double line, {
  double em = 0,
  FontWeight weight = FontWeight.w700,
}) => _style('Space Grotesk', weight, size, line, em: em);

TextStyle _body(
  FontWeight weight,
  double size,
  double line, {
  Color color = OrbieColors.ink,
}) => _style('Inter', weight, size, line, color: color);

/// Dua belas gaya teks dari DESIGN.md bagian 4.1.
final orbieTextTheme = TextTheme(
  displaySmall: _heading(36, 38, em: -0.02),
  headlineMedium: _heading(28, 34, em: -0.02),
  headlineSmall: _heading(24, 30, em: -0.01),
  titleLarge: _heading(18, 24),
  titleMedium: _heading(17, 23, em: -0.01),
  titleSmall: _heading(15, 21, weight: FontWeight.w600),
  bodyLarge: _body(FontWeight.w400, 15, 24, color: OrbieColors.inkMuted),
  bodyMedium: _body(FontWeight.w400, 14, 21, color: OrbieColors.inkMuted),
  labelLarge: _body(FontWeight.w600, 15, 20),
  labelMedium: _body(FontWeight.w600, 14, 20),
  bodySmall: _body(FontWeight.w500, 12, 18, color: OrbieColors.inkMuted),
  labelSmall: _body(FontWeight.w500, 12, 16),
);

/// Judul lembar, judul kartu besar, dan total harga di Racik (20 / 26).
final orbieSheetTitle = _heading(20, 26);

/// Judul Koleksi dan Profil (32 / 38).
final orbiePageTitle = _heading(32, 38, em: -0.02);

/// Judul panel Masuk dan Daftar (30 / 36).
final orbiePanelTitle = _heading(30, 36, em: -0.02);

/// Judul di dalam kartu malam dan keadaan kosong (22 / 28).
final orbieCardTitle = _heading(22, 28);

/// Angka 404.
final orbieDigit = _heading(120, 120, em: -0.04);

/// Teks pita berjalan.
final orbieRibbonStyle = _heading(13, 18, em: 0.06);

/// Label tab folder (12 / 16).
final orbieSlotLabel = _heading(12, 16);

/// Label "ORBIÉ PASS" (12 / 18).
final orbiePassLabel = _heading(12, 18, em: 0.14);

/// Angka harga sejajar antarbaris.
const tabularFigures = [FontFeature.tabularFigures()];

/// Harga di kartu: Inter 600 berwarna biru (14 / 21).
final orbiePrice = _body(
  FontWeight.w600,
  14,
  21,
  color: OrbieColors.blue,
).copyWith(fontFeatures: tabularFigures);

/// Durasi gerak dari DESIGN.md bagian 7.
abstract final class OrbieMotion {
  static const press = Duration(milliseconds: 150);
  static const rise = Duration(milliseconds: 220);
  static const curve = Cubic(0.2, 0.8, 0.2, 1);

  static Duration of(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

final orbieTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: 'Inter',
  scaffoldBackgroundColor: OrbieColors.frost,
  canvasColor: OrbieColors.frost,
  textTheme: orbieTextTheme,
  // Tanpa riak, sorotan, atau warna permukaan bawaan Material 3.
  splashFactory: NoSplash.splashFactory,
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  hoverColor: Colors.transparent,
  colorScheme: const ColorScheme.light(
    primary: OrbieColors.pink,
    onPrimary: OrbieColors.ink,
    secondary: OrbieColors.blue,
    onSecondary: OrbieColors.paper,
    surface: OrbieColors.paper,
    onSurface: OrbieColors.ink,
    onSurfaceVariant: OrbieColors.inkMuted,
    outline: OrbieColors.chrome,
    outlineVariant: OrbieColors.cardLine,
    error: OrbieColors.errorText,
    onError: OrbieColors.paper,
    errorContainer: OrbieColors.error,
    onErrorContainer: OrbieColors.errorText,
    surfaceTint: Colors.transparent,
    shadow: Colors.transparent,
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: OrbieColors.paper,
    modalBackgroundColor: OrbieColors.paper,
    modalBarrierColor: OrbieColors.scrim,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    modalElevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
  ),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: OrbieColors.blue,
    selectionColor: Color(0x335263FF),
    selectionHandleColor: OrbieColors.blue,
  ),
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _QuietPageTransitions(),
      TargetPlatform.iOS: _QuietPageTransitions(),
      TargetPlatform.windows: _QuietPageTransitions(),
      TargetPlatform.macOS: _QuietPageTransitions(),
      TargetPlatform.linux: _QuietPageTransitions(),
    },
  ),
);

/// Transisi halaman sementara: pudar singkat, mati bila animasi dikurangi.
class _QuietPageTransitions extends PageTransitionsBuilder {
  const _QuietPageTransitions();

  @override
  Duration get transitionDuration => OrbieMotion.press;

  @override
  Duration get reverseTransitionDuration => OrbieMotion.press;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? child
      : FadeTransition(opacity: animation, child: child);
}
