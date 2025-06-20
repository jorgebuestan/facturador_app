part of 'productos_bloc.dart';

abstract class ProductosEvent extends Equatable {
  const ProductosEvent();

  @override
  List<Object> get props => [];
}

class CargarProductos extends ProductosEvent {
  final int showEliminados; // 0 o 1
  const CargarProductos({this.showEliminados = 0});

  @override
  List<Object> get props => [showEliminados];
}

class FiltrarProductosPorEstado extends ProductosEvent {
  final int showEliminados; // 0 para activos, 1 para eliminados
  const FiltrarProductosPorEstado(this.showEliminados);

  @override
  List<Object> get props => [showEliminados];
}

class BuscarProductosLocal extends ProductosEvent {
  final String query;
  const BuscarProductosLocal(this.query);

  @override
  List<Object> get props => [query];
}

class ActualizarEstadoProducto extends ProductosEvent {
  final String codigo;
  final int nuevoEstado;
  const ActualizarEstadoProducto({
    required this.codigo,
    required this.nuevoEstado,
  });
  @override
  List<Object> get props => [codigo, nuevoEstado];
}

class RegistrarProducto extends ProductosEvent {
  final Map<String, dynamic> data;
  const RegistrarProducto({required this.data});
  @override
  List<Object> get props => [data];
}

class ActualizarProducto extends ProductosEvent {
  final Map<String, dynamic> data;
  const ActualizarProducto({required this.data});
  @override
  List<Object> get props => [data];
}
