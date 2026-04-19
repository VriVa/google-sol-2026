import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';

class ActivityTimelineScreen extends StatelessWidget {
  const ActivityTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> _activities = [
      {'title': 'Task Completed', 'desc': 'Food distribution at Dadar Station', 'icon': Icons.check_circle, 'color': AppTheme.success, 'time': DateTime.now().subtract(const Duration(hours: 2))},
      {'title': 'Task Accepted', 'desc': 'Food distribution at Dadar Station', 'icon': Icons.handshake, 'color': AppTheme.primaryGreen, 'time': DateTime.now().subtract(const Duration(hours: 5))},
      {'title': 'Achievement Earned', 'desc': 'Community Hero Badge', 'icon': Icons.emoji_events, 'color': const Color(0xFFFFD700), 'time': DateTime.now().subtract(const Duration(days: 1))},
      {'title': 'Report Verified', 'desc': 'Medical camp requirement in Andheri', 'icon': Icons.verified, 'color': AppTheme.info, 'time': DateTime.now().subtract(const Duration(days: 1, hours: 4))},
      {'title': 'Report Created', 'desc': 'Medical camp requirement in Andheri', 'icon': Icons.campaign, 'color': AppTheme.warning, 'time': DateTime.now().subtract(const Duration(days: 1, hours: 8))},
    ];

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(title: const Text('Activity Timeline'), backgroundColor: AppTheme.white),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: _activities.length,
        itemBuilder: (context, index) {
          final act = _activities[index];
          final isLast = index == _activities.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: act['color'].withOpacity(0.2), shape: BoxShape.circle),
                        child: Icon(act['icon'], color: act['color'], size: 16),
                      ),
                      if (!isLast) Expanded(child: VerticalDivider(color: AppTheme.greyLight, thickness: 2)),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24.0, left: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(act['title'], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(act['desc'], style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        const SizedBox(height: 8),
                        Text(AppUtils.timeAgo(act['time']), style: const TextStyle(color: AppTheme.greyMid, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
