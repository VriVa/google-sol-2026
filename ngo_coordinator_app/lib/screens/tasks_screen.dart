// Tasks Screen — AppState integrated, with search + filters across all 3 tabs
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/report_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';
import 'task_detail_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with SingleTickerProviderStateMixin, AppStateConsumer<TasksScreen> {
  late TabController _tabController;
  int _swipeIndex = 0;
  String _statusFilter = 'All';
  String _urgencyFilter = 'All';
  final _searchCtrl = TextEditingController();

  final _statuses = ['All', 'Open', 'Accepted', 'In Progress', 'Completed'];
  final _urgencies = ['All', 'Critical', 'High', 'Medium', 'Low'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TaskModel> _applyFilters(List<TaskModel> base) {
    final q = _searchCtrl.text.toLowerCase();
    return base.where((t) {
      final matchQ =
          q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.requiredSkill.toLowerCase().contains(q);
      final matchS = _statusFilter == 'All' || t.statusLabel == _statusFilter;
      final matchU =
          _urgencyFilter == 'All' || t.urgencyLabel == _urgencyFilter;
      return matchQ && matchS && matchU;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Tasks'),
        backgroundColor: AppTheme.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          indicatorWeight: 3,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: AppTheme.greyMid,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          tabs: [
            Tab(text: 'My Tasks (${AppState().myActiveTasks.length})'),
            const Tab(text: 'Nearby'),
            const Tab(text: 'Swipe'),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Filters (only on My Tasks + Nearby tabs) ─────────────────────
          if (_tabController.index < 2)
            Container(
              color: AppTheme.white,
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Column(
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search tasks or skills…',
                      prefixIcon: Icon(Icons.search, size: 20),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _filterRow(
                    _statuses,
                    _statusFilter,
                    (v) => setState(() => _statusFilter = v),
                  ),
                  const SizedBox(height: 6),
                  _filterRow(
                    _urgencies,
                    _urgencyFilter,
                    (v) => setState(() => _urgencyFilter = v),
                  ),
                ],
              ),
            ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMyTasks(),
                _buildNearbyTasks(),
                _buildSwipeTasks(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyTasks() {
    final currentUserId = AppState().currentUser?.id;
    final tasks = _applyFilters(
      AppState().tasks
          .where((t) => t.assignedVolunteerId == currentUserId)
          .toList(),
    );
    if (tasks.isEmpty) {
      return const EmptyState(
        icon: Icons.task_alt,
        title: 'No tasks match',
        subtitle: 'Adjust filters or check nearby tasks',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (_, i) => TaskCard(
        task: tasks[i],
        showAcceptButton: false,
        onTap: () => Navigator.push(
          context,
          AppUtils.slideRoute(TaskDetailScreen(task: tasks[i])),
        ),
      ),
    );
  }

  Widget _buildNearbyTasks() {
    final state = AppState();
    final tasks = _applyFilters(
      AppState().tasks
          .where(
            (t) =>
                t.status == TaskStatus.open || t.status == TaskStatus.assigned,
          )
          .toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm)),
    );
    if (tasks.isEmpty) {
      return const EmptyState(
        icon: Icons.near_me,
        title: 'No nearby tasks',
        subtitle: 'All open tasks are far away',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (_, i) => TaskCard(
        task: tasks[i],
        onTap: () => Navigator.push(
          context,
          AppUtils.slideRoute(TaskDetailScreen(task: tasks[i])),
        ),
        onAccept: () async {
          final volunteerId = state.currentUser?.id ?? '';
          await AppState().backend.acceptTask(tasks[i].id, volunteerId);
          AppState().updateTaskStatus(tasks[i].id, TaskStatus.assigned);
          if (mounted) {
            AppUtils.showSuccess(context, '✅ Task accepted!');
          }
        },
      ),
    );
  }

  Widget _buildSwipeTasks() {
    final openTasks = AppState().tasks
        .where((t) => t.status == TaskStatus.open)
        .toList();
    if (openTasks.isEmpty || _swipeIndex >= openTasks.length) {
      return const EmptyState(
        icon: Icons.swipe,
        title: 'All caught up!',
        subtitle: 'You have reviewed all tasks',
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Swipe right to accept, left to skip',
            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Dismissible(
              key: ValueKey(openTasks[_swipeIndex].id),
              background: _swipeBg(true),
              secondaryBackground: _swipeBg(false),
              onDismissed: (dir) {
                if (dir == DismissDirection.startToEnd) {
                  AppState().updateTaskStatus(
                    openTasks[_swipeIndex].id,
                    TaskStatus.accepted,
                  );
                  AppUtils.showSuccess(context, 'Task accepted!');
                }
                setState(() => _swipeIndex++);
              },
              child: _swipeCard(openTasks[_swipeIndex]),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _swipeBtn(
                Icons.close,
                Colors.red,
                () => setState(() => _swipeIndex++),
              ),
              _swipeBtn(Icons.check, AppTheme.primaryGreen, () {
                AppState().updateTaskStatus(
                  openTasks[_swipeIndex].id,
                  TaskStatus.accepted,
                );
                AppUtils.showSuccess(context, 'Task accepted!');
                setState(() => _swipeIndex++);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _swipeCard(TaskModel task) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppUtils.getUrgencyColor(task.urgency),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UrgencyBadge(urgency: task.urgency),
                  const SizedBox(height: 16),
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    task.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const Spacer(),
                  _tile(Icons.psychology, 'Skill', task.requiredSkill),
                  _tile(Icons.location_on, 'Location', task.location),
                  _tile(Icons.near_me, 'Distance', '${task.distanceKm} km'),
                  _tile(Icons.schedule, 'Time', task.timeNeeded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String l, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.greyMid),
        const SizedBox(width: 8),
        Text(
          '$l: ',
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  Widget _swipeBg(bool accept) => Container(
    decoration: BoxDecoration(
      color: (accept ? AppTheme.primaryGreen : Colors.red).withOpacity(0.1),
      borderRadius: BorderRadius.circular(24),
    ),
    alignment: accept ? Alignment.centerLeft : Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Icon(
      accept ? Icons.check_circle : Icons.cancel,
      color: accept ? AppTheme.primaryGreen : Colors.red,
      size: 48,
    ),
  );

  Widget _swipeBtn(IconData icon, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          width: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.3), width: 1.5),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
      );

  Widget _filterRow(
    List<String> items,
    String selected,
    ValueChanged<String> onSelect,
  ) => SizedBox(
    height: 32,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 6),
      itemBuilder: (_, i) => CustomChip(
        label: items[i],
        isSelected: selected == items[i],
        onTap: () => onSelect(items[i]),
      ),
    ),
  );
}
