part of 'punto_venta_bloc.dart';

abstract class PuntoVentaState extends Equatable {
  const PuntoVentaState();

  @override
  List<Object> get props => [];
}

class PuntoVentaInitial extends PuntoVentaState {}

class PuntoVentaLoading extends PuntoVentaState {}

class PuntoVentaLoaded extends PuntoVentaState {
  final List<PuntosVentasModel> masterList;
  final List<PuntosVentasModel> filteredList;
  final int showEliminados; // 0 para activos, 1 para eliminados
  const PuntoVentaLoaded({
    required this.masterList,
    required this.filteredList,
    this.showEliminados = 0,
  });
  PuntoVentaLoaded copyWith({
    List<PuntosVentasModel>? masterList,
    List<PuntosVentasModel>? filteredList,
    int? showEliminados,
  }) {
    return PuntoVentaLoaded(
      masterList: masterList ?? this.masterList,
      filteredList: filteredList ?? this.filteredList,
      showEliminados: showEliminados ?? this.showEliminados,
    );
  }

  @override
  List<Object> get props => [masterList, filteredList, showEliminados];
}

class PuntoVentaAccionSuccess extends PuntoVentaState {
  final String message;
  const PuntoVentaAccionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class PuntoVentaAccionFailure extends PuntoVentaState {
  final String error;
  const PuntoVentaAccionFailure(this.error);
  @override
  List<Object> get props => [error];
}
