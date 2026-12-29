import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'code_push_client.dart';

/// iOS / Android: Shorebird native updater.
class ShorebirdCodePushClient implements CodePushClient {
  ShorebirdCodePushClient([ShorebirdUpdater? updater])
      : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  @override
  Future<bool> get isAvailable async => _updater.isAvailable;

  @override
  Future<int?> readCurrentPatchNumber() async {
    try {
      final patch = await _updater.readCurrentPatch();
      return patch?.number;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UpdateStatus> checkForUpdate() => _updater.checkForUpdate();

  @override
  Future<void> update() => _updater.update();
}
