import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/app/constant/iva_option.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/models/detalle_factura.dart';
import 'package:facturador_app/controller/models/formasPago_response.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';
import 'package:facturador_app/controller/repositories/cliente_repository.dart';
import 'package:facturador_app/controller/repositories/factura_repository.dart';
import 'package:facturador_app/controller/repositories/formaPago_repository.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';
import 'package:facturador_app/controller/repositories/puntosVentas_repository.dart';
import 'package:logger/logger.dart';

part 'factura_event.dart';
part 'factura_state.dart';

class FacturaBloc extends Bloc<FacturaEvent, FacturaState> {
  final ClienteRepository _clienteRepository;
  final PuntosVentasRepository _puntosventasRepository;
  final ProductosRepository _productosRepository;
  final FormasPagoRepository _formasPagoRepository;
  final FacturaRepository _facturaRepository;
  final AuthBloc _authBloc;

  FacturaBloc({
    required ClienteRepository clienteRepository,
    required PuntosVentasRepository puntosventasRepository,
    required ProductosRepository productosRepository,
    required FormasPagoRepository formasPagoRepository,
    required FacturaRepository facturaRepository,
    required AuthBloc authBloc,
  }) : _clienteRepository = clienteRepository,
       _puntosventasRepository = puntosventasRepository,
       _productosRepository = productosRepository,
       _formasPagoRepository = formasPagoRepository,
       _authBloc = authBloc,
       _facturaRepository = facturaRepository,
       super(const FacturaState()) {
    // Cargar datos iniciales al iniciar el bloc
    on<CargaDatosFactura>(_onCargarDatosFactura);

    // Eventos de selección

    on<SeleccionarCliente>(
      (event, emit) => emit(
        state.copyWith(
          clienteSeleccionado: event.cliente,
          status: FacturaStatus.loaded,
        ),
      ),
    );
    on<SeleccionarPuntoVenta>(
      (event, emit) => emit(
        state.copyWith(
          puntoVentaSeleccionado: event.puntoVenta,
          status: FacturaStatus.loaded,
        ),
      ),
    );
    on<SeleccionarFormaPago>(
      (event, emit) => emit(
        state.copyWith(
          formaPagoSeleccionada: event.formaPago,
          status: FacturaStatus.loaded,
        ),
      ),
    );
    on<SeleccionarFechaFactura>(
      (event, emit) => emit(
        state.copyWith(fechaFactura: event.fecha, status: FacturaStatus.loaded),
      ),
    );
    on<ObservacionFactura>(
      (event, emit) => emit(
        state.copyWith(
          observacion: event.observacion,
          status: FacturaStatus.loaded,
        ),
      ),
    );
    on<ReiniciarFactura>(
      (event, emit) => emit(
        (FacturaState(
          status: FacturaStatus.loaded,
          clientes: state.clientes,
          formasPago: state.formasPago,
          productos: state.productos,
          puntosVentas: state.puntosVentas,
        )),
      ),
    );

    on<GuardarFactura>(_onGuardarFactura);
    on<AgregarProducto>(_onAgregarProducto);
    on<EliminarProducto>(_onEliminarProducto);
    on<ActualizarProducto>(_onEditarItemProducto);
    // Eventos del carrito
    on<IncrementarCantidad>(_onIncrementarCantidad);
    on<DecrementarCantidad>(_onDecrementarCantidad);
  }

  final List<IvaOption> _ivaOption = IvaData.options;

