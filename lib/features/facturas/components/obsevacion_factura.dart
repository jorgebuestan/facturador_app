import 'package:facturador_app/app/shared/widgets/custom_text_field_widget.dart';
import 'package:facturador_app/features/facturas/bloc/factura_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AgregarObservacionFacturaComponent extends StatelessWidget {
  const AgregarObservacionFacturaComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0, 15, 0, 12),
      child: CustomTextFormFieldWidget(
        initialValue: context.read<FacturaBloc>().state.observacion,
        labelText: 'Notas adicionales',
        hintText: 'Ingrese cualquier nota adicional aqui',
        textInputType: TextInputType.multiline,
        maxLines: 4,
        onChanged: (value) {
          context.read<FacturaBloc>().add(ObservacionFactura(value));
        },
      ),
    );
  }
}
