import 'package:flutter/material.dart';
import '../services/auth_service.dart'; // <-- استيراد خدمة المصادقة
import '../utils/validators.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_form_state_mixin.dart';
import '../widgets/auth_link_button.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

class RegisterScreen extends StatefulWidget {
  final AuthService authService;

  // استقبال الخدمة عند الانتقال لهذه الشاشة
  const RegisterScreen({required this.authService, super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with AuthFormStateMixin<RegisterScreen> {
  static const _errorColor = Colors.orangeAccent;
  static const _gradient = LinearGradient(
    colors: [Color.fromARGB(255, 5, 92, 82), Colors.teal], // تدرج أخضر
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // دالة التعامل مع عملية التسجيل فقط
  Future<void> _handleRegister() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      showError('كلمتا المرور غير متطابقتين');
      return;
    }

    final succeeded = await submit(
      () => widget.authService.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );

    // إذا نجح التسجيل، أظهر رسالة وعُد إلى شاشة تسجيل الدخول
    if (succeeded && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الحساب بنجاح! يمكنك الآن تسجيل الدخول.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4), // مدة أطول
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'إنشاء حساب جديد',
      appBarColor: Colors.teal.shade700, // لون مطابق للتدرج
      gradient: _gradient,
      formKey: formKey,
      children: [
        AuthTextField(
          controller: _emailController,
          labelText: 'البريد الإلكتروني',
          hintText: 'أدخل بريدك الإلكتروني',
          icon: Icons.email,
          errorColor: _errorColor,
          keyboardType: TextInputType.emailAddress,
          validator: AuthValidators.email,
        ),
        const SizedBox(height: 16),
        AuthTextField(
          controller: _passwordController,
          labelText: 'كلمة المرور',
          hintText: '6 أحرف على الأقل', // تلميح مفيد
          icon: Icons.lock_outline,
          errorColor: _errorColor,
          obscureText: true,
          validator: AuthValidators.password,
        ),
        const SizedBox(height: 16),
        AuthTextField(
          controller: _confirmPasswordController,
          labelText: 'تأكيد كلمة المرور',
          hintText: 'أعد إدخال كلمة المرور',
          icon: Icons.lock_outline,
          errorColor: _errorColor,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => isLoading ? null : _handleRegister(),
          validator: AuthValidators.confirmPassword(
            () => _passwordController.text,
          ),
        ),
        AuthErrorText(message: errorMessage, color: _errorColor),
        const SizedBox(height: 30),
        AuthSubmitButton(
          label: 'إنشاء الحساب',
          backgroundColor: Colors.green.shade600, // لون أخضر للتسجيل
          isLoading: isLoading,
          onPressed: _handleRegister,
        ),
        const SizedBox(height: 12),
        AuthLinkButton(
          label: 'لديك حساب بالفعل؟ تسجيل الدخول',
          isLoading: isLoading,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
