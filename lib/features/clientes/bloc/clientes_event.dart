part of 'clientes_bloc.dart';

abstract class ClientesEvent extends Equatable {
  const ClientesEvent();

  @override
  List<Object> get props => [];
}

class CargarClientes extends ClientesEvent {
  final int showEliminados; // 0 o 1
  const CargarClientes({this.showEliminados = 0});
  @override
  List<Object> get props => [showEliminados];
}

class FiltrarClientesPorEstado extends ClientesEvent {
  final int showEliminados; // 0 para activos, 1 para eliminados
  const FiltrarClientesPorEstado(this.showEliminados);
  @override
  List<Object> get props => [showEliminados];
}

class BuscarClientesLocal extends ClientesEvent {
  final String query;
  const BuscarClientesLocal(this.query);
  @override
  List<Object> get props => [query];
}

class ActualizarEstadoCliente extends ClientesEvent {
  final String documento;
  final int nuevoEstado;
  const ActualizarEstadoCliente({
    required this.documento,
    required this.nuevoEstado,
  });
  @override
  List<Object> get props => [documento, nuevoEstado];
}

class RegistrarCliente extends ClientesEvent {
  final Map<String, dynamic> data;
  const RegistrarCliente({required this.data});
  @override
  List<Object> get props => [data];
}

class ActualizarCliente extends ClientesEvent {
  final Map<String, dynamic> data;
  const ActualizarCliente({required this.data});
  @override
  List<Object> get props => [data];
}
