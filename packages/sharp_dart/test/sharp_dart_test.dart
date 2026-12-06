import 'dart:io';
import 'dart:typed_data';

import 'package:sharp_dart/sharp_dart.dart';
import 'package:test/test.dart';

/// Valid 4x4 RGB PNG fixture (from sharp-rs doctest).
final Uint8List kPng4x4 = Uint8List.fromList(const [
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

void main() {
  setUpAll(() async {
    await Sharp.initialize();
    await Sharp.configure(maxPipelines: 4);
  });

  group('Sharp builder validation (pure Dart)', () {
    test('rejects resize with neither width nor height', () {
      expect(
        () => Sharp.fromBytes(kPng4x4).resize(),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
    });

    test('rejects conflicting pipeline-wide background values', () {
      expect(
        () => Sharp.fromBytes(kPng4x4)
            .resize(width: 10, height: 10, background: SharpColor.white)
            .extend(top: 2, background: SharpColor.black),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
    });

    test('rejects invalid quality and non-finite rotate/blur', () {
      expect(
        () => Sharp.fromBytes(kPng4x4).jpeg(quality: 101),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
      expect(
        () => Sharp.fromBytes(kPng4x4).rotate(double.nan),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
      expect(
        () => Sharp.fromBytes(kPng4x4).blur(0),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
    });

    test('builder is immutable and safely branchable', () async {
      final base = Sharp.fromBytes(kPng4x4).extend(
        top: 10,
        right: 10,
        bottom: 10,
        left: 10,
        background: SharpColor.white,
      );
      final (jpegBytes, webpBytes) = await (
        base.resize(width: 12, height: 12).jpeg(quality: 85).toBytes(),
        base.resize(width: 8, height: 8).webp(quality: 80).toBytes(),
      ).wait;

      final jpegMeta = await Sharp.fromBytes(jpegBytes).metadata();
      final webpMeta = await Sharp.fromBytes(webpBytes).metadata();

      expect(jpegMeta.format, 'jpeg');
      expect(jpegMeta.width, 12);
      expect(jpegMeta.height, 12);
      expect(webpMeta.format, 'webp');
      expect(webpMeta.width, 8);
      expect(webpMeta.height, 8);
    });
  });

  group('Core transforms and formats', () {
    test('reads metadata from bytes', () async {
      final meta = await Sharp.fromBytes(kPng4x4).metadata();
      expect(meta.format, 'png');
      expect(meta.width, 4);
      expect(meta.height, 4);
      expect(meta.channels, 3);
      expect(meta.hasAlpha, isFalse);
      expect(meta.pages, 1);
    });

    test('resize, crop/extract, rotate, blur, grayscale, and encode', () async {
      // Scale up to 64x32 PNG first, then exercise transforms.
      final canvas = await Sharp.fromBytes(
        kPng4x4,
      ).resize(width: 64, height: 32, fit: Fit.fill).png().toBytes();

      final processed = await Sharp.fromBytes(canvas)
          .crop(left: 4, top: 4, width: 40, height: 20)
          .rotate(-90) // normalizes to 270° -> 20x40
          .flip()
          .flop()
          .blur(1.2)
          .sharpen(0.8)
          .grayscale()
          .webp(quality: 80)
          .toBytes();

      final meta = await Sharp.fromBytes(processed).metadata();
      expect(meta.format, 'webp');
      expect(meta.width, 20);
      expect(meta.height, 40);
    });

    test('arbitrary rotate, modulate, negate, flatten, composite', () async {
      final base = await Sharp.fromBytes(
        kPng4x4,
      ).resize(width: 40, height: 40, fit: Fit.fill).png().toBytes();

      final out = await Sharp.fromBytes(base)
          .modulate(brightness: 1.1, saturation: 0.9, hue: 15)
          .negate()
          .composite(
            SharpOverlay.fromBytes(
              kPng4x4,
              gravity: Gravity.southeast,
              blend: BlendMode.over,
              opacity: 0.5,
            ),
          )
          .rotate(45, background: SharpColor.white)
          .flatten(SharpColor.white)
          .jpeg(quality: 90)
          .toBytes();

      final meta = await Sharp.fromBytes(out).metadata();
      expect(meta.format, 'jpeg');
      expect(meta.width, greaterThan(40));
    });

    test('fromFile and toFile round-trip', () async {
      final tmpDir = await Directory.systemTemp.createTemp('sharp_dart_test_');
      try {
        final inputPath = '${tmpDir.path}/in.png';
        final outputPath = '${tmpDir.path}/out.webp';
        await File(inputPath).writeAsBytes(kPng4x4);

        await Sharp.fromFile(inputPath)
            .resize(width: 16, height: 16, fit: Fit.fill)
            .webp(quality: 75)
            .toFile(outputPath);

        final meta = await Sharp.fromFile(outputPath).metadata();
        expect(meta.format, 'webp');
        expect(meta.width, 16);
        expect(meta.height, 16);
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });
  });

  group('Safety limits, errors, and cancellation', () {
    test('enforces limitInputPixels', () async {
      await expectLater(
        Sharp.fromBytes(kPng4x4).limitInputPixels(10).png().toBytes(),
        throwsA(isA<SharpInputTooLargeException>()),
      );
    });

    test('rejects SVG by default unless allowSvg is called', () async {
      final svg = Uint8List.fromList(
        '<svg xmlns="http://www.w3.org/2000/svg" width="8" height="8">'
                '<rect width="8" height="8" fill="red"/></svg>'
            .codeUnits,
      );
      await expectLater(
        Sharp.fromBytes(svg).png().toBytes(),
        throwsA(
          isA<SharpUnsupportedInputException>().having(
            (e) => e.format,
            'format',
            'svg',
          ),
        ),
      );
      final allowed = await Sharp.fromBytes(svg).allowSvg().png().toBytes();
      final meta = await Sharp.fromBytes(allowed).metadata();
      expect(meta.width, 8);
      expect(meta.height, 8);
    });

    test(
      'pre-cancelled SharpCancelToken throws SharpCancelledException',
      () async {
        final token = SharpCancelToken()..cancel();
        await expectLater(
          Sharp.fromBytes(kPng4x4).png().toBytes(cancelToken: token),
          throwsA(isA<SharpCancelledException>()),
        );
      },
    );

    test('missing file throws SharpIoException', () async {
      await expectLater(
        Sharp.fromFile('/nonexistent/path/to/image.png').metadata(),
        throwsA(isA<SharpIoException>()),
      );
    });
  });

  group('Streaming I/O and multi-variant batch', () {
    test('fromStream and toStream round-trip cleanly', () async {
      final inputStream = Stream<List<int>>.fromIterable([
        kPng4x4.sublist(0, 20),
        kPng4x4.sublist(20),
      ]);
      final sharp = await Sharp.fromStream(inputStream);

      final chunks = <Uint8List>[];
      await for (final chunk
          in sharp
              .resize(width: 24, height: 24, fit: Fit.fill)
              .webp(quality: 80)
              .toStream()) {
        chunks.add(chunk);
      }
      expect(chunks, isNotEmpty);

      final builder = BytesBuilder(copy: false);
      for (final c in chunks) {
        builder.add(c);
      }
      final streamedBytes = builder.takeBytes();
      final meta = await Sharp.fromBytes(streamedBytes).metadata();
      expect(meta.format, 'webp');
      expect((meta.width, meta.height), (24, 24));
    });

    test('batch produces multiple ordered variants in one FFI call', () async {
      final results = await Sharp.fromBytes(kPng4x4)
          .extend(
            top: 6,
            right: 6,
            bottom: 6,
            left: 6,
            background: SharpColor.white,
          )
          .batch([
            (s) => s
                .resize(width: 12, height: 12, fit: Fit.fill)
                .jpeg(quality: 80),
            (s) => s
                .resize(width: 20, height: 10, fit: Fit.fill)
                .webp(quality: 85),
            (s) => s.resize(width: 8, height: 8, fit: Fit.fill).png(),
          ]);

      expect(results, hasLength(3));
      final m0 = await Sharp.fromBytes(results[0]).metadata();
      final m1 = await Sharp.fromBytes(results[1]).metadata();
      final m2 = await Sharp.fromBytes(results[2]).metadata();

      expect((m0.format, m0.width, m0.height), ('jpeg', 12, 12));
      expect((m1.format, m1.width, m1.height), ('webp', 20, 10));
      expect((m2.format, m2.width, m2.height), ('png', 8, 8));
    });

    test('batch handles empty list and pre-cancelled token', () async {
      expect(await Sharp.fromBytes(kPng4x4).batch([]), isEmpty);

      final token = SharpCancelToken()..cancel();
      await expectLater(
        Sharp.fromBytes(kPng4x4).batch([(s) => s.png()], cancelToken: token),
        throwsA(isA<SharpCancelledException>()),
      );
      await expectLater(
        Sharp.fromBytes(kPng4x4).png().toStream(cancelToken: token).toList(),
        throwsA(isA<SharpCancelledException>()),
      );
    });

    test(
      'toStream surfaces SharpException on stream without unhandled zone errors',
      () async {
        await expectLater(
          Sharp.fromBytes(
            Uint8List.fromList([0, 1, 2]),
          ).png().toStream().toList(),
          throwsA(isA<SharpException>()),
        );
      },
    );

    test('toStream early cancellation (stream.first) exits cleanly', () async {
      final firstChunk = await Sharp.fromBytes(
        kPng4x4,
      ).resize(width: 256, height: 256, fit: Fit.fill).png().toStream().first;
      expect(firstChunk, isNotEmpty);
    });

    test('fromStream enforces maxBytes limit', () async {
      await expectLater(
        Sharp.fromStream(
          Stream<List<int>>.fromIterable([kPng4x4]),
          maxBytes: 16,
        ),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
    });
  });
}
