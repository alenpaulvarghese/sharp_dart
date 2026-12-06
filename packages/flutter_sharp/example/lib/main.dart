import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_sharp/flutter_sharp.dart';
import 'package:image_picker/image_picker.dart';

/// Self-contained 4x4 RGB PNG fixture used before a photo is picked.
final Uint8List _demoPng = Uint8List.fromList(const [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 4,
  0, 0, 0, 4, 8, 2, 0, 0, 0, 38, 147, 9, 41, 0, 0, 0, 16, 73, 68, 65, 84,
  120, 156, 99, 248, 207, 192, 0, 71, 12, 196, 113, 0, 174, 147, 15, 241,
  208, 95, 35, 158, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Sharp.initialize();
  runApp(const FlutterSharpDemoApp());
}

class FlutterSharpDemoApp extends StatelessWidget {
  const FlutterSharpDemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'flutter_sharp Demo',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const _DemoHomePage(),
  );
}

class _DemoHomePage extends StatefulWidget {
  const _DemoHomePage();

  @override
  State<_DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<_DemoHomePage> {
  final ImagePicker _picker = ImagePicker();

  String? _pickedPath;
  ImageMetadata? _inputMetadata;
  int _size = 512;
  double _blur = 0;
  double _sharpen = 0;
  double _rotation = 0;
  int _quality = 80;
  bool _grayscale = false;
  bool _negate = false;
  bool _cropCenter = false;
  SharpFormat _format = SharpFormat.webp;

  ImageMetadata? _metadata;
  Uint8List? _outputBytes;
  int? _elapsedMs;
  bool _processing = false;
  String? _error;
  SharpCancelToken? _activeToken;

  @override
  void initState() {
    super.initState();
    _process();
  }

  @override
  void dispose() {
    _activeToken?.cancel();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      _activeToken?.cancel();
      final token = SharpCancelToken();
      _activeToken = token;
      final inputMeta = await Sharp.fromFile(file.path).metadata(cancelToken: token);
      if (!mounted || token.isCancelled) return;
      setState(() {
        _pickedPath = file.path;
        _inputMetadata = inputMeta;
        _error = null;
      });
      await _process();
    } on SharpCancelledException {
      // Cancelled while reading metadata.
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Failed to pick photo: $e');
    }
  }

  Sharp _buildPipeline() {
    var pipeline = _pickedPath != null
        ? Sharp.fromFile(_pickedPath!).autoOrient()
        : Sharp.fromBytes(_demoPng);

    pipeline = pipeline.resize(
      width: _size,
      height: _size,
      fit: _cropCenter
          ? Fit.cover
          : (_pickedPath != null ? Fit.inside : Fit.fill),
    );

    if (_cropCenter) {
      final inset = (_size * 0.15).round();
      final side = _size - inset * 2;
      pipeline = pipeline.crop(left: inset, top: inset, width: side, height: side);
    }

    if (_rotation != 0) {
      pipeline = pipeline.rotate(
        _rotation,
        background: Colors.white.toSharpColor(),
      );
    }
    if (_blur > 0) {
      pipeline = pipeline.blur(_blur);
    }
    if (_sharpen > 0) {
      pipeline = pipeline.sharpen(_sharpen);
    }
    if (_grayscale) {
      pipeline = pipeline.grayscale();
    }
    if (_negate) {
      pipeline = pipeline.negate();
    }

    return switch (_format) {
      SharpFormat.webp => pipeline.webp(quality: _quality),
      SharpFormat.jpeg => pipeline.jpeg(quality: _quality),
      SharpFormat.png => pipeline.png(),
      SharpFormat.avif => pipeline.avif(quality: _quality),
      SharpFormat.gif => pipeline.gif(),
    };
  }

