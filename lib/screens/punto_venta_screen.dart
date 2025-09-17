import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:facturador_app/widgets/custom_button.dart';
import 'package:facturador_app/helpers/api_helper.dart';
import 'package:facturador_app/helpers/session_helper.dart';
import 'package:facturador_app/config.dart';

import 'nuevo_registro_screen.dart';

class PuntoVentaScreen extends StatefulWidget {
  final Map<String, dynamic>? puntoVenta;

  const PuntoVentaScreen({Key? key, this.puntoVenta}) : super(key: key);

  @override
  _PuntoVentaScreenState createState() => _PuntoVentaScreenState();
}

class _PuntoVentaScreenState extends State<PuntoVentaScreen> {
  int? _selectedTipoComprobante;
  int? _selectedEstablecimiento;
  final TextEditingController _numeroPuntoVentaController = TextEditingController();
  final TextEditingController _secuenciaController = TextEditingController();
  final TextEditingController _nombreComercialController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();

  final List<Map<String, dynamic>> _tiposComprobante = const [
    {'id': 1, 'nombre': 'Factura'},
    {'id': 2, 'nombre': 'Liquidación de compra'},
    {'id': 3, 'nombre': 'Nota de crédito'},
    {'id': 4, 'nombre': 'Nota de débito'},
    {'id': 5, 'nombre': 'Guía de remisión'},
    {'id': 6, 'nombre': 'Comprobante de retención'},
  ];

  List<Map<String, dynamic>> _establecimientos = [];
  bool _loadingEstablecimientos = true;

  // Imagen
  File? _selectedImage;
  String? _logoBase64;
  String? _logoExtension;

  bool get _isModificacion => widget.puntoVenta != null;

