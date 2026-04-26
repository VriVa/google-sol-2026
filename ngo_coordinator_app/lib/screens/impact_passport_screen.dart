// Impact Passport Screen
// Firebase Integration: Fetch impact data from Firestore
// Certificate Generation: Use PDF library to generate certificates
// SDG tracking: Map volunteer activities to UN Sustainable Development Goals

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';

class ImpactPassportScreen extends StatelessWidget {
  const ImpactPassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AppState().currentUser;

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
            onPressed: () =>
                AppUtils.showSuccess(context, 'Sharing impact passport...'),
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
                          user?.name.substring(0, 1) ?? 'U',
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
                              user?.name ?? 'Volunteer',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              user?.email ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.workspace_premium,
                        color: Color(0xFFFFEB3B),
                        size: 40,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _passportStat(
                        '${user?.tasksCompleted ?? 0}',
                        'Tasks\nCompleted',
                      ),
                      _divider(),
                      _passportStat(
                        '${(user?.hoursVolunteered ?? 0).toInt()}h',
                        'Hours\nVolunteered',
                      ),
                      _divider(),
                      _passportStat(
                        '${user?.familiesHelped ?? 0}',
                        'Families\nHelped',
                      ),
                      _divider(),
                      _passportStat(
                        '${user?.volunteerScore ?? 0}',
                        'Impact\nScore',
                      ),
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
                    child: const Icon(
                      Icons.qr_code,
                      size: 40,
                      color: AppTheme.greyDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verify passport',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Scan to view blockchain-verified credentials.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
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
                  SectionHeader(title: 'SDG Contributions', icon: Icons.public),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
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
                  SectionHeader(title: 'Achievements', icon: Icons.timeline),
                  _buildTimeline(),
                  const SizedBox(height: 20),

                  // Certificates
                  SectionHeader(title: 'Certificates', icon: Icons.verified),
                  ...(user?.badges ?? const <String>[]).map(
                    (badge) => _buildCertificateCard(badge, context),
                  ),
                  const SizedBox(height: 20),

                  // Download Certificate
                  CustomButton(
                    label: 'Download Impact Certificate',
                    icon: Icons.download,
                    onPressed: () async {
                      final file = await _generateImpactCertificate(user);
                      if (!context.mounted) return;
                      if (file == null) {
                        AppUtils.showError(
                          context,
                          'Failed to generate certificate. Please try again.',
                        );
                        return;
                      }
                      AppUtils.showSuccess(
                        context,
                        'Certificate generated at ${file.path.split(Platform.pathSeparator).last}',
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    label: 'Share on LinkedIn',
                    icon: Icons.share,
                    variant: ButtonVariant.outline,
                    onPressed: () async {
                      final file = await _generateImpactCertificate(user);
                      if (!context.mounted) return;
                      if (file == null) {
                        AppUtils.showError(
                          context,
                          'Unable to generate shareable certificate.',
                        );
                        return;
                      }
                      await SharePlus.instance.share(
                        ShareParams(
                          files: [XFile(file.path)],
                          text: 'My volunteer impact certificate',
                          subject: 'Volunteer Impact Certificate',
                        ),
                      );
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
      (
        'First Task Completed',
        'Medical support at Dharavi camp',
        '3 months ago',
        Icons.check_circle,
      ),
      (
        '10 Tasks Milestone',
        'Reached 10 completed tasks',
        '2 months ago',
        Icons.military_tech,
      ),
      (
        'Community Hero Badge',
        'Awarded for outstanding service',
        '1 month ago',
        Icons.star,
      ),
      (
        '100 Hours Volunteered',
        'Achieved 100+ hours in service',
        '2 weeks ago',
        Icons.timer,
      ),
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
                    Container(height: 40, width: 2, color: AppTheme.greyLight),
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
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        a.$2,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        a.$3,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.greyMid,
                        ),
                      ),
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
            child: const Icon(
              Icons.workspace_premium,
              color: AppTheme.primaryGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Issued to ${AppState().currentUser?.name ?? 'Volunteer'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.download_outlined,
              color: AppTheme.primaryGreen,
            ),
            onPressed: () async {
              final file = await _generateBadgeCertificate(
                user: AppState().currentUser,
                badgeName: name,
              );
              if (!context.mounted) return;
              if (file == null) {
                AppUtils.showError(context, 'Could not generate certificate.');
                return;
              }
              await SharePlus.instance.share(
                ShareParams(
                  files: [XFile(file.path)],
                  text: '$name certificate',
                  subject: '$name Certificate',
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<File?> _generateImpactCertificate(UserModel? user) {
    return _buildCertificatePdf(
      user: user,
      title: 'Volunteer Impact Certificate',
      subtitle: 'Recognition of meaningful social impact and service',
      badgeName: null,
    );
  }

  Future<File?> _generateBadgeCertificate({
    required UserModel? user,
    required String badgeName,
  }) {
    return _buildCertificatePdf(
      user: user,
      title: 'Volunteer Achievement Certificate',
      subtitle: 'Awarded for the achievement: $badgeName',
      badgeName: badgeName,
    );
  }

  Future<File?> _buildCertificatePdf({
    required UserModel? user,
    required String title,
    required String subtitle,
    required String? badgeName,
  }) async {
    try {
      final doc = pw.Document();
      final volunteerName = user?.name ?? 'Volunteer';
      final tasks = user?.tasksCompleted ?? 0;
      final hours = user?.hoursVolunteered ?? 0;
      final families = user?.familiesHelped ?? 0;
      final score = user?.volunteerScore ?? 0;

      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.green800, width: 3),
              ),
              padding: const pw.EdgeInsets.all(28),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Text(
                    title,
                    style: pw.TextStyle(
                      fontSize: 30,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green900,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 14),
                  pw.Text(
                    subtitle,
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey700,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 36),
                  pw.Text(
                    'Presented to',
                    style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    volunteerName,
                    style: pw.TextStyle(
                      fontSize: 34,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green800,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    'For dedicated volunteer service and measurable community contribution.',
                    textAlign: pw.TextAlign.center,
                  ),
                  pw.SizedBox(height: 26),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
                    children: [
                      _pdfMetric('$tasks', 'Tasks Completed'),
                      _pdfMetric('${hours.toInt()}h', 'Hours Volunteered'),
                      _pdfMetric('$families', 'Families Helped'),
                      _pdfMetric('$score', 'Impact Score'),
                    ],
                  ),
                  if (badgeName != null) ...[
                    pw.SizedBox(height: 26),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.green50,
                        borderRadius: const pw.BorderRadius.all(
                          pw.Radius.circular(8),
                        ),
                      ),
                      child: pw.Text(
                        'Achievement: $badgeName',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                    ),
                  ],
                  pw.Spacer(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Date: ${DateTime.now().toIso8601String().split('T').first}',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                      pw.Text(
                        'NGO Coordinator App',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      final directory = await getTemporaryDirectory();
      final safeName = volunteerName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
      final suffix = badgeName == null
          ? 'impact'
          : badgeName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_').toLowerCase();
      final file = File(
        '${directory.path}${Platform.pathSeparator}${safeName}_$suffix_certificate.pdf',
      );
      await file.writeAsBytes(await doc.save(), flush: true);
      return file;
    } catch (_) {
      return null;
    }
  }

  pw.Widget _pdfMetric(String value, String label) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.green800,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
      ],
    );
  }
}

// Color extension for darkening
extension ColorX on Color {
  Color darken([double amount = 0.1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }
}

// SDG Goals data — kept local to avoid class conflicts
const List<Map<String, dynamic>> _sdgGoals = [
  {'number': 1, 'title': 'No Poverty', 'color': Color(0xFFE5243B)},
  {'number': 2, 'title': 'Zero Hunger', 'color': Color(0xFFDDA63A)},
  {'number': 3, 'title': 'Good Health', 'color': Color(0xFF4C9F38)},
  {'number': 4, 'title': 'Quality Education', 'color': Color(0xFFC5192D)},
  {'number': 11, 'title': 'Sustainable Cities', 'color': Color(0xFFFD9D24)},
  {'number': 13, 'title': 'Climate Action', 'color': Color(0xFF3F7E44)},
];
