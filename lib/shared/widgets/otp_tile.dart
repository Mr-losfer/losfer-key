import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../features/vault/domain/otp_account.dart';
import 'sheet_scaffold.dart';

/// Compact vault row: monogram, label, tabular code, and hairline countdown.
class OtpTile extends StatelessWidget {
  const OtpTile({
    super.key,
    required this.account,
    required this.code,
    required this.fraction,
    required this.remainingSeconds,
    required this.onCopy,
    required this.onOpen,
  });

  final OtpAccount account;
  final String code;
  final double fraction;
  final int remainingSeconds;
  final VoidCallback onCopy;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urgent = remainingSeconds <= 5;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await AppHaptics.light();
          onCopy();
        },
        onLongPress: () async {
          await AppHaptics.medium();
          onOpen();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              Row(
                children: <Widget>[
                  IssuerBadge(
                    label: account.issuer.isEmpty ? account.accountName : account.issuer,
                    seed: account.accentSeed,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          account.issuer.isEmpty ? account.accountName : account.issuer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          account.accountName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      AnimatedSwitcher(
                        duration: AppMotion.codeSwap,
                        switchInCurve: AppMotion.expoOut,
                        child: Text(
                          code,
                          key: ValueKey<String>(code),
                          style: TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.2,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$remainingSeconds s',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: urgent ? AppColors.terracotta : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction.clamp(0.0, 1.0),
                    child: Container(
                      height: 1.4,
                      color: urgent
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
