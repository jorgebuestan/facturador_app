import 'package:facturador_app/app/shared/widgets/custom_text_field_widget.dart';
import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EditarProductoFacturaComponent extends StatefulWidget {
  final DetalleFacturaItems item;
  const EditarProductoFacturaComponent({super.key, required this.item});

  @override
  State<StatefulWidget> createState() => _EditarProductoFacturaComponentState();
}

class _EditarProductoFacturaComponentState
    extends State<EditarProductoFacturaComponent> {
  late final TextEditingController _observacionController;
  late final TextEditingController _precioUnitarioController;
  late final TextEditingController _descuentoController;
  late final TextEditingController _cantidadController;

  @override
  void initState() {
    super.initState();
    _observacionController = TextEditingController(
      text: widget.item.descripcionAdicional ?? '',
    );
    _precioUnitarioController = TextEditingController(
      text: widget.item.precioUnitario.toStringAsFixed(2),
    );
    _descuentoController = TextEditingController(
      text: widget.item.descuento?.toStringAsFixed(2) ?? '0.00',
    );
    _cantidadController = TextEditingController(
      text: widget.item.cantidad.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _observacionController.dispose();
    _precioUnitarioController.dispose();
    _descuentoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // El widget ahora devuelve un Padding con una Columna, que es el contenido del BottomSheet.
    // El padding inferior se ajusta al teclado para que no oculte los campos.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize:
            MainAxisSize
                .min, // Esencial para que el BottomSheet se ajuste al contenido
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Opcional: Un "handle" visual para el bottom sheet
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Título de la sección
          Text(
            'Editar: ${widget.item.producto.descripcion}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          // Formulario
          CustomTextFormFieldWidget(
            labelText: 'Cantidad',
            textInputType: TextInputType.number,
            controller: _cantidadController,
          ),
          const SizedBox(height: 16),
          CustomTextFormFieldWidget(
            labelText: 'Precio Unitario',
            textInputType: TextInputType.number,
            controller: _precioUnitarioController,
          ),
          const SizedBox(height: 16),
          CustomTextFormFieldWidget(
            labelText: 'Descuento',
            textInputType: TextInputType.number,
            controller: _descuentoController,
          ),
          const SizedBox(height: 16),
          CustomTextFormFieldWidget(
            labelText: 'Observación',
            hintText: 'Ingrese una observación adicional',
            textInputType: TextInputType.multiline,
            maxLines: 3,
            controller: _observacionController,
          ),
          const SizedBox(height: 24),

          // Botones de acción
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final actualizado = widget.item.copyWith(
                    descripcionAdicional: _observacionController.text,
                    precioUnitario:
                        double.tryParse(_precioUnitarioController.text) ?? 0.0,
                    descuento:
                        double.tryParse(_descuentoController.text) ?? 0.0,
                    cantidad: double.tryParse(_cantidadController.text) ?? 1.0,
                  );

                  context.read<FacturaBloc>().add(
                    ActualizarProducto(actItem: actualizado),
                  );
                  Navigator.of(context).pop();
                },
                child: const Text('Guardar Cambios'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
