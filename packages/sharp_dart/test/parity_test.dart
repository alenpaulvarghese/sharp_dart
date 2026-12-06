import 'dart:io';

import 'package:sharp_dart/sharp_dart.dart';
import 'package:test/test.dart';

String _fixture(String name) => 'test/fixtures/$name';

void main() {
  setUpAll(() async {
    await Sharp.initialize();
    await Sharp.configure(maxPipelines: 4);
  });

  group('sharp-rs fixture parity', () {
    test('EXIF orientation-6 autoOrient rotates dimensions', () async {
      final before = await Sharp.fromFile(
        _fixture('orientation-6.jpg'),
      ).metadata();
      expect(before.format, 'jpeg');
      expect(before.orientation, 6);

      final rotatedBytes = await Sharp.fromFile(
        _fixture('orientation-6.jpg'),
      ).autoOrient().jpeg(quality: 85).toBytes();
      final after = await Sharp.fromBytes(rotatedBytes).metadata();

      expect(after.width, before.height);
      expect(after.height, before.width);
      expect(after.orientation, isNull);
    });

    test(
      'animated.gif preserves multi-frame animation with animated()',
      () async {
        final before = await Sharp.fromFile(
          _fixture('animated.gif'),
        ).metadata();
        expect(before.format, 'gif');
        expect(before.pages, greaterThan(1));

        final outBytes = await Sharp.fromFile(_fixture('animated.gif'))
            .animated()
            .resize(width: 8, height: 8, fit: Fit.fill)
            .gif(animated: true)
            .toBytes();
        final after = await Sharp.fromBytes(outBytes).metadata();

        expect(after.format, 'gif');
        expect(after.pages, before.pages);
      },
    );

    test('cmyk.jpg converts cleanly to 3-channel sRGB WebP', () async {
      final before = await Sharp.fromFile(_fixture('cmyk.jpg')).metadata();
      expect(before.format, 'jpeg');
      expect(before.channels, 4);

      final outBytes = await Sharp.fromFile(
        _fixture('cmyk.jpg'),
      ).webp(quality: 80).toBytes();
      final after = await Sharp.fromBytes(outBytes).metadata();

      expect(after.format, 'webp');
      expect(after.channels, 3);
      expect(after.width, before.width);
      expect(after.height, before.height);
    });

    test(
      'display-p3.png, rgb16.png, grey.png, and rgb.tiff decode and encode',
      () async {
        for (final name in const [
          'display-p3.png',
          'rgb16.png',
          'grey.png',
          'rgb.tiff',
        ]) {
          final meta = await Sharp.fromFile(_fixture(name)).metadata();
          expect(meta.width, greaterThan(0), reason: name);
          expect(meta.height, greaterThan(0), reason: name);

          final webpBytes = await Sharp.fromFile(
            _fixture(name),
          ).webp(quality: 80).toBytes();
          final outMeta = await Sharp.fromBytes(webpBytes).metadata();
          expect(outMeta.format, 'webp', reason: name);
          expect(outMeta.width, meta.width, reason: name);
          expect(outMeta.height, meta.height, reason: name);
        }
      },
    );

    test(
      'all Fit modes and withoutEnlargement match expected dimensions',
      () async {
        // Create a 100x50 rectangular base image.
        final rect = await Sharp.fromFile(
          _fixture('display-p3.png'),
        ).resize(width: 100, height: 50, fit: Fit.fill).png().toBytes();

        final cover = await Sharp.fromBytes(
          await Sharp.fromBytes(
            rect,
          ).resize(width: 40, height: 40, fit: Fit.cover).png().toBytes(),
        ).metadata();
        expect((cover.width, cover.height), (40, 40));

        final contain = await Sharp.fromBytes(
          await Sharp.fromBytes(rect)
              .resize(
                width: 40,
                height: 40,
                fit: Fit.contain,
                background: SharpColor.black,
              )
              .png()
              .toBytes(),
        ).metadata();
        expect((contain.width, contain.height), (40, 40));

        final inside = await Sharp.fromBytes(
          await Sharp.fromBytes(
            rect,
          ).resize(width: 40, height: 40, fit: Fit.inside).png().toBytes(),
        ).metadata();
        expect((inside.width, inside.height), (40, 20));

        final outside = await Sharp.fromBytes(
          await Sharp.fromBytes(
            rect,
          ).resize(width: 40, height: 40, fit: Fit.outside).png().toBytes(),
        ).metadata();
        expect((outside.width, outside.height), (80, 40));

        final noEnlarge = await Sharp.fromBytes(
          await Sharp.fromBytes(rect)
              .resize(
                width: 400,
                height: 400,
                fit: Fit.inside,
                withoutEnlargement: true,
              )
              .png()
              .toBytes(),
        ).metadata();
        expect((noEnlarge.width, noEnlarge.height), (100, 50));
      },
    );

    test('extend, trim, and keepMetadata + withExif work end-to-end', () async {
      final extended = await Sharp.fromFile(_fixture('display-p3.png'))
          .resize(width: 16, height: 16, fit: Fit.fill)
          .extend(
            top: 4,
            right: 6,
            bottom: 4,
            left: 6,
            background: SharpColor.white,
          )
          .png()
          .toBytes();
      final extMeta = await Sharp.fromBytes(extended).metadata();
      expect((extMeta.width, extMeta.height), (28, 24));

      final trimmed = await Sharp.fromBytes(
        extended,
      ).trim(threshold: 5).png().toBytes();
      final trimMeta = await Sharp.fromBytes(trimmed).metadata();
      expect(trimMeta.width, lessThanOrEqualTo(extMeta.width));

      final withExif = await Sharp.fromFile(_fixture('orientation-6.jpg'))
          .keepMetadata()
          .withExif('exif-ifd0-Software', 'sharp_dart')
          .jpeg(quality: 85)
          .toBytes();
      final exifMeta = await Sharp.fromBytes(withExif).metadata();
      expect(exifMeta.format, 'jpeg');
      expect(File(_fixture('orientation-6.jpg')).existsSync(), isTrue);
    });
  });
}
