import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../domain/otp_account.dart';
import '../providers/vault_provider.dart';
import 'account_form.dart';
import 'qr_sheet.dart';

Future<void> showAccountSheet(BuildContext context, OtpAccount account) {
  return showFluidSheet<void>(
    context,
    (_) => AccountSheet(account: account),
  );
}

class AccountSheet extends ConsumerStatefulWidget {
  const AccountSheet({super.key, required this.account});

  final OtpAccount account;

  @override
  ConsumerState<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends ConsumerState<AccountSheet> {
  late final TextEditingController _issuer =
      TextEditingController(text: widget.account.issuer);
  late final TextEditingController _account =
      TextEditingController(text: widget.account.accountName);
  late final TextEditingController _secret =
      TextEditingController(text: widget.account.secret);
  late OtpAlgorithm _algorithm = widget.account.algorithm;
  late int _digits = widget.account.digits;
  late int _period = widget.account.period;
  bool _editing = false;
  bool _confirmDelete = false;
  String? _error;

  @override
  void dispose() {
    _issuer.dispose();
    _account.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      TotpGenerator.decodeSecret(_secret.text);
    } on Object {
      await AppHaptics.alert();
      setState(() => _error = l10n.invalidSecret);
      return;
    }
    final updated = widget.account.copyWith(
      issuer: _issuer.text.trim(),
      accountName: _account.text.trim(),
      secret: TotpGenerator.normalizeSecret(_secret.text),
      algorithm: _algorithm,
      digits: _digits,
      period: _period,
    );
    await ref.read(vaultControllerProvider.notifier).updateAccount(updated);
    await AppHaptics.confirm();
    if (mounted) FluidSheetHost.of(context).close();
  }

  Future<void> _delete() async {
    await ref.read(vaultControllerProvider.notifier).deleteAccount(widget.account.id);
    await AppHaptics.confirm();
    if (mounted) FluidSheetHost.of(context).close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider);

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
            title: l10n.accountDetails,
            trailing: IconButton(
              onPressed: () => FluidSheetHost.of(context).close(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          if (_editing) ...<Widget>[
            AccountForm(
              issuer: _issuer,
              account: _account,
              secret: _secret,
              algorithm: _algorithm,
              digits: _digits,
              period: _period,
              onAlgorithmChanged: (v) => setState(() => _algorithm = v),
              onDigitsChanged: (v) => setState(() => _digits = v),
              onPeriodChanged: (v) => setState(() => _period = v),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ] else ...<Widget>[
            Row(
              children: <Widget>[
                IssuerBadge(
                  label: widget.account.issuer.isEmpty
                      ? widget.account.accountName
                      : widget.account.issuer,
                  seed: widget.account.accentSeed,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.account.issuer.isEmpty
                            ? widget.account.accountName
                            : widget.account.issuer,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.account.accountName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  TotpGenerator.formattedCode(widget.account, now),
                  style: TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Hairline(),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.qr_code_2_outlined),
              title: Text(l10n.showQr),
              onTap: () async {
                await AppHaptics.selection();
                if (context.mounted) {
                  await showAccountQrSheet(context, widget.account);
                }
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.tune_outlined),
              title: Text(l10n.accountDetails),
              onTap: () async {
                await AppHaptics.selection();
                setState(() => _editing = true);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              title: Text(
                l10n.delete,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: () async {
                await AppHaptics.light();
                setState(() => _confirmDelete = !_confirmDelete);
              },
            ),
            if (_confirmDelete) ...<Widget>[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(l10n.deleteConfirmTitle, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(l10n.deleteConfirmBody, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _confirmDelete = false),
                            child: Text(l10n.cancel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: theme.colorScheme.error,
                              foregroundColor: theme.colorScheme.onError,
                            ),
                            onPressed: _delete,
                            child: Text(l10n.confirm),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
