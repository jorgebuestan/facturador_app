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

// ============================
// Listado de Facturas (Online)
// ============================
class ListadoFacturasScreen extends StatefulWidget {
  const ListadoFacturasScreen({super.key});

  @override
  State<ListadoFacturasScreen> createState() => _ListadoFacturasScreenState();
}

class _ListadoFacturasScreenState extends State<ListadoFacturasScreen> {
  // --- Estado UI / datos ---
  final List<Map<String, dynamic>> _facturas = [];
  bool _loading = true;
  String? _error;
  bool _isOffline = false;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  // Drawer key (para abrir con icono)
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Endpoints (ajusta el de listado a tu backend real)
  static const String kListarFacturasEndpoint = '/api/movil/BuscarFacturas';
  static const String kDetalleFacturaEndpoint = '/api/movil/ObtenerDetalleFactura';
  static const String kProcesarFacturaEndpoint = '/api/movil/ProcesarFactura';
  static const String kRideEndpoint = '/api/movil/ObtenerRide';

  final Map<int, String> estadoDocumentoDescripcion = const {
    1: 'PENDIENTE',
    2: 'EN PROCESO SRI',
    3: 'ENVIADA SRI',
    4: 'AUTORIZADA',
    5: 'DEVUELTA',
    6: 'RECHAZADA',
    7: 'ANULADA',
  };

  // ---- Filtro por estado (por defecto AUTORIZADA = 4) ----
  int? _estadoSeleccionado = 4; // <- por defecto autorizadas

  // ---- Filtros de fecha ----
  // Por defecto: último 1 mes
  DateTime? _fIni; // fecha_inicial (Y-m-d)
  DateTime? _fFin; // fecha_final   (Y-m-d)

