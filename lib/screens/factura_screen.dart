// FILE: lib/screens/factura_screen.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

import 'listado_facturas.dart';
import '../helpers/auth_storage.dart';
import '../models/cliente.dart';
import '../models/producto.dart';
import 'package:facturador_app/config.dart';
import 'package:flutter/services.dart';

// 👇 ajusta la ruta si tu proyecto usa otra carpeta
import 'cliente_screen.dart';
import 'producto_screen.dart';

class _Debouncer {
  _Debouncer(this.ms);
  final int ms;
  Timer? _t;
  void run(void Function() f) { _t?.cancel(); _t = Timer(Duration(milliseconds: ms), f); }
  void dispose() => _t?.cancel();
}

class NumericCommaToDotFormatter extends TextInputFormatter {
  NumericCommaToDotFormatter({this.maxDecimals = 4});
  final int maxDecimals;
  final _reg = RegExp(r'^\d*\.?\d*$'); // dígitos y un solo punto

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text.replaceAll(',', '.');

    if (text.isEmpty) {
      return newValue.copyWith(text: text);
    }
    if (text == '.') {
      return const TextEditingValue(
        text: '0.',
        selection: TextSelection.collapsed(offset: 2),
      );
    }
    if (!_reg.hasMatch(text)) {
      return oldValue;
    }

    final parts = text.split('.');
    if (parts.length > 2) {
      return oldValue;
    }

    if (parts.length == 2 && parts[1].length > maxDecimals) {
      text = '${parts[0]}.${parts[1].substring(0, maxDecimals)}';
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    final base = newValue.selection.baseOffset;
    final extent = newValue.selection.extentOffset;
    final delta = text.length - newValue.text.length;
    return TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: (base + delta).clamp(0, text.length),
        extentOffset: (extent + delta).clamp(0, text.length),
      ),
    );
  }
}

class FacturaScreen extends StatefulWidget {
  const FacturaScreen({super.key});

  @override
  State<FacturaScreen> createState() => _FacturaScreenState();
}

class _FacturaScreenState extends State<FacturaScreen> {
  // ---------------------- Endpoints ----------------------
  static const kObtenerClientesEndpoint   = '/api/movil/ObtenerClientes';
  static const kObtenerProductosEndpoint  = '/api/movil/ObtenerProductos';
  static const kObtenerPuntosEndpoint     = '/api/movil/ObtenerPuntosVenta';
  static const kObtenerFormasPagoEndpoint = '/api/movil/ObtenerFormasPago';
  static const kCrearFacturaEndpoint      = '/api/movil/CrearFactura';
  static const kProcesarFacturaEndpoint   = '/api/movil/ProcesarFactura';
  static const kDetalleFacturaEndpoint    = '/api/movil/ObtenerDetalleFactura';
  static const kObtenerSecuencialEndpoint = '/api/movil/ObtenerSecuencial';

  // ---------------------- Conectividad -------------------
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  // ---------------------- Sesión -------------------------
  String? _token;
  String? _ruc;

  // ---------------------- Estado de UI -------------------
  final Map<int, String> estadoDocumentoDescripcion = const {
    1: 'PENDIENTE',
    2: 'EN PROCESO SRI',
    3: 'ENVIADA SRI',
    4: 'AUTORIZADA',
    5: 'DEVUELTA',
    6: 'RECHAZADA',
    7: 'ANULADA',
  };

  // ---------------------- Datos de la factura ------------
  Cliente? clienteSeleccionado;
  List<Producto> productos = [];
  List<Map<String, dynamic>> puntosCombinados = [];
  int? puntoSeleccionadoId;
  String? secuencialActual;

  List<Map<String, dynamic>> formasPago = [];
  int? formaPagoSeleccionadaId;

  DateTime fechaFactura = DateTime.now();
  late TextEditingController observacionesController;

  // ---------------------- Catálogos -----------------------
  List<Map<String, dynamic>> _clientesBase  = [];
  List<Map<String, dynamic>> _productosBase = [];

  bool _cargandoInicial = true;
  String? _error;

