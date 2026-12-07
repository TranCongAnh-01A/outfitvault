import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/features/products/data/product_repository.dart';
import 'package:outfitvault/features/products/domain/product_filter.dart';

ProductListItem item(
  String id, {
  String status = 'wishlist',
  bool archived = false,
  int? price,
  int? paid,
  String? category,
  String title = 'x',
}) => ProductListItem(
  product: Product(
    id: id,
    title: title,
    searchKey: title.toLowerCase(),
    categoryId: category,
    purchaseStatus: status,
    isArchived: archived,
    referencePriceVnd: price,
    purchasePriceVnd: paid,
    createdAt: 1,
    updatedAt: 1,
  ),
);

void main() {
  final all = [
    item('a', price: 100000, category: 'cat-top'),
    item('b', status: 'ordered', price: 200000),
    item('c', status: 'owned', category: 'cat-top'),
    item('d', archived: true, price: 50000),
    item('e', status: 'owned', archived: true),
  ];

  test('Wishlist: muốn mua + đã đặt, ẩn món archived mặc định', () {
    final r = filterProducts(
      all,
      const ProductFilter(statuses: {'wishlist', 'ordered'}),
    );
    expect(r.map((e) => e.product.id), ['a', 'b']);
  });

  test('lọc chỉ Muốn mua / chỉ Đã đặt', () {
    expect(
      filterProducts(
        all,
        const ProductFilter(statuses: {'ordered'}),
      ).map((e) => e.product.id),
      ['b'],
    );
  });

  test('T37: bật xem món ẩn thì hiện lại, trạng thái sở hữu giữ nguyên', () {
    final r = filterProducts(
      all,
      const ProductFilter(statuses: {'owned'}, includeArchived: true),
    );
    expect(r.map((e) => e.product.id), ['c', 'e']);
    final hidden = filterProducts(
      all,
      const ProductFilter(statuses: {'owned'}),
    );
    expect(hidden.map((e) => e.product.id), ['c']);
  });

  test('lọc danh mục và giá đã biết/chưa biết (null ≠ 0)', () {
    const st = {'wishlist', 'ordered', 'owned'};
    expect(
      filterProducts(
        all,
        const ProductFilter(statuses: st, categoryId: 'cat-top'),
      ).map((e) => e.product.id),
      ['a', 'c'],
    );
    expect(
      filterProducts(
        all,
        const ProductFilter(statuses: st, price: PriceFilter.known),
      ).map((e) => e.product.id),
      ['a', 'b'],
    );
    expect(
      filterProducts(
        all,
        const ProductFilter(statuses: st, price: PriceFilter.unknown),
      ).map((e) => e.product.id),
      ['c'],
    );
  });

  test('tổng Còn muốn mua chỉ tính wishlist, khử trùng, bỏ qua giá null', () {
    final list = [
      item('a', price: 100000),
      item('b', status: 'ordered', price: 200000),
      item('c', price: null),
      item('d', price: 0),
    ];
    final t = wishlistTotal(list);
    expect(t.sumVnd, 100000);
    expect(t.unknownCount, 1);
  });

  test('UX2-05: tổng Đã đặt riêng, lọc "Đã đặt" không còn 0đ', () {
    final list = [
      item('a', price: 100000),
      item('b', status: 'ordered', price: 980000),
      item('c', status: 'ordered', price: 159000),
      item('d', status: 'ordered'),
    ];
    final t = orderedTotal(list);
    expect(t.sumVnd, 1139000);
    expect(t.unknownCount, 1);
    expect(wishlistTotal(list).sumVnd, 100000);
  });

  test('UX2-16: sắp xếp theo giá, món chưa có giá ở cuối', () {
    final list = [
      item('a', price: 300),
      item('b'),
      item('c', price: 100),
      item('d', status: 'owned', price: 999, paid: 200),
    ];
    List<String> ids(ProductSort s) =>
        sortProducts(list, s).map((e) => e.product.id).toList();
    expect(ids(ProductSort.recent), ['a', 'b', 'c', 'd']);
    expect(ids(ProductSort.priceAsc), ['c', 'd', 'a', 'b']);
    expect(ids(ProductSort.priceDesc), ['a', 'd', 'c', 'b']);
  });

  test('UX2-07: món cùng danh mục với vị trí lên đầu, giữ thứ tự', () {
    final list = [
      item('a', category: 'cat-top'),
      item('b', category: 'cat-shoes'),
      item('c'),
      item('d', category: 'cat-shoes'),
    ];
    final r = rankForCategory(list, 'cat-shoes');
    expect(r.items.map((e) => e.product.id), ['b', 'd', 'a', 'c']);
    expect(r.matching, 2);
    expect(rankForCategory(list, null).matching, 0);
  });
}
