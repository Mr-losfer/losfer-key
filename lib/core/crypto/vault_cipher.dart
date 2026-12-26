import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../core/constants.dart';
import '../../features/vault/domain/otp_account.dart';

/// Encrypted envelope shared by local secure storage and the user's private
/// GitHub repository. The master password never leaves the device.
class VaultEnvelope {
  const VaultEnvelope({
    required this.salt,
    required this.wrappedKey,
    required this.wrappedNonce,
    required this.ciphertext,
    required this.nonce,
    required this.updatedAt,
    this.version = 1,
  });

  final int version;
  final List<int> salt;
  final List<int> wrappedKey;
  final List<int> wrappedNonce;
  final List<int> ciphertext;
  final List<int> nonce;
  final int updatedAt;

  Map<String, Object?> toJson() => <String, Object?>{
        'v': version,
        'salt': base64Encode(salt),
        'wrappedKey': base64Encode(wrappedKey),
        'wrappedNonce': base64Encode(wrappedNonce),
        'ciphertext': base64Encode(ciphertext),
        'nonce': base64Encode(nonce),
        'updatedAt': updatedAt,
      };

  factory VaultEnvelope.fromJson(Map<String, Object?> json) {
    return VaultEnvelope(
      version: json['v'] as int? ?? 1,
      salt: base64Decode(json['salt'] as String? ?? ''),
      wrappedKey: base64Decode(json['wrappedKey'] as String? ?? ''),
      wrappedNonce: base64Decode(json['wrappedNonce'] as String? ?? ''),
      ciphertext: base64Decode(json['ciphertext'] as String? ?? ''),
      nonce: base64Decode(json['nonce'] as String? ?? ''),
      updatedAt: json['updatedAt'] as int? ?? 0,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory VaultEnvelope.fromJsonString(String raw) =>
      VaultEnvelope.fromJson(jsonDecode(raw) as Map<String, Object?>);
}

/// AES-256-GCM envelope encryption with PBKDF2-SHA256 key derivation.
abstract final class VaultCipher {
  static final AesGcm _aes = AesGcm.with256bits();

  static Pbkdf2 _pbkdf2(int iterations) => Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );

  static Future<SecretKey> deriveKek(
    String masterPassword,
    List<int> salt, {
    int iterations = AppConstants.pbkdf2Iterations,
  }) {
    return _pbkdf2(iterations).deriveKey(
      secretKey: SecretKey(utf8.encode(masterPassword)),
      nonce: salt,
    );
  }

  static List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256), growable: false);
  }

  static Future<List<int>> _seal(
    List<int> plaintext,
    SecretKey key,
    List<int> nonce,
  ) async {
    final box = await _aes.encrypt(plaintext, secretKey: key, nonce: nonce);
    return box.concatenation();
  }

  static Future<List<int>> _open(
    List<int> combined,
    SecretKey key,
  ) async {
    final box = SecretBox.fromConcatenation(
      combined,
      nonceLength: AppConstants.nonceBytes,
      macLength: 16,
    );
    return _aes.decrypt(box, secretKey: key);
  }

  static Future<SecretKey> unwrapVaultKey(
    VaultEnvelope envelope,
    String masterPassword, {
    int iterations = AppConstants.pbkdf2Iterations,
  }) async {
    final kek = await deriveKek(masterPassword, envelope.salt, iterations: iterations);
    final rawKey = await _open(envelope.wrappedKey, kek);
    return SecretKey(rawKey);
  }

  static Future<VaultEnvelope> create(
    List<OtpAccount> accounts,
    String masterPassword, {
    int iterations = AppConstants.pbkdf2Iterations,
  }) async {
    final salt = _randomBytes(16);
    final vaultKey = SecretKey(_randomBytes(AppConstants.keyBytes));
    final kek = await deriveKek(masterPassword, salt, iterations: iterations);
    final wrappedNonce = _randomBytes(AppConstants.nonceBytes);
    final nonce = _randomBytes(AppConstants.nonceBytes);
    final wrappedKey = await _seal(
      await vaultKey.extractBytes(),
      kek,
      wrappedNonce,
    );
    final payload = utf8.encode(
      jsonEncode(<String, Object?>{'accounts': accounts.map((a) => a.toJson()).toList()}),
    );
    final ciphertext = await _seal(payload, vaultKey, nonce);
    return VaultEnvelope(
      salt: salt,
      wrappedKey: wrappedKey,
      wrappedNonce: wrappedNonce,
      ciphertext: ciphertext,
      nonce: nonce,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Re-encrypts accounts with an already-unwrapped vault key (no password needed).
  static Future<VaultEnvelope> seal(
    VaultEnvelope previous,
    List<OtpAccount> accounts,
    SecretKey vaultKey,
  ) async {
    final nonce = _randomBytes(AppConstants.nonceBytes);
    final payload = utf8.encode(
      jsonEncode(<String, Object?>{'accounts': accounts.map((a) => a.toJson()).toList()}),
    );
    return VaultEnvelope(
      version: previous.version,
      salt: previous.salt,
      wrappedKey: previous.wrappedKey,
      wrappedNonce: previous.wrappedNonce,
      ciphertext: await _seal(payload, vaultKey, nonce),
      nonce: nonce,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  static Future<List<OtpAccount>> open(
    VaultEnvelope envelope,
    SecretKey vaultKey,
  ) async {
    final plain = await _open(envelope.ciphertext, vaultKey);
    final decoded = jsonDecode(utf8.decode(plain)) as Map<String, Object?>;
    final list = (decoded['accounts'] as List<Object?>? ?? <Object?>[])
        .whereType<Map<String, Object?>>()
        .map(OtpAccount.fromJson)
        .toList(growable: false);
    return list;
  }

  static Future<List<OtpAccount>> decrypt(
    VaultEnvelope envelope,
    String masterPassword, {
    int iterations = AppConstants.pbkdf2Iterations,
  }) async {
    final key = await unwrapVaultKey(envelope, masterPassword, iterations: iterations);
    return open(envelope, key);
  }

  static Future<String> encodeKey(SecretKey key) async =>
      base64Encode(await key.extractBytes());

  static SecretKey decodeKey(String encoded) => SecretKey(base64Decode(encoded));
}
