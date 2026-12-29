class VehicleModel {
  final String id;
  final String name;
  final double batteryCapacity;
  final double currentCharge;
  final double maxRange;

  VehicleModel({
    required this.id,
    required this.name,
    required this.batteryCapacity,
    required this.currentCharge,
    required this.maxRange,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String,
      name: json['name'] as String,
      batteryCapacity: (json['batteryCapacity'] as num).toDouble(),
      currentCharge: (json['currentCharge'] as num).toDouble(),
      maxRange: (json['maxRange'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'batteryCapacity': batteryCapacity,
      'currentCharge': currentCharge,
      'maxRange': maxRange,
    };
  }
}
