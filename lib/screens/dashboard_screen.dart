import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'drawer_menu.dart';
import 'nuevo_registro_screen.dart';

import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

import '../helpers/auth_storage.dart';
import 'package:facturador_app/config.dart';
import 'login_screen.dart';
import '../widgets/app_footer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Key para abrir el Drawer desde el icono
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Estado principal
  int transaccionesDisponibles = 0;
  int transaccionesConsumidas = 0;
  int transaccionesTotales = 1;
  String tipoPlan = '';
  String fechaExpiracionPlan = '';
  String fechaCaducidadFirma = '';
  bool firmaExpirada = false;

  // Carga / error
  bool _loading = true;
  String? _error;

  // Conectividad
  bool _isOffline = false;
  StreamSubscription? _connSub;

  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is Set<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _loadFromProfileThenRefresh();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }

  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = _isNone(initial);
    });

    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final offline = _isNone(results);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  /// 1) Carga rápida desde el perfil guardado (login)
  /// 2) Luego intenta refrescar desde la API (si hay internet)
  Future<void> _loadFromProfileThenRefresh() async {
    try {
      // Si no hay token, manda al login
      final token = await AuthStorage.readToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
        return;
      }

      // Perfil guardado (pinta rápido)
      final profileMap = await AuthStorage.readProfile();
      if (profileMap != null) {
        _applyDataFromMap(profileMap);
      }

      // Asegura RUC para poder llamar ObtenerPerfil
      await _ensureRuc(token);

      // Refresca desde API si hay internet
      if (!_isOffline) {
        await _fetchDashboardDataFromApi(token);
      }

      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Error al cargar datos: $e';
      });
    }
  }

  /// Garantiza que tengamos RUC en el perfil. Si no, lo trae de /api/movil/usuario.
  Future<void> _ensureRuc(String token) async {
    final profile = await AuthStorage.readProfile();
    final ruc = profile?['ruc']?.toString() ?? '';
    if (ruc.isNotEmpty || _isOffline) return;

    final url = Uri.parse('${AppConfig.baseUrl}/api/movil/usuario');
    final resp = await http.post(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (resp.statusCode != 200) return;
    final data = jsonDecode(resp.body);

    final user = (data is Map && data['user'] is Map)
        ? Map<String, dynamic>.from(data['user'])
        : <String, dynamic>{};
    final rucApi = (data['ruc'] ?? user['ruc'] ?? '').toString();

    if (rucApi.isEmpty) return;

    await AuthStorage.saveProfile({
      ...?profile,
      'ruc': rucApi,
      'token_timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Obtiene datos actualizados de la API de perfil (ENVIANDO RUC)
  Future<void> _fetchDashboardDataFromApi(String token) async {
  // 1) Asegura RUC
  final profile = await AuthStorage.readProfile();
  var ruc = profile?['ruc']?.toString() ?? '';
  if (ruc.isEmpty) {
    await _ensureRuc(token);
    final p2 = await AuthStorage.readProfile();
    ruc = p2?['ruc']?.toString() ?? '';
  }
  if (ruc.isEmpty) {
    setState(() => _error = 'No se encontró el RUC del usuario.');
    return;
  }

  // 2) Llama ObtenerPerfil con RUC
  final url = Uri.parse('${AppConfig.baseUrl}/api/movil/ObtenerTransacciones');
  final body = jsonEncode({'ruc': ruc});

  final resp = await http.post(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: body,
  );

  debugPrint('📡 PERFIL URL: $url');
  debugPrint('📦 BODY: $body');
  debugPrint('📥 STATUS: ${resp.statusCode}');
  debugPrint('📥 BODY: ${resp.body}');

  if (resp.statusCode == 401 || resp.statusCode == 403) {
    await AuthStorage.clearToken();
    await AuthStorage.clearProfile();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
    return;
  }

  if (resp.statusCode != 200) {
    setState(() {
      _error = 'No se pudo refrescar datos (${resp.statusCode}).';
    });
    return;
  }

  final root = jsonDecode(resp.body);
  if (root is! Map) {
    setState(() => _error = 'Respuesta inválida del servidor.');
    return;
  }

  // Soporta respuesta envuelta o plana
  Map<String, dynamic> msg = const {};
  if ((root['CodigoError']?.toString() ?? '') == '200' && root['message'] is Map) {
    msg = Map<String, dynamic>.from(root['message']);
  } else if (root['CodigoError'] != null && root['CodigoError'].toString() != '200') {
    setState(() => _error = (root['DescripcionError'] ?? 'Error de API').toString());
    return;
  } else {
    msg = Map<String, dynamic>.from(root);
  }

  // --- 🧮 Contadores: usar primero ROOT, luego fallback a MESSAGE ---
  final tDispRoot = _asInt(root['transacciones_disponibles']);
  final tConsRoot = _asInt(root['transacciones_consumidas']);
  final tTotRoot  = _asInt(root['transacciones_totales']);

  final tDispMsg = _asInt(msg['transacciones_disponibles']);
  final tConsMsg = _asInt(msg['transacciones_consumidas']);
  final tTotMsg  = _asInt(msg['transacciones_totales']);

  final tDisp = tDispRoot != 0 ? tDispRoot : tDispMsg;
  final tCons = tConsRoot != 0 ? tConsRoot : tConsMsg;
  int   tTot  = tTotRoot  != 0 ? tTotRoot  : tTotMsg;

  if (tTot == 0) {
    final calc = tDisp + tCons;
    tTot = calc > 0 ? calc : 1;
  }

  // --- Otros campos (plan / fechas) con fallbacks ---
  final tipoPlan     = (msg['tipo_plan'] ?? msg['plan'] ?? root['tipo_plan'] ?? root['plan'] ?? '').toString();
  final fechaPlanRaw =     msg['fecha_expiracion_plan'] ?? msg['plan_expira']
                        ?? root['fecha_expiracion_plan'] ?? root['plan_expira'];
  final fechaFirmaRaw=     msg['fecha_expiracion_firma'] ?? msg['firma_expira']
                        ?? root['fecha_expiracion_firma'] ?? root['firma_expira'];

  final mapped = <String, dynamic>{
    'tipo_plan'                 : tipoPlan,
    'fecha_expiracion_plan'     : fechaPlanRaw,
    'fecha_expiracion_firma'    : fechaFirmaRaw,
    'transacciones_disponibles' : tDisp,
    'transacciones_consumidas'  : tCons,   // 👈 ya no será 0 si venía en el root 
    'transacciones_totales'     : tTot,
  };

  setState(() {
    _applyDataFromMap(mapped);
    _error = null;
  });

  await AuthStorage.saveProfile({
    'tipo_plan'                 : mapped['tipo_plan'],
    'fecha_expiracion_plan'     : mapped['fecha_expiracion_plan'],
    'fecha_expiracion_firma'    : mapped['fecha_expiracion_firma'],
    'transacciones_disponibles' : mapped['transacciones_disponibles'],
    'transacciones_consumidas'  : mapped['transacciones_consumidas'],
    'transacciones_totales'     : mapped['transacciones_totales'],
    'token_timestamp'           : DateTime.now().toIso8601String(),
    'ruc'                       : ruc,
  });
}


  Widget _offlineView() {
    return RefreshIndicator(
      onRefresh: () async {
        final now = await Connectivity().checkConnectivity();
        setState(() => _isOffline = _isNone(now));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 60),
          Icon(Icons.wifi_off, size: 48, color: Colors.red),
          SizedBox(height: 12),
          Center(
            child: Text(
              'Sin conexión a Internet',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 8),
          Center(child: Text('Desliza hacia abajo para reintentar')),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  void _applyDataFromMap(Map<String, dynamic> m) {
    final tDisp = _asInt(m['transacciones_disponibles']);
    final tCons = _asInt(m['transacciones_consumidas']);
    final tTot = _asInt(m['transacciones_totales'], fallback: 1);
    final plan = (m['tipo_plan']?.toString() ?? '').toUpperCase();
    final fPlan = _formatearFecha(m['fecha_expiracion_plan']);
    final fFirmaISO = m['fecha_expiracion_firma']?.toString();

    setState(() {
      transaccionesDisponibles = tDisp;
      transaccionesConsumidas = tCons;
      transaccionesTotales = tTot <= 0 ? 1 : tTot;
      tipoPlan = plan;
      fechaExpiracionPlan = fPlan;
      fechaCaducidadFirma = _formatearFecha(fFirmaISO);
      firmaExpirada = _firmaExpirada(fFirmaISO);
    });
  }

  int _asInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  String _formatearFecha(dynamic fecha) {
    if (fecha == null || fecha.toString().trim().isEmpty) return '';
    var s = fecha.toString().trim();

    // "YYYY-MM-DD HH:mm:ss" → "YYYY-MM-DDTHH:mm:ss"
    if (RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$').hasMatch(s)) {
      s = s.replaceFirst(' ', 'T');
    }

    DateTime? d;
    try {
      d = DateTime.parse(s);
    } catch (_) {
      // dd/MM/yyyy
      final m1 = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(s);
      if (m1 != null) {
        d = DateTime(int.parse(m1.group(3)!), int.parse(m1.group(2)!), int.parse(m1.group(1)!));
      }
    }

    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  bool _firmaExpirada(dynamic fechaFirma) {
    if (fechaFirma == null || fechaFirma.toString().isEmpty) return false;
    try {
      final dateFirma = DateTime.parse(fechaFirma.toString().replaceFirst(' ', 'T'));
      final hoy = DateTime.now();
      return dateFirma.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
    } catch (_) {
      return false;
    }
  }

  Future<void> _onRefresh() async {
    final token = await AuthStorage.readToken();
    if (token == null || token.isEmpty) return;
    final conn = await Connectivity().checkConnectivity();
    if (_isNone(conn)) {
      setState(() => _error = 'Sin conexión a Internet');
      return;
    }
    await _fetchDashboardDataFromApi(token);
  }

  void _mostrarDialogoSinTransacciones() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text("Sin Transacciones"),
          ],
        ),
        content: const Text(
          "No tienes transacciones disponibles para emitir facturas o notas de crédito.",
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Entendido"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
     
    final isPremium = tipoPlan == "ILIMITADO" || tipoPlan == "PREMIUM";

    return Scaffold(
      key: _scaffoldKey, // <-- clave para abrir el drawer
      drawer: const DrawerMenu(),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // AppBar custom
          Container(
            color: const Color(0xFF090452),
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
                  onTap: () => _scaffoldKey.currentState?.openDrawer(), // <-- abre el drawer
                  child: Image.asset('assets/images/facplus_icon.png', height: 36),
                ),
                if (_isOffline) const Icon(Icons.wifi_off, color: Colors.white),
              ],
            ),
          ),

          if (_isOffline)
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(8),
              child: const Center(
                child: Text(
                  'Sin conexión a Internet',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),

          if (_isOffline)
            Expanded(child: _offlineView()) // Solo cuando realmente no hay internet
          else if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 60),
                    Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Center(child: Text(_error!)),
                    const SizedBox(height: 8),
                    const Center(child: Text('Desliza hacia abajo para reintentar')),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'FACTURACIÓN',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF090452),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tarjeta de resumen de transacciones (sin tocar la ruedita/emitidas)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: isPremium
                            ? BoxDecoration(
                                gradient: const LinearGradient(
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
                                border: Border.all(color: const Color(0xFFC0C0C0)),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xE6B9F2FF).withOpacity(0.9),
                                    blurRadius: 10,
                                    spreadRadius: 0,
                                  ),
                                  BoxShadow(
                                    color: const Color(0xCCD8BFD8).withOpacity(0.8),
                                    blurRadius: 15,
                                    spreadRadius: 0,
                                  ),
                                ],
                              )
                            : BoxDecoration(
                                color: const Color(0xFFE8F1FA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                        child: Row(
                          children: [
                            if (isPremium)
                              Expanded(
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        "Ilimitadas",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 40,
                                          color: Color(0xFF090452),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        "Transacciones\ndisponibles",
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF090452),
                                            fontWeight: FontWeight.w500),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 100,
                                    height: 100,
                                    child: CustomPaint(
                                      painter: DualColorCirclePainter(
                                        porcentajeConsumido: (transaccionesTotales == 0)
                                            ? 0.0
                                            : transaccionesConsumidas / transaccionesTotales,
                                        colorConsumido: const Color(0xFFFF9600),
                                        colorDisponible: const Color(0xFF090452),
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        transaccionesTotales <= 0
                                            ? '0'
                                            : '$transaccionesDisponibles',
                                        style: const TextStyle(
                                            fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      const Text('Disponibles', style: TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                ],
                              ),
                            if (!isPremium) ...[
                              const SizedBox(width: 60),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$transaccionesConsumidas Emitidas',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text('$transaccionesDisponibles Disponibles'),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Fecha expiración plan
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: const Color(0xFF090452)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    const Text('Fecha de Expiración del Plan'),
                                    const SizedBox(height: 4),
                                    Text(
                                      (fechaExpiracionPlan.isEmpty)
                                          ? "Indefinido"
                                          : fechaExpiracionPlan,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Fecha caducidad firma
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFF090452)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              const Text('Fecha de Caducidad de la Firma Electrónica'),
                              const SizedBox(height: 4),
                              Text(
                                (fechaCaducidadFirma.isEmpty)
                                    ? "Indefinido"
                                    : (firmaExpirada ? "Firma expirada" : fechaCaducidadFirma),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: firmaExpirada ? Colors.red : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Acciones
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return GridView.count(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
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
                                  'Nueva Nota de Crédito',
                                  'assets/images/nota_credito.png',
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          const AppFooter(),
        ],
      ),
    );
  }

  Widget dashboardButton(BuildContext context, String title, String imageAsset) {
    final isPremium = tipoPlan == "ILIMITADO" || tipoPlan == "PREMIUM";
    final requiereTx = (title == 'Nueva Factura' || title == 'Nueva Nota de Crédito');
    final bloqueado = (!isPremium) && requiereTx && transaccionesDisponibles <= 0;

    return ElevatedButton(
      onPressed: () {
        if (bloqueado) {
          _mostrarDialogoSinTransacciones();
          return;
        }
        if (_isOffline) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sin conexión a Internet')),
          );
          return;
        }

        switch (title) {
          case 'Nueva Factura':
            Navigator.pushNamed(context, '/factura');
            break;
          case 'Registros':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NuevoRegistroScreen()),
            );
            break;
          case 'Nueva Nota de Crédito':
            Navigator.pushNamed(context, '/notaCredito');
            break;
          default:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Funcionalidad "$title" aún no implementada')),
            );
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: bloqueado ? Colors.grey[300] : const Color(0xFFE8F1FA),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.all(12),
        elevation: 0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(imageAsset, width: 50, height: 50),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: bloqueado ? Colors.grey : const Color(0xFF090452),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// CustomPainter para el círculo dual (sin cambios)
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

    // Disponible
    final availablePaint = Paint()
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

    // Consumido
    final consumedPaint = Paint()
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
