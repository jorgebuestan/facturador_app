import 'package:facturador_app/features/facturas/Listar/bloc/factura_list_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FilterFacturaWidget extends StatelessWidget {
  const FilterFacturaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          // Dropdown de Estados
          Expanded(
            child:
                BlocSelector<FacturaListBloc, FacturaListState, InvoiceStatus>(
                  selector:
                      (state) =>
                          (state is FacturaListLoaded)
                              ? state.selectedStatus
                              : InvoiceStatus.aprobada,
                  builder: (context, selectedStatus) {
                    return DropdownButtonFormField<InvoiceStatus>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Estado',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          InvoiceStatus.values.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status.name.toUpperCase()),
                            );
                          }).toList(),
                      onChanged: (status) {
                        if (status != null) {
                          context.read<FacturaListBloc>().add(
                            FiltroDeEstadoCambiado(status),
                          );
                        }
                      },
                    );
                  },
                ),
          ),
          const SizedBox(width: 8),
          // Dropdown de Fechas
          Expanded(
            child:
                BlocSelector<FacturaListBloc, FacturaListState, DateFilterType>(
                  selector:
                      (state) =>
                          (state is FacturaListLoaded)
                              ? state.selectedDateFilterType
                              : DateFilterType.hoy,
                  builder: (context, selectedDateType) {
                    return DropdownButtonFormField<DateFilterType>(
                      value: selectedDateType,
                      decoration: const InputDecoration(
                        labelText: 'Fecha',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          DateFilterType.values.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(type.displayName),
                            );
                          }).toList(),
                      onChanged: (type) async {
                        if (type == null) return;

                        if (type == DateFilterType.custom) {
                          final range = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now(),
                          );
                          if (range != null) {
                            context.read<FacturaListBloc>().add(
                              FiltroDeFechaCambiado(
                                type,
                                startDate: range.start,
                                endDate: range.end,
                              ),
                            );
                          }
                        } else {
                          context.read<FacturaListBloc>().add(
                            FiltroDeFechaCambiado(type),
                          );
                        }
                      },
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}
