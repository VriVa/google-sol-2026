import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sync_model.dart';

class SyncService extends ChangeNotifier {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  bool _isOfflineMode = false;
  List<SyncAction> _queue = [];

  bool get isOfflineMode => _isOfflineMode;
  List<SyncAction> get queue => _queue;
  int get pendingCount =>
      _queue.where((a) => a.status == SyncStatus.pendingSync).length;
  int get failedCount =>
      _queue.where((a) => a.status == SyncStatus.failedSync).length;
  int get syncedCount =>
      _queue.where((a) => a.status == SyncStatus.synced).length;

  DateTime? _lastSyncTime;
  DateTime? get lastSyncTime => _lastSyncTime;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _isOfflineMode = _prefs?.getBool('offline_mode') ?? false;
    final lastSyncRaw = _prefs?.getString('last_sync_time');
    if (lastSyncRaw != null)
      _lastSyncTime = DateTime.tryParse(lastSyncRaw as String);

    final queueRaw = _prefs?.getStringList('sync_queue') ?? const [];
    _queue = queueRaw.map((e) => SyncAction.fromJson(json.decode(e))).toList();
    notifyListeners();
  }

  Future<void> setOfflineMode(bool offline) async {
    _prefs ??= await SharedPreferences.getInstance();
    _isOfflineMode = offline;
    await _prefs?.setBool('offline_mode', offline);
    notifyListeners();
    if (!offline) {
      await retrySync(); // Auto-sync on reconnect
    }
  }

  Future<void> queueAction(SyncAction action) async {
    if (_isOfflineMode) {
      // Add to queue
      _queue.insert(0, action);
      await _saveQueue();
    } else {
      // Online: Simulate direct success
      final succAction = action.copyWith(status: SyncStatus.synced);
      _queue.insert(0, succAction);
      _lastSyncTime = DateTime.now();
      await _saveQueue();
    }
  }

  Future<void> _saveQueue() async {
    _prefs ??= await SharedPreferences.getInstance();
    final rawList = _queue.map((a) => json.encode(a.toJson())).toList();
    await _prefs?.setStringList('sync_queue', rawList);
    if (_lastSyncTime != null) {
      await _prefs?.setString(
        'last_sync_time',
        _lastSyncTime!.toIso8601String(),
      );
    }
    notifyListeners();
  }

  Future<void> retrySync() async {
    if (_isOfflineMode) return;

    bool changed = false;
    for (int i = 0; i < _queue.length; i++) {
      if (_queue[i].status != SyncStatus.synced) {
        // Mark queued action as synced once connectivity is restored.
        final success = true;
        if (success) {
          _queue[i] = _queue[i].copyWith(status: SyncStatus.synced);
          changed = true;
        } else {
          _queue[i] = _queue[i].copyWith(status: SyncStatus.failedSync);
          changed = true;
        }
      }
    }
    if (changed) {
      _lastSyncTime = DateTime.now();
      await _saveQueue();
    }
  }
}
