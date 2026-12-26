import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Consistent header for every fluid sheet.
class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 16, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 5),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Thin hairline used between sheet sections instead of stacked cards.
class Hairline extends StatelessWidget {
  const Hairline({super.key, this.indent = 0, this.endIndent = 0});

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      color: Theme.of(context).dividerColor,
    );
  }
}

/// Compact brass status dot for sync / lock state.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.color, this.pulse = false});

  final Color color;
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: pulse ? 10 : 6),
        ],
      ),
    );
  }
}

/// Monogram badge with a deterministic accent derived from the issuer name.
class IssuerBadge extends StatelessWidget {
  const IssuerBadge({super.key, required this.label, required this.seed});

  final String label;
  final String seed;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.issuerAccents[
        seed.codeUnits.fold<int>(0, (sum, c) => sum + c) % AppColors.issuerAccents.length];
    final trimmed = label.trim();
    final runes = trimmed.runes;
    final initial = runes.isEmpty
        ? '?'
        : String.fromCharCode(runes.first).toUpperCase();
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontFamily: 'SpaceGrotesk',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: accent,
        ),
      ),
    );
  }
}
