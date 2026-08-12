import 'package:firebase_auth/firebase_auth.dart';

import '../utils/error_reporter.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // للوصول السهل إلى النسخة الحالية (إذا احتجت إليها في مكان آخر)
  FirebaseAuth get firebaseAuthInstance => _firebaseAuth;

  // Stream لمراقبة تغييرات حالة المصادقة للمستخدم
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // دالة تسجيل الدخول
  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null; // نجاح، لا يوجد خطأ
    } on FirebaseAuthException catch (e, stackTrace) {
      // ترجمة أخطاء Firebase إلى رسائل مفهومة للمستخدم
      return _mapFirebaseAuthExceptionToMessage(e, stackTrace, 'signIn');
    } catch (e, stackTrace) {
      reportError(e, stackTrace, context: 'signInWithEmailAndPassword');
      return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  // دالة تسجيل مستخدم جديد
  Future<String?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null; // نجاح، لا يوجد خطأ
    } on FirebaseAuthException catch (e, stackTrace) {
      // ترجمة أخطاء Firebase إلى رسائل مفهومة للمستخدم
      return _mapFirebaseAuthExceptionToMessage(e, stackTrace, 'signUp');
    } catch (e, stackTrace) {
      reportError(e, stackTrace, context: 'createUserWithEmailAndPassword');
      return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
    }
  }

  /// تسجيل الخروج. تُرجع رسالة خطأ عند الفشل و `null` عند النجاح،
  /// حتى تتمكن الواجهة من إبلاغ المستخدم بأن الجلسة لا تزال مفتوحة.
  Future<String?> signOut() async {
    try {
      await _firebaseAuth.signOut();
      return null;
    } on FirebaseAuthException catch (e, stackTrace) {
      return _mapFirebaseAuthExceptionToMessage(e, stackTrace, 'signOut');
    } catch (e, stackTrace) {
      reportError(e, stackTrace, context: 'signOut');
      return 'تعذّر تسجيل الخروج. يرجى المحاولة مرة أخرى.';
    }
  }

  // دالة مساعدة لترجمة استثناءات Firebase Auth
  String _mapFirebaseAuthExceptionToMessage(
    FirebaseAuthException e,
    StackTrace stackTrace,
    String operation,
  ) {
    reportError(e, stackTrace, context: '$operation failed (${e.code})');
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
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب. تواصل مع الدعم.';
      case 'too-many-requests':
        return 'تم حظر المحاولات مؤقتاً بسبب تكرارها. حاول لاحقاً.';
      // أضف حالات أخرى حسب الحاجة
      default:
        return 'حدث خطأ أثناء المصادقة (${e.code}). حاول مرة أخرى.';
    }
  }
}
