// Report Detail Screen
// Firebase Integration: Fetch report details from Firestore
// AI Integration: Volunteer matching system based on skills and proximity

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../services/volunteer_matcher.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';

class ReportDetailScreen extends StatefulWidget {
  final ReportModel report;

  const ReportDetailScreen({super.key, required this.report});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  bool _isVerified = false;
  bool _isResolved = false;
  String? _assignedVolunteerId;

  @override
  void initState() {
    super.initState();
    _isVerified =
        widget.report.status == ReportStatus.verified ||
        widget.report.status == ReportStatus.inProgress ||
        widget.report.status == ReportStatus.resolved;
    _isResolved = widget.report.status == ReportStatus.resolved;
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final urgencyColor = AppUtils.getUrgencyColor(report.urgency);
    final volunteers = AppState().users
        .where((user) => user.role == UserRole.volunteer)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          // Hero Image AppBar
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppTheme.white,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white, size: 18),
                  onPressed: () {},
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: report.imageUrl != null
                  ? Image.network(
                      report.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppTheme.greyLight,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 48,
                            color: AppTheme.greyMid,
                          ),
                        ),
                      ),
                    )
                  : Container(
                      color: urgencyColor.withOpacity(0.15),
                      child: Center(
                        child: Icon(
                          AppUtils.getCategoryIcon(report.category),
                          size: 64,
                          color: urgencyColor,
                        ),
                      ),
                    ),
            ),
          ),

          // Content
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Urgency badge row
                Row(
                  children: [
                    UrgencyBadge(urgency: report.urgency),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.greyLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        report.categoryLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (_isVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.verified,
                              size: 12,
                              color: AppTheme.primaryGreen,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: TextStyle(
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
                const SizedBox(height: 12),

                // Title
                Text(
                  report.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),

                // Info row
                _infoRow(Icons.location_on, report.location),
                const SizedBox(height: 6),
                _infoRow(Icons.schedule, AppUtils.timeAgo(report.postedAt)),
                const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    _statBubble(
                      '${report.affectedPeople}',
                      'Affected People',
                      Icons.people,
                      urgencyColor,
                    ),
                    const SizedBox(width: 12),
                    _statBubble(
                      '${report.assignedVolunteerIds.length}',
                      'Volunteers Assigned',
                      Icons.volunteer_activism,
                      AppTheme.info,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  report.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),

                // Assigned Volunteers
                const Text(
                  'Assigned Volunteers',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (report.assignedVolunteerIds.isEmpty)
                  const EmptyState(
                    icon: Icons.person_search,
                    title: 'No volunteers assigned',
                    subtitle: 'Tap Assign Volunteer to match',
                  )
                else
                  ...volunteers
                      .where((v) => report.assignedVolunteerIds.contains(v.id))
                      .map((v) => _volunteerTile(v)),
                const SizedBox(height: 24),

                // ── Recommended Volunteers (AI Matching) ─────────────────
                const Text(
                  'Recommended Volunteers',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 13,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Matched by skills, availability & location',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...VolunteerMatcher.match(
                  report: report,
                  volunteers: volunteers,
                ).map((m) => _matchCard(m)),
                const SizedBox(height: 24),

                // Action Buttons
                if (!_isResolved) ...[
                  if (!_isVerified)
                    CustomButton(
                      label: 'Verify Report',
                      onPressed: () {
                        setState(() => _isVerified = true);
                        AppUtils.showSuccess(context, 'Report verified!');
                      },
                      icon: Icons.verified,
                    ),
                  if (_isVerified) ...[
                    CustomButton(
                      label: 'Assign Volunteer',
                      onPressed: () {
                        final matches = VolunteerMatcher.match(
                          report: report,
                          volunteers: volunteers,
                        );
                        if (matches.isEmpty) {
                          AppUtils.showError(
                            context,
                            'No volunteer match found right now.',
                          );
                          return;
                        }
                        final best = matches.first.volunteer;
                        _assignVolunteer(best.id, best.name, report.id);
                      },
                      icon: Icons.person_add,
                      variant: ButtonVariant.secondary,
                    ),
                    const SizedBox(height: 10),
                    CustomButton(
                      label: 'Mark Resolved',
                      onPressed: () {
                        setState(() => _isResolved = true);
                        AppUtils.showSuccess(
                          context,
                          'Report marked as resolved!',
                        );
                      },
                      icon: Icons.check_circle,
                      variant: ButtonVariant.outline,
                    ),
                  ],
                ] else
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: AppTheme.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          'This report has been resolved',
                          style: TextStyle(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 14, color: AppTheme.greyMid),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
      ),
    ],
  );

  Widget _statBubble(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _volunteerTile(UserModel volunteer) {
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
              volunteer.name.substring(0, 1),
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
                  volunteer.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  volunteer.skills.take(2).join(', '),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '⭐ ${volunteer.volunteerScore}',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Volunteer Match Card ──────────────────────────────────────────────────
  Widget _matchCard(VolunteerMatch m) {
    final v = m.volunteer;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: m.isBestMatch
              ? AppTheme.primaryGreen.withOpacity(0.5)
              : const Color(0xFFE5E7EB),
          width: m.isBestMatch ? 1.5 : 1,
        ),
        boxShadow: m.isBestMatch
            ? [
                BoxShadow(
                  color: AppTheme.primaryGreen.withOpacity(0.08),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.surfaceGreen,
                child: Text(
                  v.name.substring(0, 1),
                  style: const TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          v.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (m.isBestMatch) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'BEST MATCH',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.near_me,
                          size: 11,
                          color: AppTheme.greyMid,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${m.distanceKm.toStringAsFixed(1)} km away',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.psychology,
                          size: 11,
                          color: AppTheme.greyMid,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          v.availability,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Match % ring
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: m.matchPercent / 100,
                      strokeWidth: 4,
                      backgroundColor: AppTheme.greyLight,
                      color: m.matchPercent > 74
                          ? AppTheme.primaryGreen
                          : m.matchPercent > 49
                          ? AppTheme.warning
                          : AppTheme.urgencyCritical,
                    ),
                    Text(
                      '${m.matchPercent}%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (m.matchedSkills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceGreen,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check,
                        size: 10,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        m.matchedSkills.first,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (m.matchedSkills.length > 1) ...[
                  const SizedBox(width: 6),
                  Text(
                    '+${m.matchedSkills.length - 1} more skills',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
                const Spacer(),
                TextButton(
                  onPressed: () =>
                      _assignVolunteer(v.id, v.name, widget.report.id),
                  style: TextButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                    foregroundColor: AppTheme.primaryGreen,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Assign',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
          if (_assignedVolunteerId == v.id)
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Assigned in backend task flow',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _assignVolunteer(
    String volunteerId,
    String volunteerName,
    String reportId,
  ) {
    final tasks = AppState().tasks
        .where((t) => t.linkedReportId == reportId)
        .toList();
    if (tasks.isEmpty) {
      AppUtils.showError(context, 'No linked task found for this report.');
      return;
    }
    AppState().reassignTask(tasks.first.id, volunteerId, volunteerName);
    setState(() => _assignedVolunteerId = volunteerId);
    AppUtils.showSuccess(context, '$volunteerName has been assigned.');
  }
}
