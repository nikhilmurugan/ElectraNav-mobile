class DigitalTwinModel {
  final double liveBattery;
  final double batteryTemperature;
  final double stateOfCharge;
  final double stateOfHealth;
  final double voltage;
  final double current;
  final String predictedBatteryLife;
  final double energyConsumption;

  DigitalTwinModel({
    required this.liveBattery,
    required this.batteryTemperature,
    required this.stateOfCharge,
    required this.stateOfHealth,
    required this.voltage,
    required this.current,
    required this.predictedBatteryLife,
    required this.energyConsumption,
  });

  factory DigitalTwinModel.fromJson(Map<String, dynamic> json) {
    // Backend /latest-mission returns energy_kwh, battery_left_kwh, etc.
    double energy = (json['energy_kwh'] as num?)?.toDouble() ?? 14.2;
    double battLeft = (json['battery_left_kwh'] as num?)?.toDouble() ?? 60.0;
    double distance = (json['distance_km'] as num?)?.toDouble() ?? 100.0;
    double energyPerKm = distance > 0 ? energy / distance : 0.14;
    double soc = battLeft > 0 ? (battLeft / (battLeft + energy) * 100).clamp(0, 100) : 78.5;

    return DigitalTwinModel(
      liveBattery: (json['liveBattery'] as num?)?.toDouble() ?? soc,
      batteryTemperature: (json['batteryTemperature'] as num?)?.toDouble() ?? 28.5,
      stateOfCharge: (json['stateOfCharge'] as num?)?.toDouble() ?? soc,
      stateOfHealth: (json['stateOfHealth'] as num?)?.toDouble() ?? 98.2,
      voltage: (json['voltage'] as num?)?.toDouble() ?? 360.5,
      current: (json['current'] as num?)?.toDouble() ?? 12.4,
      predictedBatteryLife: json['predictedBatteryLife']?.toString() ?? '12 Years',
      energyConsumption: (json['energyConsumption'] as num?)?.toDouble() ?? (energyPerKm * 100),
    );
  }
}

class MissionReplayModel {
  final List<TimelineEvent> timeline;
  final List<double> batteryTimeline;
  final double totalEnergyConsumption;
  final List<List<double>> routeCoordinates;
  final List<ChargingStationModel> stationsOnRoute;

  MissionReplayModel({
    required this.timeline,
    required this.batteryTimeline,
    required this.totalEnergyConsumption,
    required this.routeCoordinates,
    this.stationsOnRoute = const [],
  });

  factory MissionReplayModel.fromJson(Map<String, dynamic> json) {
    List<TimelineEvent> genTimeline = [];
    List<double> genBattery = [];
    double initialBattery = 100.0;
    
    double energy = (json['energy_kwh'] as num?)?.toDouble() ?? 50.0;
    double duration = (json['duration_min'] as num?)?.toDouble() ?? 240.0;
    
    genTimeline.add(TimelineEvent(time: '0:00', eventType: 'Departure', description: 'Started Trip', batteryLevel: initialBattery));
    genBattery.add(initialBattery);
    
    int stops = 0;
    if (json['stations_on_route'] != null && json['stations_on_route'] is List) {
      stops = (json['stations_on_route'] as List).length;
    }
    
    if (stops > 0) {
      genTimeline.add(TimelineEvent(time: '${(duration*0.4).toInt()} min', eventType: 'Driving', description: 'Highway Cruising', batteryLevel: initialBattery - energy*0.4));
      genBattery.add(initialBattery - energy*0.4);
      
      genTimeline.add(TimelineEvent(time: '${(duration*0.5).toInt()} min', eventType: 'Charging', description: 'Stopped at Supercharger', batteryLevel: initialBattery - energy*0.5));
      genBattery.add(initialBattery - energy*0.5);
      
      genTimeline.add(TimelineEvent(time: '${(duration*0.6).toInt()} min', eventType: 'Driving', description: 'Resumed Trip', batteryLevel: 80.0));
      genBattery.add(80.0);
    } else {
      genTimeline.add(TimelineEvent(time: '${(duration*0.5).toInt()} min', eventType: 'Driving', description: 'Highway Cruising', batteryLevel: initialBattery - energy*0.5));
      genBattery.add(initialBattery - energy*0.5);
    }
    
    double finalBat = stops > 0 ? 80.0 - (energy*0.5) : initialBattery - energy;
    genTimeline.add(TimelineEvent(time: '${duration.toInt()} min', eventType: 'Arrival', description: 'Arrived at Destination', batteryLevel: finalBat));
    genBattery.add(finalBat);

    List<List<double>> coords = [];
    if (json['route'] != null && json['route'] is List) {
      for (var pt in (json['route'] as List)) {
        if (pt is List && pt.length >= 2) {
          double a = (pt[0] as num).toDouble();
          double b = (pt[1] as num).toDouble();
          if (a > 50) {
            coords.add([b, a]);
          } else {
            coords.add([a, b]);
          }
        }
      }
    }
    List<ChargingStationModel> parsedStations = [];
    if (json['stations_on_route'] != null && json['stations_on_route'] is List) {
      for (final s in (json['stations_on_route'] as List)) {
        if (s is Map<String, dynamic>) {
          parsedStations.add(ChargingStationModel.fromJson(s));
        }
      }
    }

    return MissionReplayModel(
      timeline: genTimeline,
      batteryTimeline: genBattery,
      totalEnergyConsumption: energy,
      routeCoordinates: coords,
      stationsOnRoute: parsedStations,
    );
  }
}

