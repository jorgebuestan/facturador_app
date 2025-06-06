part of 'internet_connection_bloc.dart';

@immutable
abstract class InternetConnectionState extends Equatable {}

final class InternetInitial extends InternetConnectionState {
  @override
  List<Object> get props => [];
}

final class InternetChanged extends InternetConnectionState {
  final bool status;

  InternetChanged(this.status);

  @override
  List<Object> get props => [status];
}
