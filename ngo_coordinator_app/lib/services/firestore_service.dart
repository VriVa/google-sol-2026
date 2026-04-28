import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  late FirebaseFirestore _db;
  bool _initialized = false;

  final _reportsController = StreamController<List<ReportModel>>.broadcast();
  final _tasksController = StreamController<List<TaskModel>>.broadcast();

  final List<UserModel> _users = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reportsStreamSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _tasksStreamSub;

  bool _seeded = false;

  void _ensureInitialized() {
    if (!_initialized) {
      _db = FirebaseFirestore.instance;
      _initialized = true;
      _seedIfNeeded();
    }
  }

  void _seedIfNeeded() {
    if (_seeded) return;
    _seeded = true;

    _reportsStreamSub = _db
        .collection('reports')
        .orderBy('postedAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          final reports = snapshot.docs.map(_reportFromDoc).toList();
          _reportsController.add(reports);
        });

    _tasksStreamSub = _db
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
          final tasks = snapshot.docs.map(_taskFromDoc).toList();
          _tasksController.add(tasks);
        });
  }

  void setUsers(List<UserModel> users) {
    _users
      ..clear()
      ..addAll(users);
  }

  Stream<List<ReportModel>> watchReports() {
    _ensureInitialized();
    return _reportsController.stream;
  }

  Stream<List<TaskModel>> watchTasks() {
    _ensureInitialized();
    return _tasksController.stream;
  }

  List<ReportModel> get reportSnapshot => const [];
  List<TaskModel> get taskSnapshot => const [];

  Future<List<Map<String, dynamic>>> getReports() async {
    _ensureInitialized();
    final snapshot = await _db
        .collection('reports')
        .orderBy('postedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => _reportToJson(_reportFromDoc(doc)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    _ensureInitialized();
    final snapshot = await _db
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => _taskToJson(_taskFromDoc(doc))).toList();
  }

  Future<void> createReport(Map<String, dynamic> data) async {
    _ensureInitialized();
    final report = _reportFromJson(
      data,
    ).copyWith(postedAt: DateTime.now(), status: ReportStatus.pending);

    await _db.collection('reports').doc(report.id).set(_reportToJson(report));

    final task = _taskFromReport(report);
    await _db.collection('tasks').doc(task.id).set(_taskToJson(task));
  }

  Future<List<Map<String, dynamic>>> getNearbyTasks(
    double lat,
    double lng,
  ) async {
    _ensureInitialized();
    final snapshot = await _db.collection('tasks').get();
    final parsedTasks = snapshot.docs.map(_taskFromDoc).toList();

    final nearby =
        parsedTasks
            .where((t) {
              if (t.latitude == null || t.longitude == null) {
                return t.distanceKm <= 8;
              }
              return _distanceKm(lat, lng, t.latitude!, t.longitude!) <= 8;
            })
            .where(
              (t) =>
                  t.status != TaskStatus.completed &&
                  t.status != TaskStatus.cancelled,
            )
            .toList()
          ..sort((a, b) {
            final aDistance = (a.latitude != null && a.longitude != null)
                ? _distanceKm(lat, lng, a.latitude!, a.longitude!)
                : a.distanceKm;
            final bDistance = (b.latitude != null && b.longitude != null)
                ? _distanceKm(lat, lng, b.latitude!, b.longitude!)
                : b.distanceKm;
            return aDistance.compareTo(bDistance);
          });

    return nearby.map(_taskToJson).toList();
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    _ensureInitialized();
    final parsedStatus = TaskStatus.values.firstWhere(
      (s) => s.name.toLowerCase() == status.toLowerCase(),
      orElse: () => TaskStatus.open,
    );

    final doc = await _db.collection('tasks').doc(taskId).get();
    if (!doc.exists) return;
    final current = _taskFromDoc(doc);

    final updatedHistory = [
      ...current.statusHistory,
      TaskStatusChange(status: parsedStatus, at: DateTime.now()),
    ];

    final payload = <String, dynamic>{
      'status': parsedStatus.name,
      'completedAt': parsedStatus == TaskStatus.completed
          ? DateTime.now().toIso8601String()
          : current.completedAt?.toIso8601String(),
      'statusHistory': updatedHistory
          .map(
            (item) => <String, dynamic>{
              'status': item.status.name,
              'at': item.at.toIso8601String(),
              'note': item.note,
            },
          )
          .toList(),
    };

    await _db.collection('tasks').doc(taskId).update(payload);
  }

  Future<void> assignVolunteer(String taskId, String volunteerId) async {
    _ensureInitialized();
    final volunteer = _users.where((u) => u.id == volunteerId).firstOrNull;
    final volunteerName =
        volunteer?.name ??
        (await getUserProfile(volunteerId))?['name']?.toString();

    final doc = await _db.collection('tasks').doc(taskId).get();
    if (!doc.exists) return;
    final current = _taskFromDoc(doc);
    final updatedHistory = [
      ...current.statusHistory,
      TaskStatusChange(
        status: TaskStatus.assigned,
        at: DateTime.now(),
        note: volunteerName == null ? null : 'Assigned to $volunteerName',
      ),
    ];

    await _db.collection('tasks').doc(taskId).update({
      'status': TaskStatus.assigned.name,
      'assignedVolunteerId': volunteerId,
      'assignedVolunteerName': volunteerName,
      'statusHistory': updatedHistory
          .map(
            (item) => <String, dynamic>{
              'status': item.status.name,
              'at': item.at.toIso8601String(),
              'note': item.note,
            },
          )
          .toList(),
    });
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    _ensureInitialized();
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return {...?doc.data(), 'id': doc.id};
  }

  ReportModel _reportFromJson(Map<String, dynamic> json) {
    final reportId = (json['id']?.toString().trim().isNotEmpty ?? false)
        ? json['id'].toString()
        : 'r_${DateTime.now().microsecondsSinceEpoch}';

    final category = ReportCategory.values.firstWhere(
      (c) =>
          c.name.toLowerCase() ==
          (json['category']?.toString().toLowerCase() ?? ''),
      orElse: () => ReportCategory.food,
    );
    final urgency = UrgencyLevel.values.firstWhere(
      (u) =>
          u.name.toLowerCase() ==
          (json['urgency']?.toString().toLowerCase() ?? ''),
      orElse: () => UrgencyLevel.medium,
    );
    final status = ReportStatus.values.firstWhere(
      (s) =>
          s.name.toLowerCase() ==
          (json['status']?.toString().toLowerCase() ?? ''),
      orElse: () => ReportStatus.pending,
    );

    return ReportModel(
      id: reportId,
      title: json['title']?.toString() ?? 'Untitled Report',
      description: json['description']?.toString() ?? '',
      category: category,
      urgency: urgency,
      location: json['location']?.toString() ?? 'Unknown',
      imageUrl: json['imageUrl'] as String?,
      voiceNoteUrl: json['voiceNoteUrl'] as String?,
      postedAt:
          DateTime.tryParse(json['postedAt']?.toString() ?? '') ??
          DateTime.now(),
      status: status,
      affectedPeople: (json['affectedPeople'] as num?)?.toInt() ?? 0,
      assignedVolunteerIds:
          (json['assignedVolunteerIds'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reportedById: json['reportedById']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  ReportModel _reportFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final json = doc.data() ?? const <String, dynamic>{};
    final report = _reportFromJson({...json, 'id': doc.id});
    return report;
  }

  Map<String, dynamic> _reportToJson(ReportModel report) {
    return {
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
  }

  TaskModel _taskFromReport(ReportModel report) {
    final requiredSkill = switch (report.category) {
      ReportCategory.medical => 'First Aid',
      ReportCategory.education => 'Teaching',
      ReportCategory.shelter => 'Construction',
      ReportCategory.floodRelief => 'Logistics',
      ReportCategory.food => 'Distribution',
    };

    return TaskModel(
      id: 't_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Respond: ${report.title}',
      description: report.description,
      requiredSkill: requiredSkill,
      assignedNgo: '',
      location: report.location,
      latitude: report.latitude,
      longitude: report.longitude,
      urgency: report.urgency,
      status: TaskStatus.open,
      timeNeeded: report.urgency == UrgencyLevel.critical
          ? '6 hours'
          : '3 hours',
      linkedReportId: report.id,
      createdAt: DateTime.now(),
      distanceKm: 0,
      statusHistory: [
        TaskStatusChange(status: TaskStatus.open, at: DateTime.now()),
      ],
    );
  }

  TaskModel _taskFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final json = doc.data() ?? const <String, dynamic>{};

    TaskStatus _parseStatus(String? value) {
      return TaskStatus.values.firstWhere(
        (item) => item.name == value,
        orElse: () => TaskStatus.open,
      );
    }

    UrgencyLevel _parseUrgency(String? value) {
      return UrgencyLevel.values.firstWhere(
        (item) => item.name == value,
        orElse: () => UrgencyLevel.medium,
      );
    }

    final historyRaw =
        (json['statusHistory'] as List?)?.cast<Map>() ?? const [];
    final history = historyRaw
        .map(
          (row) => TaskStatusChange(
            status: _parseStatus(row['status']?.toString()),
            at:
                DateTime.tryParse(row['at']?.toString() ?? '') ??
                DateTime.now(),
            note: row['note']?.toString(),
          ),
        )
        .toList();

    return TaskModel(
      id: doc.id,
      title: json['title']?.toString() ?? 'Untitled Task',
      description: json['description']?.toString() ?? '',
      requiredSkill: json['requiredSkill']?.toString() ?? '',
      assignedNgo: json['assignedNgo']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      urgency: _parseUrgency(json['urgency']?.toString()),
      status: _parseStatus(json['status']?.toString()),
      timeNeeded: json['timeNeeded']?.toString() ?? '',
      assignedVolunteerId: json['assignedVolunteerId']?.toString(),
      assignedVolunteerName: json['assignedVolunteerName']?.toString(),
      linkedReportId: json['linkedReportId']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      completedAt: DateTime.tryParse(json['completedAt']?.toString() ?? ''),
      completionProofUrl: json['completionProofUrl']?.toString(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      statusHistory: history,
    );
  }

  Map<String, dynamic> _taskToJson(TaskModel task) {
    return {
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
      'assignedVolunteerId': task.assignedVolunteerId,
      'assignedVolunteerName': task.assignedVolunteerName,
      'linkedReportId': task.linkedReportId,
      'createdAt': task.createdAt.toIso8601String(),
      'completedAt': task.completedAt?.toIso8601String(),
      'completionProofUrl': task.completionProofUrl,
      'distanceKm': task.distanceKm,
    };
  }

  double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
