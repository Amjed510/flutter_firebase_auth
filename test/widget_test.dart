import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/main.dart';
import 'package:flutter_firebase_auth_lab/screens/auth_gate.dart';
import 'package:flutter_firebase_auth_lab/screens/login_screen.dart';

import 'helpers/fake_auth_service.dart';

void main() {
  testWidgets('MyApp starts on the AuthGate', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(MyApp(authService: authService));

    expect(find.byType(AuthGate), findsOneWidget);
    expect(
      tester.widget<AuthGate>(find.byType(AuthGate)).authService,
      same(authService),
    );
  });

  testWidgets('MyApp renders the login screen for a signed out user', (
    tester,
  ) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(MyApp(authService: authService));
    authService.emitAuthState(null);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('MyApp configures the material app', (tester) async {
    final authService = FakeAuthService();
    addTearDown(authService.dispose);

    await tester.pumpWidget(MyApp(authService: authService));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Flutter Firebase Auth (Refactored)');
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(app.theme?.brightness, Brightness.light);
    expect(app.theme?.useMaterial3, isFalse);
  });
}
