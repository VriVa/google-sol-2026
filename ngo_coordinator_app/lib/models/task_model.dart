import 'report_model.dart';
import 'sync_model.dart';

enum TaskStatus { open, assigned, accepted, inProgress, completed, verified, cancelled }

// ── Status History Entry ──────────────────────────────────────────────────────
class TaskStatusChange {
  final TaskStatus status;
  final DateTime   at;
  final String?    note;
  const TaskStatusChange({required this.status, required this.at, this.note});
}

// ── TaskModel ─────────────────────────────────────────────────────────────────
class TaskModel {
  final String   id;
  final String   title;
  final String   description;
  final String   requiredSkill;
  final String   assignedNgo;
  final String   location;
  final double?  latitude;
  final double?  longitude;
  final UrgencyLevel urgency;
  final TaskStatus   status;
  final String   timeNeeded;
  final String?  assignedVolunteerId;
  final String?  assignedVolunteerName;
  final String   linkedReportId;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String?  completionProofUrl;
  final double   distanceKm;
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
    UrgencyLevel.low      => 'Low',
    UrgencyLevel.medium   => 'Medium',
    UrgencyLevel.high     => 'High',
    UrgencyLevel.critical => 'Critical',
  };

  String get statusLabel => switch (status) {
    TaskStatus.open       => 'Open',
    TaskStatus.assigned   => 'Assigned',
    TaskStatus.accepted   => 'Accepted',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed  => 'Completed',
    TaskStatus.verified   => 'Verified',
    TaskStatus.cancelled  => 'Cancelled',
  };

  bool get isActive => status != TaskStatus.completed &&
      status != TaskStatus.verified && status != TaskStatus.cancelled;

  TaskModel copyWith({
    TaskStatus?   status,
    String?       assignedVolunteerId,
    String?       assignedVolunteerName,
    List<TaskStatusChange>? statusHistory,
    DateTime?     completedAt,
    String?       completionProofUrl,
    SyncStatus?   syncStatus,
  }) {
    return TaskModel(
      id:                   id,
      title:                title,
      description:          description,
      requiredSkill:        requiredSkill,
      assignedNgo:          assignedNgo,
      location:             location,
      latitude:             latitude,
      longitude:            longitude,
      urgency:              urgency,
      status:               status ?? this.status,
      timeNeeded:           timeNeeded,
      assignedVolunteerId:  assignedVolunteerId ?? this.assignedVolunteerId,
      assignedVolunteerName:assignedVolunteerName ?? this.assignedVolunteerName,
      linkedReportId:       linkedReportId,
      createdAt:            createdAt,
      completedAt:          completedAt ?? this.completedAt,
      completionProofUrl:   completionProofUrl ?? this.completionProofUrl,
      distanceKm:           distanceKm,
      statusHistory:        statusHistory ?? this.statusHistory,
      syncStatus:           syncStatus ?? this.syncStatus,
    );
  }
}

