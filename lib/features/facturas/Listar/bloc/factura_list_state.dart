part of 'factura_list_bloc.dart';

abstract class FacturaListState extends Equatable {
  const FacturaListState();

  @override
  List<Object> get props => [];
}

class FacturaListInitial extends FacturaListState {}

class FacturaListLoading extends FacturaListState {}

class FacturaListLoaded extends FacturaListState {
  final List<FacturaConCliente> masterList; // Lista original, nunca se modifica
  final List<FacturaConCliente>
  filteredList; // Lista que se muestra, puede estar filtrada
  final int showEstados; // 0 para activos, 1 para eliminados

  const FacturaListLoaded({
    required this.masterList,
    required this.filteredList,
    this.showEstados = 0,
  });

  FacturaListLoaded copyWith({
    List<FacturaConCliente>? masterList,
    List<FacturaConCliente>? filteredList,
    int? showEstados,
  }) {
    return FacturaListLoaded(
      masterList: masterList ?? this.masterList,
      filteredList: filteredList ?? this.filteredList,
      showEstados: showEstados ?? this.showEstados,
    );
  }

  @override
  List<Object> get props => [masterList, filteredList, showEstados];
}

class FacturaListAccionSuccess extends FacturaListState {
  final String message;
  const FacturaListAccionSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class FacturaListAccionFailure extends FacturaListState {
  final String error;
  const FacturaListAccionFailure(this.error);

  @override
  List<Object> get props => [error];
}
