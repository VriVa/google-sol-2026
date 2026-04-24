// Model: NotificationModel — extended with categories and copyWith

enum NotificationType {
  urgentAlert,
  taskAssigned,
  reportVerified,
  taskCompleted,
  announcement,
}

enum NotifCategory { task, report, alert, milestone, general }

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final NotifCategory category;
  final DateTime receivedAt;
  final bool isRead;
  final String? linkedId;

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
    id: id,
    title: title,
    body: body,
    type: type,
    category: category,
    receivedAt: receivedAt,
    isRead: isRead ?? this.isRead,
    linkedId: linkedId,
  );
}
