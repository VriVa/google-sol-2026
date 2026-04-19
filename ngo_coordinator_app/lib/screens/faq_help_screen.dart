import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class FaqHelpScreen extends StatelessWidget {
  const FaqHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(title: const Text('Help & FAQ'), backgroundColor: AppTheme.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: AppTheme.primaryGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Icon(Icons.support_agent, color: AppTheme.primaryGreen, size: 48),
                const SizedBox(height: 16),
                const Text('Need further assistance?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 8),
                const Text('Our support team is active 24/7.', style: TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                CustomButton(label: 'Contact Support', onPressed: () {}),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _faqTile('How to report an issue?', 'Go to the Home Dashboard and tap "Report Need". Fill in the location and details.'),
          _faqTile('How do I accept tasks?', 'Navigate to the "Tasks" tab, select an open task, and tap "Accept".'),
          _faqTile('How to complete a task?', 'Once accepted, open the task and tap "Mark as Completed". Ensure you upload any requested proof.'),
          _faqTile('How to manage my profile?', 'Go to Settings > Edit Profile to update your skills, availability, and languages.'),
          const SizedBox(height: 24),
          const Text('Troubleshooting', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _faqTile('App is completely frozen', 'Force close the app from your device settings and reopen it. Check your internet connection.'),
          _faqTile('Location is not updating', 'Ensure location permissions are granted in your phone settings.'),
        ],
      ),
    );
  }

  Widget _faqTile(String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: AppTheme.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: ExpansionTile(
        title: Text(q, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        iconColor: AppTheme.primaryGreen,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [Text(a, style: const TextStyle(color: AppTheme.textSecondary, height: 1.5, fontSize: 13))],
      ),
    );
  }
}
