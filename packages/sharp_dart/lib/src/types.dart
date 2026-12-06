import 'dart:typed_data';

import 'package:meta/meta.dart';

import 'exceptions.dart';
import 'rust/api.dart' as ffi;

/// Strategy used to fit an image into target dimensions passed to
/// [Sharp.resize].
enum Fit {
  /// Keep the aspect ratio and crop centred to cover both dimensions.
  cover,

  /// Keep the aspect ratio and pad with the pipeline background to fill both
  /// dimensions.
  contain,

  /// Ignore the aspect ratio and stretch to both dimensions.
  fill,

  /// Keep the aspect ratio and scale as large as possible within both
  /// dimensions.
  inside,

  /// Keep the aspect ratio and scale as small as possible while covering both
  /// dimensions.
  outside,
}

/// Severity threshold at which corrupt or truncated input causes decoding to
/// fail.
enum FailOn {
  /// Decode as much as possible, filling missing areas instead of failing.
  none,

  /// Fail if the input file is truncated.
  truncated,

  /// Fail on decoding errors, including truncation.
  error,

  /// Fail on any recoverable warning or error, matching Node's `sharp`.
  warning,
}

/// Encoded output image format.
enum SharpFormat {
  /// JPEG with a default quality of 80.
  jpeg,

  /// Lossless PNG.
  png,

  /// WebP with a default quality of 80.
  webp,

  /// AVIF with a default quality of 50.
  avif,

  /// GIF (supports multi-frame animation when `animated` is enabled).
  gif,
}

/// Anchor position used when compositing a [SharpOverlay] without explicit
/// coordinates.
enum Gravity {
  /// Centred both horizontally and vertically.
  center,

  /// Top edge, horizontally centred.
  north,

  /// Top-right corner.
  northeast,

  /// Right edge, vertically centred.
  east,

  /// Bottom-right corner.
  southeast,

  /// Bottom edge, horizontally centred.
  south,

  /// Bottom-left corner.
  southwest,

  /// Left edge, vertically centred.
  west,

  /// Top-left corner.
  northwest,
}

/// Porter-Duff and PDF blend modes used by [Sharp.composite].
enum BlendMode {
  /// Standard alpha compositing of overlay over base.
  over,

  /// Clears both base and overlay.
  clear,

  /// Replaces base with overlay.
  source,

  /// Keeps overlay only where base is opaque.
  inMode,

  /// Keeps overlay only where base is transparent.
  out,

  /// Draws overlay over base only where base is opaque.
  atop,

  /// Keeps base unchanged.
  dest,

  /// Draws base over overlay.
  destOver,

  /// Keeps base only where overlay is opaque.
  destIn,

  /// Keeps base only where overlay is transparent.
  destOut,

  /// Draws base over overlay only where overlay is opaque.
  destAtop,

  /// Keeps non-overlapping parts of base and overlay.
  xor,

  /// Adds pixel values of base and overlay.
  add,

  /// Saturate blend mode.
  saturate,

  /// Multiplies base and overlay colours.
  multiply,

  /// Screen blend mode.
  screen,

  /// Overlay blend mode.
  overlay,

  /// Selects the darker of base and overlay per channel.
  darken,

  /// Selects the lighter of base and overlay per channel.
  lighten,

  /// Brightens base to reflect overlay.
  colourDodge,

  /// Darkens base to reflect overlay.
  colourBurn,

  /// Hard-light blend mode.
  hardLight,

  /// Soft-light blend mode.
  softLight,

  /// Absolute difference between base and overlay.
  difference,

  /// Exclusion blend mode.
  exclusion,
}

/// An sRGB colour with an alpha channel, each component in `0..=255`.
@immutable
final class SharpColor {
  /// Creates a colour with explicit RGBA components in `0..=255`.
  const SharpColor.rgba(this.r, this.g, this.b, this.a)
    : assert(r >= 0 && r <= 255, 'r must be in 0..=255'),
      assert(g >= 0 && g <= 255, 'g must be in 0..=255'),
      assert(b >= 0 && b <= 255, 'b must be in 0..=255'),
      assert(a >= 0 && a <= 255, 'a must be in 0..=255');

  /// Creates an opaque colour with [a] set to `255`.
  const SharpColor.rgb(int r, int g, int b) : this.rgba(r, g, b, 255);

  /// Creates a colour from an ARGB 32-bit integer (`0xAARRGGBB`).
  const SharpColor.fromArgb32(int value)
    : this.rgba(
        (value >> 16) & 0xff,
        (value >> 8) & 0xff,
        value & 0xff,
        (value >> 24) & 0xff,
      );

  /// Opaque black (`#000000ff`).
  static const SharpColor black = SharpColor.rgb(0, 0, 0);

