import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final Widget? child; // NUEVO
  final VoidCallback onPressed;
  final bool isBold;
  final double fontSize;

  const CustomButton({
    this.text = "",
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    this.child, // NUEVO
    required this.onPressed,
    this.isBold = false,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final bool onlyIcon = icon != null && text.isEmpty && child == null;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: onlyIcon
            ? EdgeInsets.symmetric(horizontal: 0, vertical: 11)
            : EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        elevation: onlyIcon ? 0 : null,
        minimumSize: onlyIcon ? Size(48, 48) : null,
      ),
      child: child != null
          ? child
          : Row(
              mainAxisAlignment: onlyIcon ? MainAxisAlignment.center : MainAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    color: textColor,
                    size: onlyIcon ? 26 : 20,
                  ),
                if (icon != null && text.isNotEmpty) SizedBox(width: 10),
                if (text.isNotEmpty)
                  Flexible(
                    child: Text(
                      text,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: textColor,
                        fontSize: fontSize,
                        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}