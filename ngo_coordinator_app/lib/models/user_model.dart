// Model: UserModel
// Firebase Auth Integration: Replace dummy data with FirebaseAuth.currentUser
// Firestore Integration: Fetch user profile from 'users/{uid}' collection

enum UserRole { volunteer, ngoWorker, admin }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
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

  UserModel copyWith({String? name, String? email, UserRole? role}) {
    return UserModel(
      id: id, name: name ?? this.name, email: email ?? this.email,
      photoUrl: photoUrl, role: role ?? this.role,
      skills: skills, languages: languages, availability: availability,
      volunteerScore: volunteerScore, tasksCompleted: tasksCompleted,
      badges: badges, hoursVolunteered: hoursVolunteered, familiesHelped: familiesHelped,
    );
  }
}

// Dummy Users for prototyping
final List<UserModel> dummyVolunteers = [
  const UserModel(
    id: 'v1',
    name: 'Priya Sharma',
    email: 'priya@example.com',
    role: UserRole.volunteer,
    skills: ['First Aid', 'Teaching', 'Cooking'],
    languages: ['Hindi', 'English', 'Marathi'],
    availability: 'Weekends',
    volunteerScore: 850,
    tasksCompleted: 23,
    badges: ['First Responder', 'Community Hero', 'Top Volunteer'],
    hoursVolunteered: 120,
    familiesHelped: 45,
  ),
  const UserModel(
    id: 'v2',
    name: 'Rahul Verma',
    email: 'rahul@example.com',
    role: UserRole.volunteer,
    skills: ['Medical', 'Driving', 'Logistics'],
    languages: ['Hindi', 'English'],
    availability: 'Full Time',
    volunteerScore: 720,
    tasksCompleted: 18,
    badges: ['Medical Expert', 'Logistics Star'],
    hoursVolunteered: 95,
    familiesHelped: 32,
  ),
  const UserModel(
    id: 'v3',
    name: 'Ayesha Khan',
    email: 'ayesha@example.com',
    role: UserRole.volunteer,
    skills: ['Counseling', 'Teaching', 'Sign Language'],
    languages: ['Urdu', 'Hindi', 'English'],
    availability: 'Mornings',
    volunteerScore: 680,
    tasksCompleted: 15,
    badges: ['Community Educator'],
    hoursVolunteered: 78,
    familiesHelped: 28,
  ),
];

final UserModel dummyCurrentUser = dummyVolunteers[0];
