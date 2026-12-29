import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../models/trip_plan_model.dart';
import '../../services/pdf_service.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _sourceController = TextEditingController();
  final _destinationController = TextEditingController();

  double _battery = 80.0;
  String _selectedVehicle = 'tesla_model_3';
  bool _isLoading = false;
  String? _error;

  final Map<String, Map<String, dynamic>> _vehicles = {
    'tesla_model_3': {'name': 'Tesla Model 3', 'capacity': '82 kWh', 'icon': Icons.electric_car},
    'nissan_leaf': {'name': 'Nissan Leaf', 'capacity': '62 kWh', 'icon': Icons.directions_car},
    'hyundai_ioniq5': {'name': 'Hyundai Ioniq 5', 'capacity': '77 kWh', 'icon': Icons.electric_car},
    'audi_etron': {'name': 'Audi e-tron', 'capacity': '95 kWh', 'icon': Icons.electric_car},
    'bmw_ix': {'name': 'BMW iX', 'capacity': '76 kWh', 'icon': Icons.directions_car},
    'chevy_bolt': {'name': 'Chevy Bolt', 'capacity': '65 kWh', 'icon': Icons.electric_car},
  };

  late AnimationController _loadingController;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }

  @override
  void dispose() {
    _loadingController.dispose();
    _sourceController.dispose();
    _destinationController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMapsNavigation(LatLng start, LatLng dest) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&origin=${start.latitude},${start.longitude}&destination=${dest.latitude},${dest.longitude}&travelmode=driving',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Google Maps'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  Future<void> _planTrip() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() { _isLoading = true; _error = null; });
    try {
      final req = TripPlanRequest(
        start: _sourceController.text.trim(),
        end: _destinationController.text.trim(),
        battery: _battery,
        routeType: 'normal',
      );
      final provider = context.read<AppProvider>();
      await provider.planTrip(req);
      // AppProvider stores errors without rethrowing — read from provider
      if (provider.lastError != null) {
        setState(() { _error = provider.lastError!.replaceAll('NetworkException: ', '').replaceAll('Exception: ', ''); });
      }
    } catch (e) {
      setState(() { _error = e.toString().replaceAll('Exception: ', ''); });
    } finally {
      setState(() { _isLoading = false; });
    }
  }

  void _swapLocations() {
    final tmp = _sourceController.text;
    _sourceController.text = _destinationController.text;
    _destinationController.text = tmp;
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final result = appProvider.currentTripPlan;
    
    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Plan Your Trip',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          if (result != null)
            TextButton(
              onPressed: () => context.read<AppProvider>().clearTripPlan(),
              child: const Text('New Trip', style: TextStyle(color: _kPrimary)),
            ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingScreen()
          : result != null
              ? _buildResultView(result)
              : _buildInputForm(),
    );
  }

  // ─── Loading Screen ────────────────────────────────────────
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RotationTransition(
            turns: _loadingController,
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [_kPrimary, Color(0xFF0077B6)]),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40),
            ),
          ),
          const SizedBox(height: 24),
          const Text('AI Analyzing Route...', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Calculating optimal charging stops', style: TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      ),
    );
  }


  Widget _buildInputForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [Color(0xFF0077B6), _kPrimary]),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'AI-Powered Trip Intelligence',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Location fields
            _sectionTitle('Route'),
            const SizedBox(height: 12),
            _locationCard(),
            const SizedBox(height: 20),

            // Vehicle selector
            _sectionTitle('Vehicle'),
            const SizedBox(height: 12),
            _vehicleSelector(),
            const SizedBox(height: 20),

            // Battery slider
            _sectionTitle('Current Battery Level'),
            const SizedBox(height: 12),
            _batterySlider(),
            const SizedBox(height: 24),

            // Error
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13))),
                  ],
                ),
              ),

            // Analyze button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [_kPrimary, Color(0xFF0077B6)]),
                boxShadow: [BoxShadow(color: _kPrimary.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _planTrip,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        RotationTransition(
                          turns: _loadingController,
                          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Text('AI Analyzing Route...', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                      ])
                    : const Text('🤖 Analyze Trip with AI',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5));
  }

  Widget _locationCard() {
    return Container(
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07))),
      child: Column(
        children: [
          TextFormField(
            controller: _sourceController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Source location',
              hintStyle: TextStyle(color: Colors.white38),
              prefixIcon: Icon(Icons.my_location_rounded, color: _kPrimary),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Enter source' : null,
          ),
          Divider(color: Colors.white.withValues(alpha: 0.08), height: 1),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _destinationController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Destination',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.location_on_rounded, color: Colors.redAccent),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter destination' : null,
                ),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _kPrimary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.swap_vert, color: _kPrimary, size: 18),
                ),
                onPressed: _swapLocations,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vehicleSelector() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _vehicles.length,
        itemBuilder: (ctx, i) {
          final id = _vehicles.keys.elementAt(i);
          final v = _vehicles[id]!;
          final isSelected = _selectedVehicle == id;
          return GestureDetector(
            onTap: () => setState(() => _selectedVehicle = id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isSelected ? _kPrimary.withValues(alpha: 0.2) : _kCard,
                border: Border.all(
                    color: isSelected ? _kPrimary : Colors.white.withValues(alpha: 0.08), width: isSelected ? 2 : 1),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(v['icon'] as IconData, color: isSelected ? _kPrimary : Colors.white54, size: 28),
                  const SizedBox(height: 6),
                  Text(v['name'] as String,
                      style: TextStyle(
                          color: isSelected ? _kPrimary : Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(v['capacity'] as String,
                      style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _batterySlider() {
    final Color battColor = _battery < 20 ? Colors.red : _battery < 50 ? Colors.orange : _kAccent;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Icon(Icons.battery_charging_full, color: battColor, size: 22),
                const SizedBox(width: 8),
                Text('${_battery.toInt()}%',
                    style: TextStyle(color: battColor, fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: battColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: Text(
                  _battery < 20 ? 'Low Battery' : _battery < 50 ? 'Medium' : 'Charged',
                  style: TextStyle(color: battColor, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: battColor,
              thumbColor: battColor,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
              overlayColor: battColor.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: _battery,
              min: 5,
              max: 100,
              divisions: 95,
              onChanged: (v) => setState(() => _battery = v),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Result View ──────────────────────────────────────────
  Widget _buildResultView(TripPlanResponse result) {
    final route = result.recommendedRoute;
    return SingleChildScrollView(
      child: Column(
        children: [
          // Route map visualization
          _buildRouteMapVisualization(result),
          // Results panel
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trip header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Trip Analysis Complete', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('${_sourceController.text} → ${_destinationController.text}',
                              style: const TextStyle(color: Colors.white54, fontSize: 13),
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    _scoreBadge(route.routeScore),
                  ],
                ),
                const SizedBox(height: 20),

                // Metrics grid
                _buildResultGrid(route),
                const SizedBox(height: 20),

                // Energy chart
                _buildEnergyChart(route),
                const SizedBox(height: 20),

                // Risk assessment
                _buildRiskCard(route),
                const SizedBox(height: 20),

                // Charging timeline
                if (route.chargingStops > 0) _buildChargingTimeline(route),
                if (route.chargingStops > 0) const SizedBox(height: 20),

                // Action buttons
Column(
  children: [
    Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [_kAccent, Color(0xFF00B09B)],
        ),
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          final coords = result.coordinates;

          if (coords.length >= 2) {
            final startPt = _parsePoint(coords.first);
            final endPt = _parsePoint(coords.last);
            _openGoogleMapsNavigation(startPt, endPt);
          }
        },
        icon: const Icon(Icons.navigation_rounded, color: Colors.black),
        label: const Text(
          'Start Navigation',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    ),

    const SizedBox(height: 10),

    SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () {
          context.read<AppProvider>().clearTripPlan();
        },
        icon: const Icon(Icons.refresh),
        label: const Text("Plan Another Trip"),
      ),
    ),

    const SizedBox(height: 12),

    SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          await PdfService.generateTripReport(
            context,
            result,
          );
        },
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text("Download Trip Report"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    ),

    const SizedBox(height: 20),
  ],
),

                            ],
            ),
          ),
        ],
      ),
    );
  }

  LatLng _parsePoint(dynamic point) {
    if (point is List && point.length >= 2) {
      double a = (point[0] as num).toDouble();
      double b = (point[1] as num).toDouble();
      // OSRM returns [lng, lat]; lat in India ~8-37, lng ~68-97
      if (a > 50) return LatLng(b, a); // swap
      return LatLng(a, b);
    } else if (point is Map) {
      return LatLng(
        (point['lat'] as num?)?.toDouble() ?? 0.0,
        (point['lng'] as num?)?.toDouble() ?? 0.0,
      );
    }
    return const LatLng(12.9716, 77.5946);
  }

  Widget _buildRouteMapVisualization(TripPlanResponse result) {
    // 1. Parse route polyline
    List<LatLng> points = result.coordinates.map(_parsePoint).toList();
    if (points.isEmpty) {
      points = [const LatLng(12.9716, 77.5946), const LatLng(13.0827, 80.2707)];
    }

    // 2. Parse charging stations on route
    final List<Map<String, dynamic>> rawStations = result.stationsOnRoute;

    // 3. Fit bounds to full route
    final bounds = LatLngBounds.fromPoints(points);

    return SizedBox(
      height: 260,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.all(32),
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.electranav.app',
            ),
            // Route polyline (full OSRM road path)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points,
                  strokeWidth: 5.0,
                  color: const Color(0xFF00B4D8),
                  borderColor: const Color(0xFF0077B6).withValues(alpha: 0.6),
                  borderStrokeWidth: 2,
                ),
              ],
            ),
            // Charging station markers
            MarkerLayer(
              markers: [
                // Start marker (green)
                Marker(
                  point: points.first,
                  width: 44,
                  height: 44,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _kAccent,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _kAccent.withValues(alpha: 0.5), blurRadius: 8)],
                    ),
                    child: const Icon(Icons.my_location, color: Colors.black, size: 22),
                  ),
                ),
                // Destination marker (red)
                Marker(
                  point: points.last,
                  width: 44,
                  height: 44,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.redAccent.withValues(alpha: 0.5), blurRadius: 8)],
                    ),
                    child: const Icon(Icons.flag_rounded, color: Colors.white, size: 22),
                  ),
                ),
                // Charging station markers (amber/yellow)
                ...rawStations.map((st) {
                  final lat = (st['lat'] as num?)?.toDouble() ?? 0.0;
                  final lng = (st['lng'] as num?)?.toDouble() ?? 0.0;
                  if (lat == 0.0 && lng == 0.0) return const Marker(point: LatLng(0, 0), child: SizedBox.shrink());
                  final stName = st['name']?.toString() ?? 'Charging Station';
                  final stPower = (st['power_kw'] as num?)?.toDouble() ?? 50.0;
                  final stKm = (st['route_km'] as num?)?.toDouble() ?? 0.0;
                  return Marker(
                    point: LatLng(lat, lng),
                    width: 44,
                    height: 54,
                    child: GestureDetector(
                      onTap: () => _showStationInfo(stName, stPower, stKm, lat, lng),
                      child: Column(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.amber.shade700,
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.5), blurRadius: 8)],
                            ),
                            child: const Icon(Icons.ev_station_rounded, color: Colors.white, size: 20),
                          ),
                          Container(
                            width: 4,
                            height: 10,
                            color: Colors.amber.shade700,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStationInfo(String name, double powerKw, double routeKm, double lat, double lng) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.ev_station_rounded, color: Colors.amber, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                      Text('${powerKw.toInt()} kW • ${routeKm.toStringAsFixed(1)} km into route',
                          style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  final stUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                  launchUrl(stUrl, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.navigation_rounded, color: Colors.black),
                label: const Text('Navigate to Station', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreBadge(double score) {
    final color = score >= 8 ? _kAccent : score >= 5 ? Colors.orange : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(score.toStringAsFixed(1), style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
          Text('/ 10', style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildResultGrid(RouteModel route) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final ratio = constraints.maxWidth > 360 ? 2.0 : 1.7;
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: ratio,
        children: [
          _resultCard('Distance', '${route.distanceKm.toStringAsFixed(1)} km', Icons.route_rounded, _kPrimary),
          _resultCard('Travel Time', '${route.timeMinutes.toInt()} min', Icons.timer_rounded, Colors.orange),
          _resultCard('Energy Used', '${route.estimatedEnergyKwh.toStringAsFixed(1)} kWh', Icons.electric_bolt_rounded, Colors.teal),
          _resultCard('Remaining Battery', '${route.remainingBattery.toInt()}%', Icons.battery_charging_full, _kAccent),
          _resultCard('Charging Stops', '${route.chargingStops}', Icons.ev_station_rounded, Colors.indigo),
          _resultCard('Charging Time', '${route.chargingTimeMinutes.toInt()} min', Icons.hourglass_bottom, Colors.deepPurple),
          _resultCard('Charging Cost', '₹${route.chargingCost.toStringAsFixed(0)}', Icons.currency_rupee, Colors.green),
          _resultCard('Risk Score', '${route.riskScore.toStringAsFixed(1)} / 10', Icons.shield_rounded, Colors.red),
        ],
      );
    });
  }

  Widget _resultCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07))),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.15)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyChart(RouteModel route) {
    final spots = [
      FlSpot(0, route.estimatedEnergyKwh),
      FlSpot(1, route.estimatedEnergyKwh * 0.8),
      FlSpot(2, route.estimatedEnergyKwh * 0.6),
      FlSpot(3, route.estimatedEnergyKwh * 0.35),
      FlSpot(4, route.estimatedEnergyKwh * 0.15),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Energy Consumption Profile',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.05), strokeWidth: 1),
                  getDrawingVerticalLine: (_) => const FlLine(color: Colors.transparent),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 36,
                    getTitlesWidget: (v, _) => Text(v.toInt().toString(),
                        style: const TextStyle(color: Colors.white38, fontSize: 10)),
                  )),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final labels = ['Start', '25%', '50%', '75%', 'End'];
                      final i = v.toInt();
                      if (i >= 0 && i < labels.length) {
                        return Text(labels[i], style: const TextStyle(color: Colors.white38, fontSize: 10));
                      }
                      return const SizedBox();
                    },
                  )),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: _kPrimary,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                          radius: 4, color: _kPrimary, strokeColor: Colors.white, strokeWidth: 2),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_kPrimary.withValues(alpha: 0.3), _kPrimary.withValues(alpha: 0.0)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCard(RouteModel route) {
    final risk = route.riskScore;
    final color = risk < 3 ? _kAccent : risk < 6 ? Colors.orange : Colors.red;
    final label = risk < 3 ? 'Low Risk' : risk < 6 ? 'Moderate' : 'High Risk';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_rounded, color: color, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mission Risk: $label',
                    style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  risk < 3
                      ? 'Route is safe with sufficient battery margin'
                      : risk < 6
                          ? 'Consider charging en route for safety'
                          : 'High consumption — charging stop required',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(risk.toStringAsFixed(1),
              style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _buildChargingTimeline(RouteModel route) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.07))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Charging Timeline',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          ...List.generate(route.chargingStops, (i) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kPrimary.withValues(alpha: 0.15),
                    border: Border.all(color: _kPrimary, width: 2),
                  ),
                  child: const Icon(Icons.ev_station, color: _kPrimary, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Charging Stop ${i + 1}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      Text('~${(route.chargingTimeMinutes / route.chargingStops).toInt()} min • ₹${(route.chargingCost / route.chargingStops).toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _kAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text('~${route.distanceKm ~/ (route.chargingStops + 1) * (i + 1)} km',
                      style: const TextStyle(color: _kAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

// Removed _RoutePainter completely
