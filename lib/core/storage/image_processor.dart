import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

/// Why an import was rejected. UI messages (Vietnamese) are mapped by the
/// caller; this layer only reports the reason.
enum MediaImportFailure {
  unreadable,
  tooLarge,
  notAnImage,
  unsupportedFormat,
  corrupt,
  saveFailed,
}

class MediaImportException implements Exception {
  const MediaImportException(this.reason, [this.detail = '']);
  final MediaImportFailure reason;
  final String detail;

  @override
  String toString() => 'MediaImportException(${reason.name}) $detail';
}

/// Tunable limits for the storage rules of spec section 8.
class MediaPolicy {
  const MediaPolicy({
    this.maxInputBytes = 32 * 1024 * 1024,
    this.maxPixels = 64 * 1000 * 1000,
    this.maxEdge = 2048,
    this.keepJpegMaxBytes = 3 * 1024 * 1024,
    this.keepPngMaxEdge = 4096,
    this.keepPngMaxBytes = 8 * 1024 * 1024,
    this.jpegQuality = 88,
  });

  final int maxInputBytes;
  final int maxPixels;

  /// Long edge a re-encoded image is resized to (rule 2).
  final int maxEdge;

  /// A JPEG at or below [maxEdge] and this size keeps its pixel bytes (rule 1).
  final int keepJpegMaxBytes;

  /// A PNG within these limits is kept as PNG, bytes untouched (rule 3).
  final int keepPngMaxEdge;
  final int keepPngMaxBytes;

  final int jpegQuality;
}

/// Result of processing one source image, already written to [stagedPath].
class ProcessedImage {
  const ProcessedImage({
    required this.stagedPath,
    required this.mime,
    required this.extension,
    required this.byteSize,
    required this.sha256Hex,
    required this.width,
    required this.height,
  });

  final String stagedPath;
  final String mime;
  final String extension;
  final int byteSize;
  final String sha256Hex;
  final int width;
  final int height;
}

/// Reads [sourcePath], validates and normalises it per spec section 8, writes
/// the result to [stagedPath] and returns its metadata. Runs on a worker
/// isolate so the UI isolate never decodes images.
Future<ProcessedImage> processImageFile({
  required String sourcePath,
  required String stagedPath,
  MediaPolicy policy = const MediaPolicy(),
}) async {
  final Object result = await Isolate.run<Object>(() {
    try {
      return _processSync(sourcePath, stagedPath, policy);
    } on MediaImportException catch (e) {
      return e;
    }
  });
  if (result is MediaImportException) throw result;
  return result as ProcessedImage;
}

ProcessedImage _processSync(
  String sourcePath,
  String stagedPath,
  MediaPolicy policy,
) {
  final source = File(sourcePath);
  final Uint8List input;
  try {
    final length = source.lengthSync();
    if (length == 0) {
      throw const MediaImportException(MediaImportFailure.notAnImage, 'empty');
    }
    if (length > policy.maxInputBytes) {
      throw const MediaImportException(MediaImportFailure.tooLarge);
    }
    input = source.readAsBytesSync();
  } on FileSystemException catch (e) {
    throw MediaImportException(MediaImportFailure.unreadable, e.message);
  }

  final processed = processImageBytes(input, policy);
  try {
    File(stagedPath).writeAsBytesSync(processed.bytes, flush: true);
  } on FileSystemException catch (e) {
    throw MediaImportException(MediaImportFailure.saveFailed, e.message);
  }
  return ProcessedImage(
    stagedPath: stagedPath,
    mime: processed.mime,
    extension: processed.extension,
    byteSize: processed.bytes.length,
    sha256Hex: sha256.convert(processed.bytes).toString(),
    width: processed.width,
    height: processed.height,
  );
}

class ProcessedBytes {
  const ProcessedBytes(
    this.bytes,
    this.mime,
    this.extension,
    this.width,
    this.height,
  );
  final Uint8List bytes;
  final String mime;
  final String extension;
  final int width;
  final int height;
}

