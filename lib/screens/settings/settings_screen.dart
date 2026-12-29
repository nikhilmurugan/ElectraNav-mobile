import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Appearance'),
          _switchTile('Dark Mode', Icons.dark_mode, themeProvider.isDark, (v) => themeProvider.toggleTheme()),
          
          _sectionTitle('Alerts & Notifications'),
          _switchTile('Push Notifications', Icons.notifications, appProvider.notificationsEnabled, (v) => appProvider.toggleNotifications(v)),
          _switchTile('Battery Alerts', Icons.battery_alert, appProvider.batteryAlertsEnabled, (v) => appProvider.toggleBatteryAlerts(v)),
          
          _sectionTitle('Preferences'),
          _dropdownTile('Language', Icons.language, appProvider.selectedLanguage, ['English', 'Spanish', 'French', 'German'], (v) {
            if (v != null) appProvider.setLanguage(v);
          }),
          _dropdownTile('Units', Icons.straighten, appProvider.selectedUnits, ['Metric (km, °C)', 'Imperial (mi, °F)'], (v) {
            if (v != null) appProvider.setUnits(v);
          }),
          
          _sectionTitle('Navigation'),
          _dropdownTile('Route Preference', Icons.route, appProvider.routePreference, ['Fastest', 'Eco', 'Shortest', 'Balanced'], (v) {
            if (v != null) appProvider.setRoutePreference(v);
          }),
          _dropdownTile('Map Type', Icons.map, appProvider.mapType, ['Default', 'Satellite', 'Terrain'], (v) {
            if (v != null) appProvider.setMapType(v);
          }),
          
          _sectionTitle('System'),
          _linkTile('Privacy Policy', Icons.privacy_tip, () => _showSimpleDialog(context, 'Privacy Policy', 'Your personal telemetry and route data are fully encrypted.')),
          _linkTile('About ElectraNav', Icons.info_outline, () => _showAboutModal(context)),
          
          const SizedBox(height: 24),
          const Center(
            child: Text('ElectraNav Version 1.0.0 (Build 42)',
                style: TextStyle(color: Colors.white38, fontSize: 12)),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _showSimpleDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(content, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: _kPrimary)),
          ),
        ],
      ),
    );
  }

  void _showAboutModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.electric_car, color: _kPrimary),
            SizedBox(width: 10),
            Text('About ElectraNav', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ElectraNav AI Trip Intelligence v1.0.0', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text(
              'ElectraNav is an intelligent EV route planner that combines machine learning energy prediction, live OSRM routing, digital twin battery telemetry, and charging station optimization.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            ),
            SizedBox(height: 12),
            Text('Developed by Google DeepMind Agentic Team', style: TextStyle(color: _kPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: _kPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 16),
      child: Text(title, style: const TextStyle(color: _kPrimary, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
    );
  }

  Widget _switchTile(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: _kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        value: value,
        onChanged: onChanged,
        activeThumbColor: _kPrimary,
      ),
    );
  }

  Widget _dropdownTile(String title, IconData icon, String value, List<String> options, ValueChanged<String?> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: _kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: DropdownButton<String>(
          value: value,
          dropdownColor: _kCard,
          underline: const SizedBox(),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: _kPrimary, fontWeight: FontWeight.w600),
          onChanged: onChanged,
          items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        ),
      ),
    );
  }

  Widget _linkTile(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: _kPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
        onTap: onTap,
      ),
    );
  }
}
