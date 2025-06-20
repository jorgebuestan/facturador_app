part of 'factura_list_bloc.dart';

abstract class FacturaListEvent extends Equatable {
  const FacturaListEvent();

  @override
  List<Object> get props => [];
}

class CargarFacturas extends FacturaListEvent {
  final int showEstados; // 0 o 1
  const CargarFacturas({this.showEstados = 0});

  @override
  List<Object> get props => [showEstados];
}
