import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'drawer_menu.dart';
import 'pdf_viewer_screen.dart';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../helpers/auth_storage.dart';
import 'package:facturador_app/config.dart';

/// ============================
/// Listado de NOTAS DE CRÉDITO (sin SQLite)
/// ============================

class ListadoNotasCreditoScreen extends StatefulWidget {
  const ListadoNotasCreditoScreen({super.key});

  @override
  State<ListadoNotasCreditoScreen> createState() => _ListadoNotasCreditoScreenState();
}

class _ListadoNotasCreditoScreenState extends State<ListadoNotasCreditoScreen> {
  final List<Map<String, dynamic>> _notas = [];
  bool _loading = true;
  String? _error;

  // Conectividad
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is Set<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // URLs
  String _joinUrl(String base, String path) {
    final b = base.replaceAll(RegExp(r'/+$'), '');
    final p = path.replaceAll(RegExp(r'^/+'), '');
    return '$b/$p';
  }

  Uri _api(String path) => Uri.parse(_joinUrl(AppConfig.baseUrl, path));

  // Endpoints
  static const String kListarNotasEndpoint   = '/api/movil/BuscarNotasCredito';
  static const String kDetalleNotaEndpoint   = '/api/movil/ObtenerDetalleNotaCredito';
  static const String kProcesarNotaEndpoint  = '/api/movil/ProcesarNotaCredito';
  static const String kRideEndpoint          = '/api/movil/ObtenerRide';

  final Map<int, String> estadoDocumentoDescripcion = const {
    1: 'PENDIENTE',
    2: 'EN PROCESO SRI',
    3: 'ENVIADA SRI',
    4: 'AUTORIZADA',
    5: 'DEVUELTA',
    6: 'RECHAZADA',
    7: 'ANULADA',
  };

  // ---- Filtros ----
  // Estado: por defecto AUTORIZADA (4). Usa 0 = Todos.
  int? _estadoSeleccionado = 4;

  // Fechas: por defecto último 1 mes
  DateTime? _fIni;
  DateTime? _fFin;

