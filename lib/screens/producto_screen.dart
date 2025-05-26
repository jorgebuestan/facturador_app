import 'package:flutter/material.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import 'package:facturador_app/helpers/DatabaseHelper.dart';
import 'nuevo_registro_screen.dart';

class ProductoScreen extends StatefulWidget {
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
  List<Map<String, dynamic>> _ivas = [
    {'id': 1, 'valor': 0.0, 'descripcion': '0%'},
    {'id': 4, 'valor': 0.15, 'descripcion': '15%'},
    {'id': 5, 'valor': 0.05, 'descripcion': '5%'},
    {'id': 8, 'valor': 0.08, 'descripcion': 'IVA Diferenciado 8%'},
  ];

  @override
  void initState() {
    super.initState();
    _precioUnitarioController.addListener(_calcularTotales);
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
      final iva = _ivas.firstWhere((iva) => iva['id'] == _selectedIvaId)['valor'];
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

  void _saveProducto() {
    print('=== Datos del Producto ===');
    print('Tipo de Producto: $_selectedTipoProducto');
    print('Nombre: ${_nombreController.text}');
    print('Código: ${_codigoController.text}');
    print('Precio Unitario: ${_precioUnitarioController.text}');
    print('IVA Seleccionado: $_selectedIvaId');
    print('Total IVA: ${_totalIvaController.text}');
    print('Precio Final: ${_precioFinalController.text}');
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
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => NuevoRegistroScreen()),
                  ),
                ),
                Text(
                  'Nuevo Producto',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Image.asset('assets/images/ayuda.png', width: 24, height: 24),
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
                            backgroundColor: _selectedTipoProducto == 2 
                                ? Color(0xFFFF9600) 
                                : Color(0xFFCDE3FF),
                            textColor: _selectedTipoProducto == 2 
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
                            backgroundColor: _selectedTipoProducto == 1 
                                ? Color(0xFFFF9600) 
                                : Color(0xFFCDE3FF),
                            textColor: _selectedTipoProducto == 1 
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
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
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
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    items: _ivas.map((iva) {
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
                ],
              ),
            ),
          ),
          
          // Pie de página con botones
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: buttonWidth,
                  child: CustomButton(
                    text: 'Limpiar',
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
                    backgroundColor: Color(0xFFFF9600),
                    textColor: Colors.white,
                    onPressed: _saveProducto,
                    fontSize: 14,
                  ),
                ),
              ],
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