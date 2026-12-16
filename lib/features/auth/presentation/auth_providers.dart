import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(firebaseAuthProvider));
});

/// Watches Firebase Auth login state across the whole app.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Manages loading state and friendly error reporting for auth actions.
final authControllerProvider =
    NotifierProvider<AuthController, bool>(AuthController.new);

class AuthController extends Notifier<bool> {
  @override
  bool build() => false; // `true` while an auth request is in progress.

  Future<String?> signIn({
    required String email,
    required String password,
  }) {
    return _runAuthAction(
      () => ref.read(authRepositoryProvider).signInWithEmail(
            email: email,
            password: password,
          ),
    );
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) {
    return _runAuthAction(
      () => ref.read(authRepositoryProvider).signUpWithEmail(
            email: email,
            password: password,
          ),
    );
  }

  Future<String?> sendPasswordReset(String email) {
    return _runAuthAction(
      () => ref.read(authRepositoryProvider).sendPasswordResetEmail(email),
    );
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
  }

  Future<String?> _runAuthAction(Future<void> Function() action) async {
    state = true;
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return ref.read(authRepositoryProvider).mapAuthException(e);
    } catch (_) {
      return 'Something went wrong. Please try again.';
    } finally {
      state = false;
    }
  }
}
