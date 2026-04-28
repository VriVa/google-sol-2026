// SDG Model - UN Sustainable Development Goals mapping

enum SDGGoal {
  sdg1, // No Poverty
  sdg2, // Zero Hunger
  sdg3, // Good Health and Well-Being
  sdg4, // Quality Education
  sdg5, // Gender Equality
  sdg10, // Reduced Inequalities
  sdg11, // Sustainable Cities and Communities
  sdg13, // Climate Action
  sdg17, // Partnerships for the Goals
}

class SDGMapping {
  final SDGGoal goal;
  final String title;
  final String description;
  final String icon;
  final String color;
  final int tasksCompleted;
  final double hoursContributed;
  final List<String> relatedCategories;

  const SDGMapping({
    required this.goal,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.tasksCompleted,
    required this.hoursContributed,
    required this.relatedCategories,
  });

  static String getTitle(SDGGoal goal) => switch (goal) {
    SDGGoal.sdg1 => 'No Poverty',
    SDGGoal.sdg2 => 'Zero Hunger',
    SDGGoal.sdg3 => 'Good Health and Well-Being',
    SDGGoal.sdg4 => 'Quality Education',
    SDGGoal.sdg5 => 'Gender Equality',
    SDGGoal.sdg10 => 'Reduced Inequalities',
    SDGGoal.sdg11 => 'Sustainable Cities and Communities',
    SDGGoal.sdg13 => 'Climate Action',
    SDGGoal.sdg17 => 'Partnerships for the Goals',
  };

  static String getIcon(SDGGoal goal) => switch (goal) {
    SDGGoal.sdg1 => '💰',
    SDGGoal.sdg2 => '🍎',
    SDGGoal.sdg3 => '🏥',
    SDGGoal.sdg4 => '📚',
    SDGGoal.sdg5 => '👩',
    SDGGoal.sdg10 => '🤝',
    SDGGoal.sdg11 => '🏙️',
    SDGGoal.sdg13 => '🌍',
    SDGGoal.sdg17 => '🌐',
  };

  static String getColor(SDGGoal goal) => switch (goal) {
    SDGGoal.sdg1 => '#E5243B',
    SDGGoal.sdg2 => '#DDA63B',
    SDGGoal.sdg3 => '#4C9F38',
    SDGGoal.sdg4 => '#C6192B',
    SDGGoal.sdg5 => '#FF3A21',
    SDGGoal.sdg10 => '#DD1C3B',
    SDGGoal.sdg11 => '#FD6925',
    SDGGoal.sdg13 => '#407D52',
    SDGGoal.sdg17 => '#162C50',
  };

  static List<String> getCategoryMappings(SDGGoal goal) => switch (goal) {
    SDGGoal.sdg1 => ['Food', 'Shelter'],
    SDGGoal.sdg2 => ['Food'],
    SDGGoal.sdg3 => ['Medical'],
    SDGGoal.sdg4 => ['Education'],
    SDGGoal.sdg5 => ['Food', 'Education', 'Medical'],
    SDGGoal.sdg10 => ['Food', 'Shelter', 'Education'],
    SDGGoal.sdg11 => ['Food', 'Medical', 'Shelter', 'Education'],
    SDGGoal.sdg13 => ['Environment', 'Community'],
    SDGGoal.sdg17 => ['Community', 'Coordination'],
  };

  static SDGMapping create(SDGGoal goal) => SDGMapping(
    goal: goal,
    title: getTitle(goal),
    description: 'Contributing to ${getTitle(goal)} through volunteer work',
    icon: getIcon(goal),
    color: getColor(goal),
    tasksCompleted: 0,
    hoursContributed: 0.0,
    relatedCategories: getCategoryMappings(goal),
  );

  SDGMapping copyWith({int? tasksCompleted, double? hoursContributed}) =>
      SDGMapping(
        goal: goal,
        title: title,
        description: description,
        icon: icon,
        color: color,
        tasksCompleted: tasksCompleted ?? this.tasksCompleted,
        hoursContributed: hoursContributed ?? this.hoursContributed,
        relatedCategories: relatedCategories,
      );

  Map<String, dynamic> toJson() => {
    'goal': goal.name,
    'title': title,
    'description': description,
    'icon': icon,
    'color': color,
    'tasksCompleted': tasksCompleted,
    'hoursContributed': hoursContributed,
    'relatedCategories': relatedCategories,
  };

  factory SDGMapping.fromJson(Map<String, dynamic> json) => SDGMapping(
    goal: SDGGoal.values.firstWhere(
      (g) => g.name == json['goal'],
      orElse: () => SDGGoal.sdg11,
    ),
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    icon: json['icon'] ?? '🎯',
    color: json['color'] ?? '#000000',
    tasksCompleted: json['tasksCompleted'] ?? 0,
    hoursContributed: (json['hoursContributed'] ?? 0).toDouble(),
    relatedCategories: List<String>.from(json['relatedCategories'] ?? []),
  );
}
