import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:sharp_dart/sharp_dart.dart';

/// Conversions between [SharpColor] and Flutter's [ui.Color].
extension SharpColorFlutterExt on SharpColor {
  /// Converts this [SharpColor] to a Flutter [ui.Color].
  ui.Color toFlutterColor() => ui.Color.fromARGB(a, r, g, b);
}

/// Conversions from Flutter's [ui.Color] to [SharpColor].
extension FlutterColorSharpExt on ui.Color {
  /// Converts this Flutter [ui.Color] to a [SharpColor].
  SharpColor toSharpColor() => SharpColor.fromArgb32(toARGB32());
}

/// A Flutter [ImageProvider] that executes a [Sharp] pipeline off the UI
/// isolate and decodes the resulting bytes into a Flutter image.
///
/// Provide a stable [cacheKey] representing the pipeline inputs and transforms
/// so Flutter's [ImageCache] can deduplicate identical requests.
@immutable
final class SharpImageProvider extends ImageProvider<SharpImageProvider> {
  /// Creates a [SharpImageProvider] backed by [pipeline].
  const SharpImageProvider(
    this.pipeline, {
    required this.cacheKey,
    this.scale = 1.0,
  });

  /// The [Sharp] pipeline to execute.
  final Sharp pipeline;

  /// Cache key used for [ImageCache] equality and hashing.
  final Object cacheKey;

  /// The scale to place in the [ImageInfo] object of the image.
  final double scale;

  @override
  Future<SharpImageProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<SharpImageProvider>(this);

  @override
  ImageStreamCompleter loadImage(
    SharpImageProvider key,
    ImageDecoderCallback decode,
  ) {
    final cancelToken = SharpCancelToken();
    return MultiFrameImageStreamCompleter(
      codec: _loadAsync(key, decode, cancelToken),
      scale: key.scale,
      debugLabel: 'SharpImageProvider(${key.cacheKey})',
      informationCollector: () => <DiagnosticsNode>[
        DiagnosticsProperty<Object>('cacheKey', key.cacheKey),
      ],
    )..addOnLastListenerRemovedCallback(cancelToken.cancel);
  }

  Future<ui.Codec> _loadAsync(
    SharpImageProvider key,
    ImageDecoderCallback decode,
    SharpCancelToken cancelToken,
  ) async {
    final bytes = await key.pipeline.toBytes(cancelToken: cancelToken);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharpImageProvider &&
          cacheKey == other.cacheKey &&
          scale == other.scale;

  @override
  int get hashCode => Object.hash(cacheKey, scale);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'SharpImageProvider')}($cacheKey, scale: $scale)';
}
