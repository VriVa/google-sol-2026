import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
  GoogleMapController? _controller;

  static const LatLng _fallbackCenter = LatLng(19.0760, 72.8777);

  @override
  Widget build(BuildContext context) {
    final markers = _buildMarkers();
    final center = _bestCenter(markers);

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
              _controller?.animateCamera(
                CameraUpdate.newLatLngZoom(center, 13),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: center, zoom: 11.5),
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            markers: markers,
            onMapCreated: (controller) {
              _controller = controller;
            },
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
                    _controller?.animateCamera(CameraUpdate.zoomIn());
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
                    _controller?.animateCamera(CameraUpdate.zoomOut());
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

  Set<Marker> _buildMarkers() {
    final reportMarkers = AppState().reports
        .where((report) => report.latitude != null && report.longitude != null)
        .map(
          (report) => Marker(
            markerId: MarkerId('report_${report.id}'),
            position: LatLng(report.latitude!, report.longitude!),
            infoWindow: InfoWindow(
              title: report.title,
              snippet: '${report.categoryLabel} · ${report.urgencyLabel}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _reportHue(report.urgency),
            ),
          ),
        )
        .toSet();

    final taskMarkers = AppState().tasks
        .where((task) => task.latitude != null && task.longitude != null)
        .map(
          (task) => Marker(
            markerId: MarkerId('task_${task.id}'),
            position: LatLng(task.latitude!, task.longitude!),
            infoWindow: InfoWindow(
              title: task.title,
              snippet: 'Task · ${task.statusLabel}',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
          ),
        )
        .toSet();

    return {...reportMarkers, ...taskMarkers};
  }

  LatLng _bestCenter(Set<Marker> markers) {
    if (markers.isEmpty) return _fallbackCenter;
    final first = markers.first.position;
    return LatLng(first.latitude, first.longitude);
  }

  double _reportHue(UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return BitmapDescriptor.hueRed;
      case UrgencyLevel.high:
        return BitmapDescriptor.hueOrange;
      case UrgencyLevel.medium:
        return BitmapDescriptor.hueYellow;
      case UrgencyLevel.low:
        return BitmapDescriptor.hueGreen;
    }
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

  void _showNearbyTasksSheet(BuildContext context, LatLng center) {
    final nearbyTasks =
        AppState().tasks
            .where((task) => task.latitude != null && task.longitude != null)
            .map(
              (task) => (
                task: task,
                distance: _distanceKm(
                  center.latitude,
                  center.longitude,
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
              child: ListView(
                children: nearbyTasks
                    .map(
                      (item) => ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppUtils.getUrgencyColor(
                            item.task.urgency,
                          ).withOpacity(0.1),
                          child: Icon(
                            Icons.task_alt,
                            color: AppUtils.getUrgencyColor(item.task.urgency),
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
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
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
