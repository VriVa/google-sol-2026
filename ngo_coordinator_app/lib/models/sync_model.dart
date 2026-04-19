enum SyncStatus {
  synced,
  pendingSync,
  failedSync,
}

class SyncAction {
  final String id;
  final String actionType; // e.g. 'create_report', 'update_task_status'
  final String entityId;
  final String payloadJson;
  final DateTime createdAt;
  final SyncStatus status;

  SyncAction({
    required this.id,
    required this.actionType,
    required this.entityId,
    required this.payloadJson,
    required this.createdAt,
    this.status = SyncStatus.pendingSync,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'actionType': actionType,
    'entityId': entityId,
    'payloadJson': payloadJson,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };

  factory SyncAction.fromJson(Map<String, dynamic> json) {
    return SyncAction(
      id: json['id'],
      actionType: json['actionType'],
      entityId: json['entityId'],
      payloadJson: json['payloadJson'],
      createdAt: DateTime.parse(json['createdAt']),
      status: SyncStatus.values.firstWhere((e) => e.name == json['status'], orElse: () => SyncStatus.failedSync),
    );
  }

  SyncAction copyWith({SyncStatus? status}) {
    return SyncAction(
      id: id,
      actionType: actionType,
      entityId: entityId,
      payloadJson: payloadJson,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}
