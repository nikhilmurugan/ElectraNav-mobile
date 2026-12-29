import 'package:flutter/material.dart';

const _kDarkBg = Color(0xFF060B18);

class RouteResultScreen extends StatelessWidget {
  const RouteResultScreen({super.key});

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
        title: const Text('Route Results', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: const Center(
        child: Text('Integrated into Trip Planner Screen', style: TextStyle(color: Colors.white54)),
      ),
    );
  }
}
