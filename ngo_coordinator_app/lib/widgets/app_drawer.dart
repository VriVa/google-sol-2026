import 'package:flutter/material.dart';
import '../core/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.offWhite,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryGreenDark, AppTheme.primaryGreenLight],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  backgroundColor: AppTheme.white,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AuthService().currentUser?.name ?? 'Admin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Administrator',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          _drawerItem(
            context,
            'Dashboard',
            Icons.dashboard,
            AppRoutes.adminDashboard,
          ),
          _drawerItem(
            context,
            'Volunteer Management',
            Icons.people_outline,
            AppRoutes.volunteerManagement,
          ),
          _drawerItem(
            context,
            'Branch Management',
            Icons.business_outlined,
            AppRoutes.branchManagement,
          ),
          _drawerItem(
            context,
            'Resource Inventory',
            Icons.inventory_2_outlined,
            AppRoutes.resourceInventory,
          ),
          _drawerItem(
            context,
            'Leaderboard',
            Icons.emoji_events_outlined,
            AppRoutes.leaderboard,
          ),
          _drawerItem(
            context,
            'SDG Tracker',
            Icons.public,
            AppRoutes.sdgTracker,
          ),
          _drawerItem(
            context,
            'Activity Timeline',
            Icons.timeline,
            AppRoutes.activityTimeline,
          ),
          const Divider(),
          _drawerItem(
            context,
            'Settings',
            Icons.settings_outlined,
            AppRoutes.settings,
          ),
          _drawerItem(
            context,
            'Help & FAQ',
            Icons.help_outline,
            AppRoutes.faqHelp,
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryGreen),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
      onTap: () {
        Navigator.pop(context); // close drawer
        if (ModalRoute.of(context)?.settings.name != route) {
          Navigator.pushNamed(context, route);
        }
      },
    );
  }
}
