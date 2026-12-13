import 'dart:math' as math;

import '../models/drink.dart';
import '../models/meal.dart';
import '../models/profile.dart';

class BacPoint {
  const BacPoint(this.time, this.bac);
  final DateTime time;

  /// Alcoolémie en g/L de sang.
  final double bac;
}

class BacEstimate {
  const BacEstimate({
    required this.current,
    required this.peak,
    required this.peakAt,
    required this.belowLimitAt,
    required this.soberAt,
    required this.curve,
  });

  static const empty = BacEstimate(
    current: 0,
    peak: 0,
    peakAt: null,
    belowLimitAt: null,
    soberAt: null,
    curve: [],
  );

  /// Alcoolémie estimée maintenant (g/L).
  final double current;

  /// Pic de l'épisode en cours (g/L) et son heure.
  final double peak;
  final DateTime? peakAt;

  /// Heure à partir de laquelle le taux reste sous le seuil légal.
  /// Null si le taux est déjà, et restera, sous le seuil.
  final DateTime? belowLimitAt;

  /// Heure du retour à 0. Null si le taux est déjà à 0.
  final DateTime? soberAt;

  /// Courbe de l'épisode en cours, du premier verre au retour à 0.
  final List<BacPoint> curve;

  bool get isActive => curve.isNotEmpty;
}

/// Estimation de l'alcoolémie par la formule de Watson.
///
/// Modèle :
/// - chaque verre est absorbé selon une cinétique d'ordre 1 : rapide juste
///   après la prise, puis de plus en plus lente ([absorptionRatePerHour],
///   environ 95 % absorbé en 45 min). Une nouvelle prise fait donc remonter
///   le taux immédiatement, même pendant la phase de baisse ;
/// - un verre pris pendant un repas (repas dans les [mealEffect] qui
///   précèdent, ou au plus [mealGrace] après) est absorbé plus lentement
///   ([fedAbsorptionRatePerHour]) et en partie dégradé avant d'atteindre le
///   sang ([fedBioavailability]) : pic plus bas et plus tardif ;
/// - l'alcool absorbé se répartit dans l'eau corporelle (Watson) ;
/// - l'élimination suit une cinétique de Michaelis-Menten, étalonnée pour
///   valoir exactement [Profile.eliminationRate] à [calibrationBac]
///   (0,5 g/L) : un peu plus rapide au-dessus, plus lente près de 0
///   (constante [km]), quand les enzymes du foie ne sont plus saturées.
///
/// Résultat indicatif : il ne remplace pas un éthylotest.
class BacCalculator {
  const BacCalculator({
    this.absorptionRatePerHour = 4.0,
    this.fedAbsorptionRatePerHour = 1.5,
    this.fedBioavailability = 0.85,
    this.mealEffect = const Duration(hours: 3),
    this.mealGrace = const Duration(minutes: 30),
    this.km = 0.05,
    this.lookBack = const Duration(hours: 48),
    this.curveStep = const Duration(minutes: 5),
  });

  /// Scénario haut de la fourchette affichée. À jeun : absorption quasi
  /// immédiate (taux maximum théorique de Widmark). Pendant un repas : le
  /// repas compte toujours, mais avec l'effet le plus faible observé
  /// (absorption deux fois plus rapide que le cas moyen, 5 % dégradés au
  /// lieu de 15 %). À combiner avec [upperProfile].
  static const upper = BacCalculator(
    absorptionRatePerHour: 60,
    fedAbsorptionRatePerHour: 3,
    fedBioavailability: 0.95,
  );

  /// Élimination du scénario haut : bas de la plage habituelle
  /// (0,10 à 0,20 g/L/h).
  static const double slowEliminationRate = 0.10;

  /// Profil du scénario haut : élimination lente.
  static Profile upperProfile(Profile p) => p.copyWith(
      eliminationRate: math.min(p.eliminationRate, slowEliminationRate));

  /// Constante d'absorption ka (par heure). 4/h : demi-absorption en ~10 min.
  final double absorptionRatePerHour;

  /// ka pendant un repas : demi-absorption en ~28 min, ~95 % en 2 h.
  final double fedAbsorptionRatePerHour;

  /// Part de l'alcool qui atteint le sang pendant un repas (le reste est
  /// dégradé dans l'estomac et le foie avant).
  final double fedBioavailability;

  /// Durée pendant laquelle un repas ralentit l'absorption.
  final Duration mealEffect;

  /// Un repas pris peu après le verre compte encore.
  final Duration mealGrace;

  /// Taux auquel la vitesse d'élimination vaut [Profile.eliminationRate].
  /// Les 0,15 g/L/h des études sont mesurés entre ~0,3 et 1 g/L.
  static const double calibrationBac = 0.5;

  /// Constante de Michaelis (g/L).
  final double km;
  final Duration lookBack;
  final Duration curveStep;

