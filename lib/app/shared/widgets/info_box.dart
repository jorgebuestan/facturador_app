import 'package:flutter/material.dart';

class InfoBox extends StatelessWidget {
  final double height;
  final Color color;
  final Color? borderColor;
  final Widget child;

  InfoBox({
    required this.height,
    required this.color,
    this.borderColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
      ),
      child: Center(child: child),
    );
  }
}