import 'dart:async';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/screens/dasboard.dart';
import 'package:facturador_app/features/auth/screen/login_screen.dart';
import 'package:facturador_app/features/auth/screen/welcome_screen.dart';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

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
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => DashboardScreen(),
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

      Logger().i(
        ' Redirecting: isLoggedIn: $isLoggedIn, '
        'isGoingToWelcome: $isGoingToWelcome, '
        'isGoingToLogin: $isGoingToLogin',
      );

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
