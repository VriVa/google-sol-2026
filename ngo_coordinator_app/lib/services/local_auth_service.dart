import '../models/user_model.dart';

/// Local in-memory authentication (no Firebase)
class LocalAuthService {
  static final LocalAuthService _instance = LocalAuthService._internal();
  factory LocalAuthService() => _instance;
  LocalAuthService._internal();

  // Hardcoded demo credentials
  final Map<String, UserModel> _users = {
    'volunteer@demo.com': UserModel(
      id: 'u_volunteer_demo',
      name: 'Demo Volunteer',
      email: 'volunteer@demo.com',
      role: UserRole.volunteer,
      skills: ['First Aid', 'Distribution'],
      languages: ['English'],
      availability: 'Weekends',
    ),
    'worker@demo.com': UserModel(
      id: 'u_worker_demo',
      name: 'Demo Worker',
      email: 'worker@demo.com',
      role: UserRole.ngoWorker,
      skills: ['Logistics', 'Coordination'],
      languages: ['English'],
      availability: 'Full-time',
    ),
    'admin@demo.com': UserModel(
      id: 'u_admin_demo',
      name: 'Demo Admin',
      email: 'admin@demo.com',
      role: UserRole.admin,
      skills: ['Leadership'],
      languages: ['English'],
      availability: 'Full-time',
    ),
    'priya.admin@ngo.org': UserModel(
      id: 'u_admin_1',
      name: 'Priya Singh',
      email: 'priya.admin@ngo.org',
      role: UserRole.admin,
      skills: ['Leadership', 'Grant Writing'],
      languages: ['English', 'Hindi'],
      availability: 'Full-time',
      volunteerScore: 1200,
    ),
    'alice.j@example.com': UserModel(
      id: 'u_volunteer_1',
      name: 'Alice Johnson',
      email: 'alice.j@example.com',
      role: UserRole.volunteer,
      skills: ['Distribution', 'Community Outreach'],
      languages: ['English'],
      availability: 'Weekends',
      volunteerScore: 780,
    ),
    'mohammed.ali@example.com': UserModel(
      id: 'u_volunteer_2',
      name: 'Mohammed Ali',
      email: 'mohammed.ali@example.com',
      role: UserRole.volunteer,
      skills: ['First Aid', 'Logistics'],
      languages: ['English', 'Arabic'],
      availability: 'Weekdays',
      volunteerScore: 540,
    ),
    'sofia.gomez@example.com': UserModel(
      id: 'u_volunteer_3',
      name: 'Sofia Gomez',
      email: 'sofia.gomez@example.com',
      role: UserRole.volunteer,
      skills: ['Childcare', 'Counseling'],
      languages: ['Spanish', 'English'],
      availability: 'Flexible',
      volunteerScore: 630,
    ),
    'carlos.worker@ngo.org': UserModel(
      id: 'u_worker_1',
      name: 'Carlos Mendes',
      email: 'carlos.worker@ngo.org',
      role: UserRole.ngoWorker,
      skills: ['Coordination', 'Logistics'],
      languages: ['English', 'Portuguese'],
      availability: 'Full-time',
      volunteerScore: 300,
    ),
    'nadia.hassan@example.com': UserModel(
      id: 'u_volunteer_4',
      name: 'Nadia Hassan',
      email: 'nadia.hassan@example.com',
      role: UserRole.volunteer,
      skills: ['Counseling', 'Shelter Support'],
      languages: ['English', 'French'],
      availability: 'Evenings',
      volunteerScore: 410,
    ),
    'ethan.brooks@example.com': UserModel(
      id: 'u_volunteer_5',
      name: 'Ethan Brooks',
      email: 'ethan.brooks@example.com',
      role: UserRole.volunteer,
      skills: ['Logistics', 'Warehouse'],
      languages: ['English'],
      availability: 'Weekends',
      volunteerScore: 355,
    ),
  };

  // Demo password for all accounts (for prototype)
  final String _demoPassword = 'password123';

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> init() async {
    // Check if there's a stored session (for future: could use SharedPreferences)
    _currentUser = null;
  }

  Future<UserModel?> login(String email, String password) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulate network delay

    if (password != _demoPassword) {
      return null;
    }

    final user = _users[email.toLowerCase()];
    if (user == null) {
      return null;
    }

    _currentUser = user;
    return user;
  }

  Future<UserModel?> signup({
    required String name,
    required String email,
    required UserRole role,
    required String password,
    List<String> skills = const [],
    List<String> languages = const [],
    String availability = 'Flexible',
  }) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulate network delay

    // For prototype: allow any signup, add to users map
    final normalizedEmail = email.toLowerCase().trim();
    if (_users.containsKey(normalizedEmail)) {
      return null; // Email already exists
    }

    final newUser = UserModel(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      email: normalizedEmail,
      role: role,
      skills: skills,
      languages: languages,
      availability: availability,
    );

    _users[normalizedEmail] = newUser;
    _currentUser = newUser;
    return newUser;
  }

  Future<UserModel?> updateCurrentUser(UserModel updated) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = updated;
    // Update in _users map if exists
    _users[updated.email.toLowerCase()] = updated;
    return updated;
  }

  Future<void> logout() async {
    _currentUser = null;
  }

  Future<List<UserModel>> getUsers() async {
    return _users.values.toList();
  }
}
