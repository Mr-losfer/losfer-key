import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:crypto/crypto.dart';

import '../../../../core/theme/app_colors.dart';

/// HMAC hash algorithm defined by RFC 6238.
enum OtpAlgorithm {
  sha1,
  sha256,
  sha512;

  String get uriName => name.toUpperCase();

  static OtpAlgorithm fromUri(String? value) {
    switch (value?.toUpperCase()) {
      case 'SHA256':
        return OtpAlgorithm.sha256;
      case 'SHA512':
        return OtpAlgorithm.sha512;
      default:
        return OtpAlgorithm.sha1;
    }
  }
}

/// Immutable authenticator account entry.
class OtpAccount {
  const OtpAccount({
    required this.id,
    required this.issuer,
    required this.accountName,
    required this.secret,
    this.algorithm = OtpAlgorithm.sha1,
    this.digits = 6,
    this.period = 30,
    this.createdAt = 0,
  });

  final String id;
  final String issuer;
  final String accountName;
  final String secret;
  final OtpAlgorithm algorithm;
  final int digits;
  final int period;
  final int createdAt;

  String get displayName => accountName.isEmpty ? issuer : accountName;

  String get accentSeed => '$issuer$accountName';

  Color get accentColor => AppColors.issuerAccents[
      accentSeed.codeUnits.fold<int>(0, (sum, c) => sum + c) %
          AppColors.issuerAccents.length];

  static String newId() => '${DateTime.now().microsecondsSinceEpoch}-'
      '${Random.secure().nextInt(1 << 30).toRadixString(16)}';

  /// Canonical otpauth:// URI used for QR export and import.
  String toUri() {
    final issuerPart = Uri.encodeComponent(issuer);
    final accountPart = Uri.encodeComponent(accountName);
    final label = issuer.isEmpty ? accountPart : '$issuerPart:$accountPart';
    final query = <String, String>{
      'secret': secret,
      if (issuer.isNotEmpty) 'issuer': issuer,
      'algorithm': algorithm.uriName,
      'digits': '$digits',
      'period': '$period',
    };
    final queryString = query.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return 'otpauth://totp/$label?$queryString';
  }

  factory OtpAccount.fromUri(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'otpauth') {
      throw const FormatException('Not an otpauth URI');
    }
    final type = uri.host.toLowerCase();
    if (type != 'totp') {
      throw const FormatException('Only TOTP is supported');
    }
    final secret = uri.queryParameters['secret'];
    if (secret == null || secret.isEmpty) {
      throw const FormatException('Missing secret');
    }
    final normalizedSecret = TotpGenerator.normalizeSecret(secret);
    TotpGenerator.decodeSecret(normalizedSecret);

    final rawLabel = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
    final label = Uri.decodeComponent(rawLabel);
    final colon = label.indexOf(':');
    final labelIssuer = colon >= 0 ? label.substring(0, colon) : '';
    final labelAccount = colon >= 0 ? label.substring(colon + 1) : label;
    final issuer = uri.queryParameters['issuer'] ?? labelIssuer;
    final accountName = labelAccount.isNotEmpty ? labelAccount : issuer;

    final digits = int.tryParse(uri.queryParameters['digits'] ?? '6') ?? 6;
    final period = int.tryParse(uri.queryParameters['period'] ?? '30') ?? 30;
    if (digits != 6 && digits != 8) {
      throw const FormatException('Digits must be 6 or 8');
    }
    if (period < 15 || period > 120) {
      throw const FormatException('Period out of range');
    }

