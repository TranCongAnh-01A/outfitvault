import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

late AppDatabase db;

Future<void> sql(String statement, [List<Object?> args = const []]) =>
    db.customStatement(statement, args);

Future<List<QueryRow>> rows(String statement) =>
    db.customSelect(statement).get();

Future<int> count(String table) async =>
    (await rows('SELECT count(*) AS c FROM $table')).first.read<int>('c');

Future<void> media(String id) => sql(
  'INSERT INTO media_assets (id, relative_path, mime, byte_size, sha256, '
  "width, height, created_at) VALUES ('$id', 'media/$id.jpg', 'image/jpeg', "
  "10, 'abc', 100, 100, 1)",
);

Future<void> outfit(String id) => sql(
  'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
  "VALUES ('$id', 'Outfit', 'outfit', 1, 1)",
);

Future<void> product(String id, {String? categoryId}) => sql(
  'INSERT INTO products (id, title, search_key, category_id, created_at, '
  "updated_at) VALUES ('$id', 'P', 'p', ${categoryId == null ? 'NULL' : "'$categoryId'"}, 1, 1)",
);

Future<void> slot(String id, String outfitId, {String? categoryId}) => sql(
  'INSERT INTO outfit_slots (id, outfit_id, label, category_id, position) '
  "VALUES ('$id', '$outfitId', 'Top', "
  "${categoryId == null ? 'NULL' : "'$categoryId'"}, 0)",
);

Future<void> expectConstraintFailure(Future<void> Function() body) async {
  await expectLater(
    body,
    throwsA(anyOf(isA<SqliteException>(), isA<Exception>())),
  );
}

