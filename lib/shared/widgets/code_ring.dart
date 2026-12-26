import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../features/vault/domain/otp_account.dart';

/// Smooth countdown arc; repaints each frame without rebuilding its subtree.
class CountdownArcPainter extends CustomPainter {
  const CountdownArcPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
  });

  final double fraction;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const strokeWidth = 2.2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(strokeWidth / 2), 0, math.pi * 2, true, trackPaint);

    final sweep = math.pi * 2 * fraction.clamp(0.0, 1.0);
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 0.6
      ..strokeCap = StrokeCap.round;
    final start = -math.pi / 2;
    canvas.drawArc(rect.deflate(strokeWidth / 2), start, sweep, false, progressPaint);

    final endAngle = start + sweep;
    final radius = (size.width - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final dot = center + Offset(
      radius * math.cos(endAngle),
      radius * math.sin(endAngle),
    );
    canvas.drawCircle(
      dot,
      3.4,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(CountdownArcPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

/// Primary focused code display with a smooth ring countdown and tap-to-copy.
class CodeRing extends StatelessWidget {
  const CodeRing({
    super.key,
    required this.account,
    required this.code,
    required this.remainingSeconds,
    required this.fraction,
    required this.onCopy,
  });

  final OtpAccount account;
  final String code;
  final int remainingSeconds;
  final double fraction;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = code.length == 8
        ? '${code.substring(0, 4)} ${code.substring(4)}'
        : code;

    return Semantics(
      button: true,
      label: '${account.displayName} verification code $code, copy',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            await AppHaptics.confirm();
            await Clipboard.setData(ClipboardData(text: code));
            onCopy();
          },
          borderRadius: BorderRadius.circular(140),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SizedBox(
              width: 248,
              height: 248,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  CustomPaint(
                    size: const Size.square(248),
                    painter: CountdownArcPainter(
                      fraction: fraction,
                      trackColor: theme.dividerColor,
                      progressColor: remainingSeconds <= 5
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        account.issuer.isEmpty ? 'CODE' : account.issuer.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.brass,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: AppMotion.codeSwap,
                        switchInCurve: AppMotion.expoOut,
                        switchOutCurve: AppMotion.quartIn,
                        transitionBuilder: (child, animation) => SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.22),
                            end: Offset.zero,
                          ).animate(animation),
                          child: FadeTransition(opacity: animation, child: child),
                        ),
                        child: Text(
                          formatted,
                          key: ValueKey<String>(code),
                          style: TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: formatted.length > 7 ? 36 : 44,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 2.5,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '$remainingSeconds s',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: remainingSeconds <= 5
                                  ? AppColors.terracotta
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
