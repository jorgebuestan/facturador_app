import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isBold;
  final double fontSize; // Nuevo parámetro para tamaño de texto

  CustomButton({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    required this.onPressed,
    this.isBold = false,
    this.fontSize = 16, // Valor predeterminado de 16
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(icon, color: textColor),
          if (icon != null)
            SizedBox(width: 10),
          isBold
              ? Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Iniciar sesión con ',
                        style: TextStyle(
                          color: textColor,
                          fontSize: fontSize, // Aplicar tamaño al texto
                        ),
                      ),
                      TextSpan(
                        text: 'Correo',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: fontSize, // Aplicar tamaño al texto
                        ),
                      ),
                    ],
                  ),
                )
              : Text(
                  text,
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontSize, // Aplicar tamaño al texto
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
        ],
      ),
    );
  }
}