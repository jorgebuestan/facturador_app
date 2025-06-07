import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import 'nuevo_registro_screen.dart';
import 'package:facturador_app/features/helpers/api_helper.dart';
import 'package:facturador_app/features/helpers/DatabaseHelper.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';

class ProductoScreen extends StatefulWidget {
  final Map<String, dynamic>?
  producto; // Nuevo: recibe producto a modificar, si es null es registro nuevo

  const ProductoScreen({Key? key, this.producto}) : super(key: key);

  @override
  _ProductoScreenState createState() => _ProductoScreenState();
}

class _ProductoScreenState extends State<ProductoScreen> {
  int _selectedTipoProducto = 2; // 1: Servicio, 2: Bienes (por defecto)
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _precioUnitarioController =
      TextEditingController();
  final TextEditingController _totalIvaController = TextEditingController();
  final TextEditingController _precioFinalController = TextEditingController();

  int? _selectedIvaId;
  final List<Map<String, dynamic>> _ivas = [
    {'id': 1, 'valor': 0.0, 'descripcion': '0%'},
    {'id': 4, 'valor': 0.15, 'descripcion': '15%'},
    {'id': 5, 'valor': 0.05, 'descripcion': '5%'},
    {'id': 8, 'valor': 0.08, 'descripcion': 'IVA Diferenciado 8%'},
  ];

