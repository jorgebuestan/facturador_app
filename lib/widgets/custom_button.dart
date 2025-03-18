import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isBold; // Nuevo parámetro para negrita

  CustomButton({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    required this.onPressed,
    this.isBold = false, // Valor predeterminado
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10), // Bordes redondeados
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Ajusta el tamaño del Row al contenido
        children: [
          if (icon != null) // Si se proporciona un ícono, lo mostramos
            Icon(icon, color: textColor),
          if (icon != null)
            SizedBox(width: 10), // Espacio entre el ícono y el texto
          isBold
              ? Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Iniciar sesión con ',
                        style: TextStyle(color: textColor),
                      ),
                      TextSpan(
                        text: 'Correo',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold, // Negrita para "Correo"
                        ),
                      ),
                    ],
                  ),
                )
              : Text(
                  text,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                  ),
                ),
        ],
      ),
    );
  }
}