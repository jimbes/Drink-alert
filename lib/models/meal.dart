/// Un repas. Il ralentit l'absorption des verres pris autour de son heure.
class Meal {
  const Meal({required this.id, required this.time});

  final String id;
  final DateTime time;

  Map<String, dynamic> toJson() => {'id': id, 'time': time.toIso8601String()};

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        id: json['id'] as String,
        time: DateTime.parse(json['time'] as String),
      );
}
