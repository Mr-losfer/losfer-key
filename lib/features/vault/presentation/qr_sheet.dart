import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../domain/otp_account.dart';

Future<void> showAccountQrSheet(BuildContext context, OtpAccount account) {
  return showFluidSheet<void>(
    context,
    (_) => AccountQrSheet(account: account),
  );
}

class AccountQrSheet extends StatelessWidget {
  const AccountQrSheet({super.key, required this.account});

  final OtpAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uri = account.toUri();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SheetHeader(
            title: l10n.shareQrTitle,
            subtitle: l10n.shareQrHint,
            trailing: IconButton(
              onPressed: () => FluidSheetHost.of(context).close(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF9F3),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.brass.withValues(alpha: 0.45)),
              ),
              child: QrImageView(
                data: uri,
                version: QrVersions.auto,
                size: 224,
                gapless: true,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF1C1E1A),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF1C1E1A),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            account.issuer.isEmpty ? account.accountName : account.issuer,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (account.accountName.isNotEmpty && account.issuer.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              account.accountName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () async {
              await AppHaptics.confirm();
              await Clipboard.setData(ClipboardData(text: uri));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.copied)),
                );
              }
            },
            icon: const Icon(Icons.content_copy_outlined, size: 18),
            label: Text(l10n.copyUri),
          ),
        ],
      ),
    );
  }
}
