// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navTracking => 'Tracking';

  @override
  String get navProfile => 'Profile';

  @override
  String get onboardingTitle => 'Your profile';

  @override
  String get onboardingIntro =>
      'This information is used to estimate your blood alcohol level. It stays on this device.';

  @override
  String get save => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileTitle => 'Profile';

  @override
  String get homeTitle => 'Blood alcohol';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'other': '$units added',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Meal added';

  @override
  String get chartCaption =>
      'Light area: how high your level could go if alcohol reaches the blood faster (meals included, with a minimal effect) and is eliminated slowly.';

  @override
  String get disclaimer =>
      'Theoretical estimate that varies with food, tiredness and medication. It does not replace a breathalyser. If in doubt, do not drive.';

  @override
  String get nowLabel => 'NOW';

  @override
  String upTo(String value) {
    return 'up to $value';
  }

  @override
  String get trendRising => 'rising';

  @override
  String get trendFalling => 'falling';

  @override
  String get statusNone => 'No alcohol estimated';

  @override
  String statusAbove(String limit) {
    return 'Above the $limit limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Will exceed the $limit limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Possibly above the $limit limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Below the $limit limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Below $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Below $limit at the latest';
  }

  @override
  String get backToZero => 'Back to 0';

  @override
  String get backToZeroLatest => 'Back to 0 at the latest';

  @override
  String peak(String value) {
    return 'Peak $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Peak $value\n(up to $upper)';
  }

  @override
  String get reached => 'reached';

  @override
  String inDuration(String duration) {
    return 'in $duration';
  }

  @override
  String latestAt(String time) {
    return 'at the latest $time';
  }

  @override
  String get sessionTitle => 'Current session';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get releaseToCancel => 'Release to add nothing';

  @override
  String get dragHint => 'Drag up or down, release to add';

  @override
  String get addOneHint => 'Long press then drag to adjust the amount';

  @override
  String get meal => 'Meal';

  @override
  String get customTooltip => 'Other amount, time or earlier meal';

  @override
  String tomorrowAt(String time) {
    return 'tomorrow $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'yesterday $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count unit',
        'other': '$count units',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value of breath';
  }

  @override
  String get sex => 'Sex';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get valueRequired => 'Required';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Between $min and $max $unit';
  }

  @override
  String get age => 'Age';

  @override
  String get yearsSuffix => 'years';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get legalLimit => 'Legal limit';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high in blood = $highBreath in exhaled air. $low = $lowBreath: lower limit for novice or professional drivers in some countries. Check the rules where you drive.';
  }

  @override
  String get gramsPerUnit => 'Pure alcohol per unit';

  @override
  String get gramsHelp =>
      'Standard drink: 8 g in the UK, 14 g in the US, 10 g in most of Europe';

  @override
  String get eliminationTitle => 'Elimination rate';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Average: $avg. Usual range: $min to $max';
  }

  @override
  String get precisionTitle => 'Displayed precision';

  @override
  String get precisionHelp =>
      'With 3 or 4 decimals, the level changes on screen in real time. This is display precision only: the calculation remains an estimate.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get add => 'Add';

  @override
  String get alcohol => 'Alcohol';

  @override
  String get mealHelp =>
      'A meal slows the absorption of drinks taken within the next 3 h: the peak is lower and later.';

  @override
  String get removeHalf => 'Remove half a unit';

  @override
  String get addHalf => 'Add half a unit';

  @override
  String pureAlcohol(String grams) {
    return '$grams g of pure alcohol';
  }

  @override
  String get time => 'Time';

  @override
  String get duringMeal => 'during a meal';

  @override
  String get delete => 'Delete';

  @override
  String get mealDeleted => 'Meal deleted';

  @override
  String get drinkDeleted => 'Drink deleted';

  @override
  String get notifTitle => 'Below the legal limit';

  @override
  String notifBody(String limit) {
    return 'Estimated blood alcohol below $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'At the latest: $time.';
  }

  @override
  String get notifDisclaimer =>
      'This is an estimate: if in doubt, do not drive.';

  @override
  String get notifChannel => 'Legal limit';

  @override
  String get notifChannelDesc =>
      'Alerts you when your estimated blood alcohol drops below the limit';
}
