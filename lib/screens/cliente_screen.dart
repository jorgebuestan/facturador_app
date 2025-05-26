import 'package:flutter/material.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'nuevo_registro_screen.dart';

class ClienteScreen extends StatefulWidget {
  @override
  _ClienteScreenState createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  int _selectedDocumentType = -1; // -1: No seleccionado, 1: Cédula, 2: RUC, 3: Pasaporte
  final TextEditingController _nombresController = TextEditingController();
  final TextEditingController _apellidosController = TextEditingController();
  final TextEditingController _razonSocialController = TextEditingController();
  final TextEditingController _documentoController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2; // 48 = padding horizontal (24*2) + espacio entre botones (12)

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
                  'Nuevo Cliente',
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
                  // Título "Datos personales"
                  Text(
                    'Datos personales',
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
                  Text(
                    'Tipo de documento',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF090452),
                    ),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedDocumentType,
                    dropdownColor: Color(0xFF090452), // Color del menú desplegable
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Color(0xFF090452),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFF090452)),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    style: TextStyle(color: Colors.white), // Texto en blanco cuando está cerrado
                    icon: Icon(Icons.arrow_drop_down, color: Colors.white), // Icono en blanco
                    iconSize: 24,
                    items: [
                      DropdownMenuItem(
                        value: -1,
                        child: Text(
                          'Seleccionar el tipo de documento',
                          style: TextStyle(color: Colors.white), // Texto en blanco en el menú
                        ),
                      ),
                      DropdownMenuItem(
                        value: 1,
                        child: Text(
                          'Cédula',
                          style: TextStyle(color: Colors.white), // Texto en blanco en el menú
                        ),
                      ),
                      DropdownMenuItem(
                        value: 2,
                        child: Text(
                          'RUC',
                          style: TextStyle(color: Colors.white), // Texto en blanco en el menú
                        ),
                      ),
                      DropdownMenuItem(
                        value: 3,
                        child: Text(
                          'Pasaporte',
                          style: TextStyle(color: Colors.white), // Texto en blanco en el menú
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedDocumentType = value!;
                      });
                    },
                  ),
                  SizedBox(height: 20),
                  
                  // Campos dinámicos según tipo de documento
                  if (_selectedDocumentType == 1 || _selectedDocumentType == 3) ...[
                    // Campos para Cédula o Pasaporte
                    _buildTextField('Nombres', _nombresController),
                    SizedBox(height: 16),
                    _buildTextField('Apellidos', _apellidosController),
                  ] else if (_selectedDocumentType == 2) ...[
                    // Campo para RUC
                    _buildTextField('Razón Social', _razonSocialController),
                  ],
                  
                  if (_selectedDocumentType != -1) ...[
                    SizedBox(height: 16),
                    _buildTextField('Documento', _documentoController),
                    SizedBox(height: 16),
                    _buildTextField('Dirección', _direccionController),
                    SizedBox(height: 16),
                    _buildTextField('Teléfono', _telefonoController),
                    SizedBox(height: 16),
                    _buildTextField('Email', _emailController),
                  ],
                ],
              ),
            ),
          ),
          
          SizedBox(height: 8),
                  Container(
                    height: 2,
                    width: screenWidth * 0.8,
                    color: Color(0xFF090452),
                  ),

          SizedBox(height: 20),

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
                    textColor: Color(0xFF090452),
                    onPressed: _clearFields,
                    fontSize: 14,
                  ),
                ),
                SizedBox(
                  width: buttonWidth,
                  child: CustomButton(
                    text: 'Registrar',
                    backgroundColor: Color(0xFFFF9600),
                    textColor: Colors.white,
                    onPressed: _registerClient,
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

  Widget _buildTextField(String label, TextEditingController controller) {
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

  void _clearFields() {
    setState(() {
      _selectedDocumentType = -1;
      _nombresController.clear();
      _apellidosController.clear();
      _razonSocialController.clear();
      _documentoController.clear();
      _direccionController.clear();
      _telefonoController.clear();
      _emailController.clear();
    });
  }

  void _registerClient() {
    print('=== Datos del Cliente ===');
    print('Tipo de documento: $_selectedDocumentType');
    
    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      print('Nombres: ${_nombresController.text}');
      print('Apellidos: ${_apellidosController.text}');
    } else if (_selectedDocumentType == 2) {
      print('Razón Social: ${_razonSocialController.text}');
    }
    
    print('Documento: ${_documentoController.text}');
    print('Dirección: ${_direccionController.text}');
    print('Teléfono: ${_telefonoController.text}');
    print('Email: ${_emailController.text}');
  }

  @override
  void dispose() {
    _nombresController.dispose();
    _apellidosController.dispose();
    _razonSocialController.dispose();
    _documentoController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}