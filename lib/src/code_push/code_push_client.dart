import 'package:shorebird_code_push/shorebird_code_push.dart';

/// Platform-agnostic code-push backend used by [FlutterPatch.sync].
///
/// - iOS / Android → Shorebird engine updater
/// - OHOS → [FlutterPatchUpdater] (hf55 stage + cold-start Apply)
abstract class CodePushClient {
  /// Whether this backend can run in the current binary.
  Future<bool> get isAvailable;

  /// Installed patch number, or `null` if none / unavailable.
  Future<int?> readCurrentPatchNumber();

  /// Shorebird-compatible status for the public [FlutterPatchCodeResult] API.
  Future<UpdateStatus> checkForUpdate();

  /// Download + stage. Next cold start applies.
  Future<void> update();
}
