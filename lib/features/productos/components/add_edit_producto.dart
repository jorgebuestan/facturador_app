import 'dart:math';

import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/helpers/dialog_error_success.dart';
import 'package:facturador_app/app/shared/widgets/custom_button.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AddEditProductoComponent extends StatefulWidget {
  final ProductosModel? producto;
  const AddEditProductoComponent({super.key, this.producto});

  @override
  State<AddEditProductoComponent> createState() =>
      _AddEditProductoComponentState();
}

class _AddEditProductoComponentState extends State<AddEditProductoComponent> {
  late final ProductosRepository _productosRepository;
  late final AuthBloc _authBloc;

  int _selectedTipoProducto = 2; // 1: Servicio, 2: Bienes (por defecto)
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _precioUnitarioController =
      TextEditingController();
  final TextEditingController _totalIvaController = TextEditingController();
  final TextEditingController _precioFinalController = TextEditingController();

  int? _selectedIvaId;
  final List<Map<String, dynamic>> _ivas = [
    {'id': 1, 'valor': 0.0, 'descripcion': '0%'},
    {'id': 4, 'valor': 0.15, 'descripcion': '15%'},
    {'id': 5, 'valor': 0.05, 'descripcion': '5%'},
    {'id': 8, 'valor': 0.08, 'descripcion': 'IVA Diferenciado 8%'},
  ];

  @override
  void initState() {
    super.initState();
    _productosRepository = context.read<ProductosRepository>();
    _authBloc = context.read<AuthBloc>();
    _precioUnitarioController.addListener(_calcularTotales);

    if (widget.producto != null) {
      _selectedTipoProducto = widget.producto!.idTipoProducto;
      _nombreController.text = widget.producto!.descripcion;
      _codigoController.text = widget.producto!.codigo;
      _precioUnitarioController.text = widget.producto!.precio.toStringAsFixed(
        2,
      );
      _selectedIvaId = (widget.producto!.idCantidadIva);
      _totalIvaController.text = widget.producto!.totalIva.toString();
      _precioFinalController.text = widget.producto!.precioTotal.toString();
    }
  }

  @override
  void dispose() {
    _precioUnitarioController.removeListener(_calcularTotales);
    _nombreController.dispose();
    _codigoController.dispose();
    _precioUnitarioController.dispose();
    _totalIvaController.dispose();
    _precioFinalController.dispose();
    super.dispose();
  }

  double redondearPHP(double valor) {
    return (valor * 100).round() / 100;
  }

  roundDouble(double value, int places) {
    final mod = pow(10.0, places);
    return ((value * mod).round().toDouble() / mod);
  }

  void _calcularTotales() {
    if (_precioUnitarioController.text.isEmpty || _selectedIvaId == null) {
      setState(() {
        _totalIvaController.text = '';
        _precioFinalController.text = '';
      });
      return;
    }

    try {
      final precioUnitario = double.parse(_precioUnitarioController.text);
      final iva =
          _ivas.firstWhere((iva) => iva['id'] == _selectedIvaId)['valor'];
      final totalIva = precioUnitario * iva;
      final totalIvaRedondeado = redondearPHP(totalIva);
      final precioFinal = precioUnitario + totalIvaRedondeado;

      setState(() {
        _totalIvaController.text = totalIvaRedondeado.toString();
        _precioFinalController.text = precioFinal.toStringAsFixed(2);
      });
    } catch (e) {
      setState(() {
        _totalIvaController.text = '';
        _precioFinalController.text = '';
      });
    }
  }

