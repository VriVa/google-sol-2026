import 'dart:async';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../models/ngo_branch_model.dart';

/// Local in-memory backend for NGO coordinator (no Firebase)
/// Uses correct field names from existing models: requiredSkill (singular), assignedNgo, linkedReportId
class LocalBackendService {
  static final LocalBackendService _instance = LocalBackendService._internal();
  factory LocalBackendService() => _instance;
  LocalBackendService._internal() {
    _initializeDemoData();
  }

  final List<ReportModel> _reports = [];
  final List<TaskModel> _tasks = [];
  final List<UserModel> _users = [];
  final List<NGOBranch> _branches = [];

  final _reportsController = StreamController<List<ReportModel>>.broadcast();
  final _tasksController = StreamController<List<TaskModel>>.broadcast();

  void _initializeDemoData() {
    // Demo users (expanded)
    _users.addAll([
      UserModel(
        id: 'u_admin_1',
        name: 'Priya Singh',
        email: 'priya.admin@ngo.org',
        role: UserRole.admin,
        skills: ['Leadership', 'Grant Writing'],
        languages: ['English', 'Hindi'],
        availability: 'Full-time',
        volunteerScore: 1200,
        tasksCompleted: 50,
        hoursVolunteered: 420.5,
        familiesHelped: 320,
      ),
      UserModel(
        id: 'u_volunteer_1',
        name: 'Alice Johnson',
        email: 'alice.j@example.com',
        role: UserRole.volunteer,
        skills: ['Distribution', 'Community Outreach'],
        languages: ['English'],
        availability: 'Weekends',
        volunteerScore: 780,
        tasksCompleted: 34,
        hoursVolunteered: 120.0,
        familiesHelped: 85,
      ),
      UserModel(
        id: 'u_volunteer_2',
        name: 'Mohammed Ali',
        email: 'mohammed.ali@example.com',
        role: UserRole.volunteer,
        skills: ['First Aid', 'Logistics'],
        languages: ['English', 'Arabic'],
        availability: 'Weekdays',
        volunteerScore: 540,
        tasksCompleted: 20,
        hoursVolunteered: 68.0,
        familiesHelped: 40,
      ),
      UserModel(
        id: 'u_volunteer_3',
        name: 'Sofia Gomez',
        email: 'sofia.gomez@example.com',
        role: UserRole.volunteer,
        skills: ['Childcare', 'Counseling'],
        languages: ['Spanish', 'English'],
        availability: 'Flexible',
        volunteerScore: 630,
        tasksCompleted: 27,
        hoursVolunteered: 95.0,
        familiesHelped: 60,
      ),
      UserModel(
        id: 'u_worker_1',
        name: 'Carlos Mendes',
        email: 'carlos.worker@ngo.org',
        role: UserRole.ngoWorker,
        skills: ['Coordination', 'Logistics'],
        languages: ['English', 'Portuguese'],
        availability: 'Full-time',
        volunteerScore: 300,
        tasksCompleted: 80,
        hoursVolunteered: 380.0,
        familiesHelped: 200,
      ),
      UserModel(
        id: 'u_volunteer_4',
        name: 'Nadia Hassan',
        email: 'nadia.hassan@example.com',
        role: UserRole.volunteer,
        skills: ['Counseling', 'Shelter Support'],
        languages: ['English', 'French'],
        availability: 'Evenings',
        volunteerScore: 410,
        tasksCompleted: 14,
        hoursVolunteered: 52.0,
        familiesHelped: 31,
      ),
      UserModel(
        id: 'u_volunteer_5',
        name: 'Ethan Brooks',
        email: 'ethan.brooks@example.com',
        role: UserRole.volunteer,
        skills: ['Logistics', 'Warehouse'],
        languages: ['English'],
        availability: 'Weekends',
        volunteerScore: 355,
        tasksCompleted: 11,
        hoursVolunteered: 41.5,
        familiesHelped: 22,
      ),
    ]);

    // Demo branches (using correct field names: city, region, etc.)
    _branches.addAll([
      NGOBranch(
        id: 'b_main',
        name: 'Main Office',
        city: 'Downtown',
        region: BranchRegion.central,
        volunteerCount: 45,
        activeCases: 12,
        completedTasks: 287,
        headName: 'Carol Manager',
        latitude: 40.7128,
        longitude: -74.0060,
      ),
      NGOBranch(
        id: 'b_west',
        name: 'West Branch',
        city: 'West Side',
        region: BranchRegion.west,
        volunteerCount: 28,
        activeCases: 8,
        completedTasks: 156,
        headName: 'David Admin',
        latitude: 40.7100,
        longitude: -74.0200,
      ),
      NGOBranch(
        id: 'b_north',
        name: 'North Outreach',
        city: 'North District',
        region: BranchRegion.north,
        volunteerCount: 22,
        activeCases: 6,
        completedTasks: 98,
        headName: 'Amina Patel',
        latitude: 40.7300,
        longitude: -74.0005,
      ),
      NGOBranch(
        id: 'b_east',
        name: 'East Center',
        city: 'East Market',
        region: BranchRegion.east,
        volunteerCount: 31,
        activeCases: 10,
        completedTasks: 141,
        headName: 'Lina Park',
        latitude: 40.7185,
        longitude: -73.9925,
      ),
      NGOBranch(
        id: 'b_south',
        name: 'South Hub',
        city: 'South Harbor',
        region: BranchRegion.south,
        volunteerCount: 19,
        activeCases: 5,
        completedTasks: 76,
        headName: 'Omar Farouk',
        latitude: 40.6988,
        longitude: -74.0152,
      ),
    ]);

    // Demo reports (using correct field: assignedVolunteerIds)
    _reports.addAll([
      ReportModel(
        id: 'r_001',
        title: 'Food shortage in Ward 5',
        description: 'Multiple families reporting lack of food supplies',
        category: ReportCategory.food,
        urgency: UrgencyLevel.high,
        location: 'Ward 5, Downtown',
        latitude: 40.7128,
        longitude: -74.0060,
        postedAt: DateTime.now().subtract(const Duration(hours: 2)),
        status: ReportStatus.pending,
        affectedPeople: 15,
        reportedById: 'u_volunteer_1',
        assignedVolunteerIds: [],
      ),
      ReportModel(
        id: 'r_002',
        title: 'Medical emergency - clinic down',
        description: 'Local clinic is out of power and supplies',
        category: ReportCategory.medical,
        urgency: UrgencyLevel.critical,
        location: 'Community Clinic, Main St',
        latitude: 40.7150,
        longitude: -74.0055,
        postedAt: DateTime.now().subtract(const Duration(hours: 5)),
        status: ReportStatus.resolved,
        affectedPeople: 50,
        reportedById: 'u_volunteer_2',
        assignedVolunteerIds: [],
      ),
      ReportModel(
        id: 'r_003',
        title: 'Water contamination report',
        description: 'Residents report discolored water from taps',
        category: ReportCategory.floodRelief,
        urgency: UrgencyLevel.high,
        location: 'North District',
        latitude: 40.7302,
        longitude: -74.0010,
        postedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        status: ReportStatus.pending,
        affectedPeople: 120,
        reportedById: 'u_volunteer_3',
        assignedVolunteerIds: [],
      ),
      ReportModel(
        id: 'r_004',
        title: 'Temporary shelter needed after fire',
        description: 'Several homes damaged after small block fire',
        category: ReportCategory.shelter,
        urgency: UrgencyLevel.critical,
        location: 'West Side, Block C',
        latitude: 40.7095,
        longitude: -74.0180,
        postedAt: DateTime.now().subtract(const Duration(hours: 10)),
        status: ReportStatus.pending,
        affectedPeople: 32,
        reportedById: 'u_volunteer_2',
        assignedVolunteerIds: [],
      ),
      ReportModel(
        id: 'r_005',
        title: 'School supplies shortage',
        description: 'Local school needs notebooks, pens, and backpacks',
        category: ReportCategory.education,
        urgency: UrgencyLevel.medium,
        location: 'East Market School Zone',
        latitude: 40.7182,
        longitude: -73.9930,
        postedAt: DateTime.now().subtract(const Duration(hours: 20)),
        status: ReportStatus.pending,
        affectedPeople: 94,
        reportedById: 'u_volunteer_4',
        assignedVolunteerIds: [],
      ),
      ReportModel(
        id: 'r_006',
        title: 'Street flooding after storm',
        description: 'Drainage overflow blocked several side streets',
        category: ReportCategory.floodRelief,
        urgency: UrgencyLevel.high,
        location: 'South Harbor Road',
        latitude: 40.6989,
        longitude: -74.0155,
        postedAt: DateTime.now().subtract(const Duration(hours: 14)),
        status: ReportStatus.inProgress,
        affectedPeople: 58,
        reportedById: 'u_volunteer_5',
        assignedVolunteerIds: ['u_volunteer_5'],
      ),
    ]);

    // Demo tasks (using correct field: requiredSkill singular, assignedNgo, linkedReportId)
    _tasks.addAll([
      TaskModel(
        id: 't_001',
        title: 'Distribute food packages',
        description: 'Distribute emergency food packages to families in Ward 5',
        requiredSkill: 'Distribution',
        assignedNgo: 'Main Office',
        location: 'Ward 5, Downtown',
        latitude: 40.7128,
        longitude: -74.0060,
        urgency: UrgencyLevel.high,
        status: TaskStatus.assigned,
        timeNeeded: '2-3 hours',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        linkedReportId: 'r_001',
        assignedVolunteerId: 'u_volunteer_1',
        assignedVolunteerName: 'Alice Johnson',
      ),
      TaskModel(
        id: 't_002',
        title: 'Provide medical assistance',
        description: 'Provide first aid and medical support at clinic',
        requiredSkill: 'First Aid',
        assignedNgo: 'Main Office',
        location: 'Community Clinic, Main St',
        latitude: 40.7150,
        longitude: -74.0055,
        urgency: UrgencyLevel.critical,
        status: TaskStatus.open,
        timeNeeded: '4-6 hours',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        linkedReportId: 'r_002',
      ),
      TaskModel(
        id: 't_003',
        title: 'Set up temporary shelter',
        description: 'Organize temporary tents and food for families affected by fire',
        requiredSkill: 'Shelter Management',
        assignedNgo: 'West Branch',
        location: 'West Side, Block C',
        latitude: 40.7095,
        longitude: -74.0180,
        urgency: UrgencyLevel.critical,
        status: TaskStatus.open,
        timeNeeded: 'All day',
        createdAt: DateTime.now().subtract(const Duration(hours: 9)),
        linkedReportId: 'r_004',
      ),
      TaskModel(
        id: 't_004',
        title: 'Water testing and filtration support',
        description: 'Collect water samples and distribute filtration tablets',
        requiredSkill: 'Water Safety',
        assignedNgo: 'North Outreach',
        location: 'North District',
        latitude: 40.7302,
        longitude: -74.0010,
        urgency: UrgencyLevel.high,
        status: TaskStatus.open,
        timeNeeded: '3-4 hours',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        linkedReportId: 'r_003',
      ),
      TaskModel(
        id: 't_005',
        title: 'Childcare support at shelter',
        description: 'Supervise and run activities for children at temporary shelter',
        requiredSkill: 'Childcare',
        assignedNgo: 'West Branch',
        location: 'West Side, Block C',
        latitude: 40.7097,
        longitude: -74.0175,
        urgency: UrgencyLevel.medium,
        status: TaskStatus.open,
        timeNeeded: '2-5 hours',
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        linkedReportId: '',
      ),
      TaskModel(
        id: 't_006',
        title: 'Pack school supply kits',
        description: 'Sort and pack notebooks, pencils, and backpacks for students',
        requiredSkill: 'Warehouse',
        assignedNgo: 'East Center',
        location: 'East Market School Zone',
        latitude: 40.7182,
        longitude: -73.9930,
        urgency: UrgencyLevel.medium,
        status: TaskStatus.assigned,
        timeNeeded: '3 hours',
        createdAt: DateTime.now().subtract(const Duration(hours: 20)),
        linkedReportId: 'r_005',
        assignedVolunteerId: 'u_volunteer_5',
        assignedVolunteerName: 'Ethan Brooks',
      ),
      TaskModel(
        id: 't_007',
        title: 'Flood cleanup support',
        description: 'Clear debris and distribute cleanup kits after storm drainage overflow',
        requiredSkill: 'Logistics',
        assignedNgo: 'South Hub',
        location: 'South Harbor Road',
        latitude: 40.6989,
        longitude: -74.0155,
        urgency: UrgencyLevel.high,
        status: TaskStatus.inProgress,
        timeNeeded: 'Half day',
        createdAt: DateTime.now().subtract(const Duration(hours: 13)),
        linkedReportId: 'r_006',
        assignedVolunteerId: 'u_volunteer_2',
        assignedVolunteerName: 'Mohammed Ali',
      ),
      TaskModel(
        id: 't_008',
        title: 'Food basket delivery route',
        description: 'Deliver food baskets to three households in the north district',
        requiredSkill: 'Distribution',
        assignedNgo: 'North Outreach',
        location: 'North District Loop',
        latitude: 40.7295,
        longitude: -74.0020,
        urgency: UrgencyLevel.low,
        status: TaskStatus.open,
        timeNeeded: '2 hours',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        linkedReportId: '',
      ),
    ]);

    _reportsController.add(List.from(_reports));
    _tasksController.add(List.from(_tasks));
  }

