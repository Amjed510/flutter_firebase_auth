import 'package:flutter/material.dart';

// زر الإرسال الذي يتحول إلى مؤشر تحميل أثناء تنفيذ العملية
class AuthSubmitButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final bool isLoading;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    required this.label,
    required this.backgroundColor,
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      child: Text(label),
    );
  }
}
