import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/code_push_repository.dart';
import 'code_push_event.dart';
import 'code_push_state.dart';

class CodePushBloc extends Bloc<CodePushEvent, CodePushState> {
  final CodePushRepository _repository;

  CodePushBloc({required CodePushRepository repository})
      : _repository = repository,
        super(CodePushInitial()) {
    on<CheckForUpdate>(_onCheckForUpdate);
    on<DownloadUpdate>(_onDownloadUpdate);
  }

  Future<void> _onCheckForUpdate(
    CheckForUpdate event,
    Emitter<CodePushState> emit,
  ) async {
    emit(CodePushChecking());
    try {
      final isAvailable = await _repository.isUpdateAvailable();
      if (isAvailable) {
        emit(CodePushUpdateAvailable());
      } else {
        emit(CodePushUpToDate());
      }
    } catch (e) {
      emit(CodePushFailure(e.toString()));
    }
  }

  Future<void> _onDownloadUpdate(
    DownloadUpdate event,
    Emitter<CodePushState> emit,
  ) async {
    emit(CodePushDownloading());
    try {
      await _repository.downloadUpdate();
      emit(CodePushReadyToRestart());
    } catch (e) {
      emit(CodePushFailure(e.toString()));
    }
  }
}