  // ── PUBLIC API ────────────────────────────────────────────────────────────
  void setUsers(List<UserModel> users) {
    _users.clear();
    _users.addAll(users);
  }

  Stream<List<ReportModel>> watchReports() => _reportsController.stream;
  Stream<List<TaskModel>> watchTasks() => _tasksController.stream;

  Future<List<Map<String, dynamic>>> getReports() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _reports.map((r) => _reportToJson(r)).toList();
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _tasks.map((t) => _taskToJson(t)).toList();
  }

  Future<void> createReport(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final report = _reportFromJson(data);
    _reports.insert(0, report);
    _reportsController.add(List.from(_reports));
  }

  Future<List<Map<String, dynamic>>> getNearbyTasks(double lat, double lng) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _tasks
        .where((t) => t.status != TaskStatus.completed && t.status != TaskStatus.cancelled)
        .map(_taskToJson)
        .toList();
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;

    final task = _tasks[idx];
    final parsedStatus = TaskStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == status.toLowerCase(),
      orElse: () => TaskStatus.open,
    );

    _tasks[idx] = task.copyWith(
      status: parsedStatus,
      completedAt: parsedStatus == TaskStatus.completed ? DateTime.now() : task.completedAt,
    );
    _tasksController.add(List.from(_tasks));
  }

  Future<void> assignVolunteer(String taskId, String volunteerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final volunteer = _users.firstWhere(
      (u) => u.id == volunteerId,
      orElse: () => UserModel(
        id: volunteerId,
        name: 'Unknown',
        email: 'unknown@ngo.com',
        role: UserRole.volunteer,
        skills: [],
        languages: [],
        availability: 'Unknown',
      ),
    );

    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;

    final task = _tasks[idx];
    _tasks[idx] = task.copyWith(
      status: TaskStatus.assigned,
      assignedVolunteerId: volunteerId,
      assignedVolunteerName: volunteer.name,
    );
    _tasksController.add(List.from(_tasks));
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final user = _users.firstWhere(
      (u) => u.id == uid,
      orElse: () => UserModel(
        id: uid,
        name: 'Unknown',
        email: 'unknown@ngo.com',
        role: UserRole.volunteer,
        skills: [],
        languages: [],
        availability: 'Unknown',
      ),
    );
    return user.toJson()..['id'] = uid;
  }

  Future<void> createTask({
    required String title,
    required String description,
    required String requiredSkill,
    required String assignedNgo,
    required String location,
    required UrgencyLevel urgency,
    required String timeNeeded,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final task = TaskModel(
      id: 't_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: description,
      requiredSkill: requiredSkill,
      assignedNgo: assignedNgo,
      location: location,
      urgency: urgency,
      status: TaskStatus.open,
      timeNeeded: timeNeeded,
      linkedReportId: '',
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    _tasksController.add(List.from(_tasks));
  }

  Future<void> acceptTask(String taskId, String volunteerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;

    final volunteer = _users.firstWhere(
      (u) => u.id == volunteerId,
      orElse: () => UserModel(
        id: volunteerId,
        name: 'Unknown',
        email: 'unknown@ngo.com',
        role: UserRole.volunteer,
        skills: [],
        languages: [],
        availability: 'Unknown',
      ),
    );

    final task = _tasks[idx];
    _tasks[idx] = task.copyWith(
      status: TaskStatus.assigned,
      assignedVolunteerId: volunteerId,
      assignedVolunteerName: volunteer.name,
    );
    _tasksController.add(List.from(_tasks));
  }

  Future<void> completeTask(String taskId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;

    final task = _tasks[idx];
    _tasks[idx] = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );
    _tasksController.add(List.from(_tasks));
  }

  Future<List<UserModel>> findVolunteersBySkills(List<String> skills) async {
    await Future.delayed(const Duration(milliseconds: 80));
    return _users
        .where((u) =>
            u.role == UserRole.volunteer &&
            skills.any((skill) =>
                u.skills.any((vs) => vs.toLowerCase().contains(skill.toLowerCase()))))
        .toList();
  }

  List<TaskModel> getAllTasks() => List.from(_tasks);
  List<ReportModel> getAllReports() => List.from(_reports);
  List<UserModel> getAllUsers() => List.from(_users);
  List<NGOBranch> getAllBranches() => List.from(_branches);

  Future<List<UserModel>> getTopVolunteers({int limit = 10}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final volunteers = _users
        .where((u) => u.role == UserRole.volunteer)
        .toList()
        ..sort((a, b) => b.volunteerScore.compareTo(a.volunteerScore));
    return volunteers.take(limit).toList();
  }

  // ── JSON CONVERSION ───────────────────────────────────────────────────────
  ReportModel _reportFromJson(Map<String, dynamic> json) {
    final reportId = json['id']?.toString() ?? 'r_${DateTime.now().microsecondsSinceEpoch}';
    final category = ReportCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == (json['category']?.toString().toLowerCase() ?? ''),
      orElse: () => ReportCategory.food,
    );
    final urgency = UrgencyLevel.values.firstWhere(
      (u) => u.name.toLowerCase() == (json['urgency']?.toString().toLowerCase() ?? ''),
      orElse: () => UrgencyLevel.medium,
    );
    final status = ReportStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == (json['status']?.toString().toLowerCase() ?? ''),
      orElse: () => ReportStatus.pending,
    );

    return ReportModel(
      id: reportId,
      title: json['title']?.toString() ?? 'Untitled',
      description: json['description']?.toString() ?? '',
      category: category,
      urgency: urgency,
      location: json['location']?.toString() ?? 'Unknown',
      imageUrl: json['imageUrl'] as String?,
      voiceNoteUrl: json['voiceNoteUrl'] as String?,
      postedAt: DateTime.tryParse(json['postedAt']?.toString() ?? '') ?? DateTime.now(),
      status: status,
      affectedPeople: (json['affectedPeople'] as num?)?.toInt() ?? 0,
      assignedVolunteerIds: (json['assignedVolunteerIds'] as List?)?.map((e) => e.toString()).toList() ?? [],
      reportedById: json['reportedById']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> _reportToJson(ReportModel report) => {
        'id': report.id,
        'title': report.title,
        'description': report.description,
        'category': report.category.name,
        'urgency': report.urgency.name,
        'location': report.location,
        'imageUrl': report.imageUrl,
        'voiceNoteUrl': report.voiceNoteUrl,
        'postedAt': report.postedAt.toIso8601String(),
        'status': report.status.name,
        'affectedPeople': report.affectedPeople,
        'assignedVolunteerIds': report.assignedVolunteerIds,
        'reportedById': report.reportedById,
        'latitude': report.latitude,
        'longitude': report.longitude,
      };

  TaskModel _taskFromJson(Map<String, dynamic> json) {
    final status = TaskStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == (json['status']?.toString().toLowerCase() ?? ''),
      orElse: () => TaskStatus.open,
    );
    final urgency = UrgencyLevel.values.firstWhere(
      (u) => u.name.toLowerCase() == (json['urgency']?.toString().toLowerCase() ?? ''),
      orElse: () => UrgencyLevel.medium,
    );

    return TaskModel(
      id: json['id']?.toString() ?? 't_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title']?.toString() ?? 'Untitled',
      description: json['description']?.toString() ?? '',
      requiredSkill: json['requiredSkill']?.toString() ?? 'General',
      assignedNgo: json['assignedNgo']?.toString() ?? 'Main Office',
      location: json['location']?.toString() ?? 'Downtown',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      urgency: urgency,
      status: status,
      timeNeeded: json['timeNeeded']?.toString() ?? '2-4 hours',
      linkedReportId: json['linkedReportId']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      assignedVolunteerId: json['assignedVolunteerId']?.toString(),
      assignedVolunteerName: json['assignedVolunteerName']?.toString(),
      completedAt: json['completedAt'] != null ? DateTime.tryParse(json['completedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> _taskToJson(TaskModel task) => {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'requiredSkill': task.requiredSkill,
        'assignedNgo': task.assignedNgo,
        'location': task.location,
        'latitude': task.latitude,
        'longitude': task.longitude,
        'urgency': task.urgency.name,
        'status': task.status.name,
        'timeNeeded': task.timeNeeded,
        'createdAt': task.createdAt.toIso8601String(),
        'assignedVolunteerId': task.assignedVolunteerId,
        'assignedVolunteerName': task.assignedVolunteerName,
        'completedAt': task.completedAt?.toIso8601String(),
        'linkedReportId': task.linkedReportId,
      };
}
