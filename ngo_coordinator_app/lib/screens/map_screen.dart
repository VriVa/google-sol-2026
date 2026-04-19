// Map Screen
// Google Maps Integration: Replace placeholder with google_maps_flutter
// Firebase Integration: Stream report locations in real-time
// Heatmap: Use marker clustering and urgency-colored pins

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _showLegend = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Heatmap'),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: Icon(
              _showLegend ? Icons.info : Icons.info_outline,
              color: AppTheme.primaryGreen,
            ),
            onPressed: () => setState(() => _showLegend = !_showLegend),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              // TODO: Center map on user's GPS location
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map Placeholder
          // TODO: Replace with GoogleMap widget from google_maps_flutter package
          // TODO: Add Markers with BitmapDescriptor for urgency-colored pins
          // TODO: Enable clustering with google_maps_cluster_manager
          Container(
            color: const Color(0xFFE8F0E8),
            child: Stack(
              children: [
                // Grid background (map simulation)
                CustomPaint(
                  painter: _GridPainter(),
                  child: const SizedBox.expand(),
                ),
                const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, size: 64, color: AppTheme.primaryGreen),
                      SizedBox(height: 12),
                      Text(
                        'Google Maps',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreenDark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '// TODO: Add google_maps_flutter dependency\n// and integrate GoogleMap widget here',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                // Report markers simulation
                ..._buildSimulatedMarkers(),
              ],
            ),
          ),

          // Legend overlay
          if (_showLegend)
            Positioned(
              left: 16,
              bottom: 100,
              child: _buildLegendCard(),
            ),

          // Reports summary card
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: _buildSummaryCard(),
          ),

          // Nearby tasks FAB area
          Positioned(
            right: 16,
            bottom: 80,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  onPressed: () {},
                  backgroundColor: AppTheme.white,
                  foregroundColor: AppTheme.textPrimary,
                  elevation: 2,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  onPressed: () {},
                  backgroundColor: AppTheme.white,
                  foregroundColor: AppTheme.textPrimary,
                  elevation: 2,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.extended(
                  heroTag: 'nearby',
                  onPressed: () {
                    _showNearbyTasksSheet(context);
                  },
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.near_me, size: 18),
                  label: const Text('Nearby', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSimulatedMarkers() {
    final positions = [
      (0.35, 0.38, UrgencyLevel.critical),
      (0.55, 0.45, UrgencyLevel.high),
      (0.45, 0.55, UrgencyLevel.medium),
      (0.65, 0.65, UrgencyLevel.low),
      (0.28, 0.6, UrgencyLevel.critical),
    ];

    return positions.map((p) {
      return Positioned(
        left: MediaQuery.of(context).size.width * p.$1,
        top: MediaQuery.of(context).size.height * p.$2,
        child: _buildMarker(p.$3),
      );
    }).toList();
  }

  Widget _buildMarker(UrgencyLevel urgency) {
    final color = AppUtils.getUrgencyColor(urgency);
    return Column(
      children: [
        Container(
          height: 32,
          width: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.warning_rounded, color: Colors.white, size: 16),
        ),
        CustomPaint(
          painter: _MarkerTrianglePainter(color),
          child: const SizedBox(height: 8, width: 12),
        ),
      ],
    );
  }

  Widget _buildLegendCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Urgency Legend',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ...UrgencyLevel.values.map((u) {
            final color = AppUtils.getUrgencyColor(u);
            final labels = ['Low', 'Medium', 'High', 'Critical'];
            final label = labels[u.index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 12,
                    width: 12,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: UrgencyLevel.values.reversed.map((u) {
          final count = dummyReports.where((r) => r.urgency == u).length;
          final color = AppUtils.getUrgencyColor(u);
          final labels = ['Critical', 'High', 'Medium', 'Low'];
          return _summaryItem(count.toString(), labels[3 - u.index], color);
        }).toList(),
      ),
    );
  }

  Widget _summaryItem(String count, String label, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  void _showNearbyTasksSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        decoration: const BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: AppTheme.greyLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nearby Urgent Tasks',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: dummyTasks
                    .where((t) => t.distanceKm < 5)
                    .map((t) => ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppUtils.getUrgencyColor(t.urgency).withOpacity(0.1),
                            child: Icon(
                              Icons.task_alt,
                              color: AppUtils.getUrgencyColor(t.urgency),
                              size: 18,
                            ),
                          ),
                          title: Text(t.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text('${t.distanceKm.toStringAsFixed(1)} km • ${t.timeNeeded}'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Grid background painter for map simulation
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0E8D0)
      ..strokeWidth = 0.5;

    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double j = 0; j < size.height; j += 30) {
      canvas.drawLine(Offset(0, j), Offset(size.width, j), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// Marker triangle tip painter
class _MarkerTrianglePainter extends CustomPainter {
  final Color color;
  _MarkerTrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
