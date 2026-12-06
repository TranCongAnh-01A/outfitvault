import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('schemaVersion matches the newest schema dump', () {
    expect(GeneratedHelper.versions.last, AppDatabase.currentSchemaVersion);
  });

  test('a freshly created database equals the schema dump (tables, indexes, '
      'triggers)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);
  });

  test('opening a v1 database keeps the schema valid', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  // Template for the next schema bump (v2):
  //   for each (from, to) pair: startAt(from) -> seed rows via schema.newConnection
  //   -> migrateAndValidate(db, to) -> assert rows survive; then check that the
  //   backup/restore flow accepts the new schema (LOCAL_RULE B).
}
