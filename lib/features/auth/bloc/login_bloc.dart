import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/controller/models/auth_response.dart';
import 'package:facturador_app/controller/repositories/auth_repository.dart';
import 'package:facturador_app/core/errors/failures.dart';
import 'package:logger/logger.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc({required this.authRepository}) : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginEmailChanged>(_onLoginEmailChanged);
    on<LoginPasswordChanged>(_onLoginPasswordChanged);
    on<LoginReset>(_onLoginReset);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());

    try {
      final authResponse = await authRepository.login(
        email: event.email,
        password: event.password,
      );

      emit(LoginSuccess(user: authResponse));
    } on ValidationFailure catch (failure) {
      emit(LoginFailure(error: failure.message));
    } on AuthenticationFailure catch (failure) {
      emit(LoginFailure(error: failure.message));
    } on NetworkFailure catch (failure) {
      emit(LoginFailure(error: failure.message));
    } on ServerFailure catch (failure) {
      emit(LoginFailure(error: failure.message));
    } catch (e) {
      emit(LoginFailure(error: 'Error inesperado: ${e.toString()}'));
    }
  }

  void _onLoginEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    if (state is LoginFailure) {
      emit(LoginInitial());
    }
  }

  void _onLoginPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    if (state is LoginFailure) {
      emit(LoginInitial());
    }
  }

  void _onLoginReset(LoginReset event, Emitter<LoginState> emit) {
    emit(LoginInitial());
  }
}
