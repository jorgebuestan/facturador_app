import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import '../widgets/custom_button.dart';
// import 'loading_screen.dart';        // <- remuévelo si no usarás sync
// import '../helpers/sync_helper.dart'; // <- remuévelo si no usarás sync
import '../helpers/auth_storage.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF9600),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo_azul_blanco.png',
              width: 250,
              height: 150,
            ),
            const SizedBox(height: 5),
            CustomButton(
              text: 'INGRESAR',
              backgroundColor: const Color(0xFF10075B),
              textColor: Colors.white,
              onPressed: () async {
                final loggedIn = await isLoggedIn();

                if (loggedIn) {
                  // Flujo simple: ya hay token -> a Dashboard
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => DashboardScreen()),
                    );
                  }
                } else {
                  // Ir a Login
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => LoginScreen()),
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> isLoggedIn() async {
    final token = await AuthStorage.readToken();
    return token != null && token.isNotEmpty;
  }
}
