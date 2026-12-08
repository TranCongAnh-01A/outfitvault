import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/core/utils/image_framing.dart';
import 'package:path/path.dart' as p;

/// Top half red, bottom half blue.
img.Image _twoTone(int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fillRect(
    image,
    x1: 0,
    y1: 0,
    x2: w - 1,
    y2: h ~/ 2 - 1,
    color: img.ColorRgb8(220, 0, 0),
  );
  img.fillRect(
    image,
    x1: 0,
    y1: h ~/ 2,
    x2: w - 1,
    y2: h - 1,
    color: img.ColorRgb8(0, 0, 220),
  );
  return image;
}

bool _red(img.Image im, int x, int y) {
  final px = im.getPixel(x, y);
  return px.r > 150 && px.b < 100;
}

bool _blue(img.Image im, int x, int y) {
  final px = im.getPixel(x, y);
  return px.b > 150 && px.r < 100;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PH-09: decodeLongEdge', () {
    test('ảnh vừa khung chỉ cần cỡ đầu ra (~2048), không cần ảnh gốc', () {
      // 4000x3000 landscape in a square frame, whole picture visible.
      expect(decodeLongEdge(4 / 3, const Framing(), 1), closeTo(2050, 2));
      // 3000x4000 portrait in a square frame: long edge is the height.
      expect(decodeLongEdge(3 / 4, const Framing(), 1), closeTo(2050, 2));
      // Portrait frame 3:4: output is 1536 wide; a 3:4 picture fills it.
      expect(decodeLongEdge(3 / 4, const Framing(), 3 / 4), closeTo(2050, 2));
    });

    test('phóng to cần nhiều điểm ảnh hơn, theo đúng tỉ lệ phóng', () {
      final fit = decodeLongEdge(4 / 3, const Framing(), 1);
      final zoomed = decodeLongEdge(4 / 3, const Framing(zoom: 3), 1);
      expect(zoomed, closeTo((fit - 2) * 3 + 2, 3));
    });

    test('giải mã ở cỡ này cho ra đúng cỡ đầu ra như ảnh gốc', () {
      const aspect = 4 / 3;
      const framing = Framing(zoom: 1.4, dx: 0.1);
      final long = decodeLongEdge(aspect, framing, 1);
      final full = renderFraming(
        img.Image(width: 4000, height: 3000),
        framing,
        1,
      );
      final small = renderFraming(
        img.Image(width: long, height: (long / aspect).round()),
        framing,
        1,
      );
      expect(small.width, full.width);
      expect(small.height, full.height);
    });
  });

  testWidgets('PH-09: đường nhanh giữ đúng chiều xoay EXIF như đường cũ', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final dir = Directory.systemTemp.createTempSync('framing_fast');
      addTearDown(() => dir.deleteSync(recursive: true));
      // Stored landscape 400x200 (left red, right blue after rotating the
      // two-tone portrait); EXIF 6 says "rotate 90° clockwise to view", so
      // upright it is a 200x400 portrait: red on top, blue below.
      final upright = _twoTone(200, 400);
      final stored = img.copyRotate(upright, angle: -90);
      stored.exif.imageIfd.orientation = 6;
      final source = File(p.join(dir.path, 'rot.jpg'))
        ..writeAsBytesSync(img.encodeJpg(stored, quality: 95));

      Future<img.Image> run({double? aspect}) async {
        final path = await writeFramedImage(
          sourcePath: source.path,
          framing: const Framing(),
          frameAspect: 3 / 4,
          outputDir: dir,
          imageAspect: aspect,
        );
        return img.decodeJpg(File(path!).readAsBytesSync())!;
      }

      final slow = await run();
      expect(debugLastFramingWasNative, isFalse);
      final fast = await run(aspect: 200 / 400);
      expect(debugLastFramingWasNative, isTrue);
      for (final out in [slow, fast]) {
        expect(out.width / out.height, closeTo(3 / 4, 0.01));
        expect(_red(out, out.width ~/ 2, out.height ~/ 4), isTrue);
        expect(_blue(out, out.width ~/ 2, out.height * 3 ~/ 4), isTrue);
      }
      expect(fast.width, slow.width);
    });
  });
}
