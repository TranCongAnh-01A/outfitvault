import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/outfits/data/outfit_repository.dart';
import 'package:outfitvault/features/outfits/domain/slot_reuse.dart';

SlotView _slot(
  String id,
  String label, {
  String? categoryId,
  String? productId,
}) => SlotView(
  slotId: id,
  label: label,
  position: 0,
  isRequired: true,
  categoryId: categoryId,
  productId: productId,
);

void main() {
  group('UX4-03 suggestedEmptySlot', () {
    final slots = [
      _slot('top', 'Áo', productId: 'p1'),
      _slot('shoes', 'Giày', categoryId: 'cat-shoes'),
      _slot('jacket', 'Áo khoác'),
      _slot('ao', 'Áo'),
    ];

    test('không khớp thì không tự chọn (quần jean không vào Giày)', () {
      expect(
        suggestedEmptySlot(slots, name: 'Quần Jean Nam Ống Suông Wash Nhẹ'),
        isNull,
      );
      expect(suggestedEmptySlot(slots), isNull);
    });

    test('khớp theo danh mục', () {
      expect(
        suggestedEmptySlot(slots, categoryId: 'cat-shoes')?.slotId,
        'shoes',
      );
      expect(
        suggestedEmptySlot(
          slots,
          categoryId: 'cat-jacket',
          categoryName: 'Áo khoác',
        )?.slotId,
        'jacket',
      );
    });

    test('khớp theo tên món, không dấu, ưu tiên tên vị trí dài nhất', () {
      expect(
        suggestedEmptySlot(slots, name: 'Giày sneaker trắng')?.slotId,
        'shoes',
      );
      expect(suggestedEmptySlot(slots, name: 'giay 1')?.slotId, 'shoes');
      expect(
        suggestedEmptySlot(slots, name: 'Áo khoác bò wash')?.slotId,
        'jacket',
      );
      expect(suggestedEmptySlot(slots, name: 'Áo thun basic')?.slotId, 'ao');
    });

    test('chỉ khớp nguyên từ ("bao" không phải "Áo")', () {
      expect(suggestedEmptySlot(slots, name: 'Bao tay len'), isNull);
    });

    test('vị trí đã có món không được chọn', () {
      expect(
        suggestedEmptySlot([_slot('top', 'Áo', productId: 'p1')], name: 'Áo'),
        isNull,
      );
    });
  });

  test('UX4-01 filledSlotNamed', () {
    final slots = [_slot('a', 'Áo'), _slot('b', 'ao', productId: 'p1')];
    expect(filledSlotNamed(slots, 'ÁO')?.slotId, 'b');
    expect(filledSlotNamed(slots, 'Giày'), isNull);
  });
}
