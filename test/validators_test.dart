import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_firebase_auth_lab/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('rejects empty, malformed and oversized emails', () {
      expect(InputValidators.validateEmail(null), isNotNull);
      expect(InputValidators.validateEmail('   '), isNotNull);
      expect(InputValidators.validateEmail('user@example'), isNotNull);
      expect(InputValidators.validateEmail('user@@example.com'), isNotNull);
      expect(InputValidators.validateEmail('user@exa mple.com'), isNotNull);
      expect(
        InputValidators.validateEmail('${'a' * 250}@example.com'),
        isNotNull,
      );
    });

    test('accepts valid emails', () {
      expect(InputValidators.validateEmail('user@example.com'), isNull);
      expect(
        InputValidators.validateEmail(' user.name@sub.example.co '),
        isNull,
      );
    });
  });

  group('validatePassword', () {
    test('enforces length and character requirements', () {
      expect(InputValidators.validatePassword(''), isNotNull);
      expect(InputValidators.validatePassword('abc123'), isNotNull);
      expect(InputValidators.validatePassword('abcdefghij'), isNotNull);
      expect(InputValidators.validatePassword('1234567890'), isNotNull);
      expect(InputValidators.validatePassword('a1' * 100), isNotNull);
    });

    test('accepts compliant passwords', () {
      expect(InputValidators.validatePassword('abcdef1234'), isNull);
    });
  });

  group('validateSignInPassword', () {
    test('only enforces presence and max length', () {
      expect(InputValidators.validateSignInPassword(''), isNotNull);
      expect(InputValidators.validateSignInPassword('a' * 200), isNotNull);
      expect(InputValidators.validateSignInPassword('legacy'), isNull);
    });
  });
}
