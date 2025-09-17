import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // <- compute
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:facturador_app/widgets/custom_button.dart';
import 'package:facturador_app/helpers/api_helper.dart';
import 'package:facturador_app/helpers/session_helper.dart';
import 'package:facturador_app/config.dart';

import 'dashboard_screen.dart';
import 'cliente_screen.dart';
import 'producto_screen.dart';
import 'establecimiento_screen.dart';
import 'punto_venta_screen.dart';

/// ---------- Debouncer simple ----------
class _Debouncer {
  _Debouncer(this.delay);
  final Duration delay;
  Timer? _t;
  void run(VoidCallback f) {
    _t?.cancel();
    _t = Timer(delay, f);
  }
  void dispose() => _t?.cancel();
}

/// ---------- Filtro en isolate (top-level) ----------
List<Map<String, dynamic>> _filterRecordsIsolate(Map<String, dynamic> args) {
  final List base = args['base'] as List;
  final int selected = args['selected'] as int;     // 0..3
  final bool soloActivos = args['soloActivos'] as bool;
  final String q = (args['q'] as String).toLowerCase();

  int _estadoToInt(dynamic v) {
    if (v is bool) return v ? 1 : 0;
    final x = int.tryParse('$v');
    return x ?? 1;
  }

  bool matchEstado(Map m) => soloActivos ? _estadoToInt(m['estado']) == 1 : _estadoToInt(m['estado']) == 0;

  bool matchTexto(Map m) {
    if (q.isEmpty) return true;
    switch (selected) {
      case 0:
        final doc = (m['documento'] ?? '').toString().toLowerCase();
        final nom = (m['nombres'] ?? '').toString().toLowerCase();
        final ape = (m['apellidos'] ?? '').toString().toLowerCase();
        final rs  = (m['razon_social'] ?? '').toString().toLowerCase();
        return doc.contains(q) || nom.contains(q) || ape.contains(q) || rs.contains(q);
      case 1:
        final desc = (m['descripcion'] ?? m['descripcion_producto'] ?? '').toString().toLowerCase();
        final cod  = (m['codigo'] ?? '').toString().toLowerCase();
        return desc.contains(q) || cod.contains(q);
      case 2:
        final nomCom = (m['nombre_comercial'] ?? '').toString().toLowerCase();
        final numEst = (m['numero_establecimiento'] ?? '').toString();
        return nomCom.contains(q) || numEst.contains(q);
      case 3:
        final est = (m['numero_establecimiento'] ?? '').toString();
        final pto = (m['numero_punto_venta'] ?? '').toString();
        final sec = (m['secuencia'] ?? '').toString();
        return est.contains(q) || pto.contains(q) || sec.contains(q);
      default:
        return true;
    }
  }

  // Nota: base ya es List<Map<String,dynamic>> en runtime.
  final out = <Map<String, dynamic>>[];
  for (final e in base) {
    final m = (e as Map).cast<String, dynamic>();
    if (matchEstado(m) && matchTexto(m)) out.add(m);
  }
  return out;
}

class NuevoRegistroScreen extends StatefulWidget {
  final int initialTab;
  const NuevoRegistroScreen({super.key, this.initialTab = 0});

  @override
  _NuevoRegistroScreenState createState() => _NuevoRegistroScreenState();
}

