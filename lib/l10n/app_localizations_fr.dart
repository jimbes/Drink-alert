// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navTracking => 'Suivi';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingTitle => 'Votre profil';

  @override
  String get onboardingIntro =>
      'Ces informations servent à estimer votre alcoolémie. Elles restent sur cet appareil.';

  @override
  String get save => 'Enregistrer';

  @override
  String get profileSaved => 'Profil enregistré';

  @override
  String get profileTitle => 'Profil';

  @override
  String get homeTitle => 'Alcoolémie';

  @override
  String unitsAdded(String units, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$units ajoutée',
        'other': '$units ajoutées',
      },
    );
    return '$_temp0';
  }

  @override
  String get mealAdded => 'Repas ajouté';

  @override
  String get chartCaption =>
      'Zone claire : jusqu\'où le taux peut aller si l\'alcool passe plus vite dans le sang (repas compris, avec un effet minimal) et s\'élimine lentement.';

  @override
  String get disclaimer =>
      'Estimation théorique, variable selon l\'alimentation, la fatigue et les médicaments. Elle ne remplace pas un éthylotest. En cas de doute, ne prenez pas le volant.';

  @override
  String get nowLabel => 'MAINTENANT';

  @override
  String upTo(String value) {
    return 'jusqu\'à $value';
  }

  @override
  String get trendRising => 'en hausse';

  @override
  String get trendFalling => 'en baisse';

  @override
  String get statusNone => 'Aucun alcool estimé';

  @override
  String statusAbove(String limit) {
    return 'Au-dessus du seuil de $limit';
  }

  @override
  String statusWillExceed(String limit) {
    return 'Va dépasser le seuil de $limit';
  }

  @override
  String statusMaybeAbove(String limit) {
    return 'Peut-être au-dessus du seuil de $limit';
  }

  @override
  String statusBelow(String limit) {
    return 'Sous le seuil de $limit';
  }

  @override
  String belowLimit(String limit) {
    return 'Sous $limit';
  }

  @override
  String belowLimitLatest(String limit) {
    return 'Sous $limit au plus tard';
  }

  @override
  String get backToZero => 'Retour à 0';

  @override
  String get backToZeroLatest => 'Retour à 0 au plus tard';

  @override
  String peak(String value) {
    return 'Pic $value';
  }

  @override
  String peakRange(String value, String upper) {
    return 'Pic $value\n(jusqu\'à $upper)';
  }

  @override
  String get reached => 'atteint';

  @override
  String inDuration(String duration) {
    return 'dans $duration';
  }

  @override
  String latestAt(String time) {
    return 'au plus tard $time';
  }

  @override
  String get sessionTitle => 'En cours';

  @override
  String get cancel => 'Annuler';

  @override
  String get undo => 'Annuler';

  @override
  String get releaseToCancel => 'Relâchez pour ne rien ajouter';

  @override
  String get dragHint =>
      'Glissez vers le haut ou le bas, relâchez pour ajouter';

  @override
  String get addOneHint => 'Appui long puis glisser pour ajuster la quantité';

  @override
  String get meal => 'Repas';

  @override
  String get customTooltip => 'Autre quantité, heure ou repas passé';

  @override
  String tomorrowAt(String time) {
    return 'demain $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'hier $time';
  }

  @override
  String units(String count, String form) {
    String _temp0 = intl.Intl.selectLogic(
      form,
      {
        'one': '$count unité',
        'other': '$count unités',
      },
    );
    return '$_temp0';
  }

  @override
  String breath(String value) {
    return '$value d\'air';
  }

  @override
  String get sex => 'Sexe';

  @override
  String get female => 'Femme';

  @override
  String get male => 'Homme';

  @override
  String get valueRequired => 'Valeur requise';

  @override
  String rangeError(String min, String max, String unit) {
    return 'Entre $min et $max $unit';
  }

  @override
  String get age => 'Âge';

  @override
  String get yearsSuffix => 'ans';

  @override
  String get height => 'Taille';

  @override
  String get weight => 'Poids';

  @override
  String get legalLimit => 'Seuil légal';

  @override
  String limitHelp(
      String high, String highBreath, String low, String lowBreath) {
    return '$high de sang = $highBreath d\'air expiré (éthylotest). $low = $lowBreath : permis probatoire et transport en commun.';
  }

  @override
  String get gramsPerUnit => 'Alcool pur par unité';

  @override
  String get gramsHelp => 'Verre standard en France : 10 g';

  @override
  String get eliminationTitle => 'Vitesse d\'élimination';

  @override
  String eliminationHelp(String avg, String min, String max) {
    return 'Moyenne : $avg. Plage habituelle : $min à $max';
  }

  @override
  String get precisionTitle => 'Précision du taux affiché';

  @override
  String get precisionHelp =>
      'Avec 3 ou 4 décimales, le taux évolue à l\'écran en direct. Cette précision est celle de l\'affichage : le calcul reste une estimation.';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get add => 'Ajouter';

  @override
  String get alcohol => 'Alcool';

  @override
  String get mealHelp =>
      'Un repas ralentit l\'absorption des verres pris dans les 3 h qui suivent : le pic est plus bas et plus tardif.';

  @override
  String get removeHalf => 'Retirer une demi-unité';

  @override
  String get addHalf => 'Ajouter une demi-unité';

  @override
  String pureAlcohol(String grams) {
    return '$grams g d\'alcool pur';
  }

  @override
  String get time => 'Heure';

  @override
  String get duringMeal => 'pendant un repas';

  @override
  String get delete => 'Supprimer';

  @override
  String get mealDeleted => 'Repas supprimé';

  @override
  String get drinkDeleted => 'Consommation supprimée';

  @override
  String get notifTitle => 'Sous le seuil légal';

  @override
  String notifBody(String limit) {
    return 'Alcoolémie estimée sous $limit.';
  }

  @override
  String notifLatest(String time) {
    return 'Au plus tard : $time.';
  }

  @override
  String get notifDisclaimer =>
      'C\'est une estimation : en cas de doute, ne prenez pas le volant.';

  @override
  String get notifChannel => 'Seuil légal';

  @override
  String get notifChannelDesc =>
      'Prévient quand l\'alcoolémie estimée repasse sous le seuil';
}
