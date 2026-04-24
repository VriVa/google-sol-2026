import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _auth.currentUser != null && _currentUser != null;

  Future<void> init() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      _currentUser = null;
      return;
    }
    _currentUser = await _getUserById(firebaseUser.uid);
  }

  Future<List<UserModel>> getUsers() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs.map(_mapUserDoc).toList();
  }

  Future<UserModel?> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) return null;
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _currentUser = await _getUserById(credential.user!.uid);
      return _currentUser;
    } on FirebaseAuthException {
      return null;
    }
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
    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return null;
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;

      final user = UserModel(
        id: uid,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        role: role,
        skills: skills,
        languages: languages,
        availability: availability,
      );

      await _db.collection('users').doc(uid).set(user.toJson());
      _currentUser = user;
      return user;
    } on FirebaseAuthException {
      return null;
    }
  }

  Future<UserModel?> updateCurrentUser(UserModel updated) async {
    await _db
        .collection('users')
        .doc(updated.id)
        .set(updated.toJson(), SetOptions(merge: true));
    _currentUser = updated;
    return updated;
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
  }

  Future<void> seedUserIfEmpty(
    UserModel user, {
    String password = 'password123',
  }) async {
    final exists = await _db.collection('users').doc(user.id).get();
    if (!exists.exists) {
      await _db.collection('users').doc(user.id).set(user.toJson());
    }
  }

  Future<UserModel?> _getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return _mapUserDoc(doc);
  }

  UserModel _mapUserDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final json = doc.data() ?? <String, dynamic>{};
    return UserModel.fromJson({...json, 'id': doc.id});
  }
}
