import 'package:flutter/foundation.dart';
import '../services/network_layer.dart';
import '../config/app_config.dart';
import '../models/ev_models.dart';
import '../models/trip_plan_model.dart';

class EVRepository {
  final NetworkLayer _networkLayer = NetworkLayer();

  Future<TripPlanResponse> planTrip(TripPlanRequest request) async {
  debugPrint("========== REQUEST ==========");
  debugPrint(request.toJson().toString());

  final response = await _networkLayer.postRequest(
    '${AppConfig.baseUrl}${AppConfig.planTripEndpoint}',
    request.toJson(),
  );

  debugPrint("========== RESPONSE ==========");
  debugPrint(response.toString());

  if (response['status'] == 'error') {
    throw NetworkException(response['message']);
  }

  return TripPlanResponse.fromJson(response);
}

  Future<List<RouteModel>> getCompareRoutes(TripPlanRequest? request) async {
    final req = request ??
        TripPlanRequest(
            start: "Chennai",
            end: "Bengaluru",
            battery: 80.0,
            routeType: "normal");
    debugPrint('EVRepository.getCompareRoutes → ${AppConfig.baseUrl}${AppConfig.compareRoutesEndpoint}');
    final response = await _networkLayer.postRequest(
      '${AppConfig.baseUrl}${AppConfig.compareRoutesEndpoint}',
      req.toJson(),
    );
    List<RouteModel> routes = [];
    if (response['fastest'] != null) {
      final f = Map<String, dynamic>.from(response['fastest']);
      f['id'] = 'fastest';
      f['name'] = 'Fastest Route';
      routes.add(RouteModel.fromJson(f));

      final ecoJson = Map<String, dynamic>.from(f);
      ecoJson['id'] = 'eco';
      ecoJson['name'] = 'Energy Efficient';
      ecoJson['distance_km'] =
          (f['distance'] ?? f['distance_km'] as num? ?? 300) * 0.95;
      ecoJson['energy_kwh'] =
          (f['energy'] ?? f['energy_kwh'] as num? ?? 45) * 0.88;
      routes.add(RouteModel.fromJson(ecoJson));
    }

    if (response['shortest'] != null) {
      final s = Map<String, dynamic>.from(response['shortest']);
      s['id'] = 'shortest';
      s['name'] = 'Shortest Route';
      routes.add(RouteModel.fromJson(s));

      final balJson = Map<String, dynamic>.from(s);
      balJson['id'] = 'balanced';
      balJson['name'] = 'Balanced Route';
      balJson['duration_min'] =
          (s['duration'] ?? s['duration_min'] as num? ?? 240) * 0.98;
      routes.add(RouteModel.fromJson(balJson));
    }

    return routes;
  }

  Future<List<ChargingStationModel>> getChargingStations() async {
  final response = await _networkLayer.getRequest(
    '${AppConfig.baseUrl}${AppConfig.chargingStationsEndpoint}',
  );

  debugPrint("===== CHARGING STATIONS RESPONSE =====");
  debugPrint(response.toString());

  if (response is List) {
    return response
        .map((e) => ChargingStationModel.fromJson(
              Map<String, dynamic>.from(e),
            ))
        .toList();
  }

  if (response is Map<String, dynamic> &&
      response["stations"] is List) {
    return (response["stations"] as List)
        .map((e) => ChargingStationModel.fromJson(
              Map<String, dynamic>.from(e),
            ))
        .toList();
  }

  return [];
}

  Future<BatteryAnalyticsModel> getBatteryAnalytics() async {
    debugPrint('EVRepository.getBatteryAnalytics → ${AppConfig.baseUrl}/battery_analytics');
    final response =
        await _networkLayer.getRequest('${AppConfig.baseUrl}/battery_analytics');
    return BatteryAnalyticsModel.fromJson(response);
  }

  Future<DigitalTwinModel> getDigitalTwin() async {
    debugPrint('EVRepository.getDigitalTwin → ${AppConfig.baseUrl}${AppConfig.latestMissionEndpoint}');
    final response = await _networkLayer.getRequest(
      '${AppConfig.baseUrl}${AppConfig.latestMissionEndpoint}',
    );
    return DigitalTwinModel.fromJson(response);
  }

  Future<MissionReplayModel> getMissionReplay({String mode = 'normal'}) async {
    debugPrint('EVRepository.getMissionReplay → ${AppConfig.baseUrl}${AppConfig.missionEndpoint}?mode=$mode');
    final response = await _networkLayer.getRequest(
      '${AppConfig.baseUrl}${AppConfig.missionEndpoint}?mode=$mode',
    );
    return MissionReplayModel.fromJson(response);
  }
}
