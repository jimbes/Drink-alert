import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/drink.dart';
import '../models/meal.dart';
import '../models/profile.dart';
import '../services/bac_calculator.dart';
import '../services/limit_notifier.dart';

class AppState extends ChangeNotifier {
  AppState(this._store,
      {this.calculator = const BacCalculator(),
      this.notifier = const NoopLimitNotifier()})
      : _profile = _store.loadProfile(),
        _drinks = _store.loadDrinks()..sort((a, b) => b.time.compareTo(a.time)),
        _meals = _store.loadMeals()..sort((a, b) => b.time.compareTo(a.time));

  final LocalStore _store;
  final BacCalculator calculator;
  final LimitNotifier notifier;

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

  BacEstimate estimate([DateTime? now]) {
    final p = _profile;
    if (p == null) return BacEstimate.empty;
    final cautious = p.cautiousMode;
    return (cautious ? BacCalculator.cautious : calculator).estimate(
        profile: cautious ? BacCalculator.cautiousProfile(p) : p,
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
    final at = estimate().belowLimitAt;
    if (p == null || at == null || !at.isAfter(DateTime.now())) {
      await notifier.cancel();
      return;
    }
    await notifier.scheduleBelowLimit(at: at, limit: p.legalLimit);
  }
}
