// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get navTracking => 'Översikt';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingTitle => 'Din profil';

  @override
  String get onboardingIntro =>
      'Uppgifterna används för att uppskatta din alkoholhalt i blodet. De stannar på den här enheten.';

  @override
  String get save => 'Spara';

  @override
  String get profileSaved => 'Profilen har sparats';

  @override
  String get profileTitle => 'Profil';

  @override
  String get homeTitle => 'Alkoholhalt';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$units tillagd',
        'other': '$units tillagda',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Måltid tillagd';

  @override
  String get chartCaption =>
      'Ljust område: hur högt halten kan bli om alkoholen når blodet snabbare (måltider medräknade, med minimal effekt) och förbränns långsamt.';

  @override
  String get disclaimer =>
      'Teoretisk uppskattning som varierar med mat, trötthet och läkemedel. Den ersätter inte ett alkotest. Kör inte om du är osäker.';

  @override
  String get nowLabel => 'NU';

  @override
  String upTo(String value) {
    return 'upp till $value';
  }

  @override
  String get trendRising => 'stigande';

  @override
  String get trendFalling => 'sjunkande';

  @override
  String get statusNone => 'Ingen alkohol beräknad';

  @override
  String statusAbove(String limit) {
    return 'Över gränsen $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Kommer att överskrida gränsen $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Kanske över gränsen $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Under gränsen $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Under $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Senast under $limit';
  }

  @override
  String get backToZero => 'Tillbaka till 0';

  @override
  String get backToZeroLatest => 'Senast tillbaka till 0';

  @override
  String peak(String value) {
    return 'Topp $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Topp $value\n(upp till $upper)';
  }

  @override
  String get reached => 'uppnådd';

  @override
  String inDuration(String duration) {
    return 'om $duration';
  }

  @override
  String latestAt(String time) {
    return 'senast $time';
  }

  @override
  String get sessionTitle => 'Pågående';

  @override
  String get cancel => 'Avbryt';

  @override
  String get undo => 'Ångra';

  @override
  String get releaseToCancel => 'Släpp för att inte lägga till något';

  @override
  String get dragHint => 'Dra uppåt eller nedåt, släpp för att lägga till';

  @override
  String get addOneHint => 'Tryck länge och dra för att ändra mängden';

  @override
  String get meal => 'Måltid';

  @override
  String get customTooltip => 'Annan mängd, tid eller tidigare måltid';

  @override
  String tomorrowAt(String time) {
    return 'i morgon $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'i går $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count enhet',
        'other': '$count enheter',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value utandningsluft';
  }

  @override
  String get sex => 'Kön';

  @override
  String get female => 'Kvinna';

  @override
  String get male => 'Man';

  @override
  String get valueRequired => 'Obligatoriskt';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Mellan $min och $max $unit';
  }

  @override
  String get age => 'Ålder';

  @override
  String get yearsSuffix => 'år';

  @override
  String get height => 'Längd';

  @override
  String get weight => 'Vikt';

  @override
  String get legalLimit => 'Gränsvärde';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high i blodet = $highBreath i utandningsluften. I Sverige är gränsen $low ($lowBreath). Kontrollera reglerna i landet där du kör.';
  }

  @override
  String get gramsPerUnit => 'Ren alkohol per enhet';

  @override
  String get gramsHelp => 'Standardglas i Sverige: 12 g';

  @override
  String get eliminationTitle => 'Förbränningstakt';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Genomsnitt: $avg. Vanligt intervall: $min till $max';
  }

  @override
  String get precisionTitle => 'Visad precision';

  @override
  String get precisionHelp =>
      'Med 3 eller 4 decimaler ändras värdet på skärmen i realtid. Det gäller bara visningen: beräkningen är fortfarande en uppskattning.';

  @override
  String get language => 'Språk';

  @override
  String get languageSystem => 'Telefonens språk';

  @override
  String get add => 'Lägg till';

  @override
  String get alcohol => 'Alkohol';

  @override
  String get mealHelp =>
      'En måltid gör att drycker som tas inom 3 h tas upp långsammare: toppen blir lägre och kommer senare.';

  @override
  String get removeHalf => 'Ta bort en halv enhet';

  @override
  String get addHalf => 'Lägg till en halv enhet';

  @override
  String pureAlcohol(String grams) {
    return '$grams g ren alkohol';
  }

  @override
  String get time => 'Tid';

  @override
  String get duringMeal => 'under en måltid';

  @override
  String get delete => 'Ta bort';

  @override
  String get mealDeleted => 'Måltid borttagen';

  @override
  String get drinkDeleted => 'Dryck borttagen';

  @override
  String get notifTitle => 'Under gränsvärdet';

  @override
  String notifBody(String limit) {
    return 'Beräknad alkoholhalt under $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Senast: $time.';
  }

  @override
  String get notifDisclaimer =>
      'Det är en uppskattning: kör inte om du är osäker.';

  @override
  String get notifChannel => 'Gränsvärde';

  @override
  String get notifChannelDesc =>
      'Meddelar när den beräknade alkoholhalten sjunker under gränsen';
}
