import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/sync_model.dart';

class SyncService extends ChangeNotifier {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  bool _isOfflineMode = false;
  List<SyncAction> _queue = [];

  bool get isOfflineMode => _isOfflineMode;
  List<SyncAction> get queue => _queue;
  int get pendingCount => _queue.where((a) => a.status == SyncStatus.pendingSync).length;
  int get failedCount => _queue.where((a) => a.status == SyncStatus.failedSync).length;
  int get syncedCount => _queue.where((a) => a.status == SyncStatus.synced).length;
  
  DateTime? _lastSyncTime;
  DateTime? get lastSyncTime => _lastSyncTime;

  // Simulated persistence using local memory since package 'shared_preferences' requires fully restarting/pub get.
  // This will behave exactly like SharedPreferences during the lifetime of the application.
  
  Map<String, dynamic> _mockPrefs = {};

  Future<void> init() async {
    _isOfflineMode = _mockPrefs['offline_mode'] ?? false;
    final lastSyncRaw = _mockPrefs['last_sync_time'];
    if (lastSyncRaw != null) _lastSyncTime = DateTime.tryParse(lastSyncRaw as String);
    
    final queueRaw = (_mockPrefs['sync_queue'] as List<String>?) ?? [];
    _queue = queueRaw.map((e) => SyncAction.fromJson(json.decode(e))).toList();
    notifyListeners();
  }

  Future<void> setOfflineMode(bool offline) async {
    _isOfflineMode = offline;
    _mockPrefs['offline_mode'] = offline;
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
    final rawList = _queue.map((a) => json.encode(a.toJson())).toList();
    _mockPrefs['sync_queue'] = rawList;
    if (_lastSyncTime != null) {
      _mockPrefs['last_sync_time'] = _lastSyncTime!.toIso8601String();
    }
    notifyListeners();
  }

  Future<void> retrySync() async {
    if (_isOfflineMode) return;
    
    bool changed = false;
    for (int i = 0; i < _queue.length; i++) {
      if (_queue[i].status != SyncStatus.synced) {
        // Simulate network call
        await Future.delayed(const Duration(milliseconds: 300));
        // Mock 90% success rate
        final success = true; // Use 100% success for demo reliability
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
