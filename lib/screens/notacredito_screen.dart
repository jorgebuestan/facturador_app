import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../config.dart';
import '../models/producto.dart';
import '../widgets/editar_producto_modal.dart';
import '../helpers/auth_storage.dart';
import '../screens/listado_notascredito.dart';

class _Debouncer {
  _Debouncer(this.ms);
  final int ms;
  Timer? _t;
  void run(void Function() f) { _t?.cancel(); _t = Timer(Duration(milliseconds: ms), f); }
  void dispose() => _t?.cancel();
}

class NotaCreditoScreen extends StatefulWidget {
  @override
  _NotaCreditoScreenState createState() => _NotaCreditoScreenState();
}

class _NotaCreditoScreenState extends State<NotaCreditoScreen> {
  // ---------------------- Endpoints (POST) ----------------------
  static const kUsuarioEndpoint              = '/api/movil/usuario';
  static const kObtenerPuntosEndpoint       = '/api/movil/ObtenerPuntosVenta';
  static const kDetalleFacturaEndpoint      = '/api/movil/ObtenerDetalleFactura';
  static const kBuscarFacturasEndpoint      = '/api/movil/BuscarFacturas';
  static const kCrearNotaCreditoEndpoint    = '/api/movil/CrearNotaCredito';
  static const kProcesarNotaCreditoEndpoint = '/api/movil/ProcesarNotaCredito';
  static const kObtenerClientesEndpoint     = '/api/movil/ObtenerClientes';
  static const kObtenerFormasPagoEndpoint   = '/api/movil/ObtenerFormasPago';
  static const kObtenerSecuencialEndpoint = '/api/movil/ObtenerSecuencial';

