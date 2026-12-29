import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/app_provider.dart';
import '../../routes/app_routes.dart';

// ─── Constants ───────────────────────────────────────────────
const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);
const _kSurface = Color(0xFF0D1B2A);

// ─── Main Screen ─────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _navIndex = 0;

  final List<String> _navLabels = ['Home', 'Map', 'Stations', 'Settings'];
  final List<IconData> _navIcons = [
    Icons.home_rounded,
    Icons.map_rounded,
    Icons.ev_station_rounded,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kDarkBg,
      drawer: const _ElectraDrawer(),
      appBar: _navIndex == 0 ? _buildAppBar() : null,
      body: IndexedStack(
        index: _navIndex,
        children: const [
          _HomeDashboard(),
          _MapTab(),
          _StationsTab(),
          _SettingsTab(),
        ],
      ),
      bottomNavigationBar: _buildNavBar(),
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton.extended(
              heroTag: 'planTripFAB',
              onPressed: () => Navigator.pushNamed(context, AppRoutes.tripPlanner),
              backgroundColor: _kPrimary,
              foregroundColor: Colors.white,
              elevation: 8,
              icon: const Icon(Icons.directions_car),
              label: const Text('Plan Trip', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: _kDarkBg,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_kPrimary, Color(0xFF0077B6)]),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.electric_car, size: 22, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'ElectraNav',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
        ),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _kPrimary, width: 2),
              gradient: const LinearGradient(
                colors: [Color(0xFF1A2F4A), Color(0xFF0D1B2A)],
              ),
            ),
            child: const Icon(Icons.person, color: _kPrimary, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: _kSurface,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: NavigationBar(
        backgroundColor: _kSurface,
        selectedIndex: _navIndex,
        onDestinationSelected: (i) {
          setState(() => _navIndex = i);
        },
        indicatorColor: _kPrimary.withValues(alpha: 0.2),
        destinations: List.generate(
          _navLabels.length,
          (i) => NavigationDestination(
            icon: Icon(_navIcons[i],
                color: _navIndex == i ? _kPrimary : Colors.grey),
            selectedIcon: Icon(_navIcons[i], color: _kPrimary),
            label: _navLabels[i],
          ),
        ),
      ),
    );
  }
}

// ─── Drawer ──────────────────────────────────────────────────
class _ElectraDrawer extends StatelessWidget {
  const _ElectraDrawer();

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Drawer(
      backgroundColor: _kSurface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.2),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 10),
                Text(appProvider.userName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                Text(appProvider.userEmail,
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          _drawerItem(context, Icons.route_rounded, 'Plan Trip', AppRoutes.tripPlanner, _kPrimary),
          _drawerItem(context, Icons.compare_arrows_rounded, 'Compare Routes', AppRoutes.compareRoutes, Colors.orange),
          _drawerItem(context, Icons.memory_rounded, 'Digital Twin', AppRoutes.digitalTwin, Colors.teal),
          _drawerItem(context, Icons.play_circle_rounded, 'Mission Replay', AppRoutes.missionReplay, Colors.indigo),
          _drawerItem(context, Icons.analytics_rounded, 'Battery Analytics', AppRoutes.batteryAnalytics, Colors.purple),
          _drawerItem(context, Icons.ev_station_rounded, 'Charging Stations', AppRoutes.chargingStations, _kAccent),
          _drawerItem(context, Icons.directions_car_rounded, 'Vehicle Management', AppRoutes.vehicleManagement, Colors.blue),
          _drawerItem(context, Icons.bookmark_rounded, 'Saved Trips', AppRoutes.savedTrips, Colors.amber),
          const Divider(color: Color(0xFF1A2F4A), thickness: 1),
          _drawerItem(context, Icons.notifications_rounded, 'Notifications', AppRoutes.notifications, Colors.amber),
          _drawerItem(context, Icons.settings_rounded, 'Settings', AppRoutes.settings, Colors.grey),
          _drawerItem(context, Icons.person_rounded, 'Profile', AppRoutes.profile, Colors.blueGrey),
          const Divider(color: Color(0xFF1A2F4A), thickness: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
            onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, String route, Color color) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: color.withValues(alpha: 0.15),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }
}

