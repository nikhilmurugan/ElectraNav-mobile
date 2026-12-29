  import 'package:flutter/material.dart';
  import 'package:shared_preferences/shared_preferences.dart';
  import '../repositories/ev_repository.dart';
  import '../models/trip_plan_model.dart';
  import '../models/ev_models.dart';
  import '../models/vehicle_model.dart';

  class AppProvider extends ChangeNotifier {
    final EVRepository _repository = EVRepository();
    SharedPreferences? _prefs;
    
    AppProvider() {
      _initPrefs();
    }

    Future<void> _initPrefs() async {
      _prefs = await SharedPreferences.getInstance();
      _notificationsEnabled = _prefs?.getBool('notificationsEnabled') ?? true;
      _batteryAlertsEnabled = _prefs?.getBool('batteryAlertsEnabled') ?? true;
      _selectedLanguage = _prefs?.getString('selectedLanguage') ?? 'English';
      _selectedUnits = _prefs?.getString('selectedUnits') ?? 'Metric (km, °C)';
      _routePreference = _prefs?.getString('routePreference') ?? 'Fastest';
      _mapType = _prefs?.getString('mapType') ?? 'Satellite';
      _userName = _prefs?.getString('userName') ?? 'Nikhil Murugan';
      _userEmail = _prefs?.getString('userEmail') ?? 'nikhilmurugan1@gmail.com';
      _selectedVehicleId = _prefs?.getString('selectedVehicleId') ?? 'v1';
      notifyListeners();
    }
    
    // User info
    String _userName = 'Nikhil Murugan';
    String get userName => _userName;
    
    String _userEmail = 'nikhilmurugan1@gmail.com';
    String get userEmail => _userEmail;

    void updateProfile(String name, String email) {
      _userName = name;
      _userEmail = email;
      _prefs?.setString('userName', name);
      _prefs?.setString('userEmail', email);
      notifyListeners();
    }
    
    // Settings Persistence
    bool _notificationsEnabled = true;
    bool get notificationsEnabled => _notificationsEnabled;
    void toggleNotifications(bool value) {
      _notificationsEnabled = value;
      _prefs?.setBool('notificationsEnabled', value);
      notifyListeners();
    }

    bool _batteryAlertsEnabled = true;
    bool get batteryAlertsEnabled => _batteryAlertsEnabled;
    void toggleBatteryAlerts(bool value) {
      _batteryAlertsEnabled = value;
      _prefs?.setBool('batteryAlertsEnabled', value);
      notifyListeners();
    }

    String _selectedLanguage = 'English';
    String get selectedLanguage => _selectedLanguage;
    void setLanguage(String lang) {
      _selectedLanguage = lang;
      _prefs?.setString('selectedLanguage', lang);
      notifyListeners();
    }

    String _selectedUnits = 'Metric (km, °C)';
    String get selectedUnits => _selectedUnits;
    void setUnits(String units) {
      _selectedUnits = units;
      _prefs?.setString('selectedUnits', units);
      notifyListeners();
    }

    String _routePreference = 'Fastest';
    String get routePreference => _routePreference;
    void setRoutePreference(String pref) {
      _routePreference = pref;
      _prefs?.setString('routePreference', pref);
      notifyListeners();
    }

    String _mapType = 'Satellite';
    String get mapType => _mapType;
    void setMapType(String type) {
      _mapType = type;
      _prefs?.setString('mapType', type);
      notifyListeners();
    }

    // Vehicles
    final List<VehicleModel> _vehicles = [
      VehicleModel(id: 'v1', name: 'Tesla Model 3', batteryCapacity: 82.0, currentCharge: 78.0, maxRange: 420.0),
      VehicleModel(id: 'v2', name: 'Hyundai Ioniq 5', batteryCapacity: 77.4, currentCharge: 85.0, maxRange: 380.0),
      VehicleModel(id: 'v3', name: 'Tata Nexon EV', batteryCapacity: 40.5, currentCharge: 90.0, maxRange: 312.0),
      VehicleModel(id: 'v4', name: 'MG ZS EV', batteryCapacity: 50.3, currentCharge: 65.0, maxRange: 340.0),
    ];
    List<VehicleModel> get vehicles => List.unmodifiable(_vehicles);

    String _selectedVehicleId = 'v1';
    VehicleModel get selectedVehicle => _vehicles.firstWhere((v) => v.id == _selectedVehicleId, orElse: () => _vehicles.first);

    void selectVehicle(String id) {
      _selectedVehicleId = id;
      _prefs?.setString('selectedVehicleId', id);
      notifyListeners();
    }

    void addVehicle(VehicleModel vehicle) {
      _vehicles.add(vehicle);
      selectVehicle(vehicle.id);
    }

    // Saved Trips
    final List<Map<String, dynamic>> _savedTrips = [
      {'id': 's1', 'from': 'Chennai', 'to': 'Bengaluru', 'distance': '345 km', 'energy': '48.5 kWh', 'stops': 1, 'date': 'Yesterday'},
      {'id': 's2', 'from': 'Bengaluru', 'to': 'Mysuru', 'distance': '148 km', 'energy': '21.0 kWh', 'stops': 0, 'date': '3 days ago'},
      {'id': 's3', 'from': 'Chennai', 'to': 'Pondicherry', 'distance': '162 km', 'energy': '24.2 kWh', 'stops': 0, 'date': '1 week ago'},
    ];
    List<Map<String, dynamic>> get savedTrips => List.unmodifiable(_savedTrips);

    void saveCurrentTrip(String from, String to, String dist, String energy, int stops) {
      _savedTrips.insert(0, {
        'id': 's_${DateTime.now().millisecondsSinceEpoch}',
        'from': from,
        'to': to,
        'distance': dist,
        'energy': energy,
        'stops': stops,
        'date': 'Just now',
      });
      notifyListeners();
    }

    void removeSavedTrip(String id) {
      _savedTrips.removeWhere((t) => t['id'] == id);
      notifyListeners();
    }
    
    // Battery state
    double _batteryLevel = 78.0;
    double get batteryLevel => _batteryLevel;
    double get estimatedRange => _batteryLevel * 4.0;
    double get todayDistance => 45.0;
    String get vehicleName => selectedVehicle.name;

    bool _isLoading = false;
    bool get isLoading => _isLoading;

    void updateBattery(double level) {
      _batteryLevel = level;
      notifyListeners();
    }

    // --- App Data State ---
    TripPlanResponse? _currentTripPlan;
    TripPlanResponse? get currentTripPlan => _currentTripPlan;

    TripPlanRequest? _lastTripRequest;
    TripPlanRequest? get lastTripRequest => _lastTripRequest;

    String? _lastError;
    String? get lastError => _lastError;
    void clearError() { _lastError = null; notifyListeners(); }
    
    List<RouteModel> _compareRoutes = [];
    List<RouteModel> get compareRoutes => _compareRoutes;

    DigitalTwinModel? _digitalTwinData;
    DigitalTwinModel? get digitalTwinData => _digitalTwinData;

    MissionReplayModel? _missionReplayData;
    MissionReplayModel? get missionReplayData => _missionReplayData;

    BatteryAnalyticsModel? _batteryAnalyticsData;
    BatteryAnalyticsModel? get batteryAnalyticsData => _batteryAnalyticsData;

    List<ChargingStationModel> _chargingStations = [];
    List<ChargingStationModel> get chargingStations => _chargingStations;

    // --- Fetch Methods ---
    Future<void> planTrip(TripPlanRequest request) async {
      _isLoading = true;
      _lastError = null;
      _lastTripRequest = request;
      notifyListeners();
      try {
        _currentTripPlan = await _repository.planTrip(request);
        if (_currentTripPlan != null && _currentTripPlan!.coordinates.isNotEmpty) {
          _missionReplayData = MissionReplayModel.fromJson({
            'route': _currentTripPlan!.coordinates,
            'distance_km': _currentTripPlan!.recommendedRoute.distanceKm,
            'duration_min': _currentTripPlan!.recommendedRoute.durationMin,
            'energy_kwh': _currentTripPlan!.recommendedRoute.energyKwh,
            'stations_on_route': _currentTripPlan!.stationsOnRoute,
          });
        }
      } catch (e) {
        _lastError = e.toString();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    void clearTripPlan() {
      _currentTripPlan = null;
      notifyListeners();
    }

    /// Called when user selects a route from Compare Routes screen.
    void selectCompareRoute(RouteModel route) {
      _currentTripPlan = TripPlanResponse(
        recommendedRoute: route,
        coordinates: route.route,
        stationsOnRoute: const [],
      );
      _missionReplayData = MissionReplayModel.fromJson({
        'route': route.route,
        'distance_km': route.distanceKm,
        'duration_min': route.durationMin,
        'energy_kwh': route.energyKwh,
        'stations_on_route': route.stationsOnRoute,
      });
      notifyListeners();
    }

    Future<void> fetchCompareRoutes() async {
      _isLoading = true;
      notifyListeners();
      try {
        _compareRoutes = await _repository.getCompareRoutes(_lastTripRequest);
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    Future<void> fetchDigitalTwin() async {
      _isLoading = true;
      notifyListeners();
      try {
        _digitalTwinData = await _repository.getDigitalTwin();
      } catch (_) {
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    Future<void> fetchMissionReplay({String mode = 'normal'}) async {
      _isLoading = true;
      _lastError = null;
      notifyListeners();
      try {
        final fetched = await _repository.getMissionReplay(mode: mode);
        if (fetched.routeCoordinates.isNotEmpty) {
          _missionReplayData = fetched;
        } else if (_currentTripPlan != null && _currentTripPlan!.coordinates.isNotEmpty) {
          _missionReplayData = MissionReplayModel.fromJson({
            'route': _currentTripPlan!.coordinates,
            'distance_km': _currentTripPlan!.recommendedRoute.distanceKm,
            'duration_min': _currentTripPlan!.recommendedRoute.durationMin,
            'energy_kwh': _currentTripPlan!.recommendedRoute.energyKwh,
            'stations_on_route': _currentTripPlan!.stationsOnRoute,
          });
        }
      } catch (e) {
        _lastError = e.toString();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    Future<void> fetchBatteryAnalytics() async {
      _isLoading = true;
      notifyListeners();
      try {
        _batteryAnalyticsData = await _repository.getBatteryAnalytics();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }

    Future<void> fetchChargingStations({bool forceRefresh = false}) async {
      if (_chargingStations.isNotEmpty && !forceRefresh) return; // Cache unless forced
      _isLoading = true;
      _lastError = null;
      notifyListeners();
      try {
        final result = await _repository.getChargingStations();
        _chargingStations = result;
      } catch (e) {
        _lastError = e.toString();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  class ThemeProvider extends ChangeNotifier {
    ThemeMode _themeMode = ThemeMode.dark;
    SharedPreferences? _prefs;

    ThemeProvider() {
      _loadTheme();
    }

    Future<void> _loadTheme() async {
      _prefs = await SharedPreferences.getInstance();
      final isDarkSaved = _prefs?.getBool('isDarkMode') ?? true;
      _themeMode = isDarkSaved ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
    
    ThemeMode get themeMode => _themeMode;
    bool get isDark => _themeMode == ThemeMode.dark;
    
    void toggleTheme() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      _prefs?.setBool('isDarkMode', isDark);
      notifyListeners();
    }
    
    void setTheme(ThemeMode mode) {
      _themeMode = mode;
      _prefs?.setBool('isDarkMode', mode == ThemeMode.dark);
      notifyListeners();
    }
  }
