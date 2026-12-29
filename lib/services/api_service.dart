import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/trip_plan_model.dart';

class ApiService {
  Future<TripPlanResponse> planTrip(TripPlanRequest request) async {
    final response = await _postRequest(AppConfig.planTripEndpoint, request.toJson());
    return TripPlanResponse.fromJson(response);
  }

  Future<List<RouteModel>> compareRoutes() async {
    final response = await _getRequest(AppConfig.compareRoutesEndpoint);
    if (response['routes'] != null && response['routes'] is List) {
      return (response['routes'] as List).map((e) => RouteModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> predictEnergy(Map<String, dynamic> data) async {
    return _postRequest(AppConfig.predictEnergyEndpoint, data);
  }

  Future<Map<String, dynamic>> getChargingStations() async {
    return _getRequest(AppConfig.chargingStationsEndpoint);
  }



  Future<Map<String, dynamic>> _postRequest(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Map<String, dynamic>> _getRequest(String endpoint) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    try {
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
