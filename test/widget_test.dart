import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_firebase_auth_lab/widgets/error_screen.dart';

void main() {
  testWidgets('ErrorScreen shows the failure and calls onRetry', (
    WidgetTester tester,
  ) async {
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ErrorScreen(
          message: 'تعذّر تهيئة التطبيق.',
          details: 'PlatformException(no-app)',
          onRetry: () => retries++,
        ),
      ),
    );

    expect(find.text('تعذّر تهيئة التطبيق.'), findsOneWidget);
    expect(find.text('PlatformException(no-app)'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();

    expect(retries, 1);
  });
}
