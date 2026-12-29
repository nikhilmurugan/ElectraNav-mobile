import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../models/ev_models.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class ChargingStationsScreen extends StatefulWidget {
  const ChargingStationsScreen({super.key});

  @override
  State<ChargingStationsScreen> createState() => _ChargingStationsScreenState();
}

class _ChargingStationsScreenState extends State<ChargingStationsScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _searchQuery = '';

  final List<String> _filters = ['All', 'Fast', 'Ultra Fast', 'Available', 'Free'];


  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.toLowerCase());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().fetchChargingStations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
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
        title: const Text('Charging Stations',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _kPrimary),
            onPressed: () => context.read<AppProvider>().fetchChargingStations(forceRefresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filters
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: _kCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search by name or operator...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: Colors.white54),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.white38),
                              onPressed: () => _searchController.clear(),
                            )
                          : const Icon(Icons.tune, color: _kPrimary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Filter Chips
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    itemBuilder: (ctx, i) {
                      final f = _filters[i];
                      final isSelected = f == _selectedFilter;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFilter = f),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? _kPrimary.withValues(alpha: 0.2) : _kCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? _kPrimary : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(f,
                              style: TextStyle(
                                  color: isSelected ? _kPrimary : Colors.white70,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: Consumer<AppProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.chargingStations.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: _kPrimary));
                }
                if (provider.chargingStations.isEmpty && provider.lastError != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.wifi_off, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          const Text('Could not load stations',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('Make sure Flask is running on 10.199.253.123:5000\n\n${provider.lastError}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white54, fontSize: 12)),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => context.read<AppProvider>().fetchChargingStations(forceRefresh: true),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(backgroundColor: _kPrimary),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                var stations = List<ChargingStationModel>.from(provider.chargingStations);

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  stations = stations
                      .where((s) =>
                          s.name.toLowerCase().contains(_searchQuery) ||
                          (s.type.toLowerCase().contains(_searchQuery)))
                      .toList();
                }

                // Apply type filter
                if (_selectedFilter == 'Fast') {
                  stations = stations.where((s) => s.type == 'Fast' || s.type == 'Ultra Fast').toList();
                } else if (_selectedFilter == 'Ultra Fast') {
                  stations = stations.where((s) => s.type == 'Ultra Fast').toList();
                } else if (_selectedFilter == 'Free') {
                  stations = stations.where((s) => s.costPerKwh == 0.0).toList();
                } else if (_selectedFilter == 'Available') {
                  stations = stations.where((s) => s.availablePorts > 0).toList();
                }

                if (stations.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.ev_station, size: 64, color: Colors.white24),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No stations found for "$_searchQuery"'
                              : 'No stations found for "$_selectedFilter"',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: stations.length,
                  itemBuilder: (ctx, i) => _buildStationCard(stations[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationCard(ChargingStationModel station) {
    final isAvailable = station.availablePorts > 0;
    final typeColor = station.type == 'Ultra Fast' ? Colors.purpleAccent : (station.type == 'Fast' ? Colors.orange : _kPrimary);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.ev_station_rounded, color: typeColor, size: 28),
                ),
                const SizedBox(width: 16),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(station.name,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          if (station.distance > 0)
                            Text('${station.distance.toStringAsFixed(1)} km',
                                style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _tag(station.type, typeColor),
                          const SizedBox(width: 8),
                          _tag(station.chargingSpeed, Colors.white70),
                          const SizedBox(width: 8),
                          _tag(station.costPerKwh == 0 ? 'Free' : '₹${(station.costPerKwh * 83).toStringAsFixed(0)}/kWh', Colors.green),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(isAvailable ? Icons.check_circle : Icons.cancel, 
                               color: isAvailable ? _kAccent : Colors.red, size: 14),
                          const SizedBox(width: 6),
                          Text('${station.availablePorts} of ${station.totalPorts} available',
                              style: TextStyle(color: isAvailable ? _kAccent : Colors.red, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showStationDetails(station),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: const Text('Details'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _startNavigation(station),
                    icon: const Icon(Icons.navigation_rounded, size: 18, color: Colors.black),
                    label: const Text('Navigate', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showStationDetails(ChargingStationModel station) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(station.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 12),
            Text('${station.type} Charger • ${station.chargingSpeed}', style: const TextStyle(color: _kPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            _detailRow('Available Ports', '${station.availablePorts} of ${station.totalPorts} ports free'),
            _detailRow('Tariff', '₹${(station.costPerKwh * 83).toStringAsFixed(0)} / kWh'),
            if (station.lat != 0) _detailRow('Location', '${station.lat.toStringAsFixed(4)}, ${station.lng.toStringAsFixed(4)}'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _startNavigation(station);
                },
                icon: const Icon(Icons.navigation_rounded, color: Colors.black),
                label: const Text('Navigate to Station', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: _kAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startNavigation(ChargingStationModel station) async {
    final lat = station.lat;
    final lng = station.lng;
    // Try Android geo: intent first, fall back to Google Maps https
    final geoUrl = Uri.parse('geo:$lat,$lng?q=$lat,$lng(${Uri.encodeComponent(station.name)})');
    final mapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(geoUrl)) {
      await launchUrl(geoUrl);
    } else if (await canLaunchUrl(mapsUrl)) {
      await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cannot open maps for ${station.name}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}