void main() {
  setUp(() => db = openInMemoryDatabase());
  tearDown(() => db.close());

  group('fresh dataset', () {
    test('starts at revision 0 with default categories', () async {
      expect(await db.currentRevision(), 0);
      expect(await count('categories'), defaultCategories.length);
      expect(await count('dataset_meta'), 1);
    });

    test('foreign keys are enforced', () async {
      final r = await rows('PRAGMA foreign_keys');
      expect(r.first.read<int>('foreign_keys'), 1);
      await expectConstraintFailure(
        () => sql(
          'INSERT INTO outfit_images (id, outfit_id, media_id, position) '
          "VALUES ('i', 'missing', 'missing', 0)",
        ),
      );
    });

    test('dataset_meta only allows id = 1', () async {
      await expectConstraintFailure(
        () => sql('INSERT INTO dataset_meta (id) VALUES (2)'),
      );
    });
  });

  group('constraints', () {
    test('purchase_status must be a known value', () async {
      await expectConstraintFailure(
        () => sql(
          'INSERT INTO products (id, title, search_key, purchase_status, '
          "created_at, updated_at) VALUES ('p', 't', 't', 'bogus', 1, 1)",
        ),
      );
    });

    test('prices are null or >= 0 (null is kept distinct from 0)', () async {
      await expectConstraintFailure(
        () => sql(
          'INSERT INTO products (id, title, search_key, reference_price_vnd, '
          "created_at, updated_at) VALUES ('p', 't', 't', -1, 1, 1)",
        ),
      );
      await product('ok');
      await sql("UPDATE products SET reference_price_vnd = 0 WHERE id = 'ok'");
      final r = await rows(
        "SELECT reference_price_vnd, purchase_price_vnd FROM products WHERE id = 'ok'",
      );
      expect(r.first.read<int?>('reference_price_vnd'), 0);
      expect(r.first.read<int?>('purchase_price_vnd'), isNull);
    });

    test('boolean columns only accept 0/1', () async {
      await expectConstraintFailure(
        () => sql(
          'INSERT INTO outfits (id, title, search_key, favorite, created_at, '
          "updated_at) VALUES ('o', 't', 't', 2, 1, 1)",
        ),
      );
    });

    test('image position is unique per outfit/product', () async {
      await outfit('o');
      await media('m1');
      await media('m2');
      await sql("INSERT INTO outfit_images VALUES ('a', 'o', 'm1', 0)");
      await expectConstraintFailure(
        () => sql("INSERT INTO outfit_images VALUES ('b', 'o', 'm2', 0)"),
      );
      await product('p');
      await sql("INSERT INTO product_images VALUES ('c', 'p', 'm1', 0)");
      await expectConstraintFailure(
        () => sql("INSERT INTO product_images VALUES ('d', 'p', 'm2', 0)"),
      );
    });

    test(
      'only one primary option per slot, and no duplicate product',
      () async {
        await outfit('o');
        await slot('s', 'o');
        await product('p1');
        await product('p2');
        await sql("INSERT INTO slot_options VALUES ('a', 's', 'p1', 1, 0)");
        await expectConstraintFailure(
          () => sql("INSERT INTO slot_options VALUES ('b', 's', 'p2', 1, 1)"),
        );
        // A non-primary second option is fine.
        await sql("INSERT INTO slot_options VALUES ('b', 's', 'p2', 0, 1)");
        await expectConstraintFailure(
          () => sql("INSERT INTO slot_options VALUES ('c', 's', 'p2', 0, 2)"),
        );
      },
    );

    test(
      'links: one primary per product, no duplicate normalized url',
      () async {
        await product('p');
        await product('q');
        String link(String id, String pid, String url, int primary) =>
            "INSERT INTO product_links VALUES ('$id', '$pid', '$url', '$url', "
            'NULL, NULL, $primary, 1)';
        await sql(link('a', 'p', 'https://x/1', 1));
        await expectConstraintFailure(
          () => sql(link('b', 'p', 'https://x/2', 1)),
        );
        await expectConstraintFailure(
          () => sql(link('c', 'p', 'https://x/1', 0)),
        );
        // Same URL on another product is allowed (shared variants).
        await sql(link('d', 'q', 'https://x/1', 1));
      },
    );
  });

  group('delete behaviour', () {
    test(
      'deleting an outfit cascades to images and slots, keeps products and media',
      () async {
        await outfit('o');
        await media('m');
        await sql("INSERT INTO outfit_images VALUES ('i', 'o', 'm', 0)");
        await slot('s', 'o');
        await product('p');
        await sql("INSERT INTO slot_options VALUES ('x', 's', 'p', 1, 0)");

        await sql("DELETE FROM outfits WHERE id = 'o'");

        expect(await count('outfit_images'), 0);
        expect(await count('outfit_slots'), 0);
        expect(await count('slot_options'), 0);
        expect(await count('products'), 1);
        expect(await count('media_assets'), 1);
      },
    );

    test('deleting a product removes its options but keeps the slot', () async {
      await outfit('o');
      await slot('s', 'o');
      await product('p');
      await media('m');
      await sql("INSERT INTO slot_options VALUES ('x', 's', 'p', 1, 0)");
      await sql("INSERT INTO product_images VALUES ('pi', 'p', 'm', 0)");

      await sql("DELETE FROM products WHERE id = 'p'");

      expect(await count('slot_options'), 0);
      expect(await count('product_images'), 0);
      expect(await count('outfit_slots'), 1);
    });

    test('deleting a category sets references to null', () async {
      await outfit('o');
      await product('p', categoryId: 'cat-top');
      await slot('s', 'o', categoryId: 'cat-top');

      await sql("DELETE FROM categories WHERE id = 'cat-top'");

      final p = await rows("SELECT category_id FROM products WHERE id = 'p'");
      final s = await rows(
        "SELECT category_id FROM outfit_slots WHERE id = 's'",
      );
      expect(p.first.read<String?>('category_id'), isNull);
      expect(s.first.read<String?>('category_id'), isNull);
    });

    test('a referenced media row cannot be deleted', () async {
      await outfit('o');
      await media('m');
      await sql("INSERT INTO outfit_images VALUES ('i', 'o', 'm', 0)");
      await expectConstraintFailure(
        () => sql("DELETE FROM media_assets WHERE id = 'm'"),
      );
    });
  });

  group('data_revision triggers', () {
    Future<void> bumps(String label, Future<void> Function() action) async {
      final before = await db.currentRevision();
      await action();
      final after = await db.currentRevision();
      expect(after, greaterThan(before), reason: label);
    }

    test(
      'every business table bumps on insert, update and delete (T44)',
      () async {
        await bumps('outfits insert', () => outfit('o'));
        await bumps(
          'outfits update',
          () => sql("UPDATE outfits SET title='x' WHERE id='o'"),
        );
        await bumps('media insert', () => media('m'));
        await bumps(
          'media update',
          () => sql("UPDATE media_assets SET byte_size=11 WHERE id='m'"),
        );
        await bumps(
          'outfit_images insert',
          () => sql("INSERT INTO outfit_images VALUES ('i','o','m',0)"),
        );
        await bumps(
          'outfit_images update',
          () => sql("UPDATE outfit_images SET position=1 WHERE id='i'"),
        );
        await bumps(
          'outfit_images delete',
          () => sql("DELETE FROM outfit_images WHERE id='i'"),
        );
        await bumps('products insert', () => product('p'));
        await bumps(
          'products update',
          () => sql("UPDATE products SET title='y' WHERE id='p'"),
        );
        await bumps(
          'product_images insert',
          () => sql("INSERT INTO product_images VALUES ('pi','p','m',0)"),
        );
        await bumps(
          'product_images update',
          () => sql("UPDATE product_images SET position=1 WHERE id='pi'"),
        );
        await bumps(
          'product_images delete',
          () => sql("DELETE FROM product_images WHERE id='pi'"),
        );
        await bumps(
          'product_links insert',
          () => sql(
            "INSERT INTO product_links VALUES ('l','p','u','u',NULL,NULL,1,1)",
          ),
        );
        await bumps(
          'product_links update',
          () => sql("UPDATE product_links SET label='a' WHERE id='l'"),
        );
        await bumps(
          'product_links delete',
          () => sql("DELETE FROM product_links WHERE id='l'"),
        );
        await bumps('outfit_slots insert', () => slot('s', 'o'));
        await bumps(
          'outfit_slots update',
          () => sql("UPDATE outfit_slots SET label='z' WHERE id='s'"),
        );
        await bumps(
          'slot_options insert',
          () => sql("INSERT INTO slot_options VALUES ('so','s','p',1,0)"),
        );
        await bumps(
          'slot_options update',
          () => sql("UPDATE slot_options SET position=1 WHERE id='so'"),
        );
        await bumps(
          'slot_options delete',
          () => sql("DELETE FROM slot_options WHERE id='so'"),
        );
        await bumps(
          'outfit_slots delete',
          () => sql("DELETE FROM outfit_slots WHERE id='s'"),
        );
        await bumps(
          'products delete',
          () => sql("DELETE FROM products WHERE id='p'"),
        );
        await bumps(
          'outfits delete',
          () => sql("DELETE FROM outfits WHERE id='o'"),
        );
        await bumps(
          'media delete',
          () => sql("DELETE FROM media_assets WHERE id='m'"),
        );
        await bumps(
          'categories insert',
          () => sql("INSERT INTO categories (id, name) VALUES ('c', 'C')"),
        );
        await bumps(
          'categories update',
          () => sql("UPDATE categories SET name='D' WHERE id='c'"),
        );
        await bumps(
          'categories delete',
          () => sql("DELETE FROM categories WHERE id='c'"),
        );
        await bumps(
          'app_settings insert',
          () => sql("INSERT INTO app_settings VALUES ('k', '1')"),
        );
        await bumps(
          'app_settings update',
          () => sql("UPDATE app_settings SET value_json='2' WHERE \"key\"='k'"),
        );
        await bumps(
          'app_settings delete',
          () => sql("DELETE FROM app_settings WHERE \"key\"='k'"),
        );
      },
    );

    test('cascaded deletes also bump the revision', () async {
      await outfit('o');
      await slot('s', 'o');
      final before = await db.currentRevision();
      await sql("DELETE FROM outfits WHERE id='o'");
      // outfit delete + cascaded slot delete = at least 2 bumps.
      expect(await db.currentRevision(), greaterThanOrEqualTo(before + 2));
    });

    test('a failed (rolled back) write does not change the revision', () async {
      final before = await db.currentRevision();
      await expectConstraintFailure(
        () => db.transaction(() async {
          await outfit('o');
          await sql("INSERT INTO outfit_images VALUES ('i','o','nope',0)");
        }),
      );
      expect(await db.currentRevision(), before);
      expect(await count('outfits'), 0);
    });

    test('reading and touching dataset_meta alone does not recurse', () async {
      await sql('UPDATE dataset_meta SET updated_at = 5 WHERE id = 1');
      expect(await db.currentRevision(), 0);
    });
  });
}
