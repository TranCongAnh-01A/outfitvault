import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// How the user placed a picture inside a fixed-ratio frame.
class Framing {
  const Framing({this.zoom = 1, this.dx = 0, this.dy = 0});

  /// 1 = the whole picture just fits inside the frame.
  final double zoom;

  /// Offset of the picture's centre from the frame's centre, as a fraction of
  /// the frame width / height.
  final double dx;
  final double dy;

  static const minZoom = 0.5;

  /// Zoom at which the picture covers the whole frame.
  static double fillZoom(double imageAspect, double frameAspect) =>
      math.max(imageAspect / frameAspect, frameAspect / imageAspect);

  static double maxZoom(double imageAspect, double frameAspect) =>
      math.max(5, fillZoom(imageAspect, frameAspect) * 3);

  /// Keeps the zoom in range and the picture where it is useful (UX3-06):
  /// - it always covers the frame's centre, so a saved picture is never
  ///   (almost) all white;
  /// - on an axis where it is smaller than the frame it stays wholly inside;
  /// - on an axis where it is larger it cannot be moved so far that a white
  ///   band appears on that axis.
  Framing clamped(double imageAspect, double frameAspect) {
    final z = zoom.clamp(minZoom, maxZoom(imageAspect, frameAspect)).toDouble();
    final unit = Framing(zoom: z).place(imageAspect, frameAspect, 1);
    final limitX = _offsetLimit(unit.width / frameAspect);
    final limitY = _offsetLimit(unit.height);
    return Framing(
      zoom: z,
      dx: dx.clamp(-limitX, limitX).toDouble(),
      dy: dy.clamp(-limitY, limitY).toDouble(),
    );
  }

  /// Largest |offset| on one axis for a picture [size] frames long.
  static double _offsetLimit(double size) {
    if (size >= 1) return (size - 1) / 2;
    return math.min((1 - size) / 2, size / 2);
  }

  /// Where the picture lands in a [frameWidth] x [frameHeight] frame.
  ({double left, double top, double width, double height}) place(
    double imageAspect,
    double frameWidth,
    double frameHeight,
  ) {
    final wider = imageAspect > frameWidth / frameHeight;
    final width =
        (wider ? frameWidth : frameHeight * imageAspect) * zoom.toDouble();
    final height = width / imageAspect;
    return (
      left: (frameWidth - width) / 2 + dx * frameWidth,
      top: (frameHeight - height) / 2 + dy * frameHeight,
      width: width,
      height: height,
    );
  }
}

const _maxEdge = 2048;
const _minEdge = 600;

/// PH-09: longest edge the source needs to be decoded at so that
/// [renderFraming] still produces its full output size for [framing]. A
/// 4000x3000 photo shown whole in the frame only needs ~2048 px; decoding it
/// at that size (natively) instead of in full (in Dart) is what made "Dùng
/// ảnh này" take seconds. Zooming in needs more source pixels, up to the
/// original. [imageAspect] is width / height of the upright picture.
int decodeLongEdge(double imageAspect, Framing framing, double frameAspect) {
  final unit = framing.place(imageAspect, frameAspect, 1);
  final longPerWidth = math.max(1, 1 / frameAspect);
  final outWidth = _maxEdge / longPerWidth;
  // Source pixels across the picture's width so that one source pixel maps
  // to at least one output pixel.
  final width = outWidth * unit.width / frameAspect;
  final long = imageAspect >= 1 ? width : width / imageAspect;
  return long.ceil() + 2;
}

/// Output size for a [sourceWidth] x [sourceHeight] picture: it follows the
/// source pixels visible across the frame, between [_minEdge] and [_maxEdge].
({int width, int height}) framedOutputSize(
  int sourceWidth,
  int sourceHeight,
  Framing framing,
  double frameAspect,
) {
  final unit = framing.place(sourceWidth / sourceHeight, frameAspect, 1);
  final wanted = sourceWidth * frameAspect / unit.width;
  final longPerWidth = math.max(1, 1 / frameAspect);
  final outWidth = wanted
      .clamp(_minEdge / longPerWidth, _maxEdge / longPerWidth)
      .round();
  return (width: outWidth, height: (outWidth / frameAspect).round());
}

