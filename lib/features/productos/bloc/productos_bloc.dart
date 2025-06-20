import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/app/blocs/auth/auth_bloc_bloc.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/controller/repositories/productos_repository.dart';

part 'productos_event.dart';
part 'productos_state.dart';

class ProductosBloc extends Bloc<ProductosEvent, ProductosState> {
  final ProductosRepository _productosRepository;
  final AuthBloc _authBloc;
  ProductosBloc({
    required ProductosRepository productosRepository,
    required AuthBloc authBloc,
  }) : _productosRepository = productosRepository,
       _authBloc = authBloc,
       // Initial state
       super(ProductosInitial()) {
    on<CargarProductos>(_onCargarProductos);
    on<BuscarProductosLocal>(_onBuscarProductosLocal);
    on<ActualizarEstadoProducto>(_onActualizarEstadoProducto);
    on<RegistrarProducto>(_onRegistrarProducto);
    on<ActualizarProducto>(_onActualizarProducto);
  }

  Future<void> _onCargarProductos(
    CargarProductos event,
    Emitter<ProductosState> emit,
  ) async {
    emit(ProductosLoading());
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final productos = await _productosRepository.obtenerTodosProductos(
        ruc: ruc,
      );

      if (productos.isEmpty) {
        emit(ProductosAccionFailure('No se encontraron productos'));
        emit(
          ProductosLoaded(
            masterList: [],
            filteredList: [],
            showEliminados: event.showEliminados,
          ),
        );
        return;
      }

      final filtered =
          productos
              .where((producto) => producto.estado != event.showEliminados)
              .toList();
      emit(
        ProductosLoaded(
          masterList: filtered,
          filteredList: filtered,
          showEliminados: event.showEliminados,
        ),
      );
    } catch (e) {
      emit(ProductosAccionFailure(e.toString()));
    }
  }

  Future<void> _onBuscarProductosLocal(
    BuscarProductosLocal event,
    Emitter<ProductosState> emit,
  ) async {
    try {
      if (state is ProductosLoaded) {
        final currentState = state as ProductosLoaded;
        final filteredList =
            currentState.masterList.where((producto) {
              return producto.descripcion.toLowerCase().contains(
                    event.query.toLowerCase(),
                  ) ||
                  producto.codigo.toLowerCase().contains(
                    event.query.toLowerCase(),
                  );
            }).toList();
        emit(currentState.copyWith(filteredList: filteredList));
      }
    } catch (e) {
      emit(ProductosAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarEstadoProducto(
    ActualizarEstadoProducto event,
    Emitter<ProductosState> emit,
  ) async {
    final currentState = state;
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final result = await _productosRepository.actualizarEstadoProducto(
        codigo: event.codigo,
        estado: event.nuevoEstado,
        ruc: ruc,
      );

      if (result) {
        emit(ProductosAccionSuccess('Producto actualizado correctamente'));
        if (currentState is ProductosLoaded) {
          add(CargarProductos(showEliminados: currentState.showEliminados));
        }
      } else {
        emit(
          ProductosAccionFailure(
            'No se pudo actualizar el estado del producto',
          ),
        );
        if (currentState is ProductosLoaded) {
          emit(
            currentState,
          ); // Reemitir estado anterior si no se pudo actualizar
        }
      }
    } catch (e) {
      emit(ProductosAccionFailure(e.toString()));
      if (currentState is ProductosLoaded) {
        emit(currentState);
      }
    }
  }

  Future<void> _onRegistrarProducto(
    RegistrarProducto event,
    Emitter<ProductosState> emit,
  ) async {
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      final result = null;

      if (result != null) {
        emit(ProductosAccionSuccess('Producto registrado correctamente'));
        add(CargarProductos(showEliminados: 0));
      } else {
        emit(ProductosAccionFailure('No se pudo registrar el producto'));
      }
    } catch (e) {
      emit(ProductosAccionFailure(e.toString()));
    }
  }

  Future<void> _onActualizarProducto(
    ActualizarProducto event,
    Emitter<ProductosState> emit,
  ) async {
    try {
      final authState = _authBloc.state;
      final ruc = authState is AuthAuthenticated ? authState.user.user.ruc : '';
      // final result = await _productosRepository.actualizarProducto(
      //   ruc: ruc,
      //   codigo: event.codigo,
      //   data: event.data,
      // );
      final result = null;

      if (result != null) {
        emit(ProductosAccionSuccess('Producto actualizado correctamente'));
        add(CargarProductos(showEliminados: 0));
      } else {
        emit(ProductosAccionFailure('No se pudo actualizar el producto'));
      }
    } catch (e) {
      emit(ProductosAccionFailure(e.toString()));
    }
  }
}
