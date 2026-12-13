import 'package:intl/intl.dart';

String _fr(double v, int digits) =>
    v.toStringAsFixed(digits).replaceAll('.', ',');

/// « 0,42 g/L », ou « 0,423 g/L » avec [decimals] = 3.
String formatBac(double bac, {int decimals = 2}) => '${_fr(bac, decimals)} g/L';

/// Équivalent dans l'air expiré (éthylotest) : g/L de sang ÷ 2 = mg/L d'air.
String formatBreath(double bac, {int decimals = 2}) =>
    '${_fr(bac / 2, decimals)} mg/L d\'air';

/// Seuil légal dans les deux unités françaises :
/// « 0,50 g/L (0,25 mg/L d'air) ».
String formatLimit(double limit) =>
    '${formatBac(limit)} (${formatBreath(limit)})';

/// « 1 », « 0,5 », « 1,5 »
String formatUnits(double units) =>
    units == units.roundToDouble() ? units.toStringAsFixed(0) : _fr(units, 1);

String unitsLabel(double units) =>
    '${formatUnits(units)} ${units > 1 ? 'unités' : 'unité'}';

/// « 23:45 », ou « demain 01:10 » si le jour diffère de [reference].
String formatTime(DateTime t, {DateTime? reference}) {
  final hm = DateFormat.Hm('fr_FR').format(t);
  final ref = reference ?? DateTime.now();
  final dayDiff = DateTime(t.year, t.month, t.day)
      .difference(DateTime(ref.year, ref.month, ref.day))
      .inDays;
  if (dayDiff == 1) return 'demain $hm';
  if (dayDiff == -1) return 'hier $hm';
  if (dayDiff != 0) return '${DateFormat('d MMM', 'fr_FR').format(t)} $hm';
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

/// « Samedi 12 décembre »
String formatDay(DateTime t) {
  final s = DateFormat('EEEE d MMMM', 'fr_FR').format(t);
  return s[0].toUpperCase() + s.substring(1);
}
