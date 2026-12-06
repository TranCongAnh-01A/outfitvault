import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/features/products/data/product_repository.dart';
import 'package:outfitvault/features/products/domain/product_filter.dart';

ProductListItem item(
  String id, {
  String status = 'wishlist',
  bool archived = false,
  int? price,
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
}
