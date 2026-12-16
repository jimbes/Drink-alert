// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navTracking => 'Verlauf';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingTitle => 'Ihr Profil';

  @override
  String get onboardingIntro =>
      'Diese Angaben dienen zur Schätzung Ihres Blutalkohols. Sie bleiben auf diesem Gerät.';

  @override
  String get save => 'Speichern';

  @override
  String get profileSaved => 'Profil gespeichert';

  @override
  String get profileTitle => 'Profil';

  @override
  String get homeTitle => 'Blutalkohol';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'other': '$units hinzugefügt',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Mahlzeit hinzugefügt';

  @override
  String get chartCaption =>
      'Heller Bereich: so hoch kann der Wert steigen, wenn der Alkohol schneller ins Blut gelangt (Mahlzeiten berücksichtigt, mit minimaler Wirkung) und langsam abgebaut wird.';

  @override
  String get disclaimer =>
      'Theoretische Schätzung, abhängig von Ernährung, Müdigkeit und Medikamenten. Sie ersetzt keinen Alkoholtest. Im Zweifel nicht fahren.';

  @override
  String get nowLabel => 'JETZT';

  @override
  String upTo(String value) {
    return 'bis zu $value';
  }

  @override
  String get trendRising => 'steigend';

  @override
  String get trendFalling => 'sinkend';

  @override
  String get statusNone => 'Kein Alkohol geschätzt';

  @override
  String statusAbove(String limit) {
    return 'Über dem Grenzwert von $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Wird den Grenzwert von $limit überschreiten';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Möglicherweise über dem Grenzwert von $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Unter dem Grenzwert von $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Unter $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Spätestens unter $limit';
  }

  @override
  String get backToZero => 'Zurück auf 0';

  @override
  String get backToZeroLatest => 'Spätestens zurück auf 0';

  @override
  String peak(String value) {
    return 'Spitze $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Spitze $value\n(bis zu $upper)';
  }

  @override
  String get reached => 'erreicht';

  @override
  String inDuration(String duration) {
    return 'in $duration';
  }

  @override
  String latestAt(String time) {
    return 'spätestens $time';
  }

  @override
  String get sessionTitle => 'Aktuell';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get releaseToCancel => 'Loslassen, um nichts hinzuzufügen';

  @override
  String get dragHint =>
      'Nach oben oder unten ziehen, zum Hinzufügen loslassen';

  @override
  String get addOneHint => 'Lange drücken und ziehen, um die Menge anzupassen';

  @override
  String get meal => 'Mahlzeit';

  @override
  String get customTooltip => 'Andere Menge, Uhrzeit oder frühere Mahlzeit';

  @override
  String tomorrowAt(String time) {
    return 'morgen $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'gestern $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count Einheit',
        'other': '$count Einheiten',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value Atemluft';
  }

  @override
  String get sex => 'Geschlecht';

  @override
  String get female => 'Frau';

  @override
  String get male => 'Mann';

  @override
  String get valueRequired => 'Pflichtfeld';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Zwischen $min und $max $unit';
  }

  @override
  String get age => 'Alter';

  @override
  String get yearsSuffix => 'Jahre';

  @override
  String get height => 'Größe';

  @override
  String get weight => 'Gewicht';

  @override
  String get legalLimit => 'Grenzwert';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high im Blut = $highBreath in der Atemluft. $low = $lowBreath: niedrigerer Grenzwert für Fahranfänger oder Berufsfahrer in einigen Ländern. Prüfen Sie die Regeln des Landes, in dem Sie fahren.';
  }

  @override
  String get gramsPerUnit => 'Reiner Alkohol pro Einheit';

  @override
  String get gramsHelp => 'Standardglas: etwa 10 bis 12 g';

  @override
  String get eliminationTitle => 'Abbaurate';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Durchschnitt: $avg. Üblicher Bereich: $min bis $max';
  }

  @override
  String get precisionTitle => 'Angezeigte Genauigkeit';

  @override
  String get precisionHelp =>
      'Mit 3 oder 4 Nachkommastellen ändert sich der Wert live auf dem Bildschirm. Das ist nur die Anzeigegenauigkeit: Die Berechnung bleibt eine Schätzung.';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Sprache des Telefons';

  @override
  String get add => 'Hinzufügen';

  @override
  String get alcohol => 'Alkohol';

  @override
  String get mealHelp =>
      'Eine Mahlzeit verlangsamt die Aufnahme der Getränke in den folgenden 3 h: Die Spitze ist niedriger und kommt später.';

  @override
  String get removeHalf => 'Eine halbe Einheit entfernen';

  @override
  String get addHalf => 'Eine halbe Einheit hinzufügen';

  @override
  String pureAlcohol(String grams) {
    return '$grams g reiner Alkohol';
  }

  @override
  String get time => 'Uhrzeit';

  @override
  String get duringMeal => 'während einer Mahlzeit';

  @override
  String get delete => 'Löschen';

  @override
  String get mealDeleted => 'Mahlzeit gelöscht';

  @override
  String get drinkDeleted => 'Getränk gelöscht';

  @override
  String get notifTitle => 'Unter dem Grenzwert';

  @override
  String notifBody(String limit) {
    return 'Geschätzter Blutalkohol unter $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Spätestens: $time.';
  }

  @override
  String get notifDisclaimer =>
      'Dies ist eine Schätzung: Im Zweifel nicht fahren.';

  @override
  String get notifChannel => 'Grenzwert';

  @override
  String get notifChannelDesc =>
      'Meldet, wenn der geschätzte Blutalkohol unter den Grenzwert fällt';
}
