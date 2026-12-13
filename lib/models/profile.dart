/// Profil utilisateur, nécessaire au calcul de l'alcoolémie (formule de Watson).
enum Sex { male, female }

class Profile {
  const Profile({
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.gramsPerUnit = defaultGramsPerUnit,
    this.legalLimit = defaultLegalLimit,
    this.eliminationRate = defaultEliminationRate,
    this.displayDecimals = defaultDisplayDecimals,
    this.cautiousMode = false,
  });

  /// Verre standard français : 10 g d'alcool pur.
  static const double defaultGramsPerUnit = 10;

  /// Seuil légal en France (g/L de sang). 0,2 pour les jeunes conducteurs.
  static const double defaultLegalLimit = 0.5;

  /// Vitesse d'élimination moyenne (g/L par heure). Plage habituelle 0,10 à 0,20.
  static const double defaultEliminationRate = 0.15;

  /// Décimales du taux affiché (2 à 4). Précision d'affichage seulement :
  /// le calcul reste une estimation.
  static const int defaultDisplayDecimals = 3;

  final Sex sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final double gramsPerUnit;
  final double legalLimit;
  final double eliminationRate;
  final int displayDecimals;

  /// Mode prudent : scénario pessimiste (voir [BacCalculator.cautious]).
  final bool cautiousMode;

  /// Eau corporelle totale en litres (Watson, 1980).
  double get totalBodyWater {
    switch (sex) {
      case Sex.male:
        return 2.447 - 0.09516 * age + 0.1074 * heightCm + 0.3362 * weightKg;
      case Sex.female:
        return -2.097 + 0.1069 * heightCm + 0.2466 * weightKg;
    }
  }

  /// g/L de sang apportés par 1 g d'alcool pur, une fois absorbé.
  /// Le sang contient environ 80 % d'eau.
  double get bacPerGram => 0.8 / totalBodyWater;

  Profile copyWith({
    Sex? sex,
    int? age,
    double? heightCm,
    double? weightKg,
    double? gramsPerUnit,
    double? legalLimit,
    double? eliminationRate,
    int? displayDecimals,
    bool? cautiousMode,
  }) {
    return Profile(
      sex: sex ?? this.sex,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      gramsPerUnit: gramsPerUnit ?? this.gramsPerUnit,
      legalLimit: legalLimit ?? this.legalLimit,
      eliminationRate: eliminationRate ?? this.eliminationRate,
      displayDecimals: displayDecimals ?? this.displayDecimals,
      cautiousMode: cautiousMode ?? this.cautiousMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'sex': sex.name,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'gramsPerUnit': gramsPerUnit,
        'legalLimit': legalLimit,
        'eliminationRate': eliminationRate,
        'displayDecimals': displayDecimals,
        'cautiousMode': cautiousMode,
      };

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        sex: Sex.values.byName(json['sex'] as String),
        age: (json['age'] as num).toInt(),
        heightCm: (json['heightCm'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        gramsPerUnit:
            (json['gramsPerUnit'] as num?)?.toDouble() ?? defaultGramsPerUnit,
        legalLimit:
            (json['legalLimit'] as num?)?.toDouble() ?? defaultLegalLimit,
        eliminationRate: (json['eliminationRate'] as num?)?.toDouble() ??
            defaultEliminationRate,
        displayDecimals: (json['displayDecimals'] as num?)?.toInt() ??
            defaultDisplayDecimals,
        cautiousMode: json['cautiousMode'] as bool? ?? false,
      );
}
