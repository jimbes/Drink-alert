// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get navTracking => 'Śledzenie';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingTitle => 'Twój profil';

  @override
  String get onboardingIntro =>
      'Te dane służą do oszacowania stężenia alkoholu we krwi. Pozostają na tym urządzeniu.';

  @override
  String get save => 'Zapisz';

  @override
  String get profileSaved => 'Profil zapisany';

  @override
  String get profileTitle => 'Profil';

  @override
  String get homeTitle => 'Alkohol we krwi';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'other': 'Dodano: $units',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Dodano posiłek';

  @override
  String get chartCaption =>
      'Jasny obszar: do jakiego poziomu może dojść stężenie, jeśli alkohol szybciej przenika do krwi (z uwzględnieniem posiłków, przy minimalnym efekcie) i jest wolno usuwany.';

  @override
  String get disclaimer =>
      'Szacunek teoretyczny, zależny od jedzenia, zmęczenia i leków. Nie zastępuje alkomatu. W razie wątpliwości nie prowadź.';

  @override
  String get nowLabel => 'TERAZ';

  @override
  String upTo(String value) {
    return 'do $value';
  }

  @override
  String get trendRising => 'rośnie';

  @override
  String get trendFalling => 'spada';

  @override
  String get statusNone => 'Brak alkoholu według szacunku';

  @override
  String statusAbove(String limit) {
    return 'Powyżej limitu $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Przekroczy limit $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Możliwie powyżej limitu $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Poniżej limitu $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Poniżej $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Najpóźniej poniżej $limit';
  }

  @override
  String get backToZero => 'Powrót do 0';

  @override
  String get backToZeroLatest => 'Najpóźniej powrót do 0';

  @override
  String peak(String value) {
    return 'Szczyt $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Szczyt $value\n(do $upper)';
  }

  @override
  String get reached => 'osiągnięto';

  @override
  String inDuration(String duration) {
    return 'za $duration';
  }

  @override
  String latestAt(String time) {
    return 'najpóźniej $time';
  }

  @override
  String get sessionTitle => 'Bieżąca sesja';

  @override
  String get cancel => 'Anuluj';

  @override
  String get undo => 'Cofnij';

  @override
  String get releaseToCancel => 'Puść, aby nic nie dodawać';

  @override
  String get dragHint => 'Przeciągnij w górę lub w dół, puść, aby dodać';

  @override
  String get addOneHint => 'Przytrzymaj i przeciągnij, aby zmienić ilość';

  @override
  String get meal => 'Posiłek';

  @override
  String get customTooltip => 'Inna ilość, godzina lub wcześniejszy posiłek';

  @override
  String tomorrowAt(String time) {
    return 'jutro $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'wczoraj $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count jednostka',
        'few': '$count jednostki',
        'many': '$count jednostek',
        'other': '$count jednostki',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value w wydechu';
  }

  @override
  String get sex => 'Płeć';

  @override
  String get female => 'Kobieta';

  @override
  String get male => 'Mężczyzna';

  @override
  String get valueRequired => 'Wymagane';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Od $min do $max $unit';
  }

  @override
  String get age => 'Wiek';

  @override
  String get yearsSuffix => 'lat';

  @override
  String get height => 'Wzrost';

  @override
  String get weight => 'Waga';

  @override
  String get legalLimit => 'Limit prawny';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high we krwi = $highBreath w wydychanym powietrzu. W Polsce limit wynosi $low ($lowBreath). Sprawdź przepisy kraju, w którym prowadzisz.';
  }

  @override
  String get gramsPerUnit => 'Czysty alkohol na jednostkę';

  @override
  String get gramsHelp => 'Porcja standardowa w Polsce: 10 g';

  @override
  String get eliminationTitle => 'Tempo eliminacji';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Średnio: $avg. Typowy zakres: od $min do $max';
  }

  @override
  String get precisionTitle => 'Dokładność wyświetlania';

  @override
  String get precisionHelp =>
      'Przy 3 lub 4 miejscach po przecinku wartość zmienia się na ekranie na bieżąco. To tylko dokładność wyświetlania: obliczenie pozostaje szacunkiem.';

  @override
  String get language => 'Język';

  @override
  String get languageSystem => 'Język telefonu';

  @override
  String get add => 'Dodaj';

  @override
  String get alcohol => 'Alkohol';

  @override
  String get mealHelp =>
      'Posiłek spowalnia wchłanianie napojów wypitych w ciągu kolejnych 3 h: szczyt jest niższy i późniejszy.';

  @override
  String get removeHalf => 'Odejmij pół jednostki';

  @override
  String get addHalf => 'Dodaj pół jednostki';

  @override
  String pureAlcohol(String grams) {
    return '$grams g czystego alkoholu';
  }

  @override
  String get time => 'Godzina';

  @override
  String get duringMeal => 'podczas posiłku';

  @override
  String get delete => 'Usuń';

  @override
  String get mealDeleted => 'Usunięto posiłek';

  @override
  String get drinkDeleted => 'Usunięto napój';

  @override
  String get notifTitle => 'Poniżej limitu prawnego';

  @override
  String notifBody(String limit) {
    return 'Szacowane stężenie alkoholu poniżej $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Najpóźniej: $time.';
  }

  @override
  String get notifDisclaimer =>
      'To tylko szacunek: w razie wątpliwości nie prowadź.';

  @override
  String get notifChannel => 'Limit prawny';

  @override
  String get notifChannelDesc =>
      'Powiadamia, gdy szacowane stężenie alkoholu spadnie poniżej limitu';
}
