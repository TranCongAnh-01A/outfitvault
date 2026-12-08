import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../utils/image_framing.dart';

/// Frame shapes used where the picture is shown afterwards.
const outfitImageAspect = 3 / 4;
const productImageAspect = 1.0;

/// UX4-06: the last framing used for each picked original, so "Chỉnh lại"
/// opens where the user left it instead of back at the start. Kept in memory
/// only (a picked file is a fresh temporary copy), and only a few entries.
final _lastFraming = <String, Framing>{};

String _framingKey(String sourcePath, double frameAspect) =>
    '$frameAspect|$sourcePath';

void _rememberFraming(String key, Framing framing) {
  _lastFraming.remove(key);
  _lastFraming[key] = framing;
  while (_lastFraming.length > 8) {
    _lastFraming.remove(_lastFraming.keys.first);
  }
}

/// The framing remembered for [sourcePath] in a [frameAspect] frame (tests).
@visibleForTesting
Framing? rememberedFraming(String sourcePath, double frameAspect) =>
    _lastFraming[_framingKey(sourcePath, frameAspect)];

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

/// "Đổi ảnh" and, when the picked original is known, "Chỉnh lại" under a
/// form's picture (UX3-13): a picture placed badly can be adjusted again
/// without picking it from the gallery once more.
class ImageActions extends StatelessWidget {
  const ImageActions({super.key, required this.onChange, this.onAdjust});

  final VoidCallback? onChange;
  final VoidCallback? onAdjust;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.s,
    children: [
      TextButton.icon(
        onPressed: onChange,
        icon: const Icon(Icons.photo_library_outlined),
        label: const Text('Đổi ảnh'),
      ),
      if (onAdjust != null)
        TextButton.icon(
          onPressed: onAdjust,
          icon: const Icon(Icons.crop),
          label: const Text('Chỉnh lại'),
        ),
    ],
  );
}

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
  late final _key = _framingKey(widget.sourcePath, widget.frameAspect);
  late Framing _framing = _lastFraming[_key] ?? const Framing();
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
        // PH-09: lets the picture be decoded at the size the output needs.
        imageAspect: _imageAspect,
        // Own sub-folder so pruning only ever touches files written here.
        outputDir: framedTempDir(),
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
    _rememberFraming(_key, _framing);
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
          // While working the button keeps its colour and shows a spinner:
          // the greyed-out text was hard to read in dark mode (UX3-14).
          child: FilledButton.icon(
            onPressed: ready ? _apply : (_working ? () {} : null),
            icon: _working
                ? SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(_working ? 'Đang xử lý...' : 'Dùng ảnh này'),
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
    final scheme = Theme.of(context).colorScheme;
    final fill = Framing.fillZoom(aspect, widget.frameAspect);
    bool near(double a, double b) => (a - b).abs() < 0.01;
    final centred = near(_framing.dx, 0) && near(_framing.dy, 0);
    final isFit = centred && near(_framing.zoom, 1);
    final isFill = centred && near(_framing.zoom, fill);
    void zoomBy(double factor) => _set(
      Framing(zoom: _framing.zoom * factor, dx: _framing.dx, dy: _framing.dy),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Column(
        children: [
          Row(
            children: [
              // Real buttons, not decoration (UX3-14).
              IconButton(
                tooltip: 'Thu nhỏ',
                onPressed: ready ? () => zoomBy(1 / 1.25) : null,
                icon: const Icon(Icons.zoom_out),
              ),
              Expanded(
                child: Slider(
                  inactiveColor: scheme.outline,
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
              IconButton(
                tooltip: 'Phóng to',
                onPressed: ready ? () => zoomBy(1.25) : null,
                icon: const Icon(Icons.zoom_in),
              ),
            ],
          ),
          Wrap(
            spacing: Space.s,
            alignment: WrapAlignment.center,
            children: [
              // Chips show which of the two is in use (UX3-14).
              ChoiceChip(
                label: const Text('Vừa khung'),
                selected: isFit,
                onSelected: ready ? (_) => _set(const Framing()) : null,
              ),
              ChoiceChip(
                label: const Text('Lấp đầy khung'),
                selected: isFill,
                onSelected: ready ? (_) => _set(Framing(zoom: fill)) : null,
              ),
            ],
          ),
          const SizedBox(height: Space.s),
        ],
      ),
    );
  }
}
