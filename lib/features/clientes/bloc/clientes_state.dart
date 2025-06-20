part of 'clientes_bloc.dart';

abstract class ClientesState extends Equatable {
  const ClientesState();
  @override
  List<Object> get props => [];
}

class ClientesInitial extends ClientesState {}

class ClientesLoading extends ClientesState {}

class ClienteLoaded extends ClientesState {
  final List<ClienteModel> masterList; // La lista original, nunca se modifica
  final List<ClienteModel>
  filteredList; // La lista que se muestra, puede estar filtrada
  final int showEliminados; // 0 para activos, 1 para eliminados

  const ClienteLoaded({
    required this.masterList,
    required this.filteredList,
    this.showEliminados = 0,
  });

  ClienteLoaded copyWith({
    List<ClienteModel>? masterList,
    List<ClienteModel>? filteredList,
    int? showEliminados,
  }) {
    return ClienteLoaded(
      masterList: masterList ?? this.masterList,
      filteredList: filteredList ?? this.filteredList,
      showEliminados: showEliminados ?? this.showEliminados,
    );
  }

  @override
  List<Object> get props => [masterList, filteredList, showEliminados];
}

// Estado para acciones exitosas (ej. eliminar, actualizar, registrar)
class ClienteAccionSuccess extends ClientesState {
  final String message;
  const ClienteAccionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

// Estado para acciones fallidas
class ClienteAccionFailure extends ClientesState {
  final String error;
  const ClienteAccionFailure(this.error);
  @override
  List<Object> get props => [error];
}
