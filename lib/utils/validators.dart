/// مدققات مشتركة لمدخلات المستخدم (البريد الإلكتروني وكلمة المرور).
class InputValidators {
  static const int maxEmailLength = 254;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;

  static final RegExp _emailRegExp = RegExp(
    r'^[\w.!#$%&*+/=?^`{|}~-]+@[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?'
    r'(\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+$',
  );

  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'الرجاء إدخال البريد الإلكتروني';
    if (email.length > maxEmailLength) {
      return 'البريد الإلكتروني طويل جدًا';
    }
    if (!_emailRegExp.hasMatch(email)) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'الرجاء إدخال كلمة المرور';
    if (password.length < minPasswordLength) {
      return 'كلمة المرور يجب أن تكون $minPasswordLength أحرف على الأقل';
    }
    if (password.length > maxPasswordLength) {
      return 'كلمة المرور يجب ألا تزيد عن $maxPasswordLength حرفًا';
    }
    if (!password.contains(RegExp(r'[A-Za-z]')) ||
        !password.contains(RegExp(r'[0-9]'))) {
      return 'كلمة المرور يجب أن تحتوي على أحرف وأرقام';
    }
    return null;
  }

  /// كلمة المرور المستخدمة لتسجيل الدخول لا تخضع لقواعد القوة،
  /// لأن الحسابات القديمة قد تكون أُنشئت قبل تشديد القواعد.
  static String? validateSignInPassword(String? value) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال كلمة المرور';
    if (value.length > maxPasswordLength) {
      return 'كلمة المرور يجب ألا تزيد عن $maxPasswordLength حرفًا';
    }
    return null;
  }
}
