import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        Logger().i('WelcomeScreen listener triggered with state: $state');

        if (state is AuthLoading) {
          // Show loading indicator if needed
          CircularProgressIndicator();
        } else if (state is AuthAuthenticated) {
          // Navigate to home screen if authenticated
          context.go('/dashboard');
        } else if (state is AuthUnauthenticated) {
          // Stay on welcome screen if unauthenticated
          context.go('/login');
        } else if (state is AuthError) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
          context.go('/login');
        }
      },
      child: Scaffold(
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
              Text(
                'Bienvenido a Facturador Móvil',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
