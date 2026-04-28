// Volunteer Profile Screen
// Firebase Integration: Fetch/update profile from Firestore
// Impact tracking, badges, and volunteer score

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';
import 'impact_passport_screen.dart';
import 'login_screen.dart';
import 'task_detail_screen.dart';

class VolunteerProfileScreen extends StatefulWidget {
  const VolunteerProfileScreen({super.key});

  @override
  State<VolunteerProfileScreen> createState() => _VolunteerProfileScreenState();
}

class _VolunteerProfileScreenState extends State<VolunteerProfileScreen>
    with AppStateConsumer<VolunteerProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final user = state.currentUser;
    final activeTasks = state.myActiveTasks;
    final completedTasks = state.myCompletedTasks;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.primaryGreen,
            pinned: true,
            expandedHeight: 200,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryGreenDark,
                      AppTheme.primaryGreenLight,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            // Profile avatar
                            Container(
                              height: 70,
                              width: 70,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  (user?.name.isNotEmpty ?? false)
                                      ? user!.name.substring(0, 1)
                                      : 'V',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.name ?? 'Volunteer',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          user?.roleLabel ?? 'Volunteer',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.star,
                                        color: Color(0xFFFFEB3B),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        '${user?.volunteerScore ?? 0} pts',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stats row
                Row(
                  children: [
                    _statCard(
                      '${user?.tasksCompleted ?? 0}',
                      'Tasks\nDone',
                      Icons.task_alt,
                    ),
                    _statCard(
                      '${(user?.hoursVolunteered ?? 0).toInt()}h',
                      'Hours\nVolunteered',
                      Icons.timer,
                    ),
                    _statCard(
                      '${user?.familiesHelped ?? 0}',
                      'Families\nHelped',
                      Icons.family_restroom,
                    ),
                    _statCard(
                      '${user?.badges.length ?? 0}',
                      'Badges\nEarned',
                      Icons.military_tech,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Reviews & Rating ──────────────────────────────────────
                SectionHeader(
                  title: 'Volunteer Feedback',
                  icon: Icons.star_rate_rounded,
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          const Text(
                            '4.9',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                Icons.star,
                                color: i < 5
                                    ? const Color(0xFFFFD700)
                                    : AppTheme.greyLight,
                                size: 14,
                              ),
                            ),
                          ),
                          const Text(
                            '12 reviews',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 1,
                        height: 60,
                        color: const Color(0xFFE5E7EB),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '"Extremely helpful and polite!"',
                              style: TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '- Admin User, Food Drive',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.greyMid,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── ID QR Code Placeholder ────────────────────────────────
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
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.qr_code_2,
                          size: 48,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Volunteer ID',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              'Show QR at events to check in instantly.',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Skills Section
                SectionHeader(title: 'Skills', icon: Icons.psychology),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (user?.skills ?? const <String>[]).map((skill) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceGreen,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.accentGreen),
                      ),
                      child: Text(
                        skill,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.primaryGreenDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Languages Section
                SectionHeader(title: 'Languages', icon: Icons.language),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (user?.languages ?? const <String>[]).map((lang) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.greyLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        lang,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.greyDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Availability
                SectionHeader(title: 'Availability', icon: Icons.schedule),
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
                        Icons.event_available,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        user?.availability ?? 'Flexible',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Availability Management ───────────────────────────────
                SectionHeader(title: 'Availability Settings', icon: Icons.tune),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            color: AppTheme.primaryGreen,
                            size: 10,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Available for tasks',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Switch(
                            value: AppState().isAvailable,
                            activeColor: AppTheme.primaryGreen,
                            onChanged: (v) => AppState().setAvailability(v),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 16,
                            color: AppTheme.greyMid,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Preferred hours:',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          DropdownButton<String>(
                            value: AppState().preferredHours,
                            underline: const SizedBox.shrink(),
                            isDense: true,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryGreen,
                            ),
                            items:
                                [
                                      'Full Time',
                                      'Weekends',
                                      'Evenings',
                                      'Mornings',
                                      'On Demand',
                                    ]
                                    .map(
                                      (h) => DropdownMenuItem(
                                        value: h,
                                        child: Text(h),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) => AppState().setPreferredHours(v!),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        children: [
                          const Icon(
                            Icons.near_me,
                            size: 16,
                            color: AppTheme.greyMid,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Max travel: ${AppState().maxTravelKm.toStringAsFixed(0)} km',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: AppState().maxTravelKm,
                        min: 1,
                        max: 30,
                        divisions: 29,
                        activeColor: AppTheme.primaryGreen,
                        label:
                            '${AppState().maxTravelKm.toStringAsFixed(0)} km',
                        onChanged: AppState().setMaxTravel,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Active Tasks ──────────────────────────────────────────
                SectionHeader(
                  title: 'Active Tasks',
                  icon: Icons.pending_actions,
                ),
                ...activeTasks.isEmpty
                    ? [
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Text(
                              'No active tasks',
                              style: TextStyle(color: AppTheme.greyMid),
                            ),
                          ),
                        ),
                      ]
                    : activeTasks.map((t) => _taskHistoryCard(t, false)),
                const SizedBox(height: 20),

                // ── Completed Tasks ───────────────────────────────────────
                SectionHeader(title: 'Completed Tasks', icon: Icons.task_alt),
                ...completedTasks.isEmpty
                    ? [
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Text(
                              'No completed tasks yet',
                              style: TextStyle(color: AppTheme.greyMid),
                            ),
                          ),
                        ),
                      ]
                    : completedTasks.map((t) => _taskHistoryCard(t, true)),
                const SizedBox(height: 20),

                // Badges Section
                SectionHeader(
                  title: 'Badges Earned',
                  icon: Icons.military_tech,
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: user?.badges.length ?? 0,
                  itemBuilder: (context, index) {
                    return _buildBadge(user!.badges[index], index);
                  },
                ),
                const SizedBox(height: 20),

                // Action buttons
                CustomButton(
                  label: 'Edit Profile',
                  variant: ButtonVariant.outline,
                  icon: Icons.edit,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/edit_profile'),
                ),
                const SizedBox(height: 10),
                CustomButton(
                  label: 'View Impact Passport',
                  variant: ButtonVariant.secondary,
                  icon: Icons.workspace_premium,
                  onPressed: () {
                    Navigator.push(
                      context,
                      AppUtils.slideRoute(const ImpactPassportScreen()),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // Logout
                const Divider(height: 24),
                _buildLogoutButton(context),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  /// Shows a confirmation dialog then signs out and returns to Login.
  Widget _buildLogoutButton(BuildContext context) {
    return GestureDetector(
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
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => const LoginScreen(),
                  transitionsBuilder: (_, anim, __, child) =>
                      FadeTransition(opacity: anim, child: child),
                  transitionDuration: const Duration(milliseconds: 400),
                ),
                (route) => false,
              );
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String badgeName, int index) {
    final colors = [
      AppTheme.primaryGreen,
      AppTheme.info,
      AppTheme.warning,
      AppTheme.urgencyHigh,
    ];
    final icons = [
      Icons.military_tech,
      Icons.star,
      Icons.emoji_events,
      Icons.workspace_premium,
    ];
    final color = colors[index % colors.length];
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 8)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icons[index % icons.length], color: color, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            badgeName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskHistoryCard(TaskModel task, bool completed) {
    final color = completed ? AppTheme.success : AppTheme.primaryGreen;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        AppUtils.slideRoute(TaskDetailScreen(task: task)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 11, color: AppTheme.greyMid),
                      const SizedBox(width: 4),
                      Text(
                        task.timeNeeded,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      if (completed && task.completedAt != null) ...[
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.event_available,
                          size: 11,
                          color: AppTheme.greyMid,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${task.completedAt!.day}/${task.completedAt!.month}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                task.statusLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
