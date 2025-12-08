import 'package:equatable/equatable.dart';

sealed class CodePushEvent extends Equatable {
  const CodePushEvent();

  @override
  List<Object> get props => [];
}

class CheckForUpdate extends CodePushEvent {}

class DownloadUpdate extends CodePushEvent {}
