import 'package:flutterpatch_code_push/flutterpatch_code_push.dart' as ohos;
import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'code_push_client.dart';

/// OHOS: flutterpatch engine probe (check / download / stage → hf55).
class OhosCodePushClient implements CodePushClient {
  OhosCodePushClient([ohos.FlutterPatchUpdater? updater])
      : _updater = updater ?? ohos.FlutterPatchUpdater();

  final ohos.FlutterPatchUpdater _updater;

  @override
  Future<bool> get isAvailable => _updater.isAvailable;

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
  Future<UpdateStatus> checkForUpdate() async {
    return _mapStatus(await _updater.checkForUpdate());
  }

  @override
  Future<void> update() => _updater.update();

  static UpdateStatus _mapStatus(ohos.UpdateStatus status) {
    switch (status) {
      case ohos.UpdateStatus.upToDate:
        return UpdateStatus.upToDate;
      case ohos.UpdateStatus.outdated:
        return UpdateStatus.outdated;
      case ohos.UpdateStatus.restartRequired:
        return UpdateStatus.restartRequired;
      case ohos.UpdateStatus.unavailable:
        return UpdateStatus.unavailable;
    }
  }
}
