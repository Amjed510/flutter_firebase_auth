import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:flutter_firebase_auth_lab/services/auth_service.dart';

void main() {
  group('AuthService.signInWithEmailAndPassword', () {
    test('returns null and signs the user in on success', () async {
      final auth = MockFirebaseAuth();
      final service = AuthService(firebaseAuth: auth);

      final error = await service.signInWithEmailAndPassword(
        email: 'bob@example.com',
        password: 'password',
      );

      expect(error, isNull);
      expect(auth.currentUser, isNotNull);
    });

    test('trims the email and the password before calling Firebase', () async {
      final auth = MockFirebaseAuth();
      final service = AuthService(firebaseAuth: auth);

      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null, {
          #email: 'bob@example.com',
          #password: 'password',
        }),
      ).on(auth).thenThrow(FirebaseAuthException(code: 'trimmed'));

      final error = await service.signInWithEmailAndPassword(
        email: '  bob@example.com  ',
        password: '  password  ',
      );

      expect(error, contains('trimmed'));
    });

    for (final code in const [
      'user-not-found',
      'wrong-password',
      'invalid-credential',
    ]) {
      test('maps $code to the invalid credentials message', () async {
        final service = AuthService(firebaseAuth: _authThrowingOnSignIn(code));

        expect(
          await service.signInWithEmailAndPassword(
            email: 'bob@example.com',
            password: 'password',
          ),
          'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
        );
      });
    }

    test('maps invalid-email to a format message', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignIn('invalid-email'),
      );

      expect(
        await service.signInWithEmailAndPassword(
          email: 'not-an-email',
          password: 'password',
        ),
        'صيغة البريد الإلكتروني غير صالحة.',
      );
    });

    test('maps operation-not-allowed to a configuration message', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignIn('operation-not-allowed'),
      );

      expect(
        await service.signInWithEmailAndPassword(
          email: 'bob@example.com',
          password: 'password',
        ),
        'تسجيل الدخول بكلمة المرور غير مفعل في Firebase.',
      );
    });

    test('maps network-request-failed to a connectivity message', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignIn('network-request-failed'),
      );

      expect(
        await service.signInWithEmailAndPassword(
          email: 'bob@example.com',
          password: 'password',
        ),
        'فشل طلب الشبكة. تحقق من اتصالك بالإنترنت.',
      );
    });

    test('includes the code of unknown FirebaseAuthExceptions', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignIn('too-many-requests'),
      );

      expect(
        await service.signInWithEmailAndPassword(
          email: 'bob@example.com',
          password: 'password',
        ),
        'حدث خطأ أثناء المصادقة (too-many-requests). حاول مرة أخرى.',
      );
    });

    test('maps non-Firebase errors to a generic message', () async {
      final auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#signInWithEmailAndPassword, null),
      ).on(auth).thenThrow(Exception('boom'));

      expect(
        await AuthService(
          firebaseAuth: auth,
        ).signInWithEmailAndPassword(email: 'a@b.co', password: 'password'),
        'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
      );
    });
  });

  group('AuthService.createUserWithEmailAndPassword', () {
    test('returns null and signs the user in on success', () async {
      final auth = MockFirebaseAuth();
      final service = AuthService(firebaseAuth: auth);

      final error = await service.createUserWithEmailAndPassword(
        email: 'bob@example.com',
        password: 'password',
      );

      expect(error, isNull);
      expect(auth.currentUser, isNotNull);
    });

    test('maps email-already-in-use', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignUp('email-already-in-use'),
      );

      expect(
        await service.createUserWithEmailAndPassword(
          email: 'bob@example.com',
          password: 'password',
        ),
        'هذا البريد الإلكتروني مستخدم بالفعل.',
      );
    });

    test('maps weak-password', () async {
      final service = AuthService(
        firebaseAuth: _authThrowingOnSignUp('weak-password'),
      );

      expect(
        await service.createUserWithEmailAndPassword(
          email: 'bob@example.com',
          password: '123',
        ),
        'كلمة المرور ضعيفة جدًا (يجب أن تكون 6 أحرف على الأقل).',
      );
    });

    test('maps non-Firebase errors to a generic message', () async {
      final auth = MockFirebaseAuth();
      whenCalling(
        Invocation.method(#createUserWithEmailAndPassword, null),
      ).on(auth).thenThrow(Exception('boom'));

      expect(
        await AuthService(
          firebaseAuth: auth,
        ).createUserWithEmailAndPassword(email: 'a@b.co', password: 'password'),
        'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
      );
    });
  });

  group('AuthService.signOut', () {
    test('clears the current user', () async {
      final auth = MockFirebaseAuth(signedIn: true);
      final service = AuthService(firebaseAuth: auth);

      await service.signOut();

      expect(auth.currentUser, isNull);
    });

    test('swallows errors thrown by Firebase', () async {
      final auth = MockFirebaseAuth(signedIn: true);
      whenCalling(
        Invocation.method(#signOut, null),
      ).on(auth).thenThrow(FirebaseAuthException(code: 'unknown'));

      await expectLater(AuthService(firebaseAuth: auth).signOut(), completes);
    });
  });

  group('AuthService state', () {
    test('exposes the underlying FirebaseAuth instance', () {
      final auth = MockFirebaseAuth();

      expect(AuthService(firebaseAuth: auth).firebaseAuthInstance, same(auth));
    });

    test(
      'authStateChanges emits the user on sign in and null on sign out',
      () async {
        final auth = MockFirebaseAuth();
        final service = AuthService(firebaseAuth: auth);
        final emitted = <User?>[];
        final subscription = service.authStateChanges.listen(emitted.add);

        await service.signInWithEmailAndPassword(
          email: 'bob@example.com',
          password: 'password',
        );
        await service.signOut();
        await Future<void>.delayed(Duration.zero);
        await subscription.cancel();

        expect(emitted.first, isNull);
        expect(emitted[1], isNotNull);
        expect(emitted.last, isNull);
      },
    );
  });
}

MockFirebaseAuth _authThrowingOnSignIn(String code) {
  final auth = MockFirebaseAuth();
  whenCalling(
    Invocation.method(#signInWithEmailAndPassword, null),
  ).on(auth).thenThrow(FirebaseAuthException(code: code));
  return auth;
}

MockFirebaseAuth _authThrowingOnSignUp(String code) {
  final auth = MockFirebaseAuth();
  whenCalling(
    Invocation.method(#createUserWithEmailAndPassword, null),
  ).on(auth).thenThrow(FirebaseAuthException(code: code));
  return auth;
}
