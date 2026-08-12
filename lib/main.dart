import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // <-- استيراد ضروري لتهيئة Firebase
import 'screens/auth_gate.dart'; // <-- استيراد AuthGate فقط
import 'utils/error_reporter.dart';
import 'widgets/error_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Firebase Auth (Refactored)', // تغيير العنوان قليلاً
      theme: ThemeData(
        // يمكنك الاحتفاظ ببعض التخصيصات العامة هنا
        // أو جعلها بسيطة جداً والسماح لكل شاشة بتحديد نمطها
        // استخدام السمة الفاتحة كنقطة بداية
        brightness: Brightness.light,
        primarySwatch: Colors.blue, // العودة لـ primarySwatch إذا فضلت
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blue,
        ), // يمكن استخدامه بدلاً من seedColor
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3:
            false, // العودة إلى Material 2 إذا كان هو أساس تصميمك الأصلي
      ),
      // تهيئة Firebase قبل الوصول إلى AuthGate
      home: const _FirebaseInitializer(child: AuthGate()),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// يهيئ Firebase ويعرض شاشة خطأ قابلة لإعادة المحاولة إذا فشلت التهيئة،
/// بدلاً من ترك الاستثناء يوقف التطبيق على شاشة فارغة.
class _FirebaseInitializer extends StatefulWidget {
  final Widget child;

  const _FirebaseInitializer({required this.child});

  @override
  State<_FirebaseInitializer> createState() => _FirebaseInitializerState();
}

class _FirebaseInitializerState extends State<_FirebaseInitializer> {
  late Future<FirebaseApp> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = _initializeFirebase();
  }

  Future<FirebaseApp> _initializeFirebase() {
    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).onError<Object>((error, stackTrace) {
      reportError(error, stackTrace, context: 'Firebase.initializeApp');
      throw error;
    });
  }

  void _retry() {
    setState(() {
      _initialization = _initializeFirebase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorScreen(
            message: 'تعذّر تهيئة التطبيق. تحقق من اتصالك ثم أعد المحاولة.',
            details: '${snapshot.error}',
            onRetry: _retry,
          );
        }

        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return widget.child;
      },
    );
  }
}
