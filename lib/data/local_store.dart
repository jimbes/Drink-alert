import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/drink.dart';
import '../models/meal.dart';
import '../models/profile.dart';

/// Sauvegarde locale sur l'appareil (pas de cloud).
class LocalStore {
  LocalStore(this._prefs);

  static const _profileKey = 'profile.v1';
  static const _drinksKey = 'drinks.v1';
  static const _mealsKey = 'meals.v1';
  static const _languageKey = 'language.v1';

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  Profile? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) return null;
    return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(Profile profile) =>
      _prefs.setString(_profileKey, jsonEncode(profile.toJson()));

  List<Drink> loadDrinks() {
    final raw = _prefs.getString(_drinksKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Drink.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveDrinks(List<Drink> drinks) => _prefs.setString(
      _drinksKey, jsonEncode(drinks.map((d) => d.toJson()).toList()));

  List<Meal> loadMeals() {
    final raw = _prefs.getString(_mealsKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Meal.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveMeals(List<Meal> meals) => _prefs.setString(
      _mealsKey, jsonEncode(meals.map((m) => m.toJson()).toList()));

  /// Langue choisie dans le profil ; null : celle du téléphone.
  String? loadLanguage() => _prefs.getString(_languageKey);

  Future<void> saveLanguage(String? language) => language == null
      ? _prefs.remove(_languageKey)
      : _prefs.setString(_languageKey, language);
}
