import '../models/user_model.dart';
import 'local_auth_service.dart';

// AuthService delegates to LocalAuthService (no Firebase)
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final LocalAuthService _local = LocalAuthService();

  UserModel? get currentUser => _local.currentUser;
  bool get isLoggedIn => _local.isLoggedIn;

  Future<void> init() => _local.init();

  Future<List<UserModel>> getUsers() => _local.getUsers();

  Future<UserModel?> login(String email, String password) =>
      _local.login(email, password);

  Future<UserModel?> signup({
    required String name,
    required String email,
    required UserRole role,
    required String password,
    List<String> skills = const [],
    List<String> languages = const [],
    String availability = 'Flexible',
  }) => _local.signup(
    name: name,
    email: email,
    role: role,
    password: password,
    skills: skills,
    languages: languages,
    availability: availability,
  );

  Future<UserModel?> updateCurrentUser(UserModel updated) =>
      _local.updateCurrentUser(updated);

  Future<void> logout() => _local.logout();

  Future<void> seedUserIfEmpty(
    UserModel user, {
    String password = 'password123',
  }) async {
    // No-op for local storage
  }
}