  /// Opaque white (`#ffffffff`).
  static const SharpColor white = SharpColor.rgb(255, 255, 255);

  /// Fully transparent black (`#00000000`).
  static const SharpColor transparent = SharpColor.rgba(0, 0, 0, 0);

  /// Red channel (`0..=255`).
  final int r;

  /// Green channel (`0..=255`).
  final int g;

  /// Blue channel (`0..=255`).
  final int b;

  /// Alpha channel (`0` = transparent, `255` = opaque).
  final int a;

  /// Converts this colour into an ARGB 32-bit integer (`0xAARRGGBB`).
  int toArgb32() => (a << 24) | (r << 16) | (g << 8) | b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SharpColor &&
          r == other.r &&
          g == other.g &&
          b == other.b &&
          a == other.a;

  @override
  int get hashCode => Object.hash(r, g, b, a);

  @override
  String toString() => 'SharpColor(r: $r, g: $g, b: $b, a: $a)';
}

/// Header metadata read from an input image without decoding its pixels.
@immutable
final class ImageMetadata {
  /// Creates an [ImageMetadata] instance.
  const ImageMetadata({
    required this.format,
    required this.width,
    required this.height,
    required this.channels,
    required this.hasAlpha,
    required this.orientation,
    required this.pages,
  });

  /// Decoder format name: `jpeg`, `png`, `webp`, `heif` (including AVIF),
  /// `gif`, `tiff`, or `svg`.
  final String format;

  /// Width in pixels, before EXIF orientation is applied.
  final int width;

  /// Height in pixels of the first page, before EXIF orientation is applied.
  final int height;

  /// Number of bands (channels), including alpha.
  final int channels;

  /// Whether the image includes an alpha channel.
  final bool hasAlpha;

  /// EXIF orientation tag (`1..=8`), if present.
  final int? orientation;

  /// Number of pages or animation frames.
  final int pages;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageMetadata &&
          format == other.format &&
          width == other.width &&
          height == other.height &&
          channels == other.channels &&
          hasAlpha == other.hasAlpha &&
          orientation == other.orientation &&
          pages == other.pages;

  @override
  int get hashCode => Object.hash(
    format,
    width,
    height,
    channels,
    hasAlpha,
    orientation,
    pages,
  );

  @override
  String toString() =>
      'ImageMetadata(format: $format, width: $width, height: $height, '
      'channels: $channels, hasAlpha: $hasAlpha, orientation: $orientation, '
      'pages: $pages)';
}

/// An overlay image and placement options for [Sharp.composite].
@immutable
final class SharpOverlay {
  const SharpOverlay._({
    required this.bytes,
    required this.filePath,
    this.gravity,
    this.left,
    this.top,
    this.blend,
    this.opacity,
  });

  static const int _minI32 = -0x80000000;
  static const int _maxI32 = 0x7FFFFFFF;

  static void _validateOverlayArgs(int? left, int? top, double? opacity) {
    if ((left != null && (left < _minI32 || left > _maxI32)) ||
        (top != null && (top < _minI32 || top > _maxI32))) {
      throw const SharpInvalidArgumentException(
        'overlay left and top must be 32-bit signed integers',
      );
    }
    if (opacity != null &&
        (!opacity.isFinite || opacity < 0.0 || opacity > 1.0)) {
      throw const SharpInvalidArgumentException(
        'overlay opacity must be a finite number between 0.0 and 1.0',
      );
    }
  }

  /// Creates an overlay from encoded image bytes.
  factory SharpOverlay.fromBytes(
    Uint8List bytes, {
    Gravity? gravity,
    int? left,
    int? top,
    BlendMode? blend,
    double? opacity,
  }) {
    _validateOverlayArgs(left, top, opacity);
    return SharpOverlay._(
      bytes: bytes,
      filePath: null,
      gravity: gravity,
      left: left,
      top: top,
      blend: blend,
      opacity: opacity,
    );
  }

  /// Creates an overlay from an image file on disk.
  factory SharpOverlay.fromFile(
    String path, {
    Gravity? gravity,
    int? left,
    int? top,
    BlendMode? blend,
    double? opacity,
  }) {
    _validateOverlayArgs(left, top, opacity);
    return SharpOverlay._(
      bytes: null,
      filePath: path,
      gravity: gravity,
      left: left,
      top: top,
      blend: blend,
      opacity: opacity,
    );
  }

  /// Encoded overlay image bytes, if created via [SharpOverlay.fromBytes].
  final Uint8List? bytes;

  /// File path to the overlay image, if created via [SharpOverlay.fromFile].
  final String? filePath;

  /// Anchor position when explicit [left]/[top] coordinates are not set.
  final Gravity? gravity;

  /// Explicit horizontal offset in pixels.
  final int? left;

  /// Explicit vertical offset in pixels.
  final int? top;

