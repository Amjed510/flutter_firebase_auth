import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_firebase_auth_lab/services/auth_service.dart';

/// An [AuthService] whose auth calls are recorded and whose results are
/// scripted by the test, so screens can be pumped without a real Firebase app.
class FakeAuthService extends AuthService {
  FakeAuthService({MockUser? user, this.signInError, this.signUpError})
    : super(
        firebaseAuth: MockFirebaseAuth(signedIn: user != null, mockUser: user),
      );

  final String? signInError;
  final String? signUpError;

  final _authState = StreamController<User?>.broadcast();
  final signInCalls = <(String email, String password)>[];
  final signUpCalls = <(String email, String password)>[];
  int signOutCalls = 0;

  /// Completers let a test observe the loading state before the call resolves.
  Completer<void>? pendingSignIn;
  Completer<void>? pendingSignUp;

  @override
  Stream<User?> get authStateChanges => _authState.stream;

  void emitAuthState(User? user) => _authState.add(user);

  Future<void> dispose() => _authState.close();

  @override
  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signInCalls.add((email, password));
    await pendingSignIn?.future;
    return signInError;
  }

  @override
  Future<String?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    signUpCalls.add((email, password));
    await pendingSignUp?.future;
    return signUpError;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }
}
