import 'dart:async';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/features/auth/screen/login_screen.dart';
import 'package:facturador_app/features/auth/screen/welcome_screen.dart';
import 'package:facturador_app/features/clientes/components/add_edit_cliente.dart';
import 'package:facturador_app/features/clientes/screen/cliente_screen.dart';
import 'package:facturador_app/features/dashboard/screens/home_screen.dart';
import 'package:facturador_app/features/facturas/screens/factura_screen.dart';
import 'package:facturador_app/features/facturas/Listar/screens/listado_factura.dart';
import 'package:facturador_app/features/registros/screens/registros_screen.dart';
import 'package:facturador_app/features/screens/perfil_screen.dart';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

class AppRouter {
  final AuthBloc authBloc;
  AppRouter({required this.authBloc});

  GoRouter get router => _router;
  late final _router = GoRouter(
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    initialLocation: '/dashboard',
    routes: [
      GoRoute(path: '/welcome', builder: (context, state) => WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
      GoRoute(path: '/dashboard', builder: (context, state) => HomeScreen()),
      GoRoute(path: '/factura', builder: (context, state) => FactScreen()),
      GoRoute(path: '/perfil', builder: (context, state) => PerfilScreen()),

      GoRoute(
        path: '/factura/listar',
        builder: (context, state) => FacturasListadoScreen(),
      ),

      GoRoute(
        path: '/clientes',
        builder: (context, state) => ClienteListScreen(),
      ),
      GoRoute(
        path: '/registros',
        builder: (_, state) {
          final initialTab = state.extra as int? ?? 0;
          return RegistrosScreen(initialTabIndex: initialTab);
        },
      ),
      GoRoute(
        path: '/clients/edit',
        builder: (context, state) {
          final cliente =
              state.extra as ClienteModel?; // Puede ser nulo si se está creando
          return AddEditClientScreen(cliente: cliente);
        },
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
