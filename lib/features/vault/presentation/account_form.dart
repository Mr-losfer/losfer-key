import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../domain/otp_account.dart';

/// Shared form for creating and editing a TOTP account.
class AccountForm extends StatelessWidget {
  const AccountForm({
    super.key,
    required this.issuer,
    required this.account,
    required this.secret,
    required this.algorithm,
    required this.digits,
    required this.period,
    required this.onAlgorithmChanged,
    required this.onDigitsChanged,
    required this.onPeriodChanged,
  });

  final TextEditingController issuer;
  final TextEditingController account;
  final TextEditingController secret;
  final OtpAlgorithm algorithm;
  final int digits;
  final int period;
  final ValueChanged<OtpAlgorithm> onAlgorithmChanged;
  final ValueChanged<int> onDigitsChanged;
  final ValueChanged<int> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextField(
          controller: issuer,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.issuer),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: account,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.accountName),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: secret,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          decoration: InputDecoration(labelText: l10n.secret),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            Expanded(
              child: DropdownButtonFormField<OtpAlgorithm>(
                value: algorithm,
                decoration: InputDecoration(labelText: l10n.algorithm),
                items: OtpAlgorithm.values
                    .map(
                      (a) => DropdownMenuItem<OtpAlgorithm>(
                        value: a,
                        child: Text(a.uriName),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onAlgorithmChanged(v);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: digits,
                decoration: InputDecoration(labelText: l10n.digits),
                items: const <DropdownMenuItem<int>>[
                  DropdownMenuItem<int>(value: 6, child: Text('6')),
                  DropdownMenuItem<int>(value: 8, child: Text('8')),
                ],
                onChanged: (v) {
                  if (v != null) onDigitsChanged(v);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<int>(
                value: period,
                decoration: InputDecoration(labelText: l10n.period),
                items: const <DropdownMenuItem<int>>[
                  DropdownMenuItem<int>(value: 30, child: Text('30 s')),
                  DropdownMenuItem<int>(value: 60, child: Text('60 s')),
                ],
                onChanged: (v) {
                  if (v != null) onPeriodChanged(v);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
