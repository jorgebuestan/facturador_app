import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/shared/widgets/custom_button.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFF9600),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo_azul_blanco.png',
              width: 250,
              height: 150,
            ),
            SizedBox(height: 5),
            CustomButton(
              text: 'INGRESAR',
              backgroundColor: Color(0xFF10075B),
              textColor: Colors.white,
              onPressed: () {
                context.go('/dashboard');
              },
            ),
          ],
        ),
      ),
    );
  }
}