  // Controllers visibles (solo lectura para mostrar)
  final TextEditingController _fIniCtrl = TextEditingController();
  final TextEditingController _fFinCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _setDefaultLast1Month();      // <--- por defecto 1 mes
    _ensureSessionThenLoad();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _fIniCtrl.dispose();
    _fFinCtrl.dispose();
    super.dispose();
  }

  // =========================
  // Fechas / Validaciones
  // =========================
  void _setDefaultLast1Month() {
    final now = DateTime.now();
    final fin = DateTime(now.year, now.month, now.day);
    final ini = DateTime(fin.year, fin.month - 1, fin.day); // <- 1 mes hacia atrás
    _fIni = ini;
    _fFin = fin;
    _fIniCtrl.text = _fmtYmd(ini);
    _fFinCtrl.text = _fmtYmd(fin);
  }

  // máximo 3 meses de rango
  bool _rangoExcedeTresMeses(DateTime a, DateTime b) {
    final start = a.isBefore(b) ? a : b;
    final end   = a.isBefore(b) ? b : a;
    final limite = DateTime(start.year, start.month + 3, start.day);
    return end.isAfter(limite); // permite exactamente 3 meses; bloquea si es mayor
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

  // =========================
  // Conectividad / Sesión
  // =========================
  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = initial.contains(ConnectivityResult.none);
    });
    _connSub = Connectivity().onConnectivityChanged.listen((res) {
      final offline = res.contains(ConnectivityResult.none);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  Widget _offlineView() {
    return RefreshIndicator(
      onRefresh: _cargarFacturas,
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

  Future<void> _ensureSessionThenLoad() async {
    try {
      final token = await AuthStorage.readToken();
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        // No hay sesión → manda a login
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      // Garantiza que tenemos RUC persistido
      await _ensureRuc(token);

      // Si hay internet, carga; si no, solo muestra offline
      if (!_isOffline) {
        await _cargarFacturas();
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

    // No tenemos RUC guardado: lo pedimos al backend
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
        // fusiona y persiste un perfil mínimo con RUC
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
  Future<void> _cargarFacturas() async {
    try {
      final token   = await AuthStorage.readToken();
      final profile = await AuthStorage.readProfile();
      final ruc     = profile?['ruc']?.toString() ?? '';

      if (token == null || token.isEmpty) {
        setState(() {
          _loading = false;
          _error   = 'No hay sesión activa.';
        });
        return;
      }

      if (ruc.isEmpty) {
        setState(() {
          _loading = false;
          _error   = 'No se encontró el RUC del usuario.';
        });
        return;
      }

      if (_isOffline) {
        setState(() {
          _loading = false;
          _error   = 'Sin conexión a Internet';
        });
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

      setState(() {
        _loading = true;
        _error   = null;
      });

      final uri = Uri.parse('${AppConfig.baseUrl}$kListarFacturasEndpoint');

      // Enviamos las fechas y el estado seleccionado (por defecto 4 = AUTORIZADA).
      final Map<String, dynamic> payload = {'ruc': ruc};
      if (_fIni != null) payload['fecha_inicial'] = _fmtYmd(_fIni!);
      if (_fFin != null) payload['fecha_final']   = _fmtYmd(_fFin!);

      // Solo enviar 'estado' si no es "Todos"
      if (_estadoSeleccionado != null && _estadoSeleccionado != 0) {
        payload['estado'] = _estadoSeleccionado;
      }

      final bodyJson = jsonEncode(payload);

      debugPrint('📡 FACTURAS URL: $uri');
      debugPrint('📦 BODY: $bodyJson');

      final resp = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: bodyJson,
      );

      debugPrint('📥 STATUS: ${resp.statusCode}');
      debugPrint('📥 BODY: ${resp.body}');

      if (resp.statusCode != 200) {
        setState(() {
          _loading = false;
          _error   = 'Error HTTP: ${resp.statusCode}';
        });
        return;
      }

      final data = jsonDecode(resp.body);

      // Acepta 200 como número o string
      final codigoOk = (data is Map) &&
          (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200');

      if (!codigoOk) {
        setState(() {
          _loading = false;
          _error   = (data is Map ? data['DescripcionError'] : null)?.toString()
                    ?? 'Respuesta inesperada del servidor';
        });
        return;
      }

      // Extrae la lista desde varias posibles claves (tu API usa "message")
      List facturasRaw = [];
      if (data['data'] is Map && data['data']['facturas'] is List) {
        facturasRaw = List.from(data['data']['facturas']);
      } else if (data['0'] is List) {
        facturasRaw = List.from(data['0']);
      } else if (data['facturas'] is List) {
        facturasRaw = List.from(data['facturas']);
      } else if (data['message'] is List) {
        facturasRaw = List.from(data['message']);
      }

      debugPrint('✔ facturasRaw: ${facturasRaw.length}');

      final normalizadas = facturasRaw
          .whereType<Map>()
          .map<Map<String, dynamic>>(
            (m) => _mapFacturaDesdeApi(Map<String, dynamic>.from(m)),
          )
          .toList();

      // Ordena por fecha DESC y luego por secuencia DESC
      normalizadas.sort((a, b) {
        final byFecha = (b['fecha_factura_dt'] as DateTime)
            .compareTo(a['fecha_factura_dt'] as DateTime);
        if (byFecha != 0) return byFecha;
        return (b['secuencia'] ?? 0).compareTo(a['secuencia'] ?? 0);
      });

      setState(() {
        _facturas
          ..clear()
          ..addAll(normalizadas); // ya no recorta a 30
        _loading = false;
        _error   = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error   = 'Error al cargar facturas: $e';
      });
    }
  }

  // Normaliza nombres de campos para que el UI no dependa del formato exacto del backend
  Map<String, dynamic> _mapFacturaDesdeApi(Map<String, dynamic> m) {
    final fecha = m['fecha_factura'] ?? m['fecha_emision'] ?? m['fecha'] ?? '';
    DateTime fechaDt;
    try {
      fechaDt = DateTime.parse(fecha.toString());
    } catch (_) {
      // Intento alternativo si viniera "YYYY/MM/DD" o similar
      final fStr = fecha.toString().replaceAll('/', '-');
      try {
        fechaDt = DateTime.parse(fStr);
      } catch (e) {
        fechaDt = DateTime.fromMillisecondsSinceEpoch(0);
      }
    }

    final totalStr = (m['total_cobrar'] ?? m['total'] ?? m['importe_total'] ?? m['total_pagar'] ?? 0).toString();
    final total = double.tryParse(totalStr) ?? (m['total_cobrar'] is num ? (m['total_cobrar'] as num).toDouble() : 0.0);

    // --- nombre del cliente (solo texto) ---
    String nombreCliente = (m['nombre_cliente'] ?? m['razon_social'] ?? '').toString().trim();

    // Si aún no tenemos nombre y viene un objeto "cliente", lo armamos desde ahí
    if (nombreCliente.isEmpty && m['cliente'] is Map) {
      final cli = Map<String, dynamic>.from(m['cliente']);
      final rs  = (cli['razon_social'] ?? '').toString().trim();
      final nyA = '${(cli['nombres'] ?? '').toString().trim()} ${(cli['apellidos'] ?? '').toString().trim()}'.trim();
      nombreCliente = rs.isNotEmpty ? rs : (nyA.isNotEmpty ? nyA : '');
    }

    // Si todavía nada y "cliente" vino como String, úsalo
    if (nombreCliente.isEmpty && m['cliente'] is String) {
      nombreCliente = (m['cliente'] as String).trim();
    }

    if (nombreCliente.isEmpty) nombreCliente = 'Sin nombre';

    // --- observaciones solo si viene como String ---
    final obsRaw = m['observaciones'];
    final observaciones = (obsRaw is String) ? obsRaw : '';

    final idTipoComp = int.tryParse((m['id_tipo_comprobante'] ?? '1').toString()) ?? 1;

    return {
      'id': m['id'] ?? m['id_factura'] ?? m['pk'] ?? 0,
      'nombre_cliente': nombreCliente,
      'fecha_factura': fecha.toString(),
      'fecha_factura_dt': fechaDt,
      'total_cobrar': total,
      'numero_establecimiento': m['numero_establecimiento']?.toString() ?? '',
      'numero_punto_venta': m['numero_punto_venta']?.toString() ?? '',
      'secuencia': _asInt(m['secuencia']),
      'observaciones': observaciones,
      'firmado': _asInt(m['firmado']) == 1 ? 1 : 0,
      'id_estado_documento': _asInt(m['id_estado_documento']),
      'autorizacion': m['autorizacion']?.toString(),
      'id_tipo_comprobante': idTipoComp,
    };
  }

  int _asInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }

  String _formatoFechaCorta(String iso) {
    try {
      final d = DateTime.parse(iso);
      return d.toIso8601String().split('T').first;
    } catch (_) {
      return iso;
    }
  }

  // ======================
  // Detalle de Factura
  // ======================
  Future<void> _mostrarDetalleFactura(Map<String, dynamic> factura) async {
    final token   = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc     = profile?['ruc'];

    if (token == null || ruc == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sesión inválida')));
      return;
    }
    if (_isOffline) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    // Normaliza a cadenas con ceros a la izquierda
    final est = (factura['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final pto = (factura['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
    final sec = (factura['secuencia'] ?? '').toString().padLeft(9, '0');

    // Loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Consultando detalle en el servidor...')),
          ],
        ),
      ),
    );

    try {
      final url = Uri.parse('${AppConfig.baseUrl}$kDetalleFacturaEndpoint');
      final body = {
        'ruc': ruc,
        'numero_establecimiento': est,
        'numero_punto_venta': pto,
        'numero_secuencial': sec,
      };

      debugPrint('🧾 DETALLE URL: $url');
      debugPrint('🧾 DETALLE BODY: ${jsonEncode(body)}');

      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (mounted) Navigator.of(context).pop(); // cierra loader

      debugPrint('🧾 DETALLE STATUS: ${resp.statusCode}');
      debugPrint('🧾 DETALLE RESP: ${resp.body}');

      if (resp.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error HTTP detalle: ${resp.statusCode}')),
        );
        return;
      }

      final data = jsonDecode(resp.body);

      final ok = (data is Map) &&
          (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200');
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('⚠️ ${data['DescripcionError'] ?? 'Error de API en detalle'}')),
        );
        return;
      }

      // Soporta múltiples estructuras
      List detalles = [];
      if (data['message'] is List) {
        detalles = data['message'];
      } else if (data['0'] is List) {
        detalles = data['0'];
      } else if (data['detalles'] is List) {
        detalles = data['detalles'];
      } else if (data['data'] is Map && data['data']['detalle'] is List) {
        detalles = data['data']['detalle'];
      }

      _dialogoDetalleUI(factura, detalles.cast<Map>());
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error consultando detalle: $e')));
    }
  }

  void _dialogoDetalleUI(Map<String, dynamic> factura, List<Map> detalles) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detalle de Factura'),
            if ((factura['secuencia'] ?? 0) != 0)
              Text(
                '${(factura['numero_establecimiento'] ?? '').toString().padLeft(3, '0')}-'
                '${(factura['numero_punto_venta'] ?? '').toString().padLeft(3, '0')}-'
                '${(factura['secuencia'] ?? '').toString().padLeft(9, '0')}',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.65,
          child: detalles.isEmpty
              ? const Center(child: Text('No hay detalles disponibles.'))
              : SingleChildScrollView(
                  child: Column(
                    children: detalles.map((item) {
                      final desc = (item['descripcion_producto'] ??
                              item['descripcion'] ??
                              'Producto #${item['id_producto'] ?? ''}')
                          .toString();

                      String money(num? n) =>
                          '\$${(n ?? 0).toStringAsFixed(2)}';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(desc.toUpperCase(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 6),
                              _rowDetalle('Cantidad', '${item['cantidad_producto'] ?? item['cantidad'] ?? 0}'),
                              _rowDetalle('Precio', money((item['precio_individual'] ?? item['precio'] ?? 0) as num?)),
                              _rowDetalle('Descuento', money((item['descuento'] ?? 0) as num?)),
                              _rowDetalle('IVA', money((item['valor_iva'] ?? 0) as num?)),
                              _rowDetalle('Subtotal', money((item['subtotal'] ?? 0) as num?)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  Widget _rowDetalle(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('$label:', style: const TextStyle(fontSize: 15))),
          Expanded(flex: 5, child: Text(value, textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  // ========================
  // Enviar al SRI (online)
  // ========================
  Future<void> _enviarFacturaAlSRI(Map<String, dynamic> f) async {
    final token = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc = profile?['ruc'];

    if (token == null || ruc == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sesión inválida')));
      return;
    }
    if (_isOffline) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    try {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Procesando (firmar)...')));

      final resp1 = await http.post(
        Uri.parse('${AppConfig.baseUrl}$kProcesarFacturaEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'ruc': ruc,
          'numero_establecimiento': f['numero_establecimiento'],
          'numero_punto_venta': f['numero_punto_venta'],
          'numero_secuencial': f['secuencia'],
          'accion': 1,
          'motivo_anulacion': 'Firma'
        }),
      );

      if (resp1.statusCode != 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error HTTP firmar: ${resp1.statusCode}')));
        return;
      }
      final d1 = jsonDecode(resp1.body);
      if (d1['CodigoError'] != 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('⚠️ ${d1['DescripcionError'] ?? 'Error al firmar'}')));
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Firmado. Enviando al SRI...')));

      final resp2 = await http.post(
        Uri.parse('${AppConfig.baseUrl}$kProcesarFacturaEndpoint'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: jsonEncode({
          'ruc': ruc,
          'numero_establecimiento': f['numero_establecimiento'],
          'numero_punto_venta': f['numero_punto_venta'],
          'numero_secuencial': f['secuencia'],
          'accion': 2,
          'motivo_anulacion': 'Envío al SRI'
        }),
      );

      if (resp2.statusCode != 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error HTTP enviar: ${resp2.statusCode}')));
        return;
      }
      final d2 = jsonDecode(resp2.body);
      if (d2['CodigoError'] != 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('⚠️ ${d2['DescripcionError'] ?? 'Error al enviar'}')));
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Factura enviada al SRI, actualizando estado...')),
      );

      // refrescamos estado de la factura:
      await _actualizarEstadoFactura(f);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al procesar factura: $e')));
    }
  }

  // ===========================
  // Actualizar estado (detalle)
  // ===========================
  Future<void> _actualizarEstadoFactura(Map<String, dynamic> f) async {
    final token = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc = profile?['ruc'];

    if (token == null || ruc == null) return;
    if (_isOffline) return;

    // Normaliza como en _mostrarDetalleFactura:
    final est = (f['numero_establecimiento'] ?? '').toString().padLeft(3,'0');
    final pto = (f['numero_punto_venta'] ?? '').toString().padLeft(3,'0');
    final sec = (f['secuencia'] ?? '').toString().padLeft(9,'0');

    final resp = await http.post(
      Uri.parse('${AppConfig.baseUrl}$kDetalleFacturaEndpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'ruc': ruc,
        'numero_establecimiento': est,
        'numero_punto_venta': pto,
        'numero_secuencial': sec,
      }),
    );

    if (resp.statusCode != 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error HTTP detalle: ${resp.statusCode}')),
      );
      return;
    }

    final data = jsonDecode(resp.body);
    final ok = (data is Map) &&
        (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') &&
        data['message'] != null;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ ${data['DescripcionError'] ?? 'No hay detalle/estado'}')),
      );
      return;
    }

    final msg = Map<String, dynamic>.from(data['message']);
    final nuevoEstado = _asInt(msg['id_estado_documento']);
    final firmado = _asInt(msg['firmado']) == 1 ? 1 : 0;
    final autorizacion = msg['autorizacion']?.toString();

    // Actualiza la fila en memoria (coincidencia por est/pto/sec)
    final idx = _facturas.indexWhere((x) =>
        (x['numero_establecimiento'] ?? '').toString().padLeft(3,'0') == est &&
        (x['numero_punto_venta'] ?? '').toString().padLeft(3,'0') == pto &&
        (x['secuencia'] ?? '').toString().padLeft(9,'0') == sec);

    if (idx != -1) {
      setState(() {
        _facturas[idx] = {
          ..._facturas[idx],
          'id_estado_documento': nuevoEstado,
          'firmado': firmado,
          'autorizacion': autorizacion,
        };
      });
    }

    final estadoDesc = estadoDocumentoDescripcion[nuevoEstado] ?? 'Desconocido';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Estado: $estadoDesc')),
    );
  }

  // ======================
  // Descargar RIDE (PDF)
  // ======================
  Future<void> _descargarRide(Map<String, dynamic> f) async {
    final token = await AuthStorage.readToken();
    final profile = await AuthStorage.readProfile();
    final ruc = profile?['ruc']?.toString();

    if (token == null || ruc == null || ruc.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sesión inválida')));
      return;
    }
    if (_isOffline) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final int idTipoComp = () {
      final raw = f['id_tipo_comprobante'];
      if (raw is int) return raw;
      return int.tryParse(raw?.toString() ?? '') ?? 1; // "01" -> 1
    }();

    final est = (f['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final pto = (f['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
    final sec = (f['secuencia'] ?? '').toString().padLeft(9, '0');
    final autorizacion = (f['autorizacion']?.toString() ?? '');

    final url = Uri.parse('${AppConfig.baseUrl}$kRideEndpoint');
    final body = <String, dynamic>{
      'ruc': ruc,
      'id_tipo_comprobante': idTipoComp,
      'numero_establecimiento': est,
      'numero_punto_venta': pto,
      'numero_secuencial': sec,
      if (autorizacion.isNotEmpty) 'autorizacion': autorizacion,
    };

    try {
      debugPrint('📄 RIDE URL: $url');
      debugPrint('📄 RIDE HEADERS: {Content-Type: application/json, Authorization: Bearer ***}');
      debugPrint('📄 RIDE BODY: ${jsonEncode(body)}');

      final resp = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('📥 RIDE STATUS: ${resp.statusCode}');
      debugPrint('📥 RIDE BODY: ${resp.body}');

      if (resp.statusCode != 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error HTTP: ${resp.statusCode}')));
        return;
      }

      final data = jsonDecode(resp.body);
      final ok = (data is Map) && (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200');
      if (!ok || data['message'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${data['DescripcionError'] ?? 'Respuesta inesperada'}')),
        );
        return;
      }

      final bytes = base64Decode(data['message']);
      final fileName = 'RIDE-$est-$pto-$sec.pdf';

      final dir = Platform.isIOS
          ? await getApplicationDocumentsDirectory()
          : await getExternalStorageDirectory();

      if (dir == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('No se puede acceder al almacenamiento')));
        return;
      }

      final path = '${dir.path}/$fileName';
      await File(path).writeAsBytes(bytes);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PdfViewerScreen(filePath: path)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error de red: $e')));
    }
  }

  Widget _itemFacturaBuilder(BuildContext _, int i) {
    final f = _facturas[i];

    final estado      = _asInt(f['id_estado_documento']);
    final firmada     = _asInt(f['firmado']) == 1;
    final autorizada  = estado == 4; // solo autorizadas

    final nombre = (f['nombre_cliente']?.toString().trim().isNotEmpty ?? false)
        ? f['nombre_cliente'].toString().trim()
        : 'Sin nombre';

    final obs = (f['observaciones'] ?? '').toString();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: ListTile(
        title: Text(
          nombre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fecha: ${_formatoFechaCorta(f['fecha_factura'])}'),
            Text('Total: \$${(f['total_cobrar'] as num).toStringAsFixed(2)}'),
            if ((_asInt(f['secuencia'])) != 0)
              Text(
                'N°: ${f['numero_establecimiento'].toString().padLeft(3, '0')}-'
                '${f['numero_punto_venta'].toString().padLeft(3, '0')}-'
                '${f['secuencia'].toString().padLeft(9, '0')}',
              ),
            if (obs.trim().isNotEmpty)
              Text(
                'Obs: $obs',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        onTap: () => _mostrarDetalleFactura(f),

        // ---- Acciones a la derecha ----
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // icono/acción principal según estado
            Builder(
              builder: (_) {
                Widget? icono;

                if (estado == 4) {
                  // Autorizada
                  icono = const Icon(Icons.verified, color: Colors.green);
                } else if (!firmada) {
                  // Aún no firmada -> enviar
                  icono = IconButton(
                    icon: const Icon(Icons.send, color: Colors.orange),
                    tooltip: 'Enviar al SRI',
                    onPressed: () => _enviarFacturaAlSRI(f),
                  );
                } else if (firmada && [1, 2, 3].contains(estado)) {
                  // Firmada pero en trámite -> refrescar
                  icono = IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.orange),
                    tooltip: 'Actualizar estado',
                    onPressed: () => _actualizarEstadoFactura(f),
                  );
                } else if (estado == 5 || estado == 6) {
                  // Devuelta/Rechazada
                  icono = IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    tooltip: 'Ver motivo de rechazo',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('⚠️ Rechazada/Devuelta por el SRI')),
                      );
                    },
                  );
                }

                return Row(
                  children: [
                    if (icono != null) icono,
                    const SizedBox(width: 4),
                    Text(
                      estadoDocumentoDescripcion[estado] ?? 'Desconocido',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                );
              },
            ),

            // botón PDF cuando está autorizada
            if (autorizada)
              IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: Colors.blue),
                tooltip: 'Descargar RIDE',
                onPressed: () => _descargarRide(f),
              ),
          ],
        ),
      ),
    );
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
        onPressed: () => Navigator.pushNamed(context, '/factura'),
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
              children: [
                GestureDetector(
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  child: Image.asset('assets/images/facplus_icon.png', height: 36),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Facturas Generadas',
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

          // --- Barra de filtros ---
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            color: const Color(0xFFF7F7FB),
            child: Column(
              children: [
                Row(
                  children: [
                    // Fecha inicial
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
                    // Fecha final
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
                // Filtro por estado
                Column(
                  children: [
                    // --- Row 1: selector de estado ---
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
                            onChanged: (v) {
                              setState(() => _estadoSeleccionado = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // --- Row 2: botones ---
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
                            await _cargarFacturas();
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
                            await _cargarFacturas();
                          },
                          icon: const Icon(Icons.clear),
                          label: const Text('Limpiar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Contenido
          Expanded(
            child: _isOffline
                ? _offlineView()
                : _loading
                    ? const Center(child: CircularProgressIndicator())
                    : (_error != null)
                        ? RefreshIndicator(
                            onRefresh: _cargarFacturas,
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
                        : (_facturas.isEmpty)
                            ? RefreshIndicator(
                                onRefresh: _cargarFacturas,
                                child: ListView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(height: 60),
                                    Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                                    SizedBox(height: 12),
                                    Center(child: Text('No hay facturas para mostrar')),
                                    SizedBox(height: 40),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _cargarFacturas,
                                child: ListView.separated(
                                  itemCount: _facturas.length,
                                  separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300, height: 1),
                                  itemBuilder: _itemFacturaBuilder,
                                ),
                              ),
          ),
        ],
      ),
    );
  }
}
