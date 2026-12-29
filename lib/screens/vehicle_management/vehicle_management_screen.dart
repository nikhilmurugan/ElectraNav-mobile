import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/vehicle_model.dart';

const _kPrimary = Color(0xFF00B4D8);
const _kAccent = Color(0xFF00E676);
const _kDarkBg = Color(0xFF060B18);
const _kCard = Color(0xFF112240);

class VehicleManagementScreen extends StatelessWidget {
  const VehicleManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final vehicles = appProvider.vehicles;
    final activeVehicle = appProvider.selectedVehicle;

    return Scaffold(
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        backgroundColor: _kDarkBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Vehicle Management', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: _kPrimary),
            onPressed: () => _showAddVehicleModal(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Active vehicle highlight card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF0077B6), _kPrimary],
              ),
              boxShadow: [
                BoxShadow(color: _kPrimary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                      child: const Text('ACTIVE VEHICLE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
                    ),
                    const Icon(Icons.bolt, color: Colors.yellow, size: 24),
                  ],
                ),
                const SizedBox(height: 12),
                Text(activeVehicle.name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Capacity: ${activeVehicle.batteryCapacity.toInt()} kWh • Max Range: ${activeVehicle.maxRange.toInt()} km', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _heroStat('Battery', '${activeVehicle.currentCharge.toInt()}%'),
                    const SizedBox(width: 24),
                    _heroStat('Est. Range', '${(activeVehicle.currentCharge * 4.0).toInt()} km'),
                    const SizedBox(width: 24),
                    _heroStat('Health', '98.2%'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('All Connected Vehicles', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...vehicles.map((v) {
            final isSelected = v.id == activeVehicle.id;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isSelected ? _kPrimary : Colors.white.withValues(alpha: 0.05), width: isSelected ? 2 : 1),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (isSelected ? _kPrimary : Colors.white24).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.electric_car, color: isSelected ? _kPrimary : Colors.white70),
                ),
                title: Text(v.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                subtitle: Text('${v.batteryCapacity.toInt()} kWh • Range: ${v.maxRange.toInt()} km', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: isSelected
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _kAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                        child: const Text('Active', style: TextStyle(color: _kAccent, fontWeight: FontWeight.w700, fontSize: 12)),
                      )
                    : OutlinedButton(
                        onPressed: () => appProvider.selectVehicle(v.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _kPrimary,
                          side: const BorderSide(color: _kPrimary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Select'),
                      ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _heroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
      ],
    );
  }

  void _showAddVehicleModal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final capCtrl = TextEditingController(text: '75');
    final rangeCtrl = TextEditingController(text: '350');

    showModalBottomSheet(
      context: context,
      backgroundColor: _kCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add New EV', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Vehicle Name (e.g. BMW i4)', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: capCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Battery Capacity (kWh)', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: rangeCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Max Range (km)', labelStyle: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isNotEmpty) {
                    final newVehicle = VehicleModel(
                      id: 'v_${DateTime.now().millisecondsSinceEpoch}',
                      name: nameCtrl.text.trim(),
                      batteryCapacity: double.tryParse(capCtrl.text) ?? 75.0,
                      currentCharge: 80.0,
                      maxRange: double.tryParse(rangeCtrl.text) ?? 350.0,
                    );
                    context.read<AppProvider>().addVehicle(newVehicle);
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: _kPrimary, padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Add Vehicle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
