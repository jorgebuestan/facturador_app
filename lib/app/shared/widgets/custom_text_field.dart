import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final Color lineColor;
  final Color textColor;
  final bool obscureText;

  CustomTextField({
    required this.hintText,
    required this.lineColor,
    required this.textColor,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscureText, // Para contraseñas
      style: TextStyle(color: textColor), // Color del texto
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: lineColor), // Color de la línea
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: lineColor), // Color de la línea
        ),
      ),
    );
  }
}