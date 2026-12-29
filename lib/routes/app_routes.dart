import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/trip_planner/trip_planner_screen.dart';
import '../screens/compare_routes/compare_routes_screen.dart';
import '../screens/digital_twin/digital_twin_screen.dart';
import '../screens/mission_replay/mission_replay_screen.dart';
import '../screens/battery_analytics/battery_analytics_screen.dart';
import '../screens/charging_stations/charging_stations_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/vehicle_management/vehicle_management_screen.dart';
import '../screens/saved_trips/saved_trips_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String tripPlanner = '/trip_planner';
  static const String routeResult = '/route_result';
  static const String compareRoutes = '/compare_routes';
  static const String digitalTwin = '/digital_twin';
  static const String missionReplay = '/mission_replay';
  static const String batteryAnalytics = '/battery_analytics';
  static const String chargingStations = '/charging_stations';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String vehicleManagement = '/vehicle_management';
  static const String savedTrips = '/saved_trips';

  static Map<String, WidgetBuilder> get routes {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      home: (context) => const HomeScreen(),
      tripPlanner: (context) => const TripPlannerScreen(),
      compareRoutes: (context) => const CompareRoutesScreen(),
      digitalTwin: (context) => const DigitalTwinScreen(),
      missionReplay: (context) => const MissionReplayScreen(),
      batteryAnalytics: (context) => const BatteryAnalyticsScreen(),
      chargingStations: (context) => const ChargingStationsScreen(),
      profile: (context) => const ProfileScreen(),
      settings: (context) => const SettingsScreen(),
      notifications: (context) => const NotificationsScreen(),
      vehicleManagement: (context) => const VehicleManagementScreen(),
      savedTrips: (context) => const SavedTripsScreen(),
    };
  }
}
