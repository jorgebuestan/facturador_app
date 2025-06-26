import 'package:flutter/material.dart';
import 'package:facturador_app/features/screens/helpers/DatabaseHelper.dart';
import 'package:facturador_app/features/auth/screen/welcome_screen.dart';

class AuthHelper {
  /// Verifica si el token está vigente. Si no lo está, muestra alerta,
  /// elimina la sesión y regresa al WelcomeScreen.
  static Future<bool> checkTokenOrLogout(BuildContext context) async {
    final db = await DatabaseHelper.database;
    final result = await db.query('auth', limit: 1);
    if (result.isEmpty) return false;

    final tokenTimestampStr = result.first['token_timestamp'] as String;
    final tokenTimestamp = DateTime.tryParse(tokenTimestampStr);
    if (tokenTimestamp == null) {
      await db.delete('auth');
      await db.delete('user');
      await _showExpiredDialog(context);
      return false;
    }
    final now = DateTime.now();
    final expiry = tokenTimestamp.add(Duration(hours: 24));
    if (now.isAfter(expiry)) {
      await db.delete('auth');
      await db.delete('user');
      await _showExpiredDialog(context);
      return false;
    }
    return true;
  }

  static Future<void> _showExpiredDialog(BuildContext context) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dContext) => AlertDialog(
            title: Text("Sesión expirada"),
            content: Text(
              "Tu sesión ha expirado. Por favor, vuelve a iniciar sesión para continuar utilizando la aplicación.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dContext).pop();
                  // Limpia el stack y vuelve al WelcomeScreen
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => WelcomeScreen()),
                    (route) => false,
                  );
                },
                child: Text("Aceptar"),
              ),
            ],
          ),
    );
  }
}
