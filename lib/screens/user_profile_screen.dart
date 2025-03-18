import 'package:flutter/material.dart';
import '../widgets/custom_list_item.dart';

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
              width: double.infinity,
              color: Color(0xFF10075B), // Color azul oscuro
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Texto "Perfil"
                  Text(
                    'Perfil',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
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
                  Positioned(
                    right: 20,
                    child: Image.asset(
                      'assets/images/ayuda.png',
                      width: 35,
                      height: 35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            // Parte del perfil del usuario
            Container(
              color: Colors.white, // Fondo blanco
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo de la empresa
                  Image.asset(
                    'assets/images/logo.png',
                    width: 200,
                    height: 200,
                  ),
                  SizedBox(height: 25),
                  // Label Nombre del usuario
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Alejandro Javier Peralta Salcedo',
                      style: TextStyle(
                        color: Color(0xFF10075B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
                ],
              ),
            ),
            // Parte inferior (1.5/7 de la pantalla)
            Container(
              color: Color(0xFFCDE3FF), // Color azul claro
              padding: EdgeInsets.only(top: 30, left: 30, right: 30),
              child: Column(
                children: [
                  // Primera viñeta (con border radius en la parte superior)
                  CustomListItem(
                    text: 'Cuenta',
                    isFirst: true,
                    isBold: true, // Texto en negrita
                    textLeftPadding: 30, // Margen izquierdo personalizado
                    iconRightPadding: 15, // Margen derecho personalizado
                    itemHeight: 75, // Altura personalizada
                    onTap: () {
                      print('Viñeta 1 presionada');
                    },
                  ),
                  // Viñetas intermedias (sin border radius)
                  CustomListItem(
                    text: 'Seguridad',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 2 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'Registros',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 3 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'Generar comprobantes',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 4 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'Reportes',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 5 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'No Autorizadas',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 6 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'Subscripción',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 7 presionada');
                    },
                  ),
                  CustomListItem(
                    text: 'Servicio y Asistencia',
                    isBold: true, // Texto normal
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 8 presionada');
                    },
                  ),
                  // Última viñeta (con border radius en la parte inferior)
                  CustomListItem(
                    text: 'Políticas de privacidad',
                    isLast: true,
                    isBold: true,
                    textLeftPadding: 30,
                    iconRightPadding: 15,
                    itemHeight: 75,
                    onTap: () {
                      print('Viñeta 9 presionada');
                    },
                  ),
                  SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}