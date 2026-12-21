import 'dart:async';

import '../../../data/demo_seed_data.dart';
import '../domain/app_user.dart';
import '../domain/user_role.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository() {
    _controller.add(_currentUser);
  }

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> watchAuthState() => _controller.stream;

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
    UserRole? expectedRole,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final normalized = email.trim().toLowerCase();
    final matched = DemoSeedData.demoUsers.where(
      (u) => u.email.toLowerCase() == normalized,
    );

    if (matched.isNotEmpty) {
      _currentUser = matched.first;
    } else {
      final role = expectedRole ?? _inferRoleFromEmail(normalized);
      final base = DemoSeedData.userForRole(role);
      _currentUser = base.copyWith(
        email: email.trim().isEmpty ? base.email : email.trim(),
      );
    }
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> signInAsDemoRole(UserRole role) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    _currentUser = DemoSeedData.userForRole(role);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  UserRole _inferRoleFromEmail(String email) {
    if (email.contains('owner') || email.contains('admin')) {
      return UserRole.owner;
    }
    if (email.contains('dealer') || email.contains('service')) {
      return UserRole.dealer;
    }
    return UserRole.customer;
  }

  void dispose() {
    _controller.close();
  }
}
