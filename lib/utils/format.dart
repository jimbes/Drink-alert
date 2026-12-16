import 'dart:ui' show Locale;

import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// Langue des formats et des textes hors widgets (notification).
/// Réglée par l'état de l'appli ([applyFormatLocale]) ; français par défaut.
Locale _locale = const Locale('fr', 'FR');
AppLocalizations _l10n = lookupAppLocalizations(_locale);
String _intlLocale = 'fr_FR';
String _dateLocale = 'fr_FR';

/// Textes traduits dans la langue courante.
AppLocalizations get l10n => _l10n;

/// Langue et pays courants.
Locale get formatLocale => _locale;

void applyFormatLocale(Locale locale) {
  _locale = locale;
  _l10n = lookupAppLocalizations(locale);
  // Variante régionale si intl la connaît (fr_CH, en_US…), sinon la langue.
  _intlLocale = Intl.verifiedLocale(
      locale.toString(), NumberFormat.localeExists,
      onFailure: (_) => locale.languageCode)!;
  // Les formats de date demandent initializeDateFormatting() (main).
  _dateLocale = Intl.verifiedLocale(locale.toString(), DateFormat.localeExists,
      onFailure: (_) => locale.languageCode)!;
}

/// « 0,42 » en français, « 0.42 » en anglais.
String formatNumber(double v, int digits) => NumberFormat.decimalPatternDigits(
        locale: _intlLocale, decimalDigits: digits)
    .format(v);

/// Nombre saisi ou affiché tel quel : « 75 », « 0,15 ».
String formatPlain(num v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  final sep = NumberFormat.decimalPattern(_intlLocale).symbols.DECIMAL_SEP;
  return v.toString().replaceAll('.', sep);
}

/// Valeur et unité insécables : jamais de retour à la ligne dans
/// « 0,50 g/L » (espace insécable, liaison de mots autour de la barre).
const _gl = '\u00A0g\u2060/\u2060L';
const _mgl = '\u00A0mg\u2060/\u2060L';

/// « 0,42 g/L », ou « 0,423 g/L » avec [decimals] = 3.
String formatBac(double bac, {int decimals = 2}) =>
    '${formatNumber(bac, decimals)}$_gl';

/// Équivalent dans l'air expiré (éthylotest), en mg/L, sans unité d'air :
/// g/L de sang ÷ 2.
String formatBreathValue(double bac, {int decimals = 2}) =>
    '${formatNumber(bac / 2, decimals)}$_mgl';

/// « 0,25 mg/L d'air »
String formatBreath(double bac, {int decimals = 2}) =>
    _l10n.breath(formatBreathValue(bac, decimals: decimals));

/// Seuil légal dans les deux unités : « 0,50 g/L (0,25 mg/L d'air) ».
String formatLimit(double limit) =>
    '${formatBac(limit)} (${formatBreath(limit)})';

/// « 1 », « 0,5 », « 1,5 »
String formatUnits(double units) {
  // Arrondi au dixième d'abord : 1,3 × 10 g donne 13, pas « 13,0 ».
  final r = (units * 10).round() / 10;
  return r == r.roundToDouble() ? r.toStringAsFixed(0) : formatNumber(r, 1);
}

/// Forme grammaticale du mot « unité » pour [units] (arrondi au dixième).
/// Français : singulier jusqu'à 1,9. Polonais : 1 jednostka, 2 à 4
/// jednostki, 5 jednostek, décimales jednostki. Ailleurs : singulier pour 1.
String pluralForm(double units, String language) {
  final r = (units * 10).round() / 10;
  final isInt = r == r.roundToDouble();
  final i = r.truncate();
  switch (language) {
    case 'fr':
      return i < 2 ? 'one' : 'other';
    case 'pl':
      if (!isInt) return 'other';
      if (i == 1) return 'one';
      final m10 = i % 10, m100 = i % 100;
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'few';
      return 'many';
    default:
      return isInt && i == 1 ? 'one' : 'other';
  }
}

/// « 1 unité », « 1,5 unité », « 2 unités »
String unitsLabel(double units) =>
    _l10n.units(formatUnits(units), pluralForm(units, _locale.languageCode));

/// « 1 unité ajoutée », « 2 unités ajoutées »
String unitsAddedLabel(double units) => _l10n.unitsAdded(
    unitsLabel(units), pluralForm(units, _locale.languageCode));

/// Heure seule : « 23:45 », « 11:45 PM » aux États-Unis.
String formatClock(DateTime t) => DateFormat.jm(_dateLocale).format(t);

/// Heure pleine pour l'axe du graphique : « 23:00 », « 11 PM ».
String formatHourTick(DateTime t) {
  final twelveHours =
      DateFormat.jm(_dateLocale).pattern?.contains('a') ?? false;
  return twelveHours
      ? DateFormat.j(_dateLocale).format(t)
      : DateFormat.Hm(_dateLocale).format(t);
}

/// « 23:45 », ou « demain 01:10 » si le jour diffère de [reference].
String formatTime(DateTime t, {DateTime? reference}) {
  final hm = formatClock(t);
  final ref = reference ?? DateTime.now();
  final dayDiff = DateTime(t.year, t.month, t.day)
      .difference(DateTime(ref.year, ref.month, ref.day))
      .inDays;
  if (dayDiff == 1) return _l10n.tomorrowAt(hm);
  if (dayDiff == -1) return _l10n.yesterdayAt(hm);
  if (dayDiff != 0) return '${DateFormat.MMMd(_dateLocale).format(t)} $hm';
  return hm;
}

/// « 2 h 15 min », « 40 min »
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  if (h == 0) return '$m min';
  if (m == 0) return '$h h';
  return '$h h ${m.toString().padLeft(2, '0')} min';
}
