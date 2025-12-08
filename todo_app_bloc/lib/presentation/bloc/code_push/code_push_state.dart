import 'package:equatable/equatable.dart';

sealed class CodePushState extends Equatable {
  const CodePushState();
  
  @override
  List<Object?> get props => [];
}

class CodePushInitial extends CodePushState {}

class CodePushChecking extends CodePushState {}

class CodePushUpdateAvailable extends CodePushState {}

class CodePushDownloading extends CodePushState {}

class CodePushReadyToRestart extends CodePushState {}

class CodePushUpToDate extends CodePushState {}

class CodePushFailure extends CodePushState {
  final String message;

  const CodePushFailure(this.message);

  @override
  List<Object> get props => [message];
}