  /// En dessous, le taux est considéré comme nul.
  static const double zeroThreshold = 0.005;

  BacEstimate estimate({
    required Profile profile,
    required List<Drink> drinks,
    List<Meal> meals = const [],
    required DateTime now,
  }) {
    final nowMin = _floorToMinute(now);
    final relevant = drinks
        .where((d) =>
            !d.time.isBefore(nowMin.subtract(lookBack)) && !d.time.isAfter(now))
        .map((d) {
      final fed = isFed(d.time, meals);
      final ka = (fed ? fedAbsorptionRatePerHour : absorptionRatePerHour) /
          60; // par minute
      return (
        start: _floorToMinute(d.time),
        units: d.units * (fed ? fedBioavailability : 1),
        ka: ka,
        // Au-delà, il reste moins de 0,1 % de la dose à absorber.
        window: (math.log(1000) / ka).ceil(),
      );
    }).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    if (relevant.isEmpty) return BacEstimate.empty;

    final vmaxPerMinute =
        profile.eliminationRate * (km + calibrationBac) / calibrationBac / 60;
    final bacPerGram = profile.bacPerGram;
    final start = relevant.first.start;
    final end = nowMin.add(const Duration(hours: 48)); // garde-fou
    final stepMin = math.max(1, curveStep.inMinutes);

    double bac = 0;
    // Valeurs à la minute de [now] et à la suivante : le taux affiché est
    // interpolé à la seconde pour évoluer en continu.
    double? atNowMinute;
    double? atNextMinute;
    double peak = 0;
    DateTime? peakAt;
    DateTime? lastAboveLimit;
    DateTime? lastAboveZero;
    DateTime? episodeStart;
    var curve = <BacPoint>[];

    for (var t = start;
        !t.isAfter(end);
        t = t.add(const Duration(minutes: 1))) {
      double added = 0;
      for (final d in relevant) {
        final elapsed = t.difference(d.start).inMinutes;
        if (elapsed >= 0 && elapsed < d.window) {
          final dose = d.units * profile.gramsPerUnit * bacPerGram;
          // Part de la dose absorbée pendant cette minute.
          added += dose *
              (math.exp(-d.ka * elapsed) - math.exp(-d.ka * (elapsed + 1)));
        }
      }
      final absorbing = added > 0;

      // Début d'un nouvel épisode : courbe vierge.
      if (bac <= 0 && absorbing) {
        episodeStart = t;
        curve = [BacPoint(t, 0)];
        peak = 0;
        peakAt = null;
        lastAboveLimit = null;
        lastAboveZero = null;
      }

      final elimination = vmaxPerMinute * bac / (km + bac);
      bac = math.max(0, bac + added - elimination);
      if (!absorbing && bac < zeroThreshold) bac = 0;

      if (episodeStart != null) {
        if (bac > peak) {
          peak = bac;
          peakAt = t;
        }
        if (bac > profile.legalLimit) lastAboveLimit = t;
        if (bac > 0) lastAboveZero = t;
        if (t.difference(episodeStart).inMinutes % stepMin == 0 ||
            t == nowMin ||
            bac == 0) {
          curve.add(BacPoint(t, bac));
        }
      }

      if (t == nowMin) atNowMinute = bac;
      if (t == nowMin.add(const Duration(minutes: 1))) atNextMinute = bac;
      if (t.isAfter(nowMin) && bac == 0 && !absorbing) break;
    }

    final a = atNowMinute ?? 0;
    final b = atNextMinute ?? a;
    final fraction = now.difference(nowMin).inMicroseconds / 60e6;
    final current = a + (b - a) * fraction;
    if (current <= 0) return BacEstimate.empty;

    DateTime? nextMinute(DateTime? t) => t?.add(const Duration(minutes: 1));

    return BacEstimate(
      current: current,
      peak: peak,
      peakAt: peakAt,
      belowLimitAt: (lastAboveLimit != null && !lastAboveLimit.isBefore(nowMin))
          ? nextMinute(lastAboveLimit)
          : null,
      soberAt: nextMinute(lastAboveZero),
      curve: _dedupe(curve),
    );
  }

  /// Vrai si un repas encadre l'heure du verre.
  bool isFed(DateTime drinkTime, List<Meal> meals) => meals.any((m) =>
      m.time.isAfter(drinkTime.subtract(mealEffect)) &&
      !m.time.isAfter(drinkTime.add(mealGrace)));

  static DateTime _floorToMinute(DateTime t) =>
      DateTime(t.year, t.month, t.day, t.hour, t.minute);

  static List<BacPoint> _dedupe(List<BacPoint> points) {
    final out = <BacPoint>[];
    for (final p in points) {
      if (out.isNotEmpty && out.last.time == p.time) {
        out[out.length - 1] = p;
      } else {
        out.add(p);
      }
    }
    return out;
  }
}
