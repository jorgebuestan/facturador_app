import 'package:facturador_app/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'helpers/DatabaseHelper.dart';
import 'screens/factura_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await DatabaseHelper.resetDatabase(); // SOLO PARA DESARROLLO, ELIMINAR CUANDO SEA PARA PRODUCCIÓN  
  runApp(FacPlusApp());
}

class FacPlusApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FacPlus',
      debugShowCheckedModeBanner: false,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => DashboardScreen());
          case '/factura':
            return MaterialPageRoute(builder: (_) => FacturaScreen());
          default:
            return MaterialPageRoute(builder: (_) => WelcomeScreen());
        }
      },
      home: FutureBuilder<bool>(
        future: isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: Center(child: CircularProgressIndicator()));
          } else if (snapshot.hasData && snapshot.data == true) {
            return DashboardScreen(); // navegación directa
          } else {
            return WelcomeScreen();
          }
        },
      ),
    );
  }

  Future<bool> isLoggedIn() async {
    final db = await DatabaseHelper.database;
    final result = await db.query('auth', limit: 1);
    return result.isNotEmpty && result.first['token'] != null;
  }
}
