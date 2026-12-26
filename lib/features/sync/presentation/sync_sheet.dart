import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../../vault/providers/vault_provider.dart';
import '../providers/sync_provider.dart';

Future<void> showSyncSheet(BuildContext context) {
  return showFluidSheet<void>(context, (_) => const SyncSheet());
}

class SyncSheet extends ConsumerStatefulWidget {
  const SyncSheet({super.key});

  @override
  ConsumerState<SyncSheet> createState() => _SyncSheetState();
}

class _SyncSheetState extends ConsumerState<SyncSheet> {
  final _token = TextEditingController();
  final _repo = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _token.dispose();
    _repo.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(syncControllerProvider.notifier)
          .configure(_token.text.trim(), _repo.text.trim());
      _token.clear();
      await AppHaptics.confirm();
      await _sync();
    } on Object catch (e) {
      await AppHaptics.alert();
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sync() async {
    final l10n = AppLocalizations.of(context)!;
    final sessionPassword = ref.read(vaultControllerProvider.notifier).sessionPassword;
    final password = sessionPassword ?? _password.text;
    if (password.isEmpty) {
      setState(() => _error = l10n.masterPasswordRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(syncControllerProvider.notifier).syncNow(masterPassword: password);
      await AppHaptics.confirm();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.syncSuccess)),
        );
      }
    } on Object catch (e) {
      await AppHaptics.alert();
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sync = ref.watch(syncControllerProvider);
    final hasSessionPassword =
        ref.read(vaultControllerProvider.notifier).sessionPassword != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: 28 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetHeader(
            title: l10n.syncTitle,
            subtitle: l10n.syncDescription,
            trailing: IconButton(
              onPressed: () => FluidSheetHost.of(context).close(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          if (!sync.isConfigured) ...<Widget>[
            TextField(
              controller: _token,
              obscureText: true,
              autocorrect: false,
              decoration: InputDecoration(labelText: l10n.githubToken),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _repo,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.repoName,
                hintText: 'Mr-losfer/losfer-key-vault',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                const Icon(Icons.lock_outline, size: 14, color: AppColors.brass),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${l10n.tokenHint} · ${l10n.privateRepoOnly}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _connect,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.connect),
            ),
          ] else ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.folder_outlined, size: 18, color: AppColors.brass),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      sync.repoSlug ?? '',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  StatusDot(
                    color: sync.phase == SyncPhase.error
                        ? AppColors.terracotta
                        : AppColors.sage,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(l10n.autoSync, style: theme.textTheme.bodyLarge),
                ),
                Switch(
                  value: sync.autoSync,
                  onChanged: (value) async {
                    await AppHaptics.selection();
                    await ref
                        .read(syncControllerProvider.notifier)
                        .setAutoSync(value);
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.lastSynced}: ${sync.lastSynced == null ? l10n.never : DateFormat.yMd().add_Hm().format(DateTime.fromMillisecondsSinceEpoch(sync.lastSynced!))}',
              style: theme.textTheme.bodySmall,
            ),
            if (!hasSessionPassword) ...<Widget>[
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: l10n.masterPassword),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _sync,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.syncNow),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await AppHaptics.light();
                      await ref.read(syncControllerProvider.notifier).disconnect();
                    },
              child: Text(l10n.disconnect),
            ),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
