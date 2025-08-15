import 'package:flutter/material.dart';

import '../widgets/app_drawer.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Dashboard')),
      drawer: const AppDrawer(),
      body: const Center(
        child: Text(
          'Welcome to your Seller Dashboard.\nWe’ll add stats & orders here soon.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
