// Notifications Screen — with category filter chips and AppState integration
import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with AppStateConsumer<NotificationsScreen> {
  NotifCategory? _filter; // null = All

  List<NotificationModel> get _filtered {
    final all = AppState().notifications;
    return _filter == null ? all : all.where((n) => n.category == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final unread = AppState().unreadCount;
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: Text('Notifications${unread > 0 ? ' ($unread)' : ''}'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: AppState().markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter chips ──────────────────────────────────────────────────
          Container(
            color: AppTheme.white,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(null, 'All', Icons.notifications_outlined),
                  _chip(NotifCategory.alert,     'Alerts',     Icons.warning_amber_rounded),
                  _chip(NotifCategory.task,      'Tasks',      Icons.assignment_outlined),
                  _chip(NotifCategory.report,    'Reports',    Icons.report_outlined),
                  _chip(NotifCategory.milestone, 'Milestones', Icons.emoji_events_outlined),
                  _chip(NotifCategory.general,   'General',    Icons.campaign_outlined),
                ],
              ),
            ),
          ),

          // ── List ──────────────────────────────────────────────────────────
          Expanded(
            child: _filtered.isEmpty
                ? const Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.notifications_none, size: 56, color: AppTheme.greyMid),
                      SizedBox(height: 12),
                      Text('No notifications here', style: TextStyle(color: AppTheme.textSecondary)),
                    ]),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _card(_filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(NotifCategory? cat, String label, IconData icon) {
    final sel = _filter == cat;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        selected: sel,
        label: Row(children: [
          Icon(icon, size: 13, color: sel ? Colors.white : AppTheme.greyDark),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: sel ? Colors.white : AppTheme.greyDark)),
        ]),
        onSelected: (_) => setState(() => _filter = sel ? null : cat),
        selectedColor: AppTheme.primaryGreen,
        backgroundColor: AppTheme.greyLight,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _card(NotificationModel n) {
    return GestureDetector(
      onTap: () => AppState().markRead(n.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: n.isRead ? AppTheme.white : AppTheme.surfaceGreen.withOpacity(0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: n.isRead ? const Color(0xFFE5E7EB) : AppTheme.primaryGreen.withOpacity(0.3),
          ),
          boxShadow: n.isRead ? null : [
            BoxShadow(color: AppTheme.primaryGreen.withOpacity(0.07), blurRadius: 8),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon badge
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _catColor(n.category).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_catIcon(n.category), color: _catColor(n.category), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(n.title,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
                              color: AppTheme.textPrimary)),
                    ),
                    if (!n.isRead)
                      Container(
                        width: 8, height: 8,
                        decoration: const BoxDecoration(
                            color: AppTheme.primaryGreen, shape: BoxShape.circle),
                      ),
                  ]),
                  const SizedBox(height: 4),
                  Text(n.body,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    _categoryTag(n.category),
                    const Spacer(),
                    Text(AppUtils.timeAgo(n.receivedAt),
                        style: const TextStyle(fontSize: 11, color: AppTheme.greyMid)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryTag(NotifCategory cat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _catColor(cat).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(cat.name.toUpperCase(),
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _catColor(cat))),
    );
  }

  Color _catColor(NotifCategory c) => switch (c) {
    NotifCategory.alert     => AppTheme.urgencyCritical,
    NotifCategory.task      => AppTheme.primaryGreen,
    NotifCategory.report    => AppTheme.info,
    NotifCategory.milestone => const Color(0xFFFF8F00),
    NotifCategory.general   => AppTheme.greyDark,
  };

  IconData _catIcon(NotifCategory c) => switch (c) {
    NotifCategory.alert     => Icons.warning_rounded,
    NotifCategory.task      => Icons.assignment_turned_in,
    NotifCategory.report    => Icons.description_outlined,
    NotifCategory.milestone => Icons.emoji_events,
    NotifCategory.general   => Icons.campaign,
  };
}
