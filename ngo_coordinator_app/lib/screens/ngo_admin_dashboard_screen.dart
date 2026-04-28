// NGO Admin Dashboard Screen
// Firebase Integration: Real-time analytics from Firestore aggregations
// AI Integration: Priority scoring, resource optimization, volunteer assignment

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'reports_list_screen.dart';

class NgoAdminDashboardScreen extends StatelessWidget {
  const NgoAdminDashboardScreen({super.key});

  void _showCreateTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    ReportCategory selectedCategory = ReportCategory.food;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: 'Task title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  hintText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ReportCategory>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: ReportCategory.values
                    .map(
                      (cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat.name)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) selectedCategory = val;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Please enter task title')),
                );
                return;
              }
              await AppState().backend.createTask(
                title: titleController.text,
                description: descController.text,
                requiredSkill: 'General Support',
                assignedNgo: 'Main Office',
                location: 'Downtown',
                urgency: UrgencyLevel.medium,
                timeNeeded: '2-4 hours',
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ Task created successfully')),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final volunteers = state.users
        .where((user) => user.role == UserRole.volunteer)
        .toList();
    final reports = state.reports;
    final tasks = state.tasks;
    final categoryCounts = _categoryCounts(reports);

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_outlined),
            onPressed: () => Navigator.pushNamed(context, '/app_search'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.push(
              context,
              AppUtils.slideRoute(const NotificationsScreen()),
            ),
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTaskDialog(context),
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add),
        label: const Text('Create Task'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
        color: AppTheme.primaryGreen,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.primaryGreenDark,
                      AppTheme.primaryGreenLight,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Asha Foundation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Admin Portal · Mumbai Branch',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Overview Analytics
              SectionHeader(title: 'Overview', icon: Icons.bar_chart_rounded),
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.6,
                children: [
                  StatCard(
                    title: 'Total Reports',
                    value: '${reports.length}',
                    icon: Icons.article,
                    color: AppTheme.info,
                    subtitle: '+2 today',
                  ),
                  StatCard(
                    title: 'Open Tasks',
                    value:
                        '${tasks.where((task) => task.status == TaskStatus.open).length}',
                    icon: Icons.pending_actions,
                    color: AppTheme.urgencyHigh,
                    subtitle: 'Needs action',
                  ),
                  StatCard(
                    title: 'Active Volunteers',
                    value: '${volunteers.length}',
                    icon: Icons.people,
                    color: AppTheme.primaryGreen,
                    subtitle: 'Available',
                  ),
                  StatCard(
                    title: 'Resolved',
                    value:
                        '${reports.where((report) => report.status == ReportStatus.resolved).length}',
                    icon: Icons.check_circle,
                    color: AppTheme.success,
                    subtitle: 'This week',
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Reports by Category Chart
              SectionHeader(
                title: 'Reports by Category',
                icon: Icons.pie_chart,
              ),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _categoryBars(categoryCounts),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Urgent Cases
              SectionHeader(
                title: 'Urgent Cases',
                icon: Icons.priority_high,
                actionLabel: 'View All',
                onAction: () => Navigator.push(
                  context,
                  AppUtils.slideRoute(const ReportsListScreen()),
                ),
              ),
              ...reports
                  .where(
                    (report) =>
                        report.urgency == UrgencyLevel.critical &&
                        report.status != ReportStatus.resolved,
                  )
                  .map(
                    (r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.urgencyCritical.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.urgencyCritical.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.warning_rounded,
                              color: AppTheme.urgencyCritical,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${r.affectedPeople} affected · ${r.location}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await _assignBestVolunteer(
                                context: context,
                                report: r,
                                tasks: tasks,
                                volunteers: volunteers,
                              );
                            },
                            child: const Text('Assign'),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 20),

              // Volunteer Availability
              SectionHeader(
                title: 'Volunteer Availability',
                icon: Icons.people_rounded,
              ),
              ...volunteers.map((v) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.surfaceGreen,
                        child: Text(
                          v.name.substring(0, 1),
                          style: const TextStyle(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${v.availability} · ${v.skills.isNotEmpty ? v.skills.first : 'No skills listed'}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 8,
                        width: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Available',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),

              // Branch Activity
              SectionHeader(title: 'Branch Activity', icon: Icons.apartment),
              _branchCard('Mumbai Central', 12, 8, 4),
              _branchCard('Bandra West', 8, 5, 3),
              _branchCard('Dharavi', 15, 10, 5),
              const SizedBox(height: 20),

              CustomButton(
                label: 'Assign Volunteers to Cases',
                icon: Icons.supervisor_account,
                onPressed: () async {
                  final urgent = reports
                      .where(
                        (report) =>
                            report.status != ReportStatus.resolved &&
                            report.urgency.index >= UrgencyLevel.high.index,
                      )
                      .toList();

                  var assigned = 0;
                  for (final report in urgent) {
                    final ok = await _assignBestVolunteer(
                      context: context,
                      report: report,
                      tasks: tasks,
                      volunteers: volunteers,
                      showToast: false,
                    );
                    if (ok) assigned++;
                  }

                  if (assigned == 0) {
                    AppUtils.showError(
                      context,
                      'No eligible open urgent cases could be auto-assigned.',
                    );
                    return;
                  }

                  AppUtils.showSuccess(
                    context,
                    'Auto-assigned volunteers to $assigned urgent case(s).',
                  );
                },
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              // Logout button
              GestureDetector(
                onTap: () => _confirmLogout(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.urgencyCritical.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.urgencyCritical.withOpacity(0.25),
                      width: 1.5,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppTheme.urgencyCritical,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.urgencyCritical,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: AppTheme.urgencyCritical,
              size: 22,
            ),
            SizedBox(width: 8),
            Text('Log Out', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.urgencyCritical,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService().logout();
              if (ctx.mounted) {
                Navigator.pushAndRemoveUntil(
                  ctx,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const LoginScreen(),
                    transitionsBuilder: (_, anim, __, child) =>
                        FadeTransition(opacity: anim, child: child),
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                  (route) => false,
                );
              }
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  List<Widget> _categoryBars(Map<String, int> counts) {
    final items = [
      ('Food', AppTheme.urgencyMedium),
      ('Medical', AppTheme.urgencyHigh),
      ('Flood Relief', AppTheme.urgencyCritical),
      ('Education', AppTheme.info),
      ('Shelter', AppTheme.primaryGreen),
    ];

    final maxValue = counts.values.fold<int>(
      0,
      (max, val) => val > max ? val : max,
    );
    final safeMax = maxValue == 0 ? 1 : maxValue;

    return items
        .map(
          (entry) => _bar(
            entry.$1,
            (counts[entry.$1] ?? 0) / safeMax,
            counts[entry.$1] ?? 0,
            entry.$2,
          ),
        )
        .toList();
  }

  Map<String, int> _categoryCounts(List<ReportModel> reports) {
    final map = <String, int>{
      'Food': 0,
      'Medical': 0,
      'Flood Relief': 0,
      'Education': 0,
      'Shelter': 0,
    };
    for (final report in reports) {
      map[report.categoryLabel] = (map[report.categoryLabel] ?? 0) + 1;
    }
    return map;
  }

  Widget _bar(String label, double fill, int count, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          width: 32,
          height: (120 * fill).clamp(8, 120),
          decoration: BoxDecoration(
            color: color.withOpacity(0.8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Future<bool> _assignBestVolunteer({
    required BuildContext context,
    required ReportModel report,
    required List<TaskModel> tasks,
    required List<UserModel> volunteers,
    bool showToast = true,
  }) async {
    final task = tasks.where((t) => t.linkedReportId == report.id).firstOrNull;
    if (task == null) {
      if (showToast) {
        AppUtils.showError(context, 'No task found for this report.');
      }
      return false;
    }

    if (task.status == TaskStatus.completed ||
        task.status == TaskStatus.verified) {
      if (showToast) {
        AppUtils.showError(context, 'Task is already completed.');
      }
      return false;
    }

    if (task.latitude == null || task.longitude == null) {
      if (showToast) {
        AppUtils.showError(
          context,
          'Task location missing for smart assignment.',
        );
      }
      return false;
    }

    final matches = await AIService().matchVolunteersToTask(
      taskId: task.id,
      requiredSkills: [task.requiredSkill],
      taskLat: task.latitude!,
      taskLng: task.longitude!,
    );
    if (matches.isEmpty) {
      if (showToast) {
        AppUtils.showError(context, 'No matching volunteers found.');
      }
      return false;
    }

    final selected = volunteers.where((v) => v.id == matches.first).firstOrNull;
    if (selected == null) {
      if (showToast) {
        AppUtils.showError(
          context,
          'Matched volunteer is not available in roster.',
        );
      }
      return false;
    }

    AppState().reassignTask(task.id, selected.id, selected.name);
    if (showToast) {
      AppUtils.showSuccess(
        context,
        'Assigned ${selected.name} to "${report.title}".',
      );
    }
    return true;
  }

  Widget _branchCard(String branch, int total, int resolved, int pending) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_city,
            color: AppTheme.primaryGreen,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branch,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$total total · $resolved resolved · $pending pending',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Mini progress
          SizedBox(
            height: 32,
            width: 32,
            child: CircularProgressIndicator(
              value: resolved / total,
              backgroundColor: AppTheme.greyLight,
              color: AppTheme.primaryGreen,
              strokeWidth: 3,
            ),
          ),
        ],
      ),
    );
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
