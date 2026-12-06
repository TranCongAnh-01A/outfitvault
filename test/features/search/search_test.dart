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
}
