import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/drink.dart';
import '../models/profile.dart';
import '../services/bac_calculator.dart';

class AppState extends ChangeNotifier {
  AppState(this._store, {this.calculator = const BacCalculator()})
      : _profile = _store.loadProfile(),
        _drinks = _store.loadDrinks()..sort((a, b) => b.time.compareTo(a.time));

  final LocalStore _store;
  final BacCalculator calculator;

  Profile? _profile;
  final List<Drink> _drinks;

  Profile? get profile => _profile;
  bool get hasProfile => _profile != null;

  /// Du plus récent au plus ancien.
  List<Drink> get drinks => List.unmodifiable(_drinks);

  BacEstimate estimate([DateTime? now]) {
    final p = _profile;
    if (p == null) return BacEstimate.empty;
    return calculator.estimate(
        profile: p, drinks: _drinks, now: now ?? DateTime.now());
  }

  Future<void> saveProfile(Profile profile) async {
    _profile = profile;
    notifyListeners();
    await _store.saveProfile(profile);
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
  }

  Future<void> _insert(Drink drink) async {
    _drinks
      ..add(drink)
      ..sort((a, b) => b.time.compareTo(a.time));
    notifyListeners();
    await _store.saveDrinks(_drinks);
  }
}
