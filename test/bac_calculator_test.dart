import 'package:drink_alert/models/drink.dart';
import 'package:drink_alert/models/meal.dart';
import 'package:drink_alert/models/profile.dart';
import 'package:drink_alert/services/bac_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const man = Profile(sex: Sex.male, age: 30, heightCm: 180, weightKg: 75);
  const woman = Profile(sex: Sex.female, age: 30, heightCm: 165, weightKg: 60);
  const calc = BacCalculator();
  final t0 = DateTime(2026, 12, 12, 20, 0);

  Drink drink(int minutesAfterT0, double units) => Drink(
        id: '$minutesAfterT0-$units',
        time: t0.add(Duration(minutes: minutesAfterT0)),
        units: units,
      );

  test('eau corporelle de Watson', () {
    expect(man.totalBodyWater, closeTo(44.14, 0.05));
    expect(woman.totalBodyWater, closeTo(30.34, 0.05));
  });

  test('sans verre, taux nul', () {
    final e = calc.estimate(profile: man, drinks: const [], now: t0);
    expect(e.current, 0);
    expect(e.isActive, isFalse);
  });

  test('un verre : pic autour de 0,15 g/L puis retour à 0', () {
    final drinks = [drink(0, 1)];
    // 10 g × 0,8 / 44,14 L ≈ 0,18 g/L sans élimination.
    final e = calc.estimate(
        profile: man, drinks: drinks, now: t0.add(const Duration(minutes: 1)));
    expect(e.peak, inInclusiveRange(0.10, 0.18));
    expect(e.peakAt!.difference(t0).inMinutes, inInclusiveRange(20, 45));
    expect(e.belowLimitAt, isNull);
    expect(e.soberAt, isNotNull);
    expect(e.soberAt!.difference(t0).inMinutes, inInclusiveRange(90, 180));
  });

  test('une unité ajoutée 30 min plus tard relance la montée', () {
    final first = [drink(0, 1)];
    final both = [drink(0, 1), drink(30, 1)];
    BacEstimate at(List<Drink> d, int m) => calc.estimate(
        profile: man, drinks: d, now: t0.add(Duration(minutes: m)));

    // Avant la 2e prise, rien ne change.
    expect(at(both, 29).current, closeTo(at(first, 29).current, 1e-9));
    // Ensuite le taux remonte au-delà du pic d'un seul verre.
    expect(at(both, 75).current, greaterThan(at(first, 75).current * 2));
    final e = at(both, 31);
    expect(e.peak, greaterThan(at(first, 31).peak));
    expect(e.peakAt!.difference(t0).inMinutes, inInclusiveRange(45, 80));
    // Une seule courbe couvre les deux prises.
    expect(e.curve.first.time, t0);
    // La courbe monte de façon continue jusqu'au pic.
    final rising = e.curve.where((p) => !p.time.isAfter(e.peakAt!)).toList();
    for (var i = 1; i < rising.length; i++) {
      expect(rising[i].bac, greaterThanOrEqualTo(rising[i - 1].bac));
    }
  });

  for (final second in [1.0, 0.5]) {
    test('prise de $second u après 2 h : baisse puis remontée', () {
      final drinks = [drink(0, 3), drink(120, second)];
      double bacAt(int m) => calc
          .estimate(
              profile: man,
              drinks: drinks
                  .where((d) => !d.time.isAfter(t0.add(Duration(minutes: m))))
                  .toList(),
              now: t0.add(Duration(minutes: m)))
          .current;

      // La première dose est en baisse avant la 2e prise.
      expect(bacAt(119), lessThan(bacAt(90)));
      // La 2e prise fait remonter le taux.
      expect(bacAt(135), greaterThan(bacAt(120)));
      // Une seule courbe, qui contient la baisse puis la remontée.
      final e = calc.estimate(
          profile: man,
          drinks: drinks,
          now: t0.add(const Duration(minutes: 125)));
      expect(e.curve.first.time, t0);
      final at = {
        for (final p in e.curve) p.time.difference(t0).inMinutes: p.bac
      };
      expect(at[120]!, lessThan(at[90]!));
      expect(at[135]!, greaterThan(at[120]!));
    });
  }

  group('repas', () {
    final drinks = [for (var i = 0; i < 3; i++) drink(i * 20, 1)];
    final now = t0.add(const Duration(minutes: 41));
    final fasted = calc.estimate(profile: man, drinks: drinks, now: now);

    test('pic plus bas et plus tardif pendant un repas', () {
      final fed = calc.estimate(
          profile: man,
          drinks: drinks,
          meals: [Meal(id: 'm', time: t0)],
          now: now);
      expect(fed.peak, lessThan(fasted.peak * 0.75));
      expect(fed.peakAt!.isAfter(fasted.peakAt!), isTrue);
    });

    test('repas 2 h avant : encore pris en compte', () {
      final fed = calc.estimate(
          profile: man,
          drinks: drinks,
          meals: [Meal(id: 'm', time: t0.subtract(const Duration(hours: 2)))],
          now: now);
      expect(fed.peak, lessThan(fasted.peak));
    });

    test('repas 4 h avant ou 2 h après : sans effet', () {
      for (final offset in [
        const Duration(hours: -4),
        const Duration(hours: 3)
      ]) {
        final e = calc.estimate(
            profile: man,
            drinks: drinks,
            meals: [Meal(id: 'm', time: t0.add(offset))],
            now: now);
        expect(e.peak, closeTo(fasted.peak, 1e-9));
      }
    });
  });

  test('taux continu à la seconde (affichage en direct)', () {
    final drinks = [drink(0, 3)];
    double at(int seconds) => calc
        .estimate(
            profile: man,
            drinks: drinks,
            now: t0.add(Duration(minutes: 120, seconds: seconds)))
        .current;
    // En phase de baisse : décroît à chaque seconde, sans saut à la minute.
    for (var s = 0; s < 180; s++) {
      expect(at(s + 1), lessThan(at(s)));
      expect(at(s) - at(s + 1), lessThan(0.0001));
    }
  });

  test('une demi-unité reste visible', () {
    final e = calc.estimate(
        profile: woman,
        drinks: [drink(0, 0.5)],
        now: t0.add(const Duration(minutes: 20)));
    expect(e.current, greaterThan(0.02));
  });

  test('soirée : dépassement du seuil, heure de retour sous 0,5 g/L', () {
    final drinks = [
      for (var i = 0; i < 5; i++) drink(i * 20, 1),
    ];
    final now = t0.add(const Duration(minutes: 120));
    final e = calc.estimate(profile: man, drinks: drinks, now: now);
    expect(e.current, greaterThan(0.5));
    expect(e.belowLimitAt, isNotNull);
    expect(e.belowLimitAt!.isAfter(now), isTrue);
    expect(e.soberAt!.isAfter(e.belowLimitAt!), isTrue);

    // Juste avant : au-dessus ; juste après : en dessous.
    final before = calc.estimate(
        profile: man,
        drinks: drinks,
        now: e.belowLimitAt!.subtract(const Duration(minutes: 2)));
    final after = calc.estimate(
        profile: man,
        drinks: drinks,
        now: e.belowLimitAt!.add(const Duration(minutes: 1)));
    expect(before.current, greaterThan(0.5));
    expect(after.current, lessThanOrEqualTo(0.5));

    // Décroissance proche de 0,15 g/L/h au-dessus de 0,3 g/L.
    final later = calc.estimate(
        profile: man, drinks: drinks, now: now.add(const Duration(hours: 1)));
    expect(e.current - later.current, closeTo(0.13, 0.03));
  });

  test('un ancien épisode terminé n\'apparaît pas', () {
    final drinks = [
      Drink(id: 'old', time: t0.subtract(const Duration(hours: 20)), units: 3),
      drink(0, 1),
    ];
    final e = calc.estimate(
        profile: man, drinks: drinks, now: t0.add(const Duration(minutes: 10)));
    expect(e.curve.first.time, t0);
  });

  test('épisode terminé : estimation vide', () {
    final e = calc.estimate(
        profile: man,
        drinks: [drink(0, 1)],
        now: t0.add(const Duration(hours: 6)));
    expect(e.isActive, isFalse);
    expect(e.current, 0);
  });

  test('seuil 0,2 g/L pris en compte', () {
    final strict = man.copyWith(legalLimit: 0.2);
    final e = calc.estimate(
        profile: strict,
        drinks: [drink(0, 2)],
        now: t0.add(const Duration(minutes: 5)));
    expect(e.belowLimitAt, isNotNull);
  });

  test('unité configurable', () {
    final uk = man.copyWith(gramsPerUnit: 8);
    final now = t0.add(const Duration(minutes: 50));
    final fr = calc.estimate(profile: man, drinks: [drink(0, 2)], now: now);
    final gb = calc.estimate(profile: uk, drinks: [drink(0, 2)], now: now);
    expect(gb.current, lessThan(fr.current));
  });
}
