import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants.dart';
import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../providers/update_provider.dart';

Future<void> showUpdateSheet(
  BuildContext context, {
  required ReleaseManifest manifest,
  required bool forced,
}) {
  return showFluidSheet<void>(
    context,
    (_) => UpdateSheet(manifest: manifest, forced: forced),
    dismissible: !forced,
  );
}

class UpdateSheet extends StatelessWidget {
  const UpdateSheet({
    super.key,
    required this.manifest,
    required this.forced,
  });

  final ReleaseManifest manifest;
  final bool forced;

  Future<void> _openRelease(BuildContext context) async {
    await AppHaptics.selection();
    String? url;
    if (defaultTargetPlatform == TargetPlatform.android) {
      url = manifest.androidApkUrl;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      url = manifest.iosAppUrl;
    }
    final target = Uri.parse(url ?? manifest.iosAppUrl ?? AppConstants.latestReleaseUrl);
    if (await canLaunchUrl(target)) {
      await launchUrl(target, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(Uri.parse(AppConstants.latestReleaseUrl),
          mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetHeader(
            title: forced ? l10n.updateRequired : l10n.updateAvailable,
            subtitle: forced ? l10n.forceUpdateBody : null,
            trailing: forced
                ? null
                : IconButton(
                    onPressed: () {
                      AppHaptics.selection();
                      FluidSheetHost.of(context).close();
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                'v${manifest.version}',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 38,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '#${manifest.buildNumber}',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
          if (manifest.releaseNotes.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            const Hairline(),
            const SizedBox(height: 14),
            Text(l10n.releaseNotes, style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            Text(manifest.releaseNotes, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _openRelease(context),
            child: Text(l10n.updateNow),
          ),
          if (!forced) ...<Widget>[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () {
                AppHaptics.selection();
                FluidSheetHost.of(context).close();
              },
              child: Text(l10n.later),
            ),
          ],
        ],
      ),
    );
  }
}
