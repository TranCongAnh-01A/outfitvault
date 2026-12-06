import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/backup/domain/backup_manifest.dart';

final _sha = 'a' * 64;

Map<String, Object?> _valid() => {
  'format': 'outfitvault.backup',
  'formatVersion': 1,
  'databaseSchemaVersion': 1,
  'appVersion': '1.0.0',
  'minAppVersion': '1.0.0',
  'sourceDatasetId': 'ds-1',
  'dataRevision': 100,
  'backupId': '1f13e5a8-9f3c-4a8a-9d34-7c003ca926ff',
  'createdAtUtc': '2026-12-06T08:51:00Z',
  'counts': {'outfits': 1, 'products': 1, 'media': 1},
  'files': [
    {'path': 'database/outfitvault.sqlite', 'bytes': 10, 'sha256': _sha},
    {'path': 'media/1f3a.jpg', 'bytes': 5, 'sha256': _sha},
  ],
};

BackupManifest _parse(Map<String, Object?> json) =>
    BackupManifest.parse(jsonEncode(json));

void main() {
  test('round trips a valid manifest', () {
    final m = _parse(_valid());
    expect(m.dataRevision, 100);
    expect(m.files, hasLength(2));
    final again = BackupManifest.parse(m.encode());
    expect(again.backupId, m.backupId);
    expect(again.createdAtUtc, DateTime.utc(2026, 12, 6, 8, 51));
  });

  group('rejects', () {
    void rejects(String why, void Function(Map<String, Object?> j) mutate) {
      test(why, () {
        final j = _valid();
        mutate(j);
        expect(() => _parse(j), throwsA(isA<BackupManifestException>()));
      });
    }

    List<Map<String, Object?>> files(Map<String, Object?> j) =>
        (j['files']! as List<Object?>).cast<Map<String, Object?>>();

    rejects('wrong format name', (j) => j['format'] = 'other');
    rejects('missing revision', (j) => j.remove('dataRevision'));
    rejects('negative revision', (j) => j['dataRevision'] = -1);
    rejects('bad app version', (j) => j['minAppVersion'] = '1.x');
    rejects('bad dataset id', (j) => j['sourceDatasetId'] = '../x');
    rejects('traversal path', (j) => files(j)[1]['path'] = 'media/../x.jpg');
    rejects('absolute path', (j) => files(j)[1]['path'] = '/etc/passwd');
    rejects('backslash path', (j) => files(j)[1]['path'] = r'media\x.jpg');
    rejects('unknown file', (j) => files(j)[1]['path'] = 'evil.sh');
    rejects('wal file', (j) => files(j)[1]['path'] = 'database/x.sqlite-wal');
    rejects('bad hash', (j) => files(j)[1]['sha256'] = 'xyz');
    rejects('negative size', (j) => files(j)[1]['bytes'] = -1);
    rejects(
      'duplicate path (case-insensitive)',
      (j) => (j['files']! as List<Object?>).add({
        'path': 'media/1F3A.jpg',
        'bytes': 5,
        'sha256': _sha,
      }),
    );
    rejects('no database entry', (j) => files(j).removeAt(0));
    test('not JSON', () {
      expect(
        () => BackupManifest.parse('{nope'),
        throwsA(isA<BackupManifestException>()),
      );
    });
  });

  test('path whitelist', () {
    expect(BackupPaths.isPayloadPath('database/outfitvault.sqlite'), isTrue);
    expect(BackupPaths.isPayloadPath('media/ab-12_cd.png'), isTrue);
    expect(BackupPaths.isPayloadPath('manifest.json'), isFalse);
    expect(BackupPaths.isPayloadPath('media/sub/a.jpg'), isFalse);
    expect(BackupPaths.isPayloadPath('media/a.gif'), isFalse);
  });
}
