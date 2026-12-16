// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get navTracking => 'Overzicht';

  @override
  String get navProfile => 'Profiel';

  @override
  String get onboardingTitle => 'Je profiel';

  @override
  String get onboardingIntro =>
      'Deze gegevens worden gebruikt om je bloedalcohol te schatten. Ze blijven op dit apparaat.';

  @override
  String get save => 'Opslaan';

  @override
  String get profileSaved => 'Profiel opgeslagen';

  @override
  String get profileTitle => 'Profiel';

  @override
  String get homeTitle => 'Bloedalcohol';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'other': '$units toegevoegd',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Maaltijd toegevoegd';

  @override
  String get chartCaption =>
      'Lichte zone: hoe hoog je waarde kan worden als alcohol sneller in het bloed komt (maaltijden meegerekend, met een minimaal effect) en langzaam wordt afgebroken.';

  @override
  String get disclaimer =>
      'Theoretische schatting, afhankelijk van eten, vermoeidheid en medicijnen. Vervangt geen blaastest. Rijd bij twijfel niet.';

  @override
  String get nowLabel => 'NU';

  @override
  String upTo(String value) {
    return 'tot $value';
  }

  @override
  String get trendRising => 'stijgend';

  @override
  String get trendFalling => 'dalend';

  @override
  String get statusNone => 'Geen alcohol geschat';

  @override
  String statusAbove(String limit) {
    return 'Boven de limiet van $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Gaat boven de limiet van $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Mogelijk boven de limiet van $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Onder de limiet van $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Onder $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Uiterlijk onder $limit';
  }

  @override
  String get backToZero => 'Terug naar 0';

  @override
  String get backToZeroLatest => 'Uiterlijk terug naar 0';

  @override
  String peak(String value) {
    return 'Piek $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Piek $value\n(tot $upper)';
  }

  @override
  String get reached => 'bereikt';

  @override
  String inDuration(String duration) {
    return 'over $duration';
  }

  @override
  String latestAt(String time) {
    return 'uiterlijk $time';
  }

  @override
  String get sessionTitle => 'Huidige sessie';

  @override
  String get cancel => 'Annuleren';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get releaseToCancel => 'Laat los om niets toe te voegen';

  @override
  String get dragHint => 'Sleep omhoog of omlaag, laat los om toe te voegen';

  @override
  String get addOneHint =>
      'Lang indrukken en slepen om de hoeveelheid aan te passen';

  @override
  String get meal => 'Maaltijd';

  @override
  String get customTooltip => 'Andere hoeveelheid, tijd of eerdere maaltijd';

  @override
  String tomorrowAt(String time) {
    return 'morgen $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'gisteren $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count eenheid',
        'other': '$count eenheden',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value adem';
  }

  @override
  String get sex => 'Geslacht';

  @override
  String get female => 'Vrouw';

  @override
  String get male => 'Man';

  @override
  String get valueRequired => 'Verplicht';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Tussen $min en $max $unit';
  }

  @override
  String get age => 'Leeftijd';

  @override
  String get yearsSuffix => 'jaar';

  @override
  String get height => 'Lengte';

  @override
  String get weight => 'Gewicht';

  @override
  String get legalLimit => 'Wettelijke limiet';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high in het bloed = $highBreath in uitgeademde lucht. $low = $lowBreath: lagere limiet voor beginnende of beroepsbestuurders in sommige landen. Controleer de regels van het land waar je rijdt.';
  }

  @override
  String get gramsPerUnit => 'Pure alcohol per eenheid';

  @override
  String get gramsHelp => 'Standaardglas in Nederland: 10 g';

  @override
  String get eliminationTitle => 'Afbraaksnelheid';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Gemiddeld: $avg. Gebruikelijk bereik: $min tot $max';
  }

  @override
  String get precisionTitle => 'Weergegeven precisie';

  @override
  String get precisionHelp =>
      'Met 3 of 4 decimalen verandert de waarde live op het scherm. Dit is alleen de weergaveprecisie: de berekening blijft een schatting.';

  @override
  String get language => 'Taal';

  @override
  String get languageSystem => 'Taal van de telefoon';

  @override
  String get add => 'Toevoegen';

  @override
  String get alcohol => 'Alcohol';

  @override
  String get mealHelp =>
      'Een maaltijd vertraagt de opname van drankjes in de 3 uur erna: de piek is lager en komt later.';

  @override
  String get removeHalf => 'Halve eenheid verwijderen';

  @override
  String get addHalf => 'Halve eenheid toevoegen';

  @override
  String pureAlcohol(String grams) {
    return '$grams g pure alcohol';
  }

  @override
  String get time => 'Tijd';

  @override
  String get duringMeal => 'tijdens een maaltijd';

  @override
  String get delete => 'Verwijderen';

  @override
  String get mealDeleted => 'Maaltijd verwijderd';

  @override
  String get drinkDeleted => 'Drankje verwijderd';

  @override
  String get notifTitle => 'Onder de wettelijke limiet';

  @override
  String notifBody(String limit) {
    return 'Geschat bloedalcoholgehalte onder $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Uiterlijk: $time.';
  }

  @override
  String get notifDisclaimer => 'Dit is een schatting: rijd bij twijfel niet.';

  @override
  String get notifChannel => 'Wettelijke limiet';

  @override
  String get notifChannelDesc =>
      'Meldt wanneer je geschatte bloedalcohol onder de limiet zakt';
}
