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
  late StreamSubscription<InternetStatus> listener;

  InternetConnectionBloc() : super(InternetInitial()) {
    listener = InternetConnection().onStatusChange.listen((status) {
      add(CheckConnection());
    });

    on<CheckConnection>((event, emit) async {
      final status = await InternetConnection().hasInternetAccess;
      Logger().t("Internet status-----: $status");
      emit(InternetChanged(status));
    });
  }

  @override
  Future<void> close() {
    listener.cancel();
    return super.close();
  }
}
