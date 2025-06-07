import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/navigation/app_router.dart';
import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize shared preferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Initialize API client
  final apiClient = ApiClient();

  // Initialize repositories
  final authRepository = AuthRepository(
    apiClient: apiClient,
    sharedPreferences: sharedPreferences,
  );
  runApp(FacPlusApp(authRepository: authRepository));
}

class FacPlusApp extends StatelessWidget {
  final AuthRepository authRepository;
  const FacPlusApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => InternetConnectionBloc(),
          lazy: false, // Asegúrate de que el BLoC se cree inmediatamente
        ),
        BlocProvider(
          create:
              (context) =>
                  AuthBloc(authRepository: authRepository)
                    ..add(CheckAuthEvent()),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: appRouter,
        title: 'FacPlus',
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
