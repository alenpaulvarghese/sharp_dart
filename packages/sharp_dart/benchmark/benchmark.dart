import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:sharp_dart/sharp_dart.dart';

/// Reproducible benchmark comparing `sharp_dart` (sharp-rs + libvips) against
/// pure-Dart `package:image` on a 12 MP (4000x3000) JPEG -> 800px JPEG resize.
///
/// Run from `packages/sharp_dart`:
///   dart run benchmark/benchmark.dart
Future<void> main() async {
  await Sharp.initialize();
  await Sharp.configure(maxPipelines: 4);

  stdout.writeln('Generating 4000x3000 (12 MP) synthetic JPEG fixture...');
  final seed = img.Image(width: 64, height: 64);
  for (var y = 0; y < 64; y++) {
    for (var x = 0; x < 64; x++) {
      seed.setPixelRgb(x, y, (x * 4) & 0xff, (y * 4) & 0xff, ((x ^ y) * 4) & 0xff);
    }
  }
  final seedPng = Uint8List.fromList(img.encodePng(seed));
  final jpeg12Mp = await Sharp.fromBytes(seedPng)
      .resize(width: 4000, height: 3000, fit: Fit.fill)
      .jpeg(quality: 85)
      .toBytes();
  stdout.writeln(
    'Fixture ready: 4000x3000 JPEG (${(jpeg12Mp.length / 1024).toStringAsFixed(1)} KB)\n',
  );

  // Warm-up
  await Sharp.fromBytes(jpeg12Mp).resize(width: 800).jpeg(quality: 80).toBytes();
  _runPackageImage(jpeg12Mp);

  const runs = 5;

  final sharpTimes = <int>[];
  var sharpOutSize = 0;
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    final out = await Sharp.fromBytes(jpeg12Mp)
        .resize(width: 800)
        .jpeg(quality: 80)
        .toBytes();
    sw.stop();
    sharpTimes.add(sw.elapsedMilliseconds);
    sharpOutSize = out.length;
  }
  sharpTimes.sort();
  final sharpMedian = sharpTimes[runs ~/ 2];

  final sharpWebpTimes = <int>[];
  var sharpWebpSize = 0;
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    final out = await Sharp.fromBytes(jpeg12Mp)
        .resize(width: 800)
        .webp(quality: 80)
        .toBytes();
    sw.stop();
    sharpWebpTimes.add(sw.elapsedMilliseconds);
    sharpWebpSize = out.length;
  }
  sharpWebpTimes.sort();
  final sharpWebpMedian = sharpWebpTimes[runs ~/ 2];

  final imageTimes = <int>[];
  var imageOutSize = 0;
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    final out = _runPackageImage(jpeg12Mp);
    sw.stop();
    imageTimes.add(sw.elapsedMilliseconds);
    imageOutSize = out.length;
  }
  imageTimes.sort();
  final imageMedian = imageTimes[runs ~/ 2];

  final speedup = imageMedian / (sharpMedian == 0 ? 1 : sharpMedian);
  stdout.writeln('| Benchmark (12 MP JPEG -> 800px, median of $runs runs) | Latency | Output Size |');
  stdout.writeln('| :--- | ---: | ---: |');
  stdout.writeln(
    '| `sharp_dart` (JPEG q80) | **$sharpMedian ms** (${speedup.toStringAsFixed(1)}x faster) | ${(sharpOutSize / 1024).toStringAsFixed(1)} KB |',
  );
  stdout.writeln(
    '| `sharp_dart` (WebP q80) | **$sharpWebpMedian ms** | ${(sharpWebpSize / 1024).toStringAsFixed(1)} KB |',
  );
  stdout.writeln(
    '| `package:image` (JPEG q80) | $imageMedian ms | ${(imageOutSize / 1024).toStringAsFixed(1)} KB |',
  );
}

Uint8List _runPackageImage(Uint8List jpegBytes) {
  final decoded = img.decodeJpg(jpegBytes)!;
  final resized = img.copyResize(decoded, width: 800);
  return Uint8List.fromList(img.encodeJpg(resized, quality: 80));
}