// ─── Home Dashboard Tab ───────────────────────────────────────
class _HomeDashboard extends StatelessWidget {
  const _HomeDashboard();

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final vehicle = appProvider.selectedVehicle;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Good day, ${appProvider.userName.split(' ').first} 👋',
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
          ),
          const Text(
            'AI Powered EV Navigation & Digital Twin',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _buildVehicleCard(context, vehicle),
          const SizedBox(height: 20),
          _buildStatsGrid(context),
          const SizedBox(height: 20),
          const Text('Quick Actions',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _buildQuickActions(context),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Trips',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.savedTrips),
                child: const Text('View All', style: TextStyle(color: _kPrimary, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildRecentTrips(context),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BuildContext context, dynamic vehicle) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0077B6), Color(0xFF00B4D8)],
        ),
        boxShadow: [
          BoxShadow(color: _kPrimary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.name,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${vehicle.batteryCapacity.toInt()} kWh Long Range Dual Motor',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.vehicleManagement),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, color: Colors.yellow, size: 14),
                      SizedBox(width: 4),
                      Text('Active', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(child: _EVStat(icon: Icons.battery_charging_full, label: 'Battery', value: '${vehicle.currentCharge.toInt()}%', color: const Color(0xFF00E676))),
              Expanded(child: _EVStat(icon: Icons.route_rounded, label: 'Range', value: '${(vehicle.currentCharge * 4.0).toInt()} km', color: Colors.white)),
              Expanded(child: _EVStat(icon: Icons.speed_rounded, label: 'Max Range', value: '${vehicle.maxRange.toInt()} km', color: Colors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Battery Level', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text('${vehicle.currentCharge.toInt()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: vehicle.currentCharge / 100.0,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E676)),
                  minHeight: 7,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _infoCard(context, Icons.health_and_safety_rounded, 'Battery Health', '98.2%', 'Optimal', Colors.green),
        _infoCard(context, Icons.wb_sunny_rounded, 'Temperature', '28°C', 'Clear sky', Colors.orange),
        _infoCard(context, Icons.history_rounded, 'Last Trip', '345 km', 'Chennai → BLR', Colors.purple),
        _infoCard(context, Icons.ev_station_rounded, 'Nearest Charger', '2.1 km', 'Highway Fast', _kPrimary),
      ],
    );
  }

  Widget _infoCard(BuildContext context, IconData icon, String title, String value, String sub, Color color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: _kCard,
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis),
              Text(sub,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'icon': Icons.directions_car_rounded, 'label': 'Plan Trip', 'route': AppRoutes.tripPlanner, 'color': _kPrimary},
      {'icon': Icons.compare_arrows_rounded, 'label': 'Compare Routes', 'route': AppRoutes.compareRoutes, 'color': Colors.orange},
      {'icon': Icons.memory_rounded, 'label': 'Digital Twin', 'route': AppRoutes.digitalTwin, 'color': Colors.teal},
      {'icon': Icons.play_circle_rounded, 'label': 'Mission Replay', 'route': AppRoutes.missionReplay, 'color': Colors.indigo},
      {'icon': Icons.analytics_rounded, 'label': 'Battery Analytics', 'route': AppRoutes.batteryAnalytics, 'color': Colors.purple},
      {'icon': Icons.ev_station_rounded, 'label': 'Stations', 'route': AppRoutes.chargingStations, 'color': const Color(0xFF00E676)},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (ctx, i) {
        final a = actions[i];
        final color = a['color'] as Color;
        return InkWell(
          onTap: () => Navigator.pushNamed(ctx, a['route'] as String),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.15),
                  ),
                  child: Icon(a['icon'] as IconData, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    a['label'] as String,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentTrips(BuildContext context) {
    final trips = context.watch<AppProvider>().savedTrips;
    return Column(
      children: trips.take(3).map((t) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: _kPrimary.withValues(alpha: 0.15),
              ),
              child: const Icon(Icons.route_rounded, color: _kPrimary, size: 22),
            ),
            title: Text('${t['from']} → ${t['to']}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                overflow: TextOverflow.ellipsis),
            subtitle: Text('${t['distance']} • ${t['date']}',
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(t['energy'] as String,
                  style: const TextStyle(color: _kAccent, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _EVStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _EVStat({required this.icon, required this.label, required this.value, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

// ─── Map Tab ─────────────────────────────────────────────────
class _MapTab extends StatefulWidget {
  const _MapTab();

  @override
  State<_MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<_MapTab> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchChargingStations();
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom + 1.0);
  }

  void _zoomOut() {
    final currentZoom = _mapController.camera.zoom;
    _mapController.move(_mapController.camera.center, currentZoom - 1.0);
  }

  void _centerLocation(LatLng center) {
    _mapController.move(center, 13.0);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final stations = appProvider.chargingStations;
    
    LatLng center = const LatLng(12.9716, 77.5946);
    if (stations.isNotEmpty) {
      center = LatLng(stations.first.lat, stations.first.lng);
    }

    final tripPlan = appProvider.currentTripPlan;
    List<LatLng> routePoints = [];
    if (tripPlan != null && tripPlan.coordinates.isNotEmpty) {
      for (var pt in tripPlan.coordinates) {
        if (pt is List && pt.length >= 2) {
          double a = (pt[0] as num).toDouble();
          double b = (pt[1] as num).toDouble();
          if (a > 50) {
            routePoints.add(LatLng(b, a));
          } else {
            routePoints.add(LatLng(a, b));
          }
        }
      }
      if (routePoints.isNotEmpty) center = routePoints[routePoints.length ~/ 2];
    }

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        automaticallyImplyLeading: false,
        title: const Text('Live Map', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.my_location, color: _kPrimary), onPressed: () => _centerLocation(center)),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 12.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.electranav.app',
              ),
              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4.0,
                      color: Colors.orange,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: stations.map((s) => Marker(
                  point: LatLng(s.lat, s.lng),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: _kCard,
                        builder: (ctx) => Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text('${s.type} • ${s.chargingSpeed}', style: const TextStyle(color: Colors.white70)),
                              Text('${s.availablePorts} / ${s.totalPorts} ports available', style: const TextStyle(color: Colors.white70)),
                              Text('₹${(s.costPerKwh * 83).toStringAsFixed(0)} / kWh', style: const TextStyle(color: _kAccent, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: s.availablePorts > 0 ? const Color(0xFF00E676) : Colors.orange,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: (s.availablePorts > 0 ? const Color(0xFF00E676) : Colors.orange).withValues(alpha: 0.5), blurRadius: 8),
                        ],
                      ),
                      child: const Icon(Icons.ev_station, color: Colors.white, size: 20),
                    ),
                  ),
                )).toList(),
              ),
            ],
          ),
          // Zoom & location buttons
          Positioned(
            bottom: 30,
            right: 16,
            child: Column(
              children: [
                _mapButton(Icons.add, _zoomIn),
                const SizedBox(height: 8),
                _mapButton(Icons.remove, _zoomOut),
                const SizedBox(height: 8),
                _mapButton(Icons.my_location, () => _centerLocation(center)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ─── Stations Tab ─────────────────────────────────────────────
class _StationsTab extends StatefulWidget {
  const _StationsTab();

  @override
  State<_StationsTab> createState() => _StationsTabState();
}

class _StationsTabState extends State<_StationsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.pushNamed(context, AppRoutes.chargingStations);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: _kDarkBg,
      body: Center(child: CircularProgressIndicator(color: _kPrimary)),
    );
  }
}

// ─── Settings Tab ─────────────────────────────────────────────
class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        automaticallyImplyLeading: false,
        title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('Appearance'),
          _settingsTile('Dark Mode', Icons.dark_mode, Switch(
            value: themeProvider.isDark,
            onChanged: (v) => themeProvider.toggleTheme(),
            activeThumbColor: _kPrimary,
          )),
          _sectionHeader('Alerts'),
          _settingsTile('Notifications', Icons.notifications, Switch(
            value: appProvider.notificationsEnabled,
            onChanged: (v) => appProvider.toggleNotifications(v),
            activeThumbColor: _kPrimary,
          )),
          _settingsTile('Battery Alerts', Icons.battery_alert, Switch(
            value: appProvider.batteryAlertsEnabled,
            onChanged: (v) => appProvider.toggleBatteryAlerts(v),
            activeThumbColor: _kPrimary,
          )),
          _sectionHeader('App'),
          _settingsTileNav('Full Settings', Icons.tune, () => Navigator.pushNamed(context, AppRoutes.settings)),
          _settingsTileNav('Vehicle Management', Icons.directions_car, () => Navigator.pushNamed(context, AppRoutes.vehicleManagement)),
          _settingsTileNav('Profile', Icons.person, () => Navigator.pushNamed(context, AppRoutes.profile)),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Text(title,
          style: const TextStyle(color: _kPrimary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
    );
  }

  Widget _settingsTile(String title, IconData icon, Widget trailing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: trailing,
      ),
    );
  }

  Widget _settingsTileNav(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
        onTap: onTap,
      ),
    );
  }
}
