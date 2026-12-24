import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Centralized AdMob configuration loaded from `assets/ads_config.json`.
///
/// Uses the `"release"` section when [kReleaseMode] is true, and the `"debug"`
/// section in debug/profile builds. Android reads `androidAppId` from the same
/// matching section at build time via `android/app/build.gradle.kts`.
class AdConfig {
  AdConfig._();

  static const String _configAssetPath = 'assets/ads_config.json';

  static String _androidBannerAdUnitId = 'ca-app-pub-3940256099942544/9214589741';
  static String _iosBannerAdUnitId = 'ca-app-pub-3940256099942544/2435281174';
  static String _androidNativeAdUnitId = 'ca-app-pub-3940256099942544/2247696110';
  static String _iosNativeAdUnitId = 'ca-app-pub-3940256099942544/3986624511';

  /// Loads ad unit IDs for the current build mode from `assets/ads_config.json`.
  static Future<void> init() async {
    try {
      final raw = await rootBundle.loadString(_configAssetPath);
      final root = jsonDecode(raw) as Map<String, dynamic>;
      final sectionKey = kReleaseMode ? 'release' : 'debug';
      final data = (root[sectionKey] as Map<String, dynamic>?) ?? root;

      _androidBannerAdUnitId =
          (data['androidBannerAdUnitId'] as String?)?.trim() ??
              _androidBannerAdUnitId;
      _iosBannerAdUnitId =
          (data['iosBannerAdUnitId'] as String?)?.trim() ?? _iosBannerAdUnitId;
      _androidNativeAdUnitId =
          (data['androidNativeAdUnitId'] as String?)?.trim() ??
              _androidNativeAdUnitId;
      _iosNativeAdUnitId =
          (data['iosNativeAdUnitId'] as String?)?.trim() ?? _iosNativeAdUnitId;
    } catch (_) {
      // Keep default test IDs if config asset fails to load.
    }
  }

  static bool get isSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Adaptive banner ad unit ID.
  static String get bannerAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? _iosBannerAdUnitId
          : _androidBannerAdUnitId;

  /// Native ad unit ID.
  static String get nativeAdUnitId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? _iosNativeAdUnitId
          : _androidNativeAdUnitId;
}
