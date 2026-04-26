// Home Dashboard Screen with Bottom Navigation
// Dashboard screen for summary stats and quick actions.
// AI Integration: Priority scoring / recommendation engine to surface urgent cases

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';
import 'reports_list_screen.dart';
import 'report_detail_screen.dart';
import 'create_report_screen.dart';
import 'map_screen.dart';
import 'tasks_screen.dart';
import 'volunteer_profile_screen.dart';
import 'notifications_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _HomeTab(onNavChange: _changeTab),
      const ReportsListScreen(),
      const MapScreen(),
      const TasksScreen(),
      const VolunteerProfileScreen(),
    ];
  }

  void _changeTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final displayName = state.currentUser?.name ?? 'Volunteer';

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  AppUtils.slideRoute(const CreateReportScreen()),
                );
              },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Report Issue'),
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
            )
          : null,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Home'),
            _navItem(
              1,
              Icons.article_rounded,
              Icons.article_outlined,
              'Reports',
            ),
            _navItem(2, Icons.map_rounded, Icons.map_outlined, 'Map'),
            _navItem(
              3,
              Icons.task_alt_rounded,
              Icons.task_alt_outlined,
              'Tasks',
            ),
            _navItem(4, Icons.person_rounded, Icons.person_outlined, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
    String label,
  ) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isActive ? AppTheme.surfaceGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isActive ? activeIcon : inactiveIcon,
                  color: isActive ? AppTheme.primaryGreen : AppTheme.greyMid,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isActive ? AppTheme.primaryGreen : AppTheme.greyMid,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// Home Tab Content
// =========================================================================
class _HomeTab extends StatelessWidget {
  final ValueChanged<int> onNavChange;

  const _HomeTab({required this.onNavChange});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final displayName = state.currentUser?.name ?? 'Volunteer';
    final recentReports = state.reports.take(3).toList();
    final nearbyTasks = state.tasks
        .where(
          (task) =>
              task.urgency == UrgencyLevel.critical ||
              task.urgency == UrgencyLevel.high,
        )
        .take(2)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
        color: AppTheme.primaryGreen,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            _buildAppBar(context, displayName),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Search Bar
                  _buildSearchBar(context),
                  const SizedBox(height: 20),

                  // Stats Section
                  SectionHeader(
                    title: 'Overview',
                    icon: Icons.bar_chart_rounded,
                  ),
                  _buildStatsGrid(context),
                  const SizedBox(height: 20),

                  // Announcements
                  SectionHeader(
                    title: 'NGO Announcements',
                    icon: Icons.campaign,
                    actionLabel: 'View All',
                  ),
                  _buildAnnouncements(),
                  const SizedBox(height: 20),

                  // Recent Reports
                  SectionHeader(
                    title: 'Recent Reports',
                    icon: Icons.report_problem_outlined,
                    actionLabel: 'View All',
                    onAction: () => onNavChange(1),
                  ),
                  ...recentReports.map(
                    (r) => ReportCard(
                      report: r,
                      compact: true,
                      onTap: () => Navigator.push(
                        context,
                        AppUtils.slideRoute(ReportDetailScreen(report: r)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Urgent Nearby Tasks
                  SectionHeader(
                    title: 'Nearby Urgent Tasks',
                    icon: Icons.location_on,
                    actionLabel: 'View All',
                    onAction: () => onNavChange(3),
                  ),
                  ...nearbyTasks.map(
                    (t) => TaskCard(
                      task: t,
                      onAccept: () =>
                          AppUtils.showSuccess(context, 'Task accepted!'),
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, String displayName) {
    return SliverAppBar(
      backgroundColor: AppTheme.white,
      floating: true,
      pinned: false,
      elevation: 0,
      automaticallyImplyLeading: false,
      expandedHeight: 0,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.primaryGreenDark,
                    AppTheme.primaryGreenLight,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(
                  Icons.volunteer_activism,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hello, ${displayName.split(' ').first}! 👋',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Text(
                    'Make a difference today',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Stack(
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    color: AppTheme.textPrimary,
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      height: 8,
                      width: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.urgencyCritical,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  AppUtils.slideRoute(const NotificationsScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/app_search'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          enabled: false,
          decoration: InputDecoration(
            hintText: 'Search reports, tasks, volunteers...',
            hintStyle: const TextStyle(fontSize: 14, color: AppTheme.greyMid),
            prefixIcon: const Icon(
              Icons.search,
              color: AppTheme.greyMid,
              size: 20,
            ),
            border: InputBorder.none,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppTheme.primaryGreen,
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 0,
              vertical: 14,
            ),
            filled: false,
            enabledBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final state = AppState();
    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.9,
      children: [
        StatCard(
          title: 'Active Cases',
          value:
              '${state.reports.where((r) => r.status != ReportStatus.resolved).length}',
          icon: Icons.report_problem_rounded,
          color: AppTheme.urgencyHigh,
          subtitle: '+3 today',
        ),
        StatCard(
          title: 'Volunteers',
          value:
              '${state.users.where((user) => user.role == UserRole.volunteer).length}',
          icon: Icons.people_rounded,
          color: AppTheme.primaryGreen,
          subtitle: 'Available',
        ),
        StatCard(
          title: 'Completed',
          value:
              '${state.tasks.where((task) => task.status == TaskStatus.completed).length}',
          icon: Icons.check_circle_rounded,
          color: AppTheme.info,
          subtitle: 'This week',
        ),
      ],
    );
  }

  Widget _buildAnnouncements() {
    final announcements = [
      {
        'title': 'Training Camp - First Aid',
        'body': 'Asha Foundation hosting a training camp this Sunday at 10 AM.',
        'time': '2 days ago',
        'icon': Icons.health_and_safety,
        'color': AppTheme.primaryGreen,
      },
      {
        'title': 'New Flood Relief Program',
        'body': 'Starting a new flood relief initiative in western Mumbai.',
        'time': '5 days ago',
        'icon': Icons.water,
        'color': AppTheme.info,
      },
    ];

    return Column(
      children: announcements.map((a) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (a['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  a['icon'] as IconData,
                  color: a['color'] as Color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a['title'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      a['body'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                a['time'] as String,
                style: const TextStyle(fontSize: 11, color: AppTheme.greyMid),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
