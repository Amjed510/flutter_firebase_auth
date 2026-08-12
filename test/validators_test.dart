import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/utils/validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('rejects empty and malformed values', () {
      expect(AuthValidators.email(null), isNotNull);
      expect(AuthValidators.email('   '), isNotNull);
      expect(AuthValidators.email('user@example'), isNotNull);
    });

    test('accepts a well formed address with surrounding spaces', () {
      expect(AuthValidators.email(' user@example.com '), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('rejects empty and short values', () {
      expect(AuthValidators.password(null), isNotNull);
      expect(AuthValidators.password('12345'), isNotNull);
    });

    test('accepts values of the minimum length', () {
      expect(AuthValidators.password('123456'), isNull);
    });
  });

  group('AuthValidators.confirmPassword', () {
    final validator = AuthValidators.confirmPassword(() => 'secret1');

    test('rejects empty or mismatching values', () {
      expect(validator(null), isNotNull);
      expect(validator('secret2'), isNotNull);
    });

    test('accepts a matching value', () {
      expect(validator('secret1'), isNull);
    });
  });
}