  // Controllers de los campos de fecha (solo lectura, para mostrar)
  final TextEditingController _fIniCtrl = TextEditingController();
  final TextEditingController _fFinCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _setDefaultLast1Month(); // <--- por defecto 1 mes
    _ensureSessionThenLoad();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _fIniCtrl.dispose();
    _fFinCtrl.dispose();
    super.dispose();
  }

  // ---- Helpers de fechas ----
  void _setDefaultLast1Month() {
    final now = DateTime.now();
    final fin = DateTime(now.year, now.month, now.day);
    final ini = DateTime(fin.year, fin.month - 1, fin.day);
    _fIni = ini;
    _fFin = fin;
    _fIniCtrl.text = _fmtYmd(ini);
    _fFinCtrl.text = _fmtYmd(fin);
  }

  bool _rangoExcedeTresMeses(DateTime a, DateTime b) {
    final start = a.isBefore(b) ? a : b;
    final end   = a.isBefore(b) ? b : a;
    final limite = DateTime(start.year, start.month + 3, start.day);
    return end.isAfter(limite); // permite 3 meses exactos; bloquea si es mayor
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  String _fmtYmd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({ required bool isStart }) async {
  final initial = (isStart ? _fIni : _fFin) ?? DateTime.now();
  final first = DateTime(2000, 1, 1);
  final last = DateTime(2100, 12, 31);

  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: first,
    lastDate: last,
    helpText: isStart ? 'Selecciona fecha inicial' : 'Selecciona fecha final',
    cancelText: 'Cancelar',
    confirmText: 'Aceptar',
    locale: const Locale('es', ''),
  );

  if (picked != null) {
    setState(() {
      if (isStart) {
        _fIni = DateTime(picked.year, picked.month, picked.day);
        _fIniCtrl.text = _fmtYmd(_fIni!);
      } else {
        _fFin = DateTime(picked.year, picked.month, picked.day);
        _fFinCtrl.text = _fmtYmd(_fFin!);
      }
    });
  }
}
  // ==== conectividad / sesión ====
  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = _isNone(initial);
    });
    _connSub = Connectivity().onConnectivityChanged.listen((res) {
      final offline = _isNone(res);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  Future<void> _ensureSessionThenLoad() async {
    try {
      final token = await AuthStorage.readToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }
      await _ensureRuc(token);

      if (!_isOffline) {
        await _cargarNotas();
      } else {
        setState(() {
          _loading = false;
          _error = 'Sin conexión a Internet';
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Error de sesión: $e';
      });
    }
  }

  Future<void> _ensureRuc(String token) async {
    final profile = await AuthStorage.readProfile();
    final ruc = profile?['ruc']?.toString() ?? '';
    if (ruc.isNotEmpty) return;

    if (_isOffline) return;

    final resp = await http.post(
      Uri.parse('${AppConfig.baseUrl}/api/movil/usuario'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      final user = (data['user'] is Map) ? Map<String, dynamic>.from(data['user']) : <String, dynamic>{};
      final rucApi = (data['ruc'] ?? user['ruc'] ?? '').toString();

      if (rucApi.isNotEmpty) {
        final merged = {
          ...?profile,
          'ruc': rucApi,
          'token_timestamp': DateTime.now().toIso8601String(),
        };
        await AuthStorage.saveProfile(merged);
      }
    }
  }

  // ======================
  // Cargar listado (API)
  // ======================
  Future<void> _cargarNotas() async {
    try {
      final token   = await AuthStorage.readToken();
      final profile = await AuthStorage.readProfile();
      final ruc     = profile?['ruc']?.toString() ?? '';

      if (token == null || token.isEmpty) {
        setState(() { _loading = false; _error = 'No hay sesión activa.'; });
        return;
      }
      if (ruc.isEmpty) {
        setState(() { _loading = false; _error = 'No se encontró RUC en el perfil.'; });
        return;
      }
      if (_isOffline) {
        setState(() { _loading = false; _error = 'Sin conexión a Internet'; });
        return;
      }

      // Validación local de rango
      if (_fIni != null && _fFin != null && _fFin!.isBefore(_fIni!)) {
        setState(() {
          _loading = false;
          _error   = 'La fecha final debe ser igual o posterior a la fecha inicial.';
        });
        return;
      }
      if (_fIni != null && _fFin != null && _rangoExcedeTresMeses(_fIni!, _fFin!)) {
        setState(() {
          _loading = false;
          _error   = 'El rango máximo permitido es de 3 meses.';
        });
        return;
      }

      setState(() { _loading = true; _error = null; });

      final uri = _api(kListarNotasEndpoint);

      // Armamos el payload. Omitimos 'estado' cuando es "Todos" (0).
      final Map<String, dynamic> payload = {
        'ruc': ruc,
        if (_fIni != null) 'fecha_inicial': _fmtYmd(_fIni!),
        if (_fFin != null) 'fecha_final'  : _fmtYmd(_fFin!),
        if (_estadoSeleccionado != null && _estadoSeleccionado != 0)
          'estado': _estadoSeleccionado,
      };

      final resp = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (resp.statusCode != 200) {
        setState(() { _loading = false; _error = 'Error HTTP: ${resp.statusCode}'; });
        return;
      }

      final data = jsonDecode(resp.body);
      final ok = (data is Map) && (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200');
      if (!ok) {
        setState(() {
          _loading = false;
          _error   = (data is Map ? data['DescripcionError'] : null)?.toString()
                   ?? 'Respuesta inesperada del servidor';
        });
        return;
      }

      final notasRaw = (data['data'] ?? data['message'] ?? data['0'] ?? []) as List? ?? [];
      final normalizadas = notasRaw
          .whereType<Map>()
          .map<Map<String, dynamic>>((m) => _mapNotaDesdeApi(Map<String, dynamic>.from(m)))
          .toList();

      // ordenar por fecha DESC y secuencia DESC
      normalizadas.sort((a, b) {
        final da = (a['fecha_nota_dt'] as DateTime?) ?? DateTime.fromMillisecondsSinceEpoch(0);
        final db = (b['fecha_nota_dt'] as DateTime?) ?? DateTime.fromMillisecondsSinceEpoch(0);
        final byFecha = db.compareTo(da);
        if (byFecha != 0) return byFecha;

        final sa = int.tryParse('${a['secuencia'] ?? 0}') ?? 0;
        final sb = int.tryParse('${b['secuencia'] ?? 0}') ?? 0;
        return sb.compareTo(sa);
      });

      setState(() {
        _notas..clear()..addAll(normalizadas);
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; _error = 'Error al cargar notas: $e'; });
    }
  }

  // ==== mapeos / helpers ====
  DateTime _safeDate(dynamic v) {
    if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
    final s = v.toString().trim().replaceFirst(' ', 'T');
    return DateTime.tryParse(s) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _yyyyMmDd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  //String _fmtYmd2(DateTime d) => _yyyyMmDd(d);

  Map<String, dynamic> _mapNotaDesdeApi(Map<String, dynamic> m) {
    final fechaDt = _safeDate(
      m['fecha_nota_credito'] ??
      m['fecha_emision'] ??
      m['fecha'] ??
      m['fecha_nota'] ??
      m['created_at'] ??
      m['updated_at']
    );

    final total = double.tryParse(
      (m['total_cobrar'] ?? m['total_con_impuestos'] ?? m['total'] ?? '0').toString()
    ) ?? 0.0;

    // Nombre cliente robusto
    String nombreCliente = (m['nombre_cliente'] ?? m['razon_social'] ?? '').toString().trim();
    if (nombreCliente.isEmpty && m['cliente'] is Map) {
      final cli = Map<String, dynamic>.from(m['cliente']);
      final rs  = (cli['razon_social'] ?? '').toString().trim();
      final nyA = '${(cli['nombres'] ?? '').toString().trim()} ${(cli['apellidos'] ?? '').toString().trim()}'.trim();
      nombreCliente = rs.isNotEmpty ? rs : (nyA.isNotEmpty ? nyA : '');
    }
    if (nombreCliente.isEmpty && m['cliente'] is String) {
      nombreCliente = (m['cliente'] as String).trim();
    }
    if (nombreCliente.isEmpty) nombreCliente = 'Sin nombre';

    return {
      'id'                     : (m['id'] ?? m['id_nota_credito'] ?? m['pk'] ?? 0).toString(),
      'nombre_cliente'         : nombreCliente,
      'fecha_nota_dt'          : fechaDt,
      'fecha_nota_txt'         : _yyyyMmDd(fechaDt),
      'total'                  : total,
      'numero_establecimiento' : (m['numero_establecimiento'] ?? m['establecimiento'] ?? '').toString(),
      'numero_punto_venta'     : (m['numero_punto_venta'] ?? m['punto'] ?? '').toString(),
      'secuencia'              : int.tryParse((m['secuencia'] ?? m['numero_factura'] ?? '0').toString()) ?? 0,
      'estado'                 : m['estado_documento'] ?? m['id_estado_documento'] ?? 1,
      'observaciones'          : (m['observaciones'] ?? m['motivo'] ?? '').toString(),
      'autorizacion'           : m['autorizacion'],
      'firmado'                : m['firmado'],
      'id_tipo_comprobante'    : m['id_tipo_comprobante'], // ← para RIDE
    };
  }

  // === Acciones ===

  Future<void> _procesarNotaCredito(Map<String, dynamic> n) async {
    final token   = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc     = profile?['ruc']?.toString() ?? '';

    if (token == null || token.isEmpty || ruc.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesión inválida')));
      return;
    }
    if (_isOffline) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final est = (n['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final pto = (n['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
    final sec = (n['secuencia'] ?? '').toString().padLeft(9, '0');

    final url = _api(kProcesarNotaEndpoint);
    final body = {'ruc': ruc, 'numero_establecimiento': est, 'numero_punto_venta': pto, 'numero_secuencial': sec};

    try {
      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if ((data['CodigoError'] ?? 500) == 200) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enviado al SRI.')));
          await _cargarNotas();
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('⚠️ ${data['DescripcionError'] ?? 'Error al procesar'}')));
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error HTTP: ${resp.statusCode}')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al procesar: $e')));
    }
  }

  Future<List<Map<String, dynamic>>> _obtenerDetalleNota(Map<String, dynamic> n) async {
    final token   = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc     = profile?['ruc']?.toString() ?? '';

    if (token == null || token.isEmpty || ruc.isEmpty) return [];

    final est = (n['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final pto = (n['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
    final sec = (n['secuencia'] ?? '').toString().padLeft(9, '0');

    final url = _api(kDetalleNotaEndpoint);
    final body = {'ruc': ruc, 'numero_establecimiento': est, 'numero_punto_venta': pto, 'numero_secuencial': sec};

    try {
      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode != 200) return [];
      final data = jsonDecode(resp.body);
      if (data is! Map || (data['CodigoError'] ?? 500) != 200) return [];

      final det = (data['0'] ?? data['data'] ?? data['message'] ?? []) as List? ?? [];
      return det.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _actualizarEstado(Map<String, dynamic> n) async {
    await _obtenerDetalleNota(n);
    await _cargarNotas();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estado actualizado')));
  }

  Future<void> _descargarRide(Map<String, dynamic> n) async {
    final token   = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc     = profile?['ruc']?.toString() ?? '';

    if (token == null || token.isEmpty || ruc.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesión inválida')));
      return;
    }
    if (_isOffline) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final idTipoComp = () {
      final raw = n['id_tipo_comprobante'];
      return raw == null ? null : int.tryParse(raw.toString()); // "03" -> 3
    }();

    final est = (n['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final pto = (n['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
    final sec = (n['secuencia'] ?? '').toString().padLeft(9, '0');
    final autorizacion = (n['autorizacion']?.toString() ?? '');

    final url = _api(kRideEndpoint);
    final body = <String, dynamic>{
      'ruc': ruc,
      if (idTipoComp != null) 'id_tipo_comprobante': idTipoComp,
      'numero_establecimiento': est,
      'numero_punto_venta': pto,
      'numero_secuencial': sec,
      if (autorizacion.isNotEmpty) 'autorizacion': autorizacion,
    };

    try {
      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (resp.statusCode != 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error HTTP: ${resp.statusCode}')));
        return;
      }

      final data = jsonDecode(resp.body);
      if ((data['CodigoError'] ?? 500) != 200 || data['message'] == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No se pudo obtener el RIDE')));
        return;
      }

      final bytes = base64Decode(data['message']);
      final fileName = 'RIDE-$est-$pto-$sec.pdf';

      final dir = Platform.isIOS ? await getApplicationDocumentsDirectory() : await getExternalStorageDirectory();
      if (dir == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se puede acceder al almacenamiento')));
        return;
      }

      final path = '${dir.path}/$fileName';
      final file = File(path);
      await file.writeAsBytes(bytes);

      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al descargar RIDE: $e')));
    }
  }

  // ======================
  // UI
  // ======================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const DrawerMenu(),
      backgroundColor: Colors.white,

      floatingActionButton: FloatingActionButton(
        onPressed: _isOffline ? null : () => Navigator.pushNamed(context, '/notaCredito').then((_) => _cargarNotas()),
        backgroundColor: const Color(0xFFFF9600),
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          // AppBar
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
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Image.asset('assets/images/facplus_icon.png', height: 36),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Notas de Crédito Generadas',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 36),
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

          // --- Barra de filtros (dos filas de fechas, luego estado y botones en filas separadas) ---
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            color: const Color(0xFFF7F7FB),
            child: Column(
              children: [
                // Fila 1: fecha inicial / final
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickDate(isStart: true),
                        child: AbsorbPointer(
                          child: TextField(
                            controller: _fIniCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Fecha inicial (Y-m-d)',
                              prefixIcon: Icon(Icons.date_range),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickDate(isStart: false),
                        child: AbsorbPointer(
                          child: TextField(
                            controller: _fFinCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Fecha final (Y-m-d)',
                              prefixIcon: Icon(Icons.event),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Fila 3: estado 
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _estadoSeleccionado,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: 0,
                            child: Text('TODOS'),
                          ),
                          ...estadoDocumentoDescripcion.entries.map(
                            (e) => DropdownMenuItem<int>(
                              value: e.key,
                              child: Text('${e.value}'),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _estadoSeleccionado = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Fila 4: botones
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        if (_fIni != null && _fFin != null && _fFin!.isBefore(_fIni!)) {
                          _snack('La fecha final debe ser >= fecha inicial');
                          return;
                        }
                        if (_fIni != null && _fFin != null && _rangoExcedeTresMeses(_fIni!, _fFin!)) {
                          _snack('El rango máximo permitido es de 3 meses.');
                          return;
                        }
                        await _cargarNotas();
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Buscar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF090452),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        _setDefaultLast1Month();
                        setState(() => _estadoSeleccionado = 4); // reset a AUTORIZADA
                        await _cargarNotas();
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Limpiar'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // --- Contenido ---
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : (_error != null)
                    ? RefreshIndicator(
                        onRefresh: _cargarNotas,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 60),
                            Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                            const SizedBox(height: 12),
                            Text(_error!, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            const Center(child: Text('Desliza hacia abajo para reintentar')),
                            const SizedBox(height: 40),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarNotas,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _notas.length,
                          separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300, height: 1),
                          itemBuilder: (_, i) {
                            final n = _notas[i];
                            final estado  = n['estado'] ?? n['id_estado_documento'] ?? 0;
                            final firmada = (n['firmado'] == 1) || (n['firmado'] == true);
                            final autorizada  = estado == 4;

                            Widget? icono;
                            if (!firmada && estado == 1) {
                              icono = IconButton(
                                icon: const Icon(Icons.send, color: Colors.orange),
                                tooltip: 'Enviar al SRI',
                                onPressed: _isOffline ? null : () => _procesarNotaCredito(n),
                              );
                            } else if (firmada && [1, 2, 3].contains(estado)) {
                              icono = IconButton(
                                icon: const Icon(Icons.refresh, color: Colors.orange),
                                tooltip: 'Actualizar estado',
                                onPressed: _isOffline ? null : () => _actualizarEstado(n),
                              );
                            } else if (estado == 5 || estado == 6) {
                              icono = IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                tooltip: 'Ver motivo',
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('⚠️ La nota fue rechazada o devuelta por el SRI')),
                                  );
                                },
                              );
                            }

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: ListTile(
                                title: Text(
                                  n['nombre_cliente']?.toString() ?? 'Sin nombre',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Fecha: ${n['fecha_nota_txt'] ?? ''}'),
                                    Text('Total: \$${(n['total'] ?? 0).toStringAsFixed(2)}'),
                                    if ((n['secuencia'] ?? '').toString().isNotEmpty)
                                      Text(
                                        'N°: ${n['numero_establecimiento'].toString().padLeft(3, '0')}-${n['numero_punto_venta'].toString().padLeft(3, '0')}-${n['secuencia'].toString().padLeft(9, '0')}',
                                      ),
                                    if ((n['observaciones'] ?? '').toString().trim().isNotEmpty)
                                      Text('Obs: ${n['observaciones']}',
                                          style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13, color: Colors.black87)),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (icono != null) icono,
                                    const SizedBox(width: 4),
                                    Text(
                                      estadoDocumentoDescripcion[estado] ?? 'Desconocido',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                    const SizedBox(width: 8),
                                    if (autorizada)
                                      IconButton(
                                        icon: const Icon(Icons.picture_as_pdf, color: Colors.blue),
                                        tooltip: 'Descargar RIDE',
                                        onPressed: _isOffline ? null : () => _descargarRide(n),
                                      ),
                                  ],
                                ),
                                onTap: () async {
                                  final detalle = await _obtenerDetalleNota(n);
                                  if (!mounted) return;
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (ctx) {
                                      return DraggableScrollableSheet(
                                        initialChildSize: 0.6,
                                        maxChildSize: 0.9,
                                        expand: false,
                                        builder: (_, controller) {
                                          return Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: ListView(
                                              controller: controller,
                                              children: [
                                                const Text('Detalle de la Nota de Crédito', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                                const SizedBox(height: 8),
                                                ...detalle.map((item) => Card(
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(12.0),
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              (item['descripcion_producto'] ?? item['descripcion'] ?? 'Producto #${item['id_producto']}').toString().toUpperCase(),
                                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                            ),
                                                            const SizedBox(height: 6),
                                                            _row('Cantidad:', '${item['cantidad_producto'] ?? item['cantidad'] ?? ''}'),
                                                            _row('Precio:', '\$${item['precio_individual'] ?? item['precio_unitario'] ?? item['precio'] ?? ''}'),
                                                            _row('Descuento:', '\$${item['descuento'] ?? '0'}'),
                                                            _row('IVA:', '\$${item['valor_iva'] ?? item['total_iva'] ?? '0'}'),
                                                            _row('Subtotal:', '\$${item['subtotal'] ?? ''}'),
                                                          ],
                                                        ),
                                                      ),
                                                    )),
                                                const SizedBox(height: 12),
                                                Align(
                                                  alignment: Alignment.centerRight,
                                                  child: TextButton(
                                                    onPressed: () => Navigator.pop(ctx),
                                                    child: const Text('Cerrar'),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      );
}
