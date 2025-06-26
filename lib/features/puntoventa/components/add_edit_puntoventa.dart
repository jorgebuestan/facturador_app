import 'dart:convert';
import 'dart:io';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/helpers/dialog_error_success.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/controller/repositories/establecimiento_repository.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AddEditPuntoVentaComponent extends StatefulWidget {
  final PuntosVentasModel? puntoVenta;
  const AddEditPuntoVentaComponent({super.key, this.puntoVenta});

  @override
  State<AddEditPuntoVentaComponent> createState() =>
      _AddEditPuntoVentaComponentState();
}

class _AddEditPuntoVentaComponentState
    extends State<AddEditPuntoVentaComponent> {
  late final AuthBloc _authBloc;
  late final PuntosVentasRepository _puntosVentasRepository;
  late final EstablecimientoRepository _establecimientosRepository;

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
  List<EstablecimientoModel> _establecimientos = [];

  File? _selectedImage;
  String? _logoBase64;
  String? _logoExtension;

  bool get _isModificacion => widget.puntoVenta != null;

  @override
  void initState() {
    super.initState();
    _authBloc = context.read<AuthBloc>();
    _puntosVentasRepository = context.read<PuntosVentasRepository>();
    _establecimientosRepository = context.read<EstablecimientoRepository>();

    if (_isModificacion) {
      final puntoVenta = widget.puntoVenta!;
      _selectedTipoComprobante = puntoVenta.idTipoComprobante;
      _selectedEstablecimiento = puntoVenta.numeroEstablecimiento;
      _numeroPuntoVentaController.text = puntoVenta.numeroPuntoVenta.toString();
      _secuenciaController.text = puntoVenta.secuencia.toString();
      _nombreComercialController.text = puntoVenta.nombreComercial;
      _direccionController.text = puntoVenta.direccion;
      if (puntoVenta.logo != '' && puntoVenta.extensionLogo != '') {
        _logoBase64 = puntoVenta.logo;
        _logoExtension = puntoVenta.extensionLogo;
      }
    }
    _loadEstablecimientos();
  }

  String _getRuc() {
    final authState = _authBloc.state;
    final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
    return ruc;
  }

  Future<void> _loadEstablecimientos() async {
    try {
      final ruc = _getRuc();
      final response = await _establecimientosRepository
          .obtenerEstablecimientos(ruc: ruc);
      setState(() {
        _establecimientos = response;
      });
    } catch (e) {
      showErrorDialog(
        context,
        "Cargar Establecimientos",
        "No se pudieron cargar los establecimientos: ${e.toString()}",
      );
    }
  }

  String _formatEstablecimiento(int numero, String nombre) {
    return '${numero.toString().padLeft(3, '0')} - $nombre';
  }

  Future<void> _pickImage() async {
    final status = await Permission.photos.request();
    if (!status.isGranted) {
      showErrorDialog(
        context,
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
          showErrorDialog(
            context,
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
        showErrorDialog(
          context,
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

  bool _validarDatos() {
    if (_selectedTipoComprobante == null) {
      showErrorDialog(
        context,
        "Tipo de Comprobante",
        "Debe seleccionar el tipo de comprobante.",
      );
      return false;
    }
    if (_selectedEstablecimiento == null) {
      showErrorDialog(
        context,
        "Establecimiento",
        "Debe seleccionar un establecimiento.",
      );
      return false;
    }
    if (_numeroPuntoVentaController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Número de punto de venta",
        "Debe ingresar el número de punto de venta.",
      );
      return false;
    }
    int? numeroPuntoVenta = int.tryParse(
      _numeroPuntoVentaController.text.trim(),
    );
    if (numeroPuntoVenta == null ||
        numeroPuntoVenta < 1 ||
        numeroPuntoVenta > 999) {
      showErrorDialog(
        context,
        "Número de punto de venta",
        "El número debe ser un número entre 1 y 999.",
      );
      return false;
    }
    if (_secuenciaController.text.trim().isEmpty) {
      showErrorDialog(context, "Secuencia", "Debe ingresar la secuencia.");
      return false;
    }
    int? secuencia = int.tryParse(_secuenciaController.text.trim());
    if (secuencia == null || secuencia < 1 || secuencia > 999999999) {
      showErrorDialog(
        context,
        "Secuencia",
        "La secuencia debe ser un número entre 1 y 999999999.",
      );
      return false;
    }
    if (_nombreComercialController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Nombre Comercial",
        "Debe ingresar el nombre comercial.",
      );
      return false;
    }
    if (_direccionController.text.trim().isEmpty) {
      showErrorDialog(context, "Dirección", "Debe ingresar la dirección.");
      return false;
    }
    return true;
  }

  Map<String, dynamic> _generarDataEnvio() {
    int? numeroPuntoVenta = int.tryParse(
      _numeroPuntoVentaController.text.trim(),
    );
    int? secuencia = int.tryParse(_secuenciaController.text.trim());

    Map<String, dynamic> body = {
      "ruc": _getRuc(),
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

    return body;
  }

  void _guardarPuntoVenta() async {
    if (!_validarDatos()) return;

    Map<String, dynamic> body = _generarDataEnvio();

    try {
      if (_isModificacion) {
        final resp = await _puntosVentasRepository
            .actualizarInformacionPuntoVenta(data: body);
        if (!resp) {
          showErrorDialog(
            context,
            "Actualizar Punto de Venta",
            "No se pudo actualizar el punto de venta. Intente nuevamente.",
          );
          return;
        }
        showSuccessDialog(
          context,
          "Punto de Venta Modificado Exitosamente",
          () {
            context.pop(true);
          },
          true,
        );
      } else {
        final resp = await _puntosVentasRepository.registrarPuntoVenta(
          data: body,
        );
        if (!resp) {
          showErrorDialog(
            context,
            "Guardar Punto de Venta",
            "No se pudo registrar el punto de venta. Intente nuevamente.",
          );
          return;
        }
        showSuccessDialog(context, "Punto de Venta Agregado Exitosamente", () {
          context.pop(true);
        }, true);
      }
    } catch (e) {
      showErrorDialog(context, "Guardar", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final maxPopupWidth = screenWidth * 0.8;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isModificacion ? 'Editar Punto de Venta' : 'Agregar Punto de Venta',
        ),
        backgroundColor: Color(0xFF090452),
        foregroundColor: Colors.white,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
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
                    DropdownButtonFormField<int>(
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
                            final numero = est.numeroEstablecimiento;
                            final nombre = est.nombreComercial;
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
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
              child: CustomButtonWidget(
                onPressed: () {
                  _guardarPuntoVenta();
                },
                title:
                    _isModificacion
                        ? 'Actualizar Punto de Venta'
                        : 'Agregar Punto de Venta',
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
}
