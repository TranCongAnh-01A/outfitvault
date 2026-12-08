import 'dart:io';

import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Default categories (spec 4.2 + UX3-11), in display order: `sort_order` is
/// the index here. Ids are stable so backups stay comparable.
///
/// Schema v2 added `cat-dress` and `cat-hat`; [AppDatabase] adds them to v1
/// datasets on upgrade.
const defaultCategories = <({String id, String name})>[
  (id: 'cat-top', name: 'Áo'),
  (id: 'cat-jacket', name: 'Áo khoác'),
  (id: 'cat-bottom', name: 'Quần'),
  (id: 'cat-dress', name: 'Váy/Đầm'),
  (id: 'cat-shoes', name: 'Giày'),
  (id: 'cat-hat', name: 'Mũ'),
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

  static const currentSchemaVersion = 2;

  /// Schema versions a backup may have and still be restored: the restored
  /// file is migrated by [migration] when it is opened.
  ///
  /// Only versions whose tables, indexes and triggers are identical to the
  /// current ones belong here: the restore check compares the backup's
  /// `sqlite_master` with the schema this app creates (v1 and v2 differ only
  /// in seeded rows). A future DDL change needs an expected schema per old
  /// version before its predecessors can stay in this set.
  static const restorableSchemaVersions = {1, 2};

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    onUpgrade: (m, from, to) async {
      // Every schema bump adds a step here, a schema dump in drift_schemas/
      // and a migration test. One transaction: a failed step leaves the file
      // at the old version, and the next open retries.
      await transaction(() async {
        if (from < 2) await _addDefaultCategoriesV2(m);
      });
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

  /// v1 -> v2 (UX3-11): adds "Váy/Đầm" and "Mũ" if their ids are missing and
  /// puts the default categories in [defaultCategories] order. Rows with other
  /// ids, archived flags, names, items and positions are left as they are.
  ///
  /// It does not change `data_revision`: the rows are app defaults that a
  /// restore of the same backup would add again, not something the user
  /// made, so "backed up" / "restored, unchanged" must stay true. The two
  /// category triggers are dropped for this step and recreated from
  /// `schema.drift` in the same transaction, so nothing else can write while
  /// they are missing and the final schema equals the dump.
  Future<void> _addDefaultCategoriesV2(Migrator m) async {
    await customStatement('DROP TRIGGER IF EXISTS trg_categories_ai');
    await customStatement('DROP TRIGGER IF EXISTS trg_categories_au');
    for (var i = 0; i < defaultCategories.length; i++) {
      final c = defaultCategories[i];
      await customStatement(
        'INSERT OR IGNORE INTO categories (id, name, sort_order, archived) '
        'VALUES (?, ?, ?, 0)',
        [c.id, c.name, i],
      );
      await customStatement(
        'UPDATE categories SET sort_order = ? WHERE id = ? AND sort_order <> ?',
        [i, c.id, i],
      );
    }
    await m.create(trgCategoriesAi);
    await m.create(trgCategoriesAu);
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