  // ---------------------- Conectividad -------------------------
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;
  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }

  // ---------------------- Sesión -------------------------------
  String? _token;
  String? _ruc;

  // ---------------------- Catálogos ----------------------------
  List<Map<String, dynamic>> puntosCredito = [];
  int? puntoSeleccionadoId;

  // Formas de pago (sin UI; se decide automáticamente)
  List<Map<String, dynamic>> formasPago = [];
  int? formaPagoSeleccionadaId;
  String? secuencialActual;

  // IVAs para el modal
  final List<Map<String, dynamic>> listaIvas = const [
    {'id': 1, 'descripcion': 'IVA 0%',  'porcentaje': 0.00},
    {'id': 2, 'descripcion': 'IVA 12%', 'porcentaje': 0.12},
    {'id': 3, 'descripcion': 'IVA 14%', 'porcentaje': 0.14},
    {'id': 4, 'descripcion': 'IVA 15%', 'porcentaje': 0.15},
    {'id': 5, 'descripcion': 'IVA 5%',  'porcentaje': 0.05},
    {'id': 8, 'descripcion': 'IVA 8%',  'porcentaje': 0.08},
    {'id': 9, 'descripcion': 'IVA 13%', 'porcentaje': 0.13},
  ];

  // ---------------------- Factura/Productos --------------------
  Map<String, dynamic>? facturaSeleccionada;
  List<Producto> productosNota = [];

  // ---------------------- Estado UI ----------------------------
  final TextEditingController motivoController = TextEditingController();
  bool _cargandoInicial = true;
  String? _error;

  // ---------------------- Utils -------------------------------
  int? _asInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '');

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _initSessionThenLoad();

    // <- nuevo: para refrescar el estado del botón cuando escribes el motivo
    /*motivoController.addListener(() {
      if (mounted) setState(() {});
    });*/
  }

  @override
  void dispose() {
    _connSub?.cancel();
    motivoController.dispose();
    super.dispose();
  }

  // ---------------------- Conectividad -------------------------
  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() => _isOffline = _isNone(initial));
    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isNone(event);
      if (offline != _isOffline) setState(() => _isOffline = offline);
    });
  }

  // ---------------------- Sesión y carga inicial ---------------
  Future<void> _initSessionThenLoad() async {
    try {
      _token = await AuthStorage.readToken();
      final profile = await AuthStorage.readProfile();
      _ruc = profile?['ruc']?.toString();

      if ((_token ?? '').isEmpty) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      if (_isOffline) {
        setState(() { _cargandoInicial = false; _error = 'Sin conexión a Internet'; });
        return;
      }

      await _ensureRuc();
      if ((_ruc ?? '').isEmpty) {
        setState(() { _cargandoInicial = false; _error = 'No se encontró el RUC del usuario.'; });
        return;
      }

      await Future.wait([
        _cargarPuntosNC(),     // puntos para NC (tipo 3)
        _cargarFormasPago(),   // forms de pago (fallback)
      ]);

      setState(() { _cargandoInicial = false; _error = null; });
    } catch (e) {
      setState(() { _cargandoInicial = false; _error = 'Error al iniciar: $e'; });
    }
  }

  Future<void> _ensureRuc() async {
    if ((_ruc ?? '').isNotEmpty) return;
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kUsuarioEndpoint');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
        },
      );
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final rucApi = (data['ruc'] ?? data['user']?['ruc'] ?? '').toString();
        if (rucApi.isNotEmpty) {
          _ruc = rucApi;
          final profile = await AuthStorage.readProfile() ?? {};
          await AuthStorage.saveProfile({...profile, 'ruc': rucApi});
        }
      }
    } catch (e) {
      debugPrint('👤 USUARIO ERROR: $e');
    }
  }

  // ---------------------- Cargas por API -----------------------
  Future<void> _cargarPuntosNC() async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerPuntosEndpoint');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'ruc': _ruc}),
      );

      if (resp.statusCode != 200) {
        setState(() { puntosCredito = []; puntoSeleccionadoId = null; });
        return;
      }

      final data = jsonDecode(resp.body);
      List raw = [];
      if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
        if (data['message'] is List) raw = data['message'];
        if (data['data'] is Map && data['data']['puntos'] is List) raw = data['data']['puntos'];
      }

      final todos = raw.whereType<Map>().map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      final soloNC = todos.where((p) {
        final v = p['id_tipo_comprobante'];
        final tipo = v is int ? v : int.tryParse('${v ?? ''}') ?? -1;
        return tipo == 3; // 3 = Nota de Crédito
      }).toList();

      int? newSelected = puntoSeleccionadoId;
      final ids = soloNC.map<int?>((p) => p['id'] is int ? p['id'] : int.tryParse('${p['id']}')).whereType<int>().toList();
      if (ids.isEmpty) newSelected = null;
      else if (newSelected == null || !ids.contains(newSelected)) newSelected = ids.first;

      setState(() { puntosCredito = soloNC; puntoSeleccionadoId = newSelected; });
      await _cargarSecuencialParaPunto(newSelected);
    } catch (e) {
      debugPrint('🏢 PUNTOS NC ERROR: $e');
      setState(() { puntosCredito = []; puntoSeleccionadoId = null; });
    }
  }

  Future<void> _cargarSecuencialParaPunto(int? idPunto) async {
    if (_isOffline || idPunto == null || (_ruc ?? '').isEmpty) {
      setState(() => secuencialActual = null);
      return;
    }
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerSecuencialEndpoint');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'ruc': _ruc,
          'id_punto_venta': idPunto,
        }),
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
          final msg = data['message'];
          final sec = (msg is Map ? msg['secuencial'] : null)?.toString();
          setState(() => secuencialActual = sec?.isNotEmpty == true ? sec : null);
        } else {
          setState(() => secuencialActual = null);
        }
      } else {
        setState(() => secuencialActual = null);
      }
    } catch (_) {
      setState(() => secuencialActual = null);
    }
  }

  Future<void> _cargarFormasPago() async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerFormasPagoEndpoint');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'ruc': _ruc}),
      );

      if (resp.statusCode != 200) {
        setState(() { formasPago = []; formaPagoSeleccionadaId = null; });
        return;
      }

      final data = jsonDecode(resp.body);
      List raw = [];
      if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
        if (data['data'] is List) raw = data['data'];
        if (data['message'] is List) raw = data['message'];
        if (data['data'] is Map && data['data']['formas_pago'] is List) {
          raw = data['data']['formas_pago'];
        }
      }

      final parsed = raw.whereType<Map>().map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();

      // default a "SIN UTILIZACIÓN..." o a la primera
      int? defId;
      final idx = parsed.indexWhere((m) => (m['descripcion'] ?? '').toString().toUpperCase().contains('SIN UTILIZACIÓN'));
      if (idx >= 0) defId = _asInt(parsed[idx]['id']);
      defId ??= (parsed.isNotEmpty ? _asInt(parsed.first['id']) : null);

      setState(() { formasPago = parsed; formaPagoSeleccionadaId = defId; });
    } catch (e) {
      debugPrint('💳 FP ERROR: $e');
      setState(() { formasPago = []; formaPagoSeleccionadaId = null; });
    }
  }

  // ---------------------- Filtro Consumidor Final --------------
  bool _esConsumidorFinalNombre(String? s) {
    final t = (s ?? '').replaceAll(RegExp(r'\s+'), ' ').trim().toUpperCase();
    return t == 'CONSUMIDOR FINAL';
  }
  bool _esConsumidorFinalDoc(String? d) {
    final t = (d ?? '').trim();
    return t == '9999999999999' || (t.length == 13 && RegExp(r'^9{13}$').hasMatch(t));
  }

  // ---------------------- Buscar facturas (POST) --------------
  Future<List<Map<String, dynamic>>> _buscarFacturasRemoto(String q) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kBuscarFacturasEndpoint');

      final payload = {
        'ruc': _ruc,
        'q': q, 'search': q,
        'limit': 50,
        'excluir_consumidor_final': true,
        'excluir_con_nota_credito': true,
      };

      if (puntoSeleccionadoId != null) {
        final punto = puntosCredito.firstWhere((p) => _asInt(p['id']) == puntoSeleccionadoId, orElse: () => {});
        if (punto.isNotEmpty) {
          payload['numero_establecimiento'] = (punto['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
          payload['numero_punto_venta']     = (punto['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
        }
      }

      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (resp.statusCode != 200) return [];

      final root = jsonDecode(resp.body);
      List list = [];
      final candidates = [
        root['data'],
        root['message'],
        root['facturas'],
        (root['data'] is Map) ? root['data']['facturas'] : null,
        (root['data'] is Map) ? root['data']['items']    : null,
      ];
      for (final c in candidates) {
        if (c is List && c.isNotEmpty) { list = c; break; }
      }
      if (list.isEmpty && root is List) list = root;

      final facturas = list.whereType<Map>().map<Map<String, dynamic>>((e) {
        final m = Map<String, dynamic>.from(e);
        final cli = (m['cliente'] is Map) ? Map<String, dynamic>.from(m['cliente']) : null;

        // ---------- nombre_cliente ----------
        String? nombre = (m['nombre_cliente'] ?? m['razon_social'])?.toString().trim();
        if (nombre == null || nombre.isEmpty) {
          final rs   = (cli?['razon_social'] ?? m['razon_social'] ?? '').toString().trim();
          final nyA  = '${(cli?['nombres'] ?? m['nombres'] ?? '').toString().trim()} '
                      '${(cli?['apellidos'] ?? m['apellidos'] ?? '').toString().trim()}'.trim();
          nombre = rs.isNotEmpty ? rs : (nyA.isNotEmpty ? nyA : null);
        }
        m['nombre_cliente'] = nombre;

        // ---------- documento_cliente ----------
        m['documento_cliente'] = (m['documento_cliente'] ??
                                  m['documento'] ??
                                  m['ruc'] ??
                                  m['ci_ruc'] ??
                                  m['cedula'] ??
                                  m['identificacion'] ??
                                  m['identificacion_cliente'] ??
                                  cli?['documento'] ??
                                  cli?['ruc'] ??
                                  cli?['ci_ruc'] ??
                                  cli?['cedula'] ??
                                  cli?['identificacion'])
            ?.toString();

        // ---------- id_forma_pago (si viene) ----------
        m['id_forma_pago'] = m['id_forma_pago'] ?? m['forma_pago_id'] ?? m['idFormaPago'];

        // ---------- Campos mínimos UI ----------
        m['numero_establecimiento'] = (m['numero_establecimiento'] ?? m['establecimiento'] ?? '').toString();
        m['numero_punto_venta']     = (m['numero_punto_venta'] ?? m['punto_venta'] ?? '').toString();
        m['secuencia']              = (m['secuencia'] ?? m['numero_secuencial'] ?? '').toString();
        m['total_cobrar']           = m['total_cobrar'] ?? m['total'] ?? 0;
        m['fecha_factura']          = m['fecha_factura'] ?? m['fecha'] ?? '';

        return m;
      })
      // ---------- Excluir Consumidor Final ----------
      .where((m) {
        final cli = (m['cliente'] is Map) ? m['cliente'] as Map : null;

        // nombre y doc desde map "aplanado" y/o desde el cliente anidado
        final nombre = (m['nombre_cliente'] ??
                        cli?['razon_social'] ??
                        '${cli?['nombres'] ?? ''} ${cli?['apellidos'] ?? ''}')
            .toString();

        final doc = (m['documento_cliente'] ??
                    cli?['documento'] ??
                    cli?['ruc'] ??
                    cli?['ci_ruc'] ??
                    cli?['cedula'] ??
                    cli?['identificacion'] ??
                    '')
            .toString();

        final isCF = _esConsumidorFinalNombre(nombre) || _esConsumidorFinalDoc(doc);
        return !isCF; // ← excluir CF
      }).toList();

      return facturas;
    } catch (e) {
      debugPrint('🧾 BuscarFacturas ERROR: $e');
      return [];
    }
  }

  Future<void> _mostrarSelectorFacturas() async {
    if (_isOffline) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final debouncer = _Debouncer(220);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        // ================== FIX: búsqueda local ==================
        // Guardamos el resultado inicial en `facturas` y filtramos a `filtered`
        List<Map<String, dynamic>> facturas = [];
        List<Map<String, dynamic>> filtered = [];
        // =========================================================
        final controller = TextEditingController();
        bool buscando = false;
        bool cargaInicialHecha = false;

        return StatefulBuilder(
          builder: (context, setSheetState) {
            // carga inicial (desde backend UNA sola vez)
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (cargaInicialHecha) return;
              cargaInicialHecha = true;
              setSheetState(() => buscando = true);
              final res = await _buscarFacturasRemoto('');
              if (!mounted) return;
              setSheetState(() {
                facturas = res;   // ← almacenamos el total
                filtered = res;   // ← vista inicial
                buscando = false;
              });
            });

            // ---- BÚSQUEDA LOCAL: filtra sobre `facturas` ----
            Future<void> doSearch(String term) async {
              final q = term.trim().toLowerCase();
              if (q.isEmpty) {
                setSheetState(() { filtered = List<Map<String, dynamic>>.from(facturas); });
                return;
              }
              setSheetState(() => buscando = true);

              // Campos a considerar en el filtro
              List<Map<String, dynamic>> out = [];
              for (final f in facturas) {
                final nombre = (f['nombre_cliente'] ?? '').toString().toLowerCase();
                final doc    = (f['documento_cliente'] ?? '').toString().toLowerCase();
                final est    = (f['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
                final pto    = (f['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
                final sec    = (f['secuencia'] ?? '').toString().padLeft(9, '0');
                final numero = '$est-$pto-$sec'.toLowerCase();
                final fecha  = (f['fecha_factura'] ?? '').toString().toLowerCase();

                if (nombre.contains(q) || doc.contains(q) || numero.contains(q) || fecha.contains(q)) {
                  out.add(f);
                }
              }

              if (!mounted) return;
              setSheetState(() {
                filtered = out;
                buscando = false;
              });
            }

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.95, // ocupa ~95% de alto
              maxChildSize: 0.95,     // pon 1.0 si lo quieres full-screen
              minChildSize: 0.5,
              builder: (context, scrollController) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          labelText: 'Buscar por cliente, documento o número',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) => debouncer.run(() => doSearch(v)),
                      ),
                      const SizedBox(height: 10),
                      if (buscando) const LinearProgressIndicator(),
                      const SizedBox(height: 6),

                      Expanded(
                        child: filtered.isEmpty && !buscando
                            ? const Center(child: Text('Sin resultados'))
                            : Container(
                                color: const Color(0xFFF3F5F9),
                                child: ListView.separated(
                                  controller: scrollController,
                                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                                  itemBuilder: (_, i) {
                                    final f = filtered[i];
                                    final sec = (f['secuencia'] ?? '').toString().padLeft(9, '0');
                                    final numero = '${f['numero_establecimiento']}-${f['numero_punto_venta']}-$sec';
                                    final nombre = (f['nombre_cliente'] ?? '—').toString();
                                    final totalStr = (f['total_cobrar'] ?? 0).toString();
                                    final fecha = (f['fecha_factura'] ?? '').toString();

                                    String _fmtFecha(String s) {
                                      if (s.isEmpty) return '';
                                      try { return DateFormat('dd/MM/yyyy').format(DateTime.parse(s)); } catch (_) { return s; }
                                    }
                                    String _fmtTotal(String s) {
                                      final v = double.tryParse(s) ?? 0;
                                      return '\$${v.toStringAsFixed(2)}';
                                    }

                                    return Card(
                                      color: Colors.white,
                                      elevation: 2,
                                      shadowColor: Colors.black12,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      margin: EdgeInsets.zero,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () async {
                                          final idFP = _asInt(f['id_forma_pago'] ?? f['forma_pago_id'] ?? f['idFormaPago']);
                                          setState(() {
                                            facturaSeleccionada = f;
                                            if (idFP != null) formaPagoSeleccionadaId = idFP;
                                          });
                                          Navigator.pop(context);
                                          await _obtenerDetalleFactura(f);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 40, height: 40,
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFCDE3FF),
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Icon(Icons.receipt_long, color: Color(0xFF090452)),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(nombre,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                                    const SizedBox(height: 2),
                                                    Text('N° $numero • ${_fmtFecha(fecha)}',
                                                        style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(_fmtTotal(totalStr), style: const TextStyle(fontWeight: FontWeight.w600)),
                                                  const SizedBox(height: 4),
                                                  Icon(Icons.chevron_right, color: Colors.grey.shade600),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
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
    );

    debouncer.dispose();
  }

  
  Future<void> _obtenerDetalleFactura(Map<String, dynamic> f) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kDetalleFacturaEndpoint');
      final body = jsonEncode({
        'ruc': _ruc,
        'numero_establecimiento': f['numero_establecimiento'],
        'numero_punto_venta': f['numero_punto_venta'],
        'numero_secuencial': f['secuencia'],
      });

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['CodigoError'] == 200) {
          // intenta agarrar id_forma_pago de la cabecera/detalle si viene
          final cab = (data['factura'] ?? data['cabecera'] ?? (data['message'] is Map ? data['message']['factura'] : null));
          final idFPd = _asInt(cab?['id_forma_pago'] ?? cab?['forma_pago_id'] ?? cab?['idFormaPago']);
          if (idFPd != null) setState(() => formaPagoSeleccionadaId = idFPd);

          final List itemsDetalle = data['0'] ?? data['detalle'] ?? [];
          final productosCargados = itemsDetalle.map<Producto>((item) {
            final int idProd = _asInt(item['id_producto']) ?? 0;
            final String codigo = (item['codigo_producto'] ?? 'Producto').toString();
            final String descripcion = (item['descripcion_producto'] ?? 'Producto').toString();
            final double cantidad = (item['cantidad_producto'] ?? 0).toDouble();
            final double precio = (item['precio_individual'] ?? 0).toDouble();
            final double descuento = (item['descuento'] ?? 0).toDouble();
            final int idIva = _asInt(item['id_cantidad_iva']) ?? 0;
            final porc = _porcentajeIvaFromIdCantidad(idIva);

            return Producto(
              id: idProd,
              codigo: codigo,
              descripcion: descripcion,
              cantidad: cantidad,
              precio: precio,
              descuento: descuento,
              idCantidadIva: idIva,
              porcentajeIva: porc,
            );
          }).toList();

          setState(() => productosNota = productosCargados);
        } else {
          _toast('No se pudo obtener el detalle. ${data['MensajeError'] ?? ''}');
        }
      } else {
        _toast('Error HTTP al obtener detalle: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error _obtenerDetalleFactura: $e');
      _toast('Error inesperado al obtener detalle.');
    }
  }

  // ---------------------- IVA helpers --------------------------
  double _porcentajeIvaFromIdCantidad(int idCantidadIva) {
    switch (idCantidadIva) {
      case 1: return 0.0;
      case 2: return 0.12;
      case 3: return 0.14;
      case 4: return 0.15;
      case 5: return 0.05;
      case 6: return 0.00;
      case 7: return 0.00;
      case 8: return 0.08;
      case 9: return 0.13;
      default: return 0.0;
    }
  }

  // ---------------------- Totales ------------------------------
  double get _subtotal       => productosNota.fold(0, (s, p) => s + p.precio * p.cantidad);
  double get _totalIva       => productosNota.fold(0, (s, p) {
    final base = (p.cantidad * p.precio) - p.descuento;
    final iva  = ((base * _porcentajeIvaFromIdCantidad(p.idCantidadIva)) * 100).floor() / 100.0;
    return s + iva;
  });
  double get _totalDescuento => productosNota.fold(0, (s, p) => s + p.descuento);
  double get _totalPagar     => _subtotal - _totalDescuento + _totalIva;

  // ---------------------- Documento cliente --------------------
  Future<String> _resolveDocumentoCliente(Map<String, dynamic> factura) async {
    String doc = (factura['documento_cliente'] ??
                  factura['documento'] ??
                  factura['ruc'] ??
                  factura['ci_ruc'] ??
                  factura['cedula'] ??
                  factura['identificacion'] ??
                  factura['identificacion_cliente'] ??
                  '')
        .toString()
        .trim();

    if (doc.isNotEmpty) return doc;

    final idCliente = factura['id_cliente'];
    if (idCliente == null || '$idCliente'.trim().isEmpty) return '';

    final fromApi = await _obtenerDocumentoClientePorId('$idCliente');
    return fromApi?.trim() ?? '';
  }

  Future<String?> _obtenerDocumentoClientePorId(String idCliente) async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerClientesEndpoint');
      final payload = {'ruc': _ruc, 'id': idCliente, 'id_cliente': idCliente, 'search_id': idCliente, 'limit': 1};

      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (resp.statusCode != 200) return null;
      final root = jsonDecode(resp.body);

      List list = [];
      final candidates = [
        root['data'],
        root['message'],
        (root['data'] is Map) ? root['data']['clientes'] : null,
        (root['data'] is Map) ? root['data']['items']    : null,
      ];
      for (final c in candidates) {
        if (c is List && c.isNotEmpty) { list = c; break; }
      }
      if (list.isEmpty && root is List) list = root;

      Map<String, dynamic>? cli;
      for (final e in list) {
        if (e is Map) {
          final m = Map<String, dynamic>.from(e);
          final mid = (m['id'] ?? m['id_cliente'] ?? '').toString();
          if (mid == idCliente) { cli = m; break; }
        }
      }
      cli ??= (list.isNotEmpty && list.first is Map) ? Map<String, dynamic>.from(list.first as Map) : null;

      final doc = cli?['documento'] ?? cli?['ruc'] ?? cli?['ci_ruc'] ?? cli?['cedula'] ?? cli?['identificacion'] ?? cli?['identificacion_cliente'];
      return doc?.toString();
    } catch (_) {
      return null;
    }
  }

  // ---------------------- Crear / Firmar / Enviar --------------
  Future<void> _generarNotaCredito() async {
    if (_isOffline) { _toast('Sin conexión a Internet'); return; }
    if ((_token ?? '').isEmpty || (_ruc ?? '').isEmpty) { _toast('Sesión inválida. Inicia sesión.'); return; }
    if (productosNota.isEmpty || facturaSeleccionada == null || motivoController.text.trim().isNotEmpty == false) {
      _toast('Complete todos los datos.'); return;
    }

    // Asegura usar el MISMO id_forma_pago de la factura (o los fallbacks)
    formaPagoSeleccionadaId ??= _asInt(
      facturaSeleccionada!['id_forma_pago'] ??
      facturaSeleccionada!['forma_pago_id'] ??
      facturaSeleccionada!['idFormaPago']
    );
    if (formaPagoSeleccionadaId == null) {
      if (formaPagoSeleccionadaId == null && formasPago.isEmpty) {
        await _cargarFormasPago();
      }
      if (formaPagoSeleccionadaId == null && formasPago.isNotEmpty) {
        final idx = formasPago.indexWhere((m) => (m['descripcion'] ?? '').toString().toUpperCase().contains('SIN UTILIZACIÓN'));
        formaPagoSeleccionadaId = _asInt(idx >= 0 ? formasPago[idx]['id'] : formasPago.first['id']);
      }
    }
    if (formaPagoSeleccionadaId == null) {
      _toast('No se pudo determinar la forma de pago.');
      return;
    }

    final punto = puntosCredito.firstWhere((p) => _asInt(p['id']) == puntoSeleccionadoId, orElse: () => {});
    if (punto.isEmpty) { _toast('Seleccione un punto de emisión.'); return; }

    final documentoCliente = await _resolveDocumentoCliente(facturaSeleccionada!);
    if (documentoCliente.isEmpty) { _toast('No se pudo determinar el documento del cliente.'); return; }

    final estStr = (punto['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final ptoStr = (punto['numero_punto_venta'] ?? '').toString().padLeft(3, '0');

    final prods = productosNota.map((p) {
      final factor = _porcentajeIvaFromIdCantidad(p.idCantidadIva);
      final base   = p.precio * p.cantidad;
      final iva    = ((base * factor) * 100).round() / 100.0;
      final total  = ((base + iva - p.descuento) * 100).round() / 100.0;
      return {
        'id': p.id,
        'cantidad': p.cantidad,
        'precio': p.precio,
        'total_iva': factor,
        'precio_total': total,
        'descuento': p.descuento,
        'descripcion_adicional': p.descripcionAdicional ?? '',
        'id_cantidad_iva': p.idCantidadIva,
      };
    }).toList();

    final bodyCrear = {
      "ruc": _ruc,
      "id_factura": facturaSeleccionada!['id'],
      "documento_cliente": documentoCliente,
      "numero_establecimiento": estStr,
      "numero_punto_venta": ptoStr,
      "fecha_emision": DateFormat('yyyy-MM-dd').format(DateTime.now()),
      "motivo": motivoController.text.trim(),
      "id_forma_pago": formaPagoSeleccionadaId, // ← MISMO de la factura (o fallback)
      "productos": jsonEncode(prods),
    };

    await _withLoading('Enviando Nota de Crédito...', () async {
      // 1) Crear
      final crearUrl = Uri.parse('${AppConfig.baseUrl}$kCrearNotaCreditoEndpoint');
      final respCrear = await http.post(
        crearUrl,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(bodyCrear),
      );
      if (respCrear.statusCode != 200) throw 'HTTP ${respCrear.statusCode} al crear NC';
      final dCrear = jsonDecode(respCrear.body);
      if (!(dCrear['CodigoError'] == 200 || dCrear['CodigoError']?.toString() == '200')) {
        throw dCrear['DescripcionError'] ?? 'Error al crear NC';
      }
      final nota = dCrear['message'] ?? dCrear['data']?['nota'];
      if (nota == null) throw 'Respuesta sin nota';
      final sec = nota['secuencia'];

      // 2) Firmar
      final procUrl = Uri.parse('${AppConfig.baseUrl}$kProcesarNotaCreditoEndpoint');
      final bodyFirmar = {
        'ruc': _ruc,
        'numero_establecimiento': estStr,
        'numero_punto_venta': ptoStr,
        'numero_secuencial': sec,
        'accion': 1,
      };
      final resp1 = await http.post(
        procUrl,
        headers: {'Authorization': 'Bearer ${_token ?? ''}', 'Content-Type': 'application/json'},
        body: jsonEncode(bodyFirmar),
      );
      if (resp1.statusCode != 200) throw 'HTTP ${resp1.statusCode} al firmar NC';
      final d1 = jsonDecode(resp1.body);
      if (!(d1['CodigoError'] == 200 || d1['CodigoError']?.toString() == '200')) {
        throw d1['DescripcionError'] ?? 'Error al firmar NC';
      }

      // 3) Enviar al SRI
      final bodyEnviar = {
        'ruc': _ruc,
        'numero_establecimiento': estStr,
        'numero_punto_venta': ptoStr,
        'numero_secuencial': sec,
        'accion': 2,
      };
      final resp2 = await http.post(
        procUrl,
        headers: {'Authorization': 'Bearer ${_token ?? ''}', 'Content-Type': 'application/json'},
        body: jsonEncode(bodyEnviar),
      );
      if (resp2.statusCode != 200) throw 'HTTP ${resp2.statusCode} al enviar NC al SRI';
      final d2 = jsonDecode(resp2.body);
      if (!(d2['CodigoError'] == 200 || d2['CodigoError']?.toString() == '200')) {
        throw d2['DescripcionError'] ?? 'Error al enviar NC al SRI';
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Nota de crédito enviada al SRI.')));
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ListadoNotasCreditoScreen()));
  }

  // ---------------------- Helpers UI ---------------------------
  Future<void> _withLoading(String mensaje, Future<void> Function() action) async {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Flexible(child: Text(mensaje)),
              ],
            ),
          ),
        ),
      ),
    );

    try { await action(); }
    finally { if (mounted) Navigator.of(context, rootNavigator: true).pop(); }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------------- UI ----------------------------------
  @override
  Widget build(BuildContext context) {
    final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;

    /*final bool puedeGenerar = !_isOffline &&
        facturaSeleccionada != null &&
        productosNota.isNotEmpty &&
        motivoController.text.trim().isNotEmpty;*/

    return WillPopScope(
      onWillPop: () async {
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirmar salida'),
            content: const Text('¿Está seguro que desea salir sin guardar la nota de crédito?'),
            actions: [
              TextButton(child: const Text('Cancelar'), onPressed: () => Navigator.of(context).pop(false)),
              TextButton(child: const Text('Salir'), onPressed: () => Navigator.of(context).pop(true)),
            ],
          ),
        );
        return shouldExit ?? false;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true, // <- importante
        appBar: AppBar(
          backgroundColor: const Color(0xFF090452),
          title: const Text('Nueva Nota de Crédito'),
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            if (_isOffline)
              Container(
                width: double.infinity,
                color: Colors.red,
                padding: const EdgeInsets.all(8),
                child: const Center(
                  child: Text('Sin conexión a Internet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            Expanded(
              // <- el contenido completo ahora es scrollable con padding según teclado
              child: _isOffline
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.wifi_off, size: 56, color: Colors.red),
                            SizedBox(height: 8),
                            Text(
                              'Sin conexión a Internet',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _cargandoInicial
                      ? const Center(child: CircularProgressIndicator())
                      : (_error != null)
                          ? Center(child: Text(_error!))
                          : SingleChildScrollView(
                              padding: EdgeInsets.fromLTRB(16, 16, 16, (viewInsetsBottom > 0 ? viewInsetsBottom + 120 : 24)),
                              child: _formUI(), // solo construye la columna; sin Expanded internos
                            ),
            ),
          ],
        ),
        // Botón fijo y visible por encima del teclado
        bottomNavigationBar: facturaSeleccionada == null
          ? null
          : ValueListenableBuilder<TextEditingValue>(
              valueListenable: motivoController,
              builder: (context, value, _) {
                final viewInsetsBottom = MediaQuery.of(context).viewInsets.bottom;
                final puedeGenerar = !_isOffline &&
                    facturaSeleccionada != null &&
                    productosNota.isNotEmpty &&
                    value.text.trim().isNotEmpty;

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16, 8, 16, (viewInsetsBottom > 0 ? viewInsetsBottom + 8 : 16),
                    ),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('Generar Nota de Crédito'),
                      onPressed: puedeGenerar ? _generarNotaCredito : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: const Color(0xFFFF9600),     // color de fondo
                        foregroundColor: Colors.black,                // color de texto/ícono
                        disabledBackgroundColor: Colors.grey.shade400,
                        disabledForegroundColor: Colors.white70,
                      ),
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }

  Widget _formUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Punto de emisión
        DropdownButtonFormField<int>(
          value: puntoSeleccionadoId,
          decoration: const InputDecoration(labelText: 'Punto de Emisión', border: OutlineInputBorder()),
          items: puntosCredito.map((p) {
            final id = _asInt(p['id']) ?? 0;
            final establecimiento = (p['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
            final punto = (p['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
            return DropdownMenuItem(value: id, child: Text('$establecimiento - $punto'));
          }).toList(),
          //onChanged: (value) => setState(() => puntoSeleccionadoId = value), 
          onChanged: (value) async {
            setState(() => puntoSeleccionadoId = value);
            await _cargarSecuencialParaPunto(value);
          },
        ),
        const SizedBox(height: 8),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Secuencial del Punto',
              border: OutlineInputBorder(),
            ),
            child: Text(
              (secuencialActual ?? '—'),
              style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]), // monospace-like números tabulares
            ),
          ),
        const SizedBox(height: 12),

        // Seleccionar factura
        ElevatedButton.icon(
          onPressed: _mostrarSelectorFacturas,
          icon: const Icon(Icons.search),
          label: const Text('Seleccionar Factura'),
        ),

        if (facturaSeleccionada != null) ...[
          const SizedBox(height: 12),
          //Text('Factura: ${facturaSeleccionada!['nombre_cliente'] ?? ''}'),
          //Text('Fecha: ${facturaSeleccionada!['fecha_factura'] ?? ''}'),
          // Por este bloque:
          Builder(builder: (_) {
            final est = (facturaSeleccionada!['numero_establecimiento'] ?? '')
                .toString()
                .padLeft(3, '0');
            final pto = (facturaSeleccionada!['numero_punto_venta'] ?? '')
                .toString()
                .padLeft(3, '0');
            final sec = (facturaSeleccionada!['secuencia'] ?? '')
                .toString()
                .padLeft(9, '0');
            final numero = '$est-$pto-$sec';

            final nombre = (facturaSeleccionada!['nombre_cliente'] ?? '').toString();

            final rawFecha = (facturaSeleccionada!['fecha_factura'] ?? '').toString();
            String fecha = rawFecha;
            try { fecha = DateFormat('dd/MM/yyyy').format(DateTime.parse(rawFecha)); } catch (_) {}

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Factura: $numero', style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Nombre: $nombre'),
                Text('Fecha: $fecha'),
              ],
            );
          }),
          const SizedBox(height: 8),

          // Detalle productos (lista no scroll, delega scroll al padre)
          ListView.builder(
            itemCount: productosNota.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (_, i) {
              final p = productosNota[i];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  title: Text(p.descripcion, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cantidad: ${p.cantidad.toStringAsFixed(4)}'),
                      Text('Precio: \$${p.precio.toStringAsFixed(4)}'),
                      Text('Descuento: \$${p.descuento.toStringAsFixed(2)}'),
                      Text('IVA: ${(_porcentajeIvaFromIdCantidad(p.idCantidadIva) * 100).toStringAsFixed(0)}%'),
                      Text('Total: \$${p.totalConIva.toStringAsFixed(2)}'),
                      if ((p.descripcionAdicional ?? '').isNotEmpty)
                        Text('Descripción adicional: ${p.descripcionAdicional}'),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => setState(() => productosNota.removeAt(i)),
                  ),
                  onTap: () async {
                    final actualizado = await mostrarEditarProductoModal(
                      context,
                      p,
                      listaIvas,
                      esNotaCredito: true,
                    );
                    if (actualizado != null) setState(() => productosNota[i] = actualizado);
                  },
                ),
              );
            },
          ),

          // Totales
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Subtotal: \$${_subtotal.toStringAsFixed(2)}'),
                Text('Descuento: \$${_totalDescuento.toStringAsFixed(2)}'),
                Text('IVA: \$${_totalIva.toStringAsFixed(2)}'),
                Text('Total a devolver: \$${_totalPagar.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // Motivo
          TextField(
            controller: motivoController,
            decoration: const InputDecoration(labelText: 'Motivo de la nota de crédito', border: OutlineInputBorder()),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          // ya NO ponemos aquí el botón; está fijo abajo
        ],
      ],
    );
  }
}
