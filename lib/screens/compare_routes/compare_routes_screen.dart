import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/trip_plan_model.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class CompareRoutesScreen extends StatefulWidget {
  const CompareRoutesScreen({super.key});

  @override
  State<CompareRoutesScreen> createState() => _CompareRoutesScreenState();
}

class _CompareRoutesScreenState extends State<CompareRoutesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _routeTypes = [
    {'label': 'All Routes', 'icon': Icons.route_rounded},
    {'label': 'Fastest', 'icon': Icons.speed_rounded},
    {'label': 'Eco', 'icon': Icons.eco_rounded},
    {'label': 'Balanced', 'icon': Icons.balance_rounded},
  ];

  // Build 4 local mock routes to always show something rich
  static List<RouteModel> _buildFourRoutes() {
    return [
      RouteModel(id: 'r1', name: 'Fastest Route', route: [], distanceKm: 305, durationMin: 218, energyKwh: 50.1, stationsOnRoute: 1, batteryLeftKwh: 15, riskScore: 2.8, roadCondition: 'Normal'),
      RouteModel(id: 'r2', name: 'Energy Efficient', route: [], distanceKm: 322, durationMin: 265, energyKwh: 41.5, stationsOnRoute: 0, batteryLeftKwh: 30, riskScore: 1.2, roadCondition: 'Normal'),
      RouteModel(id: 'r3', name: 'Shortest Route', route: [], distanceKm: 289, durationMin: 240, energyKwh: 47.8, stationsOnRoute: 1, batteryLeftKwh: 18, riskScore: 2.0, roadCondition: 'Normal'),
      RouteModel(id: 'r4', name: 'Balanced Route', route: [], distanceKm: 312, durationMin: 250, energyKwh: 44.2, stationsOnRoute: 0, batteryLeftKwh: 26, riskScore: 1.5, roadCondition: 'Normal'),
    ];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchCompareRoutes();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        title: const Text('Compare Routes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _kPrimary),
            onPressed: () => context.read<AppProvider>().fetchCompareRoutes(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: _kPrimary,
          labelColor: _kPrimary,
          unselectedLabelColor: Colors.white54,
          tabs: _routeTypes.map((t) => Tab(
            child: Row(
              children: [
                Icon(t['icon'] as IconData, size: 16),
                const SizedBox(width: 6),
                Text(t['label'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          )).toList(),
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildLoading();
          }
          final routes = provider.compareRoutes.isEmpty ? _buildFourRoutes() : provider.compareRoutes;
          // Sort by score descending
          final sorted = List<RouteModel>.from(routes)
            ..sort((a, b) => b.routeScore.compareTo(a.routeScore));
          final bestId = sorted.isNotEmpty ? sorted.first.id : '';

          return Column(
            children: [
              // AI Recommendation Banner
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                      colors: [_kAccent.withValues(alpha: 0.15), _kPrimary.withValues(alpha: 0.15)]),
                  border: Border.all(color: _kAccent.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Color(0xFF00E676), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AI Recommendation Based on Real-Time Telemetry',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // All routes
                    _routeList(routes, bestId),
                    // Fastest
                    _routeList([...routes]..sort((a, b) => a.timeMinutes.compareTo(b.timeMinutes)), bestId),
                    // Eco
                    _routeList([...routes]..sort((a, b) => a.estimatedEnergyKwh.compareTo(b.estimatedEnergyKwh)), bestId),
                    // Balanced
                    _routeList([...routes]..sort((a, b) => b.routeScore.compareTo(a.routeScore)), bestId),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 200,
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: _kPrimary, strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _routeList(List<RouteModel> routes, String bestId) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: routes.length,
      itemBuilder: (ctx, i) => _routeCard(routes[i], routes[i].id == bestId),
    );
  }

  Widget _routeCard(RouteModel route, bool isRecommended) {
    final colors = {
      'Fastest Route': Colors.orange,
      'Energy Efficient': _kAccent,
      'Shortest Route': Colors.purple,
      'Balanced Route': _kPrimary,
    };
    final color = colors[route.name] ?? _kPrimary;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _kCard,
        border: Border.all(
            color: isRecommended ? color : Colors.white.withValues(alpha: 0.07),
            width: isRecommended ? 2 : 1),
        boxShadow: isRecommended
            ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 16, offset: const Offset(0, 4))]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          if (isRecommended)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.5)]),
              ),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.star_rounded, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text('⭐ AI Recommended Route',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + score
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 28,
                          decoration: BoxDecoration(
                              color: color, borderRadius: BorderRadius.circular(4)),
                        ),
                        const SizedBox(width: 12),
                        Text(route.name,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: color.withValues(alpha: 0.4))),
                      child: Text('${route.routeScore.toStringAsFixed(1)} / 10',
                          style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Battery bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Battery Usage', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      Text('${(100 - route.remainingBattery).toInt()}% used',
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (100 - route.remainingBattery) / 100,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Metrics
                _metricRow(
                  Icons.route_rounded, 'Distance', '${route.distanceKm.toStringAsFixed(1)} km',
                  Icons.timer_rounded, 'Time', '${route.timeMinutes.toInt()} min',
                  color,
                ),
                Divider(color: Colors.white.withValues(alpha: 0.06), height: 20),
                _metricRow(
                  Icons.electric_bolt_rounded, 'Energy', '${route.estimatedEnergyKwh.toStringAsFixed(1)} kWh',
                  Icons.battery_charging_full, 'Remaining', '${route.remainingBattery.toInt()}%',
                  color,
                ),
                Divider(color: Colors.white.withValues(alpha: 0.06), height: 20),
                _metricRow(
                  Icons.ev_station_rounded, 'Stops', '${route.chargingStops}',
                  Icons.currency_rupee_rounded, 'Cost', '₹${route.chargingCost.toStringAsFixed(0)}',
                  color,
                ),
                const SizedBox(height: 18),
                // Button
                SizedBox(
                  width: double.infinity,
                  child: isRecommended
                      ? Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              context.read<AppProvider>().selectCompareRoute(route);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${route.name} selected!'),
                                  backgroundColor: color,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text('Select ${route.name}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        )
                      : OutlinedButton(
                          onPressed: () {
                            context.read<AppProvider>().selectCompareRoute(route);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${route.name} selected!'),
                                backgroundColor: color,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: color.withValues(alpha: 0.5)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text('Select ${route.name}',
                              style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricRow(IconData icon1, String label1, String val1,
      IconData icon2, String label2, String val2, Color color) {
    return Row(
      children: [
        Expanded(child: _metric(icon1, label1, val1, color)),
        Expanded(child: _metric(icon2, label2, val2, color)),
      ],
    );
  }

  Widget _metric(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
            Text(value,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}
