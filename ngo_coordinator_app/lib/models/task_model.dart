import 'report_model.dart';
import 'sync_model.dart';

enum TaskStatus {
  open,
  assigned,
  accepted,
  inProgress,
  completed,
  verified,
  cancelled,
}

// ── Status History Entry ──────────────────────────────────────────────────────
class TaskStatusChange {
  final TaskStatus status;
  final DateTime at;
  final String? note;
  const TaskStatusChange({required this.status, required this.at, this.note});
}

// ── TaskModel ─────────────────────────────────────────────────────────────────
class TaskModel {
  final String id;
  final String title;
  final String description;
  final String requiredSkill;
  final String assignedNgo;
  final String location;
  final double? latitude;
  final double? longitude;
  final UrgencyLevel urgency;
  final TaskStatus status;
  final String timeNeeded;
  final String? assignedVolunteerId;
  final String? assignedVolunteerName;
  final String linkedReportId;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? completionProofUrl;
  final double distanceKm;
  final List<TaskStatusChange> statusHistory;
  final SyncStatus syncStatus;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredSkill,
    required this.assignedNgo,
    required this.location,
    this.latitude,
    this.longitude,
    required this.urgency,
    required this.status,
    required this.timeNeeded,
    this.assignedVolunteerId,
    this.assignedVolunteerName,
    required this.linkedReportId,
    required this.createdAt,
    this.completedAt,
    this.completionProofUrl,
    this.distanceKm = 0,
    this.statusHistory = const [],
    this.syncStatus = SyncStatus.synced,
  });

  String get urgencyLabel => switch (urgency) {
    UrgencyLevel.low => 'Low',
    UrgencyLevel.medium => 'Medium',
    UrgencyLevel.high => 'High',
    UrgencyLevel.critical => 'Critical',
  };

  String get statusLabel => switch (status) {
    TaskStatus.open => 'Open',
    TaskStatus.assigned => 'Assigned',
    TaskStatus.accepted => 'Accepted',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed => 'Completed',
    TaskStatus.verified => 'Verified',
    TaskStatus.cancelled => 'Cancelled',
  };

  bool get isActive =>
      status != TaskStatus.completed &&
      status != TaskStatus.verified &&
      status != TaskStatus.cancelled;

  TaskModel copyWith({
    TaskStatus? status,
    String? assignedVolunteerId,
    String? assignedVolunteerName,
    List<TaskStatusChange>? statusHistory,
    DateTime? completedAt,
    String? completionProofUrl,
    SyncStatus? syncStatus,
  }) {
    return TaskModel(
      id: id,
      title: title,
      description: description,
      requiredSkill: requiredSkill,
      assignedNgo: assignedNgo,
      location: location,
      latitude: latitude,
      longitude: longitude,
      urgency: urgency,
      status: status ?? this.status,
      timeNeeded: timeNeeded,
      assignedVolunteerId: assignedVolunteerId ?? this.assignedVolunteerId,
      assignedVolunteerName:
          assignedVolunteerName ?? this.assignedVolunteerName,
      linkedReportId: linkedReportId,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
      completionProofUrl: completionProofUrl ?? this.completionProofUrl,
      distanceKm: distanceKm,
      statusHistory: statusHistory ?? this.statusHistory,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}
