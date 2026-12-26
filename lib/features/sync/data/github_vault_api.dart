import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants.dart';
import '../../../core/crypto/vault_cipher.dart';

class GitHubVaultException implements Exception {
  const GitHubVaultException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class VaultDocument {
  const VaultDocument({required this.envelope, required this.sha});

  final VaultEnvelope envelope;
  final String sha;
}

/// Reads and writes the encrypted vault in the user's own GitHub private repo.
/// No server of ours ever sees a token or plaintext.
class GitHubVaultApi {
  GitHubVaultApi({Dio? dio}) : _dio = dio ?? Dio();

  static const String _apiBase = 'https://api.github.com';
  final Dio _dio;

  Map<String, String> _headers(String token) => <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
      };

  Future<void> verifyPrivateRepo({
    required String token,
    required String owner,
    required String repo,
  }) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '$_apiBase/repos/$owner/$repo',
        options: Options(headers: _headers(token)),
      );
      final data = response.data ?? <String, Object?>{};
      final isPrivate = data['private'] as bool? ?? false;
      final permissions = data['permissions'] as Map<String, Object?>?;
      final canPush = permissions?['push'] as bool? ?? false;
      if (!isPrivate) {
        throw const GitHubVaultException('Repository must be private');
      }
      if (!canPush) {
        throw const GitHubVaultException('Token lacks write access to this repository');
      }
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  Future<VaultDocument?> fetch({
    required String token,
    required String owner,
    required String repo,
    String fileName = AppConstants.vaultFileName,
  }) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        '$_apiBase/repos/$owner/$repo/contents/$fileName',
        options: Options(headers: _headers(token)),
      );
      final data = response.data;
      if (data == null) return null;
      final encoded = data['content'] as String?;
      if (encoded == null) return null;
      final jsonText = utf8.decode(
        base64Decode(encoded.replaceAll(RegExp(r'\s'), '')),
      );
      return VaultDocument(
        envelope: VaultEnvelope.fromJsonString(jsonText),
        sha: data['sha'] as String? ?? '',
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _translate(e);
    }
  }

  Future<String> push({
    required String token,
    required String owner,
    required String repo,
    required VaultEnvelope envelope,
    String? sha,
    String fileName = AppConstants.vaultFileName,
  }) async {
    try {
      final response = await _dio.put<Map<String, Object?>>(
        '$_apiBase/repos/$owner/$repo/contents/$fileName',
        options: Options(headers: _headers(token)),
        data: <String, Object?>{
          'message': AppConstants.vaultContentLabel,
          'content': base64Encode(utf8.encode(envelope.toJsonString())),
          if (sha != null && sha.isNotEmpty) 'sha': sha,
        },
      );
      final content = response.data?['content'] as Map<String, Object?>?;
      return content?['sha'] as String? ?? '';
    } on DioException catch (e) {
      throw _translate(e);
    }
  }

  GitHubVaultException _translate(DioException e) {
    final status = e.response?.statusCode;
    switch (status) {
      case 401:
        return const GitHubVaultException('GitHub token is invalid or expired', statusCode: 401);
      case 403:
        return const GitHubVaultException('GitHub API rate limited or access denied', statusCode: 403);
      case 404:
        return const GitHubVaultException('Private repository not found', statusCode: 404);
      case 409:
        return const GitHubVaultException('Remote vault changed; pull before pushing', statusCode: 409);
      default:
        return GitHubVaultException(
          e.message ?? 'Network error',
          statusCode: status,
        );
    }
  }
}

/// Parses "owner/repo" or a GitHub repo URL into its owner and repo parts.
({String owner, String repo}) parseRepoSlug(String input) {
  var value = input.trim();
  final url = Uri.tryParse(value);
  if (url != null && url.host.toLowerCase().contains('github.com')) {
    final segments = url.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length < 2) {
      throw const FormatException('Invalid repository URL');
    }
    value = '${segments[0]}/${segments[1]}';
  }
  value = value.replaceFirst(RegExp(r'^https?://github\.com/'), '');
  value = value.replaceFirst(RegExp(r'\.git$'), '');
  final parts = value.split('/');
  if (parts.length != 2 || parts.any((p) => p.isEmpty)) {
    throw const FormatException('Use owner/repo format');
  }
  return (owner: parts[0], repo: parts[1]);
}
