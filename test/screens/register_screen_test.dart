import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/screens/register_screen.dart';

import '../helpers/fake_auth_service.dart';

void main() {
  Future<void> pumpRegisterScreen(
    WidgetTester tester,
    FakeAuthService authService, {
    bool insideNavigator = false,
  }) async {
    final screen = RegisterScreen(authService: authService);
    await tester.pumpWidget(
      MaterialApp(
        home:
            insideNavigator
                ? Builder(
                  builder:
                      (context) => Scaffold(
                        body: ElevatedButton(
                          onPressed:
                              () => Navigator.of(
                                context,
                              ).push(MaterialPageRoute(builder: (_) => screen)),
                          child: const Text('go'),
                        ),
                      ),
                )
                : screen,
      ),
    );
    if (insideNavigator) {
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String email = 'bob@example.com',
    String password = 'password',
    String? confirmPassword,
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.enterText(
      find.byType(TextFormField).at(2),
      confirmPassword ?? password,
    );
  }

  Finder submitButton() => find.widgetWithText(ElevatedButton, 'إنشاء الحساب');

  testWidgets('renders email, password and confirmation fields', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService);

    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(submitButton(), findsOneWidget);
  });

  testWidgets('validates the empty form without calling the service', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService);
    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('الرجاء إدخال البريد الإلكتروني'), findsOneWidget);
    expect(find.text('الرجاء إدخال كلمة المرور'), findsOneWidget);
    expect(find.text('الرجاء تأكيد كلمة المرور'), findsOneWidget);
    expect(authService.signUpCalls, isEmpty);
  });

  testWidgets('rejects mismatched passwords', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService);
    await fillForm(tester, confirmPassword: 'different');
    await tester.tap(submitButton());
    await tester.pump();

    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expect(authService.signUpCalls, isEmpty);
  });

  testWidgets('rejects a password shorter than 6 characters', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService);
    await fillForm(tester, password: '12345');
    await tester.tap(submitButton());
    await tester.pump();

    expect(
      find.text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'),
      findsOneWidget,
    );
    expect(authService.signUpCalls, isEmpty);
  });

  testWidgets('creates the account and pops with a success snackbar', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService, insideNavigator: true);
    await fillForm(tester);
    await tester.tap(submitButton());
    await tester.pump();
    await tester.pump();

    expect(authService.signUpCalls, [('bob@example.com', 'password')]);
    expect(
      find.text('تم إنشاء الحساب بنجاح! يمكنك الآن تسجيل الدخول.'),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsNothing);
  });

  testWidgets('shows the service error and stays on the screen', (
    tester,
  ) async {
    final authService = FakeAuthService(
      signUpError: 'هذا البريد الإلكتروني مستخدم بالفعل.',
    );
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService, insideNavigator: true);
    await fillForm(tester);
    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(find.text('هذا البريد الإلكتروني مستخدم بالفعل.'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });

  testWidgets('shows a spinner while the account is being created', (
    tester,
  ) async {
    final authService = FakeAuthService()..pendingSignUp = Completer<void>();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService);
    await fillForm(tester);
    await tester.tap(submitButton());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(submitButton(), findsNothing);

    authService.pendingSignUp!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('pops back to the login screen from the footer button', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await pumpRegisterScreen(tester, authService, insideNavigator: true);
    await tester.tap(find.text('لديك حساب بالفعل؟ تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsNothing);
  });
}
