import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:facturador_app/controller/models/user_response.dart';
import 'package:facturador_app/controller/repositories/auth_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

part 'auth_bloc_event.dart';
part 'auth_bloc_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthEvent>(_onCheckAuth);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await authRepository.login(
        email: event.email,
        password: event.password,
      );
      // await secureStorage.write(key: 'auth_token', value: token.token);
      emit(Authenticated(token.token));
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(Unauthenticated());
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    // await secureStorage.delete(key: 'auth_token');
    emit(Unauthenticated());
  }

  Future<void> _onCheckAuth(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    // emit(AuthLoading());
    // try {
    //   final token = await secureStorage.read(key: 'auth_token');
    //   if (token != null) {
    //     // Verificar si el token es válido llamando a api/me
    //     final isValid = await authRepository.verifyToken(token);
    //     if (isValid) {
    emit(Authenticated('token'));
    //     } else {
    //       await secureStorage.delete(key: 'auth_token');
    //       emit(Unauthenticated());
    //     }
    //   } else {
    // emit(Authenticated()); // Aquí deberías manejar el caso de token vacío
    //   }
    // } catch (e) {
    //   emit(AuthError(e.toString()));
    //   emit(Unauthenticated());
    // }
  }
}