  // --- Conectividad ---
  bool _isOffline = false;
  StreamSubscription<dynamic>? _connSub;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _loadEstablecimientos();
    if (_isModificacion) {
      final pv = widget.puntoVenta!;
      _selectedTipoComprobante = pv['id_tipo_comprobante'] as int?;
      _selectedEstablecimiento = pv['numero_establecimiento'] as int?;
      _numeroPuntoVentaController.text = '${pv['numero_punto_venta'] ?? ''}';
      _secuenciaController.text = '${pv['secuencia'] ?? ''}';
      _nombreComercialController.text = (pv['nombre_comercial'] ?? '').toString();
      _direccionController.text = (pv['direccion'] ?? '').toString();
      if (pv['logo'] != null && pv['extension_logo'] != null) {
        _logoBase64 = pv['logo']?.toString();
        _logoExtension = pv['extension_logo']?.toString();
      }
    }
  }

  // ========= Conectividad =========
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

  Widget _offlineView() {
    return RefreshIndicator(
      onRefresh: _loadEstablecimientos,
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

  Future<void> _loadEstablecimientos() async {
    setState(() => _loadingEstablecimientos = true);

    try {
      if (_isOffline) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sin conexión a Internet')),
          );
        }
        setState(() {
          _establecimientos = [];
          _loadingEstablecimientos = false;
        });
        return;
      }

      final ruc = await SessionHelper.getRucEnsured();
      if (ruc == null || ruc.isEmpty) {
        _showErrorDialog('Sesión', 'No se encontró el RUC del usuario. Inicia sesión nuevamente.');
        setState(() {
          _establecimientos = [];
          _loadingEstablecimientos = false;
        });
        return;
      }

      final res = await ApiHelper.post(
        context,
        '${AppConfig.baseUrl}/api/movil/ObtenerEstablecimientos',
        body: jsonEncode({'ruc': ruc}),
      );

      List<Map<String, dynamic>> parsed = [];
      if (res.success) {
        final data = (res.data as Map).cast<String, dynamic>();

        final code = int.tryParse('${data['CodigoError'] ?? data['codigoError'] ?? ''}');
        List<dynamic> raw = [];
        if (code == 200) {
          if (data['message'] is List) raw = data['message'] as List;
          if (data['data'] is Map && (data['data']['establecimientos'] is List)) {
            raw = data['data']['establecimientos'] as List;
          }
        }

        parsed = raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
      } else {
        _showErrorDialog('Error', res.errorMessage ?? 'No se pudieron cargar los establecimientos.');
      }

      if (mounted) {
        setState(() {
          _establecimientos = parsed;
          _loadingEstablecimientos = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _establecimientos = [];
          _loadingEstablecimientos = false;
        });
      }
      _showErrorDialog('Error', 'Error cargando establecimientos: $e');
    }
  }

  String _formatEstablecimiento(int numero, String nombre) {
    return '${numero.toString().padLeft(3, '0')} - $nombre';
  }

  void _clearFields() {
    setState(() {
      if (!_isModificacion) {
        _selectedTipoComprobante = null;
        _selectedEstablecimiento = null;
        _numeroPuntoVentaController.clear();
        _secuenciaController.clear();
      }
      _nombreComercialController.clear();
      _direccionController.clear();
      _selectedImage = null;
      _logoBase64 = null;
      _logoExtension = null;
    });
  }

  Future<void> _pickImage() async {
    final status = Platform.isIOS ? await Permission.photos.request() : await Permission.storage.request();
    if (!status.isGranted) {
      _showErrorDialog("Permisos", "Debes conceder permisos para acceder a tus imágenes.");
      return;
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      try {
        final file = File(pickedFile.path);

        // Extensión
        final fileName = pickedFile.path.split(Platform.pathSeparator).last;
        String extension = '';
        if (fileName.contains('.')) {
          extension = fileName.substring(fileName.lastIndexOf('.') + 1).toLowerCase();
        }

        const allowedExt = {'jpeg', 'jpg', 'png', 'webp', 'gif'};
        if (extension.isEmpty || !allowedExt.contains(extension)) {
          _showErrorDialog("Logo", "Formato de imagen no soportado. Use JPEG, PNG, WEBP o GIF.");
          return;
        }

        final bytes = await file.readAsBytes();
        final base64Data = base64Encode(bytes);

        const mimeTypes = {
          'jpg': 'image/jpeg',
          'jpeg': 'image/jpeg',
          'png': 'image/png',
          'webp': 'image/webp',
          'gif': 'image/gif',
        };
        final mime = mimeTypes[extension] ?? 'image/jpeg';
        final dataUri = 'data:$mime;base64,$base64Data';

        setState(() {
          _selectedImage = file;
          _logoBase64 = dataUri;
          _logoExtension = extension;
        });
      } catch (e) {
        _showErrorDialog("Error", "No se pudo procesar la imagen: $e");
      }
    }
  }

  Widget _buildLogoWidget(String? base64Logo, String? extension) {
    Widget avatar;

    Widget buildImageWidget(ImageProvider provider) {
      return Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          image: DecorationImage(image: provider, fit: BoxFit.cover),
          borderRadius: BorderRadius.circular(12),
        ),
      );
    }

    if (_selectedImage != null) {
      avatar = buildImageWidget(FileImage(_selectedImage!));
    } else if (base64Logo != null && base64Logo.isNotEmpty) {
      try {
        var clean = base64Logo;
        if (clean.contains('base64,')) clean = clean.split('base64,')[1];
        avatar = buildImageWidget(MemoryImage(base64Decode(clean)));
      } catch (_) {
        avatar = Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
          child: Icon(Icons.account_circle, size: 90, color: Colors.grey[400]),
        );
      }
    } else {
      avatar = Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
        child: Icon(Icons.account_circle, size: 90, color: Colors.grey[400]),
      );
    }

    return Center(
      child: GestureDetector(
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
                  backgroundColor: const Color(0xFFFF9600),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
                  "Error en $campo",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    mensaje,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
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
                  _isModificacion ? "¡Modificación exitosa!" : "¡Registro exitoso!",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.green[800]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(mensaje, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
                ),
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

  void _savePuntoVenta() async {
    // Validaciones
    if (_selectedTipoComprobante == null) {
      _showErrorDialog("Tipo de Comprobante", "Debe seleccionar el tipo de comprobante.");
      return;
    }
    if (_selectedEstablecimiento == null) {
      _showErrorDialog("Establecimiento", "Debe seleccionar un establecimiento.");
      return;
    }
    if (_numeroPuntoVentaController.text.trim().isEmpty) {
      _showErrorDialog("Número de punto de venta", "Debe ingresar el número de punto de venta.");
      return;
    }
    final numeroPuntoVenta = int.tryParse(_numeroPuntoVentaController.text.trim());
    if (numeroPuntoVenta == null || numeroPuntoVenta < 1 || numeroPuntoVenta > 999) {
      _showErrorDialog("Número de punto de venta", "El número debe ser un número entre 1 y 999.");
      return;
    }
    if (_secuenciaController.text.trim().isEmpty) {
      _showErrorDialog("Secuencia", "Debe ingresar la secuencia.");
      return;
    }
    final secuencia = int.tryParse(_secuenciaController.text.trim());
    if (secuencia == null || secuencia < 1 || secuencia > 999999999) {
      _showErrorDialog("Secuencia", "La secuencia debe ser un número entre 1 y 999999999.");
      return;
    }
    if (_nombreComercialController.text.trim().isEmpty) {
      _showErrorDialog("Nombre Comercial", "Debe ingresar el nombre comercial.");
      return;
    }
    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return;
    }

    if (_isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sin conexión a Internet')),
      );
      return;
    }

    // RUC
    final ruc = await SessionHelper.getRucEnsured();
    if (ruc == null || ruc.isEmpty) {
      _showErrorDialog("Sesión", "No se encontró el RUC del usuario. Inicia sesión nuevamente.");
      return;
    }

    final body = <String, dynamic>{
      "ruc": ruc,
      "id_tipo_comprobante": _selectedTipoComprobante,
      "numero_establecimiento": _selectedEstablecimiento,
      "numero_punto_venta": numeroPuntoVenta,
      "nombre_comercial": _nombreComercialController.text.trim(),
      "direccion": _direccionController.text.trim(),
      "secuencia": secuencia,
      if (_logoBase64 != null && _logoBase64!.isNotEmpty && _logoExtension != null) ...{
        "logo": _logoBase64,
        "extension_logo": _logoExtension,
      },
    };

    final endpoint = _isModificacion
        ? "${AppConfig.baseUrl}/api/movil/ActualizarPuntoVenta"
        : "${AppConfig.baseUrl}/api/movil/RegistrarPuntoVenta";

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    if (result.success) {
      _showSuccessDialog(
        _isModificacion
            ? "El punto de venta fue modificado exitosamente."
            : "El punto de venta fue registrado exitosamente.",
        () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const NuevoRegistroScreen(initialTab: 3)),
          );
        },
      );
    } else {
      _showErrorDialog(
        result.errorTitle ?? "Error",
        result.errorMessage ??
            (_isModificacion
                ? "Ocurrió un error al modificar el punto de venta."
                : "Ocurrió un error al registrar el punto de venta."),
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
            color: const Color(0xFF090452),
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
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const NuevoRegistroScreen(initialTab: 3)),
                  ),
                ),
                Text(
                  _isModificacion ? 'Modificar \n Punto de Venta' : 'Nuevo Punto de Venta',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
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

          // Banner rojo (offline)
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

          const SizedBox(height: 16),
          Expanded(
            child: _isOffline
                ? _offlineView()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildLogoWidget(_logoBase64, _logoExtension),
                        if ((_selectedImage != null && _logoExtension != null) ||
                            (_logoBase64 != null && _logoExtension != null))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _selectedImage != null
                                    ? 'Archivo: ${_selectedImage!.path.split('/').last}'
                                    : '',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),

                        // Tipo de comprobante
                        const Text(
                          'Tipo de comprobante',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452)),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _selectedTipoComprobante,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFF090452)),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          isExpanded: true,
                          items: _tiposComprobante
                              .map((tipo) => DropdownMenuItem<int>(
                                    value: tipo['id'] as int,
                                    child: Text(tipo['nombre'] as String),
                                  ))
                              .toList(),
                          onChanged: _isModificacion
                              ? null
                              : (value) {
                                  setState(() => _selectedTipoComprobante = value);
                                },
                          hint: const Text('Seleccione el tipo de comprobante'),
                        ),

                        const SizedBox(height: 16),

                        // Establecimiento
                        const Text(
                          'Establecimiento',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF090452)),
                        ),
                        const SizedBox(height: 8),
                        _loadingEstablecimientos
                            ? const CircularProgressIndicator()
                            : DropdownButtonFormField<int>(
                                value: _selectedEstablecimiento,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: Color(0xFF090452)),
                                  ),
                                  contentPadding:
                                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                                isExpanded: true,
                                items: _establecimientos.map((est) {
                                  final numero = int.tryParse(
                                          '${est['numero_establecimiento'] ?? est['numero'] ?? 0}') ??
                                      0;
                                  final nombre =
                                      (est['nombre_comercial'] ?? est['nombre'] ?? '').toString();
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
                                onChanged: _isModificacion
                                    ? null
                                    : (value) {
                                        setState(() => _selectedEstablecimiento = value);
                                      },
                                hint: const Text('Seleccione un establecimiento'),
                              ),

                        const SizedBox(height: 16),

                        _buildTextField(
                          'Número de punto de venta (3 dígitos)',
                          _numeroPuntoVentaController,
                          maxLength: 3,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          enabled: !_isModificacion,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          'Secuencia (9 dígitos)',
                          _secuenciaController,
                          maxLength: 9,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          enabled: !_isModificacion,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField('Nombre Comercial', _nombreComercialController,
                        hint: 'Ingresar el nombre comercial'
                        ),
                        const SizedBox(height: 16),
                        _buildTextField('Dirección', _direccionController,
                        hint: 'Ingresar el la dirección'
                        ),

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
                                backgroundColor: const Color(0xFFCDE3FF),
                                textColor: const Color(0xFF000D5C),
                                onPressed: _clearFields,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(
                              width: buttonWidth,
                              child: CustomButton(
                                text: 'Guardar',
                                backgroundColor: const Color(0xFFFF9600),
                                textColor: Colors.white,
                                onPressed: _savePuntoVenta,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 40),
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

  @override
  void dispose() {
    _connSub?.cancel();
    _numeroPuntoVentaController.dispose();
    _secuenciaController.dispose();
    _nombreComercialController.dispose();
    _direccionController.dispose();
    super.dispose();
  }
}
