import 'package:facturador_app/app/shared/widgets/custom_button_widget.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ButtonGuardarFacturaComponent extends StatelessWidget {
  const ButtonGuardarFacturaComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final facturaState = context.watch<FacturaBloc>().state;
    return CustomButtonWidget(
      title: 'Firmar y Autorizar',
      onPressed: () {
        context.read<FacturaBloc>().add(GuardarFactura());
      },
      isLoading: facturaState.status == FacturaStatus.saving,
    );
  }
}