  Future<void> _process() async {
    _activeToken?.cancel();
    final token = SharpCancelToken();
    _activeToken = token;

    setState(() => _processing = true);
    final sw = Stopwatch()..start();
    try {
      final bytes = await _buildPipeline().toBytes(cancelToken: token);
      final meta = await Sharp.fromBytes(bytes).metadata(cancelToken: token);
      sw.stop();
      if (!mounted || token.isCancelled) return;
      final previous = _outputBytes;
      if (previous != null) {
        PaintingBinding.instance.imageCache.evict(MemoryImage(previous));
      }
      setState(() {
        _outputBytes = bytes;
        _metadata = meta;
        _elapsedMs = sw.elapsedMilliseconds;
        _processing = false;
        _error = null;
      });
    } on SharpCancelledException {
      // Superseded by a newer change.
    } on SharpException catch (e) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('flutter_sharp Demo'),
        actions: [
          if (_pickedPath != null)
            IconButton(
              tooltip: 'Reset to sample',
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() {
                  _pickedPath = null;
                  _inputMetadata = null;
                });
                _process();
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickPhoto,
        icon: const Icon(Icons.photo_library),
        label: const Text('Pick Photo'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: [
            if (_error != null)
              Card(
                color: theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: _outputBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _outputBytes!,
                              width: 264,
                              height: 264,
                              fit: BoxFit.contain,
                            ),
                          )
                        : const CircularProgressIndicator(),
                  ),
                  if (_processing)
                    const Positioned(
                      top: 10,
                      right: 10,
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_inputMetadata != null)
              Center(
                child: Text(
                  'Source: ${_inputMetadata!.format.toUpperCase()} '
                  '${_inputMetadata!.width} × ${_inputMetadata!.height}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 6),
            if (_metadata != null)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text(_metadata!.format.toUpperCase())),
                  Chip(label: Text('${_metadata!.width} × ${_metadata!.height}')),
                  Chip(
                    label: Text(
                      '${((_outputBytes?.length ?? 0) / 1024).toStringAsFixed(1)} KB',
                    ),
                  ),
                  if (_elapsedMs != null) Chip(label: Text('$_elapsedMs ms')),
                ],
              ),
            const Divider(height: 28),
            Text('Output Format', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<SharpFormat>(
              segments: const [
                ButtonSegment(value: SharpFormat.webp, label: Text('WebP')),
                ButtonSegment(value: SharpFormat.jpeg, label: Text('JPEG')),
                ButtonSegment(value: SharpFormat.png, label: Text('PNG')),
              ],
              selected: {_format},
              onSelectionChanged: (v) {
                setState(() => _format = v.first);
                _process();
              },
            ),
            const SizedBox(height: 12),
            _SliderRow(
              label: 'Max Size (${_size}px)',
              value: _size.toDouble(),
              min: 128,
              max: 1024,
              divisions: 7,
              onChanged: (v) {
                setState(() => _size = v.round());
                _process();
              },
            ),
            if (_format != SharpFormat.png)
              _SliderRow(
                label: 'Quality ($_quality)',
                value: _quality.toDouble(),
                min: 10,
                max: 100,
                divisions: 9,
                onChanged: (v) {
                  setState(() => _quality = v.round());
                  _process();
                },
              ),
            _SliderRow(
              label: 'Blur (${_blur.toStringAsFixed(1)})',
              value: _blur,
              min: 0,
              max: 10,
              onChanged: (v) {
                setState(() => _blur = v);
                _process();
              },
            ),
            _SliderRow(
              label: 'Sharpen (${_sharpen.toStringAsFixed(1)})',
              value: _sharpen,
              min: 0,
              max: 5,
              onChanged: (v) {
                setState(() => _sharpen = v);
                _process();
              },
            ),
            const SizedBox(height: 8),
            Text('Rotation', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [0.0, 45.0, 90.0, 180.0, 270.0]
                  .map(
                    (deg) => ChoiceChip(
                      label: Text('${deg.toInt()}°'),
                      selected: _rotation == deg,
                      onSelected: (_) {
                        setState(() => _rotation = deg);
                        _process();
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Crop center (70%)'),
              value: _cropCenter,
              onChanged: (v) {
                setState(() => _cropCenter = v);
                _process();
              },
            ),
            SwitchListTile(
              title: const Text('Grayscale'),
              value: _grayscale,
              onChanged: (v) {
                setState(() => _grayscale = v);
                _process();
              },
            ),
            SwitchListTile(
              title: const Text('Negate'),
              value: _negate,
              onChanged: (v) {
                setState(() => _negate = v);
                _process();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 124, child: Text(label)),
      Expanded(
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    ],
  );
}
