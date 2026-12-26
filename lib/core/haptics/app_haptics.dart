import 'package:flutter/services.dart';

/// Platform tactile feedback via Flutter's built-in HapticFeedback, which maps
/// to Taptic Engine on iOS and the vibrator on Android without a native plugin.
abstract final class AppHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> heavy() => HapticFeedback.heavyImpact();

  /// Two-beat confirmation tap.
  static Future<void> confirm() async {
    await HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 45));
    await HapticFeedback.mediumImpact();
  }

  static Future<void> alert() => HapticFeedback.heavyImpact();
}