  bool _validarDatos() {
    if (_nombreController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Nombre del producto",
        "Debe ingresar el nombre del producto.",
      );
      return false;
    }
    if (_codigoController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Código del producto",
        "Debe ingresar el código del producto.",
      );
      return false;
    }
    if (_precioUnitarioController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Precio unitario",
        "Debe ingresar el precio unitario.",
      );
      return false;
    }
    double? precioUnitario = double.tryParse(
      _precioUnitarioController.text.trim(),
    );
    if (precioUnitario == null || precioUnitario < 0) {
      showErrorDialog(
        context,
        "Precio unitario",
        "El precio debe ser un número válido y positivo.",
      );
      return false;
    }
    precioUnitario = double.parse(precioUnitario.toStringAsFixed(2));

    if (_selectedIvaId == null) {
      showErrorDialog(context, "IVA", "Debe seleccionar un porcentaje de IVA.");
      return false;
    }
    double? totalIva = double.tryParse(_totalIvaController.text);
    double? precioFinal = double.tryParse(_precioFinalController.text);
    if (totalIva == null || precioFinal == null) {
      showErrorDialog(
        context,
        "Cálculo de IVA/Precio Final",
        "No se pudo calcular el IVA o el precio final.",
      );
      return false;
    }
    return true;
  }

  Map<String, dynamic> _generarDataEnvio() {
    final authState = _authBloc.state;
    final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';

    double? totalIva = double.tryParse(_totalIvaController.text);
    double? precioFinal = double.tryParse(_precioFinalController.text);
    double? precioUnitario = double.tryParse(
      _precioUnitarioController.text.trim(),
    );
    totalIva = double.parse(totalIva!.toStringAsFixed(2));
    precioFinal = double.parse(precioFinal!.toStringAsFixed(2));
    precioUnitario = double.parse(precioUnitario!.toStringAsFixed(2));

    Map<String, dynamic> body = {
      "ruc": ruc,
      "id_tipo_producto": _selectedTipoProducto,
      "nombre_producto": _nombreController.text.trim(),
      "codigo_producto": _codigoController.text.trim(),
      "precio_unitario": precioUnitario,
      "id_cantidad_iva": _selectedIvaId,
      "total_iva": totalIva,
      "aplica_ice": false,
      "precio_total": precioFinal,
      "estado": true,
    };

    return body;
  }

  void _guardarProducto() async {
    if (!_validarDatos()) return;

    final body = _generarDataEnvio();
    try {
      if (widget.producto == null) {
        final resp = await _productosRepository.registrarProducto(data: body);
        if (!resp) {
          showErrorDialog(
            context,
            "Guardar Producto",
            "No se pudo agregar el producto. Intente nuevamente.",
          );
          return;
        }
        showSuccessDialog(context, "Producto agregado exitosamente.", () {
          context.pop(true);
        }, true);
      } else {
        final resp = await _productosRepository.actualizarInformacionProducto(
          data: body,
        );

        if (!resp) {
          showErrorDialog(
            context,
            "Guardar Producto",
            "No se pudo modificar el producto. Intente nuevamente.",
          );
          return;
        }

        showSuccessDialog(context, "Producto modificado exitosamente.", () {
          context.pop(true); // Cerrar la pantalla actual
        }, true);
      }
      // Navigator.pop(context); // Cerrar la pantalla actual
    } catch (e) {
      showErrorDialog(context, "Guardar", e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.producto != null ? 'Editar Producto' : 'Agregar Producto',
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
                    // Título "Datos del producto"
                    Text(
                      'Datos del producto',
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

                    // Botones de tipo de producto
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: CustomButton(
                              text: 'Bienes',
                              isBold: true,
                              backgroundColor:
                                  _selectedTipoProducto == 2
                                      ? Color(0xFFFF9600)
                                      : Color(0xFFCDE3FF),
                              textColor:
                                  _selectedTipoProducto == 2
                                      ? Colors.white
                                      : Color(0xFFFF9600),
                              onPressed: () {
                                setState(() {
                                  _selectedTipoProducto = 2;
                                });
                              },
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: CustomButton(
                              text: 'Servicio',
                              isBold: true,
                              backgroundColor:
                                  _selectedTipoProducto == 1
                                      ? Color(0xFFFF9600)
                                      : Color(0xFFCDE3FF),
                              textColor:
                                  _selectedTipoProducto == 1
                                      ? Colors.white
                                      : Color(0xFF000D5C),
                              onPressed: () {
                                setState(() {
                                  _selectedTipoProducto = 1;
                                });
                              },
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),

                    // Nombre del producto
                    _buildTextField('Nombre del producto', _nombreController),
                    SizedBox(height: 16),

                    // Código del producto
                    _buildTextField('Código del producto', _codigoController),
                    SizedBox(height: 16),

                    // Precio unitario
                    _buildTextField(
                      'Precio de venta unitario (sin IVA)',
                      _precioUnitarioController,
                      maxLength: 15,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Porcentaje de IVA
                    Text(
                      'Porcentaje del IVA (%)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF090452),
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _selectedIvaId,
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
                      items:
                          _ivas.map((iva) {
                            return DropdownMenuItem<int>(
                              value: iva['id'],
                              child: Text(iva['descripcion']),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedIvaId = value;
                          _calcularTotales();
                        });
                      },
                      hint: Text('Seleccione el porcentaje de IVA'),
                    ),
                    SizedBox(height: 16),

                    // Total IVA (calculado)
                    _buildTextField(
                      'Total IVA',
                      _totalIvaController,
                      enabled: false,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 16),

                    // Precio final (calculado)
                    _buildTextField(
                      'Precio final (PVP)',
                      _precioFinalController,
                      enabled: false,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 32),

                    // Botones (al final del body)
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
                  _guardarProducto();
                },
                title:
                    widget.producto == null
                        ? 'Agregar Producto'
                        : 'Actualizar Producto',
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
            filled: !enabled,
            fillColor: Colors.grey[200],
          ),
        ),
      ],
    );
  }
}
