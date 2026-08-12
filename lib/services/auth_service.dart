import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // لاستخدام print في وضع الـ debug فقط

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // للوصول السهل إلى النسخة الحالية (إذا احتجت إليها في مكان آخر)
  FirebaseAuth get firebaseAuthInstance => _firebaseAuth;

  // Stream لمراقبة تغييرات حالة المصادقة للمستخدم
  Stream<User?> get authStateChanges => _firebaseAuth.userChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  // دالة تسجيل الدخول
  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null; // نجاح، لا يوجد خطأ
    } on FirebaseAuthException catch (e) {
      // ترجمة أخطاء Firebase إلى رسائل مفهومة للمستخدم
      return _mapFirebaseAuthExceptionToMessage(e);
    } catch (e) {
      if (kDebugMode) {
        // طباعة الأخطاء العامة فقط في وضع التصحيح
        print('General SignIn Error: $e');
      }
      return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  // دالة تسجيل مستخدم جديد
  Future<String?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // إرسال رسالة تحقق حتى لا يُستخدم بريد شخص آخر للوصول للتطبيق
      await credential.user?.sendEmailVerification();
      return null; // نجاح، لا يوجد خطأ
    } on FirebaseAuthException catch (e) {
      // ترجمة أخطاء Firebase إلى رسائل مفهومة للمستخدم
      return _mapFirebaseAuthExceptionToMessage(e);
    } catch (e) {
      if (kDebugMode) {
        print('General SignUp Error: $e');
      }
      return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  // إعادة إرسال رسالة التحقق من البريد الإلكتروني
  Future<String?> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return 'لا يوجد مستخدم مسجل الدخول.';
      await user.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        return 'تم إرسال عدد كبير من الطلبات. حاول مرة أخرى لاحقًا.';
      }
      return _mapFirebaseAuthExceptionToMessage(e);
    } catch (e) {
      if (kDebugMode) {
        print('General SendEmailVerification Error: $e');
      }
      return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  // تحديث بيانات المستخدم من السيرفر (للتأكد من حالة التحقق)
  Future<bool> reloadCurrentUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
      return _firebaseAuth.currentUser?.emailVerified ?? false;
    } catch (e) {
      if (kDebugMode) {
        print('Error reloading user: $e');
      }
      return false;
    }
  }

  // دالة تسجيل الخروج
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print("Error signing out: $e");
      }
      // يمكنك التعامل مع الخطأ هنا إذا أردت، مثل إظهار رسالة للمستخدم
      // throw Exception('Failed to sign out'); // أو رمي استثناء إذا كان الأمر خطيراً
    }
  }

  // دالة مساعدة لترجمة استثناءات Firebase Auth
  String _mapFirebaseAuthExceptionToMessage(FirebaseAuthException e) {
    if (kDebugMode) {
      print('Firebase Auth Error Code: ${e.code}');
    }
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جدًا (يجب أن تكون 6 أحرف على الأقل).';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صالحة.';
      case 'operation-not-allowed':
        return 'تسجيل الدخول بكلمة المرور غير مفعل في Firebase.';
      case 'network-request-failed':
        return 'فشل طلب الشبكة. تحقق من اتصالك بالإنترنت.';
      case 'too-many-requests':
        return 'تم حظر المحاولات مؤقتًا لكثرتها. حاول مرة أخرى لاحقًا.';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب.';
      // أضف حالات أخرى حسب الحاجة
      default:
        return 'حدث خطأ أثناء المصادقة (${e.code}). حاول مرة أخرى.';
    }
  }
}
