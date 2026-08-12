import 'dart:io';

import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/screens/home_screen.dart';

import '../helpers/fake_auth_service.dart';
import '../helpers/test_http_overrides.dart';

void main() {
  setUpAll(() => HttpOverrides.global = TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  Future<FakeAuthService> pumpHomeScreen(
    WidgetTester tester, {
    MockUser? user,
  }) async {
    final authService = FakeAuthService(user: user);
    addTearDown(authService.dispose);
    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(authService: authService)),
    );
    return authService;
  }

  testWidgets('greets the user by display name and shows the email', (
    tester,
  ) async {
    await pumpHomeScreen(
      tester,
      user: MockUser(displayName: 'Bob', email: 'bob@example.com'),
    );

    expect(find.text('أهلاً بعودتك، Bob!'), findsOneWidget);
    expect(find.text('bob@example.com'), findsOneWidget);
  });

  testWidgets('falls back to the email prefix when there is no display name', (
    tester,
  ) async {
    await pumpHomeScreen(tester, user: MockUser(email: 'bob@example.com'));

    expect(find.text('أهلاً بعودتك، bob!'), findsOneWidget);
  });

  testWidgets('falls back to a generic greeting without a user', (
    tester,
  ) async {
    await pumpHomeScreen(tester);

    expect(find.text('أهلاً بعودتك، مستخدم!'), findsOneWidget);
  });

  testWidgets('shows the first email letter in the avatar', (tester) async {
    await pumpHomeScreen(tester, user: MockUser(email: 'bob@example.com'));

    expect(
      find.descendant(of: find.byType(CircleAvatar), matching: find.text('B')),
      findsOneWidget,
    );
  });

  testWidgets('shows a placeholder avatar letter without a user', (
    tester,
  ) async {
    await pumpHomeScreen(tester);

    expect(
      find.descendant(of: find.byType(CircleAvatar), matching: find.text('U')),
      findsOneWidget,
    );
  });

  testWidgets('renders the quick shortcut tiles', (tester) async {
    await pumpHomeScreen(tester, user: MockUser(email: 'bob@example.com'));

    expect(find.text('لوحة التحكم الرئيسية'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('المساعدة والدعم'), findsOneWidget);
  });

  testWidgets('signs the user out from the app bar action', (tester) async {
    final authService = await pumpHomeScreen(
      tester,
      user: MockUser(email: 'bob@example.com'),
    );

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(authService.signOutCalls, 1);
  });

  testWidgets('lays the screen out right to left', (tester) async {
    await pumpHomeScreen(tester, user: MockUser(email: 'bob@example.com'));

    expect(
      tester
          .widget<Directionality>(
            find
                .descendant(
                  of: find.byType(HomeScreen),
                  matching: find.byType(Directionality),
                )
                .first,
          )
          .textDirection,
      TextDirection.rtl,
    );
  });
}