    return OtpAccount(
      id: newId(),
      issuer: issuer,
      accountName: accountName,
      secret: normalizedSecret,
      algorithm: OtpAlgorithm.fromUri(uri.queryParameters['algorithm']),
      digits: digits,
      period: period,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  OtpAccount copyWith({
    String? issuer,
    String? accountName,
    String? secret,
    OtpAlgorithm? algorithm,
    int? digits,
    int? period,
  }) {
    return OtpAccount(
      id: id,
      issuer: issuer ?? this.issuer,
      accountName: accountName ?? this.accountName,
      secret: secret ?? this.secret,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'issuer': issuer,
        'accountName': accountName,
        'secret': secret,
        'algorithm': algorithm.name,
        'digits': digits,
        'period': period,
        'createdAt': createdAt,
      };

  factory OtpAccount.fromJson(Map<String, Object?> json) {
    return OtpAccount(
      id: json['id'] as String? ?? newId(),
      issuer: json['issuer'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      secret: json['secret'] as String? ?? '',
      algorithm: OtpAlgorithm.fromUri(json['algorithm'] as String?),
      digits: json['digits'] as int? ?? 6,
      period: json['period'] as int? ?? 30,
      createdAt: json['createdAt'] as int? ?? 0,
    );
  }
}

/// RFC 4226 / RFC 6238 time-based one-time password generator.
abstract final class TotpGenerator {
  static String normalizeSecret(String raw) {
    return raw.trim().toUpperCase().replaceAll(RegExp(r'[\s=-]'), '');
  }

  static Uint8List decodeSecret(String raw) {
    final normalized = normalizeSecret(raw);
    if (normalized.isEmpty || !RegExp(r'^[A-Z2-7]+$').hasMatch(normalized)) {
      throw const FormatException('Invalid base32 secret');
    }
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    final bytes = <int>[];
    var buffer = 0;
    var bitsLeft = 0;
    for (final codeUnit in normalized.codeUnits) {
      final value = alphabet.indexOf(String.fromCharCode(codeUnit));
      if (value < 0) throw const FormatException('Invalid base32 character');
      buffer = (buffer << 5) | value;
      bitsLeft += 5;
      if (bitsLeft >= 8) {
        bitsLeft -= 8;
        bytes.add((buffer >> bitsLeft) & 0xFF);
        buffer &= (1 << bitsLeft) - 1;
      }
    }
    return Uint8List.fromList(bytes);
  }

  static int _pow10(int n) {
    var result = 1;
    for (var i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }

  static Hmac _hmac(OtpAlgorithm algorithm, List<int> key) {
    switch (algorithm) {
      case OtpAlgorithm.sha256:
        return Hmac(sha256, key);
      case OtpAlgorithm.sha512:
        return Hmac(sha512, key);
      case OtpAlgorithm.sha1:
        return Hmac(sha1, key);
    }
  }

  /// Generates the numeric OTP for the given Unix timestamp in seconds.
  static int code({
    required String base32Secret,
    required int timestampSeconds,
    int digits = 6,
    int period = 30,
    OtpAlgorithm algorithm = OtpAlgorithm.sha1,
  }) {
    final key = decodeSecret(base32Secret);
    final counter = timestampSeconds ~/ period;
    final counterBytes = ByteData(8)..setUint64(0, counter);
    final digest = _hmac(algorithm, key)
        .convert(counterBytes.buffer.asUint8List())
        .bytes;
    final offset = digest.last & 0x0f;
    final binary = ((digest[offset] & 0x7f) << 24) |
        ((digest[offset + 1] & 0xff) << 16) |
        ((digest[offset + 2] & 0xff) << 8) |
        (digest[offset + 3] & 0xff);
    return binary % _pow10(digits);
  }

  static String formattedCode(OtpAccount account, int timestampSeconds) {
    final value = code(
      base32Secret: account.secret,
      timestampSeconds: timestampSeconds,
      digits: account.digits,
      period: account.period,
      algorithm: account.algorithm,
    );
    return value.toString().padLeft(account.digits, '0');
  }

  /// Remaining seconds in the current time step, 1..period.
  static int remainingSeconds(int timestampSeconds, int period) {
    final elapsed = timestampSeconds % period;
    return elapsed == 0 ? period : period - elapsed;
  }

  /// 1.0 at the start of a time step, approaching 0.0 at rollover.
  static double remainingFraction(int timestampSeconds, int period) {
    return (period - (timestampSeconds % period)) / period;
  }
}
