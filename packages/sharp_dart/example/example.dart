import 'dart:io';
import 'dart:typed_data';

import 'package:sharp_dart/sharp_dart.dart';

/// Minimal runnable example demonstrating `sharp_dart` image processing.
Future<void> main() async {
  await Sharp.configure(maxPipelines: 4);

  // Sample 4x4 PNG image bytes.
  final samplePng = Uint8List.fromList(const [
    137,
    80,
    78,
    71,
    13,
    10,
    26,
    10,
    0,
    0,
    0,
    13,
    73,
    72,
    68,
    82,
    0,
    0,
    0,
    4,
    0,
    0,
    0,
    4,
    8,
    2,
    0,
    0,
    0,
    38,
    147,
    9,
    41,
    0,
    0,
    0,
    16,
    73,
    68,
    65,
    84,
    120,
    156,
    99,
    248,
    207,
    192,
    0,
    71,
    12,
    196,
    113,
    0,
    174,
    147,
    15,
    241,
    208,
    95,
    35,
    158,
    0,
    0,
    0,
    0,
    73,
    69,
    78,
    68,
    174,
    66,
    96,
    130,
  ]);

  // Chain transforms lazily and encode to WebP off the main isolate.
  final webpBytes = await Sharp.fromBytes(samplePng)
      .resize(width: 256, height: 256, fit: Fit.cover)
      .blur(1.2)
      .webp(quality: 80)
      .toBytes();

  // Inspect header metadata without decoding full pixels.
  final meta = await Sharp.fromBytes(webpBytes).metadata();
  stdout.writeln(
    'Encoded ${meta.format} ${meta.width}x${meta.height} (${webpBytes.length} bytes)',
  );
}
