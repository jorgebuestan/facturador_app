import 'package:facturador_app/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/factura_screen.dart';
import 'screens/notacredito_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; 
import 'helpers/DatabaseHelper.dart';
import 'observers/global_navigator_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  // await DatabaseHelper.resetDatabase();  
  runApp(FacPlusApp());
}

class FacPlusApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FacPlus',
      debugShowCheckedModeBanner: false,

      // DatePicker y otros widgets localizados
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'), // español
        Locale('en', 'US'), // inglés (opcional)
      ],
      locale: Locale('es', 'ES'), // Fuerza el idioma a español

      navigatorObservers: [GlobalNavigatorObserver()],

      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => DashboardScreen());
          case '/factura':
            return MaterialPageRoute(builder: (_) => FacturaScreen());
          case '/notaCredito':
            return MaterialPageRoute(builder: (_) => NotaCreditoScreen());
          default:
            return MaterialPageRoute(builder: (_) => WelcomeScreen());
        }
      },
      home: WelcomeScreen(), // SIEMPRE muestra el WelcomeScreen
    );
  }
}