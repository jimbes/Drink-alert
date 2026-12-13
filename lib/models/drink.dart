/// Une prise d'alcool, exprimée en unités (1 = un verre standard).
class Drink {
  const Drink({required this.id, required this.time, required this.units});

  final String id;
  final DateTime time;
  final double units;

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time.toIso8601String(),
        'units': units,
      };

  factory Drink.fromJson(Map<String, dynamic> json) => Drink(
        id: json['id'] as String,
        time: DateTime.parse(json['time'] as String),
        units: (json['units'] as num).toDouble(),
      );
}
