// مدققات مشتركة لحقول نماذج المصادقة
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');

  static const int minPasswordLength = 6;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'الرجاء إدخال البريد الإلكتروني';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'الرجاء إدخال كلمة المرور';
    }
    if (value.length < minPasswordLength) {
      return 'كلمة المرور يجب أن تكون $minPasswordLength أحرف على الأقل';
    }
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() password) {
    return (String? value) {
      if (value == null || value.isEmpty) {
        return 'الرجاء تأكيد كلمة المرور';
      }
      if (value != password()) {
        return 'كلمتا المرور غير متطابقتين';
      }
      return null;
    };
  }
}
