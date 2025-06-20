part of 'productos_bloc.dart';

abstract class ProductosState extends Equatable {
  const ProductosState();

  @override
  List<Object> get props => [];
}

class ProductosInitial extends ProductosState {}

class ProductosLoading extends ProductosState {}

class ProductosLoaded extends ProductosState {
  final List<ProductosModel> masterList;
  final List<ProductosModel> filteredList;
  final int showEliminados; // 0 para activos, 1 para eliminados
  const ProductosLoaded({
    required this.masterList,
    required this.filteredList,
    this.showEliminados = 0,
  });
  ProductosLoaded copyWith({
    List<ProductosModel>? masterList,
    List<ProductosModel>? filteredList,
    int? showEliminados,
  }) {
    return ProductosLoaded(
      masterList: masterList ?? this.masterList,
      filteredList: filteredList ?? this.filteredList,
      showEliminados: showEliminados ?? this.showEliminados,
    );
  }

  @override
  List<Object> get props => [masterList, filteredList, showEliminados];
}

class ProductosAccionSuccess extends ProductosState {
  final String message;
  const ProductosAccionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class ProductosAccionFailure extends ProductosState {
  final String error;
  const ProductosAccionFailure(this.error);
  @override
  List<Object> get props => [error];
}
