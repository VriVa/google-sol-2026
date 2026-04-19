// Impact Passport Screen
// Firebase Integration: Fetch impact data from Firestore
// Certificate Generation: Use PDF library to generate certificates
// SDG tracking: Map volunteer activities to UN Sustainable Development Goals

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';

class ImpactPassportScreen extends StatelessWidget {
  const ImpactPassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = dummyCurrentUser;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Impact Passport'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => AppUtils.showSuccess(context, 'Sharing impact passport...'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Passport Header
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1B5E20), Color(0xFF388E3C)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryGreenDark.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: Text(
                          user.name.substring(0, 1),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'VOLUNTEER IMPACT PASSPORT',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white60,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              user.email,
                              style: const TextStyle(fontSize: 12, color: Colors.white60),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.workspace_premium, color: Color(0xFFFFEB3B), size: 40),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _passportStat('${user.tasksCompleted}', 'Tasks\nCompleted'),
                      _divider(),
                      _passportStat('${user.hoursVolunteered.toInt()}h', 'Hours\nVolunteered'),
                      _divider(),
                      _passportStat('${user.familiesHelped}', 'Families\nHelped'),
                      _divider(),
                      _passportStat('${user.volunteerScore}', 'Impact\nScore'),
                    ],
                  ),
                ],
              ),
            ),

            // ── Certificate QR Code ──────────────────────────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.greyLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.qr_code, size: 40, color: AppTheme.greyDark),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Verify passport', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        Text('Scan to view blockchain-verified credentials.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SDG Contributions
                  SectionHeader(
                    title: 'SDG Contributions',
                    icon: Icons.public,
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.8,
                    ),
                    itemCount: _sdgGoals.length,
                    itemBuilder: (context, index) {
                      final goal = _sdgGoals[index];
                      return _buildSdgCard(
                        goal['number'] as int,
                        goal['title'] as String,
                        goal['color'] as Color,
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Achievements Timeline
                  SectionHeader(
                    title: 'Achievements',
                    icon: Icons.timeline,
                  ),
                  _buildTimeline(),
                  const SizedBox(height: 20),

                  // Certificates
                  SectionHeader(
                    title: 'Certificates',
                    icon: Icons.verified,
                  ),
                  ...user.badges.map((badge) => _buildCertificateCard(badge, context)),
                  const SizedBox(height: 20),

                  // Download Certificate
                  CustomButton(
                    label: 'Download Impact Certificate',
                    icon: Icons.download,
                    onPressed: () {
                      // TODO: Generate PDF certificate using pdf/printing packages
                      AppUtils.showSuccess(context, 'Certificate download will start shortly!');
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Share on LinkedIn',
                    icon: Icons.share,
                    variant: ButtonVariant.outline,
                    onPressed: () {
                      AppUtils.showSuccess(context, 'Opening LinkedIn...');
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passportStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Colors.white60),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(height: 30, width: 1, color: Colors.white24);
  }

  Widget _buildSdgCard(int number, String title, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color.darken(0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final achievements = [
      ('First Task Completed', 'Medical support at Dharavi camp', '3 months ago', Icons.check_circle),
      ('10 Tasks Milestone', 'Reached 10 completed tasks', '2 months ago', Icons.military_tech),
      ('Community Hero Badge', 'Awarded for outstanding service', '1 month ago', Icons.star),
      ('100 Hours Volunteered', 'Achieved 100+ hours in service', '2 weeks ago', Icons.timer),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: achievements.asMap().entries.map((entry) {
          final i = entry.key;
          final a = entry.value;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(a.$4, size: 14, color: AppTheme.primaryGreen),
                  ),
                  if (i < achievements.length - 1)
                    Container(
                      height: 40,
                      width: 2,
                      color: AppTheme.greyLight,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.$1,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(a.$2, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      Text(a.$3, style: const TextStyle(fontSize: 11, color: AppTheme.greyMid)),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCertificateCard(String name, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.workspace_premium, color: AppTheme.primaryGreen, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const Text(
                  'Issued by Asha Foundation',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download_outlined, color: AppTheme.primaryGreen),
            onPressed: () {
              // TODO: Generate and download PDF certificate
              AppUtils.showSuccess(context, 'Downloading certificate...');
            },
          ),
        ],
      ),
    );
  }
}

// Color extension for darkening
extension ColorX on Color {
  Color darken([double amount = 0.1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

// SDG Goals data — kept local to avoid class conflicts
const List<Map<String, dynamic>> _sdgGoals = [
  {'number': 1,  'title': 'No Poverty',          'color': Color(0xFFE5243B)},
  {'number': 2,  'title': 'Zero Hunger',          'color': Color(0xFFDDA63A)},
  {'number': 3,  'title': 'Good Health',          'color': Color(0xFF4C9F38)},
  {'number': 4,  'title': 'Quality Education',    'color': Color(0xFFC5192D)},
  {'number': 11, 'title': 'Sustainable Cities',   'color': Color(0xFFFD9D24)},
  {'number': 13, 'title': 'Climate Action',       'color': Color(0xFF3F7E44)},
];
