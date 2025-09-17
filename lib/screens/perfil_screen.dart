import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:facturador_app/config.dart';
import 'package:facturador_app/screens/welcome_screen.dart';
import 'package:facturador_app/widgets/custom_button.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../helpers/auth_storage.dart';

class PerfilScreen extends StatefulWidget {
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  Map<String, dynamic>? user;
  Map<String, dynamic>? auth;
  bool loading = true;

  // Sesión
  String? _token;
  String? _ruc;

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

  // ---- Conectividad ----
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  bool _isDisconnected(dynamic v) {
    if (v is ConnectivityResult) return v == ConnectivityResult.none;
    if (v is List<ConnectivityResult>) return v.contains(ConnectivityResult.none);
    return false;
  }

  Future<void> _initConnectivity() async {
    final initial = await Connectivity().checkConnectivity();
    if (!mounted) return;
    setState(() => _isOffline = _isDisconnected(initial));

    _connSub = Connectivity().onConnectivityChanged.listen((event) {
      final offline = _isDisconnected(event);
      if (mounted && offline != _isOffline) {
        setState(() => _isOffline = offline);
      }
    });
  }

  Future<void> _ensureRuc() async {
    if ((_ruc ?? '').isNotEmpty) return; // ya lo tenemos

    final uri = Uri.parse('${AppConfig.baseUrl}/api/movil/usuario');
    final resp = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer ${_token ?? ''}',
        'Accept': 'application/json',
      },
    );

    if (resp.statusCode == 401) {
      // sesión inválida → limpiar y salir
      await AuthStorage.clearToken();
      await AuthStorage.clearProfile();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (_) => false,
      );
      return;
    }

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      final rucApi = (data['ruc'] ?? data['user']?['ruc'] ?? '').toString();
      if (rucApi.isNotEmpty) {
        _ruc = rucApi;
        final profile = await AuthStorage.readProfile() ?? {};
        await AuthStorage.saveProfile({...profile, 'ruc': rucApi});
      }
    }
  }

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
        const SnackBar(content: Text('Certificado .p12 seleccionado exitosamente')),
      );
    }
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
          "El archivo seleccionado no es una imagen en un formato soportado.\nFormatos permitidos: ${allowedExt.join(", ")}.",
        );
        return;
      }
      final bytes = await file.readAsBytes();
      String base64Data = base64Encode(bytes);
      String mime = extension == 'jpg' || extension == 'jpeg'
          ? 'image/jpeg'
          : extension == 'png'
              ? 'image/png'
              : extension == 'webp'
                  ? 'image/webp'
                  : extension == 'gif'
                      ? 'image/gif'
                      : 'image/jpeg';

      setState(() {
        _selectedImage = file;
        _logoBase64 = "data:$mime;base64,$base64Data";
        _logoExtension = extension;
      });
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

    _initConnectivity();        // <<<<<< NUEVO: arranca escucha de red
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // 1) Leer token y (si existe) RUC del storage seguro
      _token = await AuthStorage.readToken();
      final profile = await AuthStorage.readProfile();
      _ruc = profile?['ruc']?.toString();

      // Si no hay token => sesión inválida -> a Welcome
      if ((_token ?? '').isEmpty) {
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (_) => false,
        );
        return;
      }

      setState(() => loading = true);

      // Si no hay conexión, mostrar vista offline
      if (_isOffline) {
        if (mounted) {
          setState(() => loading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sin conexión a Internet')),
          );
        }
        return;
      }

      // 2) Si falta el RUC, intenta obtenerlo del endpoint /usuario y guardarlo
      if ((_ruc ?? '').isEmpty) {
        await _ensureRuc(); // << asegura y guarda el RUC en AuthStorage
        _ruc = (await AuthStorage.readProfile())?['ruc']?.toString();
      }

      // Si aún no hay RUC, no redirigimos: mostramos aviso y paramos
      if ((_ruc ?? '').isEmpty) {
        if (!mounted) return;
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo determinar el RUC del usuario.')),
        );
        return;
      }

      // 3) Llamar a ObtenerPerfil con el RUC ya garantizado
      final uri = Uri.parse('${AppConfig.baseUrl}/api/movil/ObtenerPerfil');
      final resp = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'ruc': _ruc}),
      );

      // 401 => token caducado -> limpiar y a Welcome
      if (resp.statusCode == 401) {
        await AuthStorage.clearToken();
        await AuthStorage.clearProfile();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (_) => false,
        );
        return;
      }
      if (resp.statusCode != 200) {
        throw 'Error al obtener el perfil (HTTP ${resp.statusCode})';
      }

      final data = jsonDecode(resp.body);
      final ok = data['CodigoError'] == 200 || data['CodigoError']?.toString() == '200';
      if (!ok || data['message'] is! Map) {
        throw (data['DescripcionError'] ?? 'Respuesta inválida al obtener el perfil');
      }

      final msg = (data['message'] as Map).cast<String, dynamic>();
      user = msg;

      // 4) Mapear a controles/estado
      _tipoRegimen = msg['id_tipo_regimen']?.toString();
      _obligadoContabilidad =
          (msg['obligado_contabilidad'] == true || msg['obligado_contabilidad']?.toString() == '1') ? '1' : '0';
      _contribuyenteEspecial =
          (msg['contribuyente_especial'] == true || msg['contribuyente_especial']?.toString() == '1') ? '1' : '0';
      _imprimirTicket =
          (msg['imprimir_ticket'] == true || msg['imprimir_ticket']?.toString() == '1') ? '1' : '0';
      _autorizarComprobantes =
          (msg['autorizar_comprobantes_automaticamente'] == true ||
              msg['autorizar_comprobantes_automaticamente']?.toString() == '1')
              ? '1'
              : '0';

      _direccionMatrizController.text   = msg['direccion'] ?? '';
      _direccionSucursalController.text = msg['direccion_sucursal'] ?? '';
      _telefonoController.text          = msg['telefono'] ?? '';
      _emailPrincipalController.text    = msg['email'] ?? '';
      _emailComprobanteController.text  = msg['email_comprobante_electronico'] ?? '';
      _claveFirmaController.text        = msg['clave_firma'] ?? '';

      // Logo
      _logoBase64    = msg['logo'];
      _logoExtension = msg['extension_logo'];

      if (mounted) setState(() => loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo cargar el perfil: $e')),
      );
    }
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _direccionMatrizController.dispose();
    _direccionSucursalController.dispose();
    _telefonoController.dispose();
    _emailPrincipalController.dispose();
    _emailComprobanteController.dispose();
    _claveFirmaController.dispose();
    super.dispose();
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Text(
        title,
        style: const TextStyle(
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
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
          ),
          borderRadius: BorderRadius.circular(12),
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
          child: Icon(Icons.broken_image, size: 60, color: Colors.grey[400]),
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
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: Color(0xFF090452),
                child: Icon(Icons.edit, size: 18, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? hintText,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              color: Color(0xFF090452),
              fontWeight: FontWeight.w500,
            )),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF090452)),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildSelectField(
    String label,
    String? currentValue,
    List<Map<String, String>> options,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              color: Color(0xFF090452),
              fontWeight: FontWeight.w500,
            )),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButton<String>(
            isExpanded: true,
            value: currentValue,
            underline: const SizedBox(),
            items: options
                .map((opt) => DropdownMenuItem(
                      value: opt['value'],
                      child: Text(opt['label'] ?? ''),
                    ))
                .toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  bool _isValidEmail(String email) =>
      RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(email);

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
                Text(
                  campo,
                  style: const TextStyle(
                    color: Color(0xFF090452),
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  mensaje,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                CustomButton(
                  text: 'Cerrar',
                  backgroundColor: const Color(0xFF090452),
                  textColor: Colors.white,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _guardarPerfil() async {
    // Si no hay internet, no intentamos guardar
    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin conexión a Internet')),
      );
      return;
    }

    // VALIDACIONES
    if (_direccionMatrizController.text.trim().isEmpty) {
      _showErrorDialog("Dirección matriz", "Debe ingresar la dirección matriz.");
      return;
    }
    if (_telefonoController.text.trim().isEmpty) {
      _showErrorDialog("Teléfono", "Debe ingresar el número de teléfono.");
      return;
    }
    final email = _emailPrincipalController.text.trim();
    if (email.isEmpty || !_isValidEmail(email)) {
      _showErrorDialog("Email principal", "El correo electrónico principal es inválido.");
      return;
    }
    final emailComprobante = _emailComprobanteController.text.trim();
    if (emailComprobante.isNotEmpty && !_isValidEmail(emailComprobante)) {
      _showErrorDialog("Email para comprobantes electrónicos", "El correo electrónico para comprobantes es inválido.");
      return;
    }
    String claveFirma = _claveFirmaController.text;
    if (claveFirma.isEmpty) {
      _showErrorDialog("Clave de firma electrónica", "Debe ingresar la clave de firma electrónica.");
      return;
    }

    setState(() {
      _saving = true;
    });

    bool modificarFirmaOk = false;

    // Si se subió un nuevo certificado .p12, primero ModificarFirma
    if (_firmaElectronicaBase64 != null && _firmaElectronicaBase64!.isNotEmpty) {
      final modificarFirmaBody = {
        "ruc": _ruc,
        "firma_electronica": _firmaElectronicaBase64,
        "clave_firma": claveFirma,
      };

      // Llamar directamente a la API de ModificarFirma
      final modUri = Uri.parse('${AppConfig.baseUrl}/api/movil/ModificarFirma');
      final modResp = await http.post(
        modUri,
        headers: {
          'Authorization': 'Bearer ${_token ?? ''}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(modificarFirmaBody),
      );
      if (modResp.statusCode == 200) {
        modificarFirmaOk = true;
        setState(() {
          if (user != null) {
            user!['clave_firma'] = claveFirma;
          }
        });
      } else {
        setState(() => _saving = false);
        String errorMsg = "Ocurrió un error al actualizar la firma electrónica.";
        try {
          final err = jsonDecode(modResp.body);
          if (err is Map && err['message'] != null) {
            if (err['message']['clave_firma'] != null) {
              errorMsg = err['message']['clave_firma'][0];
            } else if (err['DescripcionError'] != null) {
              errorMsg = err['DescripcionError'].toString();
            }
          }
        } catch (_) {}
        _showErrorDialog("Error", errorMsg);
        return;
      }
    }

    // Solo pasamos clave_firma en GestionarPerfil si ModificarFirma fue exitosa
    await _ejecutarGestionarPerfil(
      claveFirma: modificarFirmaOk ? claveFirma : null,
    );
  }

  Future<void> _ejecutarGestionarPerfil({required String? claveFirma}) async {
    Map<String, dynamic> body = {
      "ruc": user?['ruc'],
      "direccion": _direccionMatrizController.text.trim(),
      "direccion_sucursal": _direccionSucursalController.text.trim(),
      "telefono": _telefonoController.text.trim(),
      "email": _emailPrincipalController.text.trim(),
      "email_comprobantes_electronicos": _emailComprobanteController.text.trim(),
      "obligado_contabilidad": _obligadoContabilidad == '1',
      "id_tipo_regimen": int.tryParse(_tipoRegimen ?? '1') ?? 1,
      "contribuyente_especial": _contribuyenteEspecial == '1',
      "imprimir_ticket": _imprimirTicket == '1',
      "autorizar_comprobantes_automaticamente": _autorizarComprobantes == '1',
    };
    if (_logoBase64 != null && _logoBase64!.isNotEmpty && _logoExtension != null && _logoExtension!.isNotEmpty) {
      body["logo_base64"] = _logoBase64;
      body["extension_logo"] = _logoExtension;
    }
    if (claveFirma != null && claveFirma.isNotEmpty) {
      body["clave_firma"] = claveFirma;
    }

    final gestionarUri = Uri.parse('${AppConfig.baseUrl}/api/movil/GestionarPerfil');
    final gestionarResp = await http.post(
      gestionarUri,
      headers: {
        'Authorization': 'Bearer ${_token ?? ''}',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    if (gestionarResp.statusCode == 200) {
      // Actualización local en memoria para reflejar cambios
      setState(() {
        if (user != null) {
          user!['direccion'] = _direccionMatrizController.text.trim();
          user!['direccion_sucursal'] = _direccionSucursalController.text.trim();
          user!['telefono'] = _telefonoController.text.trim();
          user!['email'] = _emailPrincipalController.text.trim();
          user!['email_comprobante_electronico'] = _emailComprobanteController.text.trim();
          user!['obligado_contabilidad'] = _obligadoContabilidad;
          user!['id_tipo_regimen'] = _tipoRegimen;
          user!['contribuyente_especial'] = _contribuyenteEspecial;
          user!['imprimir_ticket'] = _imprimirTicket;
          user!['autorizar_comprobantes_automaticamente'] = _autorizarComprobantes;
          if (_logoBase64 != null && _logoBase64!.isNotEmpty) {
            user!['logo'] = _logoBase64;
            user!['extension_logo'] = _logoExtension;
          }
        }
      });
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado correctamente')),
      );
      return;
    } else {
      setState(() => _saving = false);
      String errorMsg = "No se pudo actualizar el perfil.";
      try {
        final err = jsonDecode(gestionarResp.body);
        if (err is Map && err['DescripcionError'] != null) {
          errorMsg = err['DescripcionError'].toString();
        }
      } catch (_) {}
      _showErrorDialog("Error", errorMsg);
    }
  }

  // ---- Vistas ----
  Widget _offlineView() {
    return RefreshIndicator(
      onRefresh: _loadData,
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

  Widget _contentView() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF090452)),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                // Contenido
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo
                        Center(
                          child: _buildLogoWidget(_logoBase64, _logoExtension),
                        ),
                        const SizedBox(height: 16),

                        _buildSectionTitle('Datos de contacto'),
                        _buildTextField('Dirección matriz', _direccionMatrizController, hintText: 'Av. Siempre Viva 742'),
                        _buildTextField('Dirección sucursal', _direccionSucursalController, hintText: 'Av. de la República'),
                        _buildTextField('Teléfono', _telefonoController, keyboardType: TextInputType.phone),

                        _buildSectionTitle('Correos'),
                        _buildTextField('Email principal', _emailPrincipalController, keyboardType: TextInputType.emailAddress),
                        _buildTextField('Email para comprobantes electrónicos', _emailComprobanteController, keyboardType: TextInputType.emailAddress),

                        _buildSectionTitle('Configuración tributaria'),
                        _buildSelectField(
                            'Obligado a llevar contabilidad',
                            _obligadoContabilidad,
                            [
                              {'value': '1', 'label': 'Sí'},
                              {'value': '0', 'label': 'No'},
                            ],
                            (val) => setState(() => _obligadoContabilidad = val)),
                        _buildSelectField(
                            'Contribuyente especial',
                            _contribuyenteEspecial,
                            [
                              {'value': '1', 'label': 'Sí'},
                              {'value': '0', 'label': 'No'},
                            ],
                            (val) => setState(() => _contribuyenteEspecial = val)),
                        _buildSelectField(
                            'Tipo de régimen',
                            _tipoRegimen,
                            [
                              {'value': '1', 'label': 'Régimen General'},
                              {'value': '2', 'label': 'Régimen RIMPE'},
                              {'value': '3', 'label': 'Régimen Simplificado'},
                            ],
                            (val) => setState(() => _tipoRegimen = val)),

                        _buildSectionTitle('Configuración del sistema'),
                        _buildSelectField(
                            '¿Imprimir ticket?',
                            _imprimirTicket,
                            [
                              {'value': '1', 'label': 'Sí'},
                              {'value': '0', 'label': 'No'},
                            ],
                            (val) => setState(() => _imprimirTicket = val)),
                        _buildSelectField(
                            '¿Autorizar comprobantes automáticamente?',
                            _autorizarComprobantes,
                            [
                              {'value': '1', 'label': 'Sí'},
                              {'value': '0', 'label': 'No'},
                            ],
                            (val) => setState(() => _autorizarComprobantes = val)),

                        _buildSectionTitle('Firma electrónica'),
                        const Text(
                          'Certificado digital (.p12)',
                          style: TextStyle(
                            color: Color(0xFF090452),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade400),
                                ),
                                child: Text(
                                  _firmaElectronicaFileName ?? 'No se ha seleccionado archivo',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            CustomButton(
                              text: 'Seleccionar',
                              backgroundColor: const Color(0xFF090452),
                              textColor: Colors.white,
                              onPressed: _pickCertificadoDigital,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Clave de firma electrónica',
                          style: TextStyle(
                            color: Color(0xFF090452),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _claveFirmaController,
                          obscureText: !_showClave,
                          decoration: InputDecoration(
                            hintText: '********',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            focusedBorder:  OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Color(0xFF090452)),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(_showClave ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _showClave = !_showClave),
                            ),
                          ),
                          inputFormatters:  [
                            FilteringTextInputFormatter.singleLineFormatter,
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Botón guardar
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            backgroundColor: const Color(0xFF090452),
                            textColor: Colors.white,
                            // mantener onPressed no-nulo:
                            onPressed: _saving ? (){} : _guardarPerfil,
                            child: _saving
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      ),
                                      SizedBox(width: 12),
                                      Text('Guardando...'),
                                    ],
                                  )
                                : const Text('Guardar perfil'),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---- Estructura con header + banner ----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // Encabezado (igual al original)
          Container(
            color: const Color(0xFF090452),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              bottom: 12,
              left: 16,
              right: 16,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BackButton(color: Colors.white),
                Text(
                  'Mi Perfil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 48),
              ],
            ),
          ),

          // Banner rojo cuando no hay internet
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

          // Contenido u offline view
          Expanded(
            child: _isOffline ? _offlineView() : _contentView(),
          ),
        ],
      ),
    );
  }
}
