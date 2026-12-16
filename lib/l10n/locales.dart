import 'dart:ui' show Locale;

import 'app_localizations.dart';

/// Langues de l'interface, dans l'ordre du sélecteur, avec leur nom
/// dans la langue elle-même.
const languageNames = <String, String>{
  'fr': 'Français',
  'en': 'English',
  'es': 'Español',
  'pt': 'Português',
  'it': 'Italiano',
  'de': 'Deutsch',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'sv': 'Svenska',
};

/// Pays retenu quand le téléphone n'en indique pas pour la langue choisie.
const _defaultCountry = <String, String>{
  'fr': 'FR',
  'en': 'GB',
  'es': 'ES',
  'pt': 'PT',
  'it': 'IT',
  'de': 'DE',
  'nl': 'NL',
  'pl': 'PL',
  'sv': 'SE',
};

/// Langue de repli quand celle du téléphone n'est pas traduite.
const fallbackLanguage = 'en';

bool _supported(String language) =>
    AppLocalizations.supportedLocales.any((l) => l.languageCode == language);

/// Langue et pays de l'appli.
///
/// [language] : choix fait dans le profil, null pour suivre le téléphone.
/// Le pays du téléphone est gardé quand sa langue est celle retenue : il
/// règle les formats (heure sur 12 h aux États-Unis, virgule ou point) et
/// les réglages par défaut ([regionalDefaults]).
Locale resolveAppLocale(String? language, List<Locale> deviceLocales) {
  String? lang = language != null && _supported(language) ? language : null;
  lang ??= deviceLocales
      .map((l) => l.languageCode)
      .firstWhere(_supported, orElse: () => fallbackLanguage);
  final device = deviceLocales.where((l) => l.languageCode == lang).firstOrNull;
  final country = device?.countryCode;
  return Locale(lang,
      country != null && country.isNotEmpty ? country : _defaultCountry[lang]);
}

/// Réglages proposés à la création du profil, selon le pays.
///
/// - Seuil : 0,2 g/L en Pologne et en Suède, 0,5 g/L ailleurs. Aux
///   États-Unis et dans la plus grande partie du Royaume-Uni la limite
///   légale est 0,8 g/L : 0,5 reste plus prudent.
/// - Verre standard : 14 g aux États-Unis, 8 g au Royaume-Uni, 12 g en
///   Suède et en Italie, 10 g ailleurs.
({double legalLimit, double gramsPerUnit}) regionalDefaults(Locale locale) {
  final country = locale.countryCode ?? _defaultCountry[locale.languageCode];
  final legalLimit = switch (country) { 'PL' || 'SE' => 0.2, _ => 0.5 };
  final gramsPerUnit = switch (country) {
    'US' => 14.0,
    'GB' => 8.0,
    'SE' || 'IT' => 12.0,
    _ => 10.0,
  };
  return (legalLimit: legalLimit, gramsPerUnit: gramsPerUnit);
}
