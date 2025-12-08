abstract class CodePushRepository {
  Future<bool> isUpdateAvailable();
  Future<void> downloadUpdate();
  Future<int?> currentPatchNumber();
}
