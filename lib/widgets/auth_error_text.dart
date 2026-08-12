import 'package:flutter/material.dart';

// رسالة الخطأ الظاهرة بتلاشٍ تدريجي أعلى أزرار المصادقة
class AuthErrorText extends StatelessWidget {
  final String? message;
  final Color color;

  const AuthErrorText({required this.message, required this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: message != null ? 1.0 : 0.0,
      child:
          message != null
              ? Padding(
                padding: const EdgeInsets.only(top: 15.0, bottom: 5.0),
                child: Text(
                  message!,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              )
              : const SizedBox.shrink(),
    );
  }
}
