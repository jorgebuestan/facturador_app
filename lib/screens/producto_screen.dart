import 'dart:async'; // conectividad
import 'package:flutter/material.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import 'nuevo_registro_screen.dart';
import 'package:facturador_app/helpers/api_helper.dart';
import 'package:facturador_app/config.dart';
import 'dart:convert';
import 'package:facturador_app/helpers/session_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart'; // conectividad

class ProductoScreen extends StatefulWidget {
  final Map<String, dynamic>? producto; // Nuevo: recibe producto a modificar, si es null es registro nuevo

  // ➕ NUEVO: modo retorno (para Factura) sin romper el comportamiento actual
  final bool returnOnSave;
  final void Function(Map<String, dynamic> productoCreado)? onSaved;

  const ProductoScreen({
    Key? key,
    this.producto,
    this.returnOnSave = false,
    this.onSaved,
  }) : super(key: key);

  @override
  _ProductoScreenState createState() => _ProductoScreenState();
}

class _ProductoScreenState extends State<ProductoScreen> {
  int _selectedTipoProducto = 2; // 1: Servicio, 2: Bienes (por defecto)
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _precioUnitarioController = TextEditingController();
  final TextEditingController _totalIvaController = TextEditingController();
  final TextEditingController _precioFinalController = TextEditingController();

  int? _selectedIvaId;
  final List<Map<String, dynamic>> _ivas = [
    {'id': 1, 'valor': 0.0,  'descripcion': '0%'},
    {'id': 4, 'valor': 0.15, 'descripcion': '15%'},
    {'id': 5, 'valor': 0.05, 'descripcion': '5%'},
    {'id': 8, 'valor': 0.08, 'descripcion': 'IVA Diferenciado 8%'},
  ];

