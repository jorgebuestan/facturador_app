import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import '../helpers/DatabaseHelper.dart';
import '../../app/shared/widgets/custom_button.dart';
import 'loading_screen.dart';
import '../helpers/sync_helper.dart';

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
              onPressed: () async {
                bool loggedIn = await isLoggedIn();
                if (loggedIn) {
                  // Sincronización parcial y luego dashboard
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => LoadingScreen(
                            mode: LoadingMode.partial,
                            onLoad: (updateProgress) async {
                              await SyncHelper.synchronize(
                                SyncType.partial,
                                (double p) => updateProgress(p),
                              );
                            },
                          ),
                    ),
                  );
                  if (result == true && context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => DashboardScreen()),
                    );
                  }
                } else {
                  // Flujo habitual: login
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                  );
                }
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
