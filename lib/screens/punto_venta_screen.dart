import 'package:flutter/material.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'package:facturador_app/helpers/DatabaseHelper.dart';
import 'package:flutter/services.dart';
import 'nuevo_registro_screen.dart';

class PuntoVentaScreen extends StatefulWidget {
  @override
  _PuntoVentaScreenState createState() => _PuntoVentaScreenState();
}

class _PuntoVentaScreenState extends State<PuntoVentaScreen> {
  int? _selectedTipoComprobante;
  int? _selectedEstablecimiento;
  final TextEditingController _numeroPuntoVentaController = TextEditingController();
  final TextEditingController _secuenciaController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();

  final List<Map<String, dynamic>> _tiposComprobante = [
    {'id': 1, 'nombre': 'Factura'},
    {'id': 2, 'nombre': 'Liquidación de compra'},
    {'id': 3, 'nombre': 'Nota de crédito'},
    {'id': 4, 'nombre': 'Nota de débito'},
    {'id': 5, 'nombre': 'Guía de remisión'},
    {'id': 6, 'nombre': 'Comprobante de retención'},
  ];

  List<Map<String, dynamic>> _establecimientos = [];
  bool _loadingEstablecimientos = true;

  @override
  void initState() {
    super.initState();
    _loadEstablecimientos();
  }

  Future<void> _loadEstablecimientos() async {
    final db = await DatabaseHelper.database;
    final results = await db.query('establecimientos', orderBy: 'numero_establecimiento ASC');
    setState(() {
      _establecimientos = results;
      _loadingEstablecimientos = false;
    });
  }

  String _formatEstablecimiento(int numero, String nombre) {
    return '${numero.toString().padLeft(3, '0')} - $nombre';
  }

  void _clearFields() {
    setState(() {
      _selectedTipoComprobante = null;
      _selectedEstablecimiento = null;
      _numeroPuntoVentaController.clear();
      _secuenciaController.clear();
      _direccionController.clear();
    });
  }

  void _savePuntoVenta() {
    print('=== Datos del Punto de Venta ===');
    print('Tipo de Comprobante: $_selectedTipoComprobante');
    print('Número de Establecimiento: $_selectedEstablecimiento');
    print('Número de Punto de Venta: ${_numeroPuntoVentaController.text}');
    print('Secuencia: ${_secuenciaController.text}');
    print('Dirección: ${_direccionController.text}');
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2;
    final maxPopupWidth = screenWidth * 0.8;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Encabezado (sin cambios)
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
                  'Nuevo Punto de Venta',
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
                  // Título "Datos del punto de venta" (sin cambios)
                  Text(
                    'Datos del punto de venta',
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
                  
                  // Tipo de comprobante (sin cambios)
                  Text(
                    'Tipo de comprobante',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF090452),
                    ),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedTipoComprobante,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFF090452)),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    isExpanded: true,
                    items: _tiposComprobante.map((tipo) {
                      return DropdownMenuItem<int>(
                        value: tipo['id'],
                        child: Text(tipo['nombre']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedTipoComprobante = value;
                      });
                    },
                    hint: Text('Seleccione el tipo de comprobante'),
                  ),
                  SizedBox(height: 16),
                  
                  // Número de establecimiento - MODIFICADO a select
                  Text(
                    'Establecimiento',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF090452),
                    ),
                  ),
                  SizedBox(height: 8),
                  _loadingEstablecimientos
                      ? CircularProgressIndicator()
                      : DropdownButtonFormField<int>(
                          value: _selectedEstablecimiento,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Color(0xFF090452)),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          isExpanded: true,
                          items: _establecimientos.map((est) {
                            final numero = est['numero_establecimiento'] as int;
                            final nombre = est['nombre_comercial'] as String;
                            return DropdownMenuItem<int>(
                              value: numero,
                              child: Container(
                                constraints: BoxConstraints(maxWidth: maxPopupWidth),
                                child: Text(
                                  _formatEstablecimiento(numero, nombre),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedEstablecimiento = value;
                            });
                          },
                          hint: Text('Seleccione un establecimiento'),
                        ),
                  SizedBox(height: 16),
                  
                  // Número de punto de venta (sin cambios)
                  _buildTextField(
                    'Número de punto de venta (3 dígitos)',
                    _numeroPuntoVentaController,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  
                  // Secuencia (sin cambios)
                  _buildTextField(
                    'Secuencia (9 dígitos)',
                    _secuenciaController,
                    maxLength: 9,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  
                  // Dirección (sin cambios)
                  _buildTextField('Dirección', _direccionController),
                ],
              ),
            ),
          ),
          
          // Pie de página con botones (sin cambios)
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
                    onPressed: _savePuntoVenta,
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
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _numeroPuntoVentaController.dispose();
    _secuenciaController.dispose();
    _direccionController.dispose();
    super.dispose();
  }
}