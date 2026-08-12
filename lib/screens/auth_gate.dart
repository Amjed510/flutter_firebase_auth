import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart'; // <-- استيراد خدمة المصادقة
import '../utils/error_reporter.dart';
import '../widgets/error_screen.dart';
import './login_screen.dart'; // <-- استيراد شاشة تسجيل الدخول
import 'home_screen.dart'; // <-- استيراد شاشة النجاح

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // إنشاء الخدمة مرة واحدة حتى لا تُعاد تهيئة الـ Stream مع كل إعادة بناء
  final AuthService _authService = AuthService();
  int _streamAttempt = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      key: ValueKey(_streamAttempt),
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        // فشل مراقبة حالة المصادقة: يجب إبلاغ المستخدم بدل إظهار شاشة الدخول
        if (snapshot.hasError) {
          reportError(
            snapshot.error!,
            snapshot.stackTrace,
            context: 'authStateChanges stream',
          );
          return ErrorScreen(
            message: 'تعذّر التحقق من حالة تسجيل الدخول.',
            details: '${snapshot.error}',
            onRetry: () => setState(() => _streamAttempt++),
          );
        }

        // انتظار البيانات
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // المستخدم مسجل الدخول
        if (snapshot.hasData) {
          // تمرير الخدمة للشاشة التالية إذا كانت بحاجتها (مثل تسجيل الخروج)
          return HomeScreen(authService: _authService);
        }

        // المستخدم غير مسجل الدخول
        return LoginScreen(authService: _authService);
      },
    );
  }
}
