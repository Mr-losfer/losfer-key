import 'package:flutter_test/flutter_test.dart';
import 'package:losfer_key/features/update/providers/update_provider.dart';

void main() {
  test('compares semantic versions', () {
    expect(compareVersions('1.2.0', '1.1.9'), 1);
    expect(compareVersions('1.2.0', '1.2.0'), 0);
    expect(compareVersions('1.2.0', '1.10.0'), -1);
    expect(compareVersions('2.0.0', '1.99.99'), 1);
  });

  test('parses release manifest defaults', () {
    final manifest = ReleaseManifest.fromJson(<String, Object?>{
      'version': '1.3.0',
      'buildNumber': 7,
      'forceUpdate': true,
      'minSupported': '1.2.0',
      'releaseNotes': 'Security fixes',
    });
    expect(manifest.version, '1.3.0');
    expect(manifest.buildNumber, 7);
    expect(manifest.forceUpdate, isTrue);
    expect(manifest.releaseNotes, 'Security fixes');
    expect(manifest.androidApkUrl, isNull);
  });
}
