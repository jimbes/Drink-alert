import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('sv')
  ];

  /// No description provided for @navTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get navTracking;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @onboardingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil'**
  String get onboardingTitle;

  /// No description provided for @onboardingIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations servent à estimer votre alcoolémie. Elles restent sur cet appareil.'**
  String get onboardingIntro;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil enregistré'**
  String get profileSaved;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @homeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Alcoolémie'**
  String get homeTitle;

  /// No description provided for @unitsAdded.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, one{{units} ajoutée} other{{units} ajoutées}}'**
  String unitsAdded(String units, String form);

  /// No description provided for @mealAdded.
  ///
  /// In fr, this message translates to:
  /// **'Repas ajouté'**
  String get mealAdded;

  /// No description provided for @chartCaption.
  ///
  /// In fr, this message translates to:
  /// **'Zone claire : jusqu\'où le taux peut aller si l\'alcool passe plus vite dans le sang (repas compris, avec un effet minimal) et s\'élimine lentement.'**
  String get chartCaption;

  /// No description provided for @disclaimer.
  ///
  /// In fr, this message translates to:
  /// **'Estimation théorique, variable selon l\'alimentation, la fatigue et les médicaments. Elle ne remplace pas un éthylotest. En cas de doute, ne prenez pas le volant.'**
  String get disclaimer;

  /// No description provided for @nowLabel.
  ///
  /// In fr, this message translates to:
  /// **'MAINTENANT'**
  String get nowLabel;

  /// No description provided for @upTo.
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'à {value}'**
  String upTo(String value);

  /// No description provided for @trendRising.
  ///
  /// In fr, this message translates to:
  /// **'en hausse'**
  String get trendRising;

  /// No description provided for @trendFalling.
  ///
  /// In fr, this message translates to:
  /// **'en baisse'**
  String get trendFalling;

  /// No description provided for @statusNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun alcool estimé'**
  String get statusNone;

  /// No description provided for @statusAbove.
  ///
  /// In fr, this message translates to:
  /// **'Au-dessus du seuil de {limit}'**
  String statusAbove(String limit);

  /// No description provided for @statusWillExceed.
  ///
  /// In fr, this message translates to:
  /// **'Va dépasser le seuil de {limit}'**
  String statusWillExceed(String limit);

  /// No description provided for @statusMaybeAbove.
  ///
  /// In fr, this message translates to:
  /// **'Peut-être au-dessus du seuil de {limit}'**
  String statusMaybeAbove(String limit);

  /// No description provided for @statusBelow.
  ///
  /// In fr, this message translates to:
  /// **'Sous le seuil de {limit}'**
  String statusBelow(String limit);

  /// No description provided for @belowLimit.
  ///
  /// In fr, this message translates to:
  /// **'Sous {limit}'**
  String belowLimit(String limit);

  /// No description provided for @belowLimitLatest.
  ///
  /// In fr, this message translates to:
  /// **'Sous {limit} au plus tard'**
  String belowLimitLatest(String limit);

  /// No description provided for @backToZero.
  ///
  /// In fr, this message translates to:
  /// **'Retour à 0'**
  String get backToZero;

  /// No description provided for @backToZeroLatest.
  ///
  /// In fr, this message translates to:
  /// **'Retour à 0 au plus tard'**
  String get backToZeroLatest;

  /// No description provided for @peak.
  ///
  /// In fr, this message translates to:
  /// **'Pic {value}'**
  String peak(String value);

  /// No description provided for @peakRange.
  ///
  /// In fr, this message translates to:
  /// **'Pic {value}\n(jusqu\'à {upper})'**
  String peakRange(String value, String upper);

  /// No description provided for @reached.
  ///
  /// In fr, this message translates to:
  /// **'atteint'**
  String get reached;

  /// No description provided for @inDuration.
  ///
  /// In fr, this message translates to:
  /// **'dans {duration}'**
  String inDuration(String duration);

  /// No description provided for @latestAt.
  ///
  /// In fr, this message translates to:
  /// **'au plus tard {time}'**
  String latestAt(String time);

  /// No description provided for @sessionTitle.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get sessionTitle;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// No description provided for @releaseToCancel.
  ///
  /// In fr, this message translates to:
  /// **'Relâchez pour ne rien ajouter'**
  String get releaseToCancel;

  /// No description provided for @dragHint.
  ///
  /// In fr, this message translates to:
  /// **'Glissez vers le haut ou le bas, relâchez pour ajouter'**
  String get dragHint;

  /// No description provided for @addOneHint.
  ///
  /// In fr, this message translates to:
  /// **'Appui long puis glisser pour ajuster la quantité'**
  String get addOneHint;

  /// No description provided for @meal.
  ///
  /// In fr, this message translates to:
  /// **'Repas'**
  String get meal;

  /// No description provided for @customTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Autre quantité, heure ou repas passé'**
  String get customTooltip;

  /// No description provided for @tomorrowAt.
  ///
  /// In fr, this message translates to:
  /// **'demain {time}'**
  String tomorrowAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In fr, this message translates to:
  /// **'hier {time}'**
  String yesterdayAt(String time);

  /// No description provided for @units.
  ///
  /// In fr, this message translates to:
  /// **'{form, select, one{{count} unité} other{{count} unités}}'**
  String units(String count, String form);

  /// No description provided for @breath.
  ///
  /// In fr, this message translates to:
  /// **'{value} d\'air'**
  String breath(String value);

  /// No description provided for @sex.
  ///
  /// In fr, this message translates to:
  /// **'Sexe'**
  String get sex;

  /// No description provided for @female.
  ///
  /// In fr, this message translates to:
  /// **'Femme'**
  String get female;

  /// No description provided for @male.
  ///
  /// In fr, this message translates to:
  /// **'Homme'**
  String get male;

  /// No description provided for @valueRequired.
  ///
  /// In fr, this message translates to:
  /// **'Valeur requise'**
  String get valueRequired;

  /// No description provided for @rangeError.
  ///
  /// In fr, this message translates to:
  /// **'Entre {min} et {max} {unit}'**
  String rangeError(String min, String max, String unit);

  /// No description provided for @age.
  ///
  /// In fr, this message translates to:
  /// **'Âge'**
  String get age;

  /// No description provided for @yearsSuffix.
  ///
  /// In fr, this message translates to:
  /// **'ans'**
  String get yearsSuffix;

  /// No description provided for @height.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In fr, this message translates to:
  /// **'Poids'**
  String get weight;

  /// No description provided for @legalLimit.
  ///
  /// In fr, this message translates to:
  /// **'Seuil légal'**
  String get legalLimit;

  /// No description provided for @limitHelp.
  ///
  /// In fr, this message translates to:
  /// **'{high} de sang = {highBreath} d\'air expiré (éthylotest). {low} = {lowBreath} : permis probatoire et transport en commun.'**
  String limitHelp(
      String high, String highBreath, String low, String lowBreath);

  /// No description provided for @gramsPerUnit.
  ///
  /// In fr, this message translates to:
  /// **'Alcool pur par unité'**
  String get gramsPerUnit;

  /// No description provided for @gramsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Verre standard en France : 10 g'**
  String get gramsHelp;

  /// No description provided for @eliminationTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse d\'élimination'**
  String get eliminationTitle;

  /// No description provided for @eliminationHelp.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne : {avg}. Plage habituelle : {min} à {max}'**
  String eliminationHelp(String avg, String min, String max);

  /// No description provided for @precisionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Précision du taux affiché'**
  String get precisionTitle;

  /// No description provided for @precisionHelp.
  ///
  /// In fr, this message translates to:
  /// **'Avec 3 ou 4 décimales, le taux évolue à l\'écran en direct. Cette précision est celle de l\'affichage : le calcul reste une estimation.'**
  String get precisionHelp;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get languageSystem;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @alcohol.
  ///
  /// In fr, this message translates to:
  /// **'Alcool'**
  String get alcohol;

  /// No description provided for @mealHelp.
  ///
  /// In fr, this message translates to:
  /// **'Un repas ralentit l\'absorption des verres pris dans les 3 h qui suivent : le pic est plus bas et plus tardif.'**
  String get mealHelp;

  /// No description provided for @removeHalf.
  ///
  /// In fr, this message translates to:
  /// **'Retirer une demi-unité'**
  String get removeHalf;

  /// No description provided for @addHalf.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une demi-unité'**
  String get addHalf;

  /// No description provided for @pureAlcohol.
  ///
  /// In fr, this message translates to:
  /// **'{grams} g d\'alcool pur'**
  String pureAlcohol(String grams);

  /// No description provided for @time.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get time;

  /// No description provided for @duringMeal.
  ///
  /// In fr, this message translates to:
  /// **'pendant un repas'**
  String get duringMeal;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @mealDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Repas supprimé'**
  String get mealDeleted;

  /// No description provided for @drinkDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Consommation supprimée'**
  String get drinkDeleted;

  /// No description provided for @notifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sous le seuil légal'**
  String get notifTitle;

  /// No description provided for @notifBody.
  ///
  /// In fr, this message translates to:
  /// **'Alcoolémie estimée sous {limit}.'**
  String notifBody(String limit);

  /// No description provided for @notifLatest.
  ///
  /// In fr, this message translates to:
  /// **'Au plus tard : {time}.'**
  String notifLatest(String time);

  /// No description provided for @notifDisclaimer.
  ///
  /// In fr, this message translates to:
  /// **'C\'est une estimation : en cas de doute, ne prenez pas le volant.'**
  String get notifDisclaimer;

  /// No description provided for @notifChannel.
  ///
  /// In fr, this message translates to:
  /// **'Seuil légal'**
  String get notifChannel;

  /// No description provided for @notifChannelDesc.
  ///
  /// In fr, this message translates to:
  /// **'Prévient quand l\'alcoolémie estimée repasse sous le seuil'**
  String get notifChannelDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'nl',
        'pl',
        'pt',
        'sv'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
