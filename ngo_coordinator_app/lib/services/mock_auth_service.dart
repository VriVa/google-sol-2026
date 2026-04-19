// MockAuthService — simple in-memory auth for hackathon demos
// ─────────────────────────────────────────────────────────────
// No backend, no Firebase, no SharedPreferences.
// Works 100% offline. Replace with Firebase Auth later by
// swapping the bodies of login() / logout() only.
//
// Usage:
//   final svc = MockAuthService();
//   final user = await svc.quickLoginAsVolunteer();

class MockUser {
  final String id;
  final String name;
  final String email;
  final String role; // 'volunteer' | 'ngo_admin' | 'ngo_worker'
  final String avatar; // initials fallback
  final List<String> skills;
  final int volunteerScore;

  const MockUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatar,
    this.skills = const [],
    this.volunteerScore = 0,
  });

  bool get isAdmin    => role == 'ngo_admin';
  bool get isWorker   => role == 'ngo_worker';
  bool get isVolunteer => role == 'volunteer';

  String get roleLabel {
    switch (role) {
      case 'ngo_admin':  return 'NGO Admin';
      case 'ngo_worker': return 'NGO Worker';
      default:           return 'Volunteer';
    }
  }
}

class MockAuthService {
  // ── Singleton ─────────────────────────────────────────────────────────────
  static final MockAuthService _instance = MockAuthService._internal();
  factory MockAuthService() => _instance;
  MockAuthService._internal();

  // ── Demo Users ────────────────────────────────────────────────────────────
  static final List<MockUser> demoUsers = [
    const MockUser(
      id: 'mock_v1',
      name: 'Sarah Johnson',
      email: 'volunteer@demo.com',
      role: 'volunteer',
      avatar: 'SJ',
      skills: ['First Aid', 'Teaching', 'Cooking'],
      volunteerScore: 850,
    ),
    const MockUser(
      id: 'mock_a1',
      name: 'Admin User',
      email: 'admin@demo.com',
      role: 'ngo_admin',
      avatar: 'AU',
      skills: ['Leadership', 'Resource Management', 'Logistics'],
      volunteerScore: 1200,
    ),
    const MockUser(
      id: 'mock_w1',
      name: 'John Field Worker',
      email: 'worker@demo.com',
      role: 'ngo_worker',
      avatar: 'JF',
      skills: ['Coordination', 'Reporting', 'Driving'],
      volunteerScore: 540,
    ),
  ];

  // ── State ─────────────────────────────────────────────────────────────────
  MockUser? _currentUser;

  MockUser? get currentUser => _currentUser;
  bool      get isLoggedIn  => _currentUser != null;

  // ── Methods ───────────────────────────────────────────────────────────────

  /// Login by matching email against demo users.
  /// Any password is accepted — this is a mock.
  Future<MockUser?> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (email.isEmpty || password.isEmpty) return null;
    try {
      _currentUser = demoUsers.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
      );
    } catch (_) {
      // Email not in demo list — create a generic volunteer
      _currentUser = MockUser(
        id: 'mock_custom_${DateTime.now().millisecondsSinceEpoch}',
        name: email.split('@').first.replaceAll('.', ' '),
        email: email,
        role: 'volunteer',
        avatar: email.substring(0, 1).toUpperCase(),
      );
    }
    return _currentUser;
  }

  /// Quick demo: instantly log in as a Volunteer (Sarah Johnson).
  Future<MockUser> quickLoginAsVolunteer() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = demoUsers[0];
    return _currentUser!;
  }

  /// Quick demo: instantly log in as an NGO Admin.
  Future<MockUser> quickLoginAsAdmin() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = demoUsers[1];
    return _currentUser!;
  }

  /// Quick demo: instantly log in as a Field Worker.
  Future<MockUser> quickLoginAsWorker() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = demoUsers[2];
    return _currentUser!;
  }

  /// Create a new in-memory user from signup form.
  Future<MockUser?> fakeSignup({
    required String name,
    required String email,
    required String role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (name.isEmpty || email.isEmpty) return null;
    _currentUser = MockUser(
      id:     'signup_${DateTime.now().millisecondsSinceEpoch}',
      name:   name,
      email:  email,
      role:   role,
      avatar: name.isNotEmpty ? name[0].toUpperCase() : '?',
    );
    return _currentUser;
  }

  /// Clear the current user session.
  void logout() {
    _currentUser = null;
  }
}
