import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState.unknown()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Simulamos delay de red
    await Future.delayed(const Duration(seconds: 1));

    if (event.username.isNotEmpty && event.password.isNotEmpty) {
      emit(const AuthState.authenticated());
      event.completer?.complete();
    } else {
      emit(const AuthState.unauthenticated());
      // Completamos con error para que el Dialog muestre la X roja
      event.completer?.completeError(Exception('Credenciales inválidas'));
    }
  }

  void _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) {
    emit(const AuthState.unauthenticated());
  }
}