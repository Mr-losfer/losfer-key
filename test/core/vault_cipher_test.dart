import 'package:flutter_test/flutter_test.dart';
import 'package:losfer_key/core/crypto/vault_cipher.dart';
import 'package:losfer_key/features/vault/domain/otp_account.dart';

void main() {
  const iterations = 1000;
  const password = 'correct horse battery staple';

  List<OtpAccount> sample() => <OtpAccount>[
        const OtpAccount(
          id: '1',
          issuer: 'Google',
          accountName: 'alice@gmail.com',
          secret: 'JBSWY3DPEHPK3PXP',
        ),
        const OtpAccount(
          id: '2',
          issuer: 'GitHub',
          accountName: 'octocat',
          secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
          algorithm: OtpAlgorithm.sha256,
          digits: 8,
          period: 60,
        ),
      ];

  test('encrypt and decrypt round trip preserves all fields', () async {
    final envelope = await VaultCipher.create(
      sample(),
      password,
      iterations: iterations,
    );
    final decoded = await VaultCipher.decrypt(
      envelope,
      password,
      iterations: iterations,
    );
    expect(decoded, hasLength(2));
    expect(decoded.first.issuer, 'Google');
    expect(decoded.last.algorithm, OtpAlgorithm.sha256);
    expect(decoded.last.digits, 8);
    expect(decoded.last.period, 60);
  });

  test('wrong master password cannot unwrap the vault', () async {
    final envelope = await VaultCipher.create(
      sample(),
      password,
      iterations: iterations,
    );
    await expectLater(
      VaultCipher.decrypt(envelope, 'wrong password', iterations: iterations),
      throwsA(anything),
    );
  });

  test('tampered ciphertext fails authentication', () async {
    final envelope = await VaultCipher.create(
      sample(),
      password,
      iterations: iterations,
    );
    final tamperedBytes = List<int>.from(envelope.ciphertext);
    tamperedBytes[4] ^= 0xFF;
    final tampered = VaultEnvelope(
      version: envelope.version,
      salt: envelope.salt,
      wrappedKey: envelope.wrappedKey,
      wrappedNonce: envelope.wrappedNonce,
      ciphertext: tamperedBytes,
      nonce: envelope.nonce,
      updatedAt: envelope.updatedAt,
    );
    await expectLater(
      VaultCipher.decrypt(tampered, password, iterations: iterations),
      throwsA(anything),
    );
  });

  test('seal with the same vault key allows adding accounts', () async {
    final envelope = await VaultCipher.create(
      sample(),
      password,
      iterations: iterations,
    );
    final key = await VaultCipher.unwrapVaultKey(
      envelope,
      password,
      iterations: iterations,
    );
    final updated = <OtpAccount>[
      ...sample(),
      const OtpAccount(
        id: '3',
        issuer: 'AWS',
        accountName: 'dev',
        secret: 'JBSWY3DPEHPK3PXP',
      ),
    ];
    final sealed = await VaultCipher.seal(envelope, updated, key);
    final decoded = await VaultCipher.open(sealed, key);
    expect(decoded, hasLength(3));
  });

  test('envelope JSON serialization round trip', () async {
    final envelope = await VaultCipher.create(
      sample(),
      password,
      iterations: iterations,
    );
    final restored = VaultEnvelope.fromJsonString(envelope.toJsonString());
    expect(restored.salt, envelope.salt);
    expect(restored.ciphertext, envelope.ciphertext);
    final decoded = await VaultCipher.decrypt(
      restored,
      password,
      iterations: iterations,
    );
    expect(decoded, hasLength(2));
  });
}
