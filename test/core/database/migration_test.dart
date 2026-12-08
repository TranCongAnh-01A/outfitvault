import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import '../../generated_migrations/schema.dart';

/// The seven categories a v1 dataset was created with (sort_order 0..6).
const _v1Categories = [
  ('cat-top', 'Áo'),
  ('cat-jacket', 'Áo khoác'),
  ('cat-bottom', 'Quần'),
  ('cat-shoes', 'Giày'),
  ('cat-accessory', 'Phụ kiện'),
  ('cat-bag', 'Túi'),
  ('cat-other', 'Khác'),
];

const _v2Order = [
  'cat-top',
  'cat-jacket',
  'cat-bottom',
  'cat-dress',
  'cat-shoes',
  'cat-hat',
  'cat-accessory',
  'cat-bag',
  'cat-other',
];

/// What a real v1 app left behind: seeded categories, then `dataset_meta`
/// at 0, then user data that the triggers counted.
void _seedLikeV1App(raw.Database db) {
  for (var i = 0; i < _v1Categories.length; i++) {
    db.execute(
      'INSERT INTO categories (id, name, sort_order, archived) '
      'VALUES (?, ?, ?, 0)',
      [_v1Categories[i].$1, _v1Categories[i].$2, i],
    );
  }
  db.execute(
    'INSERT INTO dataset_meta (id, data_revision, updated_at) VALUES (1, 0, 5)',
  );
  db.execute(
    'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
    "VALUES ('o1', 'Đi biển', 'di bien', 1, 1)",
  );
  db.execute(
    'INSERT INTO products (id, title, search_key, category_id, created_at, '
    "updated_at) VALUES ('p1', 'Đầm hoa', 'dam hoa', 'cat-other', 1, 1)",
  );
  db.execute(
    'INSERT INTO outfit_slots (id, outfit_id, label, category_id, position) '
    "VALUES ('s1', 'o1', 'Mũ', NULL, 0), ('s2', 'o1', 'Áo', 'cat-top', 1)",
  );
  db.execute(
    'INSERT INTO slot_options (id, slot_id, product_id, is_primary) '
    "VALUES ('so1', 's2', 'p1', 1)",
  );
  // The user hid "Túi"; the upgrade must not bring it back.
  db.execute("UPDATE categories SET archived = 1 WHERE id = 'cat-bag'");
}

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

  test('every restorable schema has the same DDL as the current one', () async {
    // backup_archive_reader compares a backup's sqlite_master with the schema
    // this app creates; that only works while the DDL is unchanged.
    Future<List<String>> ddl(int version) async {
      final schema = await verifier.schemaAt(version);
      final rows = schema.rawDatabase.select(
        "SELECT type, name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'"
        ' ORDER BY type, name',
      );
      schema.rawDatabase.close();
      return [for (final r in rows) '${r['type']}|${r['name']}|${r['sql']}'];
    }

    final current = await ddl(AppDatabase.currentSchemaVersion);
    for (final v in AppDatabase.restorableSchemaVersions) {
      expect(await ddl(v), current, reason: 'schema v$v');
    }
  });

  group('v1 -> v2 (UX3-11)', () {
    Future<AppDatabase> upgradedV1({
      void Function(raw.Database db)? extra,
    }) async {
      final schema = await verifier.schemaAt(1);
      _seedLikeV1App(schema.rawDatabase);
      extra?.call(schema.rawDatabase);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);
      return db;
    }

    test('adds Váy/Đầm and Mũ and orders the defaults', () async {
      final db = await upgradedV1();
      final rows = await db
          .customSelect(
            'SELECT id, name, sort_order, archived FROM categories '
            'ORDER BY sort_order',
          )
          .get();
      expect([for (final r in rows) r.read<String>('id')], _v2Order);
      expect([
        for (final r in rows) r.read<int>('sort_order'),
      ], List.generate(9, (i) => i));
      final byId = {for (final r in rows) r.read<String>('id'): r};
      expect(byId['cat-dress']!.read<String>('name'), 'Váy/Đầm');
      expect(byId['cat-hat']!.read<String>('name'), 'Mũ');
      expect(byId['cat-dress']!.read<bool>('archived'), isFalse);
      // The user's own choice survives.
      expect(byId['cat-bag']!.read<bool>('archived'), isTrue);
    });

    test('keeps items, outfits, positions and their categories', () async {
      final db = await upgradedV1();
      final p = await db
          .customSelect("SELECT category_id FROM products WHERE id = 'p1'")
          .getSingle();
      expect(p.read<String?>('category_id'), 'cat-other');
      final slots = await db
          .customSelect(
            'SELECT id, label, category_id, position FROM outfit_slots '
            'ORDER BY position',
          )
          .get();
      expect([for (final s in slots) s.read<String>('label')], ['Mũ', 'Áo']);
      expect(slots.first.read<String?>('category_id'), isNull);
      expect(slots.last.read<String?>('category_id'), 'cat-top');
      final options = await db
          .customSelect('SELECT product_id FROM slot_options')
          .get();
      expect(options.single.read<String>('product_id'), 'p1');
    });

    test('leaves data_revision as it was, and the triggers work again', () async {
      final schema = await verifier.schemaAt(1);
      _seedLikeV1App(schema.rawDatabase);
      final before =
          schema.rawDatabase
                  .select('SELECT data_revision, updated_at FROM dataset_meta')
                  .first
              as Map<String, Object?>;
      expect(before['data_revision'], greaterThan(0));
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);

      expect(await db.currentRevision(), before['data_revision']);
      final meta = await db
          .customSelect('SELECT updated_at FROM dataset_meta')
          .getSingle();
      expect(meta.read<int>('updated_at'), before['updated_at']);

      // Recreated triggers still count user changes, categories included.
      await db.customStatement(
        "UPDATE categories SET name = 'Mũ nón' WHERE id = 'cat-hat'",
      );
      expect(await db.currentRevision(), (before['data_revision']! as int) + 1);
      await db.customStatement(
        'INSERT INTO categories (id, name, sort_order) VALUES (\'x\', \'X\', 9)',
      );
      expect(await db.currentRevision(), (before['data_revision']! as int) + 2);
    });

    test('is idempotent by id: existing rows keep their name', () async {
      // A dataset that somehow already has one of the new ids (e.g. a hand-
      // made file): the row is kept as it is, only moved into place.
      final db = await upgradedV1(
        extra: (raw) => raw.execute(
          'INSERT INTO categories (id, name, sort_order) '
          "VALUES ('cat-hat', 'Nón', 42)",
        ),
      );
      final hats = await db
          .customSelect(
            "SELECT name, sort_order FROM categories WHERE id = 'cat-hat'",
          )
          .get();
      expect(hats.single.read<String>('name'), 'Nón');
      expect(hats.single.read<int>('sort_order'), 5);
      final count = await db
          .customSelect('SELECT count(*) AS c FROM categories')
          .getSingle();
      expect(count.read<int>('c'), 9);
    });

    test('categories with other ids are not touched', () async {
      final db = await upgradedV1(
        extra: (raw) => raw.execute(
          'INSERT INTO categories (id, name, sort_order) '
          "VALUES ('my-cat', 'Đồ bơi', 3)",
        ),
      );
      final mine = await db
          .customSelect(
            "SELECT name, sort_order FROM categories WHERE id = 'my-cat'",
          )
          .getSingle();
      expect(mine.read<String>('name'), 'Đồ bơi');
      expect(mine.read<int>('sort_order'), 3);
    });
  });
}
