import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:logger/logger.dart';

import 'package:meta/meta.dart';

part 'internet_connection_event.dart';
part 'internet_connection_state.dart';

class InternetConnectionBloc
    extends Bloc<InternetConnectionEvent, InternetConnectionState> {
  late StreamSubscription<InternetStatus> _listener;

  InternetConnectionBloc() : super(InternetInitial()) {
    // Escucha los cambios y añade un evento con el estado recibido
    _listener = InternetConnection().onStatusChange.listen((status) {
      add(ConnectionStatusChanged(status));
    });

    // El BLoC reacciona al evento `ConnectionStatusChanged`
    on<ConnectionStatusChanged>((event, emit) {
      // Mapea directamente el status del evento al estado del BLoC
      Logger().i('Internet status changed: ${event.status}');
      if (event.status == InternetStatus.connected) {
        emit(
          InternetChanged(true),
        ); // Asumiendo que InternetChanged tiene un booleano
      } else {
        emit(InternetChanged(false));
      }
    });
  }

  // Método para una verificación inicial si lo necesitas
  void checkInitialConnection() async {
    final status = await InternetConnection().internetStatus;
    add(ConnectionStatusChanged(status));
  }

  @override
  Future<void> close() {
    _listener.cancel();
    return super.close();
  }
}
