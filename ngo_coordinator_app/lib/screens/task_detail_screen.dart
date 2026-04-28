// Task Detail Screen — full 7-step workflow with timeline
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/report_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';
import 'package:intl/intl.dart';
import '../services/sync_service.dart';
import '../models/sync_model.dart';
import 'dart:convert';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen>
    with AppStateConsumer<TaskDetailScreen> {
  bool _isLoading = false;

  // Always read from AppState so status is live
  TaskModel get _task => AppState().tasks.firstWhere(
    (t) => t.id == widget.task.id,
    orElse: () => widget.task,
  );

  Future<void> _updateStatus(TaskStatus newStatus) async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    // Update local state and backend
    AppState().updateTaskStatus(_task.id, newStatus);
    await AppState().backend.updateTaskStatus(_task.id, newStatus.name);

    // OFFLINE SYNC QUEUE
    final action = SyncAction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      actionType: 'update_task_status_${newStatus.name}',
      entityId: _task.id,
      payloadJson: json.encode({'status': newStatus.name}),
      createdAt: DateTime.now(),
    );
    SyncService().queueAction(action);

    setState(() => _isLoading = false);
    _snack(_statusMsg(newStatus), AppTheme.primaryGreen);
    if (SyncService().isOfflineMode) {
      _snack('Saved offline. Will sync later.', AppTheme.warning);
    }
  }

  void _snack(String msg, Color c) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: c,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _statusMsg(TaskStatus s) => switch (s) {
    TaskStatus.accepted => '✅ Task accepted!',
    TaskStatus.inProgress => '🔄 Task started – good luck!',
    TaskStatus.completed => '🎉 Task marked complete!',
    TaskStatus.verified => '⭐ Task verified by admin!',
    _ => 'Task updated',
  };

  @override
  Widget build(BuildContext context) {
    final task = _task;
    final urgencyColor = AppUtils.getUrgencyColor(task.urgency);

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Task Details'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _statusChip(task.status),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Urgency banner ──────────────────────────────────────────────
            Container(
              color: urgencyColor.withOpacity(0.08),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      UrgencyBadge(urgency: task.urgency),
                      const Spacer(),
                      if (task.assignedVolunteerName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person,
                                size: 13,
                                color: AppTheme.primaryGreen,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                task.assignedVolunteerName!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.business, size: 13, color: urgencyColor),
                      const SizedBox(width: 4),
                      Text(
                        task.assignedNgo,
                        style: TextStyle(
                          fontSize: 12,
                          color: urgencyColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.schedule,
                        size: 13,
                        color: AppTheme.greyMid,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.timeNeeded,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.greyMid,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Progress chips ──────────────────────────────────────
                  _progressTimeline(task),
                  const SizedBox(height: 20),

                  // ── Info grid ───────────────────────────────────────────
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 2.4,
                    children: [
                      _infoCard(
                        Icons.psychology,
                        'Skill Required',
                        task.requiredSkill,
                        AppTheme.primaryGreen,
                      ),
                      _infoCard(
                        Icons.schedule,
                        'Time Needed',
                        task.timeNeeded,
                        AppTheme.info,
                      ),
                      _infoCard(
                        Icons.near_me,
                        'Distance',
                        '${task.distanceKm} km',
                        AppTheme.warning,
                      ),
                      _infoCard(
                        Icons.location_city,
                        'NGO Branch',
                        task.assignedNgo,
                        AppTheme.primaryGreenDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Description ─────────────────────────────────────────
                  _section('Task Description'),
                  Text(
                    task.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Location ────────────────────────────────────────────
                  _section('Location'),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: AppTheme.primaryGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            task.location,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('Navigate'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGreen.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryGreen.withOpacity(0.2),
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.map_outlined,
                            color: AppTheme.primaryGreen,
                            size: 26,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Tap Navigate to open map',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Status Timeline ─────────────────────────────────────
                  if (task.statusHistory.isNotEmpty) ...[
                    _section('Status Timeline'),
                    _buildTimeline(task.statusHistory),
                    const SizedBox(height: 20),
                  ],

                  // ── Action buttons based on current status ───────────────
                  _buildActionButtons(task),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Progress chips ────────────────────────────────────────────────────────
  Widget _progressTimeline(TaskModel task) {
    final steps = [
      (
        status: TaskStatus.open,
        label: 'Open',
        icon: Icons.radio_button_unchecked,
      ),
      (status: TaskStatus.assigned, label: 'Assigned', icon: Icons.assignment),
      (status: TaskStatus.accepted, label: 'Accepted', icon: Icons.handshake),
      (
        status: TaskStatus.inProgress,
        label: 'Active',
        icon: Icons.directions_run,
      ),
      (status: TaskStatus.completed, label: 'Done', icon: Icons.check_circle),
      (status: TaskStatus.verified, label: 'Verified', icon: Icons.verified),
    ];

    final currentIdx = steps.indexWhere((s) => s.status == task.status);

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: steps.length,
        separatorBuilder: (_, __) => const Row(
          children: [
            SizedBox(width: 4),
            SizedBox(width: 18, child: Divider(thickness: 1.5)),
            SizedBox(width: 4),
          ],
        ),
        itemBuilder: (ctx, i) {
          final step = steps[i];
          final done = i < currentIdx;
          final active = i == currentIdx;
          Color c = done || active ? AppTheme.primaryGreen : AppTheme.greyLight;
          if (task.status == TaskStatus.verified && i == steps.length - 1) {
            c = const Color(0xFF6A1B9A);
          }
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  boxShadow: active
                      ? [BoxShadow(color: c.withOpacity(0.4), blurRadius: 8)]
                      : null,
                ),
                child: Icon(
                  step.icon,
                  size: 18,
                  color: (done || active) ? Colors.white : AppTheme.greyMid,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step.label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AppTheme.primaryGreen : AppTheme.greyMid,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Timeline list ─────────────────────────────────────────────────────────
  Widget _buildTimeline(List<TaskStatusChange> history) {
    return Column(
      children: history.asMap().entries.map((e) {
        final isLast = e.key == history.length - 1;
        final change = e.value;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isLast
                            ? AppTheme.primaryGreen
                            : AppTheme.greyMid,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: VerticalDivider(
                          width: 1,
                          thickness: 1.5,
                          color: AppTheme.greyLight,
                          indent: 4,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _taskStatusLabel(change.status),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isLast
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isLast
                              ? AppTheme.primaryGreen
                              : AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormat('d MMM, h:mm a').format(change.at),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.greyMid,
                        ),
                      ),
                      if (change.note != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          change.note!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ── Action buttons ────────────────────────────────────────────────────────
  Widget _buildActionButtons(TaskModel task) {
    return switch (task.status) {
      TaskStatus.open || TaskStatus.assigned => Column(
        children: [
          CustomButton(
            label: 'Accept Task',
            icon: Icons.handshake,
            isLoading: _isLoading,
            onPressed: () => _updateStatus(TaskStatus.accepted),
          ),
          const SizedBox(height: 10),
          CustomButton(
            label: 'Skip Task',
            icon: Icons.cancel_outlined,
            variant: ButtonVariant.outline,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      TaskStatus.accepted => Column(
        children: [
          CustomButton(
            label: 'Start Task (Check-In QR)',
            icon: Icons.qr_code_scanner,
            isLoading: _isLoading,
            onPressed: () => _updateStatus(TaskStatus.inProgress),
          ),
        ],
      ),
      TaskStatus.inProgress => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_2, size: 36, color: AppTheme.greyDark),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Scan admin QR to Check-out',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text('Scan')),
              ],
            ),
          ),
          CustomButton(
            label: 'Mark as Completed',
            icon: Icons.check,
            isLoading: _isLoading,
            onPressed: () => _updateStatus(TaskStatus.completed),
          ),
        ],
      ),
      TaskStatus.completed => Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGreen,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.3)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                SizedBox(width: 8),
                Text(
                  'Completed — awaiting admin verification',
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Admin verify button
          CustomButton(
            label: 'Verify Completion (Admin)',
            icon: Icons.verified,
            variant: ButtonVariant.outline,
            isLoading: _isLoading,
            onPressed: () => _updateStatus(TaskStatus.verified),
          ),
        ],
      ),
      TaskStatus.verified => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF6A1B9A).withOpacity(0.08),
              AppTheme.primaryGreen.withOpacity(0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF6A1B9A).withOpacity(0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified, color: Color(0xFF6A1B9A)),
            SizedBox(width: 8),
            Text(
              '✅ Verified by Admin',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF6A1B9A),
              ),
            ),
          ],
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      t,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );

  Widget _statusChip(TaskStatus s) {
    final colors = {
      TaskStatus.open: (bg: AppTheme.greyLight, fg: AppTheme.greyDark),
      TaskStatus.assigned: (
        bg: AppTheme.info.withOpacity(0.15),
        fg: AppTheme.info,
      ),
      TaskStatus.accepted: (
        bg: AppTheme.primaryGreen.withOpacity(0.15),
        fg: AppTheme.primaryGreen,
      ),
      TaskStatus.inProgress: (
        bg: AppTheme.warning.withOpacity(0.15),
        fg: AppTheme.warning,
      ),
      TaskStatus.completed: (
        bg: AppTheme.success.withOpacity(0.15),
        fg: AppTheme.success,
      ),
      TaskStatus.verified: (
        bg: const Color(0xFF6A1B9A).withOpacity(0.15),
        fg: const Color(0xFF6A1B9A),
      ),
      TaskStatus.cancelled: (
        bg: AppTheme.urgencyCritical.withOpacity(0.15),
        fg: AppTheme.urgencyCritical,
      ),
    };
    final c = colors[s] ?? (bg: AppTheme.greyLight, fg: AppTheme.greyDark);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _taskStatusLabel(s),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: c.fg,
        ),
      ),
    );
  }

  String _taskStatusLabel(TaskStatus s) => switch (s) {
    TaskStatus.open => 'Open',
    TaskStatus.assigned => 'Assigned',
    TaskStatus.accepted => 'Accepted',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed => 'Completed',
    TaskStatus.verified => 'Verified',
    TaskStatus.cancelled => 'Cancelled',
  };

  Widget _infoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
