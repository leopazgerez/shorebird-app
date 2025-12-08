import 'package:shorebird_code_push/shorebird_code_push.dart';
import '../../domain/repositories/code_push_repository.dart';

class CodePushRepositoryImpl implements CodePushRepository {
  final ShorebirdUpdater _shorebirdUpdater;

  CodePushRepositoryImpl({ShorebirdUpdater? shorebirdUpdater})
      : _shorebirdUpdater = shorebirdUpdater ?? ShorebirdUpdater();

  @override
  Future<bool> isUpdateAvailable() async {
    final status = await _shorebirdUpdater.checkForUpdate();
    return status == UpdateStatus.outdated;
  }

  @override
  Future<void> downloadUpdate() async {
    await _shorebirdUpdater.update();
  }

  @override
  Future<int?> currentPatchNumber() async {
    final patch = await _shorebirdUpdater.readCurrentPatch();
    return patch?.number;
  }
}