import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();

  UserModel? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.isLoggedIn;

  Future<void> init() async {
    await _auth.init();
    notifyListeners();
  }

  Future<UserModel?> login(String email, String password) async {
    final user = await _auth.login(email, password);
    notifyListeners();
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
    final user = await _auth.signup(
      name: name,
      email: email,
      role: role,
      password: password,
      skills: skills,
      languages: languages,
      availability: availability,
    );
    notifyListeners();
    return user;
  }

  Future<void> logout() async {
    await _auth.logout();
    notifyListeners();
  }
}
