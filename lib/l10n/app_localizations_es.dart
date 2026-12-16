// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navTracking => 'Seguimiento';

  @override
  String get navProfile => 'Perfil';

  @override
  String get onboardingTitle => 'Tu perfil';

  @override
  String get onboardingIntro =>
      'Estos datos sirven para estimar tu alcoholemia. Se quedan en este dispositivo.';

  @override
  String get save => 'Guardar';

  @override
  String get profileSaved => 'Perfil guardado';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get homeTitle => 'Alcoholemia';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$units añadida',
        'other': '$units añadidas',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Comida añadida';

  @override
  String get chartCaption =>
      'Zona clara: hasta dónde puede llegar la tasa si el alcohol pasa más rápido a la sangre (comidas incluidas, con un efecto mínimo) y se elimina despacio.';

  @override
  String get disclaimer =>
      'Estimación teórica, que varía según la alimentación, el cansancio y los medicamentos. No sustituye a un alcoholímetro. Ante la duda, no conduzcas.';

  @override
  String get nowLabel => 'AHORA';

  @override
  String upTo(String value) {
    return 'hasta $value';
  }

  @override
  String get trendRising => 'en aumento';

  @override
  String get trendFalling => 'en descenso';

  @override
  String get statusNone => 'Sin alcohol estimado';

  @override
  String statusAbove(String limit) {
    return 'Por encima del límite de $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Superará el límite de $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Quizá por encima del límite de $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Por debajo del límite de $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Por debajo de $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Por debajo de $limit como muy tarde';
  }

  @override
  String get backToZero => 'Vuelta a 0';

  @override
  String get backToZeroLatest => 'Vuelta a 0 como muy tarde';

  @override
  String peak(String value) {
    return 'Pico $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Pico $value\n(hasta $upper)';
  }

  @override
  String get reached => 'alcanzado';

  @override
  String inDuration(String duration) {
    return 'en $duration';
  }

  @override
  String latestAt(String time) {
    return 'como muy tarde $time';
  }

  @override
  String get sessionTitle => 'En curso';

  @override
  String get cancel => 'Cancelar';

  @override
  String get undo => 'Deshacer';

  @override
  String get releaseToCancel => 'Suelta para no añadir nada';

  @override
  String get dragHint =>
      'Desliza hacia arriba o hacia abajo, suelta para añadir';

  @override
  String get addOneHint => 'Mantén pulsado y desliza para ajustar la cantidad';

  @override
  String get meal => 'Comida';

  @override
  String get customTooltip => 'Otra cantidad, hora o comida anterior';

  @override
  String tomorrowAt(String time) {
    return 'mañana $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'ayer $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count unidad',
        'other': '$count unidades',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value en aire';
  }

  @override
  String get sex => 'Sexo';

  @override
  String get female => 'Mujer';

  @override
  String get male => 'Hombre';

  @override
  String get valueRequired => 'Obligatorio';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Entre $min y $max $unit';
  }

  @override
  String get age => 'Edad';

  @override
  String get yearsSuffix => 'años';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get legalLimit => 'Límite legal';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high en sangre = $highBreath en aire espirado. $low = $lowBreath: límite más bajo para conductores noveles o profesionales en algunos países. Consulta las normas del país donde conduces.';
  }

  @override
  String get gramsPerUnit => 'Alcohol puro por unidad';

  @override
  String get gramsHelp => 'Unidad de bebida estándar en España: 10 g';

  @override
  String get eliminationTitle => 'Velocidad de eliminación';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Media: $avg. Rango habitual: de $min a $max';
  }

  @override
  String get precisionTitle => 'Precisión de la tasa mostrada';

  @override
  String get precisionHelp =>
      'Con 3 o 4 decimales, la tasa cambia en pantalla en directo. Es solo la precisión de la visualización: el cálculo sigue siendo una estimación.';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma del teléfono';

  @override
  String get add => 'Añadir';

  @override
  String get alcohol => 'Alcohol';

  @override
  String get mealHelp =>
      'Una comida ralentiza la absorción de las bebidas tomadas en las 3 h siguientes: el pico es más bajo y más tardío.';

  @override
  String get removeHalf => 'Quitar media unidad';

  @override
  String get addHalf => 'Añadir media unidad';

  @override
  String pureAlcohol(String grams) {
    return '$grams g de alcohol puro';
  }

  @override
  String get time => 'Hora';

  @override
  String get duringMeal => 'durante una comida';

  @override
  String get delete => 'Eliminar';

  @override
  String get mealDeleted => 'Comida eliminada';

  @override
  String get drinkDeleted => 'Consumición eliminada';

  @override
  String get notifTitle => 'Por debajo del límite legal';

  @override
  String notifBody(String limit) {
    return 'Alcoholemia estimada por debajo de $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Como muy tarde: $time.';
  }

  @override
  String get notifDisclaimer =>
      'Es una estimación: ante la duda, no conduzcas.';

  @override
  String get notifChannel => 'Límite legal';

  @override
  String get notifChannelDesc =>
      'Avisa cuando la alcoholemia estimada baja del límite';
}
