import 'package:flutter/material.dart';

// بطاقة بحواف دائرية تُستخدم في أقسام الشاشة الرئيسية
class RoundedCard extends StatelessWidget {
  final Widget child;
  final double elevation;
  final double borderRadius;
  final Clip clipBehavior;
  final EdgeInsetsGeometry? padding;

  const RoundedCard({
    required this.child,
    this.elevation = 2,
    this.borderRadius = 10,
    this.clipBehavior = Clip.none,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: clipBehavior,
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}
