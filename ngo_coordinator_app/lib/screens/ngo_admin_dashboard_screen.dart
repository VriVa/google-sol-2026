// NGO Admin Dashboard Screen
// Firebase Integration: Real-time analytics from Firestore aggregations
// AI Integration: Priority scoring, resource optimization, volunteer assignment

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../services/mock_auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';
import 'login_screen.dart';
import 'reports_list_screen.dart';

class NgoAdminDashboardScreen extends StatelessWidget {
  const NgoAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
            onPressed: () {},
          ),
        ],
      ),
      drawer: const AdminDrawer(),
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
                  colors: [AppTheme.primaryGreenDark, AppTheme.primaryGreenLight],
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
                    child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Overview Analytics
            SectionHeader(
              title: 'Overview',
              icon: Icons.bar_chart_rounded,
            ),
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
                  value: '${dummyReports.length}',
                  icon: Icons.article,
                  color: AppTheme.info,
                  subtitle: '+2 today',
                ),
                StatCard(
                  title: 'Open Tasks',
                  value: '${dummyTasks.where((t) => t.status == TaskStatus.open).length}',
                  icon: Icons.pending_actions,
                  color: AppTheme.urgencyHigh,
                  subtitle: 'Needs action',
                ),
                StatCard(
                  title: 'Active Volunteers',
                  value: '${dummyVolunteers.length}',
                  icon: Icons.people,
                  color: AppTheme.primaryGreen,
                  subtitle: 'Available',
                ),
                StatCard(
                  title: 'Resolved',
                  value: '${dummyReports.where((r) => r.status == ReportStatus.resolved).length}',
                  icon: Icons.check_circle,
                  color: AppTheme.success,
                  subtitle: 'This week',
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Reports by Category Chart placeholder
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
                  // TODO: Replace with fl_chart PieChart or BarChart
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fakeBar('Food', 0.4, AppTheme.urgencyMedium),
                        _fakeBar('Medical', 0.7, AppTheme.urgencyHigh),
                        _fakeBar('Flood', 0.9, AppTheme.urgencyCritical),
                        _fakeBar('Education', 0.5, AppTheme.info),
                        _fakeBar('Shelter', 0.6, AppTheme.primaryGreen),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '// TODO: Integrate fl_chart BarChart',
                    style: TextStyle(fontSize: 10, color: AppTheme.greyMid),
                  ),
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
            ...dummyReports
                .where((r) =>
                    r.urgency == UrgencyLevel.critical && r.status != ReportStatus.resolved)
                .map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.urgencyCritical.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.urgencyCritical.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.warning_rounded, color: AppTheme.urgencyCritical, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.title,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${r.affectedPeople} affected · ${r.location}',
                                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            // TODO: AI volunteer matching
                            AppUtils.showSuccess(context, 'Assigning volunteers...');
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
            ...dummyVolunteers.map((v) {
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
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${v.availability} · ${v.skills.first}',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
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
                      style: TextStyle(fontSize: 11, color: AppTheme.primaryGreen, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),

            // Branch Activity
            SectionHeader(
              title: 'Branch Activity',
              icon: Icons.apartment,
            ),
            _branchCard('Mumbai Central', 12, 8, 4),
            _branchCard('Bandra West', 8, 5, 3),
            _branchCard('Dharavi', 15, 10, 5),
            const SizedBox(height: 20),

            CustomButton(
              label: 'Assign Volunteers to Cases',
              icon: Icons.supervisor_account,
              onPressed: () {
                // TODO: AI-based automated volunteer assignment
                AppUtils.showSuccess(context, 'AI assignment initiated!');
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
                    Icon(Icons.logout_rounded, color: AppTheme.urgencyCritical, size: 18),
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
            Icon(Icons.logout_rounded, color: AppTheme.urgencyCritical, size: 22),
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              MockAuthService().logout();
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

  Widget _fakeBar(String label, double fill, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${(fill * 10).toInt()}',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          width: 32,
          height: 120 * fill,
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
          const Icon(Icons.location_city, color: AppTheme.primaryGreen, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(branch, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(
                  '$total total · $resolved resolved · $pending pending',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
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