  // --- conectividad ---
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  bool _isNone(dynamic r) {
    if (r is List<ConnectivityResult>) return r.contains(ConnectivityResult.none);
    if (r is ConnectivityResult) return r == ConnectivityResult.none;
    return false;
  }

  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    if (mounted) setState(() => _isOffline = _isNone(initial));

    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isNone(event);
      if (mounted && offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _precioUnitarioController.addListener(_calcularTotales);
    _initConnectivity();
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
    _connSub?.cancel();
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
      final iva = _ivas.firstWhere((iva) => iva['id'] == _selectedIvaId)['valor'] as double;
      final totalIva = precioUnitario * iva;
      final precioFinal = precioUnitario + totalIva;

      setState(() {
        _totalIvaController.text = totalIva.toStringAsFixed(2);
        _precioFinalController.text = precioFinal.toStringAsFixed(2);
      });
    } catch (_) {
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

  void _showErrorDialog(String campo, String mensaje) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error, color: Colors.red, size: 48),
                SizedBox(height: 16),
                Text("Error en $campo",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
                    textAlign: TextAlign.center),
                SizedBox(height: 16),
                Center(child: Text(mensaje, style: TextStyle(fontSize: 16), textAlign: TextAlign.center)),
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
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
          padding: EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 48),
                SizedBox(height: 16),
                Text(
                  widget.producto != null ? "¡Modificación exitosa!" : "¡Registro exitoso!",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green[800]),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Center(child: Text(mensaje, style: TextStyle(fontSize: 16), textAlign: TextAlign.center)),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAccept();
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
    // Bloquear si no hay internet
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin conexión a Internet')),
      );
      return;
    }

    // Validaciones
    if (_nombreController.text.trim().isEmpty) {
      _showErrorDialog("Nombre del producto", "Debe ingresar el nombre del producto.");
      return;
    }
    if (_codigoController.text.trim().isEmpty) {
      _showErrorDialog("Código del producto", "Debe ingresar el código del producto.");
      return;
    }
    if (_precioUnitarioController.text.trim().isEmpty) {
      _showErrorDialog("Precio unitario", "Debe ingresar el precio unitario.");
      return;
    }
    double? precioUnitario = double.tryParse(_precioUnitarioController.text.trim());
    if (precioUnitario == null || precioUnitario < 0) {
      _showErrorDialog("Precio unitario", "El precio debe ser un número válido y positivo.");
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
      _showErrorDialog("Cálculo de IVA/Precio Final", "No se pudo calcular el IVA o el precio final.");
      return;
    }
    totalIva = double.parse(totalIva.toStringAsFixed(2));
    precioFinal = double.parse(precioFinal.toStringAsFixed(2));

    // ruc
    final ruc = await SessionHelper.getRucEnsured();
    if (ruc == null || ruc.isEmpty) {
      _showErrorDialog("Sesión", "No se encontró el RUC del usuario. Inicia sesión nuevamente.");
      return;
    }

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
    final endpoint = isModificacion
        ? "${AppConfig.baseUrl}/api/movil/ActualizarProducto"
        : "${AppConfig.baseUrl}/api/movil/RegistrarProducto";

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    debugPrint("Response API producto: ${result.toString()}");
    debugPrint("API data: ${result.data}");

    if (result.success) {
      // ➕ NUEVO: construir objeto de retorno para Factura
      dynamic raw = result.data;
      int? idNuevo;
      try {
        idNuevo = raw?['data']?['producto']?['id'] as int?;
      } catch (_) {}
      idNuevo ??= (raw is Map && raw['id'] is int) ? raw['id'] as int : null;

      final productoCreado = <String, dynamic>{
        'id': idNuevo, // puede venir null si backend no lo retorna (Factura refresca catálogo)
        'codigo': _codigoController.text.trim(),
        'descripcion': _nombreController.text.trim(),
        'precio': precioUnitario,
        'id_cantidad_iva': _selectedIvaId,
        'total_iva': totalIva,
        'precio_total': precioFinal,
        'id_tipo_producto': _selectedTipoProducto,
      };

      // Si viene desde Factura, devolvemos el resultado en vez de navegar a Registros
      if (widget.returnOnSave || widget.onSaved != null) {
        _showSuccessDialog(
          isModificacion
              ? "El producto fue modificado exitosamente."
              : "El producto fue registrado exitosamente.",
          () {
            if (widget.onSaved != null) widget.onSaved!(productoCreado);
            Navigator.pop(context, productoCreado); // ← clave para Factura
          },
        );
        return;
      }

      // Comportamiento original intacto
      _showSuccessDialog(
        isModificacion
            ? "El producto fue modificado exitosamente."
            : "El producto fue registrado exitosamente.",
        () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => NuevoRegistroScreen(initialTab: 1)),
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

  // -------- vista offline (oculta el formulario) --------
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
  // ------------------------------------------------------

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
                  onPressed: () {
                    // ➕ NUEVO: si vino desde Factura, simplemente hace pop
                    if (widget.returnOnSave) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => NuevoRegistroScreen(initialTab: 1)),
                      );
                    }
                  },
                ),
                Text(
                  widget.producto != null ? 'Modificar Producto' : 'Nuevo Producto',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Image.asset('assets/images/ayuda.png', width: 24, height: 24),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // 🔴 Banner rojito (además de la vista offline)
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

          // Contenido (si no hay internet, mostramos solo la vista offline)
          Expanded(
            child: _isOffline
                ? _offlineView()
                : SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('Datos del producto',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF090452))),
                        SizedBox(height: 8),
                        Container(height: 2, width: screenWidth * 0.8, color: Color(0xFFFF9600)),
                        SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: CustomButton(
                                  text: 'Bienes',
                                  isBold: true,
                                  backgroundColor: _selectedTipoProducto == 2 ? Color(0xFFFF9600) : Color(0xFFCDE3FF),
                                  textColor: _selectedTipoProducto == 2 ? Colors.white : Color(0xFFFF9600),
                                  onPressed: () => setState(() => _selectedTipoProducto = 2),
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
                                  backgroundColor: _selectedTipoProducto == 1 ? Color(0xFFFF9600) : Color(0xFFCDE3FF),
                                  textColor: _selectedTipoProducto == 1 ? Colors.white : Color(0xFF000D5C),
                                  onPressed: () => setState(() => _selectedTipoProducto = 1),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),

                        //_buildTextField('Nombre del producto', _nombreController),
                        _buildTextField(
                            'Nombre del producto',
                            _nombreController,
                            hint: 'Ingresar el nombre del producto',
                          ),
                        SizedBox(height: 16),

                        //_buildTextField('Código del producto', _codigoController),
                        _buildTextField(
                            'Código del producto',
                            _codigoController,
                            hint: 'Ingresar el código del producto',
                          ),
                        SizedBox(height: 16),

                        _buildTextField(
                          'Precio de venta unitario (sin IVA)',
                          _precioUnitarioController,
                          maxLength: 15,
                          hint: 'Ingresar el precio unitario(sin iva)',
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                        ),
                        SizedBox(height: 16),

                        Text('Porcentaje del IVA (%)',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
                        SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedIvaId,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Color(0xFF090452)),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          items: _ivas
                              .map((iva) => DropdownMenuItem<int>(
                                    value: iva['id'] as int,
                                    child: Text(iva['descripcion'] as String),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedIvaId = value;
                              _calcularTotales();
                            });
                          },
                          hint: Text('Seleccione el porcentaje de IVA'),
                        ),
                        SizedBox(height: 16),

                        _buildTextField('Total IVA', _totalIvaController, enabled: false, keyboardType: TextInputType.number),
                        SizedBox(height: 16),

                        _buildTextField('Precio final (PVP)', _precioFinalController,
                            enabled: false, keyboardType: TextInputType.number),
                        SizedBox(height: 32),

                        Container(height: 2, width: screenWidth * 0.8, color: Color(0xFF090452)),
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
    String? hint,
    int? maxLength,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ← vuelve el “azulito”
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,                 // hint dentro del field
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: !enabled,
            fillColor: Colors.grey[200],
          ),
        ),
      ],
    );
  }
}
