import 'package:flutter_test/flutter_test.dart';
import 'package:flutterpatch/flutterpatch.dart';

void main() {
  group('FlutterPatchAssetImage.variantKey', () {
    // Same layout as assets/images/app_guide:
    //   img_guide_1.png
    //   2.0x/img_guide_1.png
    //   3.0x/img_guide_1.png
    test('1.0 is main path — no 1.0x/ directory', () {
      expect(
        FlutterPatchAssetImage.variantKey(
          'assets/images/app_guide/img_guide_1.png',
          1.0,
        ),
        'assets/images/app_guide/img_guide_1.png',
      );
    });

    test('2.0 / 3.0 insert density folder before file name', () {
      const main = 'assets/images/app_guide/img_guide_1.png';
      expect(
        FlutterPatchAssetImage.variantKey(main, 2.0),
        'assets/images/app_guide/2.0x/img_guide_1.png',
      );
      expect(
        FlutterPatchAssetImage.variantKey(main, 3.0),
        'assets/images/app_guide/3.0x/img_guide_1.png',
      );
    });

    test('works with packages/ prefix keys', () {
      const main = 'packages/flutter_metax_base/assets/images/foo.png';
      expect(
        FlutterPatchAssetImage.variantKey(main, 2.0),
        'packages/flutter_metax_base/assets/images/2.0x/foo.png',
      );
    });
  });
}
