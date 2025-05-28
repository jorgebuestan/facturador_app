import 'package:facturador_app/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/factura_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: WelcomeScreen(), // SIEMPRE muestra el WelcomeScreen
    );
  }
}