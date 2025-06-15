import 'dart:async';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/features/auth/screen/login_screen.dart';
import 'package:facturador_app/features/auth/screen/welcome_screen.dart';
import 'package:facturador_app/features/clientes/screen/client_screen.dart';
import 'package:facturador_app/features/dashboard/screens/home_screen.dart';
import 'package:facturador_app/features/facturas/screens/fact_screen.dart';
import 'package:facturador_app/features/facturas/screens/factura_screen.dart';
import 'package:facturador_app/features/facturas/screens/new.dart';
import 'package:facturador_app/features/screens/nuevo_registro_screen.dart';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

class AppRouter {
  final AuthBloc authBloc;
  AppRouter({required this.authBloc});

  GoRouter get router => _router;
  late final _router = GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    initialLocation: '/welcome',
    routes: [
      GoRoute(path: '/welcome', builder: (context, state) => WelcomeScreen()),

      // Ruta para la pantalla de inicio de sesión.
      GoRoute(path: '/login', builder: (context, state) => LoginScreen()),

      // Ruta para el Dashboard, el corazón de la app autenticada.
      GoRoute(path: '/dashboard', builder: (context, state) => HomeScreen()),
      GoRoute(
        path: '/clientes',
        builder: (context, state) => ClientListScreen(),
      ),
      GoRoute(path: '/factura', builder: (context, state) => FactScreen()),
      GoRoute(
        path: '/registros',
        builder: (_, state) {
          final initialTab = state.extra as int? ?? 0;
          return NuevoRegistroScreen(initialTab: initialTab);
        },
      ),
      GoRoute(
        path: '/credito',
        builder: (context, state) => CreateInvoiceScreen(),
      ),
    ],
    redirect: (context, state) {
      final authState = authBloc.state;
      final isLoggedIn = authState is AuthAuthenticated;

      final isGoingToWelcome = state.uri.path == '/welcome';
      final isGoingToLogin = state.uri.path == '/login';

      if (isGoingToWelcome) {
        return null;
      }

      if (!isLoggedIn && !isGoingToLogin) {
        return '/login';
      }

      if (isLoggedIn && (isGoingToLogin || isGoingToWelcome)) {
        return '/dashboard';
      }

      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
