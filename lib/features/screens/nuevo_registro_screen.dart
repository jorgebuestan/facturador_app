import 'package:facturador_app/features/screens/producto_screen.dart';
import 'package:facturador_app/features/screens/establecimiento_screen.dart';
import 'package:facturador_app/features/screens/punto_venta_screen.dart';
import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:facturador_app/features/helpers/DatabaseHelper.dart';
import 'dashboard_screen.dart';
import 'cliente_screen.dart';
import 'package:facturador_app/features/helpers/api_helper.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'dart:convert';

class NuevoRegistroScreen extends StatefulWidget {
  final int initialTab;

  const NuevoRegistroScreen({super.key, this.initialTab = 0});

  @override
  _NuevoRegistroScreenState createState() => _NuevoRegistroScreenState();
}

class _NuevoRegistroScreenState extends State<NuevoRegistroScreen> {
  int _selectedOption =
      0; // 0: Clientes, 1: Productos, 2: Establecimientos, 3: Puntos de venta
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _records = [];
  bool _isLoading = true;
  bool _showEliminados = false;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.initialTab;
    _loadRecords();
  }

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);

    final db = await DatabaseHelper.database;
    List<Map<String, dynamic>> results = [];
    String estadoWhere = _showEliminados ? 'estado = 0' : 'estado = 1';

    try {
      switch (_selectedOption) {
        case 0: // Clientes
          results = await db.query(
            'clientes',
            where: estadoWhere,
            orderBy: 'nombres ASC, apellidos ASC, razon_social ASC',
          );
          break;
        case 1: // Productos
          results = await db.query(
            'productos',
            where: estadoWhere,
            orderBy: 'descripcion ASC',
          );
          break;
        case 2: // Establecimientos
          results = await db.query(
            'establecimientos',
            where: estadoWhere,
            orderBy: 'nombre_comercial ASC',
          );
          break;
        case 3: // Puntos de venta
          results = await db.query(
            'puntos_venta',
            where: estadoWhere,
            orderBy: 'nombre_comercial ASC',
          );
          break;
      }
    } catch (e) {
      print('Error loading records: $e');
    }

    setState(() {
      _records = results;
      _isLoading = false;
    });
  }

  String _formatNumber(int number, {int leadingZeros = 2}) {
    return number.toString().padLeft(leadingZeros, '0');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2;

    String tipoRegistro =
        _selectedOption == 0
            ? "clientes"
            : _selectedOption == 1
            ? "productos"
            : _selectedOption == 2
            ? "establecimientos"
            : "puntos de venta";

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Encabezado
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
                IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  onPressed:
                      () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => DashboardScreen()),
                      ),
                ),
                Text(
                  'Registros',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Image.asset(
                    'assets/images/ayuda.png',
                    width: 24,
                    height: 24,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          // Contenido
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Botones de selección
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'Clientes',
                                backgroundColor:
                                    _selectedOption == 0
                                        ? Color(0xFFFF9600)
                                        : Color(0xFFCDE3FF),
                                textColor:
                                    _selectedOption == 0
                                        ? Colors.white
                                        : Color(0xFF090452),
                                onPressed: () {
                                  setState(() {
                                    _selectedOption = 0;
                                  });
                                  _loadRecords();
                                },
                                fontSize: 14,
                                isBold: true,
                              ),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'Productos',
                                backgroundColor:
                                    _selectedOption == 1
                                        ? Color(0xFFFF9600)
                                        : Color(0xFFCDE3FF),
                                textColor:
                                    _selectedOption == 1
                                        ? Colors.white
                                        : Color(0xFF090452),
                                onPressed: () {
                                  setState(() {
                                    _selectedOption = 1;
                                  });
                                  _loadRecords();
                                },
                                fontSize: 14,
                                isBold: true,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'Establecimientos',
                                backgroundColor:
                                    _selectedOption == 2
                                        ? Color(0xFFFF9600)
                                        : Color(0xFFCDE3FF),
                                textColor:
                                    _selectedOption == 2
                                        ? Colors.white
                                        : Color(0xFF090452),
                                onPressed: () {
                                  setState(() {
                                    _selectedOption = 2;
                                  });
                                  _loadRecords();
                                },
                                fontSize: 14,
                                isBold: true,
                              ),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'Puntos de venta',
                                backgroundColor:
                                    _selectedOption == 3
                                        ? Color(0xFFFF9600)
                                        : Color(0xFFCDE3FF),
                                textColor:
                                    _selectedOption == 3
                                        ? Colors.white
                                        : Color(0xFF090452),
                                onPressed: () {
                                  setState(() {
                                    _selectedOption = 3;
                                  });
                                  _loadRecords();
                                },
                                fontSize: 14,
                                isBold: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Barra de búsqueda
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Buscar...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  // Encabezado de registros
                  SizedBox(height: 16),
                  Padding(
                    padding: EdgeInsets.fromLTRB(24, 16, 16, 4),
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
                          width: 24,
                          height: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          _selectedOption == 0
                              ? 'Clientes'
                              : _selectedOption == 1
                              ? 'Productos'
                              : _selectedOption == 2
                              ? 'Establecimientos'
                              : 'Puntos de venta',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF090452),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Switch para mostrar eliminados
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 24, 0),
                    child: Row(
                      children: [
                        Switch(
                          value: _showEliminados,
                          activeColor: Color(0xFFFF9600),
                          onChanged: (value) {
                            setState(() {
                              _showEliminados = value;
                            });
                            _loadRecords();
                          },
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Mostrar ${tipoRegistro} eliminados",
                            style: TextStyle(
                              color: Color(0xFF090452),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 8),
                  // Lista de registros
                  _isLoading
                      ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CircularProgressIndicator(),
                      )
                      : _records.isEmpty
                      ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text('No hay registros disponibles'),
                      )
                      : ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: _records.length,
                        itemBuilder: (context, index) {
                          return _buildRecordItem(_records[index]);
                        },
                      ),
                ],
              ),
            ),
          ),
          // Pie de página
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: CustomButton(
              text:
                  _selectedOption == 0
                      ? '+ Agregar nuevo cliente'
                      : _selectedOption == 1
                      ? '+ Agregar nuevo producto'
                      : _selectedOption == 2
                      ? '+ Agregar nuevo establecimiento'
                      : '+ Agregar nuevo punto de venta',
              backgroundColor: Color(0xFFFF9600),
              textColor: Colors.white,
              onPressed: () {
                switch (_selectedOption) {
                  case 0:
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ClienteScreen()),
                    );
                    break;
                  case 1:
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProductoScreen()),
                    );
                    break;
                  case 2:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EstablecimientoScreen(),
                      ),
                    );
                    break;
                  case 3:
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PuntoVentaScreen(),
                      ),
                    );
                    break;
                }
              },
              fontSize: 14,
              isBold: true,
            ),
          ),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildRecordItem(Map<String, dynamic> record) {
    switch (_selectedOption) {
      case 0:
        return _buildClienteItem(record);
      case 1:
        return _buildProductoItem(record);
      case 2:
        return _buildEstablecimientoItem(record);
      case 3:
        return _buildPuntoVentaItem(record);
      default:
        return Container();
    }
  }

  Widget _buildClienteItem(Map<String, dynamic> record) {
    final tipoDocumento =
        record['id_tipo_documento'] == 2
            ? 'RUC'
            : record['id_tipo_documento'] == 3
            ? 'Pasaporte'
            : 'Cédula';

    final nombre =
        record['id_tipo_documento'] == 2
            ? record['razon_social'] ?? ''
            : '${record['nombres'] ?? ''} ${record['apellidos'] ?? ''}';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nombre, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('$tipoDocumento ${record['documento'] ?? ''}'),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children:
                  _showEliminados
                      ? [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/recuperar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
                                context,
                                "Recuperar cliente",
                                "¿Está seguro que desea recuperar este cliente?",
                                () => _actualizarEstadoRegistro(record, 1),
                              ),
                        ),
                      ]
                      : [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/editar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClienteScreen(cliente: record),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                            'assets/images/eliminar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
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
    final tipoProducto =
        record['id_tipo_producto'] == 1 ? 'SERVICIO' : 'BIENES';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tipoProducto, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(record['descripcion'] ?? ''),
            SizedBox(height: 4),
            Text('\$${record['precio']?.toStringAsFixed(2) ?? '0.00'}'),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children:
                  _showEliminados
                      ? [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/recuperar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
                                context,
                                "Recuperar producto",
                                "¿Está seguro que desea recuperar este producto?",
                                () => _actualizarEstadoRegistro(record, 1),
                              ),
                        ),
                      ]
                      : [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/editar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => ProductoScreen(producto: record),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                            'assets/images/eliminar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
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
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              record['nombre_comercial'] ?? '',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'Código del establecimiento: ${_formatNumber(record['numero_establecimiento'] ?? 0)}',
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children:
                  _showEliminados
                      ? [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/recuperar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
                                context,
                                "Recuperar establecimiento",
                                "¿Está seguro que desea recuperar este establecimiento?",
                                () => _actualizarEstadoRegistro(record, 1),
                              ),
                        ),
                      ]
                      : [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/editar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => EstablecimientoScreen(
                                      establecimiento: record,
                                    ),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                            'assets/images/eliminar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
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
    final tipoComprobante =
        [
          'FACTURA',
          'LÍQUIDACIÓN DE COMPRA',
          'NOTA DE CRÉDITO',
          'NOTA DE DÉBITO',
          'GUÍA DE REMISIÓN',
          'COMPROBANTE DE RETENCIÓN',
        ][(record['id_tipo_comprobante'] ?? 1) - 1];

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tipoComprobante,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              'Establecimiento: ${_formatNumber(record['numero_establecimiento'] ?? 0)}',
            ),
            SizedBox(height: 4),
            Text(
              'Punto de venta: ${_formatNumber(record['numero_punto_venta'] ?? 0)}',
            ),
            SizedBox(height: 4),
            Text(
              'Secuencia: ${_formatNumber(record['secuencia'] ?? 0, leadingZeros: 8)}',
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children:
                  _showEliminados
                      ? [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/recuperar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
                                context,
                                "Recuperar punto de venta",
                                "¿Está seguro que desea recuperar este punto de venta?",
                                () => _actualizarEstadoRegistro(record, 1),
                              ),
                        ),
                      ]
                      : [
                        IconButton(
                          icon: Image.asset(
                            'assets/images/editar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => PuntoVentaScreen(puntoVenta: record),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                            'assets/images/eliminar.png',
                            width: 24,
                            height: 24,
                          ),
                          onPressed:
                              () => _confirmarRecuperarEliminar(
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

  void _confirmarRecuperarEliminar(
    BuildContext context,
    String title,
    String message,
    VoidCallback onAccept,
  ) {
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.white,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning, color: Colors.orange, size: 48),
                  SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.orange[800],
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(message, style: TextStyle(fontSize: 16)),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.grey[600],
                          padding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 20,
                          ),
                        ),
                        child: Text("Cancelar"),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          onAccept();
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Color(0xFFFF9600),
                          padding: EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 20,
                          ),
                        ),
                        child: Text("Aceptar"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> _actualizarEstadoRegistro(
    Map<String, dynamic> record,
    int nuevoEstado,
  ) async {
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    String endpoint = "";
    Map<String, dynamic> body = {};

    switch (_selectedOption) {
      case 0: // Cliente
        endpoint = "${ApiConstants.baseUrl}/api/movil/ActualizarEstadoCliente";
        body = {
          "ruc": ruc,
          "documento": record["documento"],
          "estado": nuevoEstado,
        };
        break;
      case 1: // Producto
        endpoint = "${ApiConstants.baseUrl}/api/movil/ActualizarEstadoProducto";
        body = {
          "ruc": ruc,
          "codigo_producto": record["codigo"],
          "estado": nuevoEstado,
        };
        break;
      case 2: // Establecimiento
        endpoint =
            "${ApiConstants.baseUrl}/api/movil/ActualizarEstadoEstablecimiento";
        body = {
          "ruc": ruc,
          "numero_establecimiento": record["numero_establecimiento"],
          "estado": nuevoEstado,
        };
        break;
      case 3: // Punto de venta
        endpoint =
            "${ApiConstants.baseUrl}/api/movil/ActualizarEstadoPuntoVenta";
        body = {
          "ruc": ruc,
          "id_tipo_comprobante": record["id_tipo_comprobante"],
          "numero_establecimiento": record["numero_establecimiento"],
          "numero_punto_venta": record["numero_punto_venta"],
          "estado": nuevoEstado,
        };
        break;
    }

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    if (result.success) {
      // Actualiza también en sqlite
      final db = await DatabaseHelper.database;
      String tabla;
      String whereClause;
      List whereArgs;

      switch (_selectedOption) {
        case 0:
          tabla = "clientes";
          whereClause = "documento = ?";
          whereArgs = [record["documento"]];
          break;
        case 1:
          tabla = "productos";
          whereClause = "codigo = ?";
          whereArgs = [record["codigo"]];
          break;
        case 2:
          tabla = "establecimientos";
          whereClause = "numero_establecimiento = ?";
          whereArgs = [record["numero_establecimiento"]];
          break;
        case 3:
          tabla = "puntos_venta";
          whereClause =
              "numero_punto_venta = ? AND numero_establecimiento = ? AND id_tipo_comprobante = ?";
          whereArgs = [
            record["numero_punto_venta"],
            record["numero_establecimiento"],
            record["id_tipo_comprobante"],
          ];
          break;
        default:
          return;
      }

      await db.update(
        tabla,
        {"estado": nuevoEstado},
        where: whereClause,
        whereArgs: whereArgs,
      );

      // Si es establecimiento, actualizar sus puntos de venta también
      if (_selectedOption == 2) {
        await db.update(
          "puntos_venta",
          {"estado": nuevoEstado},
          where: "numero_establecimiento = ?",
          whereArgs: [record["numero_establecimiento"]],
        );
      }

      _loadRecords();
    } else {
      _showErrorDialog(
        "Error",
        result.errorMessage ??
            "No se pudo actualizar el estado. Intente nuevamente.",
      );
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.white,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ),
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 48),
                  SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(message, style: TextStyle(fontSize: 16)),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        textStyle: TextStyle(fontSize: 16),
                      ),
                      child: Text("Aceptar"),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
