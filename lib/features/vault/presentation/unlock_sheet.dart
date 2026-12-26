import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../../vault/providers/vault_provider.dart';

/// Unlock or first-time master password setup, presented as a fluid sheet.
Future<void> showUnlockSheet(BuildContext context, VaultStatus status) async {
  await showFluidSheet<void>(
    context,
    (_) => UnlockSheet(status: status),
    dismissible: false,
  );
}

class UnlockSheet extends ConsumerStatefulWidget {
  const UnlockSheet({super.key, required this.status});

  final VaultStatus status;

  @override
  ConsumerState<UnlockSheet> createState() => _UnlockSheetState();
}

class _UnlockSheetState extends ConsumerState<UnlockSheet> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _busy = false;
  bool _obscure = true;

  bool get _isSetup => widget.status == VaultStatus.setup;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final vault = ref.read(vaultControllerProvider.notifier);
    final password = _password.text;

    if (_isSetup) {
      if (password.length < 8) {
        await AppHaptics.alert();
        setState(() => _error = l10n.passwordTooShort);
        return;
      }
      if (password != _confirm.text) {
        await AppHaptics.alert();
        setState(() => _error = l10n.passwordMismatch);
        return;
      }
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ok = _isSetup
          ? await _create(vault, password)
          : await vault.unlockWithPassword(password);
      if (!mounted) return;
      if (ok) {
        await AppHaptics.confirm();
        if (mounted) FluidSheetHost.of(context).close();
      } else {
        await AppHaptics.alert();
        setState(() => _error = l10n.wrongPassword);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _create(VaultController vault, String password) async {
    await vault.createVault(password);
    return true;
  }

  Future<void> _biometric() async {
    final l10n = AppLocalizations.of(context)!;
    final vault = ref.read(vaultControllerProvider.notifier);
    setState(() => _busy = true);
    final ok = await vault.unlockWithBiometrics(localizedReason: l10n.unlockVault);
    if (!mounted) return;
    if (ok) {
      await AppHaptics.confirm();
      if (mounted) FluidSheetHost.of(context).close();
    } else {
      await AppHaptics.alert();
      setState(() => _error = l10n.wrongPassword);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasBiometric = ref.watch(vaultControllerProvider).envelope != null &&
        (ref.watch(_biometricAvailabilityProvider).valueOrNull ?? false);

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
            title: _isSetup ? l10n.createVault : l10n.unlockVault,
            subtitle: _isSetup ? l10n.createVaultSubtitle : l10n.enterMasterPassword,
          ),
          TextField(
            controller: _password,
            focusNode: _focus,
            obscureText: _obscure,
            textInputAction: _isSetup ? TextInputAction.next : TextInputAction.done,
            onChanged: (_) => AppHaptics.selection(),
            onSubmitted: (_) => _isSetup ? FocusScope.of(context).nextFocus() : _submit(),
            decoration: InputDecoration(
              labelText: l10n.masterPassword,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          if (_isSetup) ...<Widget>[
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(labelText: l10n.confirmMasterPassword),
            ),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isSetup ? l10n.create : l10n.unlock),
          ),
          if (hasBiometric) ...<Widget>[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : _biometric,
              icon: const Icon(Icons.fingerprint_outlined, size: 19),
              label: Text(l10n.biometricUnlock),
            ),
          ],
          const SizedBox(height: 16),
          const Hairline(),
        ],
      ),
    );
  }
}

final _biometricAvailabilityProvider = FutureProvider<bool>((ref) async {
  return await ref.read(vaultControllerProvider.notifier).canUseBiometrics() &&
      await ref.read(vaultControllerProvider.notifier).isBiometricEnabled();
});
