import 'package:flutter/material.dart';

// حالة مشتركة لنماذج المصادقة: مفتاح النموذج، رسالة الخطأ ومؤشر التحميل
mixin AuthFormStateMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  String? errorMessage;
  bool isLoading = false;

  void showError(String message) {
    setState(() {
      errorMessage = message;
    });
  }

  // يتحقق من النموذج ثم ينفذ العملية مع إدارة التحميل ورسالة الخطأ
  // ويعيد true عند نجاح العملية دون أخطاء
  Future<bool> submit(Future<String?> Function() action) async {
    if (!formKey.currentState!.validate()) return false;
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final error = await action();

    if (!mounted) return false;
    setState(() {
      isLoading = false;
      errorMessage = error;
    });
    return error == null;
  }
}
