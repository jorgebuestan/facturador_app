part of 'factura_list_bloc.dart';

enum InvoiceStatus {
  todas,
  pendiente,
  enproceso,
  enviada,
  aprobada,
  devuelta,
  rechazada,
  anulada,
}

enum DateFilterType { hoy, ayer, semana, mes, custom }

extension DateFilterTypeExtension on DateFilterType {
  String get displayName {
    switch (this) {
      case DateFilterType.hoy:
        return 'Hoy';
      case DateFilterType.ayer:
        return 'Ayer';
      case DateFilterType.semana:
        return 'Los últimos 7 días';
      case DateFilterType.mes:
        return 'Este Mes';
      case DateFilterType.custom:
        return 'Entre dos fechas...';
    }
  }
}

abstract class FacturaListState extends Equatable {
  const FacturaListState();

  @override
  List<Object?> get props => [];
}

class FacturaListInitial extends FacturaListState {}

class FacturaListLoading extends FacturaListState {}

class FacturaListLoaded extends FacturaListState {
  final List<FacturaListadoModel> facturas;
  final List<FacturaListadoModel> filteredList;

  // Guardamos el estado actual de los filtros
  final InvoiceStatus selectedStatus;
  final DateFilterType selectedDateFilterType;
  final DateTime? customStartDate;
  final DateTime? customEndDate;

  const FacturaListLoaded({
    required this.facturas,
    required this.filteredList,
    this.selectedStatus = InvoiceStatus.aprobada,
    this.selectedDateFilterType = DateFilterType.semana,
    this.customStartDate,
    this.customEndDate,
  });

  FacturaListLoaded copyWith({
    List<FacturaListadoModel>? facturas,
    List<FacturaListadoModel>? filteredList,
    InvoiceStatus? selectedStatus,
    DateFilterType? selectedDateFilterType,
    DateTime? customStartDate,
    DateTime? customEndDate,
  }) {
    return FacturaListLoaded(
      facturas: facturas ?? this.facturas,
      filteredList: filteredList ?? this.filteredList,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedDateFilterType:
          selectedDateFilterType ?? this.selectedDateFilterType,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
    );
  }

  @override
  List<Object?> get props => [
    facturas,
    filteredList,
    selectedStatus,
    selectedDateFilterType,
    customStartDate,
    customEndDate,
  ];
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
