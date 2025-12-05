import 'dart:async';
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
  final Completer<void>? completer;

  const AuthLoginRequested(this.username, this.password, {this.completer});

  @override
  List<Object?> get props => [username, password, completer];
}

class AuthLogoutRequested extends AuthEvent {}