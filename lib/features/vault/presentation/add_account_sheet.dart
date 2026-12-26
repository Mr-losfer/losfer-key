import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../shared/widgets/fluid_sheet.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../domain/otp_account.dart';
import '../providers/vault_provider.dart';
import 'account_form.dart';

Future<OtpAccount?> showAddAccountSheet(
  BuildContext context, {
  bool startWithScanner = true,
}) {
  return showFluidSheet<OtpAccount>(
    context,
    (_) => AddAccountSheet(startWithScanner: startWithScanner),
    dismissible: true,
  );
}

class AddAccountSheet extends ConsumerStatefulWidget {
  const AddAccountSheet({super.key, required this.startWithScanner});

  final bool startWithScanner;

  @override
  ConsumerState<AddAccountSheet> createState() => _AddAccountSheetState();
}

class _AddAccountSheetState extends ConsumerState<AddAccountSheet> {
  late bool _scanMode = widget.startWithScanner;
  final _issuer = TextEditingController();
  final _account = TextEditingController();
  final _secret = TextEditingController();
  OtpAlgorithm _algorithm = OtpAlgorithm.sha1;
  int _digits = 6;
  int _period = 30;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _issuer.dispose();
    _account.dispose();
    _secret.dispose();
    super.dispose();
  }

  Future<void> _saveManual() async {
    final l10n = AppLocalizations.of(context)!;
    final secret = _secret.text.trim();
    try {
      final normalized = TotpGenerator.normalizeSecret(secret);
      TotpGenerator.decodeSecret(normalized);
      if (normalized.isEmpty) throw const FormatException('empty');
    } on Object {
      await AppHaptics.alert();
      setState(() => _error = l10n.invalidSecret);
      return;
    }

    final account = OtpAccount(
      id: OtpAccount.newId(),
      issuer: _issuer.text.trim(),
      accountName: _account.text.trim().isEmpty
          ? _issuer.text.trim()
          : _account.text.trim(),
      secret: TotpGenerator.normalizeSecret(secret),
      algorithm: _algorithm,
      digits: _digits,
      period: _period,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    setState(() => _busy = true);
    try {
      await ref.read(vaultControllerProvider.notifier).addAccount(account);
      await AppHaptics.confirm();
      if (mounted) FluidSheetHost.of(context).close(account);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _acceptScanned(String raw) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final account = OtpAccount.fromUri(raw);
      await ref.read(vaultControllerProvider.notifier).addAccount(account);
      await AppHaptics.confirm();
      if (mounted) FluidSheetHost.of(context).close(account);
      return true;
    } on Object {
      await AppHaptics.alert();
      if (mounted) setState(() => _error = l10n.invalidSecret);
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          SheetHeader(title: l10n.addAccountTitle),
          _ModeSwitch(
            scanLabel: l10n.scanQr,
            manualLabel: l10n.manualEntry,
            isScan: _scanMode,
            onChanged: (value) async {
              await AppHaptics.selection();
              setState(() {
                _scanMode = value;
                _error = null;
              });
            },
          ),
          const SizedBox(height: 20),
          if (_scanMode)
            _ScannerView(
              hint: l10n.scanHint,
              onDetected: _acceptScanned,
            )
          else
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
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (!_scanMode) ...<Widget>[
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _busy ? null : _saveManual,
              child: Text(l10n.save),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.scanLabel,
    required this.manualLabel,
    required this.isScan,
    required this.onChanged,
  });

  final String scanLabel;
  final String manualLabel;
  final bool isScan;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SegmentButton(
              label: scanLabel,
              selected: isScan,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: manualLabel,
              selected: !isScan,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: AppMotion.tap,
      curve: AppMotion.quartOut,
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: selected
            ? Border.all(color: theme.dividerColor)
            : Border.all(color: Colors.transparent),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScannerView extends StatefulWidget {
  const _ScannerView({required this.hint, required this.onDetected});

  final String hint;
  final Future<bool> Function(String) onDetected;

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  final _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            MobileScanner(
              controller: _controller,
              onDetect: (capture) async {
                if (_handled) return;
                final raw = capture.barcodes.firstOrNull?.rawValue;
                if (raw == null) return;
                _handled = true;
                await _controller.stop();
                final ok = await widget.onDetected(raw);
                if (!ok && mounted) {
                  _handled = false;
                  await _controller.start();
                }
              },
            ),
            CustomPaint(painter: _ScannerFramePainter()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    widget.hint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.ink,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 200,
      height: 200,
    );
    final paint = Paint()
      ..color = AppColors.brass
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const corner = 24;
    final r = rect;
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.top + corner)
        ..lineTo(r.left, r.top)
        ..lineTo(r.left + corner, r.top),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.right - corner, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right, r.top + corner),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.left, r.bottom - corner)
        ..lineTo(r.left, r.bottom)
        ..lineTo(r.left + corner, r.bottom),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(r.right - corner, r.bottom)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.right, r.bottom - corner),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
