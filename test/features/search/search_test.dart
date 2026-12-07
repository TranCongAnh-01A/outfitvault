import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/search/data/search_repository.dart';

import '../../support/fixture.dart';

void main() {
  late Fixture f;
  late SearchRepository search;
  setUp(() async {
    f = await Fixture.create();
    search = SearchRepository(db: f.services.db, products: f.products);
  });
  tearDown(() => f.dispose());

  test('T14: gõ "dam" tìm ra "Đầm đen", gõ có dấu cũng ra', () async {
    final p = await f.products.create(
      title: 'Đầm đen',
      url: 'https://a.vn/dam',
    );
    await f.products.create(title: 'Quần jean', url: 'https://a.vn/quan');
    for (final q in ['dam', 'Đầm', 'ĐẦM ĐEN', 'dam den']) {
      final r = await search.search(q);
      expect(r.products.map((e) => e.product.id), [p], reason: q);
    }
    expect((await search.search('xyz')).isEmpty, isTrue);
    expect((await search.search('   ')).isEmpty, isTrue);
  });

  test('tìm Outfit theo tên, ghi chú và tên món liên quan', () async {
    final byTitle = await f.outfits.create(
      title: 'Đi cà phê',
      imagePath: f.newImage(),
    );
    final byNote = await f.outfits.create(
      title: 'Khác',
      imagePath: f.newImage(),
    );
    await f.outfits.update(byNote, title: 'Khác', notes: 'Phối màu đất');
    final byProduct = await f.outfits.create(
      title: 'Văn phòng',
      imagePath: f.newImage(),
    );
    final shirt = await f.products.create(
      title: 'Áo sơ mi trắng',
      url: 'https://a.vn/s',
    );
    final slot = await f.outfits.addSlot(byProduct, label: 'Áo');
    await f.outfits.setSlotProduct(slot, shirt);

    List<String> ids(SearchResults r) =>
        r.outfits.map((e) => e.outfit.id).toList();
    expect(ids(await search.search('ca phe')), [byTitle]);
    expect(ids(await search.search('mau dat')), [byNote]);
    expect(ids(await search.search('so mi')), [byProduct]);
  });

  test('món đã ẩn vẫn tìm được', () async {
    final p = await f.products.create(title: 'Áo len', url: 'https://a.vn/l');
    await f.products.setArchived(p, true);
    expect((await search.search('len')).products, hasLength(1));
  });

  test('UX-07: tách từ, không phụ thuộc thứ tự, bỏ ký tự đặc biệt', () async {
    final a = await f.products.create(title: 'Bo dau', url: 'https://a.vn/1');
    final b = await f.products.create(
      title: '[UX] Bo dau',
      url: 'https://a.vn/2',
    );
    final dam = await f.products.create(title: 'Đầm', url: 'https://a.vn/3');
    final shirt = await f.products.create(
      title: 'Áo sơ mi',
      url: 'https://a.vn/4',
    );
    Future<Set<String>> ids(String q) async =>
        (await search.search(q)).products.map((e) => e.product.id).toSet();
    expect(await ids('dau bo'), {a, b});
    expect(await ids('ux bo'), {b});
    expect(await ids('dam'), {dam});
    expect(await ids('ao so mi'), {shirt});
    expect(await ids('somi'), {shirt});
  });

  test(
    'UX-07: khớp cả khi search_key lưu trong DB còn dấu (dữ liệu cũ)',
    () async {
      final p = await f.products.create(title: 'Đầm', url: 'https://a.vn/x');
      await f.services.db.customStatement(
        "UPDATE products SET search_key = 'Đầm' WHERE id = ?",
        [p],
      );
      expect((await search.search('dam')).products, hasLength(1));
    },
  );

  test('UX-06: kết quả tìm tự làm mới sau khi xóa', () async {
    final o = await f.outfits.create(title: 'Đi biển', imagePath: f.newImage());
    final p = await f.products.create(title: 'Mũ biển', url: 'https://a.vn/m');
    final seen = <SearchResults>[];
    final sub = search.watch('bien').listen(seen.add);
    Future<void> waitFor(bool Function(SearchResults) ok) async {
      for (var i = 0; i < 100; i++) {
        if (seen.isNotEmpty && ok(seen.last)) return;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      fail('stream did not refresh');
    }

    await waitFor((r) => r.outfits.length == 1 && r.products.length == 1);
    await f.outfits.delete(o);
    await f.products.delete(p);
    await waitFor((r) => r.isEmpty);
    await sub.cancel();
  });

  group('UX2-14', () {
    test('"giay" ra món thuộc danh mục Giày (spec M06)', () async {
      final shoes = (await f.services.db.select(f.services.db.categories).get())
          .firstWhere((c) => c.name == 'Giày');
      final sandal = await f.products.create(
        title: 'Sandal quai mảnh',
        url: 'https://a.vn/sandal',
        categoryId: shoes.id,
      );
      final r = await search.search('giay');
      expect(r.products.map((e) => e.product.id), [sandal]);
    });

    test('khớp đầu từ lên trước ("be": Áo be trước Áo bomber)', () async {
      final bomber = await f.products.create(
        title: 'Áo bomber',
        url: 'https://a.vn/1',
      );
      final beige = await f.products.create(
        title: 'Áo màu be',
        url: 'https://a.vn/2',
      );
      final r = await search.search('be');
      expect(r.products.map((e) => e.product.id), [beige, bomber]);
    });

    test('bộ đồ hiện ra nhờ món thì nói tên món', () async {
      final o = await f.outfits.create(
        title: 'Văn phòng',
        imagePath: f.newImage(),
      );
      final shirt = await f.products.create(
        title: 'Áo sơ mi trắng',
        url: 'https://a.vn/s',
      );
      final slot = await f.outfits.addSlot(o, label: 'Áo');
      await f.outfits.setSlotProduct(slot, shirt);
      final r = await search.search('so mi');
      expect(r.outfitMatchedBy[o], 'Áo sơ mi trắng');
      expect((await search.search('van phong')).outfitMatchedBy, isEmpty);
    });

    test('UX3-07: "Có món" nêu món khớp nhiều từ nhất', () async {
      final o = await f.outfits.create(
        title: 'Basic trắng đen',
        imagePath: f.newImage(),
      );
      final tee = await f.products.create(
        title: 'Áo thun trắng cổ tròn',
        url: 'https://a.vn/t',
      );
      final shoes = await f.products.create(
        title: 'Giày sneaker trắng',
        url: 'https://a.vn/g',
      );
      final s1 = await f.outfits.addSlot(o, label: 'Áo');
      await f.outfits.setSlotProduct(s1, tee);
      final s2 = await f.outfits.addSlot(o, label: 'Giày');
      await f.outfits.setSlotProduct(s2, shoes);
      // Title "Basic trắng đen" holds "trang" but not "sneaker".
      final r = await search.search('sneaker trang');
      expect(r.outfitMatchedBy[o], 'Giày sneaker trắng');
    });

    test('bestMatchingItem chọn món khớp nhiều từ, hoà thì món đầu', () {
      expect(
        bestMatchingItem(['Áo trắng', 'Giày trắng da'], ['trang', 'da']),
        'Giày trắng da',
      );
      expect(
        bestMatchingItem(['Áo trắng', 'Giày trắng'], ['trang']),
        'Áo trắng',
      );
      expect(bestMatchingItem(['Áo'], ['quan']), isNull);
    });
  });
}
