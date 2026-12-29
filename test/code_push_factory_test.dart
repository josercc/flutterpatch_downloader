import 'package:flutter_test/flutter_test.dart';
import 'package:flutterpatch/src/code_push/code_push_factory.dart';
import 'package:flutterpatch/src/code_push/ohos_code_push_client.dart';
import 'package:flutterpatch/src/code_push/shorebird_code_push_client.dart';

void main() {
  test('create() returns a backend for the host OS', () {
    final client = CodePushFactory.create();
    if (CodePushFactory.isOhos) {
      expect(client, isA<OhosCodePushClient>());
      expect(CodePushFactory.platformName, 'ohos');
    } else {
      expect(client, isA<ShorebirdCodePushClient>());
      expect(
        ['ios', 'android', 'unknown'],
        contains(CodePushFactory.platformName),
      );
    }
  });
}
