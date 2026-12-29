import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/ev_models.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class BatteryAnalyticsScreen extends StatefulWidget {
  const BatteryAnalyticsScreen({super.key});

  @override
  State<BatteryAnalyticsScreen> createState() => _BatteryAnalyticsScreenState();
}

class _BatteryAnalyticsScreenState extends State<BatteryAnalyticsScreen> {
  int _selectedTab = 0; // 0: Usage, 1: Health, 2: History

  BatteryAnalyticsModel _fallbackData() {
    return BatteryAnalyticsModel(
      dailyUsage: [12, 15, 10, 22, 18, 14, 16],
      weeklyUsage: [80, 95, 70, 110],
      monthlyUsage: [350, 420, 380, 410, 390, 450],
      batteryHealth: 98.2,
      energyPrediction: 'Degradation is 12% slower than fleet average. Expected lifespan: 12.5 years.',
      graphData: [
        ChartDataPoint(label: 'Mon', value: 12),
        ChartDataPoint(label: 'Tue', value: 15),
        ChartDataPoint(label: 'Wed', value: 10),
        ChartDataPoint(label: 'Thu', value: 22),
        ChartDataPoint(label: 'Fri', value: 18),
        ChartDataPoint(label: 'Sat', value: 14),
        ChartDataPoint(label: 'Sun', value: 16),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchBatteryAnalytics();
    });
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
        title: const Text('Battery Analytics',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.batteryAnalyticsData == null) {
            return const Center(
                child: CircularProgressIndicator(color: _kPrimary, strokeWidth: 2));
          }
          final data = provider.batteryAnalyticsData ?? _fallbackData();

          return Column(
            children: [
              _buildTabBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _selectedTab == 0
                      ? _buildUsageTab(data)
                      : _selectedTab == 1
                          ? _buildHealthTab(data)
                          : _buildHistoryTab(data),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          _tabItem(0, 'Usage'),
          _tabItem(1, 'Health'),
          _tabItem(2, 'History'),
        ],
      ),
    );
  }

  Widget _tabItem(int index, String title) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? _kPrimary.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isSelected ? Border.all(color: _kPrimary.withValues(alpha: 0.5)) : null,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? _kPrimary : Colors.white54,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Usage Tab ────────────────────────────────────────────────
  Widget _buildUsageTab(BatteryAnalyticsModel data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary
        Row(
          children: [
            Expanded(child: _metricBox('Avg Daily', '15.2', 'kWh')),
            const SizedBox(width: 12),
            Expanded(child: _metricBox('Efficiency', '14.5', 'kWh/100km', color: _kAccent)),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Energy Consumption',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        // Bar Chart
        Container(
          height: 220,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 25,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final labels = data.graphData.map((e) => e.label).toList();
                      if (value.toInt() < labels.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(labels[value.toInt()], style: const TextStyle(color: Colors.white38, fontSize: 10)),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withValues(alpha: 0.05), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              barGroups: data.graphData.asMap().entries.map((e) {
                return BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: e.value.value,
                      color: _kPrimary,
                      width: 16,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: 25,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Health Tab ───────────────────────────────────────────────
  Widget _buildHealthTab(BatteryAnalyticsModel data) {
    return Column(
      children: [
        // Circular Health Gauge
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _kCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 0,
                        centerSpaceRadius: 70,
                        startDegreeOffset: -90,
                        sections: [
                          PieChartSectionData(
                            color: _kAccent,
                            value: data.batteryHealth,
                            title: '',
                            radius: 12,
                          ),
                          PieChartSectionData(
                            color: Colors.white.withValues(alpha: 0.05),
                            value: 100 - data.batteryHealth,
                            title: '',
                            radius: 12,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('State of Health', style: TextStyle(color: Colors.white54, fontSize: 11)),
                        Text('${data.batteryHealth}%',
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: _kAccent, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(data.energyPrediction,
                          style: const TextStyle(color: _kAccent, fontSize: 12, height: 1.4)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _metricBox('Capacity', '80.5', 'kWh', color: Colors.purple)),
            const SizedBox(width: 12),
            Expanded(child: _metricBox('Cycles', '124', '', color: Colors.orange)),
          ],
        ),
      ],
    );
  }

  // ─── History Tab ──────────────────────────────────────────────
  Widget _buildHistoryTab(BatteryAnalyticsModel data) {
    final history = [
      {'date': 'Yesterday', 'type': 'Supercharger', 'added': '+45 kWh', 'time': '34 min'},
      {'date': '3 days ago', 'type': 'Home Charging', 'added': '+22 kWh', 'time': '3h 10m'},
      {'date': 'Last week', 'type': 'Destination', 'added': '+18 kWh', 'time': '2h 45m'},
      {'date': 'Last week', 'type': 'Supercharger', 'added': '+52 kWh', 'time': '41 min'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Charging Sessions',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        ...history.map((h) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _kPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.ev_station, color: _kPrimary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h['type']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text('${h['date']} • ${h['time']}', style: const TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(h['added']!, style: const TextStyle(color: _kAccent, fontWeight: FontWeight.w800, fontSize: 15)),
                ],
              ),
            )),
      ],
    );
  }

  Widget _metricBox(String label, String value, String unit, {Color color = _kPrimary}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w800)),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(unit, style: const TextStyle(color: Colors.white54, fontSize: 11)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
