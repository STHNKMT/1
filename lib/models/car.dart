class Car {
  final int? id;
  final String brand;
  final String model;
  final int year;
  final int mileage;

  const Car({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.mileage,
  });

  String get fullName => '$brand $model';

  Car copyWith({
    int? id,
    String? brand,
    String? model,
    int? year,
    int? mileage,
  }) {
    return Car(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      mileage: mileage ?? this.mileage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'mileage': mileage,
    };
  }

  factory Car.fromMap(Map<String, dynamic> map) {
    return Car(
      id: map['id'] as int?,
      brand: map['brand'] as String,
      model: map['model'] as String,
      year: map['year'] as int,
      mileage: map['mileage'] as int,
    );
  }
}
