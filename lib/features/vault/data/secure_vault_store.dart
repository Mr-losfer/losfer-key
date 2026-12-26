import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage for the encrypted vault envelope, the biometric-gated
/// device key, and the user's GitHub personal access token.
class SecureVaultStore {
  SecureVaultStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String envelopeKey = 'losfer_key.envelope';
  static const String deviceKey = 'losfer_key.device_key';
  static const String githubTokenKey = 'losfer_key.github_token';
  static const String githubRepoKey = 'losfer_key.github_repo';
  static const String biometricKey = 'losfer_key.biometric';
  static const String lastSyncKey = 'losfer_key.last_sync';
  static const String autoSyncKey = 'losfer_key.auto_sync';

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) => _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);
}