/// Pure function behind [processImageFile]; exposed for tests.
///
/// Rules (spec 8):
/// 1. JPEG, upright, long edge <= maxEdge and small: keep pixel bytes, drop
///    EXIF/XMP/comment segments (GPS).
/// 2. Other JPEG: apply EXIF orientation, resize to maxEdge, re-encode 88%.
/// 3. PNG: never converted to JPEG. Kept as PNG (ancillary text/EXIF chunks
///    dropped); only an oversized PNG is resized, still as PNG.
/// 4. Transparency stays PNG. WebP is re-encoded (PNG if alpha, else JPEG).
ProcessedBytes processImageBytes(
  Uint8List input, [
  MediaPolicy policy = const MediaPolicy(),
]) {
  final decoder = img.findDecoderForData(input);
  if (decoder == null) {
    throw const MediaImportException(MediaImportFailure.notAnImage);
  }
  final isJpeg = decoder is img.JpegDecoder;
  final isPng = decoder is img.PngDecoder;
  final isWebp = decoder is img.WebPDecoder;
  if (!isJpeg && !isPng && !isWebp) {
    throw const MediaImportException(MediaImportFailure.unsupportedFormat);
  }

  _requireComplete(input, isJpeg: isJpeg, isPng: isPng);

  final info = decoder.startDecode(input);
  if (info == null || info.width <= 0 || info.height <= 0) {
    throw const MediaImportException(MediaImportFailure.corrupt);
  }
  if (info.width * info.height > policy.maxPixels) {
    throw const MediaImportException(MediaImportFailure.tooLarge, 'pixels');
  }

  final img.Image decoded;
  try {
    final d = decoder.decode(input);
    if (d == null) {
      throw const MediaImportException(MediaImportFailure.corrupt);
    }
    decoded = d;
  } on MediaImportException {
    rethrow;
  } on Object {
    throw const MediaImportException(MediaImportFailure.corrupt);
  }

  final longEdge = decoded.width > decoded.height
      ? decoded.width
      : decoded.height;

  if (isJpeg) {
    // decodeJpg already bakes the orientation into the pixels, so read the
    // raw EXIF: a rotated JPEG must be re-encoded, not byte-copied.
    final orientation = img.decodeJpgExif(input)?.imageIfd.orientation ?? 1;
    final upright = orientation == 1;
    if (upright &&
        longEdge <= policy.maxEdge &&
        input.length <= policy.keepJpegMaxBytes) {
      return ProcessedBytes(
        stripJpegMetadata(input),
        'image/jpeg',
        'jpg',
        decoded.width,
        decoded.height,
      );
    }
    return _encodeJpeg(decoded, policy);
  }

  if (isPng) {
    final keep =
        longEdge <= policy.keepPngMaxEdge &&
        input.length <= policy.keepPngMaxBytes;
    if (keep) {
      return ProcessedBytes(
        stripPngAncillary(input),
        'image/png',
        'png',
        decoded.width,
        decoded.height,
      );
    }
    return _encodePng(_fit(_clean(decoded), policy.maxEdge));
  }

  // WebP (decode only in the `image` package).
  if (decoded.hasAlpha) {
    return _encodePng(_fit(_clean(decoded), policy.maxEdge));
  }
  return _encodeJpeg(decoded, policy);
}

/// The `image` decoders accept truncated files; a half-copied picture must
/// not be stored, so require the end marker of the container.
void _requireComplete(
  Uint8List b, {
  required bool isJpeg,
  required bool isPng,
}) {
  if (isJpeg) {
    // EOI (FF D9), allowing a little trailing padding.
    final from = b.length > 64 ? b.length - 64 : 0;
    for (var i = b.length - 2; i >= from; i--) {
      if (b[i] == 0xFF && b[i + 1] == 0xD9) return;
    }
    throw const MediaImportException(MediaImportFailure.corrupt, 'truncated');
  }
  if (isPng) {
    // IEND chunk type within the last 16 bytes.
    final from = b.length > 16 ? b.length - 16 : 0;
    for (var i = b.length - 8; i >= from; i--) {
      if (b[i] == 0x49 &&
          b[i + 1] == 0x45 &&
          b[i + 2] == 0x4E &&
          b[i + 3] == 0x44) {
        return;
      }
    }
    throw const MediaImportException(MediaImportFailure.corrupt, 'truncated');
  }
}

img.Image _clean(img.Image image) {
  final baked = img.bakeOrientation(image);
  baked.exif.clear();
  return baked;
}

img.Image _fit(img.Image image, int maxEdge) {
  final w = image.width;
  final h = image.height;
  final longEdge = w > h ? w : h;
  if (longEdge <= maxEdge) return image;
  return w >= h
      ? img.copyResize(
          image,
          width: maxEdge,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          image,
          height: maxEdge,
          interpolation: img.Interpolation.average,
        );
}

