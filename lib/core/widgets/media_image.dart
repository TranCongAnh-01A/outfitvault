import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// Forgets every decoded thumbnail and the cached thumbnail paths, after the
/// thumbnail files were deleted (Settings → "Dọn bộ nhớ đệm ảnh", UX3-02).
///
/// A thumbnail is re-created at the same path, so without this Flutter's
/// image cache and the `Image` widgets would keep the old (deleted) file's
/// result: a picture that failed to load in between stays a placeholder.
void forgetThumbnails(WidgetRef ref) {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  MediaThumb._retried.clear();
  ref.invalidate(thumbnailProvider);
}

/// Thumbnail of a media asset, or a neutral placeholder when there is none.
class MediaThumb extends ConsumerWidget {
  const MediaThumb({
    super.key,
    required this.mediaId,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
  });

  final String? mediaId;
  final BoxFit fit;
  final IconData placeholderIcon;

  /// Media ids whose thumbnail file failed to load once and were re-created;
  /// a second failure shows the placeholder instead of retrying forever.
  static final _retried = <String>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    Widget placeholder() => ColoredBox(
      color: scheme.outline.withValues(alpha: 0.25),
      child: Center(
        child: Icon(placeholderIcon, color: scheme.onSurfaceVariant),
      ),
    );
    final id = mediaId;
    if (id == null) return placeholder();
    return ref
        .watch(thumbnailProvider(id))
        .when(
          // While the thumbnail is being re-created show the placeholder, so
          // the finished file gets a fresh `Image` (same path, new content).
          skipLoadingOnRefresh: false,
          data: (File f) => Image.file(
            f,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) {
              // The cached file vanished (cache cleared, storage cleaned):
              // build it again once instead of showing a hanger for good.
              if (_retried.add(id)) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  FileImage(f).evict();
                  if (context.mounted) ref.invalidate(thumbnailProvider(id));
                });
              }
              return placeholder();
            },
          ),
          loading: placeholder,
          error: (_, _) => placeholder(),
        );
  }
}

/// Full-screen, zoomable image.
class ImageViewerScreen extends ConsumerWidget {
  const ImageViewerScreen({super.key, required this.mediaId});

  final String mediaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(mediaFileProvider(mediaId)).valueOrNull;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: file == null
          ? const Center(child: CircularProgressIndicator())
          : InteractiveViewer(
              maxScale: 5,
              child: Center(child: Image.file(file)),
            ),
    );
  }
}

void openImageViewer(BuildContext context, String mediaId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => ImageViewerScreen(mediaId: mediaId),
    ),
  );
}
