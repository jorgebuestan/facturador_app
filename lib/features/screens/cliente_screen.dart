import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:flutter/services.dart';
import 'package:facturador_app/features/helpers/api_helper.dart';
import 'package:facturador_app/features/helpers/DatabaseHelper.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:convert';
import 'nuevo_registro_screen.dart';

class ClienteScreen extends StatefulWidget {
  final Map<String, dynamic>?
  cliente; // Nuevo: recibe cliente a modificar, si es null es registro nuevo

  const ClienteScreen({Key? key, this.cliente}) : super(key: key);

  @override
  _ClienteScreenState createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  int _selectedDocumentType = -1;
  final TextEditingController _nombresController = TextEditingController();
  final TextEditingController _apellidosController = TextEditingController();
  final TextEditingController _razonSocialController = TextEditingController();
  final TextEditingController _documentoController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final FocusNode _documentTypeFocus = FocusNode();
  final FocusNode _nombresFocus = FocusNode();
  final FocusNode _apellidosFocus = FocusNode();
  final FocusNode _razonSocialFocus = FocusNode();
  final FocusNode _documentoFocus = FocusNode();
  final FocusNode _direccionFocus = FocusNode();
  final FocusNode _telefonoFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.cliente != null) {
      // Rellenar los campos a partir del cliente recibido
      final cliente = widget.cliente!;
      _selectedDocumentType = cliente['id_tipo_documento'] ?? -1;
      _documentoController.text = cliente['documento'] ?? '';
      _direccionController.text = cliente['direccion'] ?? '';
      _telefonoController.text = cliente['telefono'] ?? '';
      _emailController.text = cliente['email'] ?? '';
      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
        _nombresController.text = cliente['nombres'] ?? '';
        _apellidosController.text = cliente['apellidos'] ?? '';
      } else if (_selectedDocumentType == 2) {
        _razonSocialController.text = cliente['razon_social'] ?? '';
      }
    }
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
    _documentTypeFocus.dispose();
    _nombresFocus.dispose();
    _apellidosFocus.dispose();
    _razonSocialFocus.dispose();
    _documentoFocus.dispose();
    _direccionFocus.dispose();
    _telefonoFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 48) / 2;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // Encabezado
            Container(
              color: Color(0xFF090452),
              padding: EdgeInsets.only(
                top: 12,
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
                            builder: (_) => NuevoRegistroScreen(initialTab: 0),
                          ),
                        ),
                  ),
                  Text(
                    widget.cliente != null
                        ? 'Modificar Cliente'
                        : 'Nuevo Cliente',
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
                physics: ClampingScrollPhysics(),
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

                    // Selector de tipo de documento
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
                      focusNode: _documentTypeFocus,
                      dropdownColor: Color(0xFF090452),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xFF090452),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Color(0xFF090452)),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      icon: Icon(Icons.arrow_drop_down, color: Colors.white),
                      iconSize: 24,
                      items: [
                        DropdownMenuItem(
                          value: -1,
                          child: Text(
                            'Seleccionar el tipo de documento',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 1,
                          child: Text(
                            'Cédula',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 2,
                          child: Text(
                            'RUC',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 3,
                          child: Text(
                            'Pasaporte',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedDocumentType = value!;
                          _documentoController.clear();
                          if (_selectedDocumentType == 1 ||
                              _selectedDocumentType == 3) {
                            _nombresFocus.requestFocus();
                          } else if (_selectedDocumentType == 2) {
                            _razonSocialFocus.requestFocus();
                          }
                        });
                      },
                    ),
                    SizedBox(height: 20),

                    if (_selectedDocumentType == 1 ||
                        _selectedDocumentType == 3) ...[
                      _buildTextField(
                        'Nombres',
                        _nombresController,
                        focusNode: _nombresFocus,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        'Apellidos',
                        _apellidosController,
                        focusNode: _apellidosFocus,
                      ),
                    ] else if (_selectedDocumentType == 2) ...[
                      _buildTextField(
                        'Razón Social',
                        _razonSocialController,
                        focusNode: _razonSocialFocus,
                      ),
                    ],

                    SizedBox(height: 16),
                    _buildDocumentoField(),
                    SizedBox(height: 16),
                    _buildTextField(
                      'Dirección',
                      _direccionController,
                      focusNode: _direccionFocus,
                    ),
                    SizedBox(height: 16),
                    _buildTelefonoField(),
                    SizedBox(height: 16),
                    _buildEmailField(),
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
                            text:
                                widget.cliente != null
                                    ? 'Guardar'
                                    : 'Registrar',
                            backgroundColor: Color(0xFFFF9600),
                            textColor: Colors.white,
                            isBold: true,
                            onPressed:
                                widget.cliente != null
                                    ? _updateClient
                                    : _registerClient,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    FocusNode? focusNode,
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
          focusNode: focusNode,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            if (focusNode == _nombresFocus) {
              _apellidosFocus.requestFocus();
            } else if (focusNode == _apellidosFocus ||
                focusNode == _razonSocialFocus) {
              _documentoFocus.requestFocus();
            } else if (focusNode == _documentoFocus) {
              _direccionFocus.requestFocus();
            } else if (focusNode == _direccionFocus) {
              _telefonoFocus.requestFocus();
            } else if (focusNode == _telefonoFocus) {
              _emailFocus.requestFocus();
            }
          },
        ),
      ],
    );
  }

  Widget _buildDocumentoField() {
    List<TextInputFormatter> inputFormatters = [];
    TextInputType keyboardType = TextInputType.text;
    String hint = 'Ingrese el número de documento';
    int? maxLength;

    if (_selectedDocumentType == 1) {
      inputFormatters = [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ];
      keyboardType = TextInputType.number;
      hint = 'Ingrese el número de cédula (10 dígitos)';
      maxLength = 10;
    } else if (_selectedDocumentType == 2) {
      inputFormatters = [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(13),
      ];
      keyboardType = TextInputType.number;
      hint = 'Ingrese el número de RUC (13 dígitos)';
      maxLength = 13;
    } else if (_selectedDocumentType == 3) {
      inputFormatters = [
        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
        LengthLimitingTextInputFormatter(9),
      ];
      keyboardType = TextInputType.text;
      hint = 'Ingrese el número de pasaporte (hasta 9 caracteres)';
      maxLength = 9;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Documento',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: _documentoController,
          focusNode: _documentoFocus,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          maxLength: maxLength,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            _direccionFocus.requestFocus();
          },
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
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

  Widget _buildTelefonoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Teléfono',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: _telefonoController,
          focusNode: _telefonoFocus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            _emailFocus.requestFocus();
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          maxLength: 10,
          decoration: InputDecoration(
            hintText: 'Ingrese el número de teléfono (10 dígitos)',
            counterText: '',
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

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF090452),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: _emailController,
          focusNode: _emailFocus,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: 'ejemplo@correo.com',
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
    _documentTypeFocus.requestFocus();
  }

  void _updateClient() async {
    // Validaciones previas iguales a registrar
    if (_selectedDocumentType == -1) {
      _showErrorDialog(
        "Tipo de documento",
        "Debe seleccionar un tipo de documento.",
      );
      return;
    }

    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      if (_nombresController.text.trim().isEmpty) {
        _showErrorDialog("Nombres", "Debe ingresar los nombres.");
        return;
      }
      if (_apellidosController.text.trim().isEmpty) {
        _showErrorDialog("Apellidos", "Debe ingresar los apellidos.");
        return;
      }
    } else if (_selectedDocumentType == 2) {
      if (_razonSocialController.text.trim().isEmpty) {
        _showErrorDialog("Razón Social", "Debe ingresar la razón social.");
        return;
      }
    }

    String doc = _documentoController.text.trim();
    if (doc.isEmpty) {
      _showErrorDialog("Documento", "Debe ingresar el número de documento.");
      return;
    }

    if (_selectedDocumentType == 1 && (doc.length != 10 || !_isNumeric(doc))) {
      _showErrorDialog(
        "Cédula",
        "El número de cédula debe tener 10 dígitos numéricos.",
      );
      return;
    }

    if (_selectedDocumentType == 2 && (doc.length != 13 || !_isNumeric(doc))) {
      _showErrorDialog(
        "RUC",
        "El número de RUC debe tener 13 dígitos numéricos.",
      );
      return;
    }

    if (_selectedDocumentType == 3 &&
        (doc.length > 9 || !_isAlphaNumeric(doc))) {
      _showErrorDialog(
        "Pasaporte",
        "El número de pasaporte debe ser alfanumérico y hasta 9 caracteres.",
      );
      return;
    }

    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return;
    }

    String telefono = _telefonoController.text.trim();
    if (telefono.isEmpty) {
      _showErrorDialog("Teléfono", "Debe ingresar el número de teléfono.");
      return;
    }

    if (telefono.length != 10 || !_isNumeric(telefono)) {
      _showErrorDialog(
        "Teléfono",
        "El número de teléfono debe tener 10 dígitos numéricos.",
      );
      return;
    }

    String email = _emailController.text.trim();
    if (email.isEmpty) {
      _showErrorDialog("Email", "Debe ingresar el correo electrónico.");
      return;
    }

    if (!_isValidEmail(email)) {
      _showErrorDialog(
        "Email",
        "El correo electrónico ingresado no es válido.",
      );
      return;
    }

    // Obtener datos de autenticación
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    // Preparar cuerpo de la petición
    Map<String, dynamic> body = {
      "ruc": ruc,
      "id_tipo_documento": _selectedDocumentType,
      "documento": doc,
      "direccion": _direccionController.text.trim(),
      "telefono": telefono,
      "email": email,
      "estado": 1,
    };

    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      body["nombres"] = _nombresController.text.trim();
      body["apellidos"] = _apellidosController.text.trim();
    } else if (_selectedDocumentType == 2) {
      body["razon_social"] = _razonSocialController.text.trim();
    }

    // Enviar a la API
    final result = await ApiHelper.post(
      context,
      "/api/movil/ActualizarCliente",
      body: jsonEncode(body),
    );

    if (result.success) {
      // Actualizar en SQLite
      final db = await DatabaseHelper.database;
      Map<String, dynamic> clienteSqlite = {
        "id_tipo_documento": _selectedDocumentType,
        "documento": doc,
        "direccion": _direccionController.text.trim(),
        "telefono": telefono,
        "email": email,
        "estado": 1,
      };

      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
        clienteSqlite["nombres"] = _nombresController.text.trim();
        clienteSqlite["apellidos"] = _apellidosController.text.trim();
      } else if (_selectedDocumentType == 2) {
        clienteSqlite["razon_social"] = _razonSocialController.text.trim();
      }

      await db.update(
        'clientes',
        clienteSqlite,
        where: 'documento = ?',
        whereArgs: [doc],
      );

      // Mostrar diálogo de éxito y navegar al regresar
      _showSuccessDialog("El cliente fue modificado exitosamente.", () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => NuevoRegistroScreen(
                  initialTab: 0,
                ), // 0 = pestaña de Clientes
          ),
        );
      });
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ?? "Ocurrió un error al modificar el cliente.",
      );
    }
  }

  void _registerClient() async {
    // ... igual que antes ...
    // El código de registrar cliente no cambia
    // ...
    if (_selectedDocumentType == -1) {
      _showErrorDialog(
        "Tipo de documento",
        "Debe seleccionar un tipo de documento.",
      );
      return;
    }

    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      if (_nombresController.text.trim().isEmpty) {
        _showErrorDialog("Nombres", "Debe ingresar los nombres.");
        return;
      }
      if (_apellidosController.text.trim().isEmpty) {
        _showErrorDialog("Apellidos", "Debe ingresar los apellidos.");
        return;
      }
    } else if (_selectedDocumentType == 2) {
      if (_razonSocialController.text.trim().isEmpty) {
        _showErrorDialog("Razón Social", "Debe ingresar la razón social.");
        return;
      }
    }

    String doc = _documentoController.text.trim();
    if (doc.isEmpty) {
      _showErrorDialog("Documento", "Debe ingresar el número de documento.");
      return;
    }

    if (_selectedDocumentType == 1 && (doc.length != 10 || !_isNumeric(doc))) {
      _showErrorDialog(
        "Cédula",
        "El número de cédula debe tener 10 dígitos numéricos.",
      );
      return;
    }

    if (_selectedDocumentType == 2 && (doc.length != 13 || !_isNumeric(doc))) {
      _showErrorDialog(
        "RUC",
        "El número de RUC debe tener 13 dígitos numéricos.",
      );
      return;
    }

    if (_selectedDocumentType == 3 &&
        (doc.length > 9 || !_isAlphaNumeric(doc))) {
      _showErrorDialog(
        "Pasaporte",
        "El número de pasaporte debe ser alfanumérico y hasta 9 caracteres.",
      );
      return;
    }

    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return;
    }

    String telefono = _telefonoController.text.trim();
    if (telefono.isEmpty) {
      _showErrorDialog("Teléfono", "Debe ingresar el número de teléfono.");
      return;
    }

    if (telefono.length != 10 || !_isNumeric(telefono)) {
      _showErrorDialog(
        "Teléfono",
        "El número de teléfono debe tener 10 dígitos numéricos.",
      );
      return;
    }

    String email = _emailController.text.trim();
    if (email.isEmpty) {
      _showErrorDialog("Email", "Debe ingresar el correo electrónico.");
      return;
    }

    if (!_isValidEmail(email)) {
      _showErrorDialog(
        "Email",
        "El correo electrónico ingresado no es válido.",
      );
      return;
    }

    // Obtener datos de autenticación
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    // Preparar cuerpo de la petición
    Map<String, dynamic> body = {
      "ruc": ruc,
      "id_tipo_documento": _selectedDocumentType,
      "documento": doc,
      "direccion": _direccionController.text.trim(),
      "telefono": telefono,
      "email": email,
      "estado": 1,
    };

    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      body["nombres"] = _nombresController.text.trim();
      body["apellidos"] = _apellidosController.text.trim();
    } else if (_selectedDocumentType == 2) {
      body["razon_social"] = _razonSocialController.text.trim();
    }

    // Enviar a la API
    final result = await ApiHelper.post(
      context,
      "/api/movil/RegistrarCliente",
      body: jsonEncode(body),
    );

    if (result.success) {
      // Actualizar en SQLite (reemplazado con inserción)
      final db = await DatabaseHelper.database;
      Map<String, dynamic> clienteSqlite = {
        "id_tipo_documento": _selectedDocumentType,
        "documento": doc,
        "direccion": _direccionController.text.trim(),
        "telefono": telefono,
        "email": email,
        "estado": 1,
      };

      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
        clienteSqlite["nombres"] = _nombresController.text.trim();
        clienteSqlite["apellidos"] = _apellidosController.text.trim();
      } else if (_selectedDocumentType == 2) {
        clienteSqlite["razon_social"] = _razonSocialController.text.trim();
      }

      await db.insert(
        'clientes',
        clienteSqlite,
        conflictAlgorithm:
            ConflictAlgorithm
                .replace, // esto reemplaza si ya existe el documento
      );

      _showSuccessDialog("El cliente fue registrado exitosamente.", () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => NuevoRegistroScreen(initialTab: 0)),
        );
      });
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ?? "Ocurrió un error al modificar el cliente.",
      );
    }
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
                      widget.cliente != null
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

  bool _isNumeric(String s) => RegExp(r'^\d+$').hasMatch(s);
  bool _isAlphaNumeric(String s) => RegExp(r'^[a-zA-Z0-9]+$').hasMatch(s);
  bool _isValidEmail(String s) {
    return RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(s);
  }
}
