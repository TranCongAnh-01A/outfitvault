import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/outfits/data/outfit_repository.dart';
import 'package:outfitvault/features/outfits/domain/outfit_metrics.dart';

SlotView slot(
  String id, {
  String? product,
  String? status,
  int? price,
  bool required = true,
}) => SlotView(
  slotId: id,
  label: id,
  position: 0,
  isRequired: required,
  productId: product,
  purchaseStatus: status,
  referencePriceVnd: price,
);

void main() {
  test('T12: Outfit rỗng không báo Ready to Wear', () {
    final m = OutfitMetrics.fromSlots(const []);
    expect(m.hasRequired, isFalse);
    expect(m.readyToWear, isFalse);
  });

  test('T43: có Slot nhưng không bắt buộc thì không chia 0, không Ready', () {
    final m = OutfitMetrics.fromSlots([
      slot('a', product: 'p', status: 'owned', required: false),
    ]);
    expect(m.requiredTotal, 0);
    expect(m.hasRequired, isFalse);
    expect(m.readyToWear, isFalse);
  });

  test(
    'tiến độ đếm Slot bắt buộc có Product owned; Slot tùy chọn không tính',
    () {
      final m = OutfitMetrics.fromSlots([
        slot('a', product: 'p1', status: 'owned'),
        slot('b', product: 'p2', status: 'wishlist'),
        slot('c'),
        slot('d', product: 'p3', status: 'wishlist', required: false),
      ]);
      expect(m.requiredTotal, 3);
      expect(m.requiredOwned, 1);
      expect(m.readyToWear, isFalse);
    },
  );

  test('Ready to Wear khi mọi Slot bắt buộc đã owned', () {
    final m = OutfitMetrics.fromSlots([
      slot('a', product: 'p1', status: 'owned'),
      slot('b', product: 'p2', status: 'owned'),
      slot('c', product: 'p3', status: 'wishlist', required: false),
    ]);
    expect(m.readyToWear, isTrue);
  });

  test('T11: Product lặp ở hai Slot chỉ cộng một lần', () {
    final m = OutfitMetrics.fromSlots([
      slot('a', product: 'p', status: 'wishlist', price: 100000),
      slot('b', product: 'p', status: 'wishlist', price: 100000),
    ]);
    expect(m.totalReferenceVnd, 100000);
    expect(m.wishlistVnd, 100000);
  });

  test(
    'còn muốn mua / đã đặt / tổng; null khác 0; owned không vào còn muốn mua',
    () {
      final m = OutfitMetrics.fromSlots([
        slot('a', product: 'p1', status: 'wishlist', price: 289000),
        slot('b', product: 'p2', status: 'ordered', price: 350000),
        slot('c', product: 'p3', status: 'owned', price: 500000),
        slot('d', product: 'p4', status: 'wishlist'),
        slot('e', product: 'p5', status: 'wishlist', price: 0),
      ]);
      expect(m.wishlistVnd, 289000);
      expect(m.orderedVnd, 350000);
      expect(m.totalReferenceVnd, 1139000);
      expect(m.unknownPriceCount, 1);
    },
  );
}
