/// Build-time distribution constants. Override via --dart-define when needed:
///   --dart-define=RELEASE_OWNER=... --dart-define=RELEASE_REPO=...
abstract final class AppConstants {
  static const String releaseOwner = String.fromEnvironment(
    'RELEASE_OWNER',
    defaultValue: 'Mr-losfer',
  );
  static const String releaseRepo = String.fromEnvironment(
    'RELEASE_REPO',
    defaultValue: 'losfer-key',
  );
  static const String releaseBranch = String.fromEnvironment(
    'RELEASE_BRANCH',
    defaultValue: 'main',
  );

  static const String releaseManifestPath = 'app-release.json';
  static const String vaultFileName = 'losfer-key.vault';
  static const String vaultContentLabel = 'Losfer Key encrypted vault';

  static const int minMasterPasswordLength = 8;
  static const int pbkdf2Iterations = 210000;
  static const int keyBytes = 32;
  static const int nonceBytes = 12;

  static String get releaseManifestUrl =>
      'https://raw.githubusercontent.com/$releaseOwner/$releaseRepo/$releaseBranch/$releaseManifestPath';

  static String get latestReleaseUrl =>
      'https://github.com/$releaseOwner/$releaseRepo/releases/latest';
}
