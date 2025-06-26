import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/shared/helpers/dialog_error_success.dart';
import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/controller/models/actividadEco_response.dart';
import 'package:facturador_app/controller/models/cantones_response.dart';
import 'package:facturador_app/controller/models/establecimiento_response.dart';
import 'package:facturador_app/controller/models/provincias_response.dart';
import 'package:facturador_app/controller/repositories/establecimiento_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AddEditEstablecimientoComponent extends StatefulWidget {
  final EstablecimientoModel? establecimiento;
  const AddEditEstablecimientoComponent({super.key, this.establecimiento});

  @override
  State<AddEditEstablecimientoComponent> createState() =>
      _AddEditEstablecimientoComponentState();
}

class _AddEditEstablecimientoComponentState
    extends State<AddEditEstablecimientoComponent> {
  late final AuthBloc _authBloc;
  late final EstablecimientoRepository _establecimientoRepository;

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
  List<ProvinciasModel> _provincias = [];
  List<CantonesModel> _cantonesData = [];
  List<CantonesModel> _cantonProvincia = [];
  List<ActividadesEconModel> _actividadesSugeridasData = [];
  List<ActividadesEconModel> _actividadBuscada = [];

  bool get _isModificacion => widget.establecimiento != null;

  @override
  void initState() {
    super.initState();
    _authBloc = context.read<AuthBloc>();
    _establecimientoRepository = context.read<EstablecimientoRepository>();
    _inicializarPantalla();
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

  Future<void> _inicializarPantalla() async {
    // 1. Cargamos todos los datos necesarios para los dropdowns y esperamos a que terminen.
    await _cargarDatos();

    // 2. SOLO DESPUÉS de que los datos estén listos, poblamos el formulario si estamos en modo edición.
    if (widget.establecimiento != null) {
      _loadEstablecimientos(widget.establecimiento!);
    }

    // 3. Actualizamos la UI una sola vez al final.
    if (mounted) {
      setState(() {});
    }
  }

  void _loadEstablecimientos(EstablecimientoModel establecimiento) {
    _numeroController.text = establecimiento.numeroEstablecimiento.toString();
    _nombreController.text = establecimiento.nombreComercial;
    _direccionController.text = establecimiento.direccion ?? '';
    _telefono1Controller.text = establecimiento.telefono1 ?? '';
    _telefono2Controller.text = establecimiento.telefono2 ?? '';
    _emailController.text = establecimiento.email ?? '';

    _selectedProvinciaId = establecimiento.idProvincia;
    _selectedCantonId = establecimiento.idCanton;
    int? actividadId = establecimiento.idActividadEconomica;
    _selectedActividadId = actividadId.toString();

    final actividadEncontrada = _actividadesSugeridasData.firstWhere(
      (act) => act.id == actividadId,
      orElse: () => ActividadesEconModel(id: 0, codigo: '', descripcion: ''),
    );
    _actividadController.text = actividadEncontrada.descripcion;

    if (_selectedProvinciaId != null) {
      _buscarCantonesPorProvincia(_selectedProvinciaId!);
    }
  }

  String _getRuc() {
    final authState = _authBloc.state;
    final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
    return ruc;
  }

  Future<void> _cargarDatos() async {
    final responses = await Future.wait([
      _establecimientoRepository.obtenerProvincias(),
      _establecimientoRepository.obtenerCantones(),
      _establecimientoRepository.obtenerActividadEcon(ruc: _getRuc()),
    ]);

    // Asignamos los resultados a nuestras variables de estado
    _provincias = responses[0] as List<ProvinciasModel>;
    _cantonesData = responses[1] as List<CantonesModel>;
    _actividadesSugeridasData = responses[2] as List<ActividadesEconModel>;
  }

  void _buscarCantonesPorProvincia(int provinciaId) {
    try {
      setState(() {
        _cantonProvincia = [];
      });
      final cantones =
          _cantonesData
              .where((canton) => canton.idProvincia == provinciaId)
              .toList();

      if (mounted) {
        setState(() {
          _cantonProvincia = cantones;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cantonProvincia = [];
        });
      }
    }
  }

  void _buscarActividadEconomica(String query) {
    final actividades =
        _actividadesSugeridasData
            .where(
              (actividad) => actividad.descripcion.toLowerCase().contains(
                query.toLowerCase(),
              ),
            )
            .toList();
    setState(() {
      _actividadBuscada = actividades;
    });
  }

  bool _validarDatos() {
    if (_numeroController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Número",
        "Debe ingresar el número del establecimiento.",
      );
      return false;
    }
    int? numeroEstablecimiento = int.tryParse(_numeroController.text.trim());
    if (numeroEstablecimiento == null ||
        numeroEstablecimiento < 1 ||
        numeroEstablecimiento > 999) {
      showErrorDialog(
        context,
        "Número",
        "El número de establecimiento debe ser un número entre 1 y 999.",
      );
      return false;
    }
    if (_nombreController.text.trim().isEmpty) {
      showErrorDialog(
        context,
        "Nombre Comercial",
        "Debe ingresar el nombre comercial.",
      );
      return false;
    }
    if (_selectedActividadId == null) {
      showErrorDialog(
        context,
        "Actividad Económica",
        "Debe seleccionar una actividad económica de la lista.",
      );
      return false;
    }
    if (_selectedProvinciaId == null) {
      showErrorDialog(context, "Provincia", "Debe seleccionar una provincia.");
      return false;
    }
    if (_selectedCantonId == null) {
      showErrorDialog(context, "Cantón", "Debe seleccionar un cantón.");
      return false;
    }
    if (_direccionController.text.trim().isEmpty) {
      showErrorDialog(context, "Dirección", "Debe ingresar la dirección.");
      return false;
    }
    String telefono1 = _telefono1Controller.text.trim();
    if (telefono1.isEmpty) {
      showErrorDialog(
        context,
        "Teléfono 1",
        "Debe ingresar el teléfono principal.",
      );
      return false;
    }
    if (telefono1.length != 10 || !RegExp(r'^\d{10}$').hasMatch(telefono1)) {
      showErrorDialog(
        context,
        "Teléfono 1",
        "El teléfono debe tener exactamente 10 dígitos numéricos.",
      );
      return false;
    }
    String email = _emailController.text.trim();
    if (email.isEmpty) {
      showErrorDialog(context, "Email", "Debe ingresar el correo electrónico.");
      return false;
    }
    if (!RegExp(r"^[\w\.-]+@[\w\.-]+\.\w{2,}$").hasMatch(email)) {
      showErrorDialog(
        context,
        "Email",
        "El correo electrónico ingresado no es válido.",
      );
      return false;
    }
    String telefono2 = _telefono2Controller.text.trim();
    if (telefono2.isNotEmpty) {
      if (telefono2.length != 10 || !RegExp(r'^\d{10}$').hasMatch(telefono2)) {
        showErrorDialog(
          context,
          "Teléfono 2",
          "El teléfono 2 debe tener exactamente 10 dígitos numéricos o dejarse vacío.",
        );
        return false;
      }
    }
    return true;
  }

  Map<String, dynamic> _generarDataEnvio() {
    int? numeroEstablecimiento = int.tryParse(_numeroController.text.trim());
    String telefono1 = _telefono1Controller.text.trim();
    String email = _emailController.text.trim();
    String telefono2 = _telefono2Controller.text.trim();

    Map<String, dynamic> body = {
      "ruc": _getRuc(),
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
      body["telefono2"] = telefono2;
    }
    return body;
  }

  void _guardarEstablecimiento() async {
    if (!_validarDatos()) return;

    Map<String, dynamic> body = _generarDataEnvio();
    try {
      if (_isModificacion) {
        final resp = await _establecimientoRepository.actualizarEstablecimiento(
          establecimiento: body,
        );
        if (!resp) {
          showErrorDialog(
            context,
            "Error",
            "Ocurrió un error al modificar el establecimiento.",
          );
          return;
        }
        showSuccessDialog(
          context,
          "Establecimiento Modificado Exitosamente",
          () {
            context.pop(true);
          },
          true,
        );
      } else {
        final resp = await _establecimientoRepository.crearEstablecimiento(
          establecimiento: body,
        );
        if (!resp) {
          showErrorDialog(
            context,
            "Error",
            "Ocurrió un error al registrar el establecimiento.",
          );
          return;
        }
        showSuccessDialog(context, "Establecimiento Creado Exitosamente", () {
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
          _isModificacion
              ? 'Modificar Establecimiento'
              : 'Registrar Establecimiento',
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
                        hintText:
                            'Buscar por descripción (mínimo 3 caracteres)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Color(0xFF090452)),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onChanged: _buscarActividadEconomica,
                    ),
                    if (_actividadBuscada.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Container(
                        constraints: BoxConstraints(maxHeight: 200),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _actividadBuscada.length,
                          itemBuilder: (context, index) {
                            final actividad = _actividadBuscada[index];
                            return ListTile(
                              title: Text(
                                actividad.descripcion,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(actividad.codigo),
                              onTap: () {
                                setState(() {
                                  _selectedActividadId =
                                      actividad.id.toString();
                                  _actividadController.text =
                                      actividad.descripcion;
                                  _actividadBuscada = [];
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
                    DropdownButtonFormField<int>(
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
                              value: provincia.id,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth: maxPopupWidth,
                                ),
                                child: Text(
                                  provincia.nombre,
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
                        _buscarCantonesPorProvincia(value!);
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
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
              child: CustomButtonWidget(
                onPressed: () {
                  _guardarEstablecimiento();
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
        _cantonProvincia.isEmpty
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
                  _cantonProvincia.map((canton) {
                    return DropdownMenuItem<int>(
                      value: canton.id,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.8,
                        ),
                        child: Text(
                          canton.nombre,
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
}
