import 'package:flutter/material.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'package:facturador_app/helpers/DatabaseHelper.dart';
import 'package:flutter/services.dart';
import 'nuevo_registro_screen.dart';

class EstablecimientoScreen extends StatefulWidget {
  @override
  _EstablecimientoScreenState createState() => _EstablecimientoScreenState();
}

class _EstablecimientoScreenState extends State<EstablecimientoScreen> {
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _actividadController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _telefono1Controller = TextEditingController();
  final TextEditingController _telefono2Controller = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  int? _selectedProvinciaId;
  int? _selectedCantonId;
  String? _selectedActividadId;
  List<Map<String, dynamic>> _provincias = [];
  List<Map<String, dynamic>> _cantones = [];
  List<Map<String, dynamic>> _actividadesSugeridas = [];
  bool _loadingProvincias = true;
  bool _loadingActividades = false;

  @override
  void initState() {
    super.initState();
    _loadProvincias();
  }

  Future<void> _loadProvincias() async {
    final db = await DatabaseHelper.database;
    final results = await db.query('provincias');
    setState(() {
      _provincias = results;
      _loadingProvincias = false;
    });
  }

  Future<void> _loadCantones(int provinciaId) async {
    try {
      if (provinciaId == null) return;
      
      setState(() {
        _cantones = []; // Limpiar lista antes de cargar
      });

      final db = await DatabaseHelper.database;
      
      final results = await db.query(
        'cantones', 
        where: 'id_provincia = ?', 
        whereArgs: [provinciaId],
        orderBy: 'nombre ASC'
      ).timeout(Duration(seconds: 5)); // Timeout para evitar espera infinita
      
      if (mounted && provinciaId == _selectedProvinciaId) {
        setState(() {
          _cantones = results;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cantones = []; // Asegurar lista vacía en caso de error
        });
      }
    }
  }

  Future<void> _searchActividades(String query) async {
    if (query.length < 3) {
      setState(() {
        _actividadesSugeridas = [];
      });
      return;
    }

    setState(() => _loadingActividades = true);
    final db = await DatabaseHelper.database;
    final results = await db.query(
      'actividades_economicas',
      where: 'descripcion LIKE ?',
      whereArgs: ['%$query%'],
      limit: 10,
    );
    setState(() {
      _actividadesSugeridas = results;
      _loadingActividades = false;
    });
  }

  void _clearFields() {
    setState(() {
      _numeroController.clear();
      _nombreController.clear();
      _actividadController.clear();
      _direccionController.clear();
      _telefono1Controller.clear();
      _telefono2Controller.clear();
      _emailController.clear();
      _selectedProvinciaId = null;
      _selectedCantonId = null;
      _selectedActividadId = null;
      _cantones = [];
      _actividadesSugeridas = [];
    });
  }

  void _saveEstablecimiento() {
    print('=== Datos del Establecimiento ===');
    print('Número: ${_numeroController.text}');
    print('Nombre Comercial: ${_nombreController.text}');
    print('Actividad Económica: $_selectedActividadId');
    print('Provincia: $_selectedProvinciaId');
    print('Cantón: $_selectedCantonId');
    print('Dirección: ${_direccionController.text}');
    print('Teléfono 1: ${_telefono1Controller.text}');
    print('Teléfono 2: ${_telefono2Controller.text}');
    print('Email: ${_emailController.text}');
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
                  'Nuevo Establecimiento',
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
                  // Título "Datos del establecimiento" (sin cambios)
                  Text(
                    'Datos del establecimiento',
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
                  
                  // Número del establecimiento (sin cambios)
                  _buildTextField(
                    'Número del Establecimiento (3 dígitos)',
                    _numeroController,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  
                  // Nombre comercial (sin cambios)
                  _buildTextField('Nombre Comercial', _nombreController),
                  SizedBox(height: 16),
                  
                  // Actividad económica
                  Container(
                    width: double.infinity, // Ocupa todo el ancho disponible
                    alignment: Alignment.centerLeft, // Alinea el contenido a la izquierda
                    child: Text(
                      'Actividad Económica',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF090452),
                      ),
                      textAlign: TextAlign.left, // Alineación izquierda del texto
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _actividadController,
                    decoration: InputDecoration(
                      hintText: 'Buscar por descripción (mínimo 3 caracteres)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Color(0xFF090452)),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      suffixIcon: _loadingActividades 
                          ? Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                    ),
                    onChanged: _searchActividades,
                  ),
                  if (_actividadesSugeridas.isNotEmpty) ...[
                    SizedBox(height: 8),
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _actividadesSugeridas.length,
                        itemBuilder: (context, index) {
                          final actividad = _actividadesSugeridas[index];
                          return ListTile(
                            title: Text(
                              actividad['descripcion'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(actividad['codigo']),
                            onTap: () {
                              setState(() {
                                _selectedActividadId = actividad['id'].toString();
                                _actividadController.text = actividad['descripcion'];
                                _actividadesSugeridas = [];
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: 16),
                                    
                  // Provincia
                  Container(
                    width: double.infinity, // Ocupa todo el ancho disponible
                    alignment: Alignment.centerLeft, // Alinea el contenido a la izquierda
                    child: Text(
                      'Provincia',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF090452),
                      ),
                      textAlign: TextAlign.left, // Alineación izquierda del texto
                    ),
                  ),
                  SizedBox(height: 8),
                  _loadingProvincias
                      ? CircularProgressIndicator()
                      : DropdownButtonFormField<int>(
                          value: _selectedProvinciaId,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: Color(0xFF090452)),
                            ),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          isExpanded: true,
                          items: _provincias.map((provincia) {
                            return DropdownMenuItem<int>(
                              value: provincia['id'],
                              child: Container(
                                constraints: BoxConstraints(maxWidth: maxPopupWidth),
                                child: Text(
                                  provincia['nombre'],
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedProvinciaId = value;
                              _selectedCantonId = null;
                            });
                            _loadCantones(value!);
                          },
                          hint: Text('Seleccione una provincia'),
                        ),
                  SizedBox(height: 16),
                                    
                  // Cantón
                  _buildCantonDropdown(),
                  SizedBox(height: 16),

                  _buildTextField('Dirección', _direccionController),
                  SizedBox(height: 16),
                  _buildTextField(
                    'Teléfono 1',
                    _telefono1Controller,
                    maxLength: 10,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  _buildTextField(
                    'Teléfono 2 (opcional)',
                    _telefono2Controller,
                    maxLength: 10,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  _buildTextField('Email', _emailController, keyboardType: TextInputType.emailAddress),
                ],
              ),
            ),
          ),
          
          // Pie de página (sin cambios)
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
                    textColor: Color(0xFFFF9600),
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
                    onPressed: _saveEstablecimiento,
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

  Widget _buildCantonDropdown() {
    if (_selectedProvinciaId == null) {
      return SizedBox(); // No mostrar si no hay provincia seleccionada
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cantón',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        SizedBox(height: 8),
        _cantones.isEmpty
            ? Container(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : DropdownButtonFormField<int>(
                value: _selectedCantonId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xFF090452)),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                isExpanded: true,
                items: _cantones.map((canton) {
                  return DropdownMenuItem<int>(
                    value: canton['id'],
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.8,
                      ),
                      child: Text(
                        canton['nombre'],
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCantonId = value;
                  });
                },
                hint: Text('Seleccione un cantón'),
              ),
      ],
    );
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _nombreController.dispose();
    _actividadController.dispose();
    _direccionController.dispose();
    _telefono1Controller.dispose();
    _telefono2Controller.dispose();
    _emailController.dispose();
    super.dispose();
  }
}