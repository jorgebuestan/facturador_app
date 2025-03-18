import 'package:flutter/material.dart';
import 'main_dashboard_screen.dart'; // Importar la nueva pantalla

class WelcomeFakPlusScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Temporizador para redirigir después de 3 segundos
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainDashboardScreen()),
      );
    });

    return Scaffold(
      backgroundColor: Color(0xFF10075B), // Fondo azul oscuro
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/images/logo.png',
              width: 150, // Tamaño del logo
              height: 150,
            ),
            SizedBox(height: 20), // Espacio entre el logo y el texto
            // Texto "BIENVENIDO A FAC PLUS"
            Text(
              'BIENVENIDO A FAC PLUS',
              style: TextStyle(
                color: Colors.white, // Color del texto
                fontSize: 16,
                fontWeight: FontWeight.bold, // Negrita
              ),
            ),
          ],
        ),
      ),
    );
  }
}