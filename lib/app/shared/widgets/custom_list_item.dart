import 'package:flutter/material.dart';

class CustomListItem extends StatelessWidget {
  final String text;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;
  final bool isBold; // Para texto en negrita
  final double textLeftPadding; // Margen izquierdo del texto
  final double iconRightPadding; // Margen derecho del ícono
  final double itemHeight; // Altura del CustomListItem

  CustomListItem({
    required this.text,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
    this.isBold = false, // Por defecto, el texto no está en negrita
    this.textLeftPadding = 20, // Margen izquierdo predeterminado
    this.iconRightPadding = 20, // Margen derecho predeterminado
    this.itemHeight = 50, // Altura predeterminada
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: itemHeight, // Altura personalizada
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: isFirst ? Radius.circular(10) : Radius.zero,
            bottom: isLast ? Radius.circular(10) : Radius.zero,
          ),
          border: Border(
            bottom: isLast
                ? BorderSide.none // Sin borde inferior en la última viñeta
                : BorderSide(
                    color: Color(0xFF7B7B7B),
                    width: 1,
                  ),
          ),
        ),
        child: Stack(
          children: [
            // Texto alineado a la izquierda
            Positioned(
              left: textLeftPadding, // Margen izquierdo personalizado
              top: 0,
              bottom: 0,
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(
                    color: Color(0xFF10075B),
                    fontSize: 16,
                    fontWeight: isBold ? FontWeight.bold : FontWeight.normal, // Negrita opcional
                  ),
                ),
              ),
            ),
            // Ícono de ">" alineado a la derecha
            Positioned(
              right: iconRightPadding, // Margen derecho personalizado
              top: 0,
              bottom: 0,
              child: Center(
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: Color(0xFF10075B),
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}