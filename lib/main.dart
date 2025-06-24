import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/navigation/app_router.dart';
import 'package:facturador_app/controller/api/api_client.dart';
import 'package:facturador_app/controller/repositories/auth_repository.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/establecimiento_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:facturador_app/controller/repositories/formaPago_repository.dart';
import 'package:facturador_app/controller/repositories/perfil_repository.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  final clienteRepository = ClienteRepository(apiClient: apiClient);
  final productosRepository = ProductosRepository(apiClient: apiClient);
  final puntosVentasRepository = PuntosVentasRepository(apiClient: apiClient);
  final formasPagoRepository = FormasPagoRepository(apiClient: apiClient);
  final facturaRepository = FacturaRepository(apiClient: apiClient);
  final establecimientoRepository = EstablecimientoRepository(
    apiClient: apiClient,
  );
  final perfilRepository = PerfilRepository(apiClient: apiClient);
  runApp(
    FacPlusApp(
      authRepository: authRepository,
      clienteRepository: clienteRepository,
      puntosVentasRepository: puntosVentasRepository,
      productosRepository: productosRepository,
      formasPagoRepository: formasPagoRepository,
      facturaRepository: facturaRepository,
      establecimientoRepository: establecimientoRepository,
      perfilRepository: perfilRepository,
    ),
  );
}

class FacPlusApp extends StatelessWidget {
  final AuthRepository authRepository;
  final ClienteRepository clienteRepository;
  final PuntosVentasRepository puntosVentasRepository;
  final ProductosRepository productosRepository;
  final FormasPagoRepository formasPagoRepository;
  final FacturaRepository facturaRepository;
  final EstablecimientoRepository establecimientoRepository;
  final PerfilRepository perfilRepository;
  const FacPlusApp({
    super.key,
    required this.authRepository,
    required this.clienteRepository,
    required this.puntosVentasRepository,
    required this.productosRepository,
    required this.formasPagoRepository,
    required this.facturaRepository,
    required this.establecimientoRepository,
    required this.perfilRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: clienteRepository),
        RepositoryProvider.value(value: puntosVentasRepository),
        RepositoryProvider.value(value: productosRepository),
        RepositoryProvider.value(value: formasPagoRepository),
        RepositoryProvider.value(value: facturaRepository),
        RepositoryProvider.value(value: establecimientoRepository),
        RepositoryProvider.value(value: perfilRepository),
      ],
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
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('es', 'ES'), // Español de España (puedes poner 'es', '')
                Locale('en', 'US'),
              ],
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
