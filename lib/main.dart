import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/navigation/app_router.dart';
import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize secure storage
  const secureStorage = FlutterSecureStorage();

  // Initialize API client
  final apiClient = ApiClient(secureStorage: secureStorage);

  // Initialize repositories
  final authRepository = AuthRepository(
    apiClient: apiClient,
    secureStorage: secureStorage,
  );
  runApp(FacPlusApp(authRepository: authRepository));
}

class FacPlusApp extends StatelessWidget {
  final AuthRepository authRepository;
  const FacPlusApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: authRepository)],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => InternetConnectionBloc(),
            lazy: false, // Asegúrate de que el BLoC se cree inmediatamente
          ),
          BlocProvider(
            create:
                (context) =>
                    AuthBloc(authRepository: context.read<AuthRepository>())
                      ..add(AuthCheckRequested()),
          ),
        ],
        child: Builder(
          builder: (context) {
            final authBloc = context.read<AuthBloc>();
            return MaterialApp.router(
              routerConfig: AppRouter(authBloc: authBloc).router,
              title: 'FacPlus',
              debugShowCheckedModeBanner: false,
            );
          },
        ),
      ),
    );
  }
}
