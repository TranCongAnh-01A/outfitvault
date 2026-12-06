import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/core/storage/poc/poc_runner.dart';
import 'package:path/path.dart' as p;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('ov_poc'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test(
    'snapshot -> ZIP -> restore into a new dataset round-trips everything',
    () async {
      final runner = PocRunner(paths: DatasetPaths(p.join(tmp.path, 'app')));
      final report = await runner.runAll();

      // ignore: avoid_print
      print(report.toText());
      expect(report.steps.length, 4);
      expect(report.zipBytes, greaterThan(0));
      await runner.cleanUp();
      expect(
        Directory(p.join(tmp.path, 'app', 'datasets')).listSync(),
        isEmpty,
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'a tampered ZIP entry is rejected on restore',
    () async {
      final paths = DatasetPaths(p.join(tmp.path, 'app'));
      final runner = PocRunner(paths: paths);
      final steps = <PocStep>[];
      final source = await runner.seedSource(steps);
      final zip = await runner.createZip(source, steps);
      await source.close();

      // Flip a byte in the middle of the (STORE-d) image data.
      final bytes = zip.file.readAsBytesSync();
      bytes[bytes.length ~/ 2] ^= 0xFF;
      final tampered = File(p.join(tmp.path, 'tampered.zip'))
        ..writeAsBytesSync(bytes);

      await expectLater(
        runner.restoreAndVerify(tampered, 'poc-restored-x', steps),
        throwsA(anything),
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
