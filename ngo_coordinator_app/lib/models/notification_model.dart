// Model: NotificationModel — extended with categories and copyWith

enum NotificationType { urgentAlert, taskAssigned, reportVerified, taskCompleted, announcement }
enum NotifCategory    { task, report, alert, milestone, general }

class NotificationModel {
  final String           id;
  final String           title;
  final String           body;
  final NotificationType type;
  final NotifCategory    category;
  final DateTime         receivedAt;
  final bool             isRead;
  final String?          linkedId;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.category = NotifCategory.general,
    required this.receivedAt,
    this.isRead = false,
    this.linkedId,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
    id: id, title: title, body: body, type: type, category: category,
    receivedAt: receivedAt, isRead: isRead ?? this.isRead, linkedId: linkedId,
  );
}

// ── Dummy Notifications ───────────────────────────────────────────────────────
final List<NotificationModel> dummyNotifications = [
  NotificationModel(
    id: 'n1', title: '🚨 Critical Alert: Flood Victims Need Help',
    body: 'Sector 7 reports critical need for food supplies. 200 people affected.',
    type: NotificationType.urgentAlert, category: NotifCategory.alert,
    receivedAt: DateTime.now().subtract(const Duration(minutes: 15)),
    isRead: false, linkedId: 'r1',
  ),
  NotificationModel(
    id: 'n2', title: '📋 Task Assigned: Medical Support',
    body: 'You have been assigned to Medical Support at Dharavi Camp.',
    type: NotificationType.taskAssigned, category: NotifCategory.task,
    receivedAt: DateTime.now().subtract(const Duration(hours: 2)),
    isRead: false, linkedId: 't2',
  ),
  NotificationModel(
    id: 'n3', title: '✅ Report Verified',
    body: 'Your report "Children out of school" has been verified by the admin.',
    type: NotificationType.reportVerified, category: NotifCategory.report,
    receivedAt: DateTime.now().subtract(const Duration(hours: 5)),
    isRead: true, linkedId: 'r3',
  ),
  NotificationModel(
    id: 'n4', title: '🎉 Task Completed',
    body: 'Great work! Clean Water Distribution Drive has been marked as completed.',
    type: NotificationType.taskCompleted, category: NotifCategory.task,
    receivedAt: DateTime.now().subtract(const Duration(days: 1)),
    isRead: true, linkedId: 't6',
  ),
  NotificationModel(
    id: 'n5', title: '📢 NGO Announcement: Training Camp',
    body: 'Asha Foundation is hosting a first aid training camp this Sunday at 10 AM.',
    type: NotificationType.announcement, category: NotifCategory.general,
    receivedAt: DateTime.now().subtract(const Duration(days: 2)),
    isRead: true,
  ),
  NotificationModel(
    id: 'n6', title: '🏆 Milestone: 20 Tasks Completed!',
    body: 'You have completed 20 tasks! Keep making a difference.',
    type: NotificationType.announcement, category: NotifCategory.milestone,
    receivedAt: DateTime.now().subtract(const Duration(days: 3)),
    isRead: true,
  ),
];