/// Draws [source] into a frame of [frameAspect] (width / height) as described
/// by [framing]; uncovered parts are white.
img.Image renderFraming(img.Image source, Framing framing, double frameAspect) {
  final imageAspect = source.width / source.height;
  final (width: outWidth, height: outHeight) = framedOutputSize(
    source.width,
    source.height,
    framing,
    frameAspect,
  );

  final canvas = img.Image(width: outWidth, height: outHeight);
  img.fill(canvas, color: img.ColorRgb8(255, 255, 255));

  final at = framing.place(
    imageAspect,
    outWidth.toDouble(),
    outHeight.toDouble(),
  );
  final scale = at.width / source.width;
  // Only the part of the source that ends up inside the frame is resized.
  final x0 = math.max(0.0, -at.left / scale).floor();
  final y0 = math.max(0.0, -at.top / scale).floor();
  final x1 = math
      .min(source.width.toDouble(), (outWidth - at.left) / scale)
      .ceil();
  final y1 = math
      .min(source.height.toDouble(), (outHeight - at.top) / scale)
      .ceil();
  if (x1 <= x0 || y1 <= y0) return canvas;

  final part = img.copyCrop(
    source,
    x: x0,
    y: y0,
    width: x1 - x0,
    height: y1 - y0,
  );
  final resized = img.copyResize(
    part,
    width: math.max(1, ((x1 - x0) * scale).round()),
    height: math.max(1, ((y1 - y0) * scale).round()),
    interpolation: scale < 1
        ? img.Interpolation.average
        : img.Interpolation.linear,
  );
  return img.compositeImage(
    canvas,
    resized,
    dstX: (at.left + x0 * scale).round(),
    dstY: (at.top + y0 * scale).round(),
  );
}

/// How long a framed temp file is kept. It only has to live until the form
/// that picked it is saved (the app copies it into its own media folder).
const framedTempTtl = Duration(days: 1);

/// Folder for framed temp files; only files written by [writeFramedImage]
/// live here, so pruning never touches anything else.
Directory framedTempDir() =>
    Directory(p.join(Directory.systemTemp.path, 'outfitvault_framed'));

/// Deletes a draft picture written by [writeFramedImage] once the form that
/// held it is closed without saving (UX3-01). Paths that are not framed temp
/// files (e.g. an original kept with "Giữ nguyên ảnh gốc") are left alone.
void discardFramedTemp(String? path, {Directory? dir}) {
  if (path == null) return;
  final folder = p.normalize((dir ?? framedTempDir()).absolute.path);
  final name = p.basename(path);
  if (p.normalize(p.dirname(File(path).absolute.path)) != folder ||
      !name.startsWith('framed_') ||
      !name.endsWith('.jpg')) {
    return;
  }
  try {
    File(path).deleteSync();
  } on FileSystemException {
    // Pruned later by [pruneFramedTemp].
  }
}

/// Deletes `framed_*.jpg` files in [dir] older than [ttl]. Best effort.
void pruneFramedTemp(
  Directory dir, {
  Duration ttl = framedTempTtl,
  DateTime? now,
}) {
  if (!dir.existsSync()) return;
  final cutoff = (now ?? DateTime.now()).subtract(ttl);
  for (final e in dir.listSync()) {
    if (e is! File) continue;
    final name = p.basename(e.path);
    if (!name.startsWith('framed_') || !name.endsWith('.jpg')) continue;
    try {
      if (e.lastModifiedSync().isBefore(cutoff)) e.deleteSync();
    } on FileSystemException {
      // Next time.
    }
  }
}

/// Which decoder the last [writeFramedImage] used (tests): true = native.
@visibleForTesting
bool? debugLastFramingWasNative;

