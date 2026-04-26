// Model: UserModel
// User model used across auth, volunteer profiles, and assignments.
// Firestore Integration: Fetch user profile from 'users/{uid}' collection

enum UserRole { volunteer, ngoWorker, admin }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final double? latitude;
  final double? longitude;
  final UserRole role;
  final List<String> skills;
  final List<String> languages;
  final String availability;
  final int volunteerScore;
  final int tasksCompleted;
  final List<String> badges;
  final double hoursVolunteered;
  final int familiesHelped;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.latitude,
    this.longitude,
    required this.role,
    required this.skills,
    required this.languages,
    required this.availability,
    this.volunteerScore = 0,
    this.tasksCompleted = 0,
    this.badges = const [],
    this.hoursVolunteered = 0,
    this.familiesHelped = 0,
  });

  String get roleLabel {
    switch (role) {
      case UserRole.volunteer:
        return 'Volunteer';
      case UserRole.ngoWorker:
        return 'NGO Worker';
      case UserRole.admin:
        return 'Admin';
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      photoUrl: json['photoUrl'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.volunteer,
      ),
      skills: List<String>.from(json['skills'] ?? []),
      languages: List<String>.from(json['languages'] ?? []),
      availability: json['availability'] ?? 'Weekends',
      volunteerScore: json['volunteerScore'] ?? 0,
      tasksCompleted: json['tasksCompleted'] ?? 0,
      badges: List<String>.from(json['badges'] ?? []),
      hoursVolunteered: (json['hoursVolunteered'] ?? 0).toDouble(),
      familiesHelped: json['familiesHelped'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'latitude': latitude,
    'longitude': longitude,
    'role': role.name,
    'skills': skills,
    'languages': languages,
    'availability': availability,
    'volunteerScore': volunteerScore,
    'tasksCompleted': tasksCompleted,
    'badges': badges,
    'hoursVolunteered': hoursVolunteered,
    'familiesHelped': familiesHelped,
  };

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    double? latitude,
    double? longitude,
    UserRole? role,
    List<String>? skills,
    List<String>? languages,
    String? availability,
    int? volunteerScore,
    int? tasksCompleted,
    List<String>? badges,
    double? hoursVolunteered,
    int? familiesHelped,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      role: role ?? this.role,
      skills: skills ?? this.skills,
      languages: languages ?? this.languages,
      availability: availability ?? this.availability,
      volunteerScore: volunteerScore ?? this.volunteerScore,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
      badges: badges ?? this.badges,
      hoursVolunteered: hoursVolunteered ?? this.hoursVolunteered,
      familiesHelped: familiesHelped ?? this.familiesHelped,
    );
  }
}
