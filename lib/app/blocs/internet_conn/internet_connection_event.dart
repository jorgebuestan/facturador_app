part of 'internet_connection_bloc.dart';

abstract class InternetConnectionEvent extends Equatable {
  const InternetConnectionEvent();

  @override
  List<Object> get props => [];
}

// Evento que se dispara cuando el estado de la conexión cambia
class ConnectionStatusChanged extends InternetConnectionEvent {
  final InternetStatus status;
  const ConnectionStatusChanged(this.status);

  @override
  List<Object> get props => [status];
}
