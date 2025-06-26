import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:facturador_app/features/screens/helpers/DatabaseHelper.dart';
import 'package:facturador_app/features/screens/helpers/api_helper.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import 'nuevo_registro_screen.dart';

class EstablecimientoScreen extends StatefulWidget {
  final Map<String, dynamic>? establecimiento;

  const EstablecimientoScreen({super.key, this.establecimiento});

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
    if (widget.establecimiento != null) {
      _loadEstablecimientoInfo(widget.establecimiento!);
    }
  }

  Future<void> _loadEstablecimientoInfo(Map<String, dynamic> est) async {
    _numeroController.text = (est['numero_establecimiento'] ?? '').toString();
    _nombreController.text = est['nombre_comercial'] ?? '';
    _direccionController.text = est['direccion'] ?? '';
    _telefono1Controller.text = est['telefono1'] ?? '';
    _telefono2Controller.text = est['telefono2'] ?? '';
    _emailController.text = est['email'] ?? '';
    _selectedProvinciaId = est['id_provincia'];
    _selectedCantonId = est['id_canton'];

    // Buscar actividad económica por id en tabla actividades_economicas
    int? actividadId = est['id_actividad_economica'];
    if (actividadId != null) {
      final db = await DatabaseHelper.database;
      final result = await db.query(
        'actividades_economicas',
        where: 'id = ?',
        whereArgs: [actividadId],
        limit: 1,
      );
      if (result.isNotEmpty) {
        _selectedActividadId = actividadId.toString();
        _actividadController.text =
            (result.first['descripcion'] ?? '').toString();
      } else {
        _selectedActividadId = null;
        _actividadController.text = '';
      }
    } else {
      _selectedActividadId = null;
      _actividadController.text = '';
    }

    // Cargar cantones si corresponde
    if (_selectedProvinciaId != null) {
      await _loadCantones(_selectedProvinciaId!);
    }

    setState(() {});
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
      setState(() {
        _cantones = [];
      });

      final db = await DatabaseHelper.database;
      final results = await db
          .query(
            'cantones',
            where: 'id_provincia = ?',
            whereArgs: [provinciaId],
            orderBy: 'nombre ASC',
          )
          .timeout(Duration(seconds: 5));

      if (mounted && provinciaId == _selectedProvinciaId) {
        setState(() {
          _cantones = results;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cantones = [];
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
                      widget.establecimiento != null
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

  void _saveEstablecimiento() async {
    // Validaciones
    if (_numeroController.text.trim().isEmpty) {
      _showErrorDialog(
        "Número",
        "Debe ingresar el número del establecimiento.",
      );
      return;
    }
    int? numeroEstablecimiento = int.tryParse(_numeroController.text.trim());
    if (numeroEstablecimiento == null ||
        numeroEstablecimiento < 1 ||
        numeroEstablecimiento > 999) {
      _showErrorDialog(
        "Número",
        "El número de establecimiento debe ser un número entre 1 y 999.",
      );
      return;
    }
    if (_nombreController.text.trim().isEmpty) {
      _showErrorDialog(
        "Nombre Comercial",
        "Debe ingresar el nombre comercial.",
      );
      return;
    }
    if (_selectedActividadId == null) {
      _showErrorDialog(
        "Actividad Económica",
        "Debe seleccionar una actividad económica de la lista.",
      );
      return;
    }
    if (_selectedProvinciaId == null) {
      _showErrorDialog("Provincia", "Debe seleccionar una provincia.");
      return;
    }
    if (_selectedCantonId == null) {
      _showErrorDialog("Cantón", "Debe seleccionar un cantón.");
      return;
    }
    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return;
    }
    String telefono1 = _telefono1Controller.text.trim();
    if (telefono1.isEmpty) {
      _showErrorDialog("Teléfono 1", "Debe ingresar el teléfono principal.");
      return;
    }
    if (telefono1.length != 10 || !RegExp(r'^\d{10}$').hasMatch(telefono1)) {
      _showErrorDialog(
        "Teléfono 1",
        "El teléfono debe tener exactamente 10 dígitos numéricos.",
      );
      return;
    }
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      _showErrorDialog("Email", "Debe ingresar el correo electrónico.");
      return;
    }
    if (!RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(email)) {
      _showErrorDialog(
        "Email",
        "El correo electrónico ingresado no es válido.",
      );
      return;
    }

    // Obtener ruc del usuario autenticado
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    Map<String, dynamic> body = {
      "ruc": ruc,
      "numero_establecimiento": numeroEstablecimiento,
      "nombre_comercial": _nombreController.text.trim(),
      "id_actividad_economica": int.parse(_selectedActividadId!),
      "id_provincia": _selectedProvinciaId,
      "id_canton": _selectedCantonId,
      "direccion": _direccionController.text.trim(),
      "telefono1": telefono1,
      "email": email,
    };

    String telefono2 = _telefono2Controller.text.trim();
    if (telefono2.isNotEmpty) {
      if (telefono2.length != 10 || !RegExp(r'^\d{10}$').hasMatch(telefono2)) {
        _showErrorDialog(
          "Teléfono 2",
          "El teléfono 2 debe tener exactamente 10 dígitos numéricos o dejarse vacío.",
        );
        return;
      }
      body["telefono2"] = telefono2;
    }

    final isModificacion = widget.establecimiento != null;
    final endpoint =
        isModificacion
            ? "${ApiConstants.baseUrl}/api/movil/ActualizarEstablecimiento"
            : "${ApiConstants.baseUrl}/api/movil/RegistrarEstablecimiento";

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    if (result.success) {
      // Guardar/Actualizar en SQLite (sin 'ruc')
      final db = await DatabaseHelper.database;
      Map<String, dynamic> establecimientoSqlite = {
        "numero_establecimiento": numeroEstablecimiento,
        "nombre_comercial": _nombreController.text.trim(),
        "id_actividad_economica": int.parse(_selectedActividadId!),
        "id_provincia": _selectedProvinciaId,
        "id_canton": _selectedCantonId,
        "direccion": _direccionController.text.trim(),
        "telefono1": telefono1,
        "email": email,
      };
      if (telefono2.isNotEmpty) {
        establecimientoSqlite["telefono2"] = telefono2;
      }

      if (isModificacion) {
        await db.update(
          'establecimientos',
          establecimientoSqlite,
          where: 'numero_establecimiento = ?',
          whereArgs: [numeroEstablecimiento],
        );
      } else {
        await db.insert(
          'establecimientos',
          establecimientoSqlite,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      _showSuccessDialog(
        isModificacion
            ? "El establecimiento fue modificado exitosamente."
            : "El establecimiento fue registrado exitosamente.",
        () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => NuevoRegistroScreen(initialTab: 2),
            ),
          );
        },
      );
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ??
            (isModificacion
                ? "Ocurrió un error al modificar el establecimiento."
                : "Ocurrió un error al registrar el establecimiento."),
      );
    }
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
                          builder: (_) => NuevoRegistroScreen(initialTab: 2),
                        ),
                      ),
                ),
                Text(
                  widget.establecimiento != null
                      ? 'Modificar \nEstablecimiento'
                      : 'Nuevo Establecimiento',
                  textAlign: TextAlign.center, // <-- Agrega esto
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
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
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
                  _buildTextField(
                    'Número del Establecimiento (3 dígitos)',
                    _numeroController,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  SizedBox(height: 16),
                  _buildTextField('Nombre Comercial', _nombreController),
                  SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Actividad Económica',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF090452),
                      ),
                      textAlign: TextAlign.left,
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
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      suffixIcon:
                          _loadingActividades
                              ? Padding(
                                padding: EdgeInsets.all(12),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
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
                                _selectedActividadId =
                                    actividad['id'].toString();
                                _actividadController.text =
                                    actividad['descripcion'];
                                _actividadesSugeridas = [];
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Provincia',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF090452),
                      ),
                      textAlign: TextAlign.left,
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
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        isExpanded: true,
                        items:
                            _provincias.map((provincia) {
                              return DropdownMenuItem<int>(
                                value: provincia['id'],
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: maxPopupWidth,
                                  ),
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
                  _buildTextField(
                    'Email',
                    _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 32),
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
                          textColor: Color(0xFF090452),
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
                          onPressed: _saveEstablecimiento,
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
      return SizedBox();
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
              child: Center(child: CircularProgressIndicator()),
            )
            : DropdownButtonFormField<int>(
              value: _selectedCantonId,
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
              isExpanded: true,
              items:
                  _cantones.map((canton) {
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
