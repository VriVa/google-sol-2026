// App Constants and Utility Functions

import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';

class AppRouteConstants {
  // Navigation indices
  static const int homeIndex = 0;
  static const int reportsIndex = 1;
  static const int mapIndex = 2;
  static const int tasksIndex = 3;
  static const int profileIndex = 4;

  // SDG Goals relevant to NGO work
  static const List<Map<String, dynamic>> sdgGoals = [
    {'number': 1, 'title': 'No Poverty', 'color': Color(0xFFE5243B)},
    {'number': 2, 'title': 'Zero Hunger', 'color': Color(0xFFDDA63A)},
    {'number': 3, 'title': 'Good Health', 'color': Color(0xFF4C9F38)},
    {'number': 4, 'title': 'Quality Education', 'color': Color(0xFFC5192D)},
    {'number': 11, 'title': 'Sustainable Cities', 'color': Color(0xFFFD9D24)},
    {'number': 13, 'title': 'Climate Action', 'color': Color(0xFF3F7E44)},
  ];

  // Report category icons
  static const Map<String, IconData> categoryIcons = {
    'Food': Icons.restaurant,
    'Medical': Icons.local_hospital,
    'Flood Relief': Icons.water,
    'Education': Icons.school,
    'Shelter': Icons.home,
  };
}

class AppUtils {
  /// Format DateTime to relative time (e.g., "2 hours ago")
  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  /// Get urgency color for UI display
  static Color getUrgencyColor(UrgencyLevel urgency) {
    switch (urgency) {
      case UrgencyLevel.critical:
        return AppTheme.urgencyCritical;
      case UrgencyLevel.high:
        return AppTheme.urgencyHigh;
      case UrgencyLevel.medium:
        return AppTheme.urgencyMedium;
      case UrgencyLevel.low:
        return AppTheme.urgencyLow;
    }
  }

  /// Get urgency background color (lighter tint)
  static Color getUrgencyBgColor(UrgencyLevel urgency) {
    return getUrgencyColor(urgency).withOpacity(0.1);
  }

  /// Get category icon
  static IconData getCategoryIcon(ReportCategory category) {
    switch (category) {
      case ReportCategory.food:
        return Icons.restaurant;
      case ReportCategory.medical:
        return Icons.local_hospital;
      case ReportCategory.floodRelief:
        return Icons.water;
      case ReportCategory.education:
        return Icons.school;
      case ReportCategory.shelter:
        return Icons.home;
    }
  }

  /// Navigate with slide animation
  static Route slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  /// Show success snackbar
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  /// Show error snackbar
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.urgencyCritical,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
