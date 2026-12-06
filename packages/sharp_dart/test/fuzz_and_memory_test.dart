import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:sharp_dart/sharp_dart.dart';
import 'package:test/test.dart';

/// Valid 4x4 RGB PNG fixture.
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

/// Runs [action] and asserts that it either succeeds or throws a typed
/// [SharpException] (never a raw FRB panic, StateError, RangeError, etc.).
Future<bool> expectOkOrSharpException(Future<Object?> Function() action) async {
  try {
    await action();
    return true;
  } on SharpException {
    return false;
  } catch (e, st) {
    fail(
      'Expected SharpException (or success), but got ${e.runtimeType}: $e\n$st',
    );
  }
}

/// Runs [action] and asserts that it MUST throw a typed [SharpException].
Future<SharpException> expectSharpException(
  Future<Object?> Function() action, {
  String? reason,
}) async {
  try {
    await action();
    fail(
      'Expected SharpException${reason != null ? " ($reason)" : ""}, but succeeded',
    );
  } on SharpException catch (e) {
    return e;
  } catch (e, st) {
    fail(
      'Expected SharpException${reason != null ? " ($reason)" : ""}, '
      'but got ${e.runtimeType}: $e\n$st',
    );
  }
}

Uint8List _randomBytes(Random rng, int length) {
  final out = Uint8List(length);
  for (var i = 0; i < length; i++) {
    out[i] = rng.nextInt(256);
  }
  return out;
}

Uint8List _corruptBytes(Random rng, Uint8List source, int mutations) {
  final copy = Uint8List.fromList(source);
  for (var i = 0; i < mutations && copy.isNotEmpty; i++) {
    final idx = rng.nextInt(copy.length);
    copy[idx] = copy[idx] ^ (1 + rng.nextInt(255));
  }
  return copy;
}