  /// Compositing blend mode.
  final BlendMode? blend;

  /// Opacity multiplier in `0.0..=1.0`.
  final double? opacity;
}

/// Internal conversion helpers from public Dart types to FRB DTOs.
@internal
extension FitDtoExt on Fit {
  ffi.FitDto toDto() => switch (this) {
    Fit.cover => ffi.FitDto.cover,
    Fit.contain => ffi.FitDto.contain,
    Fit.fill => ffi.FitDto.fill,
    Fit.inside => ffi.FitDto.inside,
    Fit.outside => ffi.FitDto.outside,
  };
}

@internal
extension FailOnDtoExt on FailOn {
  ffi.FailOnDto toDto() => switch (this) {
    FailOn.none => ffi.FailOnDto.none,
    FailOn.truncated => ffi.FailOnDto.truncated,
    FailOn.error => ffi.FailOnDto.error,
    FailOn.warning => ffi.FailOnDto.warning,
  };
}

@internal
extension FormatDtoExt on SharpFormat {
  ffi.FormatDto toDto() => switch (this) {
    SharpFormat.jpeg => ffi.FormatDto.jpeg,
    SharpFormat.png => ffi.FormatDto.png,
    SharpFormat.webp => ffi.FormatDto.webp,
    SharpFormat.avif => ffi.FormatDto.avif,
    SharpFormat.gif => ffi.FormatDto.gif,
  };
}

@internal
extension ColorDtoExt on SharpColor {
  ffi.ColorDto toDto() => ffi.ColorDto(r: r, g: g, b: b, a: a);
}

@internal
extension GravityDtoExt on Gravity {
  ffi.GravityDto toDto() => switch (this) {
    Gravity.center => ffi.GravityDto.center,
    Gravity.north => ffi.GravityDto.north,
    Gravity.northeast => ffi.GravityDto.northeast,
    Gravity.east => ffi.GravityDto.east,
    Gravity.southeast => ffi.GravityDto.southeast,
    Gravity.south => ffi.GravityDto.south,
    Gravity.southwest => ffi.GravityDto.southwest,
    Gravity.west => ffi.GravityDto.west,
    Gravity.northwest => ffi.GravityDto.northwest,
  };
}

@internal
extension BlendModeDtoExt on BlendMode {
  ffi.BlendModeDto toDto() => switch (this) {
    BlendMode.over => ffi.BlendModeDto.over,
    BlendMode.clear => ffi.BlendModeDto.clear,
    BlendMode.source => ffi.BlendModeDto.source,
    BlendMode.inMode => ffi.BlendModeDto.in_,
    BlendMode.out => ffi.BlendModeDto.out,
    BlendMode.atop => ffi.BlendModeDto.atop,
    BlendMode.dest => ffi.BlendModeDto.dest,
    BlendMode.destOver => ffi.BlendModeDto.destOver,
    BlendMode.destIn => ffi.BlendModeDto.destIn,
    BlendMode.destOut => ffi.BlendModeDto.destOut,
    BlendMode.destAtop => ffi.BlendModeDto.destAtop,
    BlendMode.xor => ffi.BlendModeDto.xor,
    BlendMode.add => ffi.BlendModeDto.add,
    BlendMode.saturate => ffi.BlendModeDto.saturate,
    BlendMode.multiply => ffi.BlendModeDto.multiply,
    BlendMode.screen => ffi.BlendModeDto.screen,
    BlendMode.overlay => ffi.BlendModeDto.overlay,
    BlendMode.darken => ffi.BlendModeDto.darken,
    BlendMode.lighten => ffi.BlendModeDto.lighten,
    BlendMode.colourDodge => ffi.BlendModeDto.colourDodge,
    BlendMode.colourBurn => ffi.BlendModeDto.colourBurn,
    BlendMode.hardLight => ffi.BlendModeDto.hardLight,
    BlendMode.softLight => ffi.BlendModeDto.softLight,
    BlendMode.difference => ffi.BlendModeDto.difference,
    BlendMode.exclusion => ffi.BlendModeDto.exclusion,
  };
}

@internal
extension OverlayDtoExt on SharpOverlay {
  ffi.OverlayDto toDto() => ffi.OverlayDto(
    input: bytes != null
        ? ffi.SharpInputDto.bytes(bytes!)
        : ffi.SharpInputDto.file(filePath!),
    gravity: gravity?.toDto(),
    left: left,
    top: top,
    blend: blend?.toDto(),
    opacity: opacity,
  );
}

@internal
ImageMetadata metadataFromDto(ffi.MetadataDto dto) => ImageMetadata(
  format: dto.format,
  width: dto.width,
  height: dto.height,
  channels: dto.channels,
  hasAlpha: dto.hasAlpha,
  orientation: dto.orientation,
  pages: dto.pages,
);
