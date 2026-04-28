import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../screens/home_dashboard_screen.dart';
import '../screens/ngo_admin_dashboard_screen.dart';
import '../screens/ngo_worker_dashboard_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/sdg_tracker_screen.dart';
import '../screens/resource_inventory_screen.dart';
import '../screens/branch_management_screen.dart';
import '../screens/volunteer_management_screen.dart';
import '../screens/activity_timeline_screen.dart';
import '../screens/faq_help_screen.dart';
import '../screens/route_history_screen.dart';
import '../screens/app_search_screen.dart';
import '../screens/sync_history_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String homeDashboard = '/home';
  static const String workerDashboard = '/worker_home';
  static const String adminDashboard = '/admin_home';
  static const String onboarding = '/onboarding';
  static const String settings = '/settings';
  static const String editProfile = '/edit_profile';
  static const String leaderboard = '/leaderboard';
  static const String sdgTracker = '/sdg_tracker';
  static const String resourceInventory = '/resource_inventory';
  static const String branchManagement = '/branch_management';
  static const String volunteerManagement = '/volunteer_management';
  static const String activityTimeline = '/activity_timeline';
  static const String faqHelp = '/faq_help';
  static const String routeHistory = '/route_history';
  static const String appSearch = '/app_search';
  static const String syncHistory = '/sync_history';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      homeDashboard: (context) => const HomeDashboardScreen(),
      workerDashboard: (context) => const NgoWorkerDashboardScreen(),
      adminDashboard: (context) => const NgoAdminDashboardScreen(),
      onboarding: (context) => const OnboardingScreen(),
      settings: (context) => const SettingsScreen(),
      editProfile: (context) => const EditProfileScreen(),
      leaderboard: (context) => const LeaderboardScreen(),
      sdgTracker: (context) => const SdgTrackerScreen(),
      resourceInventory: (context) => const ResourceInventoryScreen(),
      branchManagement: (context) => const BranchManagementScreen(),
      volunteerManagement: (context) => const VolunteerManagementScreen(),
      activityTimeline: (context) => const ActivityTimelineScreen(),
      faqHelp: (context) => const FaqHelpScreen(),
      routeHistory: (context) => const RouteHistoryScreen(),
      appSearch: (context) => const AppSearchScreen(),
      syncHistory: (context) => const SyncHistoryScreen(),
    };
  }
}
