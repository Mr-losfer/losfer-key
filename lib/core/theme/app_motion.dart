import 'package:flutter/animation.dart';

/// Exponential ease-out motion, never springy or bouncy.
abstract final class AppMotion {
  static const Curve expoOut = Cubic(0.16, 1, 0.30, 1);
  static const Curve quartOut = Cubic(0.25, 1, 0.50, 1);
  static const Curve quartIn = Cubic(0.50, 0, 0.75, 0);

  static const Duration sheetOpen = Duration(milliseconds: 420);
  static const Duration sheetClose = Duration(milliseconds: 260);
  static const Duration tap = Duration(milliseconds: 180);
  static const Duration codeSwap = Duration(milliseconds: 240);
  static const Duration staggerStep = Duration(milliseconds: 45);
}
