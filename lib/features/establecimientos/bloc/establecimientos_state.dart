part of 'establecimientos_bloc.dart';

abstract class EstablecimientosState extends Equatable {
  const EstablecimientosState();

  @override
  List<Object> get props => [];
}

class EstablecimientosInitial extends EstablecimientosState {}

class EstablecimientosLoading extends EstablecimientosState {}

class EstablecimientosLoaded extends EstablecimientosState {
  final List<EstablecimientoModel> masterList;
  final List<EstablecimientoModel> filteredList;
  final int showEliminados; // 0 para activos, 1 para eliminados
  const EstablecimientosLoaded({
    required this.masterList,
    required this.filteredList,
    this.showEliminados = 0,
  });
  EstablecimientosLoaded copyWith({
    List<EstablecimientoModel>? masterList,
    List<EstablecimientoModel>? filteredList,
    int? showEliminados,
  }) {
    return EstablecimientosLoaded(
      masterList: masterList ?? this.masterList,
      filteredList: filteredList ?? this.filteredList,
      showEliminados: showEliminados ?? this.showEliminados,
    );
  }

  @override
  List<Object> get props => [masterList, filteredList, showEliminados];
}

class EstablecimientosAccionSuccess extends EstablecimientosState {
  final String message;
  const EstablecimientosAccionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class EstablecimientosAccionFailure extends EstablecimientosState {
  final String error;
  const EstablecimientosAccionFailure(this.error);
  @override
  List<Object> get props => [error];
}
