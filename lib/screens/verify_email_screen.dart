import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// تُعرض للمستخدم الذي سجّل الدخول لكن لم يتحقق من بريده الإلكتروني بعد.
class VerifyEmailScreen extends StatefulWidget {
  final AuthService authService;

  const VerifyEmailScreen({required this.authService, super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isLoading = false;
  String? _message;

  Future<void> _resendVerification() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });
    final error = await widget.authService.sendEmailVerification();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _message = error ?? 'تم إرسال رسالة التحقق. تفقد بريدك الإلكتروني.';
    });
  }

  Future<void> _checkVerified() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });
    final verified = await widget.authService.reloadCurrentUser();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _message = verified ? null : 'لم يتم التحقق من البريد الإلكتروني بعد.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.authService.currentUser?.email ?? '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تأكيد البريد الإلكتروني'),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'تسجيل الخروج',
              icon: const Icon(Icons.logout),
              onPressed: _isLoading ? null : widget.authService.signOut,
            ),
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.mark_email_unread_outlined,
                  size: 72,
                  color: Colors.blue,
                ),
                const SizedBox(height: 20),
                Text(
                  'أرسلنا رسالة تحقق إلى $email.\n'
                  'يرجى تأكيد بريدك الإلكتروني قبل استخدام التطبيق.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (_message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                if (_isLoading)
                  const CircularProgressIndicator()
                else ...[
                  ElevatedButton(
                    onPressed: _checkVerified,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                    ),
                    child: const Text('لقد أكملت التحقق'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _resendVerification,
                    child: const Text('إعادة إرسال رسالة التحقق'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
