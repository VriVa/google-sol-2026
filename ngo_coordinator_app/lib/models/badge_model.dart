// Badge Model - Gamification system
enum BadgeType {
  firstTask, // Complete first task
  speedDemon, // Complete 5 tasks in a week
  skillMaster, // Complete 10 tasks of same type
  teamPlayer, // Help on 3+ team tasks
  allStar, // 5-star rating from 10+ tasks
  healthHelper, // Complete 5 medical tasks
  foodHero, // Complete 5 food distribution tasks
  educationChampion, // Complete 5 education tasks
  shelterSupport, // Complete 5 shelter tasks
  disasterResponder, // Complete 3 tasks in one week
  volunteerOfMonth, // Top volunteer for the month
  ambassador, // Refer 5 new volunteers
  dedicated, // 100+ hours volunteered
  mentor, // Train another volunteer
}

class VolunteerBadge {
  final BadgeType type;
  final String title;
  final String description;
  final String icon;
  final DateTime? earnedAt;
  final bool isLocked;

  const VolunteerBadge({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    this.earnedAt,
    this.isLocked = true,
  });

  static String getIcon(BadgeType type) => switch (type) {
    BadgeType.firstTask => '🎯',
    BadgeType.speedDemon => '⚡',
    BadgeType.skillMaster => '🏆',
    BadgeType.teamPlayer => '🤝',
    BadgeType.allStar => '⭐',
    BadgeType.healthHelper => '🏥',
    BadgeType.foodHero => '🍕',
    BadgeType.educationChampion => '📚',
    BadgeType.shelterSupport => '🏠',
    BadgeType.disasterResponder => '🚨',
    BadgeType.volunteerOfMonth => '👑',
    BadgeType.ambassador => '🌟',
    BadgeType.dedicated => '💪',
    BadgeType.mentor => '👨‍🏫',
  };

  static String getTitle(BadgeType type) => switch (type) {
    BadgeType.firstTask => 'First Step',
    BadgeType.speedDemon => 'Speed Demon',
    BadgeType.skillMaster => 'Skill Master',
    BadgeType.teamPlayer => 'Team Player',
    BadgeType.allStar => 'All Star',
    BadgeType.healthHelper => 'Health Helper',
    BadgeType.foodHero => 'Food Hero',
    BadgeType.educationChampion => 'Education Champion',
    BadgeType.shelterSupport => 'Shelter Support',
    BadgeType.disasterResponder => 'Disaster Responder',
    BadgeType.volunteerOfMonth => 'Volunteer of Month',
    BadgeType.ambassador => 'Ambassador',
    BadgeType.dedicated => 'Dedicated',
    BadgeType.mentor => 'Mentor',
  };

  static String getDescription(BadgeType type) => switch (type) {
    BadgeType.firstTask => 'Completed your first volunteer task',
    BadgeType.speedDemon => 'Completed 5 tasks in a single week',
    BadgeType.skillMaster => 'Completed 10 tasks of the same category',
    BadgeType.teamPlayer => 'Helped on 3 or more team-based tasks',
    BadgeType.allStar => 'Received 5-star rating from 10+ tasks',
    BadgeType.healthHelper => 'Completed 5 medical/health tasks',
    BadgeType.foodHero => 'Completed 5 food distribution tasks',
    BadgeType.educationChampion => 'Completed 5 education support tasks',
    BadgeType.shelterSupport => 'Completed 5 shelter-related tasks',
    BadgeType.disasterResponder =>
      'Completed 3 tasks in 1 week (emergency mode)',
    BadgeType.volunteerOfMonth => 'Top performer this month',
    BadgeType.ambassador => 'Referred 5 new volunteers to the platform',
    BadgeType.dedicated => 'Volunteered for 100+ cumulative hours',
    BadgeType.mentor => 'Trained and mentored another volunteer',
  };

  VolunteerBadge copyWith({DateTime? earnedAt, bool? isLocked}) =>
      VolunteerBadge(
        type: type,
        title: title,
        description: description,
        icon: icon,
        earnedAt: earnedAt ?? this.earnedAt,
        isLocked: isLocked ?? this.isLocked,
      );

  factory VolunteerBadge.fromType(BadgeType type) => VolunteerBadge(
    type: type,
    title: getTitle(type),
    description: getDescription(type),
    icon: getIcon(type),
    isLocked: true,
  );

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'title': title,
    'description': description,
    'icon': icon,
    'earnedAt': earnedAt?.toIso8601String(),
    'isLocked': isLocked,
  };

  factory VolunteerBadge.fromJson(Map<String, dynamic> json) => VolunteerBadge(
    type: BadgeType.values.firstWhere(
      (t) => t.name == json['type'],
      orElse: () => BadgeType.firstTask,
    ),
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    icon: json['icon'] ?? '🎯',
    earnedAt: json['earnedAt'] != null
        ? DateTime.tryParse(json['earnedAt'])
        : null,
    isLocked: json['isLocked'] ?? true,
  );
}
