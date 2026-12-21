import '../domain/app_user.dart';
import '../domain/user_role.dart';

abstract class AuthRepository {
  AppUser? get currentUser;

  Stream<AppUser?> watchAuthState();

  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
    UserRole? expectedRole,
  });

  Future<AppUser> signInAsDemoRole(UserRole role);

  Future<void> signOut();
}
