import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/screens/login_screen.dart';
import 'package:flutter_firebase_auth_lab/screens/register_screen.dart';

import '../helpers/fake_auth_service.dart';

void main() {
  Future<void> pumpLoginScreen(
    WidgetTester tester,
    FakeAuthService authService,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: authService)),
    );
  }

  /// The error banner is the only [AnimatedOpacity] the screen itself builds;
  /// the others come from the text fields' decorations.
  double errorBannerOpacity(WidgetTester tester) =>
      tester
          .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
          .singleWhere(
            (widget) => widget.duration == const Duration(milliseconds: 300),
          )
          .opacity;

  Future<void> fillForm(
    WidgetTester tester, {
    String email = 'bob@example.com',
    String password = 'password',
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
  }

  testWidgets('renders the email, password and navigation controls', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'), findsOneWidget);
    expect(find.text('ليس لديك حساب؟ إنشاء حساب جديد'), findsOneWidget);
  });

  testWidgets('does not call the service when the form is empty', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pump();

    expect(find.text('الرجاء إدخال البريد الإلكتروني'), findsOneWidget);
    expect(find.text('الرجاء إدخال كلمة المرور'), findsOneWidget);
    expect(authService.signInCalls, isEmpty);
  });

  testWidgets('rejects a malformed email', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester, email: 'not-an-email');
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pump();

    expect(find.text('صيغة البريد الإلكتروني غير صحيحة'), findsOneWidget);
    expect(authService.signInCalls, isEmpty);
  });

  testWidgets('rejects a password shorter than 6 characters', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester, password: '12345');
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pump();

    expect(
      find.text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
      findsOneWidget,
    );
    expect(authService.signInCalls, isEmpty);
  });

  testWidgets('submits the credentials when the form is valid', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(authService.signInCalls, [('bob@example.com', 'password')]);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('submitting the password field also signs in', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(authService.signInCalls, hasLength(1));
  });

  testWidgets('shows a spinner while signing in and hides the button', (
    tester,
  ) async {
    final authService = FakeAuthService()..pendingSignIn = Completer<void>();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'), findsNothing);

    authService.pendingSignIn!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('displays the error returned by the service', (tester) async {
    final authService = FakeAuthService(
      signInError: 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    );
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
  });

  testWidgets('shows no error message after a successful sign in', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await fillForm(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(errorBannerOpacity(tester), 0.0);
  });

  testWidgets('navigates to the register screen with the same service', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpLoginScreen(tester, authService);
    await tester.tap(find.text('ليس لديك حساب؟ إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    final registerScreen = tester.widget<RegisterScreen>(
      find.byType(RegisterScreen),
    );
    expect(registerScreen.authService, same(authService));
  });
}
