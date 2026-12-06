import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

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
          data: (File f) => Image.file(
            f,
            fit: fit,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => placeholder(),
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
