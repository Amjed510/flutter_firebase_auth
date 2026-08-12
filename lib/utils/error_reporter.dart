import 'package:flutter/foundation.dart';

/// يوجّه الأخطاء إلى `FlutterError.onError` بدلاً من إخفائها في `print`،
/// بحيث تصل إلى أدوات تتبع الأعطال في وضع الإصدار أيضاً.
void reportError(
  Object error,
  StackTrace? stackTrace, {
  required String context,
}) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'flutter_firebase_auth',
      context: ErrorDescription(context),
    ),
  );
}