/// Writes the framed picture to a new temporary JPEG and returns its path; the
/// original file is not touched. Returns null when [sourcePath] cannot be
/// decoded. Older framed files left in [outputDir] by earlier picks are
/// removed first ([pruneFramedTemp]).
///
/// PH-09: with [imageAspect] (the upright picture's width / height, known
/// from the preview) the picture is decoded by the engine at the size the
/// output needs ([decodeLongEdge]), with the EXIF rotation applied like the
/// preview, and drawn into the white frame on an engine canvas. Only the
/// JPEG encoding runs in Dart, on a worker isolate. (Measured on the phone:
/// decoding a 3000x4000 photo this way takes ~0.15 s; drawing it in Dart
/// took 2.6 s.) Without it, or if the native decode fails, the
/// whole picture is decoded in Dart on the worker isolate (slow but sure).
Future<String?> writeFramedImage({
  required String sourcePath,
  required Framing framing,
  required double frameAspect,
  required Directory outputDir,
  double? imageAspect,
}) async {
  outputDir.createSync(recursive: true);
  pruneFramedTemp(outputDir);
  final target = p.join(
    outputDir.path,
    'framed_${DateTime.now().microsecondsSinceEpoch}.jpg',
  );
  if (imageAspect != null && imageAspect > 0) {
    final pixels = await _renderNative(
      sourcePath,
      decodeLongEdge(imageAspect, framing, frameAspect),
      framing,
      frameAspect,
    );
    if (pixels != null) {
      debugLastFramingWasNative = true;
      final (:width, :height, :rgba) = pixels;
      // Only the JPEG encoding is left for Dart (a few hundred ms).
      return Isolate.run<String?>(() {
        final out = img.Image.fromBytes(
          width: width,
          height: height,
          bytes: rgba.buffer,
          bytesOffset: rgba.offsetInBytes,
          numChannels: 4,
          order: img.ChannelOrder.rgba,
        );
        File(
          target,
        ).writeAsBytesSync(img.encodeJpg(out, quality: 92), flush: true);
        return target;
      });
    }
  }
  debugLastFramingWasNative = false;
  return Isolate.run<String?>(() {
    final img.Image? decoded;
    try {
      decoded = img.decodeImage(File(sourcePath).readAsBytesSync());
    } on Object {
      return null;
    }
    if (decoded == null) return null;
    final upright = img.bakeOrientation(decoded);
    final out = renderFraming(upright, framing, frameAspect);
    File(target).writeAsBytesSync(img.encodeJpg(out, quality: 92), flush: true);
    return target;
  });
}

/// Decodes [path] with the engine's image decoder, fitted inside a
/// [longEdge] square (never enlarged), and draws it into a white frame as
/// [framing] says, at [framedOutputSize]. Returns the frame as RGBA, or null
/// on any failure (the caller then takes the Dart path).
Future<({int width, int height, ByteData rgba})?> _renderNative(
  String path,
  int longEdge,
  Framing framing,
  double frameAspect,
) async {
  ui.Codec? codec;
  ui.Image? image;
  ui.Picture? picture;
  ui.Image? framed;
  try {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, h) {
        final scale = math.min(1.0, longEdge / math.max(w, h));
        if (scale >= 1) return ui.TargetImageSize(width: w, height: h);
        return ui.TargetImageSize(
          width: math.max(1, (w * scale).round()),
          height: math.max(1, (h * scale).round()),
        );
      },
    );
    image = (await codec.getNextFrame()).image;
    final out = framedOutputSize(
      image.width,
      image.height,
      framing,
      frameAspect,
    );
    final at = framing.place(
      image.width / image.height,
      out.width.toDouble(),
      out.height.toDouble(),
    );
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawRect(
        ui.Rect.fromLTWH(0, 0, out.width.toDouble(), out.height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      )
      ..drawImageRect(
        image,
        ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        ui.Rect.fromLTWH(at.left, at.top, at.width, at.height),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
    picture = recorder.endRecording();
    framed = await picture.toImage(out.width, out.height);
    final data = await framed.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return null;
    return (width: out.width, height: out.height, rgba: data);
  } on Object {
    return null;
  } finally {
    framed?.dispose();
    picture?.dispose();
    image?.dispose();
    codec?.dispose();
  }
}
