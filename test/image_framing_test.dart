import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/core/utils/image_framing.dart';
import 'package:outfitvault/core/widgets/image_adjust_screen.dart';
import 'package:path/path.dart' as p;

img.Image _red(int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(200, 0, 0));
  return image;
}

bool _isRed(img.Image im, int x, int y) {
  final px = im.getPixel(x, y);
  return px.r > 150 && px.g < 80 && px.b < 80;
}

bool _isWhite(img.Image im, int x, int y) {
  final px = im.getPixel(x, y);
  return px.r > 230 && px.g > 230 && px.b > 230;
}

void main() {
  group('Framing', () {
    test('fit keeps the whole picture and pads the rest white', () {
      final out = renderFraming(_red(1000, 1000), const Framing(), 3 / 4);
      expect(out.width / out.height, closeTo(3 / 4, 0.01));
      expect(_isRed(out, out.width ~/ 2, out.height ~/ 2), isTrue);
      expect(_isRed(out, 2, out.height ~/ 2), isTrue);
      expect(_isWhite(out, out.width ~/ 2, 2), isTrue);
    });

    test('fill zoom covers the frame', () {
      final zoom = Framing.fillZoom(1, 3 / 4);
      final out = renderFraming(_red(1000, 1000), Framing(zoom: zoom), 3 / 4);
      for (final (x, y) in [(2, 2), (out.width - 3, out.height - 3)]) {
        expect(_isRed(out, x, y), isTrue);
      }
    });

    test('shrinking and moving puts the picture where asked', () {
      final out = renderFraming(
        _red(800, 800),
        const Framing(zoom: 0.5, dx: 0.25, dy: -0.25),
        1,
      );
      final w = out.width;
      expect(_isRed(out, w * 3 ~/ 4, w ~/ 4), isTrue);
      expect(_isWhite(out, w ~/ 4, w * 3 ~/ 4), isTrue);
    });

    test('output stays between the minimum and maximum size', () {
      final tiny = renderFraming(_red(80, 60), const Framing(), 1);
      expect(tiny.width, 600);
      final huge = renderFraming(_red(5000, 4000), const Framing(), 3 / 4);
      expect(huge.height, lessThanOrEqualTo(2048));
    });

    test('clamped keeps zoom in range', () {
      final f = const Framing(zoom: 99).clamped(1, 1);
      expect(f.zoom, 5);
      expect(const Framing(zoom: 0.01).clamped(1, 1).zoom, Framing.minZoom);
    });

    test('UX3-06: shrunk and dragged to a corner still covers the centre', () {
      // The tester's case: smallest size, dragged far into a corner.
      for (final (imageAspect, frameAspect) in [
        (1.0, 1.0),
        (4 / 3, 3 / 4),
        (9 / 16, 1.0),
        (3.0, 3 / 4),
      ]) {
        for (final (dx, dy) in [(5.0, 5.0), (-5.0, 5.0), (5.0, -5.0)]) {
          final f = Framing(
            zoom: 0.01,
            dx: dx,
            dy: dy,
          ).clamped(imageAspect, frameAspect);
          final at = f.place(imageAspect, frameAspect * 100, 100);
          final cx = frameAspect * 50;
          expect(at.left, lessThanOrEqualTo(cx + 1e-9));
          expect(at.left + at.width, greaterThanOrEqualTo(cx - 1e-9));
          expect(at.top, lessThanOrEqualTo(50 + 1e-9));
          expect(at.top + at.height, greaterThanOrEqualTo(50 - 1e-9));
          // A picture smaller than the frame stays inside it.
          expect(at.left, greaterThanOrEqualTo(-1e-9));
          expect(at.top, greaterThanOrEqualTo(-1e-9));
        }
      }
    });

    test('UX3-06: a picture larger than the frame leaves no white band', () {
      final zoom = Framing.fillZoom(1, 3 / 4) * 1.5;
      final f = Framing(zoom: zoom, dx: 9, dy: -9).clamped(1, 3 / 4);
      final at = f.place(1, 75, 100);
      expect(at.left, lessThanOrEqualTo(1e-9));
      expect(at.top, lessThanOrEqualTo(1e-9));
      expect(at.left + at.width, greaterThanOrEqualTo(75 - 1e-9));
      expect(at.top + at.height, greaterThanOrEqualTo(100 - 1e-9));
      final out = renderFraming(_red(400, 400), f, 3 / 4);
      for (final (x, y) in [(1, 1), (out.width - 2, out.height - 2)]) {
        expect(_isRed(out, x, y), isTrue);
      }
    });

    test('UX3-06: saved picture after a corner drag is not mostly white', () {
      final f = const Framing(zoom: 0.5, dx: 0.5, dy: 0.5).clamped(1, 1);
      final out = renderFraming(_red(400, 400), f, 1);
      expect(_isRed(out, out.width ~/ 2, out.height ~/ 2), isTrue);
    });

    test('writes a new file and leaves the source alone', () async {
      final dir = Directory.systemTemp.createTempSync('framing');
      addTearDown(() => dir.deleteSync(recursive: true));
      final source = File(p.join(dir.path, 'a.png'))
        ..writeAsBytesSync(img.encodePng(_red(300, 200)));
      final before = source.readAsBytesSync();
      final path = await writeFramedImage(
        sourcePath: source.path,
        framing: const Framing(),
        frameAspect: 1,
        outputDir: dir,
      );
      expect(path, isNot(source.path));
      final out = img.decodeJpg(File(path!).readAsBytesSync())!;
      expect(out.width, out.height);
      expect(source.readAsBytesSync(), before);

      final bad = File(p.join(dir.path, 'bad.jpg'))..writeAsStringSync('x');
      expect(
        await writeFramedImage(
          sourcePath: bad.path,
          framing: const Framing(),
          frameAspect: 1,
          outputDir: dir,
        ),
        isNull,
      );
    });
  });

  testWidgets('adjust screen: keep original returns the source path', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('framing_ui');
    addTearDown(() => dir.deleteSync(recursive: true));
    final source = File(p.join(dir.path, 'a.png'))
      ..writeAsBytesSync(img.encodePng(_red(300, 200)));

    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showImageAdjust(context, source.path, 1),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(Slider), findsOneWidget);
    ChoiceChip chip(String label) =>
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
    expect(chip('Vừa khung').selected, isTrue);
    await tester.tap(find.text('Lấp đầy khung'));
    await tester.pump();
    expect(tester.widget<Slider>(find.byType(Slider)).value, greaterThan(0));
    // UX3-14: the chosen mode is marked; the magnifiers really zoom.
    expect(chip('Lấp đầy khung').selected, isTrue);
    expect(chip('Vừa khung').selected, isFalse);
    final before = tester.widget<Slider>(find.byType(Slider)).value;
    await tester.tap(find.byTooltip('Phóng to'));
    await tester.pump();
    expect(
      tester.widget<Slider>(find.byType(Slider)).value,
      greaterThan(before),
    );
    expect(chip('Lấp đầy khung').selected, isFalse);
    await tester.tap(find.text('Giữ nguyên ảnh gốc'));
    await tester.pumpAndSettle();
    expect(result, source.path);
  });

  test('UX3-01: discardFramedTemp only deletes framed temp files', () {
    final dir = Directory.systemTemp.createTempSync('ov_framed_discard');
    addTearDown(() => dir.deleteSync(recursive: true));
    final framed = File(p.join(dir.path, 'framed_9.jpg'))
      ..writeAsBytesSync([1]);
    final original = File(p.join(dir.path, 'photo.jpg'))..writeAsBytesSync([1]);
    final elsewhere = Directory.systemTemp.createTempSync('ov_other');
    addTearDown(() => elsewhere.deleteSync(recursive: true));
    final outside = File(p.join(elsewhere.path, 'framed_1.jpg'))
      ..writeAsBytesSync([1]);

    discardFramedTemp(original.path, dir: dir);
    discardFramedTemp(outside.path, dir: dir);
    discardFramedTemp(null, dir: dir);
    expect(original.existsSync(), isTrue);
    expect(outside.existsSync(), isTrue);

    discardFramedTemp(framed.path, dir: dir);
    expect(framed.existsSync(), isFalse);
  });

  test('old framed temp files are pruned, others are kept', () {
    final dir = Directory.systemTemp.createTempSync('ov_framed');
    addTearDown(() => dir.deleteSync(recursive: true));
    final now = DateTime(2026, 12, 7, 12);
    File old() => File(p.join(dir.path, 'framed_1.jpg'))..writeAsBytesSync([1]);
    final stale = old()
      ..setLastModifiedSync(now.subtract(const Duration(days: 2)));
    final fresh = File(p.join(dir.path, 'framed_2.jpg'))
      ..writeAsBytesSync([1])
      ..setLastModifiedSync(now.subtract(const Duration(hours: 1)));
    final other = File(p.join(dir.path, 'keep_me.jpg'))
      ..writeAsBytesSync([1])
      ..setLastModifiedSync(now.subtract(const Duration(days: 5)));
    pruneFramedTemp(dir, now: now);
    expect(stale.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue);
    expect(other.existsSync(), isTrue);
  });
}
