import 'package:flutter/material.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'welcome_fak_plus_screen.dart'; // Importa la nueva pantalla

class LoginEmailScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Parte superior (1/7 de la pantalla)
          Expanded(
            flex: 10,
            child: Container(
              color: Color(0xFF00BCE2), // Color azul claro
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Logo centrado
                  Image.asset(
                    'assets/images/logo.png',
                    width: double.infinity, // Tamaño del logo
                    height: 100,
                  ),
                  // Icono de regreso (flecha a la izquierda)
                  Positioned(
                    left: 5, // Margen izquierdo
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context); // Regresar a la pantalla anterior
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Parte central (4.5/7 de la pantalla)
          Expanded(
            flex: 45, // 4.5/7 de la pantalla
            child: Container(
              color: Colors.white, // Fondo blanco
              child: Center( // Centra el contenido verticalmente
                child: ListView(
                  shrinkWrap: true, // Ajusta el tamaño del ListView al contenido
                  physics: ClampingScrollPhysics(), // Desplazamiento suave
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // Label "INGRESA TU CORREO" (alineado a la izquierda)
                    Align(
                      alignment: Alignment.centerLeft, // Alinear a la izquierda
                      child: Text(
                        'INGRESA TU CORREO',
                        style: TextStyle(
                          color: Color(0xFF303030), // Color del texto
                          fontSize: 12,
                          fontWeight: FontWeight.bold, // Negrita
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // Campo de texto para el correo
                    CustomTextField(
                      hintText: 'Correo electrónico',
                      lineColor: Color(0xFF7B7B7B), // Color de la línea
                      textColor: Color(0xFF303030), // Color del texto
                    ),
                    SizedBox(height: 30),
                    // Label "INGRESA TU CONTRASEÑA" (alineado a la izquierda)
                    Align(
                      alignment: Alignment.centerLeft, // Alinear a la izquierda
                      child: Text(
                        'INGRESA TU CONTRASEÑA',
                        style: TextStyle(
                          color: Color(0xFF303030), // Color del texto
                          fontSize: 12,
                          fontWeight: FontWeight.bold, // Negrita
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // Campo de texto para la contraseña
                    CustomTextField(
                      hintText: 'Contraseña',
                      lineColor: Color(0xFF7B7B7B), // Color de la línea
                      textColor: Color(0xFF303030), // Color del texto
                      obscureText: true, // Ocultar texto (para contraseña)
                    ),
                    SizedBox(height: 10),
                    // Texto "¿Olvidaste tu contraseña?" (alineado a la derecha)
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          // Acción al presionar (por ahora no hace nada)
                        },
                        child: Text(
                          '¿Olvidaste tu contraseña?',
                          style: TextStyle(
                            color: Color(0xFFB7B7B7), // Color del texto
                            decoration: TextDecoration.underline, // Subrayado
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 60),
                    // Botón "INGRESAR"
                    CustomButton(
                      text: 'INGRESAR',
                      backgroundColor: Color(0xFF00BCE2), // Color del botón
                      textColor: Colors.white, // Texto blanco
                      onPressed: () {
                        // Navegar a la pantalla de bienvenida de FAC PLUS
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => WelcomeFakPlusScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Parte inferior (1.5/7 de la pantalla)
          Expanded(
            flex: 15, // 1.5/7 de la pantalla
            child: Container(
              color: Color(0xFF10075B), // Color azul oscuro
            ),
          ),
        ],
      ),
    );
  }
}