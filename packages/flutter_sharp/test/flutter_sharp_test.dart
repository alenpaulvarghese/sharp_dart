import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sharp/flutter_sharp.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryAssetBundle extends CachingAssetBundle {
  _MemoryAssetBundle(this._assets);

  final Map<String, Uint8List> _assets;

  @override
  Future<ByteData> load(String key) async {
    final bytes = _assets[key];
    if (bytes == null) {
      throw FlutterError('Asset not found: $key');
    }
    return ByteData.sublistView(bytes);
  }
}

void main() {
  test('SharpColor converts losslessly to and from Flutter Color', () {
    const sharpColor = SharpColor.rgba(12, 34, 56, 200);
    final flutterColor = sharpColor.toFlutterColor();
    expect(flutterColor, const ui.Color.fromARGB(200, 12, 34, 56));
    expect(flutterColor.toSharpColor(), sharpColor);
  });

  test('SharpImageProvider equality uses cacheKey and scale', () {
    final p1 = SharpImageProvider(
      Sharp.fromBytes(Uint8List(0)),
      cacheKey: 'thumb:1',
    );
    final p2 = SharpImageProvider(
      Sharp.fromBytes(Uint8List(0)),
      cacheKey: 'thumb:1',
    );
    final p3 = SharpImageProvider(
      Sharp.fromBytes(Uint8List(0)),
      cacheKey: 'thumb:2',
    );

    expect(p1, equals(p2));
    expect(p1.hashCode, equals(p2.hashCode));
    expect(p1, isNot(equals(p3)));
  });

  test('SharpFlutter.fromAsset loads bytes from AssetBundle', () async {
    final bundle = _MemoryAssetBundle({
      'assets/demo.png': Uint8List.fromList([1, 2, 3, 4]),
    });
    final sharp = await SharpFlutter.fromAsset(
      'assets/demo.png',
      bundle: bundle,
    );
    expect(sharp, isA<Sharp>());
  });

  test(
    'SharpImageProvider.obtainKey returns lightweight SharpImageCacheKey',
    () async {
      final provider = SharpImageProvider(
        Sharp.fromBytes(Uint8List(1024)),
        cacheKey: 'thumb:42',
        scale: 2.0,
      );
      final key = await provider.obtainKey(ImageConfiguration.empty);
      expect(key, isA<SharpImageCacheKey>());
      expect(key, const SharpImageCacheKey(cacheKey: 'thumb:42', scale: 2.0));
    },
  );

  test('SharpImage widget constructs with pipeline and cacheKey', () {
    final widget = SharpImage(
      pipeline: Sharp.fromBytes(Uint8List(0)).webp(),
      cacheKey: 'hero:1',
      width: 200,
      height: 100,
    );
    expect(widget.cacheKey, 'hero:1');
    expect(widget.width, 200);
    expect(widget.height, 100);
  });
}
