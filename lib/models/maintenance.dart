class Maintenance {
  final int? id;
  final int carId;
  final String type;
  final int mileage;
  final DateTime date;
  final double cost;

  const Maintenance({
    this.id,
    required this.carId,
    required this.type,
    required this.mileage,
    required this.date,
    required this.cost,
  });

  Maintenance copyWith({
    int? id,
    int? carId,
    String? type,
    int? mileage,
    DateTime? date,
    double? cost,
  }) {
    return Maintenance(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      type: type ?? this.type,
      mileage: mileage ?? this.mileage,
      date: date ?? this.date,
      cost: cost ?? this.cost,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'carId': carId,
      'type': type,
      'mileage': mileage,
      'date': date.toIso8601String(),
      'cost': cost,
    };
  }

  factory Maintenance.fromMap(Map<String, dynamic> map) {
    return Maintenance(
      id: map['id'] as int?,
      carId: map['carId'] as int,
      type: map['type'] as String,
      mileage: map['mileage'] as int,
      date: DateTime.parse(map['date'] as String),
      cost: (map['cost'] as num).toDouble(),
    );
  }
}