  @override
  void initState() {
    super.initState();
    _precioUnitarioController.addListener(_calcularTotales);
    if (widget.producto != null) {
      final producto = widget.producto!;
      _selectedTipoProducto = producto['id_tipo_producto'] ?? 2;
      _nombreController.text = producto['descripcion'] ?? '';
      _codigoController.text = producto['codigo'] ?? '';
      _precioUnitarioController.text = (producto['precio'] ?? '').toString();
      _selectedIvaId = producto['id_cantidad_iva'];
      _totalIvaController.text = (producto['total_iva'] ?? '').toString();
      _precioFinalController.text = (producto['precio_total'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    _precioUnitarioController.removeListener(_calcularTotales);
    _nombreController.dispose();
    _codigoController.dispose();
    _precioUnitarioController.dispose();
    _totalIvaController.dispose();
    _precioFinalController.dispose();
    super.dispose();
  }

  void _calcularTotales() {
    if (_precioUnitarioController.text.isEmpty || _selectedIvaId == null) {
      setState(() {
        _totalIvaController.text = '';
        _precioFinalController.text = '';
      });
      return;
    }

    try {
      final precioUnitario = double.parse(_precioUnitarioController.text);
      final iva =
          _ivas.firstWhere((iva) => iva['id'] == _selectedIvaId)['valor'];
      final totalIva = precioUnitario * iva;
      final precioFinal = precioUnitario + totalIva;

      setState(() {
        _totalIvaController.text = totalIva.toStringAsFixed(2);
        _precioFinalController.text = precioFinal.toStringAsFixed(2);
      });
    } catch (e) {
      setState(() {
        _totalIvaController.text = '';
        _precioFinalController.text = '';
      });
    }
  }

  void _clearFields() {
    setState(() {
      _selectedTipoProducto = 2;
      _nombreController.clear();
      _codigoController.clear();
      _precioUnitarioController.clear();
      _selectedIvaId = null;
      _totalIvaController.clear();
      _precioFinalController.clear();
    });
  }

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  void _showErrorDialog(String campo, String mensaje) {
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.white,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              padding: EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 48),
                    SizedBox(height: 16),
                    Text(
                      "Error en $campo",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: Text(
                        mensaje,
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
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
          ),
    );
  }

  void _showSuccessDialog(String mensaje, VoidCallback onAccept) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (ctx) => Dialog(
            backgroundColor: Colors.white,
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              padding: EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 48),
                    SizedBox(height: 16),
                    Text(
                      widget.producto != null
                          ? "¡Modificación exitosa!"
                          : "¡Registro exitoso!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Colors.green[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: Text(
                        mensaje,
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx); // Cierra el diálogo
                          onAccept(); // Ejecuta la acción de aceptar
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.green,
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
          ),
    );
  }

  void _saveProducto() async {
    // Validaciones
    if (_nombreController.text.trim().isEmpty) {
      _showErrorDialog(
        "Nombre del producto",
        "Debe ingresar el nombre del producto.",
      );
      return;
    }
    if (_codigoController.text.trim().isEmpty) {
      _showErrorDialog(
        "Código del producto",
        "Debe ingresar el código del producto.",
      );
      return;
    }
    if (_precioUnitarioController.text.trim().isEmpty) {
      _showErrorDialog("Precio unitario", "Debe ingresar el precio unitario.");
      return;
    }
    double? precioUnitario = double.tryParse(
      _precioUnitarioController.text.trim(),
    );
    if (precioUnitario == null || precioUnitario < 0) {
      _showErrorDialog(
        "Precio unitario",
        "El precio debe ser un número válido y positivo.",
      );
      return;
    }
    precioUnitario = double.parse(precioUnitario.toStringAsFixed(2));

    if (_selectedIvaId == null) {
      _showErrorDialog("IVA", "Debe seleccionar un porcentaje de IVA.");
      return;
    }
    double? totalIva = double.tryParse(_totalIvaController.text);
    double? precioFinal = double.tryParse(_precioFinalController.text);
    if (totalIva == null || precioFinal == null) {
      _showErrorDialog(
        "Cálculo de IVA/Precio Final",
        "No se pudo calcular el IVA o el precio final.",
      );
      return;
    }
    totalIva = double.parse(totalIva.toStringAsFixed(2));
    precioFinal = double.parse(precioFinal.toStringAsFixed(2));

    // Obtener ruc del usuario autenticado
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    Map<String, dynamic> body = {
      "ruc": ruc,
      "id_tipo_producto": _selectedTipoProducto,
      "nombre_producto": _nombreController.text.trim(),
      "codigo_producto": _codigoController.text.trim(),
      "precio_unitario": precioUnitario,
      "id_cantidad_iva": _selectedIvaId,
      "total_iva": totalIva,
      "aplica_ice": false,
      "precio_total": precioFinal,
      "estado": true,
    };

    final isModificacion = widget.producto != null;
    final endpoint =
        isModificacion
            ? "${ApiConstants.baseUrl}/api/movil/ActualizarProducto"
            : "${ApiConstants.baseUrl}/api/movil/RegistrarProducto";

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    if (result.success) {
      // Guardar/Actualizar en SQLite
      final db = await DatabaseHelper.database;
      Map<String, dynamic> productoSqlite = {
        "id_tipo_producto": _selectedTipoProducto,
        "descripcion": _nombreController.text.trim(),
        "codigo": _codigoController.text.trim(),
        "precio": precioUnitario,
        "id_cantidad_iva": _selectedIvaId,
        "total_iva": totalIva,
        "aplica_ice": false,
        "precio_total": precioFinal,
        "estado": true,
      };
      if (isModificacion) {
        await db.update(
          'productos',
          productoSqlite,
          where: 'codigo = ?',
          whereArgs: [_codigoController.text.trim()],
        );
      } else {
        await db.insert(
          'productos',
          productoSqlite,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      _showSuccessDialog(
        isModificacion
            ? "El producto fue modificado exitosamente."
            : "El producto fue registrado exitosamente.",
        () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => NuevoRegistroScreen(initialTab: 1),
            ),
          );
        },
      );
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ??
            (isModificacion
                ? "Ocurrió un error al modificar el producto."
                : "Ocurrió un error al registrar el producto."),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2;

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
                        MaterialPageRoute(
                          builder: (_) => NuevoRegistroScreen(initialTab: 1),
                        ),
                      ),
                ),
                Text(
                  widget.producto != null
                      ? 'Modificar Producto'
                      : 'Nuevo Producto',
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
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Título "Datos del producto"
                  Text(
                    'Datos del producto',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF090452),
                    ),
                  ),
                  SizedBox(height: 8),
                  Container(
                    height: 2,
                    width: screenWidth * 0.8,
                    color: Color(0xFFFF9600),
                  ),
                  SizedBox(height: 24),

                  // Botones de tipo de producto
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: CustomButton(
                            text: 'Bienes',
                            isBold: true,
                            backgroundColor:
                                _selectedTipoProducto == 2
                                    ? Color(0xFFFF9600)
                                    : Color(0xFFCDE3FF),
                            textColor:
                                _selectedTipoProducto == 2
                                    ? Colors.white
                                    : Color(0xFFFF9600),
                            onPressed: () {
                              setState(() {
                                _selectedTipoProducto = 2;
                              });
                            },
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: CustomButton(
                            text: 'Servicio',
                            isBold: true,
                            backgroundColor:
                                _selectedTipoProducto == 1
                                    ? Color(0xFFFF9600)
                                    : Color(0xFFCDE3FF),
                            textColor:
                                _selectedTipoProducto == 1
                                    ? Colors.white
                                    : Color(0xFF000D5C),
                            onPressed: () {
                              setState(() {
                                _selectedTipoProducto = 1;
                              });
                            },
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Nombre del producto
                  _buildTextField('Nombre del producto', _nombreController),
                  SizedBox(height: 16),

                  // Código del producto
                  _buildTextField('Código del producto', _codigoController),
                  SizedBox(height: 16),

                  // Precio unitario
                  _buildTextField(
                    'Precio de venta unitario (sin IVA)',
                    _precioUnitarioController,
                    maxLength: 15,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Porcentaje de IVA
                  Text(
                    'Porcentaje del IVA (%)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF090452),
                    ),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedIvaId,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFF090452)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items:
                        _ivas.map((iva) {
                          return DropdownMenuItem<int>(
                            value: iva['id'],
                            child: Text(iva['descripcion']),
                          );
                        }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedIvaId = value;
                        _calcularTotales();
                      });
                    },
                    hint: Text('Seleccione el porcentaje de IVA'),
                  ),
                  SizedBox(height: 16),

                  // Total IVA (calculado)
                  _buildTextField(
                    'Total IVA',
                    _totalIvaController,
                    enabled: false,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 16),

                  // Precio final (calculado)
                  _buildTextField(
                    'Precio final (PVP)',
                    _precioFinalController,
                    enabled: false,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 32),

                  // Botones (al final del body)
                  Container(
                    height: 2,
                    width: screenWidth * 0.8,
                    color: Color(0xFF090452),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: buttonWidth,
                        child: CustomButton(
                          text: 'Limpiar',
                          isBold: true,
                          backgroundColor: Color(0xFFCDE3FF),
                          textColor: Color(0xFF000D5C),
                          onPressed: _clearFields,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(
                        width: buttonWidth,
                        child: CustomButton(
                          text: 'Guardar',
                          isBold: true,
                          backgroundColor: Color(0xFFFF9600),
                          textColor: Colors.white,
                          onPressed: _saveProducto,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          enabled: enabled,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: !enabled,
            fillColor: Colors.grey[200],
          ),
        ),
      ],
    );
  }
}
