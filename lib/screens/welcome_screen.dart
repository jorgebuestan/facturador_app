import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import '../helpers/DatabaseHelper.dart';
import '../widgets/custom_button.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFF9600), // Fondo naranja fuerte
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/images/logo_azul_blanco.png',
              width: 250, // Tamaño del logo
              height: 150,
            ),
            // Texto "BIENVENIDO A FAC PLUS"
            SizedBox(height: 5), // Espacio antes del botón
            // Botón para continuar
            CustomButton(
              text: 'INGRESAR',
              backgroundColor: Color(0xFF10075B), // Color #10075b
              textColor: Colors.white,
              onPressed: () async {
                bool loggedIn = await isLoggedIn();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => loggedIn ? DashboardScreen() : LoginScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> isLoggedIn() async {
    final db = await DatabaseHelper.database;
    final result = await db.query('auth', limit: 1);
    return result.isNotEmpty && result.first['token'] != null;
  }
}