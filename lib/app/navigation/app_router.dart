import 'package:facturador_app/app/shared/screens/dasboard.dart';
import 'package:facturador_app/features/dashboard/home_screen.dart';
import 'package:facturador_app/features/screens/login_screen.dart';

import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  // La ruta inicial de la aplicación.
  initialLocation: '/welcome',

  // Lista de todas las rutas principales de la aplicación.
  routes: [
    // Ruta para la pantalla de bienvenida que valida el token.
    GoRoute(path: '/welcome', builder: (context, state) => HomeScreen()),

    // Ruta para la pantalla de inicio de sesión.
    GoRoute(path: '/login', builder: (context, state) => LoginScreen()),

    // Ruta para el Dashboard, el corazón de la app autenticada.
    GoRoute(path: '/dashboard', builder: (context, state) => DashboardScreen()),
  ],
);
