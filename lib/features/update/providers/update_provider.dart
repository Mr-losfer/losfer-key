import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';

/// Semver comparison ignoring build metadata; supports 1.2.3 form.
int compareVersions(String a, String b) {
  List<int> parts(String value) => value
      .split('.')
      .map((p) => int.tryParse(p.replaceFirst(RegExp(r'[^\d].*$'), '')) ?? 0)
      .toList();
  final pa = parts(a);
  final pb = parts(b);
  final length = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < length; i++) {
    final va = i < pa.length ? pa[i] : 0;
    final vb = i < pb.length ? pb[i] : 0;
    if (va != vb) return va > vb ? 1 : -1;
  }
  return 0;
}

class ReleaseManifest {
  const ReleaseManifest({
    required this.version,
    required this.buildNumber,
    required this.minSupported,
    required this.forceUpdate,
    required this.releaseNotes,
    required this.androidApkUrl,
    required this.iosAppUrl,
    required this.publishedAt,
  });

  final String version;
  final int buildNumber;
  final String minSupported;
  final bool forceUpdate;
  final String releaseNotes;
  final String? androidApkUrl;
  final String? iosAppUrl;
  final String publishedAt;

  factory ReleaseManifest.fromJson(Map<String, Object?> json) {
    return ReleaseManifest(
      version: json['version'] as String? ?? '0.0.0',
      buildNumber: json['buildNumber'] as int? ?? 0,
      minSupported: json['minSupported'] as String? ?? '0.0.0',
      forceUpdate: json['forceUpdate'] as bool? ?? false,
      releaseNotes: json['releaseNotes'] as String? ?? '',
      androidApkUrl: json['androidApkUrl'] as String?,
      iosAppUrl: json['iosAppUrl'] as String?,
      publishedAt: json['publishedAt'] as String? ?? '',
    );
  }
}

class UpdateSource {
  UpdateSource({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<ReleaseManifest?> fetch([String? url]) async {
    try {
      final response = await _dio.get<Map<String, Object?>>(
        url ?? AppConstants.releaseManifestUrl,
        options: Options(
          headers: <String, String>{'Cache-Control': 'no-cache'},
          receiveTimeout: const Duration(seconds: 5),
          connectTimeout: const Duration(seconds: 5),
        ),
      );
      final data = response.data;
      if (data == null) return null;
      return ReleaseManifest.fromJson(data);
    } on Object {
      return null;
    }
  }
}

class UpdateState {
  const UpdateState({
    this.manifest,
    this.isForced = false,
    this.dismissed = false,
  });

  final ReleaseManifest? manifest;
  final bool isForced;
  final bool dismissed;

  bool get shouldShow => manifest != null && (isForced || !dismissed);

  UpdateState copyWith({
    ReleaseManifest? manifest,
    bool? isForced,
    bool? dismissed,
  }) {
    return UpdateState(
      manifest: manifest ?? this.manifest,
      isForced: isForced ?? this.isForced,
      dismissed: dismissed ?? this.dismissed,
    );
  }
}

final updateSourceProvider = Provider<UpdateSource>((ref) => UpdateSource());

final updateControllerProvider =
    StateNotifierProvider<UpdateController, UpdateState>((ref) {
  return UpdateController(
    source: ref.read(updateSourceProvider),
    owner: AppConstants.releaseOwner,
    repo: AppConstants.releaseRepo,
  );
});

class UpdateController extends StateNotifier<UpdateState> {
  UpdateController({
    required this.source,
    required this.owner,
    required this.repo,
  }) : super(const UpdateState());

  final UpdateSource source;
  final String owner;
  final String repo;

  static const String _dismissedKey = 'losfer_key.dismissed_update';

  Future<void> check({
    required String currentVersion,
    required int currentBuildNumber,
  }) async {
    final manifest = await source.fetch();
    if (manifest == null) return;
    final newer = compareVersions(manifest.version, currentVersion) > 0 ||
        (compareVersions(manifest.version, currentVersion) == 0 &&
            manifest.buildNumber > currentBuildNumber);
    if (!newer) return;

    final belowMinimum =
        compareVersions(currentVersion, manifest.minSupported) < 0;
    final forced = manifest.forceUpdate || belowMinimum;

    var dismissed = false;
    if (!forced) {
      final prefs = await SharedPreferences.getInstance();
      dismissed = prefs.getString(_dismissedKey) == manifest.version;
    }
    state = UpdateState(
      manifest: manifest,
      isForced: forced,
      dismissed: dismissed,
    );
  }

  Future<void> dismiss() async {
    final version = state.manifest?.version;
    if (version != null && !state.isForced) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dismissedKey, version);
      state = state.copyWith(dismissed: true);
    }
  }
}
