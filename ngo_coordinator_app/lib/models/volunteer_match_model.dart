// Volunteer Matching Score Model
import 'user_model.dart';
import 'task_model.dart';

class VolunteerMatchScore {
  final UserModel volunteer;
  final double totalScore; // 0-100
  final double skillScore; // Skill match
  final double availabilityScore; // Time availability
  final double distanceScore; // Geographic proximity
  final double urgencyScore; // Task urgency preference
  final double ratingScore; // Volunteer's rating/history
  final String matchReason;

  const VolunteerMatchScore({
    required this.volunteer,
    required this.totalScore,
    required this.skillScore,
    required this.availabilityScore,
    required this.distanceScore,
    required this.urgencyScore,
    required this.ratingScore,
    required this.matchReason,
  });

  String get matchQuality {
    if (totalScore >= 85) return 'Excellent Match';
    if (totalScore >= 70) return 'Good Match';
    if (totalScore >= 50) return 'Moderate Match';
    return 'Low Match';
  }
}

class HeatmapDataPoint {
  final double latitude;
  final double longitude;
  final String location;
  final int taskCount;
  final int reportCount;
  final String urgencyLevel; // critical, high, medium, low
  final String category;
  final DateTime timestamp;

  const HeatmapDataPoint({
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.taskCount,
    required this.reportCount,
    required this.urgencyLevel,
    required this.category,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'location': location,
    'taskCount': taskCount,
    'reportCount': reportCount,
    'urgencyLevel': urgencyLevel,
    'category': category,
    'timestamp': timestamp.toIso8601String(),
  };
}

class VolunteerImpact {
  final String volunteerId;
  final String volunteerName;
  final int tasksCompleted;
  final double hoursVolunteered;
  final int familiesHelped;
  final int peopleReached;
  final double averageRating;
  final int commendations;
  final List<String> skillsUsed;
  final Map<String, int> tasksByCategory;
  final Map<String, int> tasksBySDG;

  const VolunteerImpact({
    required this.volunteerId,
    required this.volunteerName,
    required this.tasksCompleted,
    required this.hoursVolunteered,
    required this.familiesHelped,
    required this.peopleReached,
    required this.averageRating,
    required this.commendations,
    required this.skillsUsed,
    required this.tasksByCategory,
    required this.tasksBySDG,
  });

  String get impactSummary =>
      'Helped $familiesHelped families, '
      'reached $peopleReached people in $tasksCompleted tasks';

  Map<String, dynamic> toJson() => {
    'volunteerId': volunteerId,
    'volunteerName': volunteerName,
    'tasksCompleted': tasksCompleted,
    'hoursVolunteered': hoursVolunteered,
    'familiesHelped': familiesHelped,
    'peopleReached': peopleReached,
    'averageRating': averageRating,
    'commendations': commendations,
    'skillsUsed': skillsUsed,
    'tasksByCategory': tasksByCategory,
    'tasksBySDG': tasksBySDG,
  };

  factory VolunteerImpact.fromJson(Map<String, dynamic> json) =>
      VolunteerImpact(
        volunteerId: json['volunteerId'] ?? '',
        volunteerName: json['volunteerName'] ?? 'Unknown',
        tasksCompleted: json['tasksCompleted'] ?? 0,
        hoursVolunteered: (json['hoursVolunteered'] ?? 0).toDouble(),
        familiesHelped: json['familiesHelped'] ?? 0,
        peopleReached: json['peopleReached'] ?? 0,
        averageRating: (json['averageRating'] ?? 0).toDouble(),
        commendations: json['commendations'] ?? 0,
        skillsUsed: List<String>.from(json['skillsUsed'] ?? []),
        tasksByCategory: Map<String, int>.from(json['tasksByCategory'] ?? {}),
        tasksBySDG: Map<String, int>.from(json['tasksBySDG'] ?? {}),
      );
}
