import 'package:flutter/material.dart';
import '../dashboard/widgets/drawer_menu.dart';
import 'nuevo_registro_screen.dart';
import 'package:facturador_app/features/screens/helpers/DatabaseHelper.dart';
import 'dart:math';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int transaccionesDisponibles = 0;
  int transaccionesConsumidas = 0;
  int transaccionesTotales = 1;
  String tipoPlan = '';
  String fechaExpiracionPlan = '';
  String fechaCaducidadFirma = '';
  bool firmaExpirada = false;

  @override
  void initState() {
    super.initState();
    _loadAuthData();
  }

  Future<void> _loadAuthData() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    if (auth.isNotEmpty) {
      final row = auth.first;
      setState(() {
        transaccionesDisponibles =
            row['transacciones_disponibles'] is int
                ? row['transacciones_disponibles'] as int
                : int.tryParse(
                      row['transacciones_disponibles']?.toString() ?? '0',
                    ) ??
                    0;
        transaccionesConsumidas =
            row['transacciones_consumidas'] is int
                ? row['transacciones_consumidas'] as int
                : int.tryParse(
                      row['transacciones_consumidas']?.toString() ?? '0',
                    ) ??
                    0;
        transaccionesTotales =
            row['transacciones_totales'] is int
                ? row['transacciones_totales'] as int
                : int.tryParse(
                      row['transacciones_totales']?.toString() ?? '1',
                    ) ??
                    1;
        tipoPlan = row['tipo_plan']?.toString().toUpperCase() ?? '';
        fechaExpiracionPlan = _formatearFecha(row['fecha_expiracion_plan']);
        fechaCaducidadFirma = _formatearFecha(row['fecha_expiracion_firma']);
        firmaExpirada = _firmaExpirada(row['fecha_expiracion_firma']);
      });
    }
  }

  String _formatearFecha(dynamic fecha) {
    if (fecha == null || fecha.toString().isEmpty) return '';
    try {
      final date = DateTime.parse(fecha.toString());
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  bool _firmaExpirada(dynamic fechaFirma) {
    if (fechaFirma == null || fechaFirma.toString().isEmpty) return false;
    try {
      final dateFirma = DateTime.parse(fechaFirma.toString());
      final hoy = DateTime.now();
      return dateFirma.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    double porcentajeConsumido =
        (transaccionesTotales == 0)
            ? 0
            : transaccionesConsumidas / transaccionesTotales;

    bool isPremium = tipoPlan == "PREMIUM";

    return Scaffold(
      drawer: DrawerMenu(),
      backgroundColor: Colors.white,
      body: Builder(
        builder:
            (context) => Column(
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
                                    border: Border.all(
                                      color: Color(0xFFC0C0C0),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(
                                          0xE6B9F2FF,
                                        ).withValues(alpha: 0.9),
                                        blurRadius: 10,
                                        spreadRadius: 0,
                                      ),
                                      BoxShadow(
                                        color: Color(
                                          0xCCD8BFD8,
                                        ).withValues(alpha: 0.8),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Ilimitadas",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 40,
                                              color: Color(0xFF090452),
                                              shadows: [
                                                Shadow(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.7),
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
                                                  color: Colors.white
                                                      .withValues(alpha: 0.7),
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
                                            porcentajeConsumido:
                                                porcentajeConsumido,
                                            colorConsumido: Color(0xFFFF9600),
                                            colorDisponible: Color(0xFF090452),
                                          ),
                                        ),
                                      ),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            transaccionesTotales <= 0
                                                ? '0'
                                                : '$transaccionesDisponibles',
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
                                      '$transaccionesConsumidas Emitidas',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '$transaccionesDisponibles Disponibles',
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
                                    border: Border.all(
                                      color: Color(0xFF090452),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Text('Fecha de Expiración del Plan'),
                                      SizedBox(height: 4),
                                      Text(
                                        (fechaExpiracionPlan.isEmpty)
                                            ? "Indefinido"
                                            : fechaExpiracionPlan,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),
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
                                Text(
                                  'Fecha de Caducidad de la Firma Electrónica',
                                ),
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
                        SizedBox(height: 10),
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
            ),
      ),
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
          Navigator.pushNamed(context, '/factura');
        } else if (title == 'Registros') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NuevoRegistroScreen()),
          );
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
