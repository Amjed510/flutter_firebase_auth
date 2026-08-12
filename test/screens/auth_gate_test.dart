import 'dart:io';

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/screens/auth_gate.dart';
import 'package:flutter_firebase_auth_lab/screens/home_screen.dart';
import 'package:flutter_firebase_auth_lab/screens/login_screen.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/test_http_overrides.dart';

void main() {
  setUpAll(() => HttpOverrides.global = TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  Future<FakeAuthService> pumpAuthGate(WidgetTester tester) async {
    final authService = FakeAuthService(user: MockUser(email: 'a@b.co'));
    addTearDown(authService.dispose);
    await tester.pumpWidget(
      MaterialApp(home: AuthGate(authService: authService)),
    );
    return authService;
  }

  testWidgets('shows a spinner while waiting for the first auth event', (
    tester,
  ) async {
    await pumpAuthGate(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('shows the login screen when there is no user', (tester) async {
    final authService = await pumpAuthGate(tester);

    authService.emitAuthState(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('shows the home screen once a user signs in', (tester) async {
    final authService = await pumpAuthGate(tester);

    authService.emitAuthState(authService.firebaseAuthInstance.currentUser);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('goes back to the login screen when the user signs out', (
    tester,
  ) async {
    final authService = await pumpAuthGate(tester);

    authService.emitAuthState(authService.firebaseAuthInstance.currentUser);
    await tester.pumpAndSettle();
    authService.emitAuthState(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('passes the same service down to the screens', (tester) async {
    final authService = await pumpAuthGate(tester);

    authService.emitAuthState(null);
    await tester.pumpAndSettle();
    expect(
      tester.widget<LoginScreen>(find.byType(LoginScreen)).authService,
      same(authService),
    );

    authService.emitAuthState(authService.firebaseAuthInstance.currentUser);
    await tester.pumpAndSettle();
    expect(
      tester.widget<HomeScreen>(find.byType(HomeScreen)).authService,
      same(authService),
    );
  });
}
