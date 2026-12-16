// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navTracking => 'Acompanhamento';

  @override
  String get navProfile => 'Perfil';

  @override
  String get onboardingTitle => 'O seu perfil';

  @override
  String get onboardingIntro =>
      'Estes dados servem para estimar a sua taxa de alcoolemia. Ficam guardados neste dispositivo.';

  @override
  String get save => 'Guardar';

  @override
  String get profileSaved => 'Perfil guardado';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get homeTitle => 'Alcoolemia';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$units adicionada',
        'other': '$units adicionadas',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Refeição adicionada';

  @override
  String get chartCaption =>
      'Zona clara: até onde a taxa pode ir se o álcool passar mais depressa para o sangue (refeições incluídas, com um efeito mínimo) e for eliminado devagar.';

  @override
  String get disclaimer =>
      'Estimativa teórica, que varia com a alimentação, o cansaço e os medicamentos. Não substitui um alcoolímetro. Em caso de dúvida, não conduza.';

  @override
  String get nowLabel => 'AGORA';

  @override
  String upTo(String value) {
    return 'até $value';
  }

  @override
  String get trendRising => 'a subir';

  @override
  String get trendFalling => 'a descer';

  @override
  String get statusNone => 'Sem álcool estimado';

  @override
  String statusAbove(String limit) {
    return 'Acima do limite de $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Vai ultrapassar o limite de $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Talvez acima do limite de $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Abaixo do limite de $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Abaixo de $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Abaixo de $limit, o mais tardar';
  }

  @override
  String get backToZero => 'Regresso a 0';

  @override
  String get backToZeroLatest => 'Regresso a 0, o mais tardar';

  @override
  String peak(String value) {
    return 'Pico $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Pico $value\n(até $upper)';
  }

  @override
  String get reached => 'atingido';

  @override
  String inDuration(String duration) {
    return 'daqui a $duration';
  }

  @override
  String latestAt(String time) {
    return 'o mais tardar $time';
  }

  @override
  String get sessionTitle => 'Em curso';

  @override
  String get cancel => 'Cancelar';

  @override
  String get undo => 'Anular';

  @override
  String get releaseToCancel => 'Solte para não adicionar nada';

  @override
  String get dragHint =>
      'Deslize para cima ou para baixo e solte para adicionar';

  @override
  String get addOneHint => 'Toque longo e deslize para ajustar a quantidade';

  @override
  String get meal => 'Refeição';

  @override
  String get customTooltip => 'Outra quantidade, hora ou refeição anterior';

  @override
  String tomorrowAt(String time) {
    return 'amanhã $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'ontem $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count unidade',
        'other': '$count unidades',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value de ar';
  }

  @override
  String get sex => 'Sexo';

  @override
  String get female => 'Mulher';

  @override
  String get male => 'Homem';

  @override
  String get valueRequired => 'Obrigatório';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Entre $min e $max $unit';
  }

  @override
  String get age => 'Idade';

  @override
  String get yearsSuffix => 'anos';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get legalLimit => 'Limite legal';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high no sangue = $highBreath de ar expirado. $low = $lowBreath: limite mais baixo para condutores em regime probatório ou profissionais em alguns países. Consulte as regras do país onde conduz.';
  }

  @override
  String get gramsPerUnit => 'Álcool puro por unidade';

  @override
  String get gramsHelp => 'Bebida padrão em Portugal: 10 g';

  @override
  String get eliminationTitle => 'Velocidade de eliminação';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Média: $avg. Intervalo habitual: $min a $max';
  }

  @override
  String get precisionTitle => 'Precisão da taxa apresentada';

  @override
  String get precisionHelp =>
      'Com 3 ou 4 casas decimais, a taxa muda no ecrã em tempo real. É apenas a precisão da apresentação: o cálculo continua a ser uma estimativa.';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma do telemóvel';

  @override
  String get add => 'Adicionar';

  @override
  String get alcohol => 'Álcool';

  @override
  String get mealHelp =>
      'Uma refeição abranda a absorção das bebidas tomadas nas 3 h seguintes: o pico é mais baixo e mais tardio.';

  @override
  String get removeHalf => 'Retirar meia unidade';

  @override
  String get addHalf => 'Adicionar meia unidade';

  @override
  String pureAlcohol(String grams) {
    return '$grams g de álcool puro';
  }

  @override
  String get time => 'Hora';

  @override
  String get duringMeal => 'durante uma refeição';

  @override
  String get delete => 'Eliminar';

  @override
  String get mealDeleted => 'Refeição eliminada';

  @override
  String get drinkDeleted => 'Bebida eliminada';

  @override
  String get notifTitle => 'Abaixo do limite legal';

  @override
  String notifBody(String limit) {
    return 'Alcoolemia estimada abaixo de $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'O mais tardar: $time.';
  }

  @override
  String get notifDisclaimer =>
      'É uma estimativa: em caso de dúvida, não conduza.';

  @override
  String get notifChannel => 'Limite legal';

  @override
  String get notifChannelDesc =>
      'Avisa quando a alcoolemia estimada desce abaixo do limite';
}
