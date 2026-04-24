// AppState — lightweight observable singleton (no Provider package needed)
// Pattern: screens add/remove listeners in initState/dispose via AppStateConsumer mixin

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import '../models/ngo_branch_model.dart';
import 'firestore_service.dart';
import 'auth_service.dart';

// ── AppState Singleton ────────────────────────────────────────────────────────
class AppState {
  static final AppState _i = AppState._();
  factory AppState() => _i;
  AppState._() {
    tasks = [];
  }

  final FirestoreService _backend = FirestoreService();
  StreamSubscription<List<ReportModel>>? _reportsSub;
  StreamSubscription<List<TaskModel>>? _tasksSub;
  bool _backendConnected = false;
  SharedPreferences? _prefs;
  bool _prefsLoaded = false;

  // ── Mutable state ─────────────────────────────────────────────────────────
  List<ReportModel> reports = [];
  late List<TaskModel> tasks;
  List<NotificationModel> notifications = [];
  List<NGOBranch> branches = [];
  List<UserModel> users = [];
  String selectedBranchId = 'all';

  // Volunteer availability settings (for logged-in volunteer)
  bool hasSeenOnboarding = false;
  bool darkModeEnabled = false;
  bool isAvailable = true;
  String preferredHours = 'Weekends';
  List<String> preferredCategories = ['Food', 'Medical'];
  double maxTravelKm = 10.0;

  // ── Change listeners ──────────────────────────────────────────────────────
  final _listeners = <VoidCallback>[];
  void addListener(VoidCallback cb) => _listeners.add(cb);
  void removeListener(VoidCallback cb) => _listeners.remove(cb);
  void _notify() {
    for (final cb in List.from(_listeners)) cb();
  }

  Future<void> _ensurePrefs() async {
    if (_prefsLoaded) return;
    _prefs = await SharedPreferences.getInstance();
    hasSeenOnboarding = _prefs?.getBool('has_seen_onboarding') ?? false;
    darkModeEnabled = _prefs?.getBool('dark_mode_enabled') ?? false;
    _prefsLoaded = true;
  }

  Future<void> bootstrapBackend() async {
    await _ensurePrefs();
    if (_backendConnected) return;
    _backendConnected = true;

    users = await AuthService().getUsers();
    _backend.setUsers(users);

    _reportsSub = _backend.watchReports().listen((items) {
      reports = List.from(items);
      _notify();
    });

    _tasksSub = _backend.watchTasks().listen((items) {
      tasks = List.from(items);
      _notify();
    });

    reports = [];
    _notify();
  }

