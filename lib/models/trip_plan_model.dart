class RouteModel {
  final String id;
  final String name;
  final List<dynamic> route;
  final double distanceKm;
  final double durationMin;
  final double energyKwh;
  final double batteryLeftKwh;
  final double riskScore;
  final int stationsOnRoute;
  final String roadCondition;

  RouteModel({
    required this.id,
    required this.name,
    required this.route,
    required this.distanceKm,
    required this.durationMin,
    required this.energyKwh,
    required this.batteryLeftKwh,
    required this.riskScore,
    required this.stationsOnRoute,
    required this.roadCondition,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    int stationCount = 0;
    if (json['stations_on_route'] is int) {
      stationCount = json['stations_on_route'] as int;
    } else if (json['stations_on_route'] is List) {
      stationCount = (json['stations_on_route'] as List).length;
    }

    return RouteModel(
      id: json['id']?.toString() ?? 'route_id',
      name: json['name']?.toString() ?? 'Recommended Route',
      route: json['route'] as List<dynamic>? ?? [],
      distanceKm: (json['distance_km'] ?? json['distance'] as num?)?.toDouble() ?? 0.0,
      durationMin: (json['duration_min'] ?? json['duration'] as num?)?.toDouble() ?? 0.0,
      energyKwh: (json['energy_kwh'] ?? json['energy'] as num?)?.toDouble() ?? 0.0,
      batteryLeftKwh: (json['battery_left_kwh'] ?? json['battery'] as num?)?.toDouble() ?? 0.0,
      riskScore: (json['risk_score'] ?? json['risk'] as num?)?.toDouble() ?? 0.0,
      stationsOnRoute: stationCount,
      roadCondition: json['road_condition']?.toString() ?? 'Normal',
    );
  }

  // Getters for UI compatibility
  double get timeMinutes => durationMin;
  double get estimatedEnergyKwh => energyKwh;
  int get chargingStops => stationsOnRoute;
  double get remainingBattery => batteryLeftKwh;
  double get routeScore => (10.0 - riskScore).clamp(0.0, 10.0);
  double get chargingTimeMinutes => stationsOnRoute * 25.0; // Mock UI value
  double get chargingCost => stationsOnRoute * 500.0; // INR per stop
}

class TripPlanRequest {
  final String start;
  final String end;
  final double battery;
  final String routeType;

  TripPlanRequest({
    required this.start,
    required this.end,
    required this.battery,
    required this.routeType,
  });

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
      'battery': battery,
      'route_type': routeType,
    };
  }
}

class TripPlanResponse {
  final RouteModel recommendedRoute;
  final List<dynamic> coordinates; // For the map
  final List<Map<String, dynamic>> stationsOnRoute; // Stations along route

  TripPlanResponse({
    required this.recommendedRoute,
    required this.coordinates,
    this.stationsOnRoute = const [],
  });

  factory TripPlanResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> stations = [];
    if (json['stations_on_route'] is List) {
      for (final s in (json['stations_on_route'] as List)) {
        if (s is Map<String, dynamic>) stations.add(s);
      }
    }
    return TripPlanResponse(
      recommendedRoute: RouteModel.fromJson(json),
      coordinates: json['route'] ?? [],
      stationsOnRoute: stations,
    );
  }
}
