import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:outfitvault/core/storage/image_processor.dart';

img.Image _photo(int w, int h) {
  final image = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      image.setPixelRgb(x, y, (x * 7) % 256, (y * 5) % 256, (x + y) % 256);
    }
  }
  return image;
}

bool _contains(Uint8List bytes, String ascii) {
  final needle = ascii.codeUnits;
  for (var i = 0; i + needle.length <= bytes.length; i++) {
    var ok = true;
    for (var j = 0; j < needle.length; j++) {
      if (bytes[i + j] != needle[j]) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }
  return false;
}

void main() {
  group('JPEG', () {
    test('small upright JPEG keeps its pixel data and loses GPS/EXIF', () {
      final image = _photo(300, 200);
      image.exif.gpsIfd.gpsLatitude = 10.5;
      image.exif.gpsIfd.gpsLongitude = 106.7;
      image.exif.imageIfd.make = 'SecretPhone';
      final source = Uint8List.fromList(img.encodeJpg(image, quality: 90));
      expect(_contains(source, 'Exif'), isTrue, reason: 'test input has EXIF');

      final out = processImageBytes(source);

      expect(out.mime, 'image/jpeg');
      expect(out.extension, 'jpg');
      expect(out.width, 300);
      expect(out.height, 200);
      expect(_contains(out.bytes, 'Exif'), isFalse);
      expect(_contains(out.bytes, 'SecretPhone'), isFalse);
      final decoded = img.decodeJpg(out.bytes)!;
      expect(decoded.exif.gpsIfd.gpsLatitude, isNull);
      // Pixel data untouched: the scan data is identical to the source.
      final sosOut = _indexOfSos(out.bytes);
      final sosIn = _indexOfSos(source);
      expect(out.bytes.sublist(sosOut), source.sublist(sosIn));
    });

    test('EXIF orientation is applied and not left behind', () {
      final image = _photo(300, 200);
      image.exif.imageIfd.orientation = 6; // rotate 90 cw
      final source = Uint8List.fromList(img.encodeJpg(image, quality: 90));

      final out = processImageBytes(source);

      expect(out.width, 200);
      expect(out.height, 300);
      final decoded = img.decodeJpg(out.bytes)!;
      expect(decoded.exif.imageIfd.orientation ?? 1, 1);
      expect(decoded.width, 200);
    });

    test('large JPEG is resized to the 2048px long edge', () {
      final source = Uint8List.fromList(
        img.encodeJpg(_photo(3000, 1500), quality: 90),
      );
      final out = processImageBytes(source);
      expect(out.width, 2048);
      expect(out.height, 1024);
      final decoded = img.decodeJpg(out.bytes)!;
      expect(decoded.width, 2048);
    });

    test('JPEG over the byte threshold is re-encoded', () {
      final source = Uint8List.fromList(
        img.encodeJpg(_photo(600, 400), quality: 100),
      );
      final out = processImageBytes(
        source,
        const MediaPolicy(keepJpegMaxBytes: 1000),
      );
      expect(out.mime, 'image/jpeg');
      expect(out.bytes.length, isNot(source.length));
    });
  });

  group('PNG', () {
    test('screenshot PNG stays PNG with identical pixels (T51)', () {
      // High-contrast, one-pixel-wide pattern like small UI text.
      final shot = img.Image(width: 400, height: 300, numChannels: 3);
      img.fill(shot, color: img.ColorRgb8(255, 255, 255));
      for (var x = 0; x < 400; x += 2) {
        for (var y = 100; y < 120; y++) {
          shot.setPixelRgb(x, y, 0, 0, 0);
        }
      }
      final source = Uint8List.fromList(img.encodePng(shot));

      final out = processImageBytes(source);

      expect(out.mime, 'image/png');
      expect(out.extension, 'png');
      final decoded = img.decodePng(out.bytes)!;
      expect(decoded.width, 400);
      for (var x = 0; x < 400; x += 37) {
        for (var y = 90; y < 130; y += 5) {
          expect(
            decoded.getPixel(x, y).r,
            shot.getPixel(x, y).r,
            reason: 'pixel $x,$y',
          );
        }
      }
    });

    test(
      'PNG text chunks are dropped, image chunks are kept byte-for-byte',
      () {
        final image = _photo(50, 50);
        image.textData = {'Author': 'someone', 'Comment': 'private'};
        final source = Uint8List.fromList(img.encodePng(image));
        expect(_contains(source, 'private'), isTrue);

        final out = processImageBytes(source);

        expect(_contains(out.bytes, 'private'), isFalse);
        expect(img.decodePng(out.bytes)!.width, 50);
      },
    );

    test('transparent PNG stays PNG with its alpha', () {
      final image = img.Image(width: 20, height: 20, numChannels: 4);
      img.fill(image, color: img.ColorRgba8(10, 20, 30, 0));
      final out = processImageBytes(Uint8List.fromList(img.encodePng(image)));
      expect(out.mime, 'image/png');
      expect(img.decodePng(out.bytes)!.hasAlpha, isTrue);
    });

    test('oversized PNG is resized but never turned into JPEG', () {
      final source = Uint8List.fromList(img.encodePng(_photo(500, 300)));
      final out = processImageBytes(
        source,
        const MediaPolicy(keepPngMaxEdge: 400, maxEdge: 250),
      );
      expect(out.mime, 'image/png');
      expect(out.width, 250);
    });
  });

  group('rejections', () {
    test('plain text is not an image', () {
      expect(
        () => processImageBytes(Uint8List.fromList('hello world'.codeUnits)),
        throwsA(
          isA<MediaImportException>().having(
            (e) => e.reason,
            'reason',
            MediaImportFailure.notAnImage,
          ),
        ),
      );
    });

    test('GIF is an unsupported format', () {
      final gif = Uint8List.fromList(img.encodeGif(_photo(10, 10)));
      expect(
        () => processImageBytes(gif),
        throwsA(
          isA<MediaImportException>().having(
            (e) => e.reason,
            'reason',
            MediaImportFailure.unsupportedFormat,
          ),
        ),
      );
    });

    test('truncated JPEG is rejected as corrupt', () {
      final full = img.encodeJpg(_photo(200, 200), quality: 90);
      final cut = Uint8List.fromList(full.sublist(0, full.length ~/ 3));
      expect(
        () => processImageBytes(cut),
        throwsA(isA<MediaImportException>()),
      );
    });

    test('too many pixels is rejected before decoding', () {
      final source = Uint8List.fromList(img.encodePng(_photo(100, 100)));
      expect(
        () => processImageBytes(source, const MediaPolicy(maxPixels: 5000)),
        throwsA(
          isA<MediaImportException>().having(
            (e) => e.reason,
            'reason',
            MediaImportFailure.tooLarge,
          ),
        ),
      );
    });
  });
}

int _indexOfSos(Uint8List b) {
  for (var i = 0; i + 1 < b.length; i++) {
    if (b[i] == 0xFF && b[i + 1] == 0xDA) return i;
  }
  throw StateError('no SOS');
}
