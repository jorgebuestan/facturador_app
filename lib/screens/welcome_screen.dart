import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import 'login_email_screen.dart'; // Importa la nueva pantalla

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Obtener el tamaño de la pantalla
    final screenWidth = MediaQuery.of(context).size.width;

    // Calcular el tamaño del logo como un porcentaje del ancho de la pantalla
    final logoSize = screenWidth * 0.3; // 30% del ancho de la pantalla

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 8, // 80% de la pantalla (fondo blanco)
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png', // Logo de la empresa
                    width: logoSize, // Tamaño dinámico
                    height: logoSize,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'BIENVENIDO A FAC PLUS',
                    style: TextStyle(
                      color: Color(0xFF10075B), // Color del texto
                      fontSize: 15,
                      fontWeight: FontWeight.bold, // Texto en negrita
                    ),
                  ),
                  SizedBox(height: 20),
                  CustomButton(
                    text: 'Iniciar sesión con Correo',
                    backgroundColor: Color(0xFFCDE3FF), // Color del botón
                    textColor: Colors.black, // Texto negro
                    icon: Icons.email, // Ícono de correo
                    onPressed: () {
                      // Navegar a la pantalla de inicio de sesión con correo
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LoginEmailScreen()),
                      );
                    },
                    isBold: true, // Aplicar negrita a "Correo"
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2, // 20% de la pantalla (fondo azul oscuro)
            child: Container(
              color: Color(0xFF10075B),
            ),
          ),
        ],
      ),
    );
  }
}