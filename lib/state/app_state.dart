import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../l10n/locales.dart';
import '../models/drink.dart';
import '../models/meal.dart';
import '../models/profile.dart';
import '../services/bac_calculator.dart';
import '../services/limit_notifier.dart';
import '../utils/format.dart';

class AppState extends ChangeNotifier {
  AppState(this._store,
      {this.calculator = const BacCalculator(),
      this.notifier = const NoopLimitNotifier(),
      List<Locale> Function()? deviceLocales})
      : _deviceLocales =
            deviceLocales ?? (() => PlatformDispatcher.instance.locales),
        _language = _store.loadLanguage(),
        _profile = _store.loadProfile(),
        _drinks = _store.loadDrinks()..sort((a, b) => b.time.compareTo(a.time)),
        _meals = _store.loadMeals()..sort((a, b) => b.time.compareTo(a.time)) {
    _locale = resolveAppLocale(_language, _deviceLocales());
    applyFormatLocale(_locale);
  }

  final LocalStore _store;
  final BacCalculator calculator;
  final LimitNotifier notifier;

  /// Langues du téléphone, par ordre de préférence.
  final List<Locale> Function() _deviceLocales;
  String? _language;
  late Locale _locale;

  /// Langue choisie dans le profil ; null : celle du téléphone.
  String? get language => _language;

  /// Langue et pays de l'interface ([resolveAppLocale]).
  Locale get locale => _locale;

  Future<void> setLanguage(String? language) async {
    _language = language;
    await _store.saveLanguage(language);
    await refreshLocale(changed: true);
  }

  /// À rappeler quand la langue du téléphone change.
  Future<void> refreshLocale({bool changed = false}) async {
    final locale = resolveAppLocale(_language, _deviceLocales());
    if (locale == _locale && !changed) return;
    _locale = locale;
    applyFormatLocale(locale);
    notifyListeners();
    // Le texte de la notification suit la langue.
    await syncNotification();
  }

  Profile? _profile;
  final List<Drink> _drinks;
  final List<Meal> _meals;

  Profile? get profile => _profile;
  bool get hasProfile => _profile != null;

  /// Du plus récent au plus ancien.
  List<Drink> get drinks => List.unmodifiable(_drinks);

  /// Du plus récent au plus ancien.
  List<Meal> get meals => List.unmodifiable(_meals);

  bool isFed(Drink d) => calculator.isFed(d.time, _meals);

  /// Estimation réaliste (absorption progressive, effet des repas,
  /// élimination du profil).
  BacEstimate estimate([DateTime? now]) => _estimate(calculator, now);

  /// Haut de la fourchette : absorption immédiate, repas ignorés,
  /// élimination lente ([BacCalculator.upper]). Le taux réel a peu de
  /// chances de dépasser ce scénario.
  BacEstimate upperEstimate([DateTime? now]) =>
      _estimate(BacCalculator.upper, now, upper: true);

  BacEstimate _estimate(BacCalculator c, DateTime? now, {bool upper = false}) {
    final p = _profile;
    if (p == null) return BacEstimate.empty;
    return c.estimate(
        profile: upper ? BacCalculator.upperProfile(p) : p,
        drinks: _drinks,
        meals: _meals,
        now: now ?? DateTime.now());
  }

  Future<void> saveProfile(Profile profile) async {
    _profile = profile;
    notifyListeners();
    await _store.saveProfile(profile);
    await syncNotification();
  }

  Future<Drink> addDrink(double units, {DateTime? at}) async {
    final now = DateTime.now();
    final time = (at == null || at.isAfter(now)) ? now : at;
    final drink = Drink(
      id: now.microsecondsSinceEpoch.toString(),
      time: time,
      units: units,
    );
    await _insert(drink);
    return drink;
  }

  Future<void> restoreDrink(Drink drink) => _insert(drink);

  Future<void> removeDrink(String id) async {
    _drinks.removeWhere((d) => d.id == id);
    notifyListeners();
    await _store.saveDrinks(_drinks);
    await syncNotification();
  }

  Future<Meal> addMeal({DateTime? at}) async {
    final now = DateTime.now();
    final meal = Meal(
      id: 'm${now.microsecondsSinceEpoch}',
      time: (at == null || at.isAfter(now)) ? now : at,
    );
    await restoreMeal(meal);
    return meal;
  }

  Future<void> restoreMeal(Meal meal) async {
    _meals
      ..add(meal)
      ..sort((a, b) => b.time.compareTo(a.time));
    notifyListeners();
    await _store.saveMeals(_meals);
    await syncNotification();
  }

  Future<void> removeMeal(String id) async {
    _meals.removeWhere((m) => m.id == id);
    notifyListeners();
    await _store.saveMeals(_meals);
    await syncNotification();
  }

  Future<void> _insert(Drink drink) async {
    _drinks
      ..add(drink)
      ..sort((a, b) => b.time.compareTo(a.time));
    notifyListeners();
    await _store.saveDrinks(_drinks);
    await syncNotification();
  }

  /// Programme la notification « sous le seuil » si le taux estimé le
  /// dépasse ou va le dépasser, l'annule sinon.
  Future<void> syncNotification() async {
    final p = _profile;
    final now = DateTime.now();
    final at = estimate(now).belowLimitAt;
    if (p == null || at == null || !at.isAfter(now)) {
      await notifier.cancel();
      return;
    }
    await notifier.scheduleBelowLimit(
        at: at, limit: p.legalLimit, latest: upperEstimate(now).belowLimitAt);
  }
}
