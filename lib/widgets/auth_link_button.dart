import 'package:flutter/material.dart';

// زر نصي للتنقل بين شاشتي الدخول والتسجيل، يُعطّل أثناء التحميل
class AuthLinkButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthLinkButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white.withValues(alpha: 0.9),
      ),
      child: Text(label),
    );
  }
}
