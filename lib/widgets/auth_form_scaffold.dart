import 'package:flutter/material.dart';

// الهيكل المشترك لشاشات المصادقة: اتجاه RTL، شريط علوي، خلفية متدرجة ونموذج قابل للتمرير
class AuthFormScaffold extends StatelessWidget {
  final String title;
  final Color appBarColor;
  final Gradient gradient;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final bool centerTitle;

  const AuthFormScaffold({
    required this.title,
    required this.appBarColor,
    required this.gradient,
    required this.formKey,
    required this.children,
    this.centerTitle = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: appBarColor,
          elevation: 0,
          centerTitle: centerTitle,
        ),
        body: Container(
          decoration: BoxDecoration(gradient: gradient),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 30.0,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