  // ── Task actions ──────────────────────────────────────────────────────────
  void updateTaskStatus(String taskId, TaskStatus newStatus) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = tasks[idx];
    tasks[idx] = task.copyWith(
      status: newStatus,
      statusHistory: [
        ...task.statusHistory,
        TaskStatusChange(status: newStatus, at: DateTime.now()),
      ],
      completedAt: newStatus == TaskStatus.completed
          ? DateTime.now()
          : task.completedAt,
    );
    _pushNotification(
      NotificationModel(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: _taskNotifTitle(newStatus),
        body: '${_taskNotifBody(newStatus)} "${task.title}"',
        type: NotificationType.taskAssigned,
        category: NotifCategory.task,
        receivedAt: DateTime.now(),
      ),
    );
    _backend.updateTaskStatus(taskId, newStatus.name);
    _notify();
  }

  void reassignTask(String taskId, String volunteerId, String volunteerName) {
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    tasks[idx] = tasks[idx].copyWith(
      status: TaskStatus.assigned,
      assignedVolunteerId: volunteerId,
      assignedVolunteerName: volunteerName,
      statusHistory: [
        ...tasks[idx].statusHistory,
        TaskStatusChange(
          status: TaskStatus.assigned,
          at: DateTime.now(),
          note: 'Reassigned to $volunteerName',
        ),
      ],
    );
    _pushNotification(
      NotificationModel(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Task Reassigned',
        body: '"${tasks[idx].title}" assigned to $volunteerName',
        type: NotificationType.taskAssigned,
        category: NotifCategory.task,
        receivedAt: DateTime.now(),
      ),
    );
    _backend.assignVolunteer(taskId, volunteerId);
    _notify();
  }

  Future<void> addReport(ReportModel report) async {
    reports.insert(0, report);
    _pushNotification(
      NotificationModel(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        title: '📋 New Report Filed',
        body: '${report.categoryLabel} issue reported near ${report.location}',
        type: NotificationType.urgentAlert,
        category: NotifCategory.report,
        receivedAt: DateTime.now(),
      ),
    );
    await _backend.createReport({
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
    });
    _notify();
  }

  // ── Notification actions ──────────────────────────────────────────────────
  void markRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      _notify();
    }
  }

  void markAllRead() {
    notifications = notifications.map((n) => n.copyWith(isRead: true)).toList();
    _notify();
  }

  Future<void> refreshUsers() async {
    users = await AuthService().getUsers();
    _backend.setUsers(users);
    _notify();
  }

  void _pushNotification(NotificationModel n) => notifications.insert(0, n);

  // ── Settings ──────────────────────────────────────────────────────────────
  Future<void> completeOnboarding() async {
    hasSeenOnboarding = true;
    await _ensurePrefs();
    await _prefs?.setBool('has_seen_onboarding', true);
    _notify();
  }

  Future<void> setDarkMode(bool enabled) async {
    darkModeEnabled = enabled;
    await _ensurePrefs();
    await _prefs?.setBool('dark_mode_enabled', enabled);
    _notify();
  }

  void setAvailability(bool val) {
    isAvailable = val;
    _notify();
  }

  void setPreferredHours(String val) {
    preferredHours = val;
    _notify();
  }

  void setMaxTravel(double val) {
    maxTravelKm = val;
    _notify();
  }

  void togglePreferredCategory(String c) {
    if (preferredCategories.contains(c)) {
      preferredCategories = preferredCategories.where((x) => x != c).toList();
    } else {
      preferredCategories = [...preferredCategories, c];
    }
    _notify();
  }

  void setSelectedBranch(String id) {
    selectedBranchId = id;
    _notify();
  }

  // ── Computed ──────────────────────────────────────────────────────────────
  int get unreadCount => notifications.where((n) => !n.isRead).length;
  int get totalReports => reports.length;
  int get criticalReports =>
      reports.where((r) => r.urgency == UrgencyLevel.critical).length;
  int get resolvedReports =>
      reports.where((r) => r.status == ReportStatus.resolved).length;
  int get totalTasks => tasks.length;
  int get completedTasks => tasks
      .where(
        (t) =>
            t.status == TaskStatus.completed || t.status == TaskStatus.verified,
      )
      .length;
  int get activeTasks => tasks
      .where(
        (t) =>
            t.status != TaskStatus.completed &&
            t.status != TaskStatus.verified &&
            t.status != TaskStatus.cancelled,
      )
      .length;

  List<TaskModel> get myActiveTasks => tasks
      .where(
        (t) =>
            t.assignedVolunteerId == AuthService().currentUser?.id &&
            t.status != TaskStatus.completed &&
            t.status != TaskStatus.verified,
      )
      .toList();

  List<TaskModel> get myCompletedTasks => tasks
      .where(
        (t) =>
            t.assignedVolunteerId == AuthService().currentUser?.id &&
            (t.status == TaskStatus.completed ||
                t.status == TaskStatus.verified),
      )
      .toList();

  UserModel? get currentUser => AuthService().currentUser;

  Map<String, int> get categoryBreakdown {
    final map = <String, int>{};
    for (final r in reports) {
      map[r.categoryLabel] = (map[r.categoryLabel] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get taskStatusBreakdown {
    final map = <String, int>{};
    for (final t in tasks) {
      map[t.statusLabel] = (map[t.statusLabel] ?? 0) + 1;
    }
    return map;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _taskNotifTitle(TaskStatus s) => switch (s) {
    TaskStatus.accepted => '✅ Task Accepted',
    TaskStatus.inProgress => '🔄 Task In Progress',
    TaskStatus.completed => '🎉 Task Completed!',
    TaskStatus.verified => '⭐ Task Verified',
    _ => 'Task Updated',
  };

  String _taskNotifBody(TaskStatus s) => switch (s) {
    TaskStatus.accepted => 'You accepted task:',
    TaskStatus.inProgress => 'You started work on:',
    TaskStatus.completed => 'Great work! You completed:',
    TaskStatus.verified => 'Admin verified your completion of:',
    _ => 'Status updated for:',
  };
}

// ── Mixin — subscribe to AppState without Provider ────────────────────────────
// Usage: class _MyState extends State<MyWidget> with AppStateConsumer<MyWidget>
mixin AppStateConsumer<T extends StatefulWidget> on State<T> {
  void _rebuild() => setState(() {});

  @override
  void initState() {
    super.initState();
    AppState().addListener(_rebuild);
  }

  @override
  void dispose() {
    AppState().removeListener(_rebuild);
    super.dispose();
  }
}
