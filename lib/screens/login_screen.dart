import 'package:flutter/material.dart';
import '../services/auth_service.dart'; // استيراد الخدمة
import '../utils/validators.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/auth_form_state_mixin.dart';
import '../widgets/auth_link_button.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';
import './register_screen.dart'; // <-- استيراد شاشة التسجيل الجديدة

class LoginScreen extends StatefulWidget {
  final AuthService authService;

  const LoginScreen({required this.authService, super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with AuthFormStateMixin<LoginScreen> {
  static const _errorColor = Colors.redAccent;
  static const _gradient = LinearGradient(
    colors: [Color.fromARGB(255, 10, 74, 126), Colors.blue],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // دالة التعامل مع تسجيل الدخول فقط
  // AuthGate سيتولى الانتقال عند النجاح
  Future<void> _handleSignIn() {
    return submit(
      () => widget.authService.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RegisterScreen(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormScaffold(
      title: 'تسجيل الدخول',
      appBarColor: Colors.blue.shade700,
      gradient: _gradient,
      formKey: formKey,
      centerTitle: true,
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
          hintText: 'أدخل كلمة المرور',
          icon: Icons.lock,
          errorColor: _errorColor,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => isLoading ? null : _handleSignIn(),
          validator: AuthValidators.password,
        ),
        AuthErrorText(message: errorMessage, color: _errorColor),
        const SizedBox(height: 30),
        AuthSubmitButton(
          label: 'تسجيل الدخول',
          backgroundColor: Colors.blueAccent,
          isLoading: isLoading,
          onPressed: _handleSignIn,
        ),
        const SizedBox(height: 12),
        AuthLinkButton(
          label: 'ليس لديك حساب؟ إنشاء حساب جديد',
          isLoading: isLoading,
          onPressed: _goToRegister,
        ),
      ],
    );
  }
}
