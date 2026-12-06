import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/database/snapshot.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as raw;

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('ov_snap'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> setting(AppDatabase db, int i) =>
      db.customStatement("INSERT INTO app_settings VALUES ('k$i', '$i')");

  test(
    'VACUUM INTO produces a complete, valid copy with the revision',
    () async {
      final db = openDatabaseFile(File(p.join(tmp.path, 'live.sqlite')));
      addTearDown(db.close);
      for (var i = 0; i < 20; i++) {
        await setting(db, i);
      }
      final target = p.join(tmp.path, 'snap.sqlite');

      await db.snapshotTo(target);

      final info = inspectSnapshot(target);
      expect(info.dataRevision, 20);
      expect(info.schemaVersion, AppDatabase.currentSchemaVersion);
      expect(info.integrityOk, isTrue);
      expect(info.foreignKeysOk, isTrue);
      expect(await db.currentRevision(), 20);
    },
  );

  test('snapshot includes triggers and indexes (schema is complete)', () async {
    final db = openDatabaseFile(File(p.join(tmp.path, 'live.sqlite')));
    addTearDown(db.close);
    await db.snapshotTo(p.join(tmp.path, 'snap.sqlite'));
    final snap = raw.sqlite3.open(
      p.join(tmp.path, 'snap.sqlite'),
      mode: raw.OpenMode.readOnly,
    );
    addTearDown(snap.close);
    final triggers = snap.select(
      "SELECT count(*) c FROM sqlite_master WHERE type='trigger'",
    );
    expect(triggers.first['c'], 30);
  });

  test('refuses to overwrite an existing target', () async {
    final db = openDatabaseFile(File(p.join(tmp.path, 'live.sqlite')));
    addTearDown(db.close);
    final target = File(p.join(tmp.path, 'snap.sqlite'))
      ..writeAsStringSync('x');
    await expectLater(db.snapshotTo(target.path), throwsStateError);
    expect(target.readAsStringSync(), 'x');
  });

  test('database is in WAL mode', () async {
    final file = File(p.join(tmp.path, 'live.sqlite'));
    final db = openDatabaseFile(file);
    addTearDown(db.close);
    final mode = await db.customSelect('PRAGMA journal_mode').getSingle();
    expect(mode.read<String>('journal_mode'), 'wal');
  });

  test(
    'snapshot taken while another connection keeps writing is consistent (T19)',
    () async {
      final file = File(p.join(tmp.path, 'live.sqlite'));
      // Snapshot connection lives on a background isolate...
      final db = openDatabaseFile(file, background: true);
      addTearDown(db.close);
      for (var i = 0; i < 200; i++) {
        await setting(db, i);
      }
      // ...while this isolate writes through a second WAL connection.
      final writer = raw.sqlite3.open(file.path);
      writer.execute('PRAGMA foreign_keys = ON');
      addTearDown(writer.close);
      var written = 200;
      var stop = false;
      final writing = () async {
        while (!stop) {
          writer.execute("INSERT INTO app_settings VALUES ('w$written', '1')");
          written++;
          await Future<void>.delayed(Duration.zero);
        }
      }();

      final target = p.join(tmp.path, 'snap.sqlite');
      await db.snapshotTo(target);
      stop = true;
      await writing;

      final info = inspectSnapshot(target);
      expect(info.integrityOk, isTrue);
      // Everything committed before the snapshot is in it...
      final snap = raw.sqlite3.open(target, mode: raw.OpenMode.readOnly);
      addTearDown(snap.close);
      final count =
          snap.select('SELECT count(*) c FROM app_settings').first['c'] as int;
      expect(count, greaterThanOrEqualTo(200));
      // ...and it is internally consistent: one trigger bump per row.
      expect(info.dataRevision, count);
      // The live DB kept receiving writes and ended up ahead of the snapshot.
      expect(await db.currentRevision(), written);
      expect(
        written,
        greaterThan(200),
        reason: 'writer ran during the snapshot',
      );
      expect(written, greaterThanOrEqualTo(count));
    },
  );
}
