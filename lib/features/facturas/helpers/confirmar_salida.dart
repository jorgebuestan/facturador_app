import 'package:flutter/material.dart';

Future<bool> confirmarSalida(BuildContext context) async {
  final salir = await showDialog<bool>(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text('¿Seguro que desea Salir?'),
          content: Text('Si sales, se perderán todos los datos ingresados.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('Salir'),
            ),
          ],
        ),
  );
  return salir ?? false;
}
