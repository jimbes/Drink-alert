// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get navTracking => 'Monitoraggio';

  @override
  String get navProfile => 'Profilo';

  @override
  String get onboardingTitle => 'Il tuo profilo';

  @override
  String get onboardingIntro =>
      'Questi dati servono a stimare il tuo tasso alcolemico. Restano su questo dispositivo.';

  @override
  String get save => 'Salva';

  @override
  String get profileSaved => 'Profilo salvato';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get homeTitle => 'Alcolemia';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$units aggiunta',
        'other': '$units aggiunte',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Pasto aggiunto';

  @override
  String get chartCaption =>
      'Zona chiara: fin dove può arrivare il tasso se l\'alcol passa più in fretta nel sangue (pasti compresi, con un effetto minimo) e viene eliminato lentamente.';

  @override
  String get disclaimer =>
      'Stima teorica, che varia con l\'alimentazione, la stanchezza e i farmaci. Non sostituisce un etilometro. Nel dubbio, non guidare.';

  @override
  String get nowLabel => 'ADESSO';

  @override
  String upTo(String value) {
    return 'fino a $value';
  }

  @override
  String get trendRising => 'in aumento';

  @override
  String get trendFalling => 'in calo';

  @override
  String get statusNone => 'Nessun alcol stimato';

  @override
  String statusAbove(String limit) {
    return 'Sopra il limite di $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Supererà il limite di $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Forse sopra il limite di $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Sotto il limite di $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Sotto $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Sotto $limit al più tardi';
  }

  @override
  String get backToZero => 'Ritorno a 0';

  @override
  String get backToZeroLatest => 'Ritorno a 0 al più tardi';

  @override
  String peak(String value) {
    return 'Picco $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Picco $value\n(fino a $upper)';
  }

  @override
  String get reached => 'raggiunto';

  @override
  String inDuration(String duration) {
    return 'tra $duration';
  }

  @override
  String latestAt(String time) {
    return 'al più tardi $time';
  }

  @override
  String get sessionTitle => 'In corso';

  @override
  String get cancel => 'Annulla';

  @override
  String get undo => 'Annulla';

  @override
  String get releaseToCancel => 'Rilascia per non aggiungere nulla';

  @override
  String get dragHint => 'Trascina su o giù, rilascia per aggiungere';

  @override
  String get addOneHint => 'Tieni premuto e trascina per regolare la quantità';

  @override
  String get meal => 'Pasto';

  @override
  String get customTooltip => 'Altra quantità, ora o pasto precedente';

  @override
  String tomorrowAt(String time) {
    return 'domani $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'ieri $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count unità',
        'other': '$count unità',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value di aria';
  }

  @override
  String get sex => 'Sesso';

  @override
  String get female => 'Donna';

  @override
  String get male => 'Uomo';

  @override
  String get valueRequired => 'Obbligatorio';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Tra $min e $max $unit';
  }

  @override
  String get age => 'Età';

  @override
  String get yearsSuffix => 'anni';

  @override
  String get height => 'Altezza';

  @override
  String get weight => 'Peso';

  @override
  String get legalLimit => 'Limite legale';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high nel sangue = $highBreath di aria espirata. $low = $lowBreath: limite più basso per neopatentati o conducenti professionali in alcuni paesi. Verifica le regole del paese in cui guidi.';
  }

  @override
  String get gramsPerUnit => 'Alcol puro per unità';

  @override
  String get gramsHelp => 'Unità alcolica standard in Italia: 12 g';

  @override
  String get eliminationTitle => 'Velocità di eliminazione';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Media: $avg. Intervallo abituale: da $min a $max';
  }

  @override
  String get precisionTitle => 'Precisione del tasso mostrato';

  @override
  String get precisionHelp =>
      'Con 3 o 4 decimali, il tasso cambia sullo schermo in tempo reale. È solo la precisione di visualizzazione: il calcolo resta una stima.';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Lingua del telefono';

  @override
  String get add => 'Aggiungi';

  @override
  String get alcohol => 'Alcol';

  @override
  String get mealHelp =>
      'Un pasto rallenta l\'assorbimento delle bevande prese nelle 3 h successive: il picco è più basso e arriva più tardi.';

  @override
  String get removeHalf => 'Togli mezza unità';

  @override
  String get addHalf => 'Aggiungi mezza unità';

  @override
  String pureAlcohol(String grams) {
    return '$grams g di alcol puro';
  }

  @override
  String get time => 'Ora';

  @override
  String get duringMeal => 'durante un pasto';

  @override
  String get delete => 'Elimina';

  @override
  String get mealDeleted => 'Pasto eliminato';

  @override
  String get drinkDeleted => 'Bevanda eliminata';

  @override
  String get notifTitle => 'Sotto il limite legale';

  @override
  String notifBody(String limit) {
    return 'Alcolemia stimata sotto $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Al più tardi: $time.';
  }

  @override
  String get notifDisclaimer => 'È una stima: nel dubbio, non guidare.';

  @override
  String get notifChannel => 'Limite legale';

  @override
  String get notifChannelDesc =>
      'Avvisa quando l\'alcolemia stimata scende sotto il limite';
}
