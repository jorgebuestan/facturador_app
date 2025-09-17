import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:facturador_app/widgets/custom_button.dart';
import 'package:facturador_app/helpers/api_helper.dart';
import 'package:facturador_app/config.dart';
import 'package:facturador_app/helpers/session_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'nuevo_registro_screen.dart';

class ClienteScreen extends StatefulWidget {
  final Map<String, dynamic>? cliente; // si es null -> registro nuevo

  // ➕ NUEVO: modo retorno opcional para integrarlo desde Factura
  final bool returnOnSave;
  final void Function(Map<String, dynamic> clienteCreado)? onSaved;

  const ClienteScreen({
    Key? key,
    this.cliente,
    this.returnOnSave = false,
    this.onSaved,
  }) : super(key: key);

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

  // --- Conectividad ---
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  @override
  void initState() {
    super.initState();
    if (widget.cliente != null) {
      final c = widget.cliente!;
      _selectedDocumentType = c['id_tipo_documento'] ?? -1;
      _documentoController.text = (c['documento'] ?? '').toString();
      _direccionController.text = (c['direccion'] ?? '').toString();
      _telefonoController.text = (c['telefono'] ?? '').toString();
      _emailController.text = (c['email'] ?? '').toString();

      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
        _nombresController.text = (c['nombres'] ?? '').toString();
        _apellidosController.text = (c['apellidos'] ?? '').toString();
      } else if (_selectedDocumentType == 2) {
        _razonSocialController.text = (c['razon_social'] ?? '').toString();
      }
    }
    _initConnectivity();
  }

  @override
  void dispose() {
    _connSub?.cancel();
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

  bool _isDisconnected(dynamic v) {
    if (v is ConnectivityResult) return v == ConnectivityResult.none;
    if (v is List<ConnectivityResult>) return v.contains(ConnectivityResult.none);
    return false;
  }

  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    setState(() => _isOffline = _isDisconnected(initial));

    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isDisconnected(event);
      if (offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  Widget _offlineView() {
    return ListView(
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
        Center(child: Text('Conéctate para continuar')),
        SizedBox(height: 40),
      ],
    );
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
            // Header
            Container(
              color: const Color(0xFF090452),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      // ➕ Si venimos desde Factura, solo cerramos
                      if (widget.returnOnSave) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const NuevoRegistroScreen(initialTab: 0)),
                        );
                      }
                    },
                  ),
                  Text(
                    widget.cliente != null ? 'Modificar Cliente' : 'Nuevo Cliente',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Image.asset('assets/images/ayuda.png', width: 24, height: 24),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // 🔴 Banner rojo si no hay internet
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

            // Body (oculta el formulario cuando está offline)
            Expanded(
              child: _isOffline
                  ? _offlineView()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          const Text(
                            'Datos personales',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF090452)),
                          ),
                          const SizedBox(height: 8),
                          Container(height: 2, width: screenWidth * 0.8, color: const Color(0xFFFF9600)),
                          const SizedBox(height: 24),

                          // Tipo de documento
                          const Text('Tipo de documento',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: _selectedDocumentType,
                            focusNode: _documentTypeFocus,
                            dropdownColor: const Color(0xFF090452),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFF090452),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: Color(0xFF090452)),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                            style: const TextStyle(color: Colors.white),
                            icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                            items: const [
                              DropdownMenuItem(value: -1, child: Text('Seleccionar el tipo de documento')),
                              DropdownMenuItem(value: 1, child: Text('Cédula')),
                              DropdownMenuItem(value: 2, child: Text('RUC')),
                              DropdownMenuItem(value: 3, child: Text('Pasaporte')),
                            ],
                            onChanged: (v) {
                              setState(() {
                                _selectedDocumentType = v ?? -1;
                                _documentoController.clear();
                                if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
                                  _nombresFocus.requestFocus();
                                } else if (_selectedDocumentType == 2) {
                                  _razonSocialFocus.requestFocus();
                                }
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          if (_selectedDocumentType == 1 || _selectedDocumentType == 3) ...[
                            _buildTextField('Nombres', _nombresController, focusNode: _nombresFocus),
                            const SizedBox(height: 16),
                            _buildTextField('Apellidos', _apellidosController, focusNode: _apellidosFocus),
                          ] else if (_selectedDocumentType == 2) ...[
                            _buildTextField('Razón Social', _razonSocialController, focusNode: _razonSocialFocus),
                          ],

                          const SizedBox(height: 16),
                          _buildDocumentoField(),
                          const SizedBox(height: 16),
                          _buildTextField('Dirección', _direccionController, focusNode: _direccionFocus),
                          const SizedBox(height: 16),
                          _buildTelefonoField(),
                          const SizedBox(height: 16),
                          _buildEmailField(),
                          const SizedBox(height: 32),

                          Container(height: 2, width: screenWidth * 0.8, color: const Color(0xFF090452)),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: buttonWidth,
                                child: CustomButton(
                                  text: 'Limpiar',
                                  isBold: true,
                                  backgroundColor: const Color(0xFFCDE3FF),
                                  textColor: const Color(0xFF090452),
                                  onPressed: _clearFields,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(
                                width: buttonWidth,
                                child: CustomButton(
                                  text: widget.cliente != null ? 'Guardar' : 'Registrar',
                                  backgroundColor: const Color(0xFFFF9600),
                                  textColor: Colors.white,
                                  isBold: true,
                                  onPressed: widget.cliente != null ? _updateClient : _registerClient,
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

  // ---------- Inputs ----------
  Widget _buildTextField(String label, TextEditingController controller, {FocusNode? focusNode}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            if (focusNode == _nombresFocus) {
              _apellidosFocus.requestFocus();
            } else if (focusNode == _apellidosFocus || focusNode == _razonSocialFocus) {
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
      inputFormatters = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)];
      keyboardType = TextInputType.number;
      hint = 'Ingrese el número de cédula (10 dígitos)';
      maxLength = 10;
    } else if (_selectedDocumentType == 2) {
      inputFormatters = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(13)];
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
        const Text('Documento', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
        const SizedBox(height: 8),
        TextField(
          controller: _documentoController,
          focusNode: _documentoFocus,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          maxLength: maxLength,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _direccionFocus.requestFocus(),
          decoration: InputDecoration(
            hintText: hint,
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildTelefonoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Teléfono', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
        const SizedBox(height: 8),
        TextField(
          controller: _telefonoController,
          focusNode: _telefonoFocus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _emailFocus.requestFocus(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
          maxLength: 10,
          decoration: InputDecoration(
            hintText: 'Ingrese el número de teléfono ( 9 o 10 dígitos)',
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF090452)),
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
        const Text('Email', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452))),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          focusNode: _emailFocus,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: 'ejemplo@correo.com',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF090452)),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  // ---------- Acciones ----------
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

  Future<void> _updateClient() async {
    // 🚫 Bloquea acciones si no hay internet
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin conexión a Internet')),
      );
      return;
    }

    // Validaciones
    if (!_validate()) return;

    final ruc = await SessionHelper.getRucEnsured();
    if (ruc == null || ruc.isEmpty) {
      _showErrorDialog("Sesión", "No se encontró el RUC del usuario. Inicia sesión nuevamente.");
      return;
    }

    final doc = _documentoController.text.trim();
    final telefono = _telefonoController.text.trim();
    final email = _emailController.text.trim();

    final body = <String, dynamic>{
      "ruc": ruc,
      "id_tipo_documento": _selectedDocumentType,
      "documento": doc,
      "direccion": _direccionController.text.trim(),
      "telefono": telefono,
      "email": email,
      "estado": 1,
      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) ...{
        "nombres": _nombresController.text.trim(),
        "apellidos": _apellidosController.text.trim(),
      } else if (_selectedDocumentType == 2) ...{
        "razon_social": _razonSocialController.text.trim(),
      },
    };

    final res = await ApiHelper.post(
      context,
      "${AppConfig.baseUrl}/api/movil/ActualizarCliente",
      body: jsonEncode(body),
    );

    if (res.success) {
      final clienteCreado = _buildClienteFromResponse(
        res.data,
        fallback: {
          'id_tipo_documento': _selectedDocumentType,
          'documento': doc,
          'nombres': _nombresController.text.trim(),
          'apellidos': _apellidosController.text.trim(),
          'razon_social': _razonSocialController.text.trim(),
          'direccion': _direccionController.text.trim(),
          'telefono': telefono,
          'email': email,
          'estado': 1,
        },
      );

      if (widget.returnOnSave || widget.onSaved != null) {
        _showSuccessDialog(
          "El cliente fue modificado exitosamente.",
          () {
            widget.onSaved?.call(clienteCreado);
            Navigator.pop(context, clienteCreado);
          },
        );
        return;
      }

      _showSuccessDialog(
        "El cliente fue modificado exitosamente.",
        () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NuevoRegistroScreen(initialTab: 0)),
        ),
      );
    } else {
      _showErrorDialog(res.errorTitle ?? "Error", res.errorMessage ?? "Ocurrió un error al modificar el cliente.");
    }
  }

  Future<void> _registerClient() async {
    // 🚫 Bloquea acciones si no hay internet
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin conexión a Internet')),
      );
      return;
    }

    if (!_validate()) return;

    final ruc = await SessionHelper.getRucEnsured();
    if (ruc == null || ruc.isEmpty) {
      _showErrorDialog("Sesión", "No se encontró el RUC del usuario. Inicia sesión nuevamente.");
      return;
    }

    final doc = _documentoController.text.trim();
    final telefono = _telefonoController.text.trim();
    final email = _emailController.text.trim();

    final body = <String, dynamic>{
      "ruc": ruc,
      "id_tipo_documento": _selectedDocumentType,
      "documento": doc,
      "direccion": _direccionController.text.trim(),
      "telefono": telefono,
      "email": email,
      "estado": 1,
      if (_selectedDocumentType == 1 || _selectedDocumentType == 3) ...{
        "nombres": _nombresController.text.trim(),
        "apellidos": _apellidosController.text.trim(),
      } else if (_selectedDocumentType == 2) ...{
        "razon_social": _razonSocialController.text.trim(),
      },
    };

    final res = await ApiHelper.post(
      context,
      "${AppConfig.baseUrl}/api/movil/RegistrarCliente",
      body: jsonEncode(body),
    );

    if (res.success) {
      final clienteCreado = _buildClienteFromResponse(
        res.data,
        fallback: {
          'id_tipo_documento': _selectedDocumentType,
          'documento': doc,
          'nombres': _nombresController.text.trim(),
          'apellidos': _apellidosController.text.trim(),
          'razon_social': _razonSocialController.text.trim(),
          'direccion': _direccionController.text.trim(),
          'telefono': telefono,
          'email': email,
          'estado': 1,
        },
      );

      if (widget.returnOnSave || widget.onSaved != null) {
        _showSuccessDialog(
          "El cliente fue registrado exitosamente.",
          () {
            widget.onSaved?.call(clienteCreado);
            Navigator.pop(context, clienteCreado);
          },
        );
        return;
      }

      _showSuccessDialog(
        "El cliente fue registrado exitosamente.",
        () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NuevoRegistroScreen(initialTab: 0)),
        ),
      );
    } else {
      _showErrorDialog(res.errorTitle ?? "Error", res.errorMessage ?? "Ocurrió un error al registrar el cliente.");
    }
  }

  // ---------- Validaciones ----------
  bool _validate() {
    if (_selectedDocumentType == -1) {
      _showErrorDialog("Tipo de documento", "Debe seleccionar un tipo de documento.");
      return false;
    }

    if (_selectedDocumentType == 1 || _selectedDocumentType == 3) {
      if (_nombresController.text.trim().isEmpty) {
        _showErrorDialog("Nombres", "Debe ingresar los nombres.");
        return false;
      }
      if (_apellidosController.text.trim().isEmpty) {
        _showErrorDialog("Apellidos", "Debe ingresar los apellidos.");
        return false;
      }
    } else if (_selectedDocumentType == 2) {
      if (_razonSocialController.text.trim().isEmpty) {
        _showErrorDialog("Razón Social", "Debe ingresar la razón social.");
        return false;
      }
    }

    final doc = _documentoController.text.trim();
    if (doc.isEmpty) {
      _showErrorDialog("Documento", "Debe ingresar el número de documento.");
      return false;
    }
    if (_selectedDocumentType == 1 && (doc.length != 10 || !_isNumeric(doc))) {
      _showErrorDialog("Cédula", "El número de cédula debe tener 10 dígitos numéricos.");
      return false;
    }
    if (_selectedDocumentType == 2 && (doc.length != 13 || !_isNumeric(doc))) {
      _showErrorDialog("RUC", "El número de RUC debe tener 13 dígitos numéricos.");
      return false;
    }
    if (_selectedDocumentType == 3 && (doc.length > 9 || !_isAlphaNumeric(doc))) {
      _showErrorDialog("Pasaporte", "El número de pasaporte debe ser alfanumérico y hasta 9 caracteres.");
      return false;
    }

    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return false;
    }

    final telefono = _telefonoController.text.trim();
    if (telefono.isEmpty) {
      _showErrorDialog("Teléfono", "Debe ingresar el número de teléfono.");
      return false;
    }

    if ((telefono.length != 9 && telefono.length != 10) || !_isNumeric(telefono)) {
      _showErrorDialog("Teléfono", "El número de teléfono debe tener 9 o 10 dígitos numéricos.");
      return false;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showErrorDialog("Email", "Debe ingresar el correo electrónico.");
      return false;
    }
    if (!_isValidEmail(email)) {
      _showErrorDialog("Email", "El correo electrónico ingresado no es válido.");
      return false;
    }

    return true;
  }

  // ---------- Diálogos ----------
  void _showErrorDialog(String campo, String mensaje) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text("Error en $campo",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Center(child: Text(mensaje, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    child: const Text("Aceptar"),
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
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 48),
                const SizedBox(height: 16),
                Text(
                  widget.cliente != null ? "¡Modificación exitosa!" : "¡Registro exitoso!",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green[800]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Center(child: Text(mensaje, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center)),
                const SizedBox(height: 24),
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
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    child: const Text("Aceptar"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Utils ----------
  bool _isNumeric(String s) => RegExp(r'^\d+$').hasMatch(s);
  bool _isAlphaNumeric(String s) => RegExp(r'^[a-zA-Z0-9]+$').hasMatch(s);
  bool _isValidEmail(String s) => RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(s);

  // ➕ NUEVO: normaliza la respuesta de API para armar un mapa consistente
  Map<String, dynamic> _buildClienteFromResponse(dynamic raw, {required Map<String, dynamic> fallback}) {
    int? id;
    try {
      id = raw?['data']?['cliente']?['id'] as int?;
    } catch (_) {}
    id ??= (raw is Map && raw['id'] is int) ? raw['id'] as int : null;

    final src = (raw is Map && raw['data'] is Map && raw['data']['cliente'] is Map)
        ? (raw['data']['cliente'] as Map)
        : const {};

    return {
      'id': id,
      'id_tipo_documento': src['id_tipo_documento'] ?? fallback['id_tipo_documento'],
      'documento': src['documento'] ?? fallback['documento'],
      'nombres': src['nombres'] ?? fallback['nombres'],
      'apellidos': src['apellidos'] ?? fallback['apellidos'],
      'razon_social': src['razon_social'] ?? fallback['razon_social'],
      'direccion': src['direccion'] ?? fallback['direccion'],
      'telefono': src['telefono'] ?? fallback['telefono'],
      'email': src['email'] ?? fallback['email'],
      'estado': src['estado'] ?? fallback['estado'],
    };
  }
}
