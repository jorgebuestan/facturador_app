import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import 'welcome_screen.dart';

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Obtener el tamaño de la pantalla
    final screenWidth = MediaQuery.of(context).size.width;

    // Calcular el tamaño del logo como un porcentaje del ancho de la pantalla
    final logoSize = screenWidth * 0.5; // 50% del ancho de la pantalla

    return Scaffold(
      backgroundColor: Color(0xFF00BCE2), // Fondo azul claro
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png', // Ruta del logo
              width: logoSize, // Tamaño dinámico
              height: logoSize,
            ),
            SizedBox(height: 20), // Espacio entre el logo y el botón
            CustomButton(
              text: 'INGRESAR',
              backgroundColor: Color(0xFF10075B), // Color del botón
              textColor: Colors.white, // Texto blanco
              onPressed: () {
                // Navegar a la siguiente pantalla
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WelcomeScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}