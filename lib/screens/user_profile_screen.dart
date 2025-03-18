import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'welcome_fak_plus_screen.dart';

class UserProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Encabezado (1/7 de la pantalla)
            Container(
              height: MediaQuery.of(context).size.height * 1 / 7, // 1/7 de la pantalla
              color: Color(0xFF10075B), // Color azul oscuro
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Texto "Perfil"
                  Text(
                    'Perfil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Icono de regreso (flecha a la izquierda)
                  Positioned(
                    left: 20, // Margen izquierdo
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context); // Regresar a la pantalla anterior
                      },
                    ),
                  ),
                  // Icono de pregunta (derecha)
                  Positioned(
                    right: 20, // Margen derecho
                    child: IconButton(
                      icon: Icon(Icons.question_mark_rounded, color: Colors.white),
                      onPressed: () {
                        // Acción al presionar el ícono de pregunta
                        print('Ícono de pregunta presionado');
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Parte central (4.5/7 de la pantalla)
            Container(
              height: MediaQuery.of(context).size.height * 4.5 / 7, // 4.5/7 de la pantalla
              color: Colors.white, // Fondo blanco
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Label "INGRESA TU CORREO" (alineado a la izquierda)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'INGRESA TU CORREO',
                      style: TextStyle(
                        color: Color(0xFF303030),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Campo de texto para el correo
                  CustomTextField(
                    hintText: 'Correo electrónico',
                    lineColor: Color(0xFF7B7B7B),
                    textColor: Color(0xFF303030),
                  ),
                  SizedBox(height: 30),
                  // Label "INGRESA TU CONTRASEÑA" (alineado a la izquierda)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'INGRESA TU CONTRASEÑA',
                      style: TextStyle(
                        color: Color(0xFF303030),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Campo de texto para la contraseña
                  CustomTextField(
                    hintText: 'Contraseña',
                    lineColor: Color(0xFF7B7B7B),
                    textColor: Color(0xFF303030),
                    obscureText: true, // Ocultar texto (para contraseña)
                  ),
                  SizedBox(height: 10),
                  // Texto "¿Olvidaste tu contraseña?" (alineado a la derecha)
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        // Acción al presionar (por ahora no hace nada)
                        print('¿Olvidaste tu contraseña?');
                      },
                      child: Text(
                        '¿Olvidaste tu contraseña?',
                        style: TextStyle(
                          color: Color(0xFFB7B7B7),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 60),
                  // Botón "INGRESAR"
                  CustomButton(
                    text: 'INGRESAR',
                    backgroundColor: Color(0xFF00BCE2),
                    textColor: Colors.white,
                    onPressed: () {
                      // Navegar a la pantalla de bienvenida de FAK PLUS
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => WelcomeFakPlusScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Parte inferior (1.5/7 de la pantalla)
            Container(
              height: MediaQuery.of(context).size.height * 1.5 / 7, // 1.5/7 de la pantalla
              color: Color(0xFF10075B), // Color azul oscuro
            ),
          ],
        ),
      ),
    );
  }
}