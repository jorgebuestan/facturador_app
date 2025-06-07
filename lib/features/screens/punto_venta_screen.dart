import 'package:flutter/material.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:facturador_app/features/helpers/DatabaseHelper.dart';
import 'package:facturador_app/features/helpers/api_helper.dart';
import 'package:facturador_app/app/constant/config.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'dart:io';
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
  final TextEditingController _numeroPuntoVentaController =
      TextEditingController();
  final TextEditingController _secuenciaController = TextEditingController();
  final TextEditingController _nombreComercialController =
      TextEditingController();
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

  // Imagen
  File? _selectedImage;
  String? _logoBase64;
  String? _logoExtension;

  bool get _isModificacion => widget.puntoVenta != null;

  @override
  void initState() {
    super.initState();
    _loadEstablecimientos();
    if (_isModificacion) {
      final pv = widget.puntoVenta!;
      _selectedTipoComprobante = pv['id_tipo_comprobante'];
      _selectedEstablecimiento = pv['numero_establecimiento'];
      _numeroPuntoVentaController.text =
          (pv['numero_punto_venta'] ?? '').toString();
      _secuenciaController.text = (pv['secuencia'] ?? '').toString();
      _nombreComercialController.text = pv['nombre_comercial'] ?? '';
      _direccionController.text = pv['direccion'] ?? '';
      if (pv['logo'] != null && pv['extension_logo'] != null) {
        _logoBase64 = pv['logo'];
        _logoExtension = pv['extension_logo'];
      }
    }
  }

  Future<void> _loadEstablecimientos() async {
    final db = await DatabaseHelper.database;
    final results = await db.query(
      'establecimientos',
      orderBy: 'numero_establecimiento ASC',
    );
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

  Future<Map<String, dynamic>> _getAuth() async {
    final db = await DatabaseHelper.database;
    final auth = await db.query('auth', limit: 1);
    return auth.first;
  }

  Future<void> _pickImage() async {
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      _showErrorDialog(
        "Permisos",
        "Debes conceder permisos para acceder a tus imágenes.",
      );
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

        // Obtener extensión
        String fileName = pickedFile.path.split(Platform.pathSeparator).last;
        String extension = '';
        if (fileName.contains('.')) {
          extension =
              fileName.substring(fileName.lastIndexOf('.') + 1).toLowerCase();
        }

        // Validar extensión
        const allowedExt = {'jpeg', 'jpg', 'png', 'webp', 'gif'};
        if (extension.isEmpty || !allowedExt.contains(extension)) {
          _showErrorDialog(
            "Logo",
            "Formato de imagen no soportado. Use JPEG, PNG, WEBP o GIF.",
          );
          return;
        }

        // Leer imagen
        final bytes = await file.readAsBytes();
        String base64Data = base64Encode(bytes);

        // Determinar MIME type
        final mimeTypes = {
          'jpg': 'image/jpeg',
          'jpeg': 'image/jpeg',
          'png': 'image/png',
          'webp': 'image/webp',
          'gif': 'image/gif',
        };

        String mime = mimeTypes[extension] ?? 'image/jpeg';
        String dataUri = 'data:$mime;base64,$base64Data';

        setState(() {
          _selectedImage = file;
          _logoBase64 = dataUri;
          _logoExtension = extension;
        });
      } catch (e) {
        _showErrorDialog(
          "Error",
          "No se pudo procesar la imagen: ${e.toString()}",
        );
      }
    }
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
                  backgroundColor: Color(0xFFFF9600),
                  child: Icon(Icons.camera_alt, color: Colors.white, size: 18),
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
                      _isModificacion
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
                          Navigator.pop(ctx);
                          onAccept();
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

  void _savePuntoVenta() async {
    // Validaciones
    if (_selectedTipoComprobante == null) {
      _showErrorDialog(
        "Tipo de Comprobante",
        "Debe seleccionar el tipo de comprobante.",
      );
      return;
    }
    if (_selectedEstablecimiento == null) {
      _showErrorDialog(
        "Establecimiento",
        "Debe seleccionar un establecimiento.",
      );
      return;
    }
    if (_numeroPuntoVentaController.text.trim().isEmpty) {
      _showErrorDialog(
        "Número de punto de venta",
        "Debe ingresar el número de punto de venta.",
      );
      return;
    }
    int? numeroPuntoVenta = int.tryParse(
      _numeroPuntoVentaController.text.trim(),
    );
    if (numeroPuntoVenta == null ||
        numeroPuntoVenta < 1 ||
        numeroPuntoVenta > 999) {
      _showErrorDialog(
        "Número de punto de venta",
        "El número debe ser un número entre 1 y 999.",
      );
      return;
    }
    if (_secuenciaController.text.trim().isEmpty) {
      _showErrorDialog("Secuencia", "Debe ingresar la secuencia.");
      return;
    }
    int? secuencia = int.tryParse(_secuenciaController.text.trim());
    if (secuencia == null || secuencia < 1 || secuencia > 999999999) {
      _showErrorDialog(
        "Secuencia",
        "La secuencia debe ser un número entre 1 y 999999999.",
      );
      return;
    }
    if (_nombreComercialController.text.trim().isEmpty) {
      _showErrorDialog(
        "Nombre Comercial",
        "Debe ingresar el nombre comercial.",
      );
      return;
    }
    if (_direccionController.text.trim().isEmpty) {
      _showErrorDialog("Dirección", "Debe ingresar la dirección.");
      return;
    }

    // Obtener ruc del usuario autenticado
    final auth = await _getAuth();
    final ruc = auth['ruc'];

    Map<String, dynamic> body = {
      "ruc": ruc,
      "id_tipo_comprobante": _selectedTipoComprobante,
      "numero_establecimiento": _selectedEstablecimiento,
      "numero_punto_venta": numeroPuntoVenta,
      "nombre_comercial": _nombreComercialController.text.trim(),
      "direccion": _direccionController.text.trim(),
    };

    if (_logoBase64 != null &&
        _logoBase64!.isNotEmpty &&
        _logoExtension != null) {
      body["logo"] = _logoBase64;
      body["extension_logo"] = _logoExtension;
    }
    if (_secuenciaController.text.trim().isNotEmpty) {
      body["secuencia"] = secuencia;
    }

    final endpoint =
        _isModificacion
            ? "${ApiConstants.baseUrl}/api/movil/ActualizarPuntoVenta"
            : "${ApiConstants.baseUrl}/api/movil/RegistrarPuntoVenta";

    final result = await ApiHelper.post(
      context,
      endpoint,
      body: jsonEncode(body),
    );

    if (result.success) {
      final db = await DatabaseHelper.database;
      Map<String, dynamic> puntoVentaSqlite = {
        "id_tipo_comprobante": _selectedTipoComprobante,
        "numero_establecimiento": _selectedEstablecimiento,
        "numero_punto_venta": numeroPuntoVenta,
        "nombre_comercial": _nombreComercialController.text.trim(),
        "direccion": _direccionController.text.trim(),
        "secuencia": secuencia,
      };
      // Añade logo y extension_logo si hay imagen
      if (_logoBase64 != null &&
          _logoBase64!.isNotEmpty &&
          _logoExtension != null) {
        puntoVentaSqlite["logo"] = _logoBase64;
        puntoVentaSqlite["extension_logo"] = _logoExtension;
      }

      if (_isModificacion) {
        await db.update(
          'puntos_venta',
          puntoVentaSqlite,
          where:
              'numero_punto_venta = ? AND numero_establecimiento = ? AND id_tipo_comprobante = ?',
          whereArgs: [
            numeroPuntoVenta,
            _selectedEstablecimiento,
            _selectedTipoComprobante,
          ],
        );
      } else {
        await db.insert(
          'puntos_venta',
          puntoVentaSqlite,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      _showSuccessDialog(
        _isModificacion
            ? "El punto de venta fue modificado exitosamente."
            : "El punto de venta fue registrado exitosamente.",
        () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => NuevoRegistroScreen(initialTab: 3),
            ),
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
                          builder: (_) => NuevoRegistroScreen(initialTab: 3),
                        ),
                      ),
                ),
                Text(
                  _isModificacion
                      ? 'Modificar \n Punto de Venta'
                      : 'Nuevo Punto de Venta',
                  textAlign: TextAlign.center,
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
          SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Logo (centrado y grande)
                  _buildLogoWidget(_logoBase64, _logoExtension),
                  if ((_selectedImage != null && _logoExtension != null) ||
                      (_logoBase64 != null && _logoExtension != null))
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _selectedImage != null
                              ? 'Archivo: ${_selectedImage!.path.split('/').last}'
                              : '',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 24),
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
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    isExpanded: true,
                    items:
                        _tiposComprobante.map((tipo) {
                          return DropdownMenuItem<int>(
                            value: tipo['id'],
                            child: Text(tipo['nombre']),
                          );
                        }).toList(),
                    onChanged:
                        _isModificacion
                            ? null
                            : (value) {
                              setState(() {
                                _selectedTipoComprobante = value;
                              });
                            },
                    hint: Text('Seleccione el tipo de comprobante'),
                  ),
                  SizedBox(height: 16),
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
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        isExpanded: true,
                        items:
                            _establecimientos.map((est) {
                              final numero =
                                  est['numero_establecimiento'] as int;
                              final nombre = est['nombre_comercial'] as String;
                              return DropdownMenuItem<int>(
                                value: numero,
                                child: Container(
                                  constraints: BoxConstraints(
                                    maxWidth: maxPopupWidth,
                                  ),
                                  child: Text(
                                    _formatEstablecimiento(numero, nombre),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              );
                            }).toList(),
                        onChanged:
                            _isModificacion
                                ? null
                                : (value) {
                                  setState(() {
                                    _selectedEstablecimiento = value;
                                  });
                                },
                        hint: Text('Seleccione un establecimiento'),
                      ),
                  SizedBox(height: 16),
                  _buildTextField(
                    'Número de punto de venta (3 dígitos)',
                    _numeroPuntoVentaController,
                    maxLength: 3,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    enabled: !_isModificacion,
                  ),
                  SizedBox(height: 16),
                  _buildTextField(
                    'Secuencia (9 dígitos)',
                    _secuenciaController,
                    maxLength: 9,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    enabled: !_isModificacion,
                  ),
                  SizedBox(height: 16),
                  _buildTextField(
                    'Nombre Comercial',
                    _nombreComercialController,
                  ),
                  SizedBox(height: 16),
                  _buildTextField('Dirección', _direccionController),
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
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _numeroPuntoVentaController.dispose();
    _secuenciaController.dispose();
    _nombreComercialController.dispose();
    _direccionController.dispose();
    super.dispose();
  }
}
