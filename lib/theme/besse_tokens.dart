import 'package:flutter/animation.dart';

/// Tokens du Besse Design System (tokens/colors.css, spacing.css,
/// typography.css, motion.css). Ne pas écrire de valeur en dur ailleurs :
/// passer par ce fichier ou par le thème.
abstract final class BesseColors {
  // Neutres — clair
  static const paper = Color(0xFFF7F7F5);
  static const paperAlt = Color(0xFFEEEEEB);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF171A19);
  static const ink2 = Color(0xFF4A504D);
  static const ink3 = Color(0xFF676E6B);
  static const ink4 = Color(0xFFA9AFAC);
  static const line1 = Color(0xFFE4E5E2);
  static const line2 = Color(0xFFD8DAD6);

  // Neutres — sombre
  static const night = Color(0xFF16191C);
  static const night1 = Color(0xFF1B1F21);
  static const night2 = Color(0xFF232729);
  static const night3 = Color(0xFF2E3335);
  static const night4 = Color(0xFF3C4245);
  static const nightText = Color(0xFFF2F3F1);
  static const nightText2 = Color(0xFFA9AFAC);
  static const nightText3 = Color(0xFF8D9490);

  // Accent — forest, seule couleur de marque
  static const accent600 = Color(0xFF163027);
  static const accent500 = Color(0xFF1F4034);
  static const accent400 = Color(0xFF33604E);
  static const accent300 = Color(0xFF7FAE99);
  static const accent100 = Color(0xFFE8EDEA);
  static const accent050 = Color(0xFFF1F5F3);

  static const textOnAccent = Color(0xFFFFFFFF);
  static const textOnAccentMuted = Color(0xFFD6E3DC);

  // Statuts — uniquement pour signaler un état
  static const success = Color(0xFF2E7D5B);
  static const error = Color(0xFFB3261E);
  static const warning = Color(0xFFB4762B);
  static const info = Color(0xFF2B5D8A);
}

abstract final class BesseSpace {
  static const s1 = 4.0;
  static const s2 = 6.0;
  static const s3 = 8.0;
  static const s4 = 12.0;
  static const s5 = 14.0;
  static const s6 = 16.0;
  static const s7 = 20.0;
  static const s8 = 24.0;
  static const s9 = 32.0;
  static const s10 = 40.0;
  static const s11 = 64.0;
  static const screenPadding = 16.0;
  static const controlHeight = 48.0;
  static const tapTarget = 44.0;
}

abstract final class BesseRadius {
  static const xs = 4.0;
  static const sm = 6.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 20.0;
  static const card = lg;
  static const control = 10.0;
  static const button = 10.0;
}

abstract final class BesseFonts {
  static const display = 'Newsreader';
  static const text = 'Mulish';
}

abstract final class BesseMotion {
  static const instant = Duration(milliseconds: 90);
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 320);
  static const standard = Cubic(0.2, 0, 0, 1);
}
