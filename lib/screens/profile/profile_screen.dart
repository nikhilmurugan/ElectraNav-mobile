import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../routes/app_routes.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: _kPrimary),
            onPressed: () => _showEditProfileDialog(context, appProvider),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar & Info
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _kPrimary, width: 3),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1A2F4A), Color(0xFF0D1B2A)],
                      ),
                      boxShadow: [
                        BoxShadow(color: _kPrimary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 5))
                      ],
                    ),
                    child: const Icon(Icons.person, size: 50, color: _kPrimary),
                  ),
                  const SizedBox(height: 16),
                  Text(appProvider.userName,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(appProvider.userEmail,
                        style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Responsive Metrics Grid without fixed overflow
            Row(
              children: [
                Expanded(child: _metricCard('Trips', '142')),
                const SizedBox(width: 10),
                Expanded(child: _metricCard('Distance', '12.4k', unit: 'km')),
                const SizedBox(width: 10),
                Expanded(child: _metricCard('Saved', '850', unit: 'kWh')),
              ],
            ),
            const SizedBox(height: 32),

            // Menu Items
            _sectionTitle('My Vehicles'),
            _menuItem(context, Icons.directions_car, 'Vehicle Management', () => Navigator.pushNamed(context, AppRoutes.vehicleManagement)),
            
            _sectionTitle('Activity'),
            _menuItem(context, Icons.history, 'Trip History', () => Navigator.pushNamed(context, AppRoutes.missionReplay)),
            _menuItem(context, Icons.bookmark_border, 'Saved Trips', () => Navigator.pushNamed(context, AppRoutes.savedTrips)),
            
            _sectionTitle('Preferences'),
            _menuItem(context, Icons.settings, 'Settings', () => Navigator.pushNamed(context, AppRoutes.settings)),
            _menuItem(context, Icons.color_lens, 'Theme', () => Provider.of<ThemeProvider>(context, listen: false).toggleTheme()),
            _menuItem(context, Icons.notifications, 'Notifications', () => Navigator.pushNamed(context, AppRoutes.notifications)),
            
            _sectionTitle('Support'),
            _menuItem(context, Icons.info_outline, 'About ElectraNav', () => _showAboutModal(context)),
            _menuItem(context, Icons.help_outline, 'Help & Support', () => _showSimpleDialog(context, 'Help & Support', 'Need assistance? Email support@electranav.ai')),

            const SizedBox(height: 32),

            // Logout
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: const Text('Logout', style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String title, String value, {String? unit}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                if (unit != null) ...[
                  const SizedBox(width: 2),
                  Text(unit, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(color: _kPrimary, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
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
          decoration: BoxDecoration(
            color: _kPrimary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white70, size: 20),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
              'ElectraNav is a state-of-the-art EV navigation system powered by Random Forest & LSTM neural networks. It optimizes charging stops, predicts energy degradation, and monitors digital twin telemetry in real-time.',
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

  void _showEditProfileDialog(BuildContext context, AppProvider appProvider) {
    final nameCtrl = TextEditingController(text: appProvider.userName);
    final emailCtrl = TextEditingController(text: appProvider.userEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _kCard,
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              appProvider.updateProfile(nameCtrl.text.trim(), emailCtrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: _kPrimary)),
          ),
        ],
      ),
    );
  }
}