// ── Dummy Tasks ───────────────────────────────────────────────────────────────
final List<TaskModel> dummyTasks = [
  TaskModel(
    id: 't1', title: 'Distribute Food Packets at Sector 7',
    description: 'Help distribute 500 food packets to flood-affected families. Requires physical stamina and teamwork.',
    requiredSkill: 'Logistics', assignedNgo: 'Asha Foundation',
    location: 'Sector 7, Mumbai', urgency: UrgencyLevel.critical,
    status: TaskStatus.open, timeNeeded: '4 hours', linkedReportId: 'r1',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    distanceKm: 1.2, latitude: 19.0760, longitude: 72.8777,
    statusHistory: [TaskStatusChange(status: TaskStatus.open, at: DateTime.now().subtract(const Duration(hours: 3)))],
  ),
  TaskModel(
    id: 't2', title: 'Medical Support at Dharavi Camp',
    description: 'Assist medical professionals in attending to dehydrated and injured patients at shelter camp.',
    requiredSkill: 'First Aid', assignedNgo: 'Red Crescent Society',
    location: 'Dharavi, Mumbai', urgency: UrgencyLevel.high,
    status: TaskStatus.accepted, timeNeeded: '6 hours',
    assignedVolunteerId: 'v1', assignedVolunteerName: 'Priya Sharma',
    linkedReportId: 'r2',
    createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    distanceKm: 3.5, latitude: 19.0412, longitude: 72.8543,
    statusHistory: [
      TaskStatusChange(status: TaskStatus.open,     at: DateTime.now().subtract(const Duration(hours: 6))),
      TaskStatusChange(status: TaskStatus.assigned,  at: DateTime.now().subtract(const Duration(hours: 5))),
      TaskStatusChange(status: TaskStatus.accepted,  at: DateTime.now().subtract(const Duration(hours: 4)), note: 'Priya accepted the task'),
    ],
  ),
  TaskModel(
    id: 't3', title: 'Teach Children at Temporary Learning Centre',
    description: 'Conduct educational activities for children displaced by floods.',
    requiredSkill: 'Teaching', assignedNgo: 'Teach for India',
    location: 'Govandi, Mumbai', urgency: UrgencyLevel.medium,
    status: TaskStatus.open, timeNeeded: '3 hours', linkedReportId: 'r3',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    distanceKm: 5.8, latitude: 19.0725, longitude: 72.9294,
    statusHistory: [TaskStatusChange(status: TaskStatus.open, at: DateTime.now().subtract(const Duration(days: 1)))],
  ),
  TaskModel(
    id: 't4', title: 'Set Up Emergency Shelters',
    description: 'Help erect temporary tents and organize shelter space for 20 displaced families.',
    requiredSkill: 'Construction', assignedNgo: 'Habitat for Humanity',
    location: 'Bandra East, Mumbai', urgency: UrgencyLevel.critical,
    status: TaskStatus.open, timeNeeded: '8 hours', linkedReportId: 'r4',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    distanceKm: 7.2, latitude: 19.0544, longitude: 72.8405,
    statusHistory: [TaskStatusChange(status: TaskStatus.open, at: DateTime.now().subtract(const Duration(hours: 2)))],
  ),
  TaskModel(
    id: 't5', title: 'Counseling Session for Trauma Victims',
    description: 'Provide emotional support and counseling to individuals affected by recent floods.',
    requiredSkill: 'Counseling', assignedNgo: 'iCall Foundation',
    location: 'Andheri, Mumbai', urgency: UrgencyLevel.medium,
    status: TaskStatus.inProgress, timeNeeded: '2 hours',
    assignedVolunteerId: 'v3', assignedVolunteerName: 'Ayesha Khan',
    linkedReportId: 'r3',
    createdAt: DateTime.now().subtract(const Duration(hours: 8)),
    distanceKm: 4.1, latitude: 19.1136, longitude: 72.8697,
    statusHistory: [
      TaskStatusChange(status: TaskStatus.open,       at: DateTime.now().subtract(const Duration(hours: 8))),
      TaskStatusChange(status: TaskStatus.assigned,    at: DateTime.now().subtract(const Duration(hours: 7))),
      TaskStatusChange(status: TaskStatus.accepted,    at: DateTime.now().subtract(const Duration(hours: 6))),
      TaskStatusChange(status: TaskStatus.inProgress,  at: DateTime.now().subtract(const Duration(hours: 2)), note: 'Ayesha started the session'),
    ],
  ),
  TaskModel(
    id: 't6', title: 'Clean Water Distribution Drive',
    description: 'Distribute purified water packets to 300 families in Kurla camp area.',
    requiredSkill: 'Logistics', assignedNgo: 'Asha Foundation',
    location: 'Kurla, Mumbai', urgency: UrgencyLevel.low,
    status: TaskStatus.completed, timeNeeded: '5 hours',
    assignedVolunteerId: 'v1', assignedVolunteerName: 'Priya Sharma',
    linkedReportId: 'r5',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    completedAt: DateTime.now().subtract(const Duration(days: 1)),
    distanceKm: 2.3, latitude: 19.0726, longitude: 72.8826,
    statusHistory: [
      TaskStatusChange(status: TaskStatus.open,       at: DateTime.now().subtract(const Duration(days: 2))),
      TaskStatusChange(status: TaskStatus.assigned,    at: DateTime.now().subtract(const Duration(days: 2))),
      TaskStatusChange(status: TaskStatus.accepted,    at: DateTime.now().subtract(const Duration(hours: 30))),
      TaskStatusChange(status: TaskStatus.inProgress,  at: DateTime.now().subtract(const Duration(hours: 28))),
      TaskStatusChange(status: TaskStatus.completed,   at: DateTime.now().subtract(const Duration(days: 1)), note: 'Distributed to 300 families'),
    ],
  ),
];
