import 'dart:async';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/crypto/vault_cipher.dart';
import '../data/secure_vault_store.dart';
import '../domain/otp_account.dart';

enum VaultStatus { initializing, setup, locked, unlocked }

class VaultSession {
  const VaultSession({
    required this.status,
    this.envelope,
    this.accounts = const <OtpAccount>[],
    this.vaultKey,
  });

  final VaultStatus status;
  final VaultEnvelope? envelope;
  final List<OtpAccount> accounts;
  final SecretKey? vaultKey;

  bool get isUnlocked => status == VaultStatus.unlocked && vaultKey != null;

  VaultSession copyWith({
    VaultStatus? status,
    VaultEnvelope? envelope,
    List<OtpAccount>? accounts,
    SecretKey? vaultKey,
    bool clearKey = false,
  }) {
    return VaultSession(
      status: status ?? this.status,
      envelope: envelope ?? this.envelope,
      accounts: accounts ?? this.accounts,
      vaultKey: clearKey ? null : (vaultKey ?? this.vaultKey),
    );
  }
}

final secureVaultStoreProvider = Provider<SecureVaultStore>(
  (ref) => SecureVaultStore(),
);

final localAuthProvider = Provider<LocalAuthentication>(
  (ref) => LocalAuthentication(),
);

final vaultControllerProvider =
    StateNotifierProvider<VaultController, VaultSession>((ref) {
  return VaultController(
    store: ref.read(secureVaultStoreProvider),
    auth: ref.read(localAuthProvider),
  );
});

class VaultController extends StateNotifier<VaultSession> {
  VaultController({required this.store, required this.auth})
      : super(const VaultSession(status: VaultStatus.initializing));

  final SecureVaultStore store;
  final LocalAuthentication auth;

  /// Kept in memory only for the lifetime of an unlocked session so silent
  /// GitHub syncs do not require re-entering the master password.
  String? sessionPassword;

  Future<void> initialize() async {
    final raw = await store.read(SecureVaultStore.envelopeKey);
    if (raw == null || raw.isEmpty) {
      state = const VaultSession(status: VaultStatus.setup);
      return;
    }
    try {
      state = VaultSession(
        status: VaultStatus.locked,
        envelope: VaultEnvelope.fromJsonString(raw),
      );
    } on Object {
      state = const VaultSession(status: VaultStatus.setup);
    }
  }

  Future<bool> isBiometricEnabled() async {
    return await store.read(SecureVaultStore.biometricKey) == '1';
  }

  Future<bool> canUseBiometrics() async {
    try {
      return await auth.canCheckBiometrics &&
          await auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  Future<void> createVault(String password) async {
    final envelope = await VaultCipher.create(const <OtpAccount>[], password);
    final key = await VaultCipher.unwrapVaultKey(envelope, password);
    await _persist(envelope);
    sessionPassword = password;
    state = VaultSession(
      status: VaultStatus.unlocked,
      envelope: envelope,
      accounts: const <OtpAccount>[],
      vaultKey: key,
    );
  }

  Future<bool> unlockWithPassword(String password) async {
    final envelope = state.envelope;
    if (envelope == null) return false;
    try {
      final key = await VaultCipher.unwrapVaultKey(envelope, password);
      final accounts = await VaultCipher.open(envelope, key);
      sessionPassword = password;
      state = VaultSession(
        status: VaultStatus.unlocked,
        envelope: envelope,
        accounts: accounts,
        vaultKey: key,
      );
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> unlockWithBiometrics({required String localizedReason}) async {
    final envelope = state.envelope;
    if (envelope == null) return false;
    final authenticated = await auth.authenticate(
      localizedReason: localizedReason,
      options: const AuthenticationOptions(
        biometricOnly: true,
        stickyAuth: true,
        useErrorDialogs: true,
      ),
    );
    if (!authenticated) return false;
    final encoded = await store.read(SecureVaultStore.deviceKey);
    if (encoded == null || encoded.isEmpty) return false;
    try {
      final key = VaultCipher.decodeKey(encoded);
      final accounts = await VaultCipher.open(envelope, key);
      state = VaultSession(
        status: VaultStatus.unlocked,
        envelope: envelope,
        accounts: accounts,
        vaultKey: key,
      );
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      final key = state.vaultKey;
      if (key == null) return;
      await store.write(SecureVaultStore.deviceKey, await VaultCipher.encodeKey(key));
      await store.write(SecureVaultStore.biometricKey, '1');
    } else {
      await store.delete(SecureVaultStore.deviceKey);
      await store.delete(SecureVaultStore.biometricKey);
    }
  }

  Future<VaultEnvelope> _reseal(List<OtpAccount> accounts) async {
    final envelope = state.envelope;
    final key = state.vaultKey;
    if (envelope == null || key == null) {
      throw StateError('Vault is locked');
    }
    final next = await VaultCipher.seal(envelope, accounts, key);
    await _persist(next);
    state = state.copyWith(envelope: next, accounts: accounts);
    return next;
  }

  Future<void> _persist(VaultEnvelope envelope) {
    return store.write(SecureVaultStore.envelopeKey, envelope.toJsonString());
  }

  Future<void> addAccount(OtpAccount account) {
    return _reseal(<OtpAccount>[...state.accounts, account]);
  }

  Future<void> updateAccount(OtpAccount account) {
    final next = state.accounts
        .map((a) => a.id == account.id ? account : a)
        .toList(growable: false);
    return _reseal(next);
  }

  Future<void> deleteAccount(String id) {
    final next = state.accounts.where((a) => a.id != id).toList(growable: false);
    return _reseal(next);
  }

  /// Merges a remote encrypted vault into the local one, keeping accounts from
  /// both sides so multiple devices never overwrite each other.
  Future<void> mergeRemote(VaultEnvelope remote, String masterPassword) async {
    final remoteKey = await VaultCipher.unwrapVaultKey(remote, masterPassword);
    final remoteAccounts = await VaultCipher.open(remote, remoteKey);
    final localAccounts = state.accounts;
    final byId = <String, OtpAccount>{
      for (final account in localAccounts) account.id: account,
      for (final account in remoteAccounts) account.id: account,
    };
    final merged = byId.values.toList(growable: false);
    final base = state.envelope ?? remote;
    final sealed = await VaultCipher.seal(base, merged, remoteKey);
    await _persist(sealed);
    state = VaultSession(
      status: VaultStatus.unlocked,
      envelope: sealed,
      accounts: merged,
      vaultKey: remoteKey,
    );
    if (await isBiometricEnabled()) {
      await store.write(SecureVaultStore.deviceKey, await VaultCipher.encodeKey(remoteKey));
    }
  }

  void lock() {
    sessionPassword = null;
    if (state.status == VaultStatus.unlocked) {
      state = state.copyWith(
        status: VaultStatus.locked,
        accounts: const <OtpAccount>[],
        clearKey: true,
      );
    }
  }

  /// Used only by tests to inject an unlocked session.
  void debugSetSession(VaultSession session) => state = session;
}

/// Ticks once per second while the vault is unlocked.
final clockProvider = StateNotifierProvider<ClockNotifier, int>((ref) {
  return ClockNotifier();
});

class ClockNotifier extends StateNotifier<int> {
  ClockNotifier() : super(DateTime.now().millisecondsSinceEpoch ~/ 1000) {
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => tick());
  }

  Timer? _timer;

  void tick() {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (now != state) state = now;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
