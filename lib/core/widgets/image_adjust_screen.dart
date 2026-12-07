import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../app/theme/app_colors.dart';
import '../utils/image_framing.dart';

/// Frame shapes used where the picture is shown afterwards.
const outfitImageAspect = 3 / 4;
const productImageAspect = 1.0;

/// Opens the adjust screen for a freshly picked picture. Returns the path to
/// use (the original when the user keeps it), or null when they back out.
Future<String?> showImageAdjust(
  BuildContext context,
  String sourcePath,
  double frameAspect,
) => Navigator.of(context, rootNavigator: true).push<String>(
  MaterialPageRoute(
    builder: (_) =>
        ImageAdjustScreen(sourcePath: sourcePath, frameAspect: frameAspect),
  ),
);

/// Drag to move, pinch or use the slider to resize the picture in the frame.
class ImageAdjustScreen extends StatefulWidget {
  const ImageAdjustScreen({
    super.key,
    required this.sourcePath,
    required this.frameAspect,
  });

  final String sourcePath;
  final double frameAspect;

  @override
  State<ImageAdjustScreen> createState() => _ImageAdjustScreenState();
}

class _ImageAdjustScreenState extends State<ImageAdjustScreen> {
  late final ImageProvider _image = ResizeImage(
    FileImage(File(widget.sourcePath)),
    width: 1536,
    height: 1536,
    policy: ResizeImagePolicy.fit,
  );
  ImageStream? _stream;
  late final ImageStreamListener _listener;
  double? _imageAspect;
  bool _unreadable = false;
  bool _working = false;
  Framing _framing = const Framing();
  double _startZoom = 1;

  @override
  void initState() {
    super.initState();
    _listener = ImageStreamListener(
      (info, _) {
        final aspect = info.image.width / info.image.height;
        info.dispose();
        if (mounted) setState(() => _imageAspect = aspect);
      },
      onError: (_, _) {
        if (mounted) setState(() => _unreadable = true);
      },
    );
    _stream = _image.resolve(ImageConfiguration.empty)..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  void _set(Framing next) => setState(
    () => _framing = next.clamped(_imageAspect!, widget.frameAspect),
  );

  Future<void> _apply() async {
    setState(() => _working = true);
    String? path;
    try {
      path = await writeFramedImage(
        sourcePath: widget.sourcePath,
        framing: _framing,
        frameAspect: widget.frameAspect,
        // Own sub-folder so pruning only ever touches files written here.
        outputDir: Directory(
          p.join(Directory.systemTemp.path, 'outfitvault_framed'),
        ),
      );
    } on FileSystemException {
      path = null;
    }
    if (!mounted) return;
    if (path == null) {
      setState(() => _working = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không chỉnh được ảnh này. Bạn vẫn có thể dùng ảnh gốc.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop(path);
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _imageAspect;
    final ready = aspect != null && !_working;
    final hint = const Padding(
      padding: EdgeInsets.symmetric(horizontal: Space.l),
      child: Text(
        'Kéo để đổi vị trí. Dùng hai ngón tay hoặc thanh trượt để '
        'phóng to, thu nhỏ.',
        textAlign: TextAlign.center,
      ),
    );
    final picture = Padding(
      padding: const EdgeInsets.all(Space.l),
      child: Center(child: _frame(context)),
    );
    final actions = <Widget>[
      if (aspect != null) _controls(aspect, ready),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.l, 0, Space.l, Space.s),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: ready ? _apply : null,
            child: Text(_working ? 'Đang xử lý...' : 'Dùng ảnh này'),
          ),
        ),
      ),
      TextButton(
        onPressed: _working
            ? null
            : () => Navigator.of(context).pop(widget.sourcePath),
        child: const Text('Giữ nguyên ảnh gốc'),
      ),
    ];
    // Landscape puts the controls beside the picture so it stays large.
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh ảnh')),
      body: SafeArea(
        top: false,
        child: wide
            ? Row(
                children: [
                  Expanded(child: picture),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(children: [hint, ...actions]),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  hint,
                  Expanded(child: picture),
                  ...actions,
                ],
              ),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    if (_unreadable) {
      return const Text('Không mở được ảnh này. Hãy quay lại chọn ảnh khác.');
    }
    final aspect = _imageAspect;
    if (aspect == null) return const CircularProgressIndicator();
    return AspectRatio(
      aspectRatio: widget.frameAspect,
      child: LayoutBuilder(
        builder: (context, box) {
          final at = _framing.place(aspect, box.maxWidth, box.maxHeight);
          return GestureDetector(
            onScaleStart: (_) => _startZoom = _framing.zoom,
            onScaleUpdate: (d) {
              if (_working) return;
              _set(
                Framing(
                  zoom: _startZoom * d.scale,
                  dx: _framing.dx + d.focalPointDelta.dx / box.maxWidth,
                  dy: _framing.dy + d.focalPointDelta.dy / box.maxHeight,
                ),
              );
            },
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              child: ClipRect(
                child: ColoredBox(
                  color: Colors.white,
                  child: Stack(
                    children: [
                      Positioned(
                        left: at.left,
                        top: at.top,
                        width: at.width,
                        height: at.height,
                        child: Image(image: _image, fit: BoxFit.fill),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _controls(double aspect, bool ready) {
    // The slider is logarithmic so shrinking is as easy as enlarging.
    final min = math.log(Framing.minZoom);
    final max = math.log(Framing.maxZoom(aspect, widget.frameAspect));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.zoom_out),
              Expanded(
                child: Slider(
                  value: math.log(_framing.zoom).clamp(min, max),
                  min: min,
                  max: max,
                  semanticFormatterCallback: (v) =>
                      'Cỡ ảnh ${(math.exp(v) * 100).round()}%',
                  onChanged: ready
                      ? (v) => _set(
                          Framing(
                            zoom: math.exp(v),
                            dx: _framing.dx,
                            dy: _framing.dy,
                          ),
                        )
                      : null,
                ),
              ),
              const Icon(Icons.zoom_in),
            ],
          ),
          Wrap(
            spacing: Space.s,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: ready ? () => _set(const Framing()) : null,
                child: const Text('Vừa khung'),
              ),
              OutlinedButton(
                onPressed: ready
                    ? () => _set(
                        Framing(
                          zoom: Framing.fillZoom(aspect, widget.frameAspect),
                        ),
                      )
                    : null,
                child: const Text('Lấp đầy khung'),
              ),
            ],
          ),
          const SizedBox(height: Space.s),
        ],
      ),
    );
  }
}
