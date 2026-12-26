import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

/// Tactile feedback layer. Falls back to platform HapticFeedback when the
/// vibration pattern API is unavailable (e.g. iOS or desktop).
abstract final class AppHaptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> heavy() => HapticFeedback.heavyImpact();

  static Future<void> confirm() async {
    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(pattern: const <int>[0, 16, 52, 26]);
        return;
      }
    } on Object {
      // Fall through to standard haptics.
    }
    await HapticFeedback.mediumImpact();
  }

  static Future<void> alert() async {
    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(pattern: const <int>[0, 36, 64, 36]);
        return;
      }
    } on Object {
      // Fall through to standard haptics.
    }
    await HapticFeedback.heavyImpact();
  }
}
