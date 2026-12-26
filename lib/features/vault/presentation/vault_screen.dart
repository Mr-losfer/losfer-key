import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../shared/widgets/code_ring.dart';
import '../../../shared/widgets/otp_tile.dart';
import '../../../shared/widgets/sheet_scaffold.dart';
import '../../sync/presentation/sync_sheet.dart';
import '../../sync/providers/sync_provider.dart';
import '../../update/presentation/update_sheet.dart';
import '../../update/providers/update_provider.dart';
import '../domain/otp_account.dart';
import '../presentation/account_sheet.dart';
import '../presentation/add_account_sheet.dart';
import '../presentation/unlock_sheet.dart';
import '../providers/vault_provider.dart';

class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen> {
  String? _selectedId;
  String _query = '';
  bool _unlockSheetOpen = false;
  bool _updateSheetOpen = false;
  Timer? _syncDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    await ref.read(vaultControllerProvider.notifier).initialize();
    await ref.read(syncControllerProvider.notifier).initialize();
    await _checkForUpdate();
  }

  Future<void> _checkForUpdate() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    await ref.read(updateControllerProvider.notifier).check(
          currentVersion: info.version,
          currentBuildNumber: int.tryParse(info.buildNumber) ?? 1,
        );
  }

  void _scheduleAutoSync() {
    final sync = ref.read(syncControllerProvider);
    final vault = ref.read(vaultControllerProvider.notifier);
    if (!sync.isConfigured || !sync.autoSync || vault.sessionPassword == null) {
      return;
    }
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 700), () async {
      if (!mounted) return;
      try {
        await ref.read(syncControllerProvider.notifier).syncNow();
      } on SyncException {
        // Silent background sync; status indicator reflects the error.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(vaultControllerProvider);
    final now = ref.watch(clockProvider);
    final sync = ref.watch(syncControllerProvider);
    final themeMode = ref.watch(themeModeProvider);

    ref.listen<VaultSession>(vaultControllerProvider, (previous, next) {
      if (next.status == VaultStatus.setup || next.status == VaultStatus.locked) {
        _openUnlockSheet(next.status);
      }
      if (next.isUnlocked &&
          previous?.envelope?.updatedAt != next.envelope?.updatedAt) {
        _scheduleAutoSync();
      }
    });

    ref.listen<UpdateState>(updateControllerProvider, (_, next) {
      if (next.shouldShow && !_updateSheetOpen) {
        _openUpdateSheet(next);
      }
    });

    final accounts = session.accounts;
    final focused = <OtpAccount>[
      ...accounts.where((a) => a.id == _selectedId),
      ...accounts.where((a) => a.id != _selectedId),
    ];
    final primary = focused.isNotEmpty ? focused.first : null;
    final filtered = _query.trim().isEmpty
        ? accounts
        : accounts
            .where(
              (a) =>
                  a.issuer.toLowerCase().contains(_query.toLowerCase()) ||
                  a.accountName.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 16, 0),
                child: Row(
                  children: <Widget>[
                    _BrandMark(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.appTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              letterSpacing: 0.4,
                            ),
                      ),
                    ),
                    IconButton(
                      tooltip: themeMode == ThemeMode.dark
                          ? 'Light mode'
                          : 'Dark mode',
                      onPressed: () async {
                        await AppHaptics.selection();
                        await ref.read(themeModeProvider.notifier).toggle();
                      },
                      icon: Icon(
                        themeMode == ThemeMode.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.syncTitle,
                      onPressed: () async {
                        await AppHaptics.selection();
                        if (context.mounted) await showSyncSheet(context);
                      },
                      icon: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          const Icon(Icons.cloud_outlined, size: 21),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: StatusDot(
                              color: !sync.isConfigured
                                  ? Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                      .withValues(alpha: 0.45)
                                  : sync.phase == SyncPhase.error
                                      ? Theme.of(context).colorScheme.error
                                      : AppColors.sage,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.lock,
                      onPressed: () async {
                        await AppHaptics.light();
                        ref.read(vaultControllerProvider.notifier).lock();
                      },
                      icon: const Icon(Icons.lock_outlined, size: 20),
                    ),
                  ],
                ),
              ),
            ),
            if (session.isUnlocked && primary != null) ...<Widget>[
              SliverToBoxAdapter(
                child: _FocusSection(
                  account: primary,
                  code: TotpGenerator.formattedCode(primary, now),
                  remainingSeconds:
                      TotpGenerator.remainingSeconds(now, primary.period),
                  fraction: TotpGenerator.remainingFraction(now, primary.period),
                  onCopy: () => _showCopied(l10n.copied),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        l10n.copyCode,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (focused.length > 1)
                        Row(
                          children: <Widget>[
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 32,
                              ),
                              icon: const Icon(Icons.chevron_left_rounded, size: 18),
                              onPressed: () async {
                                await AppHaptics.selection();
                                final index = focused.indexWhere(
                                  (a) => a.id == primary.id,
                                );
                                setState(() => _selectedId =
                                    focused[(index - 1 + focused.length) %
                                            focused.length]
                                        .id);
                              },
                            ),
                            IconButton(
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 32,
                              ),
                              icon: const Icon(Icons.chevron_right_rounded, size: 18),
                              onPressed: () async {
                                await AppHaptics.selection();
                                final index = focused.indexWhere(
                                  (a) => a.id == primary.id,
                                );
                                setState(() => _selectedId =
                                    focused[(index + 1) % focused.length].id);
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
            if (session.isUnlocked && accounts.length > 4) ...<Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 19),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
            if (session.isUnlocked && filtered.isNotEmpty)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final account = filtered[index];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Hairline(indent: 22),
                        OtpTile(
                          account: account,
                          code: TotpGenerator.formattedCode(account, now),
                          fraction:
                              TotpGenerator.remainingFraction(now, account.period),
                          remainingSeconds:
                              TotpGenerator.remainingSeconds(now, account.period),
                          onCopy: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    TotpGenerator.formattedCode(account, now),
                              ),
                            );
                            if (mounted) _showCopied(l10n.copied);
                          },
                          onOpen: () => showAccountSheet(context, account),
                        ),
                      ],
                    );
                  },
                  childCount: filtered.length,
                ),
              )
            else if (session.isUnlocked)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  title: _query.isEmpty ? l10n.emptyTitle : l10n.searchHint,
                  body: _query.isEmpty ? l10n.emptyBody : '',
                  addLabel: l10n.addAccount,
                  onAdd: () => _openAdd(context),
                ),
              )
            else
              const SliverFillRemaining(hasScrollBody: false, child: SizedBox()),
          ],
        ),
      ),
      floatingActionButton: session.isUnlocked
          ? FloatingActionButton(
              onPressed: () async {
                await AppHaptics.medium();
                if (context.mounted) _openAdd(context);
              },
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded),
            )
          : null,
    );
  }

  void _showCopied(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }

  Future<void> _openAdd(BuildContext context) async {
    final created = await showAddAccountSheet(context, startWithScanner: true);
    if (created != null && mounted) {
      setState(() => _selectedId = created.id);
    }
  }

  Future<void> _openUnlockSheet(VaultStatus status) async {
    if (_unlockSheetOpen || !mounted) return;
    _unlockSheetOpen = true;
    await showUnlockSheet(context, status);
    _unlockSheetOpen = false;
  }

  Future<void> _openUpdateSheet(UpdateState state) async {
    if (state.manifest == null || _updateSheetOpen || !mounted) return;
    _updateSheetOpen = true;
    await showUpdateSheet(
      context,
      manifest: state.manifest!,
      forced: state.isForced,
    );
    _updateSheetOpen = false;
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.brass.withValues(alpha: 0.6)),
        color: AppColors.brassWash,
      ),
      child: Center(
        child: CustomPaint(painter: _KeyMarkPainter()),
      ),
    );
  }
}

class _KeyMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brassBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c + const Offset(-3, -2), 3.2, paint);
    canvas.drawLine(c + const Offset(-0.5, 0.5), c + const Offset(6, 7), paint);
    canvas.drawLine(c + const Offset(3.5, 4.5), c + const Offset(6, 2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FocusSection extends StatelessWidget {
  const _FocusSection({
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
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: CodeRing(
          account: account,
          code: code,
          remainingSeconds: remainingSeconds,
          fraction: fraction,
          onCopy: onCopy,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.body,
    required this.addLabel,
    required this.onAdd,
  });

  final String title;
  final String body;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.qr_code_2_outlined,
              size: 44,
              color: theme.colorScheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 18),
            Text(title, style: theme.textTheme.titleLarge),
            if (body.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 22),
            OutlinedButton(onPressed: onAdd, child: Text(addLabel)),
          ],
        ),
      ),
    );
  }
}
