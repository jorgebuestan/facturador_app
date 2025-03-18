import 'package:flutter/material.dart';

class MatrixBox extends StatelessWidget {
  final double size;
  final Color color;
  final Widget child;

  MatrixBox({
    required this.size,
    required this.color,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(child: child),
    );
  }
}