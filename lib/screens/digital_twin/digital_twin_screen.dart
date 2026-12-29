import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/ev_models.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class DigitalTwinScreen extends StatefulWidget {
  const DigitalTwinScreen({super.key});

  @override
  State<DigitalTwinScreen> createState() => _DigitalTwinScreenState();
}

class _DigitalTwinScreenState extends State<DigitalTwinScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _pulseAnim;

  // Local fallback data
  DigitalTwinModel _fallbackData() {
    return DigitalTwinModel(
      liveBattery: 78.5,
      batteryTemperature: 28.2,
      stateOfCharge: 78.5,
      stateOfHealth: 98.2,
      voltage: 360.5,
      current: 12.4,
      predictedBatteryLife: '12 Years',
      energyConsumption: 14.2,
    );
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut)
        .drive(Tween(begin: 1.0, end: 1.05));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<AppProvider>().fetchDigitalTwin();
  }

  @override
  void dispose() {
    _animController.dispose();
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
        title: const Text('Digital Twin',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _kPrimary),
            onPressed: _loadData,
          )
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.digitalTwinData == null) {
            return const Center(
                child: CircularProgressIndicator(color: _kPrimary, strokeWidth: 2));
          }
          final data = provider.digitalTwinData ?? _fallbackData();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVehicleModel(data),
                const SizedBox(height: 20),
                const Text('Core Telemetry',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _buildTelemetryGrid(data),
                const SizedBox(height: 20),
                const Text('Battery Diagnostics',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _buildDiagnostics(data),
                const SizedBox(height: 20),
                _buildEfficiencyChart(),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVehicleModel(DigitalTwinModel data) {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
              color: _kPrimary.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10))
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background grid
          CustomPaint(
            size: const Size(double.infinity, 220),
            painter: _GridPainter(),
          ),
          // Pulsing aura
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _pulseAnim.value,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _kPrimary.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Vehicle Icon (mocking a 3D model)
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.electric_car_rounded,
                  size: 100, color: Colors.white),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _kAccent.withValues(alpha: 0.3)),
                ),
                child: const Text('Live Synchronized',
                    style: TextStyle(
                        color: _kAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          // HUD overlays
          Positioned(
            top: 16,
            left: 16,
            child: _hudMetric('Voltage', '${data.voltage}V'),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: _hudMetric('Current', '${data.current}A'),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            child: _hudMetric('Temp', '${data.batteryTemperature}°C'),
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: _hudMetric(
  'Eff',
  '${data.energyConsumption.toStringAsFixed(1)} kWh/100km',
),
          ),
        ],
      ),
    );
  }

  Widget _hudMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        Text(value,
            style: const TextStyle(
                color: _kPrimary, fontSize: 13, fontWeight: FontWeight.w800, fontFamily: 'monospace')),
      ],
    );
  }

  Widget _buildTelemetryGrid(DigitalTwinModel data) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final ratio = constraints.maxWidth > 360 ? 1.6 : 1.4;
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: ratio,
        children: [
          _telemetryCard('State of Charge', '${data.stateOfCharge}%', Icons.battery_charging_full, _kAccent),
          _telemetryCard('State of Health', '${data.stateOfHealth}%', Icons.health_and_safety, Colors.teal),
          _telemetryCard('Battery Temp', '${data.batteryTemperature}°C', Icons.thermostat, Colors.orange),
          _telemetryCard(
  'Consumption',
  data.energyConsumption.toStringAsFixed(1),
  Icons.electric_bolt,
  _kPrimary,
  sub: 'kWh/100km',
),
        ],
      );
    });
  }

  Widget _telemetryCard(String title, String value, IconData icon, Color color, {String? sub}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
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
                    style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
  child: Text(
    value,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
  ),
),
              if (sub != null) ...[
                const SizedBox(width: 4),
                Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnostics(DigitalTwinModel data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          _diagnosticRow('Cell Balancing', 'Optimal', Colors.green),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 24),
          _diagnosticRow('Thermal Management', 'Active', _kPrimary),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 24),
          _diagnosticRow('Predicted Lifespan', data.predictedBatteryLife, Colors.white),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 24),
          _diagnosticRow('Powertrain Sync', 'Stable', Colors.green),
        ],
      ),
    );
  }

  Widget _diagnosticRow(String label, String status, Color statusColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        Row(
          children: [
            if (statusColor == Colors.green)
              const Icon(Icons.check_circle, color: Colors.green, size: 14)
            else if (statusColor == _kPrimary)
              const Icon(Icons.sync, color: _kPrimary, size: 14),
            const SizedBox(width: 6),
            Text(status, style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        )
      ],
    );
  }

  Widget _buildEfficiencyChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Real-time Efficiency',
              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(color: Colors.white.withValues(alpha: 0.05), strokeWidth: 1),
                ),
                titlesData: const FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(20, (i) => FlSpot(i.toDouble(), 12 + Random().nextDouble() * 4)),
                    isCurved: true,
                    color: _kPrimary,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [_kPrimary.withValues(alpha: 0.3), Colors.transparent],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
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
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _kPrimary.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter old) => false;
}
