import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/widgets/media_image.dart';

import '../../support/app_harness.dart';
import '../../support/fixture.dart';

Future<void> _seed(Fixture f) async {
  await f.products.create(
    title: 'Giày lười da',
    imagePath: f.newImage(),
    url: 'https://shop.vn/giay',
  );
}

/// The placeholder of a thumbnail (not the hanger icon of the tab bar).
final _hanger = find.descendant(
  of: find.byType(MediaThumb),
  matching: find.byIcon(Icons.checkroom_outlined),
);

bool _thumbOnDisk(Fixture f) {
  final dir = Directory(f.services.paths.thumbnailsDir);
  return dir.existsSync() && dir.listSync().whereType<File>().isNotEmpty;
}

Future<void> _openWishlist(WidgetTester t, Fixture f) async {
  await t.tap(find.text('Muốn mua').last);
  await settleReal(
    t,
    until: () => find.text('Giày lười da').evaluate().isNotEmpty,
  );
  await settleReal(t, until: () => _hanger.evaluate().isEmpty);
}

/// Simulates Android trimming memory: decoded pictures are dropped.
void _trimMemory() {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
}

void main() {
  appTest(
    'UX3-02: sau Dọn bộ nhớ đệm, ảnh nhỏ hiện lại (không thành móc áo)',
    (t, f) async {
      await settleReal(t);
      await _openWishlist(t, f);
      expect(_hanger, findsNothing);
      expect(_thumbOnDisk(f), isTrue);

      await t.tap(find.text('Bộ đồ').last);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Cài đặt'));
      await t.pumpAndSettle();
      await t.tap(find.text('Dọn bộ nhớ đệm ảnh'));
      await settleReal(
        t,
        until: () => find.text('Đã dọn bộ nhớ đệm ảnh.').evaluate().isNotEmpty,
      );
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();

      _trimMemory();
      await _openWishlist(t, f);
      expect(_hanger, findsNothing);
      expect(_thumbOnDisk(f), isTrue);
    },
    seed: _seed,
  );

  appTest('UX3-02: file ảnh nhỏ bị xoá ngoài app thì tự tạo lại', (t, f) async {
    await settleReal(t);
    await _openWishlist(t, f);
    expect(_hanger, findsNothing);

    // Files gone without the app knowing (e.g. Android cleared the cache):
    // the thumbnail provider still holds the old path.
    await t.runAsync(() => f.services.thumbnails.clear());
    _trimMemory();
    await t.tap(find.text('Giày lười da'));
    await settleReal(t, until: () => _thumbOnDisk(f));
    await settleReal(t, until: () => _hanger.evaluate().isEmpty);
    expect(_hanger, findsNothing);
    expect(_thumbOnDisk(f), isTrue);
  }, seed: _seed);
}
