import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/vault_cipher.dart';
import '../../vault/data/secure_vault_store.dart';
import '../../vault/providers/vault_provider.dart';
import '../data/github_vault_api.dart';

class SyncException implements Exception {
  const SyncException(this.message);

  final String message;

  @override
  String toString() => message;
}

enum SyncPhase { idle, syncing, success, error }

class SyncState {
  const SyncState({
    this.token,
    this.repoSlug,
    this.lastSynced,
    this.autoSync = true,
    this.phase = SyncPhase.idle,
    this.message,
  });

  final String? token;
  final String? repoSlug;
  final int? lastSynced;
  final bool autoSync;
  final SyncPhase phase;
  final String? message;

  bool get isConfigured =>
      token != null && token!.isNotEmpty && repoSlug != null && repoSlug!.isNotEmpty;

  SyncState copyWith({
    String? token,
    String? repoSlug,
    int? lastSynced,
    bool? autoSync,
    SyncPhase? phase,
    String? message,
    bool clearToken = false,
    bool clearRepo = false,
    bool clearLastSynced = false,
  }) {
    return SyncState(
      token: clearToken ? null : (token ?? this.token),
      repoSlug: clearRepo ? null : (repoSlug ?? this.repoSlug),
      lastSynced: clearLastSynced ? null : (lastSynced ?? this.lastSynced),
      autoSync: autoSync ?? this.autoSync,
      phase: phase ?? this.phase,
      message: message,
    );
  }
}

final githubVaultApiProvider = Provider<GitHubVaultApi>(
  (ref) => GitHubVaultApi(),
);

final syncControllerProvider =
    StateNotifierProvider<SyncController, SyncState>((ref) {
  return SyncController(
    api: ref.read(githubVaultApiProvider),
    store: ref.read(secureVaultStoreProvider),
    vault: ref.read(vaultControllerProvider.notifier),
  );
});

class SyncController extends StateNotifier<SyncState> {
  SyncController({
    required this.api,
    required this.store,
    required this.vault,
  }) : super(const SyncState());

  final GitHubVaultApi api;
  final SecureVaultStore store;
  final VaultController vault;

  Future<void> initialize() async {
    final token = await store.read(SecureVaultStore.githubTokenKey);
    final repo = await store.read(SecureVaultStore.githubRepoKey);
    final lastSync = await store.read(SecureVaultStore.lastSyncKey);
    final autoSync = await store.read(SecureVaultStore.autoSyncKey);
    state = state.copyWith(
      token: (token == null || token.isEmpty) ? null : token,
      repoSlug: (repo == null || repo.isEmpty) ? null : repo,
      lastSynced: int.tryParse(lastSync ?? ''),
      autoSync: autoSync != '0',
    );
  }

  Future<void> configure(String token, String repoSlug) async {
    final parts = parseRepoSlug(repoSlug);
    final normalized = '${parts.owner}/${parts.repo}';
    await api.verifyPrivateRepo(
      token: token.trim(),
      owner: parts.owner,
      repo: parts.repo,
    );
    await store.write(SecureVaultStore.githubTokenKey, token.trim());
    await store.write(SecureVaultStore.githubRepoKey, normalized);
    state = state.copyWith(
      token: token.trim(),
      repoSlug: normalized,
      clearLastSynced: true,
    );
  }

  Future<void> disconnect() async {
    await store.delete(SecureVaultStore.githubTokenKey);
    await store.delete(SecureVaultStore.githubRepoKey);
    await store.delete(SecureVaultStore.lastSyncKey);
    state = state.copyWith(
      clearToken: true,
      clearRepo: true,
      clearLastSynced: true,
    );
  }

  Future<void> setAutoSync(bool enabled) async {
    await store.write(SecureVaultStore.autoSyncKey, enabled ? '1' : '0');
    state = state.copyWith(autoSync: enabled);
  }

  Future<void> syncNow({String? masterPassword}) async {
    final session = vault.state;
    final local = session.envelope;
    if (!state.isConfigured || state.token == null || state.repoSlug == null) {
      throw const SyncException('未配置 GitHub 私有仓库');
    }
    if (local == null || !session.isUnlocked) {
      throw const SyncException('保险库未解锁');
    }
    final password = masterPassword ?? vault.sessionPassword;
    if (password == null || password.isEmpty) {
      throw const SyncException('需要主密码才能同步');
    }

    state = state.copyWith(phase: SyncPhase.syncing, message: null);
    try {
      final parts = parseRepoSlug(state.repoSlug!);
      final remote = await api.fetch(
        token: state.token!,
        owner: parts.owner,
        repo: parts.repo,
      );

      var envelope = local;
      String? sha = remote?.sha;
      if (remote != null) {
        await VaultCipher.unwrapVaultKey(remote.envelope, password);
        if (remote.envelope.updatedAt > local.updatedAt) {
          await vault.mergeRemote(remote.envelope, password);
          envelope = vault.state.envelope ?? local;
        }
      }

      await api.push(
        token: state.token!,
        owner: parts.owner,
        repo: parts.repo,
        envelope: envelope,
        sha: sha,
      );

      final now = DateTime.now().millisecondsSinceEpoch;
      await store.write(SecureVaultStore.lastSyncKey, '$now');
      state = state.copyWith(lastSynced: now, phase: SyncPhase.success);
    } on GitHubVaultException catch (e) {
      state = state.copyWith(phase: SyncPhase.error, message: e.message);
      throw SyncException(e.message);
    } on Object catch (e) {
      state = state.copyWith(phase: SyncPhase.error, message: e.toString());
      throw SyncException(e.toString());
    }
  }
}
