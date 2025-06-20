import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/controller/models/cliente_response.dart';
import 'package:facturador_app/controller/models/formasPago_response.dart';
import 'package:facturador_app/controller/models/producto_response.dart';
import 'package:facturador_app/controller/models/puntoVenta_response.dart';

part 'registros_event.dart';
part 'registros_state.dart';

class RegistrosBloc extends Bloc<RegistrosEvent, RegistrosState> {
  RegistrosBloc() : super(RegistrosInitial()) {
    on<RegistrosEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
