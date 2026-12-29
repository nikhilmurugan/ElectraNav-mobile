import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/ev_models.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class MissionReplayScreen extends StatefulWidget {
  const MissionReplayScreen({super.key});

  @override
  State<MissionReplayScreen> createState() => _MissionReplayScreenState();
}

class _MissionReplayScreenState extends State<MissionReplayScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  bool _isPlaying = false;
  double _speed = 1.0; // 1x, 2x, 4x
  final MapController _mapController = MapController();
  bool _mapReady = false;
  String _selectedMode = 'normal';

  MissionReplayModel _emptyModel() {
    return MissionReplayModel(
      timeline: [],
      batteryTimeline: [],
      totalEnergyConsumption: 0,
      routeCoordinates: [],
    );
  }

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..addListener(() {
        setState(() {});
        if (_progressController.isCompleted) {
          setState(() => _isPlaying = false);
        }
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchMissionReplay();
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    if (_isPlaying) {
      _progressController.stop();
    } else {
      if (_progressController.isCompleted) {
        _progressController.reset();
      }
      _progressController.forward();
    }
    setState(() => _isPlaying = !_isPlaying);
  }

  void _setSpeed(double speed) {
    setState(() => _speed = speed);
    // Update duration based on speed (15s / speed)
    final newDuration = Duration(milliseconds: (15000 / speed).round());
    final currentValue = _progressController.value;
    _progressController.stop();
    _progressController.duration = newDuration;
    _progressController.value = currentValue;
    if (_isPlaying) _progressController.forward();
  }

  List<LatLng> _parseCoords(List<List<double>> rawCoords) {
    if (rawCoords.isEmpty) return [];
    return rawCoords.map((c) {
      if (c.length >= 2) {
        double a = c[0], b = c[1];
        if (a > 50) return LatLng(b, a);
        return LatLng(a, b);
      }
      return const LatLng(0, 0);
    }).where((ll) => ll.latitude != 0 || ll.longitude != 0).toList();
  }

  LatLng _interpolatePosition(List<LatLng> points, double progress) {
    if (points.isEmpty) return const LatLng(12.9716, 77.5946);
    if (points.length == 1) return points.first;
    final idx = progress * (points.length - 1);
    final i = idx.floor().clamp(0, points.length - 2);
    final t = idx - i;
    final a = points[i];
    final b = points[i + 1];
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );
  }

  double _interpolateBattery(List<double> batteryTimeline, double progress) {
    if (batteryTimeline.isEmpty) return 100.0;
    if (batteryTimeline.length == 1) return batteryTimeline.first;
    final idx = progress * (batteryTimeline.length - 1);
    final i = idx.floor().clamp(0, batteryTimeline.length - 2);
    final t = idx - i;
    return batteryTimeline[i] + (batteryTimeline[i + 1] - batteryTimeline[i]) * t;
  }

  Widget _buildModeSelector() {
    final modes = ['normal', 'shortest', 'compare'];
    return Container(
      color: _kCard,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: modes.map((mode) {
          final isSelected = _selectedMode == mode;
          return GestureDetector(
            onTap: () {
              if (_selectedMode != mode) {
                setState(() {
                  _selectedMode = mode;
                  _progressController.reset();
                  _isPlaying = false;
                });
                context.read<AppProvider>().fetchMissionReplay(mode: mode);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? _kPrimary.withValues(alpha: 0.2) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? _kPrimary : Colors.white24,
                ),
              ),
              child: Text(
                mode[0].toUpperCase() + mode.substring(1),
                style: TextStyle(
                  color: isSelected ? _kPrimary : Colors.white70,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Mission Replay',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          // Speed control
          PopupMenuButton<double>(
            color: _kCard,
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _kPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _kPrimary.withValues(alpha: 0.4)),
              ),
              child: Text('${_speed.toInt()}x',
                  style: const TextStyle(color: _kPrimary, fontWeight: FontWeight.w700)),
            ),
            onSelected: _setSpeed,
            itemBuilder: (_) => [1.0, 2.0, 4.0].map((s) => PopupMenuItem(
              value: s,
              child: Text('${s.toInt()}x Speed',
                  style: TextStyle(color: s == _speed ? _kPrimary : Colors.white70)),
            )).toList(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
                child: CircularProgressIndicator(color: _kPrimary, strokeWidth: 2));
          }
          final data = provider.missionReplayData ?? _emptyModel();
          final points = _parseCoords(data.routeCoordinates);
          final currentBattery = _interpolateBattery(data.batteryTimeline, _progressController.value);
          final vehiclePos = _interpolatePosition(points, _progressController.value);

          int currentIdx = (_progressController.value * (data.timeline.length - 1)).toInt()
              .clamp(0, data.timeline.isEmpty ? 0 : data.timeline.length - 1);
          final currentEvent = data.timeline.isNotEmpty
              ? data.timeline[currentIdx]
              : TimelineEvent(time: '--:--', eventType: '', description: '', batteryLevel: 100);

          return Column(
            children: [
              _buildModeSelector(),
              // ─── Map ───────────────────────────────────────────────
              Expanded(
                flex: 5,
                child: _buildMapArea(points, vehiclePos, data),
              ),
              // ─── Playback panel ────────────────────────────────────
              Expanded(
                flex: 4,
                child: _buildPlaybackPanel(data, currentEvent, currentBattery),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapArea(List<LatLng> points, LatLng vehiclePos, MissionReplayModel data) {
    final hasRoute = points.length >= 2;
    final mapCenter = hasRoute
        ? LatLng(
            points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length,
            points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length,
          )
        : const LatLng(12.9716, 77.5946);

    final bounds = hasRoute ? LatLngBounds.fromPoints(points) : null;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCameraFit: bounds != null
                ? CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(40))
                : null,
            initialCenter: mapCenter,
            initialZoom: 10.0,
            onMapReady: () => setState(() => _mapReady = true),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.electranav.app',
            ),
            if (hasRoute) ...[
              // Full route (ghost)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    strokeWidth: 5,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ],
              ),
              // Completed portion (animated)
              Builder(builder: (_) {
                final endIdx = (_progressController.value * (points.length - 1))
                    .floor()
                    .clamp(0, points.length - 1);
                final completedPoints = points.sublist(0, endIdx + 1);
                return PolylineLayer(
                  polylines: [
                    Polyline(
                      points: completedPoints,
                      strokeWidth: 5,
                      color: _kPrimary,
                      borderColor: _kPrimary.withValues(alpha: 0.4),
                      borderStrokeWidth: 2,
                    ),
                  ],
                );
              }),
              // Markers
              MarkerLayer(
                markers: [
                  // Start marker
                  Marker(
                    point: points.first,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _kAccent,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: _kAccent.withValues(alpha: 0.5), blurRadius: 8)],
                      ),
                      child: const Icon(Icons.my_location, color: Colors.black, size: 20),
                    ),
                  ),
                  // Destination marker
                  Marker(
                    point: points.last,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.redAccent.withValues(alpha: 0.5), blurRadius: 8)],
                      ),
                      child: const Icon(Icons.flag_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  // Charging Stations
                  if (data.stationsOnRoute.isNotEmpty)
                    ...data.stationsOnRoute.map((st) => Marker(
                      point: LatLng(st.lat, st.lng),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: _kCard,
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                            builder: (_) => Container(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.ev_station, color: _kAccent, size: 32),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(st.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text('Operator: ${st.operator ?? "Unknown"}', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                  const SizedBox(height: 8),
                                  Text('Type: ${st.type} (${st.chargingSpeed})', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                  const SizedBox(height: 8),
                                  Text('Cost: \$${st.costPerKwh.toStringAsFixed(2)}/kWh', style: const TextStyle(color: Colors.white70, fontSize: 14)),
                                ],
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _kCard,
                            shape: BoxShape.circle,
                            border: Border.all(color: _kAccent, width: 2),
                            boxShadow: [
                              BoxShadow(color: _kAccent.withValues(alpha: 0.3), blurRadius: 8, spreadRadius: 2)
                            ]
                          ),
                          child: const Icon(Icons.ev_station, color: _kAccent, size: 20),
                        ),
                      ),
                    )),
                  // Animated vehicle dot
                  Marker(
                    point: vehiclePos,
                    width: 48,
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _kPrimary.withValues(alpha: 0.25),
                          ),
                        ),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _kPrimary,
                            boxShadow: [BoxShadow(color: _kPrimary.withValues(alpha: 0.7), blurRadius: 12)],
                          ),
                          child: const Icon(Icons.electric_car, color: Colors.white, size: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        // Overlay badges
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _overlayBadge('Energy', '${data.totalEnergyConsumption.toStringAsFixed(1)} kWh'),
              _overlayBadge('Dist', '${data.routeCoordinates.length > 1 ? "Active" : "--"} Route'),
            ],
          ),
        ),
        if (!hasRoute)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('No route data. Plan a trip first.',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _overlayBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _kCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          Text(value, style: const TextStyle(color: _kPrimary, fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildPlaybackPanel(MissionReplayModel data, TimelineEvent currentEvent, double battery) {
    final battColor = battery > 50 ? _kAccent : battery > 20 ? Colors.orange : Colors.red;

    return Container(
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          // Current event + battery
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(currentEvent.time,
                          style: const TextStyle(color: _kPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(currentEvent.description,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: battColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: battColor.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    children: [
                      Text('Battery', style: TextStyle(color: battColor, fontSize: 10)),
                      Text('${battery.toInt()}%',
                          style: TextStyle(color: battColor, fontSize: 16, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Progress slider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: _kPrimary,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                thumbColor: _kPrimary,
                trackHeight: 4,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              ),
              child: Slider(
                value: _progressController.value,
                onChanged: (v) {
                  _progressController.stop();
                  _progressController.value = v;
                  if (_isPlaying) _progressController.forward();
                },
              ),
            ),
          ),
          // Controls
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.replay_10, color: Colors.white54, size: 30),
                  onPressed: () {
                    final v = (_progressController.value - 0.1).clamp(0.0, 1.0);
                    _progressController.value = v;
                  },
                ),
                const SizedBox(width: 16),
                // Replay button
                IconButton(
                  icon: const Icon(Icons.replay, color: Colors.white54, size: 26),
                  onPressed: () {
                    _progressController.reset();
                    setState(() => _isPlaying = false);
                  },
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: _togglePlayback,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [_kPrimary, Color(0xFF0077B6)]),
                      boxShadow: [BoxShadow(color: _kPrimary.withValues(alpha: 0.4), blurRadius: 16)],
                    ),
                    child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 32),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.forward_10, color: Colors.white54, size: 30),
                  onPressed: () {
                    final v = (_progressController.value + 0.1).clamp(0.0, 1.0);
                    _progressController.value = v;
                  },
                ),
                const SizedBox(width: 16),
                // Fit bounds button
                IconButton(
                  icon: const Icon(Icons.fit_screen, color: Colors.white54, size: 26),
                  onPressed: () {
                    final provider = context.read<AppProvider>();
                    final data = provider.missionReplayData ?? _emptyModel();
                    final pts = _parseCoords(data.routeCoordinates);
                    if (pts.length >= 2 && _mapReady) {
                      _mapController.fitCamera(
                        CameraFit.bounds(
                          bounds: LatLngBounds.fromPoints(pts),
                          padding: const EdgeInsets.all(40),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
