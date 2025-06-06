import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/shared/screens/internet_screen.dart';
import 'package:facturador_app/features/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/screens/dashboard_screen.dart';
import 'features/screens/factura_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'features/helpers/DatabaseHelper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.resetDatabase();
  runApp(FacPlusApp());
}

class FacPlusApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InternetConnectionBloc>(
          create: (context) => InternetConnectionBloc(),
        ),
      ],
      child: MaterialApp(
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

        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/dashboard':
              return MaterialPageRoute(builder: (_) => WelcomeScreen());
            case '/factura':
              return MaterialPageRoute(builder: (_) => FacturaScreen());
            default:
              return MaterialPageRoute(builder: (_) => WelcomeScreen());
          }
        },
        home: BlocListener<InternetConnectionBloc, InternetConnectionState>(
          listener: (context, state) {
            if (state is InternetChanged) {
              if (state.status == true) {
                // Si hay conexión a Internet, redirige al home
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => WelcomeScreen()),
                  (route) => false,
                );
              } else {
                // Si no hay conexión, muestra la pantalla de error
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InternetScreen()),
                );
              }
            }
          },
          child: InternetScreen(),
        ),
        //SIEMPRE muestra el WelcomeScreen
      ),
    );
  }
}
