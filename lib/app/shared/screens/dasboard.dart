import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/shared/screens/internet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Una bandera para saber si la pantalla modal de "sin internet" ya está visible.
  bool _isOfflineScreenShowing = false;

  @override
  Widget build(BuildContext context) {
    // Envolvemos nuestro Scaffold con el BlocListener.
    // Solo escucha, no reconstruye la UI del dashboard.
    return BlocListener<InternetConnectionBloc, InternetConnectionState>(
      listener: (context, state) {
        final hasConnection = state is InternetChanged && state.status;

        if (!hasConnection && !_isOfflineScreenShowing) {
          // Si NO hay conexión y la pantalla modal NO está visible...
          // 1. Marcamos que la vamos a mostrar.
          setState(() {
            _isOfflineScreenShowing = true;
          });
          // 2. Mostramos la pantalla de "Sin Internet" como una ruta modal.
          // `push` la pone encima de todo.
          showInternetErrorModal(context).then((_) {
            setState(() {
              _isOfflineScreenShowing = false;
            });
          });
        } else if (hasConnection && _isOfflineScreenShowing) {
          // Si SÍ hay conexión y la pantalla modal SÍ está visible...
          // 1. La cerramos.
          Navigator.of(context, rootNavigator: true).pop();
          // 2. La bandera se reseteará en el .then de arriba.
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          // ... tu lógica de logout, etc.
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- Tus botones de navegación ---
              ElevatedButton(
                onPressed: () {
                  // Navegas a la pantalla de usuarios
                  context.push(
                    '/users',
                  ); // Usamos push para que se ponga sobre el dashboard
                },
                child: const Text('Gestionar Usuarios'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Navegas a la pantalla de productos
                  context.push('/products');
                },
                child: const Text('Gestionar Productos'),
              ),
              // ... más botones
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showInternetErrorModal(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) {
      return const InternetDisconnectedDialog();
    },
  );
}