  Future<void> _onCargarDatosFactura(
    CargaDatosFactura event,
    Emitter<FacturaState> emit,
  ) async {
    try {
      emit(state.copyWith(status: FacturaStatus.initial));

      final authState = _authBloc.state;

      if (authState is AuthAuthenticated) {
        final ruc = authState.user.user.ruc;
        if (ruc.isEmpty) {
          emit(
            state.copyWith(
              status: FacturaStatus.error,
              errorMessage: 'RUC no disponible',
            ),
          );
          return;
        }
        final results = await Future.wait([
          _clienteRepository.obtenerTodosClientes(ruc: ruc.toString()),
          _puntosventasRepository.obtenerTodosPuntosVentas(ruc: ruc.toString()),
          _productosRepository.obtenerTodosProductos(ruc: ruc.toString()),
          _formasPagoRepository.obtenerTodasFormasPago(),
        ]);
        emit(
          state.copyWith(
            status: FacturaStatus.loaded,
            clientes: results[0] as List<ClienteModel>,
            puntosVentas: results[1] as List<PuntosVentasModel>,
            productos: results[2] as List<ProductosModel>,
            formasPago: results[3] as List<FormasPagoModel>,
            fechaFactura: DateTime.now(),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(status: FacturaStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onGuardarFactura(
    GuardarFactura event,
    Emitter<FacturaState> emit,
  ) async {
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';

      if (ruc.isEmpty) {
        emit(
          state.copyWith(
            status: FacturaStatus.error,
            errorMessage: 'RUC no disponible',
          ),
        );
        return;
      }
      if (state.clienteSeleccionado == null ||
          state.puntoVentaSeleccionado == null ||
          state.formaPagoSeleccionada == null ||
          state.fechaFactura == null ||
          state.detalleFacturaItems.isEmpty) {
        emit(
          state.copyWith(
            status: FacturaStatus.validation,
            errorMessage: 'Por favor, complete todos los campos requeridos.',
          ),
        );
        return;
      }

      emit(state.copyWith(status: FacturaStatus.saving));

      // await Future.delayed(const Duration(seconds: 3));

      // if (1 == 1) {
      //   emit(state.copyWith(status: FacturaStatus.success));
      //   return;
      // }

      final Map<String, dynamic> facturaData = {
        'ruc': ruc,
        'documento_cliente': state.clienteSeleccionado?.documento,
        'numero_establecimiento': state
            .puntoVentaSeleccionado
            ?.numeroEstablecimiento
            .toString()
            .padLeft(3, '0'),
        'numero_punto_venta': state.puntoVentaSeleccionado?.numeroPuntoVenta
            .toString()
            .padLeft(3, '0'),
        'numero_secuencial': null,
        'fecha_emision': state.fechaFactura?.toIso8601String().substring(0, 10),
        'id_forma_pago': state.formaPagoSeleccionada?.id,
        'observaciones': state.observacion ?? '',
        'productos': jsonEncode(
          state.detalleFacturaItems.map((item) {
            return {
              'id': item.producto.id,
              'cantidad': item.cantidad,
              'precio': item.precioUnitario,
              'total_iva': item.ivaOption.valor,
              'precio_total': item.totalConIva,
              'descuento': item.descuento,
              'id_cantidad_iva': item.producto.idCantidadIva,
            };
          }).toList(),
        ),
      };

      final response = await _facturaRepository.registrarFactura(
        facturaData: facturaData,
      );

      if (!response) {
        emit(
          state.copyWith(
            status: FacturaStatus.error,
            errorMessage: 'Error al registrar la factura',
          ),
        );
        return;
      }

      emit(state.copyWith(status: FacturaStatus.success));
    } catch (e) {
      emit(
        state.copyWith(status: FacturaStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onAgregarProducto(
    AgregarProducto event,
    Emitter<FacturaState> emit,
  ) async {
    try {
      // Verificar si ya existe el producto en la lista de items
      final existeItemLista = state.detalleFacturaItems.indexWhere(
        (item) => item.producto.id == event.producto.id,
      );

      // Si el producto ya existe en la lista, incrementar la cantidad
      // Si no, crear un nuevo item y agregarlo a la lista
      if (existeItemLista != -1) {
        add(IncrementarCantidad(state.detalleFacturaItems[existeItemLista]));
      } else {
        // Crear un nuevo item de detalle de factura buscando el producto en el listado general
        final producto = state.productos.firstWhere(
          (prod) => prod.id == event.producto.id,
        );
        // Buscar la opción de IVA correspondiente al producto
        final ivaOption = _ivaOption.firstWhere(
          (option) => option.id == producto.idCantidadIva,
          orElse: () => _ivaOption.first,
        );

        // Crear un nuevo item de detalle de factura
        final nuevoItem = DetalleFacturaItems(
          producto: producto,
          ivaOption: ivaOption,
          precioUnitario: producto.precio,
          cantidad: 1,
          descuento: 0.0,
        );

        // Agregar el nuevo item a la lista de detalle de factura
        final nuevaLista = List<DetalleFacturaItems>.from(
          state.detalleFacturaItems,
        )..add(nuevoItem);
        emit(
          state.copyWith(
            detalleFacturaItems: nuevaLista,
            status: FacturaStatus.loaded,
          ),
        );
      }
    } catch (e) {
      Logger().e('Error al agregar producto: $e');
      emit(
        state.copyWith(status: FacturaStatus.error, errorMessage: e.toString()),
      );
    }
  }

  Future<void> _onEliminarProducto(
    EliminarProducto event,
    Emitter<FacturaState> emit,
  ) async {
    try {
      final nuevaLista = List<DetalleFacturaItems>.from(
        state.detalleFacturaItems,
      )..removeWhere((item) => item.producto.id == event.item.id);

      emit(
        state.copyWith(
          detalleFacturaItems: nuevaLista,
          status: FacturaStatus.loaded,
        ),
      );
    } catch (e) {
      Logger().e('Error al eliminar producto: $e');
      emit(
        state.copyWith(status: FacturaStatus.error, errorMessage: e.toString()),
      );
    }
  }

  void _onIncrementarCantidad(
    IncrementarCantidad event,
    Emitter<FacturaState> emit,
  ) {
    final nuevaLista =
        state.detalleFacturaItems.map((item) {
          if (item == event.item) {
            return item.copyWith(cantidad: item.cantidad + 1);
          }
          return item;
        }).toList();

    emit(
      state.copyWith(
        detalleFacturaItems: nuevaLista,
        status: FacturaStatus.loaded,
      ),
    );
  }

  void _onDecrementarCantidad(
    DecrementarCantidad event,
    Emitter<FacturaState> emit,
  ) {
    final nuevaLista =
        state.detalleFacturaItems.map((item) {
          if (item == event.item && item.cantidad > 1) {
            return item.copyWith(cantidad: item.cantidad - 1);
          }
          return item;
        }).toList();

    emit(
      state.copyWith(
        detalleFacturaItems: nuevaLista,
        status: FacturaStatus.loaded,
      ),
    );
  }

  void _onEditarItemProducto(
    ActualizarProducto event,
    Emitter<FacturaState> emit,
  ) {
    final nuevaLista =
        state.detalleFacturaItems.map((item) {
          if (item.producto.id == event.actItem.producto.id) {
            return event.actItem;
          }
          return item;
        }).toList();

    emit(
      state.copyWith(
        detalleFacturaItems: nuevaLista,
        status: FacturaStatus.loaded,
      ),
    );
  }
}
