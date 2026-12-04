import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_sharp/flutter_sharp.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
