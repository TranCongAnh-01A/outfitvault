import 'dart:io';

import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Default categories (spec 4.2). Ids are stable so backups stay comparable.
const defaultCategories = <({String id, String name})>[
  (id: 'cat-top', name: 'Áo'),
  (id: 'cat-jacket', name: 'Áo khoác'),
  (id: 'cat-bottom', name: 'Quần'),
  (id: 'cat-shoes', name: 'Giày'),
  (id: 'cat-accessory', name: 'Phụ kiện'),
  (id: 'cat-bag', name: 'Túi'),
  (id: 'cat-other', name: 'Khác'),
];

/// The single Drift database of a dataset. Schema lives in `schema.drift`.
///
/// Writes go through repositories only (CLAUDE.md); never bump `data_revision`
/// by hand, the triggers in `schema.drift` do it.
@DriftDatabase(include: {'schema.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  static const currentSchemaVersion = 1;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    onUpgrade: (m, from, to) async {
      // No upgrades yet. Every schema bump adds a step here, a schema dump in
      // drift_schemas/ and a migration test.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Seeds default categories first and `dataset_meta` last: the triggers only
  /// update an existing `dataset_meta` row, so a fresh dataset starts at
  /// revision 0 (spec 7.6).
  Future<void> _seed() async {
    for (var i = 0; i < defaultCategories.length; i++) {
      final c = defaultCategories[i];
      await customInsert(
        'INSERT INTO categories (id, name, sort_order, archived) '
        'VALUES (?, ?, ?, 0)',
        variables: [
          Variable<String>(c.id),
          Variable<String>(c.name),
          Variable<int>(i),
        ],
        updates: {categories},
      );
    }
    await customStatement(
      'INSERT INTO dataset_meta (id, data_revision, updated_at) '
      'VALUES (1, 0, ?)',
      [DateTime.now().toUtc().millisecondsSinceEpoch],
    );
  }

  /// Current `data_revision` (spec 7.6).
  Future<int> currentRevision() async {
    final row = await (select(
      datasetMeta,
    )..where((t) => t.id.equals(1))).getSingle();
    return row.dataRevision;
  }

  /// Writes a consistent copy of the whole database to [path] with
  /// `VACUUM INTO` (spec 9.4). It runs in one read transaction, so writes that
  /// commit meanwhile (WAL) neither block nor leak into the snapshot.
  ///
  /// The target must not exist (SQLite refuses to overwrite). Read the
  /// snapshot's revision afterwards with `inspectSnapshot`.
  Future<void> snapshotTo(String path) async {
    if (File(path).existsSync()) {
      throw StateError('snapshot target already exists');
    }
    await customStatement('VACUUM INTO ?', [path]);
  }
}
