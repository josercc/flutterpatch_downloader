## 0.1.10

- Platform code-push backends behind one `FlutterPatch.sync` API:
  - **OHOS** → `flutterpatch_code_push` ^0.1.1 (`FlutterPatchUpdater` / hf55)
  - **iOS / Android** → `shorebird_code_push` (`ShorebirdUpdater`)
- `patches/check` + resource sync now report `platform: ohos` on HarmonyOS
  (`Platform.operatingSystem` `ohos` / `harmonyos` / `harmony`).
- Expose `FlutterPatch.platformName` and `CodePushFactory` / `CodePushClient`
  for tests and diagnostics.

## 0.1.9

- (superseded locally; republished as 0.1.10 with hosted `flutterpatch_code_push`)

## 0.1.8

- `FlutterPatchAssetImage` / `FlutterPatch.assetImage`: when the hot table
  has resolution variants, pick the best match from
  `ImageConfiguration.devicePixelRatio` (same rules as Flutter `AssetImage`)
  instead of always loading the 1x key at `scale: 1.0`.
- Probes only **1x + 2.0x + 3.0x** (1x = main path, no `1.0x/` folder;
  same layout as `assets/images/app_guide`). Upload the full set together.
- Still bypasses binary `AssetManifest` for brand-new OTA keys.

## 0.1.7

- Expose aggregated `forceUpdate` on `FlutterPatchSyncResult` /
  `FlutterPatchCodeResult` from `patches/check` (`force_update`).
- Depends on `ota_protocol` ^0.1.2.

## 0.1.3

- Per-patch resource tables: `sync` resolves target patch via `patches/check`, then
  syncs that patch's resource pack (`patch_number` + `config_fingerprint`).
- `init` passes `releaseVersion` into `HotAssets.init` so upgrading the binary
  (e.g. `1.0.0+1` → `1.0.0+2`) drops a stale local resource table.
- Sync result exposes `targetPatchNumber`, `updateAvailable`, and
  `FlutterPatchCodeResult.outdated` / `nextPatchNumber` / `hasResourceChanges`.
- Depends on `hot_asset_gen` ^0.1.1 and `ota_protocol` ^0.1.1.

## 0.1.2

- Add `FlutterPatch.image` + `String.flutterPatchImage` / `flutterPatchImageProvider` for path-based (FlutterGen-friendly) hot images — no app-specific widgets required. Supports `package` / `cacheWidth` / `cacheHeight` (aligns with FlutterGen `AssetGenImage.image`).
- Note: Dart cannot override `AssetGenImage.image` via extension; apps should add `.patchImage` on their generated `AssetGenImage` (see package `assets_flutter_patch.dart`).
- Add `FlutterPatchAssetImage` / `FlutterPatchExactAssetImage` / `FlutterPatch.assetImage`: hot table first (no AssetManifest), else package assets.
- Send `setUniqueId` as Meta OTA `patches/check` `client_id` so server-side `whitelist_enabled` can match.
- Skip Shorebird download when Meta OTA returns `patch_available: false` (whitelist deny / no newer patch).
- Add `FlutterPatch.loadBytes` and `FlutterPatch.file`: always return hot-aware bytes / an on-disk `File` with no caller-side hot/miss branching (`file` extracts from the package asset bundle into a local cache when not in the hot table).
- Prefer `loadBytes` / `file` over manual `resolveFile` null checks in README.

## 0.1.1

- Expose `FlutterPatch.load`, `resolveFile`, and `assetBundle` for non-`Image.asset` hot resources (audio, video file APIs, share bitmaps).
- Document resource hot-update scope and image OTA smoke checklist.

## 0.1.0

- Initial release: umbrella client for resource hot-update and Shorebird code push.
