import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/models/formasPago_response.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/core/utils/validators.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:facturador_app/features/facturas/helpers/selection_bottom_sheet.dart';
import 'package:facturador_app/features/facturas/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InformacionClienteComponent extends StatefulWidget {
  const InformacionClienteComponent({super.key});

  @override
  State<InformacionClienteComponent> createState() =>
      _InformacionClienteComponentState();
}

class _InformacionClienteComponentState
    extends State<InformacionClienteComponent> {
  @override
  void initState() {
    super.initState();
    // Aquí podrías inicializar algo si es necesario
    Future.microtask(() => iniciarFlujoPasoAPaso(context));
  }

  Future<void> iniciarFlujoPasoAPaso(BuildContext context) async {
    final bloc = context.read<FacturaBloc>();
    final puntoVenta = await showSelectOptionBottomSheet<PuntosVentasModel>(
      context,
      title: 'Seleccionar Punto de Emisión',
      items: bloc.state.puntosVentas,
      titleToString:
          (puntoVenta) =>
              '${puntoVenta.numeroPuntoVenta.toString().padLeft(3, '0')} - ${puntoVenta.numeroEstablecimiento.toString().padLeft(3, '0')}',
      subTitleToString:
          (puntoVenta) =>
              '${puntoVenta.nombreComercial} - ${puntoVenta.direccion}',
    );
    if (puntoVenta != null) {
      bloc.add(SeleccionarPuntoVenta(puntoVenta));
    }
    final cliente = await showSelectOptionBottomSheet<ClienteModel>(
      context,
      title: 'Seleccionar Cliente',
      items: bloc.state.clientes,
      titleToString:
          (cliente) =>
              cliente.razonSocial != ''
                  ? cliente.razonSocial!
                  : '${cliente.nombres} ${cliente.apellidos}',
      subTitleToString:
          (cliente) => '${cliente.documento} - ${cliente.direccion}',
    );
    if (cliente != null) {
      bloc.add(SeleccionarCliente(cliente));
    }
    final formaPago = await showSelectOptionBottomSheet<FormasPagoModel>(
      context,
      title: 'Seleccionar Forma de Pago',
      items: bloc.state.formasPago,
      titleToString: (formaPago) => formaPago.descripcion,
      subTitleToString: (formaPago) => '',
    );
    if (formaPago != null) {
      bloc.add(SeleccionarFormaPago(formaPago));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<FacturaBloc>();
    return CustomContainerWidget(
      titleContainer: 'Información del Cliente',
      child: Column(
        children: [
          bloc.state.puntoVentaSeleccionado != null
              ? Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Factura No.: ${bloc.state.puntoVentaSeleccionado?.numeroPuntoVenta.toString().padLeft(3, '0')} - ${bloc.state.puntoVentaSeleccionado?.numeroEstablecimiento.toString().padLeft(3, '0')} - ${bloc.state.puntoVentaSeleccionado?.secuencia.toString().padLeft(9, '0')}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
              : const SizedBox.shrink(),

          _DetailRowSelector<PuntosVentasModel>(
            title: 'Punto de Emision',
            selectedValueSelector: (state) => state.puntoVentaSeleccionado,
            valueToString:
                (puntoVenta) =>
                    '${puntoVenta.numeroPuntoVenta.toString().padLeft(3, '0')} - ${puntoVenta.numeroEstablecimiento.toString().padLeft(3, '0')}',
            selectHint: 'Seleccionar Punto de Emisión',
            onTap: () async {
              final bloc = context.read<FacturaBloc>();
              final puntoVentaSeleccionado = await showSelectOptionBottomSheet<
                PuntosVentasModel
              >(
                context,
                title: 'Seleccionar Punto de Emisión',
                items: bloc.state.puntosVentas,
                titleToString:
                    (puntoVenta) =>
                        '${puntoVenta.numeroPuntoVenta.toString().padLeft(3, '0')} - ${puntoVenta.numeroEstablecimiento.toString().padLeft(3, '0')}',
                subTitleToString:
                    (puntoVenta) =>
                        '${puntoVenta.nombreComercial} - ${puntoVenta.direccion}',
              );
              if (puntoVentaSeleccionado != null) {
                bloc.add(SeleccionarPuntoVenta(puntoVentaSeleccionado));
              }
            },
          ),
          _DetailRowSelector<ClienteModel>(
            title: 'Cliente',
            selectedValueSelector: (state) => state.clienteSeleccionado,
            valueToString:
                (cliente) =>
                    cliente.razonSocial != ''
                        ? cliente.razonSocial!
                        : '${cliente.nombres} ${cliente.apellidos}',
            selectHint: 'Seleccionar Cliente',
            onTap: () async {
              final bloc = context.read<FacturaBloc>();
              final clienteSeleccionado =
                  await showSelectOptionBottomSheet<ClienteModel>(
                    context,
                    title: 'Seleccionar Cliente',
                    items: bloc.state.clientes,
                    titleToString:
                        (cliente) =>
                            cliente.razonSocial != ''
                                ? cliente.razonSocial!
                                : '${cliente.nombres} ${cliente.apellidos}',
                    subTitleToString:
                        (cliente) =>
                            '${cliente.documento} - ${cliente.direccion}',
                  );
              if (clienteSeleccionado != null) {
                bloc.add(SeleccionarCliente(clienteSeleccionado));
              }
            },
          ),

          _DetailRowSelector<FormasPagoModel>(
            title: 'Forma de Pago',
            selectedValueSelector: (state) => state.formaPagoSeleccionada,
            valueToString: (formaPago) => formaPago.descripcion,
            selectHint: 'Seleccionar Forma de Pago',
            onTap: () async {
              final bloc = context.read<FacturaBloc>();
              final formaPagoSeleccionada =
                  await showSelectOptionBottomSheet<FormasPagoModel>(
                    context,
                    title: 'Seleccionar Forma de Pago',
                    items: bloc.state.formasPago,
                    titleToString: (formaPago) => formaPago.descripcion,
                    subTitleToString: (formaPago) => '',
                  );
              if (formaPagoSeleccionada != null) {
                bloc.add(SeleccionarFormaPago(formaPagoSeleccionada));
              }
            },
          ),
          _DetailRowSelector<DateTime>(
            title: 'Fecha de Factura',
            selectedValueSelector: (state) => state.fechaFactura,
            valueToString: (fecha) => Validators.formatearFecha(fecha),
            selectHint: 'Seleccionar Fecha',
            onTap: () async {
              final bloc = context.read<FacturaBloc>();
              final selectedDate = await showDatePicker(
                context: context,
                initialDate: bloc.state.fechaFactura,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
                helpText: 'Selecciona la fecha de la factura',
                locale: const Locale('es', 'ES'),
              );
              if (selectedDate != null) {
                context.read<FacturaBloc>().add(
                  SeleccionarFechaFactura(selectedDate),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

/// WIDGET REUTILIZABLE PARA UNA FILA DE SELECCIÓN
/// Es genérico para poder usarlo con Clientes, Puntos de Venta, etc.
class _DetailRowSelector<T> extends StatelessWidget {
  // Titulo de la fila (Cliente, Punto de Emisión, etc.)
  final String title;
  // Selector que obtiene el valor seleccionado del estado de la factura esto
  // ocurre cuando seleccionamos en el bottom sheet
  final T? Function(FacturaState state) selectedValueSelector;
  // Función que convierte el valor seleccionado a un String para mostrar en el botón
  // Esto es útil para mostrar el nombre del cliente, el punto de venta, etc.
  final String Function(T value) valueToString;
  // Texto que se muestra en el botón cuando no hay un valor seleccionado
  final String selectHint;
  // Callback que se ejecuta al pulsar el botón para abrir el bottom sheet
  final VoidCallback onTap;

  const _DetailRowSelector({
    required this.title,
    required this.selectedValueSelector,
    required this.valueToString,
    required this.selectHint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FacturaBloc, FacturaState, T?>(
      // El selector solo observa la pieza del estado que nos interesa
      selector: selectedValueSelector,
      builder: (context, selectedValue) {
        final isSelected = selectedValue != null;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 2, // Damos más espacio al label
                child: Text(title, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3, // Damos más espacio al botón
                child: TextButton(
                  onPressed: onTap,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isSelected ? valueToString(selectedValue) : selectHint,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        color: isSelected ? Colors.black : Colors.grey.shade600,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
