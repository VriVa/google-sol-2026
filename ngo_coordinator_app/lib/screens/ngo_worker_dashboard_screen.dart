import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class NgoWorkerDashboardScreen extends StatelessWidget {
  const NgoWorkerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final user = state.currentUser;

    final openReports = state.reports
        .where((r) => r.status != ReportStatus.resolved)
        .toList();
    final urgentReports = openReports
        .where((r) => r.urgency.index >= UrgencyLevel.high.index)
        .toList();
    final activeTasks = state.tasks
        .where(
          (t) =>
              t.status != TaskStatus.completed &&
              t.status != TaskStatus.verified &&
              t.status != TaskStatus.cancelled,
        )
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('NGO Worker Dashboard'),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.syncHistory),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await AppState().refreshUsers();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _headerCard(user),
            const SizedBox(height: 16),
            _statsGrid(
              openReports: openReports.length,
              urgentReports: urgentReports.length,
              activeTasks: activeTasks.length,
              volunteers: state.users
                  .where((u) => u.role == UserRole.volunteer)
                  .length,
            ),
            const SizedBox(height: 20),
            _sectionTitle('Quick Actions', Icons.bolt),
            const SizedBox(height: 10),
            _quickActions(context),
            const SizedBox(height: 20),
            _sectionTitle('Urgent Reports Queue', Icons.priority_high),
            const SizedBox(height: 10),
            if (urgentReports.isEmpty)
              _emptyCard('No urgent reports right now.')
            else
              ...urgentReports.take(5).map(_urgentReportTile),
            const SizedBox(height: 20),
            _sectionTitle('Operations Snapshot', Icons.assignment),
            const SizedBox(height: 10),
            _opsCard(
              title: 'Task Pipeline',
              subtitle:
                  '${activeTasks.length} active · ${state.completedTasks} completed',
              icon: Icons.task_alt,
              color: AppTheme.primaryGreen,
            ),
            _opsCard(
              title: 'Branch Coordination',
              subtitle:
                  '${state.branches.length} branch(es) in sync with dashboard',
              icon: Icons.apartment,
              color: AppTheme.info,
            ),
            _opsCard(
              title: 'Volunteer Reach',
              subtitle:
                  '${state.users.where((u) => u.role == UserRole.volunteer).length} volunteers connected',
              icon: Icons.groups,
              color: AppTheme.urgencyHigh,
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCard(UserModel? user) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              (user?.name.isNotEmpty ?? false)
                  ? user!.name.substring(0, 1).toUpperCase()
                  : 'W',
              style: const TextStyle(
                color: Colors.white,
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
                  user?.name ?? 'NGO Worker',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Operations · Allocation · Field Coordination',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsGrid({
    required int openReports,
    required int urgentReports,
    required int activeTasks,
    required int volunteers,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1.6,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _statCard(
          'Open Reports',
          '$openReports',
          Icons.receipt_long,
          AppTheme.info,
        ),
        _statCard(
          'Urgent Queue',
          '$urgentReports',
          Icons.warning_amber,
          AppTheme.urgencyCritical,
        ),
        _statCard(
          'Active Tasks',
          '$activeTasks',
          Icons.pending_actions,
          AppTheme.urgencyHigh,
        ),
        _statCard(
          'Volunteers',
          '$volunteers',
          Icons.people_alt,
          AppTheme.primaryGreen,
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    return Column(
      children: [
        _actionTile(
          icon: Icons.assignment,
          title: 'Manage Tasks',
          subtitle: 'Review, update and reassign field tasks',
          onTap: () =>
              Navigator.pushNamed(context, AppRoutes.volunteerManagement),
        ),
        _actionTile(
          icon: Icons.business,
          title: 'Branch Management',
          subtitle: 'Coordinate by branch and availability',
          onTap: () => Navigator.pushNamed(context, AppRoutes.branchManagement),
        ),
        _actionTile(
          icon: Icons.history,
          title: 'Activity Timeline',
          subtitle: 'Track task and report operations',
          onTap: () => Navigator.pushNamed(context, AppRoutes.activityTimeline),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _urgentReportTile(ReportModel report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.urgencyCritical.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.report_problem, color: AppTheme.urgencyCritical),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${report.categoryLabel} · ${report.location}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _opsCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ],
    );
  }
}
