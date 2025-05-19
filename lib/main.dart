import 'package:flutter/material.dart'; 
import 'screens/login_screen.dart';

void main() => runApp(FacPlusApp());

class FacPlusApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FacPlus',
      debugShowCheckedModeBanner: false,
      home: FacPulsMain(), // 
    );
  }
}

class FacPulsMain extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFF8C00), // Fondo naranja
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo y texto
            Column(
              children: [
                Image.asset(
                  'assets/images/logo_azul_blanco.png', // Cambia esto por el nombre de tu logo
                  height: 100,
                ),  
              ],
            ),
            SizedBox(height: 20),
            // Botón Ingresar
            ElevatedButton(
              onPressed: () {
                // Acción al presionar
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF090452), // Azul oscuro
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'INGRESAR', 
                style: TextStyle(color: Colors.white, fontSize: 16, letterSpacing: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
