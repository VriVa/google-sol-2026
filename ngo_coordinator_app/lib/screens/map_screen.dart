import 'dart:math';

import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../models/task_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with AppStateConsumer<MapScreen> {
  bool _showLegend = true;

  static const double _fallbackLat = 19.0760;
  static const double _fallbackLng = 72.8777;

  @override
  Widget build(BuildContext context) {
    final allItems = _buildMapItems();
    final center = _bestCenter();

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
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Center: ${center['lat']?.toStringAsFixed(2)}, ${center['lng']?.toStringAsFixed(2)}',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // ── Simplified map placeholder for web ────────────────────────────
          Container(
            color: Colors.blue.shade100,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_on,
                    size: 64,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Heatmap View',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${allItems['reports']?.length ?? 0} Reports • ${allItems['tasks']?.length ?? 0} Tasks',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.list),
                    label: const Text('View List'),
                    onPressed: () => _showNearbyTasksSheet(context, center),
                  ),
                ],
              ),
            ),
          ),
          if (_showLegend)
            Positioned(left: 16, bottom: 100, child: _buildLegendCard()),
          Positioned(left: 16, right: 16, top: 16, child: _buildSummaryCard()),
          Positioned(
            right: 16,
            bottom: 80,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Zoomed in')),
                    );
                  },
                  backgroundColor: AppTheme.white,
                  foregroundColor: AppTheme.textPrimary,
                  elevation: 2,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Zoomed out')),
                    );
                  },
                  backgroundColor: AppTheme.white,
                  foregroundColor: AppTheme.textPrimary,
                  elevation: 2,
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.extended(
                  heroTag: 'nearby',
                  onPressed: () {
                    _showNearbyTasksSheet(context, center);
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

  Map<String, dynamic> _buildMapItems() {
    final reports = AppState()
        .reports
        .where((report) => report.latitude != null && report.longitude != null)
        .toList();

    final tasks = AppState()
        .tasks
        .where((task) => task.latitude != null && task.longitude != null)
        .toList();

    return {'reports': reports, 'tasks': tasks};
  }

  Map<String, double> _bestCenter() {
    final items = _buildMapItems();
    final reports = items['reports'] as List<ReportModel>?;
    final tasks = items['tasks'] as List<TaskModel>?;

    if ((reports?.isNotEmpty ?? false) && reports!.isNotEmpty) {
      return {
        'lat': reports.first.latitude!,
        'lng': reports.first.longitude!,
      };
    }
    if ((tasks?.isNotEmpty ?? false) && tasks!.isNotEmpty) {
      return {
        'lat': tasks.first.latitude!,
        'lng': tasks.first.longitude!,
      };
    }

    return {'lat': _fallbackLat, 'lng': _fallbackLng};
  }

  UrgencyLevel _getReportUrgency(ReportModel report) {
    return report.urgency;
  }

  Widget _buildLegendCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10),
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
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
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
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: UrgencyLevel.values.reversed.map((u) {
          final count = AppState().reports.where((r) => r.urgency == u).length;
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

  void _showNearbyTasksSheet(
      BuildContext context, Map<String, double> center) {
    final centerLat = center['lat'] ?? _fallbackLat;
    final centerLng = center['lng'] ?? _fallbackLng;

    final nearbyTasks = AppState()
        .tasks
        .where((task) => task.latitude != null && task.longitude != null)
        .map(
          (task) => (
            task: task,
            distance: _distanceKm(
              centerLat,
              centerLng,
              task.latitude!,
              task.longitude!,
            ),
          ),
        )
        .where((item) => item.distance <= 8)
        .toList()
      ..sort((a, b) => a.distance.compareTo(b.distance));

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
              child: nearbyTasks.isEmpty
                  ? Center(
                      child: Text(
                        'No tasks nearby',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView(
                      children: nearbyTasks
                          .map(
                            (item) => ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppUtils
                                    .getUrgencyColor(
                                      item.task.urgency,
                                    )
                                    .withOpacity(0.1),
                                child: Icon(
                                  Icons.task_alt,
                                  color: AppUtils.getUrgencyColor(
                                      item.task.urgency),
                                  size: 18,
                                ),
                              ),
                              title: Text(
                                item.task.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${item.distance.toStringAsFixed(1)} km • ${item.task.timeNeeded}',
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios,
                                  size: 14),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degToRad(double degree) => degree * (pi / 180);
}
