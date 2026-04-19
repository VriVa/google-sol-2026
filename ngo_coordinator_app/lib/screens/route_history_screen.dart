import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RouteHistoryScreen extends StatelessWidget {
  const RouteHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(title: const Text('Route & Activity History'), backgroundColor: AppTheme.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Aggregated Stats
          Row(
            children: [
              _statCard('Total Travel', '142 km', Icons.route),
              const SizedBox(width: 12),
              _statCard('Time Active', '38 hrs', Icons.timer),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Areas Visited', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 16),
          _areaTile('Dadar Station Area', 14, 4.2),
          _areaTile('Andheri West', 8, 2.8),
          _areaTile('Bandra Kurla Complex', 6, 1.5),
        ],
      ),
    );
  }

  Widget _statCard(String label, String val, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: Colors.white70, size: 24),
            const SizedBox(height: 8),
            Text(val, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _areaTile(String name, int tasks, double distance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.surfaceGreen, shape: BoxShape.circle),
            child: const Icon(Icons.location_on, color: AppTheme.primaryGreen),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text('$tasks tasks completed', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text('${distance}km', style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryGreen)),
        ],
      ),
    );
  }
}
