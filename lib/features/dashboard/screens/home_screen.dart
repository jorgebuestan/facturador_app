import 'dart:math';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/blocs/internet_conn/internet_connection_bloc.dart';
import 'package:facturador_app/app/shared/helpers/show_internal_error.dart';
import 'package:facturador_app/controller/models/auth_response.dart';
import 'package:facturador_app/core/utils/validators.dart';
import 'package:facturador_app/features/dashboard/widgets/drawer_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isOfflineScreenShowing = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthUnauthenticated) {
              context.go('/login');
            }
          },
        ),
        BlocListener<InternetConnectionBloc, InternetConnectionState>(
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
              context.pop();
              // 2. La bandera se reseteará en el .then de arriba.
            }
          },
        ),
      ],
      child: Scaffold(
        drawer: DrawerMenu(),
        backgroundColor: Colors.white,
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return _HomeBody(user: state.user);
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  final AuthResponse user;
  _HomeBody({required this.user});

  bool get isPremium => user.tipoPlan == 'PREMIUM';
  double get porcentajeConsumido =>
      (user.transaccionesTotales == 0)
          ? 0
          : user.transaccionesConsumidas / user.transaccionesTotales;

  String get fechaExpiracionPlan =>
      Validators.formatearFecha(user.fechaExpiracionPlan);
  String get fechaCaducidadFirma =>
      Validators.formatearFecha(user.fechaExpiracionFirma);
  bool get firmaExpirada => Validators.firmaExpirada(user.fechaExpiracionFirma);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Color(0xFF090452),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            bottom: 12,
            left: 16,
            right: 16,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: Image.asset(
                  'assets/images/facplus_icon.png',
                  height: 36,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'FACTURACIÓN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xFF090452),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  padding: EdgeInsets.all(16),
                  decoration:
                      isPremium
                          ? BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFB9F2FF),
                                Color(0xFFE0FFFF),
                                Color(0xFFD1EFFF),
                                Color(0xFFD8BFD8),
                                Color(0xFFAFEEEE),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Color(0xFFC0C0C0)),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xE6B9F2FF).withValues(alpha: 0.9),
                                blurRadius: 10,
                                spreadRadius: 0,
                              ),
                              BoxShadow(
                                color: Color(0xCCD8BFD8).withValues(alpha: 0.8),
                                blurRadius: 15,
                                spreadRadius: 0,
                              ),
                            ],
                          )
                          : BoxDecoration(
                            color: Color(0xFFE8F1FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                  child: Row(
                    children: [
                      isPremium
                          ? Expanded(
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Ilimitadas",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 40,
                                      color: Color(0xFF090452),
                                      shadows: [
                                        Shadow(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          offset: Offset(1, 1),
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Transacciones\ndisponibles",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF090452),
                                      fontWeight: FontWeight.w500,
                                      shadows: [
                                        Shadow(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          offset: Offset(1, 1),
                                          blurRadius: 2,
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          )
                          : Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CustomPaint(
                                  painter: DualColorCirclePainter(
                                    porcentajeConsumido: porcentajeConsumido,
                                    colorConsumido: Color(0xFFFF9600),
                                    colorDisponible: Color(0xFF090452),
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    user.transaccionesTotales <= 0
                                        ? '0'
                                        : '${user.transaccionesDisponibles}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Disponibles',
                                    style: TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                      if (!isPremium) ...[
                        SizedBox(width: 60),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${user.transaccionesConsumidas} Emitidas',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${user.transaccionesDisponibles} Disponibles',
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Color(0xFF090452)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text('Fecha de Expiración del Plan'),
                              SizedBox(height: 4),
                              Text(
                                fechaExpiracionPlan.isEmpty
                                    ? "Indefinido"
                                    : fechaExpiracionPlan,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFF090452)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text('Fecha de Caducidad de la Firma Electrónica'),
                        SizedBox(height: 4),
                        Text(
                          (fechaCaducidadFirma.isEmpty)
                              ? "Indefinido"
                              : firmaExpirada
                              ? "Firma expirada"
                              : fechaCaducidadFirma,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: firmaExpirada ? Colors.red : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      dashboardButton(
                        context,
                        'Nueva Factura',
                        'assets/images/nueva_factura.png',
                      ),
                      dashboardButton(
                        context,
                        'Registros',
                        'assets/images/registros.png',
                      ),
                      dashboardButton(
                        context,
                        'Nota de Crédito',
                        'assets/images/nota_credito.png',
                      ),
                      dashboardButton(
                        context,
                        'Guía de Remisión',
                        'assets/images/guia_remision.png',
                      ),
                      dashboardButton(
                        context,
                        'No Autorizados',
                        'assets/images/no_autorizados.png',
                      ),
                      dashboardButton(
                        context,
                        'Reportes',
                        'assets/images/reportes.png',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget dashboardButton(
    BuildContext context,
    String title,
    String imageAsset,
  ) {
    return ElevatedButton(
      onPressed: () {
        if (title == 'Nueva Factura') {
          context.push('/factura');
        } else if (title == 'Registros') {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => NuevoRegistroScreen()),
          // );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Funcionalidad "$title" aún no implementada'),
            ),
          );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFE8F1FA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: EdgeInsets.all(12),
        elevation: 0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(imageAsset, width: 60, height: 60),
          SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF090452),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// void _showLogoutDialog(BuildContext context) {
//   showDialog(
//     context: context,
//     builder:
//         (dialogContext) => AlertDialog(
//           title: const Text('Cerrar Sesión'),
//           content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
//           actions: [
//             TextButton(
//               onPressed: () => context.pop(),
//               child: const Text('Cancelar'),
//             ),
//             TextButton(
//               onPressed: () {
//                 context.pop();
//                 context.read<AuthBloc>().add(AuthLogoutRequested());
//               },
//               style: TextButton.styleFrom(foregroundColor: Colors.red),
//               child: const Text('Cerrar Sesión'),
//             ),
//           ],
//         ),
//   );
// }

Widget dashboardButton(BuildContext context, String title, String imageAsset) {
  return ElevatedButton(
    onPressed: () {
      if (title == 'Nueva Factura') {
        Navigator.pushNamed(context, '/factura');
      } else if (title == 'Registros') {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(builder: (context) => NuevoRegistroScreen()),
        // );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Funcionalidad "$title" aún no implementada')),
        );
      }
    },
    style: ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFE8F1FA),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: EdgeInsets.all(12),
      elevation: 0,
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(imageAsset, width: 60, height: 60),
        SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF090452),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

// CustomPainter para el círculo dual
class DualColorCirclePainter extends CustomPainter {
  final double porcentajeConsumido;
  final Color colorConsumido;
  final Color colorDisponible;

  DualColorCirclePainter({
    required this.porcentajeConsumido,
    required this.colorConsumido,
    required this.colorDisponible,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double strokeWidth = 8;
    double radius = (size.width / 2) - (strokeWidth / 2);

    final center = Offset(size.width / 2, size.height / 2);

    // Dibuja el fondo (color disponible)
    final availablePaint =
        Paint()
          ..color = colorDisponible
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * (1 - porcentajeConsumido),
      false,
      availablePaint,
    );

    // Dibuja el consumido encima
    final consumedPaint =
        Paint()
          ..color = colorConsumido
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2 + 2 * pi * (1 - porcentajeConsumido),
      2 * pi * porcentajeConsumido,
      false,
      consumedPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
