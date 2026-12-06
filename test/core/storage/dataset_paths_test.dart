import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmp;
  late DatasetPaths paths;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('ov_paths');
    paths = DatasetPaths(tmp.path);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  group('DatasetPaths', () {
    test('builds the layout from spec section 8', () {
      expect(
        paths.activeDatasetFile,
        p.join(tmp.path, 'control', 'active_dataset.json'),
      );
      expect(
        paths.databaseFile('abc'),
        p.join(tmp.path, 'datasets', 'abc', 'database', 'outfitvault.sqlite'),
      );
      expect(
        paths.mediaDir('abc'),
        p.join(tmp.path, 'datasets', 'abc', 'media'),
      );
      expect(paths.thumbnailsDir, p.join(tmp.path, 'cache', 'thumbnails'));
    });

    test('rejects dataset ids that could escape the datasets directory', () {
      for (final bad in ['', '..', 'a/b', r'a\b', '../x', 'a b']) {
        expect(() => paths.datasetDir(bad), throwsArgumentError, reason: bad);
      }
    });

    test('resolveMedia rejects paths escaping the dataset', () {
      expect(
        paths.resolveMedia('abc', 'media/x.jpg'),
        p.join(tmp.path, 'datasets', 'abc', 'media', 'x.jpg'),
      );
      expect(
        () => paths.resolveMedia('abc', '../other/media/x.jpg'),
        throwsArgumentError,
      );
    });
  });

  group('ActiveDatasetStore', () {
    test('first launch creates a dataset and persists it', () async {
      final store = ActiveDatasetStore(paths);
      final id = await store.readOrCreate(idGenerator: () => 'ds-1');
      expect(id, 'ds-1');
      expect(await Directory(paths.mediaDir('ds-1')).exists(), isTrue);
      expect(await Directory(paths.databaseDir('ds-1')).exists(), isTrue);
      expect(await store.read(), 'ds-1');
      // Second launch keeps the same dataset.
      expect(await store.readOrCreate(idGenerator: () => 'ds-2'), 'ds-1');
    });

    test('write is atomic and replaces the previous pointer', () async {
      final store = ActiveDatasetStore(paths);
      await store.write('old');
      await store.write('new');
      expect(await store.read(), 'new');
      expect(File('${paths.activeDatasetFile}.tmp').existsSync(), isFalse);
    });

    test(
      'a corrupt pointer file is reported, never silently replaced',
      () async {
        await Directory(paths.controlDir).create(recursive: true);
        for (final content in [
          '{',
          '[]',
          '{"datasetId": 5}',
          '{"datasetId": "../x"}',
        ]) {
          File(paths.activeDatasetFile).writeAsStringSync(content);
          final store = ActiveDatasetStore(paths);
          await expectLater(
            store.readOrCreate(),
            throwsA(isA<ActiveDatasetCorruptException>()),
            reason: content,
          );
          // File untouched.
          expect(File(paths.activeDatasetFile).readAsStringSync(), content);
        }
      },
    );

    test('file content is the documented JSON shape', () async {
      await ActiveDatasetStore(paths).write('abc');
      final json = jsonDecode(File(paths.activeDatasetFile).readAsStringSync());
      expect(json, {'version': 1, 'datasetId': 'abc'});
    });
  });
}
