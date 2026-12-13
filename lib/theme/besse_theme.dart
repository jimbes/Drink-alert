import 'package:material_ui/material_ui.dart';

import 'besse_tokens.dart';

/// Couleurs sémantiques du Besse Design System (contrat de themes.css).
/// Les écrans lisent ces valeurs via `context.besse`, jamais un hex.
@immutable
class BesseSemantic extends ThemeExtension<BesseSemantic> {
  const BesseSemantic({
    required this.surfacePage,
    required this.surfaceCard,
    required this.surfaceSunken,
    required this.surfaceAccentSoft,
    required this.textStrong,
    required this.textBody,
    required this.textMuted,
    required this.textDisabled,
    required this.borderSubtle,
    required this.borderStrong,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
  });

  final Color surfacePage;
  final Color surfaceCard;
  final Color surfaceSunken;
  final Color surfaceAccentSoft;
  final Color textStrong;
  final Color textBody;
  final Color textMuted;
  final Color textDisabled;
  final Color borderSubtle;
  final Color borderStrong;

  /// Fond uniquement (boutons, cartes héro).
  final Color accent;

  /// Texte et traits couleur accent posés sur une surface.
  final Color accentInk;
  final Color accentSoft;

  Color get success => BesseColors.success;
  Color get warning => BesseColors.warning;
  Color get error => BesseColors.error;
  Color get info => BesseColors.info;

  static const light = BesseSemantic(
    surfacePage: BesseColors.paper,
    surfaceCard: BesseColors.white,
    surfaceSunken: BesseColors.paperAlt,
    surfaceAccentSoft: BesseColors.accent100,
    textStrong: BesseColors.ink,
    textBody: BesseColors.ink2,
    textMuted: BesseColors.ink3,
    textDisabled: BesseColors.ink4,
    borderSubtle: BesseColors.line1,
    borderStrong: BesseColors.line2,
    accent: BesseColors.accent500,
    accentInk: BesseColors.accent500,
    accentSoft: BesseColors.accent100,
  );

  static const dark = BesseSemantic(
    surfacePage: BesseColors.night,
    surfaceCard: BesseColors.night1,
    surfaceSunken: BesseColors.night2,
    surfaceAccentSoft: BesseColors.night3,
    textStrong: BesseColors.nightText,
    textBody: BesseColors.nightText2,
    textMuted: BesseColors.nightText3,
    textDisabled: BesseColors.nightText3,
    borderSubtle: BesseColors.night3,
    borderStrong: BesseColors.night4,
    accent: BesseColors.accent400,
    accentInk: BesseColors.accent300,
    accentSoft: BesseColors.night3,
  );

  @override
  BesseSemantic copyWith() => this;

  @override
  BesseSemantic lerp(BesseSemantic? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension BesseContext on BuildContext {
  BesseSemantic get besse => Theme.of(this).extension<BesseSemantic>()!;
}

abstract final class BesseTheme {
  static ThemeData light() => _build(BesseSemantic.light, Brightness.light);
  static ThemeData dark() => _build(BesseSemantic.dark, Brightness.dark);

  static ThemeData _build(BesseSemantic s, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: s.accent,
      onPrimary: BesseColors.textOnAccent,
      primaryContainer: s.accentSoft,
      onPrimaryContainer: s.accentInk,
      secondary: s.accentInk,
      onSecondary: BesseColors.textOnAccent,
      error: BesseColors.error,
      onError: BesseColors.white,
      surface: s.surfaceCard,
      onSurface: s.textStrong,
      onSurfaceVariant: s.textMuted,
      surfaceContainerLowest: s.surfacePage,
      surfaceContainerLow: s.surfacePage,
      surfaceContainer: s.surfaceSunken,
      surfaceContainerHigh: s.surfaceSunken,
      surfaceContainerHighest: s.surfaceSunken,
      outline: s.borderStrong,
      outlineVariant: s.borderSubtle,
    );

    final text = _textTheme(s);
    final controlShape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BesseRadius.button));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: s.surfacePage,
      fontFamily: BesseFonts.text,
      textTheme: text,
      extensions: [s],
      appBarTheme: AppBarTheme(
        backgroundColor: s.surfacePage,
        foregroundColor: s.textStrong,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: s.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BesseRadius.card),
          side: BorderSide(color: s.borderSubtle),
        ),
      ),
      dividerTheme: DividerThemeData(color: s.borderSubtle, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(BesseSpace.controlHeight),
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(BesseSpace.controlHeight),
          foregroundColor: s.accentInk,
          side: BorderSide(color: s.borderStrong),
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: s.accentInk),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BesseRadius.control),
          borderSide: BorderSide(color: s.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BesseRadius.control),
          borderSide: BorderSide(color: s.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BesseRadius.control),
          borderSide: BorderSide(color: s.accentInk, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: s.accent,
          selectedForegroundColor: BesseColors.textOnAccent,
          foregroundColor: s.textBody,
          side: BorderSide(color: s.borderStrong),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: s.surfaceCard,
        indicatorColor: s.accentSoft,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: s.textStrong,
        contentTextStyle: text.bodyMedium?.copyWith(color: s.surfacePage),
        actionTextColor: brightness == Brightness.light
            ? BesseColors.accent300
            : BesseColors.accent500,
      ),
    );
  }

  static TextTheme _textTheme(BesseSemantic s) {
    TextStyle display(double size, double lh) => TextStyle(
        fontFamily: BesseFonts.display,
        fontSize: size,
        height: lh,
        fontWeight: FontWeight.w500,
        color: s.textStrong);
    TextStyle body(double size, double lh, FontWeight w, Color c) => TextStyle(
        fontFamily: BesseFonts.text,
        fontSize: size,
        height: lh,
        fontWeight: w,
        color: c);

    return TextTheme(
      displayLarge: display(57, 1.12),
      displayMedium: display(45, 1.16),
      displaySmall: display(36, 1.22),
      headlineLarge: display(32, 1.25),
      headlineMedium: display(28, 1.29),
      headlineSmall: display(24, 1.33),
      titleLarge: body(22, 1.27, FontWeight.w700, s.textStrong),
      titleMedium: body(16, 1.5, FontWeight.w700, s.textStrong),
      titleSmall: body(14, 1.43, FontWeight.w700, s.textStrong),
      bodyLarge: body(16, 1.5, FontWeight.w400, s.textBody),
      bodyMedium: body(14, 1.43, FontWeight.w400, s.textBody),
      bodySmall: body(12, 1.33, FontWeight.w400, s.textMuted),
      labelLarge: body(14, 1.43, FontWeight.w700, s.textStrong),
      labelMedium: body(12, 1.33, FontWeight.w700, s.textBody),
      labelSmall: body(11, 1.45, FontWeight.w700, s.textMuted)
          .copyWith(letterSpacing: 0.5),
    );
  }
}
