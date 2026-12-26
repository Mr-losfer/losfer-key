import 'package:flutter_test/flutter_test.dart';
import 'package:losfer_key/features/vault/domain/otp_account.dart';

void main() {
  group('RFC 6238 TOTP vectors', () {
    test('SHA1 8-digit code at t=59', () {
      expect(
        TotpGenerator.code(
          base32Secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
          timestampSeconds: 59,
          digits: 8,
          algorithm: OtpAlgorithm.sha1,
        ),
        94287082,
      );
    });

    test('SHA256 8-digit code at t=59', () {
      expect(
        TotpGenerator.code(
          base32Secret:
              'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA',
          timestampSeconds: 59,
          digits: 8,
          algorithm: OtpAlgorithm.sha256,
        ),
        46119246,
      );
    });

    test('SHA512 8-digit code at t=59', () {
      expect(
        TotpGenerator.code(
          base32Secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ'
              'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNA',
          timestampSeconds: 59,
          digits: 8,
          algorithm: OtpAlgorithm.sha512,
        ),
        90693936,
      );
    });

    test('6-digit codes are zero padded', () {
      final account = const OtpAccount(
        id: '1',
        issuer: 'Example',
        accountName: 'alice@example.com',
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      );
      expect(TotpGenerator.formattedCode(account, 59), hasLength(6));
      expect(TotpGenerator.remainingSeconds(59, 30), 1);
      expect(TotpGenerator.remainingFraction(30, 30), closeTo(1.0, 0.0001));
    });
  });

  group('otpauth URI', () {
    test('round trips issuer, account, algorithm, digits and period', () {
      final original = const OtpAccount(
        id: 'abc',
        issuer: 'Google',
        accountName: 'alice@gmail.com',
        secret: 'JBSWY3DPEHPK3PXP',
        algorithm: OtpAlgorithm.sha256,
        digits: 8,
        period: 60,
      );
      final parsed = OtpAccount.fromUri(original.toUri());
      expect(parsed.issuer, 'Google');
      expect(parsed.accountName, 'alice@gmail.com');
      expect(parsed.secret, 'JBSWY3DPEHPK3PXP');
      expect(parsed.algorithm, OtpAlgorithm.sha256);
      expect(parsed.digits, 8);
      expect(parsed.period, 60);
    });

    test('accepts secret with spaces and lowercase', () {
      final account = OtpAccount.fromUri(
        'otpauth://totp/Example:bob?secret=jbsw%20y3dp%20ehpk%203pxp&issuer=Example',
      );
      expect(account.secret, 'JBSWY3DPEHPK3PXP');
      expect(account.accountName, 'bob');
    });

    test('rejects invalid base32 secret and non-totp URIs', () {
      expect(
        () => OtpAccount.fromUri('otpauth://totp/A:b?secret=INVALID!'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => OtpAccount.fromUri('otpauth://hotp/A:b?secret=JBSWY3DPEHPK3PXP'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
