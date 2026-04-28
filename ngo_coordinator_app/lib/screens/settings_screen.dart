import 'package:flutter/material.dart';
import '../core/app_routes.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with AppStateConsumer<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English';

  final List<String> _languages = [
    'English',
    'Hindi',
    'Marathi',
    'Gujarati',
    'Tamil',
  ];

  void _confirmLogout() {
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
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.greyDark),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService().logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.urgencyCritical,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = AppState().darkModeEnabled;
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Basic Settings
          _buildSettingsSection('Preferences', [
            SwitchListTile(
              title: const Text(
                'Dark Mode',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Toggle dark theme',
                style: TextStyle(fontSize: 12),
              ),
              secondary: const Icon(
                Icons.dark_mode_outlined,
                color: AppTheme.primaryGreen,
              ),
              value: darkMode,
              activeColor: AppTheme.primaryGreen,
              onChanged: (val) => AppState().setDarkMode(val),
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text(
                'Push Notifications',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Alerts and task updates',
                style: TextStyle(fontSize: 12),
              ),
              secondary: const Icon(
                Icons.notifications_active_outlined,
                color: AppTheme.primaryGreen,
              ),
              value: _notificationsEnabled,
              activeColor: AppTheme.primaryGreen,
              onChanged: (val) => setState(() => _notificationsEnabled = val),
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text(
                'Language',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _selectedLanguage,
                style: const TextStyle(fontSize: 12),
              ),
              leading: const Icon(Icons.language, color: AppTheme.primaryGreen),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLanguagePicker(),
            ),
          ]),

          const SizedBox(height: 20),

          // Connectivity & Sync
          ListenableBuilder(
            listenable: SyncService(),
            builder: (context, _) {
              final isOffline = SyncService().isOfflineMode;
              return _buildSettingsSection('Data & Sync', [
                SwitchListTile(
                  title: const Text(
                    'Simulate Offline Mode',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Turn off network sync locally',
                    style: TextStyle(fontSize: 12),
                  ),
                  secondary: Icon(
                    isOffline ? Icons.wifi_off : Icons.wifi,
                    color: isOffline
                        ? AppTheme.urgencyCritical
                        : AppTheme.primaryGreen,
                  ),
                  value: isOffline,
                  activeColor: AppTheme.urgencyCritical,
                  onChanged: (val) {
                    SyncService().setOfflineMode(val);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text(
                    'Sync History Queue',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${SyncService().pendingCount} Pending Items',
                    style: const TextStyle(fontSize: 12),
                  ),
                  leading: const Icon(Icons.sync, color: AppTheme.primaryGreen),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.syncHistory),
                ),
              ]);
            },
          ),

          const SizedBox(height: 20),

          // NGO Settings
          _buildSettingsSection('NGO Region', [
            ListTile(
              title: const Text(
                'Preferred NGO Branch',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                AppState().branches
                    .firstWhere(
                      (b) => b.id == AppState().selectedBranchId,
                      orElse: () => AppState().branches.first,
                    )
                    .name,
                style: const TextStyle(fontSize: 12),
              ),
              leading: const Icon(
                Icons.business_outlined,
                color: AppTheme.primaryGreen,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Route to branch selector or show bottom sheet
                Navigator.pushNamed(
                  context,
                  AppRoutes.branchManagement,
                ); // reusing admin view or a dedicated selector
              },
            ),
          ]),

          const SizedBox(height: 20),

          // App Info
          _buildSettingsSection('About', [
            ListTile(
              title: const Text(
                'About App',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              leading: const Icon(Icons.info_outline, color: AppTheme.greyDark),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showInfoDialog(
                title: 'About App',
                body:
                    'This is a local NGO coordinator demo app. Tasks, reports, volunteers, and branches are all simulated locally so the product feels real while staying self-contained.',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text(
                'Privacy Policy',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              leading: const Icon(
                Icons.privacy_tip_outlined,
                color: AppTheme.greyDark,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showInfoDialog(
                title: 'Privacy Policy',
                body:
                    'No backend data leaves this device in demo mode. Profile, task, and report changes are temporary local state only.',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text(
                'Terms & Conditions',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              leading: const Icon(
                Icons.description_outlined,
                color: AppTheme.greyDark,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showInfoDialog(
                title: 'Terms & Conditions',
                body:
                    'Demo content is for presentation only. Task assignments, announcements, and reports are example workflows to demonstrate the app experience.',
              ),
            ),
            const Divider(height: 1),
            ListTile(
              title: const Text(
                'Contact Support',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              leading: const Icon(
                Icons.support_agent,
                color: AppTheme.greyDark,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.faqHelp),
            ),
          ]),

          const SizedBox(height: 30),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomButton(
              label: 'Log Out',
              icon: Icons.logout,
              onPressed: _confirmLogout,
              // Use a variant or manual color if needed. Let's just wrap it.
            ),
          ),
          const SizedBox(height: 40),

          const Center(
            child: Text(
              'Version 1.0.0(1)',
              style: TextStyle(color: AppTheme.greyMid, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryGreen,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  void _showLanguagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ..._languages.map(
                (lang) => ListTile(
                  title: Text(
                    lang,
                    style: TextStyle(
                      fontWeight: _selectedLanguage == lang
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  trailing: _selectedLanguage == lang
                      ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                      : null,
                  onTap: () {
                    setState(() => _selectedLanguage = lang);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showInfoDialog({required String title, required String body}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(body, style: const TextStyle(color: AppTheme.textSecondary, height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
