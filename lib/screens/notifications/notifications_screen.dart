import 'package:flutter/material.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {'title': 'Battery Low', 'body': 'Your battery is below 20%. Please route to the nearest charging station.', 'time': '10 mins ago', 'icon': Icons.battery_alert, 'color': Colors.redAccent},
      {'title': 'Trip Analysis Ready', 'body': 'The AI has finished analyzing your route to Bengaluru. Check the recommended eco route.', 'time': '1 hour ago', 'icon': Icons.auto_awesome, 'color': _kAccent},
      {'title': 'Charging Completed', 'body': 'Your Tesla Model 3 has reached 100% charge. Unplug to avoid idle fees.', 'time': '2 hours ago', 'icon': Icons.battery_charging_full, 'color': _kPrimary},
      {'title': 'Weather Alert', 'body': 'Heavy rain detected on your planned route. Range estimation adjusted by -8%.', 'time': 'Yesterday', 'icon': Icons.cloud, 'color': Colors.orange},
      {'title': 'System Update', 'body': 'ElectraNav neural net models updated for better accuracy.', 'time': '2 days ago', 'icon': Icons.system_update, 'color': Colors.blueGrey},
    ];

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Notifications', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: _kPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final n = notifications[index];
          final color = n['color'] as Color;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(n['icon'] as IconData, color: color, size: 24),
              ),
              title: Text(n['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n['body'] as String, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.3)),
                    const SizedBox(height: 8),
                    Text(n['time'] as String, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