class _NuevoRegistroScreenState extends State<NuevoRegistroScreen> {
  // -------- Conectividad (v5/v6 compatible) ----------
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;
  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }
  Future<void> _initConnectivity() async {
    final init = await Connectivity().checkConnectivity();
    setState(() => _isOffline = _isNone(init));
    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isNone(event);
      if (offline != _isOffline) setState(() => _isOffline = offline);
    });
  }

  void _changeTab(int idx) {
    if (_selectedOption == idx) return;

    // Reinicia filtros/estado visual
    setState(() {
      _selectedOption = idx;
      _showEliminados = false;        // switch siempre en OFF al cambiar
    });

    // Limpiar la caja de búsqueda (el listener ya aplica filtros con debounce)
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    // Carga del nuevo tipo
    _loadRecords();
  }

  // -------- Estado ----------
  int _selectedOption = 0; // 0..3
  final TextEditingController _searchController = TextEditingController();
  final _Debouncer _debouncer = _Debouncer(const Duration(milliseconds: 200));

  List<Map<String, dynamic>> _records = [];      // filtrados
  List<Map<String, dynamic>> _recordsBase = [];  // crudos
  bool _isLoading = true;
  bool _showEliminados = false;
  String? _error;
  bool _filtering = false; // spinner pequeño al filtrar

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.initialTab;
    _searchController.addListener(() {
      _debouncer.run(_aplicarFiltrosAsync); // <- debounce
    });
    _initConnectivity();
    _loadRecords();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // -------- Vista offline ----------
  Widget _offlineView() {
    return RefreshIndicator(
      onRefresh: _loadRecords,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 60),
          Icon(Icons.wifi_off, size: 48, color: Colors.red),
          SizedBox(height: 12),
          Center(child: Text('Sin conexión a Internet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          SizedBox(height: 8),
          Center(child: Text('Desliza hacia abajo para reintentar')),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  // -------- Cargar desde API ----------
  Future<void> _loadRecords() async {
    if (_isOffline) {
      setState(() {
        _isLoading = false;
        _error = 'Sin conexión a Internet';
        _records = [];
        _recordsBase = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final ruc = await SessionHelper.getRucEnsured();
      if (ruc == null || ruc.isEmpty) {
        _showErrorDialog('Sesión', 'No se encontró el RUC del usuario. Inicia sesión nuevamente.');
        setState(() {
          _records = [];
          _recordsBase = [];
          _isLoading = false;
        });
        return;
      }

      String endpoint = switch (_selectedOption) {
        0 => '${AppConfig.baseUrl}/api/movil/ObtenerClientes',
        1 => '${AppConfig.baseUrl}/api/movil/ObtenerProductos',
        2 => '${AppConfig.baseUrl}/api/movil/ObtenerEstablecimientos',
        _ => '${AppConfig.baseUrl}/api/movil/ObtenerPuntosVenta',
      };

      final res = await ApiHelper.post(
        context,
        endpoint,
        body: jsonEncode({'ruc': ruc}),
      );

      List<Map<String, dynamic>> parsed = [];
      final data = (res.data as Map).cast<String, dynamic>();
      final ok = data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200';

      if (ok) {
        if (data['message'] is List) {
          parsed = (data['message'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        final dat = data['data'];
        if (dat is Map<String, dynamic>) {
          final List? rawList = switch (_selectedOption) {
            0 => dat['clientes'] as List?,
            1 => dat['productos'] as List?,
            2 => dat['establecimientos'] as List?,
            _ => dat['puntos'] as List?,
          };
          if (rawList != null) {
            parsed = rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
          }
        }
      } else {
        _showErrorDialog('Error', res.errorMessage ?? 'No se pudieron cargar los datos.');
      }

      setState(() => _recordsBase = parsed);
      await _aplicarFiltrosAsync(); // primera pasada
    } catch (e) {
      setState(() {
        _recordsBase = [];
        _records = [];
        _error = 'Error cargando registros: $e';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // -------- Filtros (async + isolate) ----------
  Future<void> _aplicarFiltrosAsync() async {
    final q = _searchController.text.trim();
    final args = <String, dynamic>{
      'base': _recordsBase,
      'selected': _selectedOption,
      'soloActivos': !_showEliminados,
      'q': q,
    };

    setState(() => _filtering = true);
    final result = await compute(_filterRecordsIsolate, args);
    if (!mounted) return;
    setState(() {
      _records = result;
      _filtering = false;
    });
  }

  String _formatNumber(int number, {int leadingZeros = 2}) => number.toString().padLeft(leadingZeros, '0');

  // -------- UI ----------
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2;

    String tipoRegistro = switch (_selectedOption) {
      0 => 'clientes',
      1 => 'productos',
      2 => 'establecimientos',
      _ => 'puntos de venta',
    };

    return Scaffold(
      backgroundColor: Colors.white,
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
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen())),
                ),
                const Text('Registros', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: Image.asset('assets/images/ayuda.png', width: 24, height: 24), onPressed: () {}),
              ],
            ),
          ),

          if (_isOffline)
            Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(8),
              child: const Center(
                child: Text('Sin conexión a Internet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),

          // Contenido
          Expanded(
            child: _isOffline
                ? _offlineView()
                : RefreshIndicator(
                    onRefresh: _loadRecords,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : (_error != null)
                            ? ListView(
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
                              )
                            : CustomScrollView(
                                cacheExtent: 1000,
                                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                                slivers: [
                                  // --- Botones de selección ---
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              SizedBox(
                                                width: buttonWidth,
                                                child: CustomButton(
                                                  text: 'Clientes',
                                                  backgroundColor: _selectedOption == 0 ? const Color(0xFFFF9600) : const Color(0xFFCDE3FF),
                                                  textColor: _selectedOption == 0 ? Colors.white : const Color(0xFF090452),
                                                  onPressed: () => _changeTab(0),
                                                  fontSize: 14,
                                                  isBold: true,
                                                ),
                                              ),
                                              SizedBox(
                                                width: buttonWidth,
                                                child: CustomButton(
                                                  text: 'Productos',
                                                  backgroundColor: _selectedOption == 1 ? const Color(0xFFFF9600) : const Color(0xFFCDE3FF),
                                                  textColor: _selectedOption == 1 ? Colors.white : const Color(0xFF090452),
                                                  onPressed: () => _changeTab(1), 
                                                  fontSize: 14,
                                                  isBold: true,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              SizedBox(
                                                width: buttonWidth,
                                                child: CustomButton(
                                                  text: 'Establecimientos',
                                                  backgroundColor: _selectedOption == 2 ? const Color(0xFFFF9600) : const Color(0xFFCDE3FF),
                                                  textColor: _selectedOption == 2 ? Colors.white : const Color(0xFF090452),
                                                  onPressed: () => _changeTab(2), 
                                                  fontSize: 14,
                                                  isBold: true,
                                                ),
                                              ),
                                              SizedBox(
                                                width: buttonWidth,
                                                child: CustomButton(
                                                  text: 'Puntos de venta',
                                                  backgroundColor: _selectedOption == 3 ? const Color(0xFFFF9600) : const Color(0xFFCDE3FF),
                                                  textColor: _selectedOption == 3 ? Colors.white : const Color(0xFF090452),
                                                  onPressed: () => _changeTab(3), 
                                                  fontSize: 14,
                                                  isBold: true,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // --- Búsqueda ---
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                      child: Stack(
                                        alignment: Alignment.centerRight,
                                        children: [
                                          TextField(
                                            controller: _searchController,
                                            decoration: InputDecoration(
                                              hintText: 'Buscar...',
                                              prefixIcon: const Icon(Icons.search),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                          if (_filtering)
                                            const Padding(
                                              padding: EdgeInsets.only(right: 12),
                                              child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // --- Encabezado & switch ---
                                  SliverToBoxAdapter(
                                    child: Column(
                                      children: [
                                        const SizedBox(height: 16),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(24, 16, 16, 4),
                                          child: Row(
                                            children: [
                                              Image.asset(
                                                _selectedOption == 0
                                                    ? 'assets/images/clientes.png'
                                                    : _selectedOption == 1
                                                        ? 'assets/images/productos.png'
                                                        : _selectedOption == 2
                                                            ? 'assets/images/establecimientos.png'
                                                            : 'assets/images/puntos_venta.png',
                                                width: 24, height: 24,
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                _selectedOption == 0
                                                    ? 'Clientes'
                                                    : _selectedOption == 1
                                                        ? 'Productos'
                                                        : _selectedOption == 2
                                                            ? 'Establecimientos'
                                                            : 'Puntos de venta',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Color(0xFF090452),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(16, 16, 24, 0),
                                          child: Row(
                                            children: [
                                              Switch(
                                                value: _showEliminados,
                                                activeColor: const Color(0xFFFF9600),
                                                onChanged: (v) {
                                                  setState(() => _showEliminados = v);
                                                  _debouncer.run(_aplicarFiltrosAsync);
                                                },
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  "Mostrar $tipoRegistro eliminados",
                                                  style: const TextStyle(color: Color(0xFF090452), fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                      ],
                                    ),
                                  ),

                                  // --- Lista (virtualizada) ---
                                  if (_records.isEmpty)
                                    const SliverToBoxAdapter(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(vertical: 40),
                                        child: Center(child: Text('No hay registros disponibles')),
                                      ),
                                    )
                                  else
                                    SliverList.builder(
                                      itemCount: _records.length,
                                      itemBuilder: (context, index) => _buildRecordItem(_records[index]),
                                    ),
                                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                                ],
                              ),
                  ),
          ),

          // Pie (botón agregar)
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: CustomButton(
              text: switch (_selectedOption) {
                0 => '+ Agregar nuevo cliente',
                1 => '+ Agregar nuevo producto',
                2 => '+ Agregar nuevo establecimiento',
                _ => '+ Agregar nuevo punto de venta',
              },
              backgroundColor: const Color(0xFFFF9600),
              textColor: Colors.white,
              onPressed: () {
                switch (_selectedOption) {
                  case 0: Navigator.push(context, MaterialPageRoute(builder: (_) => const ClienteScreen())); break;
                  case 1: Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductoScreen())); break;
                  case 2: Navigator.push(context, MaterialPageRoute(builder: (_) => const EstablecimientoScreen())); break;
                  case 3: Navigator.push(context, MaterialPageRoute(builder: (_) => const PuntoVentaScreen())); break;
                }
              },
              fontSize: 14,
              isBold: true,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // -------- Render items ----------
  Widget _buildRecordItem(Map<String, dynamic> record) {
    switch (_selectedOption) {
      case 0: return _buildClienteItem(record);
      case 1: return _buildProductoItem(record);
      case 2: return _buildEstablecimientoItem(record);
      case 3: return _buildPuntoVentaItem(record);
      default: return const SizedBox.shrink();
    }
  }

  Widget _buildClienteItem(Map<String, dynamic> record) {
    final tipoDocumento = record['id_tipo_documento'] == 2
        ? 'RUC'
        : record['id_tipo_documento'] == 3 ? 'Pasaporte' : 'Cédula';
    final nombre = record['id_tipo_documento'] == 2
        ? (record['razon_social'] ?? '')
        : '${record['nombres'] ?? ''} ${record['apellidos'] ?? ''}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('$tipoDocumento ${record['documento'] ?? ''}'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Image.asset('assets/images/editar.png', width: 24, height: 24),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ClienteScreen(cliente: record))),
                ),
                IconButton(
                  icon: Image.asset('assets/images/eliminar.png', width: 24, height: 24),
                  onPressed: () => _confirmarRecuperarEliminar(
                    context,
                    "Eliminar cliente",
                    "¿Está seguro que desea eliminar este cliente?",
                    () => _actualizarEstadoRegistro(record, 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductoItem(Map<String, dynamic> record) {
    final tipoProducto = record['id_tipo_producto'] == 1 ? 'SERVICIO' : 'BIENES';
    double _toD(v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tipoProducto, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text((record['descripcion'] ?? '').toString()),
            const SizedBox(height: 4),
            Text('\$${_toD(record['precio']).toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Image.asset('assets/images/editar.png', width: 24, height: 24),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductoScreen(producto: record))),
                ),
                IconButton(
                  icon: Image.asset('assets/images/eliminar.png', width: 24, height: 24),
                  onPressed: () => _confirmarRecuperarEliminar(
                    context,
                    "Eliminar producto",
                    "¿Está seguro que desea eliminar este producto?",
                    () => _actualizarEstadoRegistro(record, 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstablecimientoItem(Map<String, dynamic> record) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text((record['nombre_comercial'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Código del establecimiento: ${_formatNumber(int.tryParse('${record['numero_establecimiento'] ?? 0}') ?? 0)}'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Image.asset('assets/images/editar.png', width: 24, height: 24),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EstablecimientoScreen(establecimiento: record))),
                ),
                IconButton(
                  icon: Image.asset('assets/images/eliminar.png', width: 24, height: 24),
                  onPressed: () => _confirmarRecuperarEliminar(
                    context,
                    "Eliminar establecimiento",
                    "¿Está seguro que desea eliminar este establecimiento?",
                    () => _actualizarEstadoRegistro(record, 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPuntoVentaItem(Map<String, dynamic> record) {
    final tipoComprobante = [
      'FACTURA',
      'LÍQUIDACIÓN DE COMPRA',
      'NOTA DE CRÉDITO',
      'NOTA DE DÉBITO',
      'GUÍA DE REMISIÓN',
      'COMPROBANTE DE RETENCIÓN'
    ][((int.tryParse('${record['id_tipo_comprobante'] ?? 1}') ?? 1) - 1).clamp(0, 5)];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tipoComprobante, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Establecimiento: ${_formatNumber(int.tryParse('${record['numero_establecimiento'] ?? 0}') ?? 0)}'),
            const SizedBox(height: 4),
            Text('Punto de venta: ${_formatNumber(int.tryParse('${record['numero_punto_venta'] ?? 0}') ?? 0)}'),
            const SizedBox(height: 4),
            Text('Secuencia: ${_formatNumber(int.tryParse('${record['secuencia'] ?? 0}') ?? 0, leadingZeros: 8)}'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Image.asset('assets/images/editar.png', width: 24, height: 24),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PuntoVentaScreen(puntoVenta: record))),
                ),
                IconButton(
                  icon: Image.asset('assets/images/eliminar.png', width: 24, height: 24),
                  onPressed: () => _confirmarRecuperarEliminar(
                    context,
                    "Eliminar punto de venta",
                    "¿Está seguro que desea eliminar este punto de venta?",
                    () => _actualizarEstadoRegistro(record, 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------- Actualizar estado (API) ----------
  Future<void> _actualizarEstadoRegistro(Map<String, dynamic> record, int nuevoEstado) async {
    final ruc = await SessionHelper.getRucEnsured();
    if (ruc == null || ruc.isEmpty) {
      _showErrorDialog('Sesión', 'No se encontró el RUC del usuario.');
      return;
    }
    if (_isOffline) {
      _showErrorDialog('Conexión', 'Sin conexión a Internet.');
      return;
    }

    String endpoint = "";
    Map<String, dynamic> body = {};
    switch (_selectedOption) {
      case 0:
        endpoint = "${AppConfig.baseUrl}/api/movil/ActualizarEstadoCliente";
        body = {"ruc": ruc, "documento": record["documento"], "estado": nuevoEstado};
        break;
      case 1:
        endpoint = "${AppConfig.baseUrl}/api/movil/ActualizarEstadoProducto";
        body = {"ruc": ruc, "codigo_producto": record["codigo"], "estado": nuevoEstado};
        break;
      case 2:
        endpoint = "${AppConfig.baseUrl}/api/movil/ActualizarEstadoEstablecimiento";
        body = {"ruc": ruc, "numero_establecimiento": record["numero_establecimiento"], "estado": nuevoEstado};
        break;
      case 3:
        endpoint = "${AppConfig.baseUrl}/api/movil/ActualizarEstadoPuntoVenta";
        body = {
          "ruc": ruc,
          "id_tipo_comprobante": record["id_tipo_comprobante"],
          "numero_establecimiento": record["numero_establecimiento"],
          "numero_punto_venta": record["numero_punto_venta"],
          "estado": nuevoEstado
        };
        break;
    }

    final result = await ApiHelper.post(context, endpoint, body: jsonEncode(body));
    if (result.success) {
      await _loadRecords();
    } else {
      _showErrorDialog("Error", result.errorMessage ?? "No se pudo actualizar el estado. Intente nuevamente.");
    }
  }

  // -------- Diálogos ----------
  void _confirmarRecuperarEliminar(BuildContext context, String title, String message, VoidCallback onAccept) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning, color: Colors.orange, size: 48),
              const SizedBox(height: 16),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.orange[800])),
              const SizedBox(height: 16),
              Text(message, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.grey[600]),
                    child: const Text("Cancelar"),
                  ),
                  ElevatedButton(
                    onPressed: () { Navigator.pop(ctx); onAccept(); },
                    style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: const Color(0xFFFF9600)),
                    child: const Text("Aceptar"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red)),
              const SizedBox(height: 16),
              Text(message, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.red),
                  child: const Text("Aceptar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
