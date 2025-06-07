import 'dart:convert';
import 'dart:io';
import 'package:facturador_app/app/constant/config.dart';
import 'package:flutter/material.dart';
import 'package:facturador_app/features/helpers/DatabaseHelper.dart';
import 'package:facturador_app/features/helpers/api_helper.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';

class PerfilScreen extends StatefulWidget {
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Map<String, dynamic>? user;
  Map<String, dynamic>? auth;
  bool loading = true;

  String? _tipoRegimen;
  String? _obligadoContabilidad;
  String? _contribuyenteEspecial;
  late TextEditingController _direccionMatrizController;
  late TextEditingController _direccionSucursalController;
  late TextEditingController _telefonoController;
  late TextEditingController _emailPrincipalController;
  late TextEditingController _emailComprobanteController;
  String? _firmaElectronicaBase64;
  String? _firmaElectronicaFileName;

  late TextEditingController _claveFirmaController;
  String? _imprimirTicket;
  String? _autorizarComprobantes;

  bool _showClave = false;
  bool _saving = false;

  // Imagen
  File? _selectedImage;
  String? _logoBase64;
  String? _logoExtension;

  Future<void> _pickCertificadoDigital() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['p12'],
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final bytes = await file.readAsBytes();
      setState(() {
        _firmaElectronicaBase64 = base64Encode(bytes);
        _firmaElectronicaFileName = file.path.split('/').last;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Certificado .p12 seleccionado exitosamente')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _direccionMatrizController = TextEditingController();
    _direccionSucursalController = TextEditingController();
    _telefonoController = TextEditingController();
    _emailPrincipalController = TextEditingController();
    _emailComprobanteController = TextEditingController();
    _claveFirmaController = TextEditingController();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = await DatabaseHelper.database;
    final userData = await db.query('user', limit: 1);
    final authData = await db.query('auth', limit: 1);

    user = userData.isNotEmpty ? userData.first : null;
    auth = authData.isNotEmpty ? authData.first : null;

    _tipoRegimen = user?['id_tipo_regimen']?.toString();
    _obligadoContabilidad = user?['obligado_contabilidad']?.toString();
    _contribuyenteEspecial = user?['contribuyente_especial']?.toString();
    _imprimirTicket = user?['imprimir_ticket']?.toString();
    _autorizarComprobantes =
        user?['autorizar_comprobantes_automaticamente']?.toString();

    _direccionMatrizController.text = user?['direccion'] ?? '';
    _direccionSucursalController.text = user?['direccion_sucursal'] ?? '';
    _telefonoController.text = user?['telefono'] ?? '';
    _emailPrincipalController.text = user?['email'] ?? '';
    _emailComprobanteController.text =
        user?['email_comprobante_electronico'] ?? '';
    _claveFirmaController.text = user?['clave_firma'] ?? '';

    // Imagen
    _logoBase64 = user?['logo'];
    _logoExtension = user?['extension_logo'];

    setState(() {
      loading = false;
    });
  }

  @override
  void dispose() {
    _direccionMatrizController.dispose();
    _direccionSucursalController.dispose();
    _telefonoController.dispose();
    _emailPrincipalController.dispose();
    _emailComprobanteController.dispose();
    _claveFirmaController.dispose();
    super.dispose();
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          color: Color(0xFF090452),
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    );
  }