  bool _cargandoClientes  = false;
  bool _cargandoProductos = false;

  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }

  @override
  void initState() {
    super.initState();
    observacionesController = TextEditingController();
    _initConnectivity();
    _initSessionThenLoad();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    observacionesController.dispose();
    super.dispose();
  }

  // ---------------------- Conectividad -------------------
  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() { _isOffline = _isNone(initial); });
    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isNone(event);
      if (offline != _isOffline) setState(() => _isOffline = offline);
    });
  }

  Widget _offlineView(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.wifi_off, size: 56, color: Colors.red),
            SizedBox(height: 8),
            Text('Sin conexión a Internet',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ---------------------- Sesión y RUC -------------------
  Future<void> _ensureRuc() async {
    if ((_ruc ?? '').isNotEmpty || _isOffline) return;
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}/api/movil/usuario');
      final resp = await http.post(uri, headers: {
        'Authorization': 'Bearer ${_token ?? ''}',
        'Accept': 'application/json',
      });
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final rucApi = (data['ruc'] ?? data['user']?['ruc'] ?? '').toString();
        if (rucApi.isNotEmpty) {
          _ruc = rucApi;
          final profile = await AuthStorage.readProfile() ?? {};
          await AuthStorage.saveProfile({...profile, 'ruc': rucApi});
        }
      }
    } catch (_) {}
  }

  // ---------------------- Carga inicial ------------------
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
        _cargarPuntos(),
        _cargarFormasPago(),
        _cargarClientesInicial(),
        _cargarProductosInicial(),
      ]);

      setState(() { _cargandoInicial = false; _error = null; });
    } catch (e) {
      setState(() { _cargandoInicial = false; _error = 'Error al iniciar pantalla: $e'; });
    }
  }

  // ---------------------- Cargas API ---------------------
  Future<void> _cargarPuntos() async {
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerPuntosEndpoint');
      final resp = await http.post(uri,
          headers: {
            'Authorization': 'Bearer ${_token ?? ''}',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'ruc': _ruc}));
      if (resp.statusCode != 200) {
        setState(() { puntosCombinados = []; puntoSeleccionadoId = null; });
        return;
      }
      final data = jsonDecode(resp.body);
      List raw = [];
      if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
        if (data['message'] is List) raw = data['message'];
        if (data['data'] is Map && data['data']['puntos'] is List) raw = data['data']['puntos'];
      }
      final todos = raw.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
      final soloFacturas = todos.where((p) {
        final v = p['id_tipo_comprobante'];
        final tipo = v is int ? v : int.tryParse(v?.toString() ?? '') ?? -1;
        return tipo == 1;
      }).toList();

      int? newSelected = puntoSeleccionadoId;
      final idsValidos = soloFacturas
          .map<int?>((p) => p['id'] is int ? p['id'] : int.tryParse(p['id']?.toString() ?? ''))
          .whereType<int>()
          .toList();

      if (idsValidos.isEmpty) {
        newSelected = null;
      } else if (newSelected == null || !idsValidos.contains(newSelected)) {
        newSelected = idsValidos.first;
      }

      setState(() { puntosCombinados = soloFacturas; puntoSeleccionadoId = newSelected; });
      await _cargarSecuencialParaPunto(newSelected);
    } catch (e) {
      setState(() { puntosCombinados = []; puntoSeleccionadoId = null; });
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
      final resp = await http.post(uri,
          headers: {
            'Authorization': 'Bearer ${_token ?? ''}',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'ruc': _ruc}));
      if (resp.statusCode != 200) {
        setState(() { formasPago = []; formaPagoSeleccionadaId = null; });
        return;
      }
      final data = jsonDecode(resp.body);
      List raw = [];
      if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
        if (data['data'] is List) raw = data['data'];
        else if (data['message'] is List) raw = data['message'];
        else if (data['data'] is Map && data['data']['formas_pago'] is List) raw = data['data']['formas_pago'];
      }
      final parsed = raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      final defMap = parsed.firstWhere(
        (e) => (e['descripcion'] ?? '').toString().toUpperCase().contains('SIN UTILIZACIÓN'),
        orElse: () => <String, dynamic>{},
      );
      setState(() {
        formasPago = parsed;
        if (defMap.isNotEmpty) {
          formaPagoSeleccionadaId = int.tryParse('${defMap['id']}');
        } else if (formasPago.isNotEmpty) {
          formaPagoSeleccionadaId = int.tryParse('${formasPago.first['id']}');
        } else {
          formaPagoSeleccionadaId = null;
        }
      });
    } catch (e) {
      setState(() { formasPago = []; formaPagoSeleccionadaId = null; });
    }
  }

  Future<void> _cargarClientesInicial() async {
    if (_cargandoClientes) return;
    _cargandoClientes = true;
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerClientesEndpoint');
      final resp = await http.post(uri,
          headers: {
            'Authorization': 'Bearer ${_token ?? ''}',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'ruc': _ruc}));
      if (resp.statusCode != 200) { setState(() => _clientesBase = []); return; }
      final data = jsonDecode(resp.body);
      final ok = data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200';
      if (!ok || data['message'] is! List) { setState(() => _clientesBase = []); return; }
      setState(() {
        _clientesBase = (data['message'] as List)
            .whereType<Map>()
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } catch (e) {
      setState(() => _clientesBase = []);
    } finally {
      _cargandoClientes = false;
    }
  }

  Future<void> _cargarProductosInicial() async {
    if (_cargandoProductos) return;
    _cargandoProductos = true;
    try {
      final uri = Uri.parse('${AppConfig.baseUrl}$kObtenerProductosEndpoint');
      final resp = await http.post(uri,
          headers: {
            'Authorization': 'Bearer ${_token ?? ''}',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'ruc': _ruc}));
      if (resp.statusCode != 200) {
        setState(() => _productosBase = []);
      } else {
        final data = jsonDecode(resp.body);
        List raw = [];
        if (data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200') {
          if (data['message'] is List) raw = data['message'];
          if (data['data'] is Map && data['data']['productos'] is List) raw = data['data']['productos'];
        }
        setState(() {
          _productosBase = raw.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
        });
      }
    } catch (e) {
      setState(() => _productosBase = []);
    } finally {
      _cargandoProductos = false;
    }
  }

  // ---------------------- Utils --------------------------
  Cliente _clienteFromApi(Map<String, dynamic> m) {
    return Cliente(
      id: int.tryParse('${m['id'] ?? 0}') ?? 0,
      ruc: (m['documento'] ?? '').toString(),
      nombre: (m['nombres'] ?? '').toString(),
      apellido: (m['apellidos'] ?? '').toString(),
      razonSocial: ((m['razon_social'] ?? '').toString().trim().isEmpty)
          ? null
          : (m['razon_social'] as String),
      direccion: (m['direccion'] ?? '').toString(),
      email: (m['email'] ?? '').toString(),
    );
  }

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

  // ---------------------- Crear desde esta pantalla -------
  Future<void> _crearNuevoCliente() async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ClienteScreen(returnOnSave: true),
      ),
    );

    if (result == null) return;

    await _cargarClientesInicial();

    String? idNew = result['id']?.toString();
    String? docNew = (result['documento'] ?? result['ruc'])?.toString();

    Map<String, dynamic>? elegido;
    if (idNew != null) {
      elegido = _clientesBase.firstWhere(
        (c) => '${c['id']}' == idNew,
        orElse: () => <String, dynamic>{},
      );
    }
    if ((elegido == null || elegido.isEmpty) && docNew != null) {
      elegido = _clientesBase.firstWhere(
        (c) => (c['documento'] ?? '').toString() == docNew,
        orElse: () => <String, dynamic>{},
      );
    }

    final mapFinal = (elegido != null && elegido.isNotEmpty)
        ? elegido
        : Map<String, dynamic>.from(result);

    setState(() { clienteSeleccionado = _clienteFromApi(mapFinal); });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cliente creado y seleccionado')),
    );
  }

  Future<void> _crearNuevoProducto() async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }

    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ProductoScreen(returnOnSave: true),
      ),
    );

    if (result == null) return;

    await _cargarProductosInicial();

    String? idNew = result['id']?.toString();
    String? codNew = (result['codigo'] ?? '').toString();

    Map<String, dynamic>? elegido;
    if (idNew != null) {
      elegido = _productosBase.firstWhere(
        (p) => '${p['id']}' == idNew,
        orElse: () => <String, dynamic>{},
      );
    }
    if ((elegido == null || elegido.isEmpty) && codNew.isNotEmpty) {
      elegido = _productosBase.firstWhere(
        (p) => (p['codigo'] ?? '').toString() == codNew,
        orElse: () => <String, dynamic>{},
      );
    }

    final m = (elegido != null && elegido.isNotEmpty)
        ? elegido
        : Map<String, dynamic>.from(result);

    final idCantidad = int.tryParse('${m['id_cantidad_iva'] ?? 0}') ?? 0;
    final porcIva = _porcentajeIvaFromIdCantidad(idCantidad);

    final p = Producto(
      id: int.tryParse('${m['id'] ?? 0}') ?? 0,
      codigo: (m['codigo'] ?? '').toString(),
      descripcion: (m['descripcion'] ?? m['descripcion_producto'] ?? '').toString(),
      precio: (m['precio'] is num) ? (m['precio'] as num).toDouble() : double.tryParse('${m['precio']}') ?? 0.0,
      cantidad: 1,
      descuento: 0.0,
      idCantidadIva: idCantidad,
      porcentajeIva: porcIva,
      descripcionAdicional: (m['descripcion_adicional'] ?? '').toString(),
    );

    setState(() => productos.add(p));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Producto "${p.descripcion}" agregado')),
    );
  }

  // ---------------------- Selectores ---------------------
  Future<void> _abrirSelectorCliente() async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }
    if (_clientesBase.isEmpty) await _cargarClientesInicial();
    if (_clientesBase.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se encontraron clientes')));
      return;
    }

    final base = _clientesBase.map<Map<String, dynamic>>((m) {
      final doc = (m['documento'] ?? '').toString();
      final nom = (m['nombres'] ?? '').toString();
      final ape = (m['apellidos'] ?? '').toString();
      final rs  = (m['razon_social'] ?? '').toString();
      return {...m, '_q': ('$doc $nom $ape $rs').toLowerCase()};
    }).toList();

    List<Map<String, dynamic>> lista = List.of(base);
    final controller = TextEditingController();
    final debouncer = _Debouncer(180);

    final elegido = await showModalBottomSheet<Cliente>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.96,
            expand: false,
            builder: (context, scrollController) {
              return StatefulBuilder(
                builder: (context, setSheetState) => Material(
                  color: Theme.of(context).dialogBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text('Selecciona un cliente',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                Navigator.of(context).pop();
                                await _crearNuevoCliente();
                              },
                              icon: const Icon(Icons.person_add_alt_1),
                              label: const Text('Nuevo'),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Buscar por documento, nombre o razón social',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            final q = v.toLowerCase().trim();
                            debouncer.run(() {
                              setSheetState(() {
                                lista = q.isEmpty
                                    ? List.of(base)
                                    : base.where((m) => (m['_q'] as String).contains(q)).toList();
                              });
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          itemExtent: 76,
                          itemCount: lista.length,
                          itemBuilder: (_, i) {
                            final c = lista[i];
                            final rs  = (c['razon_social'] ?? '').toString().trim();
                            final nyA = '${(c['nombres'] ?? '').toString().trim()} ${(c['apellidos'] ?? '').toString().trim()}'.trim();
                            final titulo = rs.isNotEmpty ? rs : (nyA.isNotEmpty ? nyA : 'Sin nombre');
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                              child: ListTile(
                                tileColor: Theme.of(context).colorScheme.surface.withOpacity(0.6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                title: Text(titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
                                subtitle: Text('Doc.: ${(c['documento'] ?? '').toString()}'),
                                onTap: () => Navigator.of(context).pop(_clienteFromApi(c)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (elegido != null) setState(() => clienteSeleccionado = elegido);
    debouncer.dispose();
  }

  Future<void> _abrirSelectorProducto() async {
    if (_isOffline) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet'))); return; }
    if (_productosBase.isEmpty) await _cargarProductosInicial();
    if (_productosBase.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se encontraron productos'))); return; }

    final base = _productosBase.map<Map<String, dynamic>>((m) {
      final desc = (m['descripcion'] ?? m['descripcion_producto'] ?? '').toString();
      final cod  = (m['codigo'] ?? '').toString();
      return {...m, '_q': ('$desc $cod').toLowerCase()};
    }).toList();

    List<Map<String, dynamic>> lista = List.of(base);
    final controller = TextEditingController();
    final debouncer = _Debouncer(180);

    final elegido = await showModalBottomSheet<Producto>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.96,
            expand: false,
            builder: (context, scrollController) {
              return StatefulBuilder(
                builder: (context, setSheetState) => Material(
                  color: Theme.of(context).dialogBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Container(width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text('Selecciona un producto',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                Navigator.of(context).pop();
                                await _crearNuevoProducto();
                              },
                              icon: const Icon(Icons.add_box_outlined),
                              label: const Text('Nuevo'),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          decoration: const InputDecoration(
                            hintText: 'Buscar producto...',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) {
                            final q = v.toLowerCase().trim();
                            debouncer.run(() {
                              setSheetState(() {
                                lista = q.isEmpty
                                    ? List.of(base)
                                    : base.where((m) => (m['_q'] as String).contains(q)).toList();
                              });
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          itemExtent: 76,
                          itemCount: lista.length,
                          itemBuilder: (_, i) {
                            final m = lista[i];
                            final idCantidad = int.tryParse('${m['id_cantidad_iva'] ?? 0}') ?? 0;
                            final porcIva = _porcentajeIvaFromIdCantidad(idCantidad);

                            final p = Producto(
                              id: int.tryParse('${m['id'] ?? 0}') ?? 0,
                              codigo: (m['codigo'] ?? '').toString(),
                              descripcion: (m['descripcion'] ?? m['descripcion_producto'] ?? '').toString(),
                              precio: (m['precio'] is num) ? (m['precio'] as num).toDouble() : double.tryParse('${m['precio']}') ?? 0.0,
                              cantidad: 1,
                              descuento: 0.0,
                              idCantidadIva: idCantidad,
                              porcentajeIva: porcIva,
                              descripcionAdicional: (m['descripcion_adicional'] ?? '').toString(),
                            );

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                              child: ListTile(
                                tileColor: Theme.of(context).colorScheme.surface.withOpacity(0.6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                title: Text(p.descripcion, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('Precio: \$${p.precio.toStringAsFixed(2)} • IVA: ${(p.porcentajeIva * 100).toStringAsFixed(0)}%'),
                                onTap: () => Navigator.of(context).pop(p),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    if (elegido != null) setState(() => productos.add(elegido));
    debouncer.dispose();
  }

  // ---------------------- Totales ------------------------
  double get subtotal        => productos.fold(0, (s, p) => s + p.precio * p.cantidad);
  double get totalIva        => productos.fold(0, (s, p) => s + p.valorIva);
  double get totalDescuento  => productos.fold(0, (s, p) => s + p.descuento);
  double get total           => productos.fold(0, (s, p) => s + p.totalConIva);

  // ---------------------- Guardar/Enviar -----------------
  Future<void> _guardarYEnviar() async {
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sin conexión a Internet')));
      return;
    }
    if (clienteSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un cliente')));
      return;
    }
    if (productos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agrega al menos un producto')));
      return;
    }

    final punto = puntosCombinados.firstWhere(
      (p) => int.tryParse('${p['id']}') == puntoSeleccionadoId,
      orElse: () => {},
    );
    if (punto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona un punto de emisión')));
      return;
    }

    final forma = formasPago.firstWhere(
      (f) => int.tryParse('${f['id']}') == (formaPagoSeleccionadaId ?? -1),
      orElse: () => {},
    );
    if (forma.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona una forma de pago')));
      return;
    }

    final fechaISO = DateTime(fechaFactura.year, fechaFactura.month, fechaFactura.day)
        .toIso8601String().split('T').first;

    final estStr = (punto['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
    final ptoStr = (punto['numero_punto_venta'] ?? '').toString().padLeft(3, '0');

    final prods = productos.map((p) {
      final porcFactor = _porcentajeIvaFromIdCantidad(p.idCantidadIva);
      final base  = p.precio * p.cantidad;
      final iva   = ((base * porcFactor) * 100).round() / 100.0;
      final total = ((base + iva - p.descuento) * 100).round() / 100.0;
      return {
        'id': p.id,
        'codigo': p.codigo,
        'descripcion': p.descripcion,
        'cantidad': p.cantidad,
        'precio': p.precio,
        'total_iva': porcFactor,         // factor 0.xx
        'precio_total': total,
        'descuento': p.descuento,
        'descripcion_adicional': p.descripcionAdicional ?? '',
        'id_cantidad_iva': p.idCantidadIva,
      };
    }).toList();

    final bodyCrear = {
      'ruc': _ruc,
      'documento_cliente': clienteSeleccionado!.ruc,
      'numero_establecimiento': estStr,
      'numero_punto_venta': ptoStr,
      'fecha_emision': fechaISO,
      'id_forma_pago': formaPagoSeleccionadaId,
      'observaciones': observacionesController.text.trim(),
      'productos': jsonEncode(prods), // backend lo espera como string
    };

    await _withLoading('Enviando factura al SRI...', () async {
      // 1) Crear
      final crearUrl = Uri.parse('${AppConfig.baseUrl}$kCrearFacturaEndpoint');
      final respCrear = await http.post(crearUrl,
          headers: {
            'Authorization': 'Bearer ${_token ?? ''}',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(bodyCrear));
      if (respCrear.statusCode != 200) { throw 'HTTP ${respCrear.statusCode} al crear factura'; }
      final dCrear = jsonDecode(respCrear.body);
      if (!(dCrear['CodigoError'] == 200 || dCrear['CodigoError']?.toString() == '200')) {
        throw dCrear['DescripcionError'] ?? 'Error al crear factura';
      }
      final factura = dCrear['data']?['factura'];
      if (factura == null) throw 'Respuesta sin factura';
      final sec = factura['secuencia'];

      // 2) Firmar
      final procUrl = Uri.parse('${AppConfig.baseUrl}$kProcesarFacturaEndpoint');
      final resp1 = await http.post(procUrl,
          headers: {'Authorization': 'Bearer ${_token ?? ''}', 'Content-Type': 'application/json'},
          body: jsonEncode({
            'ruc': _ruc,
            'numero_establecimiento': estStr,
            'numero_punto_venta': ptoStr,
            'numero_secuencial': sec,
            'accion': 1,
            'motivo_anulacion': 'Firma',
          }));
      if (resp1.statusCode != 200) throw 'HTTP ${resp1.statusCode} al firmar';
      final d1 = jsonDecode(resp1.body);
      if (!(d1['CodigoError'] == 200 || d1['CodigoError']?.toString() == '200')) {
        throw d1['DescripcionError'] ?? 'Error al firmar';
      }

      // 3) Enviar SRI
      final resp2 = await http.post(procUrl,
          headers: {'Authorization': 'Bearer ${_token ?? ''}', 'Content-Type': 'application/json'},
          body: jsonEncode({
            'ruc': _ruc,
            'numero_establecimiento': estStr,
            'numero_punto_venta': ptoStr,
            'numero_secuencial': sec,
            'accion': 2,
            'motivo_anulacion': 'Envío al SRI',
          }));
      if (resp2.statusCode != 200) throw 'HTTP ${resp2.statusCode} al enviar al SRI';
      final d2 = jsonDecode(resp2.body);
      if (!(d2['CodigoError'] == 200 || d2['CodigoError']?.toString() == '200')) {
        throw d2['DescripcionError'] ?? 'Error al enviar al SRI';
      }

      // 4) Detalle/Estado
      final detUrl = Uri.parse('${AppConfig.baseUrl}$kDetalleFacturaEndpoint');
      final respDet = await http.post(detUrl,
          headers: {'Authorization': 'Bearer ${_token ?? ''}', 'Content-Type': 'application/json'},
          body: jsonEncode({
            'ruc': _ruc,
            'numero_establecimiento': estStr,
            'numero_punto_venta': ptoStr,
            'numero_secuencial': sec,
          }));
      if (respDet.statusCode == 200) {
        final dDet = jsonDecode(respDet.body);
        if (dDet['CodigoError'] == 200 && dDet['message'] != null) {
          final f = dDet['message'];
          final estadoDesc = estadoDocumentoDescripcion[
            int.tryParse('${f['id_estado_documento'] ?? 0}') ?? 0
          ] ?? 'Desconocido';
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('✅ Estado actualizado: $estadoDesc')),
            );
          }
        }
      }
    });

    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ListadoFacturasScreen()));
  }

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
    try { await action(); } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  // ---------------------- Editor de producto --------------
  Future<Producto?> _mostrarEditorProductoModal(BuildContext context, Producto original) async {
    final cantCtrl = TextEditingController(text: original.cantidad.toStringAsFixed(4));
    final precioCtrl = TextEditingController(text: original.precio.toStringAsFixed(4));
    final descCtrl = TextEditingController(text: original.descuento.toStringAsFixed(2));
    final descAdicCtrl = TextEditingController(text: (original.descripcionAdicional ?? '').toString());

    int idCantidadIvaSel = original.idCantidadIva;

    final ivaOpciones = <Map<String, dynamic>>[
      {'id': 1, 'label': 'IVA 0%',  'factor': _porcentajeIvaFromIdCantidad(1)},
      {'id': 2, 'label': 'IVA 12%', 'factor': _porcentajeIvaFromIdCantidad(2)},
      {'id': 3, 'label': 'IVA 14%', 'factor': _porcentajeIvaFromIdCantidad(3)},
      {'id': 4, 'label': 'IVA 15%', 'factor': _porcentajeIvaFromIdCantidad(4)},
      {'id': 5, 'label': 'IVA 5%',  'factor': _porcentajeIvaFromIdCantidad(5)},
      {'id': 8, 'label': 'IVA 8%',  'factor': _porcentajeIvaFromIdCantidad(8)},
      {'id': 9, 'label': 'IVA 13%', 'factor': _porcentajeIvaFromIdCantidad(9)},
    ];

    Producto? resultado;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Editar producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: cantCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [NumericCommaToDotFormatter(maxDecimals: 4)],
                decoration: const InputDecoration(labelText: 'Cantidad', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: precioCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [NumericCommaToDotFormatter(maxDecimals: 4)],
                decoration: const InputDecoration(labelText: 'Precio', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [NumericCommaToDotFormatter(maxDecimals: 2)],
                decoration: const InputDecoration(labelText: 'Descuento', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                value: idCantidadIvaSel,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'IVA', border: OutlineInputBorder()),
                items: ivaOpciones
                    .map((m) => DropdownMenuItem<int>(value: m['id'] as int, child: Text(m['label'] as String)))
                    .toList(),
                onChanged: (v) { if (v != null) idCantidadIvaSel = v; },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descAdicCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Descripción adicional', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              double _toD(String v, {double def = 0}) => double.tryParse(v.replaceAll(',', '.')) ?? def;
              final nuevaCantidad = _toD(cantCtrl.text, def: original.cantidad);
              final nuevoPrecio   = _toD(precioCtrl.text, def: original.precio);
              final nuevoDesc     = _toD(descCtrl.text, def: original.descuento);
              final nuevoPorc     = _porcentajeIvaFromIdCantidad(idCantidadIvaSel);

              resultado = Producto(
                id: original.id,
                codigo: original.codigo,
                descripcion: original.descripcion,
                precio: nuevoPrecio,
                cantidad: nuevaCantidad,
                descuento: nuevoDesc,
                idCantidadIva: idCantidadIvaSel,
                porcentajeIva: nuevoPorc,
                descripcionAdicional: descAdicCtrl.text.trim(),
              );
              Navigator.of(context).pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    return resultado;
  }

  // ---------------------- UI -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF090452),
        foregroundColor: Colors.white,
        title: const Text('Facturación'),
      ),
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          if (_isOffline)
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(8),
              child: const Center(
                child: Text('Sin conexión a Internet',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          Expanded(
            child: _isOffline
                ? _offlineView('Conéctate para emitir una factura.')
                : _cargandoInicial
                    ? const Center(child: CircularProgressIndicator())
                    : (_error != null)
                        ? Center(child: Text(_error!))
                        : _formUI(),
          ),
        ],
      ),
      bottomNavigationBar: AnimatedPadding(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 8, bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _guardarYEnviar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: const Color(0xFFFF9600),
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.grey.shade400,
                disabledForegroundColor: Colors.white70,
              ),
              child: const Text('Generar Factura'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formUI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Column(
        children: [
          DropdownButtonFormField<int>(
            value: puntoSeleccionadoId,
            decoration: const InputDecoration(labelText: 'Punto de Emisión', border: OutlineInputBorder()),
            items: puntosCombinados.map((p) {
              final id = int.tryParse('${p['id']}') ?? 0;
              final est = (p['numero_establecimiento'] ?? '').toString().padLeft(3, '0');
              final pun = (p['numero_punto_venta'] ?? '').toString().padLeft(3, '0');
              return DropdownMenuItem(value: id, child: Text('$est - $pun'));
            }).toList(),
            //onChanged: (v) => setState(() => puntoSeleccionadoId = v),
            onChanged: (v) async {
              setState(() => puntoSeleccionadoId = v);
              await _cargarSecuencialParaPunto(v);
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

          DropdownButtonFormField<int>(
            value: formaPagoSeleccionadaId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Forma de Pago', border: OutlineInputBorder()),
            items: formasPago.map((f) {
              final id = int.tryParse('${f['id']}') ?? 0;
              final desc = (f['descripcion'] ?? '').toString();
              return DropdownMenuItem(value: id, child: Text(desc));
            }).toList(),
            onChanged: (v) => setState(() => formaPagoSeleccionadaId = v),
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: fechaFactura,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                helpText: 'Selecciona la fecha de la factura',
                locale: const Locale('es', 'ES'),
              );
              if (picked != null) setState(() => fechaFactura = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Fecha de Factura', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today),
              ),
              child: Text('${fechaFactura.day.toString().padLeft(2, '0')}/${fechaFactura.month.toString().padLeft(2, '0')}/${fechaFactura.year}'),
            ),
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: _abrirSelectorCliente,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Cliente', border: OutlineInputBorder(), suffixIcon: Icon(Icons.search),
              ),
              child: Text(
                clienteSeleccionado != null
                    ? (clienteSeleccionado!.razonSocial?.isNotEmpty == true
                        ? clienteSeleccionado!.razonSocial!
                        : '${clienteSeleccionado!.nombre} ${clienteSeleccionado!.apellido ?? ''}'.trim())
                    : 'Seleccionar cliente',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _crearNuevoCliente,
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Nuevo cliente'),
            ),
          ),

          const SizedBox(height: 12),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: productos.length,
            itemBuilder: (_, i) {
              final p = productos[i];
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
                      Text('IVA: ${(p.porcentajeIva * 100).toStringAsFixed(0)}%'),
                      Text('Total: \$${p.totalConIva.toStringAsFixed(2)}'),
                      if ((p.descripcionAdicional ?? '').isNotEmpty)
                        Text('Descripción adicional: ${p.descripcionAdicional}'),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => setState(() => productos.removeAt(i)),
                  ),
                  onTap: () async {
                    final editado = await _mostrarEditorProductoModal(context, productos[i]);
                    if (editado != null) setState(() => productos[i] = editado);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _abrirSelectorProducto,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Agregar Producto'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _crearNuevoProducto,
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Nuevo producto'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Subtotal: \$${subtotal.toStringAsFixed(2)}'),
                Text('IVA: \$${totalIva.toStringAsFixed(2)}'),
                Text('Descuento: \$${totalDescuento.toStringAsFixed(2)}'),
                const Divider(),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(6)),
                  child: Text('Total: \$${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: observacionesController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Observaciones', border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }
}
