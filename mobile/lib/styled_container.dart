import 'package:flutter/material.dart';

class StyledContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final double borderRadius;
  final Color borderColor;
  final double shadowOpacity;
  final double shadowBlur;
  final Offset shadowOffset;

  const StyledContainer({
    super.key,
    required this.child,
    this.margin,
    this.height,
    this.padding = const EdgeInsets.all(20.0),
    this.backgroundColor = Colors.white,
    this.borderRadius = 16.0,
    this.borderColor = const Color(0xFFE0E0E0),
    this.shadowOpacity = 0.05,
    this.shadowBlur = 6.0,
    this.shadowOffset = const Offset(0, 3),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(shadowOpacity),
            blurRadius: shadowBlur,
            spreadRadius: shadowBlur * 0.1,
            offset: shadowOffset,
          )
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}