import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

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

/// Draws [source] into a frame of [frameAspect] (width / height) as described
/// by [framing]; uncovered parts are white.
img.Image renderFraming(img.Image source, Framing framing, double frameAspect) {
  final imageAspect = source.width / source.height;
  // Output resolution follows the source pixels visible across the frame.
  final unit = framing.place(imageAspect, frameAspect, 1);
  final wanted = source.width * frameAspect / unit.width;
  final longPerWidth = math.max(1, 1 / frameAspect);
  final outWidth = wanted
      .clamp(_minEdge / longPerWidth, _maxEdge / longPerWidth)
      .round();
  final outHeight = (outWidth / frameAspect).round();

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

/// Writes the framed picture to a new temporary JPEG and returns its path; the
/// original file is not touched. Returns null when [sourcePath] cannot be
/// decoded. Runs on a worker isolate. Older framed files left in [outputDir]
/// by earlier picks are removed first ([pruneFramedTemp]).
Future<String?> writeFramedImage({
  required String sourcePath,
  required Framing framing,
  required double frameAspect,
  required Directory outputDir,
}) {
  outputDir.createSync(recursive: true);
  pruneFramedTemp(outputDir);
  final target = p.join(
    outputDir.path,
    'framed_${DateTime.now().microsecondsSinceEpoch}.jpg',
  );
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