class TimelineEvent {
  final String time;
  final String eventType;
  final String description;
  final double batteryLevel;

  TimelineEvent({
    required this.time,
    required this.eventType,
    required this.description,
    required this.batteryLevel,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) {
    return TimelineEvent(
      time: json['time'] ?? '',
      eventType: json['eventType'] ?? '',
      description: json['description'] ?? '',
      batteryLevel: (json['batteryLevel'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ChargingStationModel {
  final String id;
  final String name;
  final double distance;
  final String type; // Fast, Normal
  final String chargingSpeed;
  final int totalPorts;
  final int availablePorts;
  final double costPerKwh;
  final double lat;
  final double lng;
  final String? operator;

  ChargingStationModel({
    required this.id,
    required this.name,
    required this.distance,
    required this.type,
    required this.chargingSpeed,
    this.operator,
    required this.totalPorts,
    required this.availablePorts,
    required this.costPerKwh,
    required this.lat,
    required this.lng,
  });

  factory ChargingStationModel.fromJson(Map<String, dynamic> json) {
    double powerKw =
    double.tryParse((json['power_kw'] ?? 50).toString()) ?? 50.0;
    String inferredType = powerKw >= 150
        ? 'Ultra Fast'
        : powerKw >= 50
            ? 'Fast'
            : 'Normal';
    return ChargingStationModel(
      id: json['id']?.toString() ?? json['name']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      distance: double.tryParse(
        (json['distance'] ?? json['route_km'] ?? 0).toString(),
      ) ??
      0.0,
      type: json['type']?.toString() ?? inferredType,
      chargingSpeed: json['chargingSpeed']?.toString() ?? '${powerKw.toInt()} kW',
      totalPorts: (json['totalPorts'] as num?)?.toInt() ?? 2,
      availablePorts: (json['availablePorts'] as num?)?.toInt() ?? 1,
      costPerKwh: (json['costPerKwh'] as num?)?.toDouble() ?? (powerKw >= 50 ? 0.40 : 0.20),
      lat: double.tryParse(json['lat'].toString()) ?? 0.0,
      lng: double.tryParse(json['lng'].toString()) ?? 0.0,
      operator: json['operator']?.toString(),
    );
  }
}

class BatteryAnalyticsModel {
  final List<double> dailyUsage;
  final List<double> weeklyUsage;
  final List<double> monthlyUsage;
  final double batteryHealth;
  final String energyPrediction;
  final List<ChartDataPoint> graphData;

  BatteryAnalyticsModel({
    required this.dailyUsage,
    required this.weeklyUsage,
    required this.monthlyUsage,
    required this.batteryHealth,
    required this.energyPrediction,
    required this.graphData,
  });

  factory BatteryAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return BatteryAnalyticsModel(
      dailyUsage: (json['dailyUsage'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [],
      weeklyUsage: (json['weeklyUsage'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [],
      monthlyUsage: (json['monthlyUsage'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? [],
      batteryHealth: (json['batteryHealth'] as num?)?.toDouble() ?? 0.0,
      energyPrediction: json['energyPrediction'] ?? '',
      graphData: (json['graphData'] as List?)?.map((e) => ChartDataPoint.fromJson(e)).toList() ?? [],
    );
  }
}

class ChartDataPoint {
  final String label;
  final double value;

  ChartDataPoint({required this.label, required this.value});

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    return ChartDataPoint(
      label: json['label'] ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