ProcessedBytes _encodeJpeg(img.Image decoded, MediaPolicy policy) {
  final image = _fit(_clean(decoded), policy.maxEdge);
  final bytes = img.encodeJpg(image, quality: policy.jpegQuality);
  return ProcessedBytes(
    Uint8List.fromList(bytes),
    'image/jpeg',
    'jpg',
    image.width,
    image.height,
  );
}

ProcessedBytes _encodePng(img.Image image) {
  final bytes = img.encodePng(image);
  return ProcessedBytes(
    Uint8List.fromList(bytes),
    'image/png',
    'png',
    image.width,
    image.height,
  );
}

/// Removes APP1 (EXIF/XMP), APP3..APP15 and COM segments from a JPEG, keeping
/// JFIF (APP0), ICC (APP2) and all image data byte-for-byte.
Uint8List stripJpegMetadata(Uint8List b) {
  if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) {
    throw const MediaImportException(MediaImportFailure.corrupt);
  }
  final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]);
  var i = 2;
  while (i < b.length) {
    if (b[i] != 0xFF) {
      throw const MediaImportException(MediaImportFailure.corrupt);
    }
    final marker = b[i + 1];
    if (marker == 0xFF) {
      i++; // fill byte
      continue;
    }
    if (marker == 0xDA || marker == 0xD9) {
      out.add(Uint8List.sublistView(b, i)); // image data till the end
      return out.toBytes();
    }
    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
      out.add(Uint8List.sublistView(b, i, i + 2));
      i += 2;
      continue;
    }
    if (i + 4 > b.length) {
      throw const MediaImportException(MediaImportFailure.corrupt);
    }
    final length = (b[i + 2] << 8) | b[i + 3];
    final end = i + 2 + length;
    if (length < 2 || end > b.length) {
      throw const MediaImportException(MediaImportFailure.corrupt);
    }
    final drop =
        marker == 0xE1 || (marker >= 0xE3 && marker <= 0xEF) || marker == 0xFE;
    if (!drop) out.add(Uint8List.sublistView(b, i, end));
    i = end;
  }
  return out.toBytes();
}

const _pngKeep = {
  'IHDR',
  'PLTE',
  'IDAT',
  'IEND',
  'tRNS',
  'gAMA',
  'cHRM',
  'sRGB',
  'iCCP',
  'sBIT',
  'pHYs',
  'bKGD',
};

/// Drops textual/EXIF/time chunks (and animation chunks) from a PNG; the
/// remaining chunks are copied byte-for-byte.
Uint8List stripPngAncillary(Uint8List b) {
  const sigLen = 8;
  if (b.length < sigLen + 12) {
    throw const MediaImportException(MediaImportFailure.corrupt);
  }
  final out = BytesBuilder(copy: false)
    ..add(Uint8List.sublistView(b, 0, sigLen));
  var i = sigLen;
  while (i + 12 <= b.length) {
    final length = (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];
    final type = String.fromCharCodes(b.sublist(i + 4, i + 8));
    final end = i + 12 + length;
    if (end > b.length) {
      throw const MediaImportException(MediaImportFailure.corrupt);
    }
    if (_pngKeep.contains(type)) {
      out.add(Uint8List.sublistView(b, i, end));
    }
    i = end;
    if (type == 'IEND') break;
  }
  return out.toBytes();
}

/// Writes a thumbnail of [sourcePath] (long edge <= [maxEdge], never
/// upscaled) to [targetPath] via a temp file + rename. Runs on a worker
/// isolate. Returns true when the thumbnail has an alpha channel (PNG).
Future<void> writeThumbnail({
  required String sourcePath,
  required String targetPath,
  required int maxEdge,
}) async {
  final Object? error = await Isolate.run<Object?>(() {
    try {
      final bytes = File(sourcePath).readAsBytesSync();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return const MediaImportException(MediaImportFailure.corrupt);
      }
      final thumb = _fit(decoded, maxEdge);
      final isPng = targetPath.endsWith('.png');
      final encoded = isPng
          ? img.encodePng(thumb)
          : img.encodeJpg(thumb, quality: 80);
      final tmp = File('$targetPath.tmp');
      tmp.writeAsBytesSync(encoded, flush: true);
      tmp.renameSync(targetPath);
      return null;
    } on FileSystemException catch (e) {
      return MediaImportException(MediaImportFailure.unreadable, e.message);
    }
  });
  if (error is MediaImportException) throw error;
}
