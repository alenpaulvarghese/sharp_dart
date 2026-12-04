import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_sharp/flutter_sharp.dart';

/// Sample 4x4 PNG used as a self-contained demo input.
final Uint8List _demoPng = Uint8List.fromList(const [
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 4,
  0, 0, 0, 4, 8, 2, 0, 0, 0, 38, 147, 9, 41, 0, 0, 0, 16, 73, 68, 65, 84,
  120, 156, 99, 248, 207, 192, 0, 71, 12, 196, 113, 0, 174, 147, 15, 241,
  208, 95, 35, 158, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Sharp.initialize();
  runApp(const FlutterSharpDemoApp());
}

class FlutterSharpDemoApp extends StatelessWidget {
  const FlutterSharpDemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'flutter_sharp Demo',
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
  double _blur = 1.5;
  bool _grayscale = false;
  double _rotation = 0;
  ImageMetadata? _metadata;
  Uint8List? _outputBytes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _process();
  }

  Future<void> _process() async {
    try {
      var pipeline = Sharp.fromBytes(_demoPng)
          .resize(width: 240, height: 240, fit: Fit.fill)
          .rotate(_rotation, background: Colors.white.toSharpColor());
      if (_blur > 0) {
        pipeline = pipeline.blur(_blur);
      }
      if (_grayscale) {
        pipeline = pipeline.grayscale();
      }
      final bytes = await pipeline.webp(quality: 85).toBytes();
      final meta = await Sharp.fromBytes(bytes).metadata();
      if (!mounted) return;
      setState(() {
        _outputBytes = bytes;
        _metadata = meta;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('flutter_sharp (sharp-rs + libvips)')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          if (_outputBytes != null)
            Center(
              child: Image.memory(
                _outputBytes!,
                width: 240,
                height: 240,
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: 16),
          if (_metadata != null)
            Text(
              'Output: ${_metadata!.format.toUpperCase()} '
              '${_metadata!.width}x${_metadata!.height} '
              '(${_outputBytes?.length ?? 0} bytes)',
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Blur'),
              Expanded(
                child: Slider(
                  value: _blur,
                  min: 0,
                  max: 10,
                  onChanged: (v) {
                    setState(() => _blur = v);
                    _process();
                  },
                ),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('Grayscale'),
            value: _grayscale,
            onChanged: (v) {
              setState(() => _grayscale = v);
              _process();
            },
          ),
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
        ],
      ),
    ),
  );
}
