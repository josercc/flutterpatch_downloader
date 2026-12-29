/// Meta OTA client: resource hot-update + platform code push.
///
/// OHOS → flutterpatch_code_push; iOS/Android → shorebird_code_push.
///
/// ```dart
/// runApp(await FlutterPatch.bootstrap(const MyApp(), appPackage: 'my_app'));
/// FlutterPatch.setUniqueId(id); // when you have it
/// await FlutterPatch.sync();    // when you have network
/// final bytes = await FlutterPatch.loadBytes(key);
/// final file = await FlutterPatch.file(key);
/// ```
library;

export 'package:hot_asset_gen/hot_asset_gen.dart';
export 'package:shorebird_code_push/shorebird_code_push.dart'
    show
        Patch,
        ReadPatchException,
        ShorebirdUpdater,
        UpdateException,
        UpdateFailureReason,
        UpdateStatus,
        UpdateTrack;

export 'src/code_push/code_push_client.dart';
export 'src/code_push/code_push_factory.dart';
export 'src/flutter_patch.dart';
export 'src/flutter_patch_asset_image.dart';
export 'src/flutter_patch_asset_path.dart';
export 'src/flutter_patch_config.dart';
export 'src/flutter_patch_sync_result.dart';
