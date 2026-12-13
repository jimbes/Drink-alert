// Validation du modèle d'alcoolémie : propriétés mathématiques et ordres
// de grandeur publiés. Ces tests tournent dans la CI à chaque build.
import 'package:drink_alert/models/drink.dart';
import 'package:drink_alert/models/meal.dart';
import 'package:drink_alert/models/profile.dart';
import 'package:drink_alert/services/bac_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const man = Profile(sex: Sex.male, age: 30, heightCm: 180, weightKg: 75);
  const calc = BacCalculator();
  final t0 = DateTime(2026, 12, 12, 20, 0);

  Drink drink(int min, double units) => Drink(
      id: '$min-$units', time: t0.add(Duration(minutes: min)), units: units);

  double bacAt(Profile p, List<Drink> drinks, int min,
      {List<Meal> meals = const []}) {
    final now = t0.add(Duration(minutes: min));
    return calc
        .estimate(
            profile: p,
            drinks: drinks.where((d) => !d.time.isAfter(now)).toList(),
            meals: meals,
            now: now)
        .current;
  }

  // Élimination quasi nulle : isole l'absorption.
  final noElimination = man.copyWith(eliminationRate: 1e-9);

  group('conservation de la masse', () {
    test('à jeun : tout l\'alcool atteint le sang (Widmark/Watson)', () {
      final drinks = [drink(0, 1), drink(40, 1), drink(80, 1)];
      final expected = 30 * man.bacPerGram; // 30 g × 0,8 / eau corporelle
      expect(bacAt(noElimination, drinks, 400), closeTo(expected, 0.001));
    });

    test('pendant un repas : 85 % atteint le sang', () {
      final drinks = [drink(0, 1), drink(40, 1), drink(80, 1)];
      final meals = [Meal(id: 'm', time: t0)];
      final expected = 30 * man.bacPerGram * calc.fedBioavailability;
      expect(bacAt(noElimination, drinks, 600, meals: meals),
          closeTo(expected, 0.001));
    });
  });

  test('prises espacées : chaque prise s\'additionne (superposition)', () {
    final a = [drink(0, 1)];
    final b = [drink(50, 0.5)];
    for (final m in [10, 45, 60, 75, 120]) {
      expect(
          bacAt(noElimination, [...a, ...b], m),
          closeTo(
              bacAt(noElimination, a, m) + bacAt(noElimination, b, m), 1e-9));
    }
  });

  test('élimination : exactement 0,15 g/L/h autour de 0,5 g/L', () {
    final drinks = [for (var i = 0; i < 6; i++) drink(i * 5, 1)];
    // Après absorption complète, mesure de la pente autour de 0,5 g/L.
    var m = 120;
    while (bacAt(man, drinks, m) > 0.55) {
      m++;
    }
    final slopePerHour =
        (bacAt(man, drinks, m) - bacAt(man, drinks, m + 30)) * 2;
    expect(slopePerHour, closeTo(0.15, 0.005));
  });

  test('vitesse d\'élimination du profil respectée (0,10 à 0,20)', () {
    final drinks = [for (var i = 0; i < 6; i++) drink(i * 5, 1)];
    DateTime? below(double beta) => calc
        .estimate(
            profile: man.copyWith(eliminationRate: beta),
            drinks: drinks,
            now: t0.add(const Duration(minutes: 31)))
        .belowLimitAt;
    expect(below(0.10)!.isAfter(below(0.15)!), isTrue);
    expect(below(0.15)!.isAfter(below(0.20)!), isTrue);
  });

  test('à jeun : pic 20 à 90 min après le dernier verre', () {
    for (final n in [1, 3, 5]) {
      final drinks = [for (var i = 0; i < n; i++) drink(i * 10, 1)];
      final e = calc.estimate(
          profile: man,
          drinks: drinks,
          now: t0.add(Duration(minutes: (n - 1) * 10 + 1)));
      final afterLast = e.peakAt!.difference(drinks.last.time).inMinutes;
      expect(afterLast, inInclusiveRange(20, 90), reason: '$n verres');
    }
  });

  test('repas : pic réduit de 25 à 50 %, et plus tardif', () {
    final drinks = [for (var i = 0; i < 4; i++) drink(i * 10, 1)];
    final now = t0.add(const Duration(minutes: 31));
    final fasted = calc.estimate(profile: man, drinks: drinks, now: now);
    final fed = calc.estimate(
        profile: man,
        drinks: drinks,
        meals: [Meal(id: 'm', time: t0)],
        now: now);
    final reduction = 1 - fed.peak / fasted.peak;
    expect(reduction, inInclusiveRange(0.25, 0.50));
    expect(fed.peakAt!.isAfter(fasted.peakAt!), isTrue);
  });

  test('résultat indépendant de la date (invariance dans le temps)', () {
    final drinks = [drink(0, 1), drink(35, 0.5), drink(90, 1)];
    final shifted = [
      for (final d in drinks)
        Drink(
            id: d.id,
            time: d.time.add(const Duration(days: 37)),
            units: d.units)
    ];
    for (final m in [20, 60, 100, 200]) {
      final now = t0.add(Duration(minutes: m));
      final a = calc.estimate(profile: man, drinks: drinks, now: now).current;
      final b = calc
          .estimate(
              profile: man,
              drinks: shifted,
              now: now.add(const Duration(days: 37)))
          .current;
      expect(b, closeTo(a, 1e-12));
    }
  });

  group('fourchette haute', () {
    final drinks = [drink(0, 1), drink(0, 1)];
    final high = BacCalculator.upperProfile(man);

    test('pic proche du maximum théorique (sans élimination)', () {
      final e = BacCalculator.upper.estimate(
          profile: high,
          drinks: drinks,
          now: t0.add(const Duration(minutes: 1)));
      final max = 20 * man.bacPerGram;
      expect(e.peak, closeTo(max, 0.02));
      expect(
          e.peak,
          greaterThan(
              calc.estimate(profile: man, drinks: drinks, now: t0).peak));
    });

    test('heure de retour sous le seuil plus tardive', () {
      final many = [for (var i = 0; i < 6; i++) drink(i * 5, 1)];
      final now = t0.add(const Duration(minutes: 31));
      final normal = calc.estimate(profile: man, drinks: many, now: now);
      final top =
          BacCalculator.upper.estimate(profile: high, drinks: many, now: now);
      expect(top.belowLimitAt!.isAfter(normal.belowLimitAt!), isTrue);
    });

    test('repas pris en compte, avec un effet plus faible', () {
      final meals = [Meal(id: 'm', time: t0)];
      final now = t0.add(const Duration(hours: 3));
      double peak(BacCalculator c, Profile p, List<Meal> m) =>
          c.estimate(profile: p, drinks: drinks, meals: m, now: now).peak;
      final fasted = peak(BacCalculator.upper, high, const []);
      final fed = peak(BacCalculator.upper, high, meals);
      final realFed = peak(calc, man, meals);
      // Le repas abaisse aussi le haut de la fourchette...
      expect(fed, lessThan(fasted * 0.95));
      // ... mais moins que dans l'estimation réaliste.
      expect(fed, greaterThan(realFed * 1.1));
    });

    test('élimination du profil gardée si plus lente', () {
      expect(
          BacCalculator.upperProfile(man.copyWith(eliminationRate: 0.08))
              .eliminationRate,
          0.08);
      expect(high.eliminationRate, 0.10);
    });

    test('toujours au-dessus du taux réaliste (verres espacés, repas)', () {
      final spaced = [
        drink(0, 1),
        drink(45, 1),
        drink(120, 0.5),
        drink(150, 2)
      ];
      final meals = [Meal(id: 'm', time: t0.add(const Duration(minutes: 100)))];
      for (var m = 0; m <= 10 * 60; m += 7) {
        final now = t0.add(Duration(minutes: m, seconds: 30));
        final real = calc
            .estimate(profile: man, drinks: spaced, meals: meals, now: now)
            .current;
        final top = BacCalculator.upper
            .estimate(profile: high, drinks: spaced, meals: meals, now: now)
            .current;
        expect(top, greaterThanOrEqualTo(real), reason: 'à +$m min');
      }
    });
  });
}