void main() {
  late Uint8List validPng64;
  late Uint8List validJpeg64;
  late Uint8List validWebp64;
  late Uint8List overlayPng32;

  setUpAll(() async {
    await Sharp.initialize();
    await Sharp.configure(maxPipelines: 4);

    validPng64 = await Sharp.fromBytes(
      kPng4x4,
    ).resize(width: 64, height: 64, fit: Fit.fill).png().toBytes();
    validJpeg64 = await Sharp.fromBytes(validPng64).jpeg(quality: 85).toBytes();
    validWebp64 = await Sharp.fromBytes(validPng64).webp(quality: 85).toBytes();
    overlayPng32 = await Sharp.fromBytes(
      kPng4x4,
    ).resize(width: 32, height: 32, fit: Fit.fill).png().toBytes();
  });

  group('Fuzz testing: malformed, truncated, and randomized byte inputs', () {
    test(
      'fuzzes >= 220 randomized/corrupted/truncated payloads without crashes',
      () async {
        final rng = Random(42);
        final payloads =
            <
              ({String label, Uint8List bytes, bool allowSvg, bool maySucceed})
            >[];

        // 1. Empty and 1-byte payloads
        payloads.add((
          label: 'empty',
          bytes: Uint8List(0),
          allowSvg: false,
          maySucceed: false,
        ));
        for (final b in const [0x00, 0xFF, 0x89, 0x47, 0x3C, 0x25]) {
          payloads.add((
            label: '1-byte-0x${b.toRadixString(16)}',
            bytes: Uint8List.fromList([b]),
            allowSvg: false,
            maySucceed: false,
          ));
        }

        // 2. Non-image headers (text, PDF, ZIP, HTML, ELF, JSON)
        final nonImages = <String, List<int>>{
          'plain-text':
              'Hello, this is definitely not an image file!\n'.codeUnits,
          'pdf-header': '%PDF-1.7\n1 0 obj\n<< /Type /Catalog >>\nendobj\n%%EOF'
              .codeUnits,
          'zip-header': [
            0x50,
            0x4B,
            0x03,
            0x04,
            0x14,
            0x00,
            0x00,
            0x00,
            0x08,
            0x00,
          ],
          'html-doc':
              '<!DOCTYPE html><html><body>not an image</body></html>'.codeUnits,
          'elf-header': [
            0x7F,
            0x45,
            0x4C,
            0x46,
            0x02,
            0x01,
            0x01,
            0x00,
            0x00,
            0x00,
          ],
          'json-doc':
              '{"width": 100, "height": 100, "format": "png"}'.codeUnits,
        };
        for (final entry in nonImages.entries) {
          payloads.add((
            label: entry.key,
            bytes: Uint8List.fromList(entry.value),
            allowSvg: false,
            maySucceed: false,
          ));
        }

        // 3. SVG payloads with and without allowSvg
        final svgPayloads = <String, String>{
          'svg-valid':
              '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><rect width="16" height="16" fill="blue"/></svg>',
          'svg-malformed':
              '<svg xmlns="http://www.w3.org/2000/svg"><rect width="bad" height="',
          'svg-empty': '<svg xmlns="http://www.w3.org/2000/svg"/>',
          'svg-zero-dim':
              '<svg xmlns="http://www.w3.org/2000/svg" width="0" height="0"></svg>',
          'svg-xml-prolog':
              '<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg" width="8" height="8"><circle cx="4" cy="4" r="3"/></svg>',
        };
        for (final entry in svgPayloads.entries) {
          final bytes = Uint8List.fromList(entry.value.codeUnits);
          payloads.add((
            label: '${entry.key}-disallowed',
            bytes: bytes,
            allowSvg: false,
            maySucceed: false,
          ));
          payloads.add((
            label: '${entry.key}-allowed',
            bytes: bytes,
            allowSvg: true,
            maySucceed: true,
          ));
        }

        // 4. Truncated PNG, JPEG, WebP prefixes (60 cases)
        for (var i = 0; i < 20; i++) {
          final cutPng = 1 + rng.nextInt(validPng64.length - 1);
          payloads.add((
            label: 'trunc-png-$cutPng',
            bytes: Uint8List.sublistView(validPng64, 0, cutPng),
            allowSvg: false,
            maySucceed:
                true, // libvips may decode truncated depending on failOn
          ));
          final cutJpeg = 1 + rng.nextInt(validJpeg64.length - 1);
          payloads.add((
            label: 'trunc-jpeg-$cutJpeg',
            bytes: Uint8List.sublistView(validJpeg64, 0, cutJpeg),
            allowSvg: false,
            maySucceed: true,
          ));
          final cutWebp = 1 + rng.nextInt(validWebp64.length - 1);
          payloads.add((
            label: 'trunc-webp-$cutWebp',
            bytes: Uint8List.sublistView(validWebp64, 0, cutWebp),
            allowSvg: false,
            maySucceed: true,
          ));
        }

        // 5. Corrupted mid-stream PNG, JPEG, WebP bytes (60 cases)
        for (var i = 0; i < 20; i++) {
          payloads.add((
            label: 'corrupt-png-$i',
            bytes: _corruptBytes(rng, validPng64, 1 + rng.nextInt(12)),
            allowSvg: false,
            maySucceed: true,
          ));
          payloads.add((
            label: 'corrupt-jpeg-$i',
            bytes: _corruptBytes(rng, validJpeg64, 1 + rng.nextInt(12)),
            allowSvg: false,
            maySucceed: true,
          ));
          payloads.add((
            label: 'corrupt-webp-$i',
            bytes: _corruptBytes(rng, validWebp64, 1 + rng.nextInt(12)),
            allowSvg: false,
            maySucceed: true,
          ));
        }

        // 6. Random 64B - 16KB blobs (90 cases)
        for (var i = 0; i < 90; i++) {
          final len = 64 + rng.nextInt(16384 - 64);
          payloads.add((
            label: 'random-$i-${len}B',
            bytes: _randomBytes(rng, len),
            allowSvg: false,
            maySucceed: false,
          ));
        }

        expect(payloads.length, greaterThanOrEqualTo(220));

        var succeeded = 0;
        var sharpErrors = 0;

        for (final p in payloads) {
          var pipeline = Sharp.fromBytes(p.bytes).failOn(FailOn.error);
          if (p.allowSvg) {
            pipeline = pipeline.allowSvg();
          }
          if (p.maySucceed) {
            final okMeta = await expectOkOrSharpException(
              () => pipeline.metadata(),
            );
            final okBytes = await expectOkOrSharpException(
              () => pipeline.png().toBytes(),
            );
            if (okMeta || okBytes) {
              succeeded++;
            } else {
              sharpErrors++;
            }
          } else {
            await expectSharpException(
              () => pipeline.metadata(),
              reason: '${p.label} metadata',
            );
            await expectSharpException(
              () => pipeline.png().toBytes(),
              reason: '${p.label} toBytes',
            );
            sharpErrors++;
          }
        }

        // Sanity check that we actually processed all payloads
        expect(succeeded + sharpErrors, payloads.length);
      },
    );
  });

  group('Fuzz testing: extreme transform parameters and edge cases', () {
    test('crop/extract boundary and invalid coordinate checks', () async {
      // Pure Dart validation rejects negative/zero coordinates synchronously
      expect(
        () => Sharp.fromBytes(
          validPng64,
        ).crop(left: -1, top: 0, width: 10, height: 10),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
      expect(
        () => Sharp.fromBytes(
          validPng64,
        ).crop(left: 0, top: -5, width: 10, height: 10),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
      expect(
        () => Sharp.fromBytes(
          validPng64,
        ).crop(left: 0, top: 0, width: 0, height: 10),
        throwsA(isA<SharpInvalidArgumentException>()),
      );
      expect(
        () => Sharp.fromBytes(
          validPng64,
        ).crop(left: 0, top: 0, width: 10, height: -1),
        throwsA(isA<SharpInvalidArgumentException>()),
      );

      // Out-of-bounds crop coordinates must fail with SharpException
      await expectSharpException(
        () => Sharp.fromBytes(validPng64)
            .crop(left: 10000, top: 10000, width: 100, height: 100)
            .png()
            .toBytes(),
        reason: 'out of bounds crop',
      );
      await expectSharpException(
        () => Sharp.fromBytes(
          validPng64,
        ).crop(left: 60, top: 60, width: 100, height: 100).png().toBytes(),
        reason: 'partially out of bounds crop',
      );
      await expectSharpException(
        () => Sharp.fromBytes(validPng64)
            .crop(left: 0x7FFFFFFF, top: 0x7FFFFFFF, width: 10, height: 10)
            .png()
            .toBytes(),
        reason: 'huge u32 crop',
      );
    });

    test(
      'overflowing > u32 / i32 integer parameters and bad overlay args throw SharpInvalidArgumentException',
      () async {
        const huge = 1 << 40;
        await expectSharpException(
          () async =>
              Sharp.fromBytes(validPng64).resize(width: huge).png().toBytes(),
          reason: 'resize > u32',
        );
        await expectSharpException(
          () async => Sharp.fromBytes(
            validPng64,
          ).extract(left: huge, top: 0, width: 10, height: 10).png().toBytes(),
          reason: 'extract > u32',
        );
        await expectSharpException(
          () async =>
              Sharp.fromBytes(validPng64).extend(top: huge).png().toBytes(),
          reason: 'extend > u32',
        );
        expect(
          () => Sharp.fromBytes(validPng64).limitInputChannels(huge),
          throwsA(isA<SharpInvalidArgumentException>()),
        );
        expect(
          () => SharpOverlay.fromBytes(overlayPng32, left: huge, top: 0),
          throwsA(isA<SharpInvalidArgumentException>()),
        );
        expect(
          () => SharpOverlay.fromBytes(overlayPng32, opacity: double.nan),
          throwsA(isA<SharpInvalidArgumentException>()),
        );
        expect(
          () => SharpOverlay.fromBytes(overlayPng32, opacity: 1.5),
          throwsA(isA<SharpInvalidArgumentException>()),
        );
      },
    );

    test('extreme rotate angles', () async {
      // Non-finite rejected in Dart
      for (final bad in const [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => Sharp.fromBytes(validPng64).rotate(bad),
          throwsA(isA<SharpInvalidArgumentException>()),
        );
      }

      // Extreme finite angles must succeed or throw SharpException (never crash)
      for (final angle in const [
        -720.0,
        -360.0,
        -270.0,
        -90.0,
        0.0,
        0.0001,
        360.0,
        720.0,
        1e6,
        -1e6,
      ]) {
        await expectOkOrSharpException(
          () => Sharp.fromBytes(
            validPng64,
          ).rotate(angle, background: SharpColor.black).png().toBytes(),
        );
      }
    });

    test(
      '>64 chained operations execute cleanly without crash or stack overflow',
      () async {
        var pipeline = Sharp.fromBytes(validPng64);
        for (var i = 0; i < 70; i++) {
          switch (i % 5) {
            case 0:
              pipeline = pipeline.flip();
            case 1:
              pipeline = pipeline.flop();
            case 2:
              pipeline = pipeline.negate();
            case 3:
              pipeline = pipeline.rotate(90);
            case 4:
              pipeline = pipeline.modulate(
                brightness: 1.0,
                saturation: 1.0,
                hue: 1.0,
              );
          }
        }
        final ok = await expectOkOrSharpException(
          () => pipeline.png().toBytes(),
        );
        // Either sharp-rs executes all 70 or rejects >max ops with SharpException
        expect(ok, isA<bool>());
      },
    );

    test(
      'limitInputPixels, limitOutputPixels, and limitInputChannels',
      () async {
        await expectSharpException(
          () =>
              Sharp.fromBytes(validPng64).limitInputPixels(100).png().toBytes(),
          reason: 'limitInputPixels',
        );
        await expectSharpException(
          () => Sharp.fromBytes(validPng64)
              .resize(width: 200, height: 200, fit: Fit.fill)
              .limitOutputPixels(1000)
              .png()
              .toBytes(),
          reason: 'limitOutputPixels',
        );
        await expectSharpException(
          () =>
              Sharp.fromBytes(validPng64).limitInputChannels(1).png().toBytes(),
          reason: 'limitInputChannels',
        );
      },
    );

    test('invalid file paths and unwritable output paths', () async {
      for (final badPath in [
        '',
        '/nonexistent_dir_xyz/missing_image.png',
        Directory.systemTemp.path, // directory instead of file
        '/tmp/with\x00nullbyte.png',
      ]) {
        await expectSharpException(
          () => Sharp.fromFile(badPath).metadata(),
          reason: 'bad input path: $badPath',
        );
        await expectSharpException(
          () => Sharp.fromFile(badPath).png().toBytes(),
          reason: 'bad input path toBytes: $badPath',
        );
      }

      await expectSharpException(
        () => Sharp.fromBytes(
          validPng64,
        ).png().toFile('/nonexistent_dir_xyz_999/out.png'),
        reason: 'unwritable output path',
      );
    });

    test(
      'rapid concurrent cancel-token aborts mixed with valid pipelines',
      () async {
        final largeImg = await Sharp.fromBytes(
          kPng4x4,
        ).resize(width: 1024, height: 1024, fit: Fit.fill).png().toBytes();

        final futures = <Future<void>>[];
        var validSucceeded = 0;
        var cancelledCount = 0;

        for (var i = 0; i < 40; i++) {
          if (i.isEven) {
            // Valid pipeline that must complete cleanly
            futures.add(() async {
              final out = await Sharp.fromBytes(validPng64)
                  .resize(width: 32, height: 32)
                  .blur(1.0)
                  .webp(quality: 75)
                  .toBytes();
              expect(out, isNotEmpty);
              validSucceeded++;
            }());
          } else {
            // Pipeline with cancel token aborted immediately or after tiny delay
            final token = SharpCancelToken();
            if (i % 4 == 1) {
              token.cancel(); // pre-cancelled
            }
            final fut = Sharp.fromBytes(largeImg)
                .blur(8.0)
                .rotate(37.5)
                .webp(quality: 80)
                .toBytes(cancelToken: token);
            if (i % 4 == 3) {
              // Cancel immediately or after 1ms
              if (i % 8 == 3) {
                token.cancel();
              } else {
                unawaited(
                  Future<void>.delayed(
                    const Duration(milliseconds: 1),
                    token.cancel,
                  ),
                );
              }
            }
            futures.add(() async {
              try {
                await fut;
                // Fast enough to finish before cancel arrived — still valid
              } on SharpCancelledException {
                cancelledCount++;
              } on SharpException {
                // Any typed SharpException is acceptable
              } catch (e, st) {
                fail(
                  'Unexpected non-SharpException during cancellation: $e\n$st',
                );
              }
            }());
          }
        }

        await Future.wait(futures);
        expect(validSucceeded, 20);
        expect(cancelledCount, greaterThan(0));

        // Verify immediate synchronous cancel right after invoking toBytes()
        // always cancels cleanly (no missed cancellation race).
        var immediateCancelled = 0;
        for (var i = 0; i < 10; i++) {
          final token = SharpCancelToken();
          final fut = Sharp.fromBytes(
            largeImg,
          ).blur(6.0).webp(quality: 80).toBytes(cancelToken: token);
          token.cancel();
          try {
            await fut;
          } on SharpCancelledException {
            immediateCancelled++;
          }
        }
        expect(immediateCancelled, 10);
      },
    );
  });

  group('Memory leak & bounded RSS testing', () {
    test(
      'RSS stays bounded across 200+ heavy pipelines, 1000 abandoned builders, 50 cancels, and 32-task burst',
      () async {
        // Build a ~1024x1024 image with some variation (via rotate/modulate/composite)
        final img1024 = await Sharp.fromBytes(kPng4x4)
            .resize(width: 1024, height: 1024, fit: Fit.fill)
            .composite(
              SharpOverlay.fromBytes(
                overlayPng32,
                gravity: Gravity.center,
                opacity: 0.7,
              ),
            )
            .blur(2.0)
            .png()
            .toBytes();

        double toMb(int bytes) => bytes / (1024 * 1024);

        final rssBaseline = ProcessInfo.currentRss;

        // Warm-up: 20 heavy pipelines on 1024x1024
        for (var i = 0; i < 20; i++) {
          final out = await Sharp.fromBytes(img1024)
              .resize(width: 512, height: 512, fit: Fit.cover)
              .rotate(15.0)
              .blur(1.5)
              .composite(
                SharpOverlay.fromBytes(
                  overlayPng32,
                  gravity: Gravity.southeast,
                ),
              )
              .webp(quality: 80)
              .toBytes();
          expect(out, isNotEmpty);
        }
        final rssPostWarmup = ProcessInfo.currentRss;

        // 1. 1000 abandoned Dart Sharp builders (must not leak native or Dart resources)
        for (var i = 0; i < 1000; i++) {
          Sharp.fromBytes(validPng64)
              .resize(width: 128, height: 128)
              .rotate(45)
              .blur(2.0)
              .grayscale()
              .jpeg(quality: 85);
        }

        // 2. 50 cancelled tasks
        for (var i = 0; i < 50; i++) {
          final token = SharpCancelToken();
          final fut = Sharp.fromBytes(img1024)
              .blur(6.0)
              .rotate(22.5)
              .jpeg(quality: 85)
              .toBytes(cancelToken: token);
          token.cancel();
          await expectOkOrSharpException(() => fut);
        }

        // 3. 200 heavy iterations cycling WebP / JPEG / PNG encoding
        for (var i = 0; i < 200; i++) {
          var pipeline = Sharp.fromBytes(img1024)
              .resize(width: 384, height: 384, fit: Fit.cover)
              .rotate((i % 4) * 90.0 + 7.5)
              .blur(1.2)
              .composite(
                SharpOverlay.fromBytes(
                  overlayPng32,
                  gravity: Gravity.southeast,
                  opacity: 0.6,
                ),
              );
          pipeline = switch (i % 3) {
            0 => pipeline.webp(quality: 75),
            1 => pipeline.jpeg(quality: 80),
            _ => pipeline.png(),
          };
          final out = await pipeline.toBytes();
          expect(out, isNotEmpty);
        }

        final rssPost200 = ProcessInfo.currentRss;

        // 4. Concurrent 32-task Future.wait burst
        final burstResults = await Future.wait(
          List.generate(
            32,
            (i) => Sharp.fromBytes(img1024)
                .resize(width: 256, height: 256)
                .blur(1.0)
                .jpeg(quality: 75)
                .toBytes(),
          ),
        );
        expect(burstResults, hasLength(32));
        for (final b in burstResults) {
          expect(b, isNotEmpty);
        }

        final rssPostBurst = ProcessInfo.currentRss;
        final delta200Mb = toMb(rssPost200 - rssPostWarmup);
        final deltaBurstMb = toMb(rssPostBurst - rssPostWarmup);

        // ignore: avoid_print
        print(
          '[RSS] baseline=${toMb(rssBaseline).toStringAsFixed(2)} MB, '
          'postWarmup=${toMb(rssPostWarmup).toStringAsFixed(2)} MB, '
          'post200=${toMb(rssPost200).toStringAsFixed(2)} MB '
          '(delta200=${delta200Mb.toStringAsFixed(2)} MB), '
          'postBurst=${toMb(rssPostBurst).toStringAsFixed(2)} MB '
          '(deltaBurst=${deltaBurstMb.toStringAsFixed(2)} MB)',
        );

        // Steady-state RSS growth across 200 heavy 1024x1024 pipelines should
        // stay tightly bounded (< 60 MB; an unfreed 1024x1024 RGBA buffer per
        // call would leak ~800 MB).
        expect(delta200Mb, lessThan(60.0));
        // Even including a 32-task concurrent burst, total delta stays bounded.
        expect(deltaBurstMb, lessThan(180.0));
      },
      timeout: const Timeout(Duration(seconds: 60)),
    );
  });
}
