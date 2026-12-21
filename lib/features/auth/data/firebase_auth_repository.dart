import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/app_user.dart';
import '../domain/user_role.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _auth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  AppUser? _cachedUser;

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> watchAuthState() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        _cachedUser = null;
        return null;
      }
      _cachedUser = await _loadProfile(user);
      return _cachedUser;
    });
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
    UserRole? expectedRole,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Authentication completed without returning a user profile.',
      );
    }
    final profile = await _loadProfile(user, fallbackRole: expectedRole);
    _cachedUser = profile;
    return profile;
  }

  @override
  Future<AppUser> signInAsDemoRole(UserRole role) {
    throw UnsupportedError(
      'Demo role sign-in is only available when Demo Mode is enabled.',
    );
  }

  @override
  Future<void> signOut() async {
    _cachedUser = null;
    await _auth.signOut();
  }

  Future<AppUser> _loadProfile(
    User user, {
    UserRole? fallbackRole,
  }) async {
    final tokenResult = await user.getIdTokenResult();
    final claims = tokenResult.claims ?? const <String, dynamic>{};

    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .get();
    final data = doc.data() ?? const <String, dynamic>{};

    final roleValue =
        (data['role'] ?? claims['role'] ?? fallbackRole?.value ?? 'customer')
            .toString();

    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: (data['displayName'] ?? user.displayName ?? 'User').toString(),
      role: UserRole.fromValue(roleValue),
      orgId: (data['orgId'] ?? claims['orgId'] ?? '').toString(),
      dealerId: (data['dealerId'] ?? claims['dealerId'])?.toString(),
      customerId:
          (data['customerId'] ?? claims['customerId'] ?? user.uid).toString(),
      phone: data['phone']?.toString(),
    );
  }
}
