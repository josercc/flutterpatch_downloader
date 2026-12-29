import 'dart:io';

import 'package:flutter/foundation.dart';

import 'code_push_client.dart';
import 'ohos_code_push_client.dart';
import 'shorebird_code_push_client.dart';

/// Meta OTA / control-plane platform string + code-push backend selection.
class CodePushFactory {
  CodePushFactory._();

  /// `ohos` | `ios` | `android` | `unknown`
  static String get platformName {
    if (kIsWeb) return 'unknown';
    final os = Platform.operatingSystem.toLowerCase();
    if (os == 'ohos' || os == 'harmonyos' || os == 'harmony') {
      return 'ohos';
    }
    if (Platform.isIOS) return 'ios';
    if (Platform.isAndroid) return 'android';
    return 'unknown';
  }

  static bool get isOhos => platformName == 'ohos';

  /// Arch string for `patches/check`.
  static String get archName {
    if (kIsWeb) return 'unknown';
    if (isOhos || Platform.isAndroid || Platform.isIOS) return 'aarch64';
    return 'x86_64';
  }

  /// Pick updater for the running OS.
  static CodePushClient create() {
    if (isOhos) return OhosCodePushClient();
    return ShorebirdCodePushClient();
  }
}
