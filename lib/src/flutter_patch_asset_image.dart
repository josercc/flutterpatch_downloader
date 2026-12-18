import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'flutter_patch.dart';

/// [AssetImage] that prefers Meta OTA local files when hot assets are active.
///
/// Resolution order:
/// 1. Hot assets **not** initialized → same as [AssetImage] (package assets)
/// 2. Initialized + any 1x / 2.0x / 3.0x variant in the resource table →
///    load the best DPR match via [FlutterPatch.assetBundle] (**no**
///    [AssetManifest] requirement — supports brand-new keys). Layout matches
///    Flutter / project assets (e.g. `app_guide`): main file = 1x (no `1.0x/`
///    folder), plus sibling `2.0x/` and `3.0x/` density folders.
/// 3. Initialized but no hot variant for this asset → fall back to
///    [AssetImage] / package assets
class FlutterPatchAssetImage extends AssetImage {
  const FlutterPatchAssetImage(
    super.assetName, {
    super.bundle,
    super.package,
  });

  /// Whether Meta OTA hot-asset table is ready.
  static bool get supportsHotAssets => FlutterPatch.isInitialized;

  // Match [AssetImage] / Flutter asset layout conventions.
  static const double _naturalResolution = 1.0;
  static const double _kLowDprLimit = 2.0;

  /// Project convention: only 1x + 2.0x + 3.0x (no 1.5x / 4.0x).
  /// 1x is the main asset path itself — there is no `1.0x/` directory.
  static const List<double> _commonScales = <double>[1.0, 2.0, 3.0];

  /// `dir/file.png` + `1.0` → `dir/file.png` (no density folder).
  /// `dir/file.png` + `2.0` → `dir/2.0x/file.png`.
  @visibleForTesting
  static String variantKey(String mainKey, double scale) {
    if (scale == _naturalResolution) return mainKey;
    final slash = mainKey.lastIndexOf('/');
    final scaleDir = '${scale.toStringAsFixed(1)}x';
    if (slash < 0) return '$scaleDir/$mainKey';
    return '${mainKey.substring(0, slash)}/$scaleDir/${mainKey.substring(slash + 1)}';
  }

  /// Hot-table keys available for [mainKey], keyed by nominal device pixel ratio.
  SplayTreeMap<double, String> _hotVariantsFor(String mainKey) {
    final candidates = SplayTreeMap<double, String>();
    for (final scale in _commonScales) {
      final key = variantKey(mainKey, scale);
      if (FlutterPatch.resolveFile(key) != null) {
        candidates[scale] = key;
      }
    }
    return candidates;
  }

  /// Best hot variant for [configuration], or `null` if this asset is not hot.
  ({String key, double scale})? _resolveHotVariant(
    ImageConfiguration configuration,
  ) {
    if (!supportsHotAssets) return null;

    SplayTreeMap<double, String>? candidates;
    for (final main in <String>{keyName, assetName}) {
      final found = _hotVariantsFor(main);
      if (found.isNotEmpty) {
        candidates = found;
        break;
      }
    }
    if (candidates == null || candidates.isEmpty) return null;

    final dpr = configuration.devicePixelRatio;
    if (dpr == null) {
      final scale = candidates.containsKey(_naturalResolution)
          ? _naturalResolution
          : candidates.firstKey()!;
      return (key: candidates[scale]!, scale: scale);
    }

    final scale = _findBestVariantScale(candidates, dpr);
    return (key: candidates[scale]!, scale: scale);
  }

  /// Same selection rules as [AssetImage]'s private `_findBestVariant`.
  static double _findBestVariantScale(
    SplayTreeMap<double, String> candidatesByDpr,
    double value,
  ) {
    if (candidatesByDpr.containsKey(value)) {
      return value;
    }
    final double? lower = candidatesByDpr.lastKeyBefore(value);
    final double? upper = candidatesByDpr.firstKeyAfter(value);
    if (lower == null) {
      return upper!;
    }
    if (upper == null) {
      return lower;
    }
    if (value < _kLowDprLimit || value > (lower + upper) / 2) {
      return upper;
    }
    return lower;
  }

  @override
  Future<AssetBundleImageKey> obtainKey(ImageConfiguration configuration) {
    final hot = _resolveHotVariant(configuration);
    if (hot != null) {
      // Bypass AssetManifest so newly added OTA paths still load, while still
      // honouring 2.0x / 3.0x keys present in the hot resource table.
      return SynchronousFuture<AssetBundleImageKey>(
        AssetBundleImageKey(
          bundle: FlutterPatch.assetBundle,
          name: hot.key,
          scale: hot.scale,
        ),
      );
    }
    return super.obtainKey(configuration);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is FlutterPatchAssetImage &&
        other.assetName == assetName &&
        other.bundle == bundle &&
        other.package == package;
  }

  @override
  int get hashCode => Object.hash(assetName, bundle, package);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'FlutterPatchAssetImage')}(bundle: $bundle, name: "$assetName")';
}

/// Scale-aware variant; same hot-table preference as [FlutterPatchAssetImage].
///
/// Unlike [FlutterPatchAssetImage], this loads the exact [assetName] (no
/// `2.0x` / `3.0x` directory probing) and applies the caller-provided [scale].
class FlutterPatchExactAssetImage extends ExactAssetImage {
  const FlutterPatchExactAssetImage(
    super.assetName, {
    super.bundle,
    super.package,
    super.scale,
  });

  String? _resolveHotKey() {
    if (!FlutterPatch.isInitialized) return null;
    for (final key in <String>{keyName, assetName}) {
      if (FlutterPatch.resolveFile(key) != null) return key;
    }
    return null;
  }

  @override
  Future<AssetBundleImageKey> obtainKey(ImageConfiguration configuration) {
    final hotKey = _resolveHotKey();
    if (hotKey != null) {
      return SynchronousFuture<AssetBundleImageKey>(
        AssetBundleImageKey(
          bundle: FlutterPatch.assetBundle,
          name: hotKey,
          scale: scale,
        ),
      );
    }
    return super.obtainKey(configuration);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) return false;
    return other is FlutterPatchExactAssetImage &&
        other.assetName == assetName &&
        other.bundle == bundle &&
        other.package == package &&
        other.scale == scale;
  }

  @override
  int get hashCode => Object.hash(assetName, bundle, package, scale);
}