  Widget _buildLogoWidget(String? base64Logo, String? extension) {
    Widget avatar;

    Widget buildImageWidget(ImageProvider imageProvider) {
      return Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
          borderRadius: BorderRadius.circular(12), // Borde redondeado
        ),
      );
    }

    if (_selectedImage != null) {
      avatar = buildImageWidget(FileImage(_selectedImage!));
    } else if (base64Logo != null && base64Logo.isNotEmpty) {
      try {
        String cleanBase64 = base64Logo;
        if (cleanBase64.contains("base64,")) {
          cleanBase64 = cleanBase64.split("base64,")[1];
        }
        final bytes = base64Decode(cleanBase64);
        avatar = buildImageWidget(MemoryImage(bytes));
      } catch (e) {
        avatar = Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.account_circle, size: 90, color: Colors.grey[400]),
        );
      }
    } else {
      avatar = Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.account_circle, size: 90, color: Colors.grey[400]),
      );
    }

    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        children: [
          avatar,
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              radius: 19,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFFF9600),
                child: Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadonlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF090452),
            ),
          ),
          SizedBox(height: 3),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 9, horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(7),
              color: Colors.grey[100],
            ),
            child: Text(value, style: TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectField(
    String label,
    String? value,
    List<Map<String, String>> options,
    void Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF090452),
            ),
          ),
          SizedBox(height: 3),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(7),
              color: Colors.white,
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: SizedBox(),
              items:
                  options
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt['value'],
                          child: Text(opt['label']!),
                        ),
                      )
                      .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool isPassword = false,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF090452),
            ),
          ),
          SizedBox(height: 3),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            obscureText: isPassword,
            enabled: enabled,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
              ),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF090452),
            ),
          ),
          SizedBox(height: 3),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              TextField(
                controller: controller,
                obscureText: !_showClave,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 12,
                  ),
                  hintText:
                      !_showClave
                          ? List.filled(controller.text.length, '•').join()
                          : null,
                ),
                style: TextStyle(letterSpacing: 2),
              ),
              IconButton(
                icon: Icon(
                  _showClave ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _showClave = !_showClave;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      final file = File(pickedFile.path);
      String extension = pickedFile.path.split('.').last.toLowerCase();
      const allowedExt = ['jpeg', 'jpg', 'png', 'webp', 'gif'];
      if (!allowedExt.contains(extension)) {
        _showErrorDialog(
          "Logo",
          "El archivo seleccionado no es una imagen soportada.\nFormatos permitidos: ${allowedExt.join(", ")}.",
        );
        return;
      }
      final bytes = await file.readAsBytes();
      String base64Data = base64Encode(bytes);
      String mime =
          extension == 'jpg' || extension == 'jpeg'
              ? 'image/jpeg'
              : extension == 'png'
              ? 'image/png'
              : extension == 'webp'
              ? 'image/webp'
              : extension == 'gif'
              ? 'image/gif'
              : 'image/jpeg';
      String dataUri = 'data:$mime;base64,$base64Data';
      setState(() {
        _selectedImage = file;
        _logoBase64 = dataUri;
        _logoExtension = extension;
      });
    }
  }

  // VALIDACIONES
  bool _isValidEmail(String email) =>
      RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(email);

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

  Future<void> _guardarPerfil() async {
    // Validaciones:
    if (_direccionMatrizController.text.trim().isEmpty) {
      _showErrorDialog(
        "Dirección matriz",
        "Debe ingresar la dirección de la matriz.",
      );
      return;
    }
    if (_direccionSucursalController.text.trim().isEmpty) {
      _showErrorDialog(
        "Dirección sucursal",
        "Debe ingresar la dirección de la sucursal.",
      );
      return;
    }
    String telefono = _telefonoController.text.trim();
    if (telefono.isEmpty) {
      _showErrorDialog("Teléfono", "Debe ingresar el teléfono.");
      return;
    }
    if (telefono.length != 10 || !RegExp(r'^\d{10}$').hasMatch(telefono)) {
      _showErrorDialog(
        "Teléfono",
        "El teléfono debe tener exactamente 10 dígitos numéricos.",
      );
      return;
    }
    String emailPrincipal = _emailPrincipalController.text.trim();
    if (emailPrincipal.isEmpty) {
      _showErrorDialog(
        "Email principal",
        "Debe ingresar el correo electrónico principal.",
      );
      return;
    }
    if (!_isValidEmail(emailPrincipal)) {
      _showErrorDialog(
        "Email principal",
        "El correo electrónico principal es inválido.",
      );
      return;
    }
    String emailComprobante = _emailComprobanteController.text.trim();
    if (emailComprobante.isEmpty) {
      _showErrorDialog(
        "Email para comprobantes electrónicos",
        "Debe ingresar el correo electrónico para comprobantes.",
      );
      return;
    }
    if (!_isValidEmail(emailComprobante)) {
      _showErrorDialog(
        "Email para comprobantes electrónicos",
        "El correo electrónico para comprobantes es inválido.",
      );
      return;
    }
    String claveFirma = _claveFirmaController.text;
    if (claveFirma.isEmpty) {
      _showErrorDialog(
        "Clave de firma electrónica",
        "Debe ingresar la clave de firma electrónica.",
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    bool modificarFirmaOk = false;

    // Si se subió un nuevo certificado .p12, primero ModificarFirma
    if (_firmaElectronicaBase64 != null &&
        _firmaElectronicaBase64!.isNotEmpty) {
      final modificarFirmaBody = {
        "ruc": user?['ruc'],
        "firma_electronica": _firmaElectronicaBase64,
        "clave_firma": claveFirma,
      };

      final modificarFirmaResult = await ApiHelper.post(
        context,
        "${ApiConstants.baseUrl}/api/movil/ModificarFirma",
        body: jsonEncode(modificarFirmaBody),
      );

      if (modificarFirmaResult.success) {
        modificarFirmaOk = true;
        // Solo aquí se actualiza clave_firma en user
        final db = await DatabaseHelper.database;
        Map<String, dynamic> newUser = Map<String, dynamic>.from(user!);
        newUser['clave_firma'] = claveFirma;
        await db.update(
          'user',
          newUser,
          where: 'id = ?',
          whereArgs: [user!['id']],
        );
      } else {
        setState(() => _saving = false);
        String errorMsg =
            modificarFirmaResult.errorMessage ??
            "Ocurrió un error al actualizar la firma electrónica.";
        if (modificarFirmaResult.data != null &&
            modificarFirmaResult.data['message'] != null &&
            modificarFirmaResult.data['message']['clave_firma'] != null) {
          errorMsg = modificarFirmaResult.data['message']['clave_firma'][0];
        }
        _showErrorDialog(modificarFirmaResult.errorTitle ?? "Error", errorMsg);
        return;
      }
    }

    // Solo pasamos clave_firma en GestionarPerfil si ModificarFirma fue exitosa
    await _ejecutarGestionarPerfil(
      claveFirma: modificarFirmaOk ? claveFirma : null,
    );

    setState(() {
      _saving = false;
    });
  }

  Future<void> _ejecutarGestionarPerfil({required String? claveFirma}) async {
    Map<String, dynamic> body = {
      "ruc": user?['ruc'],
      "direccion": _direccionMatrizController.text.trim(),
      "direccion_sucursal": _direccionSucursalController.text.trim(),
      "telefono": _telefonoController.text.trim(),
      "email": _emailPrincipalController.text.trim(),
      "email_comprobantes_electronicos":
          _emailComprobanteController.text.trim(),
      "obligado_contabilidad": _obligadoContabilidad == '1',
      "id_tipo_regimen": int.tryParse(_tipoRegimen ?? '1') ?? 1,
      "contribuyente_especial": _contribuyenteEspecial == '1',
      "imprimir_ticket": _imprimirTicket == '1',
      "autorizar_comprobantes_automaticamente": _autorizarComprobantes == '1',
    };
    if (_logoBase64 != null &&
        _logoBase64!.isNotEmpty &&
        _logoExtension != null) {
      body["logo"] = _logoBase64;
      body["extension_logo"] = _logoExtension;
    }
    if (claveFirma != null) {
      body["clave_firma"] = claveFirma;
    }

    final result = await ApiHelper.post(
      context,
      "${ApiConstants.baseUrl}/api/movil/GestionarPerfil",
      body: jsonEncode(body),
    );

    if (result.success) {
      // Actualiza sqlite para reflejar los cambios locales
      final db = await DatabaseHelper.database;
      Map<String, dynamic> newUser = Map<String, dynamic>.from(user!);
      newUser['direccion'] = _direccionMatrizController.text.trim();
      newUser['direccion_sucursal'] = _direccionSucursalController.text.trim();
      newUser['telefono'] = _telefonoController.text.trim();
      newUser['email'] = _emailPrincipalController.text.trim();
      newUser['email_comprobante_electronico'] =
          _emailComprobanteController.text.trim();
      newUser['obligado_contabilidad'] = _obligadoContabilidad;
      newUser['id_tipo_regimen'] = _tipoRegimen;
      newUser['contribuyente_especial'] = _contribuyenteEspecial;
      newUser['imprimir_ticket'] = _imprimirTicket;
      newUser['autorizar_comprobantes_automaticamente'] =
          _autorizarComprobantes;
      if (_logoBase64 != null) newUser['logo'] = _logoBase64;
      if (_logoExtension != null) newUser['extension_logo'] = _logoExtension;
      if (claveFirma != null) newUser['clave_firma'] = claveFirma;
      await db.update(
        'user',
        newUser,
        where: 'id = ?',
        whereArgs: [user!['id']],
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Perfil guardado correctamente')));
      await _loadData();
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ?? "Ocurrió un error al actualizar el perfil.",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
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
                BackButton(color: Colors.white),
                Text(
                  'Mi Perfil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child:
                loading
                    ? Center(child: CircularProgressIndicator())
                    : user == null
                    ? Center(
                      child: Text("No se encontró información de usuario."),
                    )
                    : SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 18,
                        ),
                        child: Column(
                          children: [
                            // LOGO
                            _buildLogoWidget(_logoBase64, _logoExtension),
                            SizedBox(height: 16),
                            // Línea naranja
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: 12),
                              width: screenWidth - 48,
                              height: 3,
                              color: Color(0xFFFF9600),
                            ),
                            // INFORMACIÓN BÁSICA
                            _buildSectionTitle('Información básica'),
                            _buildReadonlyField('RUC', user?['ruc'] ?? ''),
                            _buildReadonlyField(
                              'Tipo de contribuyente',
                              (user?['id_tipo_contribuyente']?.toString() ==
                                      '1')
                                  ? 'Persona natural'
                                  : (user?['id_tipo_contribuyente']
                                          ?.toString() ==
                                      '2')
                                  ? 'Persona jurídica'
                                  : 'Desconocido',
                            ),
                            _buildReadonlyField(
                              (user?['id_tipo_contribuyente']?.toString() ==
                                      '1')
                                  ? 'Nombres'
                                  : 'Razón social',
                              (user?['id_tipo_contribuyente']?.toString() ==
                                      '1')
                                  ? '${user?['nombres'] ?? ''} ${user?['apellidos'] ?? ''}'
                                      .trim()
                                  : (user?['razon_social'] ?? ''),
                            ),
                            // INFORMACIÓN TRIBUTARIA
                            _buildSectionTitle('Información tributaria'),
                            _buildSelectField(
                              'Tipo de régimen',
                              _tipoRegimen,
                              [
                                {'value': '1', 'label': 'Régimen general'},
                                {'value': '2', 'label': 'Rimpe emprendedor'},
                                {
                                  'value': '3',
                                  'label': 'Rimpe negocio popular',
                                },
                              ],
                              (val) => setState(() => _tipoRegimen = val),
                            ),
                            _buildSelectField(
                              '¿Obligado a llevar contabilidad?',
                              _obligadoContabilidad,
                              [
                                {'value': '1', 'label': 'Sí'},
                                {'value': '0', 'label': 'No'},
                              ],
                              (val) =>
                                  setState(() => _obligadoContabilidad = val),
                            ),
                            _buildSelectField(
                              'Contribuyente especial',
                              _contribuyenteEspecial,
                              [
                                {'value': '1', 'label': 'Sí'},
                                {'value': '0', 'label': 'No'},
                              ],
                              (val) =>
                                  setState(() => _contribuyenteEspecial = val),
                            ),
                            // INFORMACIÓN DE CONTACTO
                            _buildSectionTitle('Información de contacto'),
                            _buildTextField(
                              'Dirección matriz',
                              _direccionMatrizController,
                            ),
                            _buildTextField(
                              'Dirección sucursal',
                              _direccionSucursalController,
                            ),
                            _buildTextField(
                              'Teléfono',
                              _telefonoController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                            _buildTextField(
                              'Email principal',
                              _emailPrincipalController,
                            ),
                            _buildTextField(
                              'Email para comprobantes electrónicos',
                              _emailComprobanteController,
                            ),
                            _buildSectionTitle('Firma electrónica'),
                            CustomButton(
                              text: "",
                              backgroundColor: Color(0xFF10075B),
                              textColor: Colors.white,
                              isBold: true,
                              fontSize: 16,
                              onPressed: _pickCertificadoDigital,
                              icon: null,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/certificado_blanco.png',
                                    width: 44,
                                    height: 44,
                                  ),
                                  SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Ingrese su",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "certificado digital",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            if (_firmaElectronicaFileName != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 8,
                                  bottom: 4,
                                ),
                                child: Text(
                                  'Archivo seleccionado: $_firmaElectronicaFileName',
                                  style: TextStyle(
                                    color: Colors.green[700],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            _buildReadonlyField(
                              'Fecha de emisión',
                              auth?['fecha_emision_firma'] ?? '',
                            ),
                            _buildReadonlyField(
                              'Fecha de expiración',
                              auth?['fecha_expiracion_firma'] ?? '',
                            ),
                            _buildReadonlyField(
                              'Autoridad de certificación',
                              auth?['autoridad_certificacion'] ?? '',
                            ),
                            _buildPasswordField(
                              'Clave de firma electrónica',
                              _claveFirmaController,
                            ),
                            // CONFIGURACIÓN DEL SISTEMA
                            _buildSectionTitle('Configuración del sistema'),
                            _buildSelectField(
                              '¿Imprimir ticket?',
                              _imprimirTicket,
                              [
                                {'value': '1', 'label': 'Sí'},
                                {'value': '0', 'label': 'No'},
                              ],
                              (val) => setState(() => _imprimirTicket = val),
                            ),
                            _buildSelectField(
                              '¿Autorizar comprobantes automáticamente?',
                              _autorizarComprobantes,
                              [
                                {'value': '1', 'label': 'Sí'},
                                {'value': '0', 'label': 'No'},
                              ],
                              (val) =>
                                  setState(() => _autorizarComprobantes = val),
                            ),
                            SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFFFF9600),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  textStyle: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                onPressed: _saving ? null : _guardarPerfil,
                                child:
                                    _saving
                                        ? SizedBox(
                                          width: 26,
                                          height: 26,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 3,
                                          ),
                                        )
                                        : Text('Guardar perfil'),
                              ),
                            ),
                            SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
