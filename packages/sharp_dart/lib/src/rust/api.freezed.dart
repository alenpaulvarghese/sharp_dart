// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SharpErrorDto {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpErrorDto()';
}


}

/// @nodoc
class $SharpErrorDtoCopyWith<$Res>  {
$SharpErrorDtoCopyWith(SharpErrorDto _, $Res Function(SharpErrorDto) __);
}


/// Adds pattern-matching-related methods to [SharpErrorDto].
extension SharpErrorDtoPatterns on SharpErrorDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SharpErrorDto_InvalidArgument value)?  invalidArgument,TResult Function( SharpErrorDto_UnsupportedInput value)?  unsupportedInput,TResult Function( SharpErrorDto_Vips value)?  vips,TResult Function( SharpErrorDto_InputDimensionsTooLarge value)?  inputDimensionsTooLarge,TResult Function( SharpErrorDto_TooManyChannels value)?  tooManyChannels,TResult Function( SharpErrorDto_OutputTooLarge value)?  outputTooLarge,TResult Function( SharpErrorDto_InputTooLarge value)?  inputTooLarge,TResult Function( SharpErrorDto_Io value)?  io,TResult Function( SharpErrorDto_Cancelled value)?  cancelled,TResult Function( SharpErrorDto_TimedOut value)?  timedOut,TResult Function( SharpErrorDto_Unknown value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument() when invalidArgument != null:
return invalidArgument(_that);case SharpErrorDto_UnsupportedInput() when unsupportedInput != null:
return unsupportedInput(_that);case SharpErrorDto_Vips() when vips != null:
return vips(_that);case SharpErrorDto_InputDimensionsTooLarge() when inputDimensionsTooLarge != null:
return inputDimensionsTooLarge(_that);case SharpErrorDto_TooManyChannels() when tooManyChannels != null:
return tooManyChannels(_that);case SharpErrorDto_OutputTooLarge() when outputTooLarge != null:
return outputTooLarge(_that);case SharpErrorDto_InputTooLarge() when inputTooLarge != null:
return inputTooLarge(_that);case SharpErrorDto_Io() when io != null:
return io(_that);case SharpErrorDto_Cancelled() when cancelled != null:
return cancelled(_that);case SharpErrorDto_TimedOut() when timedOut != null:
return timedOut(_that);case SharpErrorDto_Unknown() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SharpErrorDto_InvalidArgument value)  invalidArgument,required TResult Function( SharpErrorDto_UnsupportedInput value)  unsupportedInput,required TResult Function( SharpErrorDto_Vips value)  vips,required TResult Function( SharpErrorDto_InputDimensionsTooLarge value)  inputDimensionsTooLarge,required TResult Function( SharpErrorDto_TooManyChannels value)  tooManyChannels,required TResult Function( SharpErrorDto_OutputTooLarge value)  outputTooLarge,required TResult Function( SharpErrorDto_InputTooLarge value)  inputTooLarge,required TResult Function( SharpErrorDto_Io value)  io,required TResult Function( SharpErrorDto_Cancelled value)  cancelled,required TResult Function( SharpErrorDto_TimedOut value)  timedOut,required TResult Function( SharpErrorDto_Unknown value)  unknown,}){
final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument():
return invalidArgument(_that);case SharpErrorDto_UnsupportedInput():
return unsupportedInput(_that);case SharpErrorDto_Vips():
return vips(_that);case SharpErrorDto_InputDimensionsTooLarge():
return inputDimensionsTooLarge(_that);case SharpErrorDto_TooManyChannels():
return tooManyChannels(_that);case SharpErrorDto_OutputTooLarge():
return outputTooLarge(_that);case SharpErrorDto_InputTooLarge():
return inputTooLarge(_that);case SharpErrorDto_Io():
return io(_that);case SharpErrorDto_Cancelled():
return cancelled(_that);case SharpErrorDto_TimedOut():
return timedOut(_that);case SharpErrorDto_Unknown():
return unknown(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SharpErrorDto_InvalidArgument value)?  invalidArgument,TResult? Function( SharpErrorDto_UnsupportedInput value)?  unsupportedInput,TResult? Function( SharpErrorDto_Vips value)?  vips,TResult? Function( SharpErrorDto_InputDimensionsTooLarge value)?  inputDimensionsTooLarge,TResult? Function( SharpErrorDto_TooManyChannels value)?  tooManyChannels,TResult? Function( SharpErrorDto_OutputTooLarge value)?  outputTooLarge,TResult? Function( SharpErrorDto_InputTooLarge value)?  inputTooLarge,TResult? Function( SharpErrorDto_Io value)?  io,TResult? Function( SharpErrorDto_Cancelled value)?  cancelled,TResult? Function( SharpErrorDto_TimedOut value)?  timedOut,TResult? Function( SharpErrorDto_Unknown value)?  unknown,}){
final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument() when invalidArgument != null:
return invalidArgument(_that);case SharpErrorDto_UnsupportedInput() when unsupportedInput != null:
return unsupportedInput(_that);case SharpErrorDto_Vips() when vips != null:
return vips(_that);case SharpErrorDto_InputDimensionsTooLarge() when inputDimensionsTooLarge != null:
return inputDimensionsTooLarge(_that);case SharpErrorDto_TooManyChannels() when tooManyChannels != null:
return tooManyChannels(_that);case SharpErrorDto_OutputTooLarge() when outputTooLarge != null:
return outputTooLarge(_that);case SharpErrorDto_InputTooLarge() when inputTooLarge != null:
return inputTooLarge(_that);case SharpErrorDto_Io() when io != null:
return io(_that);case SharpErrorDto_Cancelled() when cancelled != null:
return cancelled(_that);case SharpErrorDto_TimedOut() when timedOut != null:
return timedOut(_that);case SharpErrorDto_Unknown() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String message)?  invalidArgument,TResult Function( String format)?  unsupportedInput,TResult Function( String operation,  String message)?  vips,TResult Function( int width,  int height,  int limit)?  inputDimensionsTooLarge,TResult Function( int channels,  int limit)?  tooManyChannels,TResult Function( BigInt pixels,  BigInt limit)?  outputTooLarge,TResult Function( BigInt pixels,  BigInt limit)?  inputTooLarge,TResult Function( String path,  String message)?  io,TResult Function()?  cancelled,TResult Function()?  timedOut,TResult Function( String message)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument() when invalidArgument != null:
return invalidArgument(_that.message);case SharpErrorDto_UnsupportedInput() when unsupportedInput != null:
return unsupportedInput(_that.format);case SharpErrorDto_Vips() when vips != null:
return vips(_that.operation,_that.message);case SharpErrorDto_InputDimensionsTooLarge() when inputDimensionsTooLarge != null:
return inputDimensionsTooLarge(_that.width,_that.height,_that.limit);case SharpErrorDto_TooManyChannels() when tooManyChannels != null:
return tooManyChannels(_that.channels,_that.limit);case SharpErrorDto_OutputTooLarge() when outputTooLarge != null:
return outputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_InputTooLarge() when inputTooLarge != null:
return inputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_Io() when io != null:
return io(_that.path,_that.message);case SharpErrorDto_Cancelled() when cancelled != null:
return cancelled();case SharpErrorDto_TimedOut() when timedOut != null:
return timedOut();case SharpErrorDto_Unknown() when unknown != null:
return unknown(_that.message);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String message)  invalidArgument,required TResult Function( String format)  unsupportedInput,required TResult Function( String operation,  String message)  vips,required TResult Function( int width,  int height,  int limit)  inputDimensionsTooLarge,required TResult Function( int channels,  int limit)  tooManyChannels,required TResult Function( BigInt pixels,  BigInt limit)  outputTooLarge,required TResult Function( BigInt pixels,  BigInt limit)  inputTooLarge,required TResult Function( String path,  String message)  io,required TResult Function()  cancelled,required TResult Function()  timedOut,required TResult Function( String message)  unknown,}) {final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument():
return invalidArgument(_that.message);case SharpErrorDto_UnsupportedInput():
return unsupportedInput(_that.format);case SharpErrorDto_Vips():
return vips(_that.operation,_that.message);case SharpErrorDto_InputDimensionsTooLarge():
return inputDimensionsTooLarge(_that.width,_that.height,_that.limit);case SharpErrorDto_TooManyChannels():
return tooManyChannels(_that.channels,_that.limit);case SharpErrorDto_OutputTooLarge():
return outputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_InputTooLarge():
return inputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_Io():
return io(_that.path,_that.message);case SharpErrorDto_Cancelled():
return cancelled();case SharpErrorDto_TimedOut():
return timedOut();case SharpErrorDto_Unknown():
return unknown(_that.message);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String message)?  invalidArgument,TResult? Function( String format)?  unsupportedInput,TResult? Function( String operation,  String message)?  vips,TResult? Function( int width,  int height,  int limit)?  inputDimensionsTooLarge,TResult? Function( int channels,  int limit)?  tooManyChannels,TResult? Function( BigInt pixels,  BigInt limit)?  outputTooLarge,TResult? Function( BigInt pixels,  BigInt limit)?  inputTooLarge,TResult? Function( String path,  String message)?  io,TResult? Function()?  cancelled,TResult? Function()?  timedOut,TResult? Function( String message)?  unknown,}) {final _that = this;
switch (_that) {
case SharpErrorDto_InvalidArgument() when invalidArgument != null:
return invalidArgument(_that.message);case SharpErrorDto_UnsupportedInput() when unsupportedInput != null:
return unsupportedInput(_that.format);case SharpErrorDto_Vips() when vips != null:
return vips(_that.operation,_that.message);case SharpErrorDto_InputDimensionsTooLarge() when inputDimensionsTooLarge != null:
return inputDimensionsTooLarge(_that.width,_that.height,_that.limit);case SharpErrorDto_TooManyChannels() when tooManyChannels != null:
return tooManyChannels(_that.channels,_that.limit);case SharpErrorDto_OutputTooLarge() when outputTooLarge != null:
return outputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_InputTooLarge() when inputTooLarge != null:
return inputTooLarge(_that.pixels,_that.limit);case SharpErrorDto_Io() when io != null:
return io(_that.path,_that.message);case SharpErrorDto_Cancelled() when cancelled != null:
return cancelled();case SharpErrorDto_TimedOut() when timedOut != null:
return timedOut();case SharpErrorDto_Unknown() when unknown != null:
return unknown(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SharpErrorDto_InvalidArgument extends SharpErrorDto {
  const SharpErrorDto_InvalidArgument({required this.message}): super._();
  

 final  String message;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_InvalidArgumentCopyWith<SharpErrorDto_InvalidArgument> get copyWith => _$SharpErrorDto_InvalidArgumentCopyWithImpl<SharpErrorDto_InvalidArgument>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_InvalidArgument&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SharpErrorDto.invalidArgument(message: $message)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_InvalidArgumentCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_InvalidArgumentCopyWith(SharpErrorDto_InvalidArgument value, $Res Function(SharpErrorDto_InvalidArgument) _then) = _$SharpErrorDto_InvalidArgumentCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SharpErrorDto_InvalidArgumentCopyWithImpl<$Res>
    implements $SharpErrorDto_InvalidArgumentCopyWith<$Res> {
  _$SharpErrorDto_InvalidArgumentCopyWithImpl(this._self, this._then);

  final SharpErrorDto_InvalidArgument _self;
  final $Res Function(SharpErrorDto_InvalidArgument) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SharpErrorDto_InvalidArgument(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SharpErrorDto_UnsupportedInput extends SharpErrorDto {
  const SharpErrorDto_UnsupportedInput({required this.format}): super._();
  

 final  String format;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_UnsupportedInputCopyWith<SharpErrorDto_UnsupportedInput> get copyWith => _$SharpErrorDto_UnsupportedInputCopyWithImpl<SharpErrorDto_UnsupportedInput>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_UnsupportedInput&&(identical(other.format, format) || other.format == format));
}


@override
int get hashCode => Object.hash(runtimeType,format);

@override
String toString() {
  return 'SharpErrorDto.unsupportedInput(format: $format)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_UnsupportedInputCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_UnsupportedInputCopyWith(SharpErrorDto_UnsupportedInput value, $Res Function(SharpErrorDto_UnsupportedInput) _then) = _$SharpErrorDto_UnsupportedInputCopyWithImpl;
@useResult
$Res call({
 String format
});




}
/// @nodoc
class _$SharpErrorDto_UnsupportedInputCopyWithImpl<$Res>
    implements $SharpErrorDto_UnsupportedInputCopyWith<$Res> {
  _$SharpErrorDto_UnsupportedInputCopyWithImpl(this._self, this._then);

  final SharpErrorDto_UnsupportedInput _self;
  final $Res Function(SharpErrorDto_UnsupportedInput) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? format = null,}) {
  return _then(SharpErrorDto_UnsupportedInput(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SharpErrorDto_Vips extends SharpErrorDto {
  const SharpErrorDto_Vips({required this.operation, required this.message}): super._();
  

 final  String operation;
 final  String message;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_VipsCopyWith<SharpErrorDto_Vips> get copyWith => _$SharpErrorDto_VipsCopyWithImpl<SharpErrorDto_Vips>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_Vips&&(identical(other.operation, operation) || other.operation == operation)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,operation,message);

@override
String toString() {
  return 'SharpErrorDto.vips(operation: $operation, message: $message)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_VipsCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_VipsCopyWith(SharpErrorDto_Vips value, $Res Function(SharpErrorDto_Vips) _then) = _$SharpErrorDto_VipsCopyWithImpl;
@useResult
$Res call({
 String operation, String message
});




}
/// @nodoc
class _$SharpErrorDto_VipsCopyWithImpl<$Res>
    implements $SharpErrorDto_VipsCopyWith<$Res> {
  _$SharpErrorDto_VipsCopyWithImpl(this._self, this._then);

  final SharpErrorDto_Vips _self;
  final $Res Function(SharpErrorDto_Vips) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? operation = null,Object? message = null,}) {
  return _then(SharpErrorDto_Vips(
operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SharpErrorDto_InputDimensionsTooLarge extends SharpErrorDto {
  const SharpErrorDto_InputDimensionsTooLarge({required this.width, required this.height, required this.limit}): super._();
  

 final  int width;
 final  int height;
 final  int limit;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_InputDimensionsTooLargeCopyWith<SharpErrorDto_InputDimensionsTooLarge> get copyWith => _$SharpErrorDto_InputDimensionsTooLargeCopyWithImpl<SharpErrorDto_InputDimensionsTooLarge>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_InputDimensionsTooLarge&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,width,height,limit);

@override
String toString() {
  return 'SharpErrorDto.inputDimensionsTooLarge(width: $width, height: $height, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_InputDimensionsTooLargeCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_InputDimensionsTooLargeCopyWith(SharpErrorDto_InputDimensionsTooLarge value, $Res Function(SharpErrorDto_InputDimensionsTooLarge) _then) = _$SharpErrorDto_InputDimensionsTooLargeCopyWithImpl;
@useResult
$Res call({
 int width, int height, int limit
});




}
/// @nodoc
class _$SharpErrorDto_InputDimensionsTooLargeCopyWithImpl<$Res>
    implements $SharpErrorDto_InputDimensionsTooLargeCopyWith<$Res> {
  _$SharpErrorDto_InputDimensionsTooLargeCopyWithImpl(this._self, this._then);

  final SharpErrorDto_InputDimensionsTooLarge _self;
  final $Res Function(SharpErrorDto_InputDimensionsTooLarge) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? limit = null,}) {
  return _then(SharpErrorDto_InputDimensionsTooLarge(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SharpErrorDto_TooManyChannels extends SharpErrorDto {
  const SharpErrorDto_TooManyChannels({required this.channels, required this.limit}): super._();
  

 final  int channels;
 final  int limit;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_TooManyChannelsCopyWith<SharpErrorDto_TooManyChannels> get copyWith => _$SharpErrorDto_TooManyChannelsCopyWithImpl<SharpErrorDto_TooManyChannels>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_TooManyChannels&&(identical(other.channels, channels) || other.channels == channels)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,channels,limit);

@override
String toString() {
  return 'SharpErrorDto.tooManyChannels(channels: $channels, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_TooManyChannelsCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_TooManyChannelsCopyWith(SharpErrorDto_TooManyChannels value, $Res Function(SharpErrorDto_TooManyChannels) _then) = _$SharpErrorDto_TooManyChannelsCopyWithImpl;
@useResult
$Res call({
 int channels, int limit
});




}
/// @nodoc
class _$SharpErrorDto_TooManyChannelsCopyWithImpl<$Res>
    implements $SharpErrorDto_TooManyChannelsCopyWith<$Res> {
  _$SharpErrorDto_TooManyChannelsCopyWithImpl(this._self, this._then);

  final SharpErrorDto_TooManyChannels _self;
  final $Res Function(SharpErrorDto_TooManyChannels) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? channels = null,Object? limit = null,}) {
  return _then(SharpErrorDto_TooManyChannels(
channels: null == channels ? _self.channels : channels // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SharpErrorDto_OutputTooLarge extends SharpErrorDto {
  const SharpErrorDto_OutputTooLarge({required this.pixels, required this.limit}): super._();
  

 final  BigInt pixels;
 final  BigInt limit;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_OutputTooLargeCopyWith<SharpErrorDto_OutputTooLarge> get copyWith => _$SharpErrorDto_OutputTooLargeCopyWithImpl<SharpErrorDto_OutputTooLarge>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_OutputTooLarge&&(identical(other.pixels, pixels) || other.pixels == pixels)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,pixels,limit);

@override
String toString() {
  return 'SharpErrorDto.outputTooLarge(pixels: $pixels, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_OutputTooLargeCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_OutputTooLargeCopyWith(SharpErrorDto_OutputTooLarge value, $Res Function(SharpErrorDto_OutputTooLarge) _then) = _$SharpErrorDto_OutputTooLargeCopyWithImpl;
@useResult
$Res call({
 BigInt pixels, BigInt limit
});




}
/// @nodoc
class _$SharpErrorDto_OutputTooLargeCopyWithImpl<$Res>
    implements $SharpErrorDto_OutputTooLargeCopyWith<$Res> {
  _$SharpErrorDto_OutputTooLargeCopyWithImpl(this._self, this._then);

  final SharpErrorDto_OutputTooLarge _self;
  final $Res Function(SharpErrorDto_OutputTooLarge) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pixels = null,Object? limit = null,}) {
  return _then(SharpErrorDto_OutputTooLarge(
pixels: null == pixels ? _self.pixels : pixels // ignore: cast_nullable_to_non_nullable
as BigInt,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class SharpErrorDto_InputTooLarge extends SharpErrorDto {
  const SharpErrorDto_InputTooLarge({required this.pixels, required this.limit}): super._();
  

 final  BigInt pixels;
 final  BigInt limit;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_InputTooLargeCopyWith<SharpErrorDto_InputTooLarge> get copyWith => _$SharpErrorDto_InputTooLargeCopyWithImpl<SharpErrorDto_InputTooLarge>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_InputTooLarge&&(identical(other.pixels, pixels) || other.pixels == pixels)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode => Object.hash(runtimeType,pixels,limit);

@override
String toString() {
  return 'SharpErrorDto.inputTooLarge(pixels: $pixels, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_InputTooLargeCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_InputTooLargeCopyWith(SharpErrorDto_InputTooLarge value, $Res Function(SharpErrorDto_InputTooLarge) _then) = _$SharpErrorDto_InputTooLargeCopyWithImpl;
@useResult
$Res call({
 BigInt pixels, BigInt limit
});




}
/// @nodoc
class _$SharpErrorDto_InputTooLargeCopyWithImpl<$Res>
    implements $SharpErrorDto_InputTooLargeCopyWith<$Res> {
  _$SharpErrorDto_InputTooLargeCopyWithImpl(this._self, this._then);

  final SharpErrorDto_InputTooLarge _self;
  final $Res Function(SharpErrorDto_InputTooLarge) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pixels = null,Object? limit = null,}) {
  return _then(SharpErrorDto_InputTooLarge(
pixels: null == pixels ? _self.pixels : pixels // ignore: cast_nullable_to_non_nullable
as BigInt,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class SharpErrorDto_Io extends SharpErrorDto {
  const SharpErrorDto_Io({required this.path, required this.message}): super._();
  

 final  String path;
 final  String message;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_IoCopyWith<SharpErrorDto_Io> get copyWith => _$SharpErrorDto_IoCopyWithImpl<SharpErrorDto_Io>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_Io&&(identical(other.path, path) || other.path == path)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,path,message);

@override
String toString() {
  return 'SharpErrorDto.io(path: $path, message: $message)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_IoCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_IoCopyWith(SharpErrorDto_Io value, $Res Function(SharpErrorDto_Io) _then) = _$SharpErrorDto_IoCopyWithImpl;
@useResult
$Res call({
 String path, String message
});




}
/// @nodoc
class _$SharpErrorDto_IoCopyWithImpl<$Res>
    implements $SharpErrorDto_IoCopyWith<$Res> {
  _$SharpErrorDto_IoCopyWithImpl(this._self, this._then);

  final SharpErrorDto_Io _self;
  final $Res Function(SharpErrorDto_Io) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? path = null,Object? message = null,}) {
  return _then(SharpErrorDto_Io(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SharpErrorDto_Cancelled extends SharpErrorDto {
  const SharpErrorDto_Cancelled(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_Cancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpErrorDto.cancelled()';
}


}




/// @nodoc


class SharpErrorDto_TimedOut extends SharpErrorDto {
  const SharpErrorDto_TimedOut(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_TimedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpErrorDto.timedOut()';
}


}




/// @nodoc


class SharpErrorDto_Unknown extends SharpErrorDto {
  const SharpErrorDto_Unknown({required this.message}): super._();
  

 final  String message;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpErrorDto_UnknownCopyWith<SharpErrorDto_Unknown> get copyWith => _$SharpErrorDto_UnknownCopyWithImpl<SharpErrorDto_Unknown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpErrorDto_Unknown&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SharpErrorDto.unknown(message: $message)';
}


}

/// @nodoc
abstract mixin class $SharpErrorDto_UnknownCopyWith<$Res> implements $SharpErrorDtoCopyWith<$Res> {
  factory $SharpErrorDto_UnknownCopyWith(SharpErrorDto_Unknown value, $Res Function(SharpErrorDto_Unknown) _then) = _$SharpErrorDto_UnknownCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SharpErrorDto_UnknownCopyWithImpl<$Res>
    implements $SharpErrorDto_UnknownCopyWith<$Res> {
  _$SharpErrorDto_UnknownCopyWithImpl(this._self, this._then);

  final SharpErrorDto_Unknown _self;
  final $Res Function(SharpErrorDto_Unknown) _then;

/// Create a copy of SharpErrorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SharpErrorDto_Unknown(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SharpInputDto {

 Object get field0;



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpInputDto&&const DeepCollectionEquality().equals(other.field0, field0));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(field0));

@override
String toString() {
  return 'SharpInputDto(field0: $field0)';
}


}

/// @nodoc
class $SharpInputDtoCopyWith<$Res>  {
$SharpInputDtoCopyWith(SharpInputDto _, $Res Function(SharpInputDto) __);
}


/// Adds pattern-matching-related methods to [SharpInputDto].
extension SharpInputDtoPatterns on SharpInputDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SharpInputDto_Bytes value)?  bytes,TResult Function( SharpInputDto_File value)?  file,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SharpInputDto_Bytes() when bytes != null:
return bytes(_that);case SharpInputDto_File() when file != null:
return file(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SharpInputDto_Bytes value)  bytes,required TResult Function( SharpInputDto_File value)  file,}){
final _that = this;
switch (_that) {
case SharpInputDto_Bytes():
return bytes(_that);case SharpInputDto_File():
return file(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SharpInputDto_Bytes value)?  bytes,TResult? Function( SharpInputDto_File value)?  file,}){
final _that = this;
switch (_that) {
case SharpInputDto_Bytes() when bytes != null:
return bytes(_that);case SharpInputDto_File() when file != null:
return file(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Uint8List field0)?  bytes,TResult Function( String field0)?  file,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SharpInputDto_Bytes() when bytes != null:
return bytes(_that.field0);case SharpInputDto_File() when file != null:
return file(_that.field0);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Uint8List field0)  bytes,required TResult Function( String field0)  file,}) {final _that = this;
switch (_that) {
case SharpInputDto_Bytes():
return bytes(_that.field0);case SharpInputDto_File():
return file(_that.field0);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Uint8List field0)?  bytes,TResult? Function( String field0)?  file,}) {final _that = this;
switch (_that) {
case SharpInputDto_Bytes() when bytes != null:
return bytes(_that.field0);case SharpInputDto_File() when file != null:
return file(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class SharpInputDto_Bytes extends SharpInputDto {
  const SharpInputDto_Bytes(this.field0): super._();
  

@override final  Uint8List field0;

/// Create a copy of SharpInputDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpInputDto_BytesCopyWith<SharpInputDto_Bytes> get copyWith => _$SharpInputDto_BytesCopyWithImpl<SharpInputDto_Bytes>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpInputDto_Bytes&&const DeepCollectionEquality().equals(other.field0, field0));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(field0));

@override
String toString() {
  return 'SharpInputDto.bytes(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SharpInputDto_BytesCopyWith<$Res> implements $SharpInputDtoCopyWith<$Res> {
  factory $SharpInputDto_BytesCopyWith(SharpInputDto_Bytes value, $Res Function(SharpInputDto_Bytes) _then) = _$SharpInputDto_BytesCopyWithImpl;
@useResult
$Res call({
 Uint8List field0
});




}
/// @nodoc
class _$SharpInputDto_BytesCopyWithImpl<$Res>
    implements $SharpInputDto_BytesCopyWith<$Res> {
  _$SharpInputDto_BytesCopyWithImpl(this._self, this._then);

  final SharpInputDto_Bytes _self;
  final $Res Function(SharpInputDto_Bytes) _then;

/// Create a copy of SharpInputDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SharpInputDto_Bytes(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class SharpInputDto_File extends SharpInputDto {
  const SharpInputDto_File(this.field0): super._();
  

@override final  String field0;

/// Create a copy of SharpInputDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpInputDto_FileCopyWith<SharpInputDto_File> get copyWith => _$SharpInputDto_FileCopyWithImpl<SharpInputDto_File>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpInputDto_File&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode => Object.hash(runtimeType,field0);

@override
String toString() {
  return 'SharpInputDto.file(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SharpInputDto_FileCopyWith<$Res> implements $SharpInputDtoCopyWith<$Res> {
  factory $SharpInputDto_FileCopyWith(SharpInputDto_File value, $Res Function(SharpInputDto_File) _then) = _$SharpInputDto_FileCopyWithImpl;
@useResult
$Res call({
 String field0
});




}
/// @nodoc
class _$SharpInputDto_FileCopyWithImpl<$Res>
    implements $SharpInputDto_FileCopyWith<$Res> {
  _$SharpInputDto_FileCopyWithImpl(this._self, this._then);

  final SharpInputDto_File _self;
  final $Res Function(SharpInputDto_File) _then;

/// Create a copy of SharpInputDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SharpInputDto_File(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SharpOpDto {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto()';
}


}

/// @nodoc
class $SharpOpDtoCopyWith<$Res>  {
$SharpOpDtoCopyWith(SharpOpDto _, $Res Function(SharpOpDto) __);
}


/// Adds pattern-matching-related methods to [SharpOpDto].
extension SharpOpDtoPatterns on SharpOpDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SharpOpDto_Resize value)?  resize,TResult Function( SharpOpDto_Extract value)?  extract,TResult Function( SharpOpDto_Rotate value)?  rotate,TResult Function( SharpOpDto_RotateAngle value)?  rotateAngle,TResult Function( SharpOpDto_Flip value)?  flip,TResult Function( SharpOpDto_Flop value)?  flop,TResult Function( SharpOpDto_AutoOrient value)?  autoOrient,TResult Function( SharpOpDto_Grayscale value)?  grayscale,TResult Function( SharpOpDto_Blur value)?  blur,TResult Function( SharpOpDto_Sharpen value)?  sharpen,TResult Function( SharpOpDto_Negate value)?  negate,TResult Function( SharpOpDto_Trim value)?  trim,TResult Function( SharpOpDto_Extend value)?  extend,TResult Function( SharpOpDto_Flatten value)?  flatten,TResult Function( SharpOpDto_Modulate value)?  modulate,TResult Function( SharpOpDto_Composite value)?  composite,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SharpOpDto_Resize() when resize != null:
return resize(_that);case SharpOpDto_Extract() when extract != null:
return extract(_that);case SharpOpDto_Rotate() when rotate != null:
return rotate(_that);case SharpOpDto_RotateAngle() when rotateAngle != null:
return rotateAngle(_that);case SharpOpDto_Flip() when flip != null:
return flip(_that);case SharpOpDto_Flop() when flop != null:
return flop(_that);case SharpOpDto_AutoOrient() when autoOrient != null:
return autoOrient(_that);case SharpOpDto_Grayscale() when grayscale != null:
return grayscale(_that);case SharpOpDto_Blur() when blur != null:
return blur(_that);case SharpOpDto_Sharpen() when sharpen != null:
return sharpen(_that);case SharpOpDto_Negate() when negate != null:
return negate(_that);case SharpOpDto_Trim() when trim != null:
return trim(_that);case SharpOpDto_Extend() when extend != null:
return extend(_that);case SharpOpDto_Flatten() when flatten != null:
return flatten(_that);case SharpOpDto_Modulate() when modulate != null:
return modulate(_that);case SharpOpDto_Composite() when composite != null:
return composite(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SharpOpDto_Resize value)  resize,required TResult Function( SharpOpDto_Extract value)  extract,required TResult Function( SharpOpDto_Rotate value)  rotate,required TResult Function( SharpOpDto_RotateAngle value)  rotateAngle,required TResult Function( SharpOpDto_Flip value)  flip,required TResult Function( SharpOpDto_Flop value)  flop,required TResult Function( SharpOpDto_AutoOrient value)  autoOrient,required TResult Function( SharpOpDto_Grayscale value)  grayscale,required TResult Function( SharpOpDto_Blur value)  blur,required TResult Function( SharpOpDto_Sharpen value)  sharpen,required TResult Function( SharpOpDto_Negate value)  negate,required TResult Function( SharpOpDto_Trim value)  trim,required TResult Function( SharpOpDto_Extend value)  extend,required TResult Function( SharpOpDto_Flatten value)  flatten,required TResult Function( SharpOpDto_Modulate value)  modulate,required TResult Function( SharpOpDto_Composite value)  composite,}){
final _that = this;
switch (_that) {
case SharpOpDto_Resize():
return resize(_that);case SharpOpDto_Extract():
return extract(_that);case SharpOpDto_Rotate():
return rotate(_that);case SharpOpDto_RotateAngle():
return rotateAngle(_that);case SharpOpDto_Flip():
return flip(_that);case SharpOpDto_Flop():
return flop(_that);case SharpOpDto_AutoOrient():
return autoOrient(_that);case SharpOpDto_Grayscale():
return grayscale(_that);case SharpOpDto_Blur():
return blur(_that);case SharpOpDto_Sharpen():
return sharpen(_that);case SharpOpDto_Negate():
return negate(_that);case SharpOpDto_Trim():
return trim(_that);case SharpOpDto_Extend():
return extend(_that);case SharpOpDto_Flatten():
return flatten(_that);case SharpOpDto_Modulate():
return modulate(_that);case SharpOpDto_Composite():
return composite(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SharpOpDto_Resize value)?  resize,TResult? Function( SharpOpDto_Extract value)?  extract,TResult? Function( SharpOpDto_Rotate value)?  rotate,TResult? Function( SharpOpDto_RotateAngle value)?  rotateAngle,TResult? Function( SharpOpDto_Flip value)?  flip,TResult? Function( SharpOpDto_Flop value)?  flop,TResult? Function( SharpOpDto_AutoOrient value)?  autoOrient,TResult? Function( SharpOpDto_Grayscale value)?  grayscale,TResult? Function( SharpOpDto_Blur value)?  blur,TResult? Function( SharpOpDto_Sharpen value)?  sharpen,TResult? Function( SharpOpDto_Negate value)?  negate,TResult? Function( SharpOpDto_Trim value)?  trim,TResult? Function( SharpOpDto_Extend value)?  extend,TResult? Function( SharpOpDto_Flatten value)?  flatten,TResult? Function( SharpOpDto_Modulate value)?  modulate,TResult? Function( SharpOpDto_Composite value)?  composite,}){
final _that = this;
switch (_that) {
case SharpOpDto_Resize() when resize != null:
return resize(_that);case SharpOpDto_Extract() when extract != null:
return extract(_that);case SharpOpDto_Rotate() when rotate != null:
return rotate(_that);case SharpOpDto_RotateAngle() when rotateAngle != null:
return rotateAngle(_that);case SharpOpDto_Flip() when flip != null:
return flip(_that);case SharpOpDto_Flop() when flop != null:
return flop(_that);case SharpOpDto_AutoOrient() when autoOrient != null:
return autoOrient(_that);case SharpOpDto_Grayscale() when grayscale != null:
return grayscale(_that);case SharpOpDto_Blur() when blur != null:
return blur(_that);case SharpOpDto_Sharpen() when sharpen != null:
return sharpen(_that);case SharpOpDto_Negate() when negate != null:
return negate(_that);case SharpOpDto_Trim() when trim != null:
return trim(_that);case SharpOpDto_Extend() when extend != null:
return extend(_that);case SharpOpDto_Flatten() when flatten != null:
return flatten(_that);case SharpOpDto_Modulate() when modulate != null:
return modulate(_that);case SharpOpDto_Composite() when composite != null:
return composite(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int? width,  int? height)?  resize,TResult Function( int left,  int top,  int width,  int height)?  extract,TResult Function( AngleDto angle)?  rotate,TResult Function( double degrees)?  rotateAngle,TResult Function()?  flip,TResult Function()?  flop,TResult Function()?  autoOrient,TResult Function()?  grayscale,TResult Function( double sigma)?  blur,TResult Function( double sigma)?  sharpen,TResult Function()?  negate,TResult Function( double threshold)?  trim,TResult Function( int top,  int right,  int bottom,  int left)?  extend,TResult Function( ColorDto background)?  flatten,TResult Function( double brightness,  double saturation,  double hue)?  modulate,TResult Function( OverlayDto overlay)?  composite,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SharpOpDto_Resize() when resize != null:
return resize(_that.width,_that.height);case SharpOpDto_Extract() when extract != null:
return extract(_that.left,_that.top,_that.width,_that.height);case SharpOpDto_Rotate() when rotate != null:
return rotate(_that.angle);case SharpOpDto_RotateAngle() when rotateAngle != null:
return rotateAngle(_that.degrees);case SharpOpDto_Flip() when flip != null:
return flip();case SharpOpDto_Flop() when flop != null:
return flop();case SharpOpDto_AutoOrient() when autoOrient != null:
return autoOrient();case SharpOpDto_Grayscale() when grayscale != null:
return grayscale();case SharpOpDto_Blur() when blur != null:
return blur(_that.sigma);case SharpOpDto_Sharpen() when sharpen != null:
return sharpen(_that.sigma);case SharpOpDto_Negate() when negate != null:
return negate();case SharpOpDto_Trim() when trim != null:
return trim(_that.threshold);case SharpOpDto_Extend() when extend != null:
return extend(_that.top,_that.right,_that.bottom,_that.left);case SharpOpDto_Flatten() when flatten != null:
return flatten(_that.background);case SharpOpDto_Modulate() when modulate != null:
return modulate(_that.brightness,_that.saturation,_that.hue);case SharpOpDto_Composite() when composite != null:
return composite(_that.overlay);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int? width,  int? height)  resize,required TResult Function( int left,  int top,  int width,  int height)  extract,required TResult Function( AngleDto angle)  rotate,required TResult Function( double degrees)  rotateAngle,required TResult Function()  flip,required TResult Function()  flop,required TResult Function()  autoOrient,required TResult Function()  grayscale,required TResult Function( double sigma)  blur,required TResult Function( double sigma)  sharpen,required TResult Function()  negate,required TResult Function( double threshold)  trim,required TResult Function( int top,  int right,  int bottom,  int left)  extend,required TResult Function( ColorDto background)  flatten,required TResult Function( double brightness,  double saturation,  double hue)  modulate,required TResult Function( OverlayDto overlay)  composite,}) {final _that = this;
switch (_that) {
case SharpOpDto_Resize():
return resize(_that.width,_that.height);case SharpOpDto_Extract():
return extract(_that.left,_that.top,_that.width,_that.height);case SharpOpDto_Rotate():
return rotate(_that.angle);case SharpOpDto_RotateAngle():
return rotateAngle(_that.degrees);case SharpOpDto_Flip():
return flip();case SharpOpDto_Flop():
return flop();case SharpOpDto_AutoOrient():
return autoOrient();case SharpOpDto_Grayscale():
return grayscale();case SharpOpDto_Blur():
return blur(_that.sigma);case SharpOpDto_Sharpen():
return sharpen(_that.sigma);case SharpOpDto_Negate():
return negate();case SharpOpDto_Trim():
return trim(_that.threshold);case SharpOpDto_Extend():
return extend(_that.top,_that.right,_that.bottom,_that.left);case SharpOpDto_Flatten():
return flatten(_that.background);case SharpOpDto_Modulate():
return modulate(_that.brightness,_that.saturation,_that.hue);case SharpOpDto_Composite():
return composite(_that.overlay);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int? width,  int? height)?  resize,TResult? Function( int left,  int top,  int width,  int height)?  extract,TResult? Function( AngleDto angle)?  rotate,TResult? Function( double degrees)?  rotateAngle,TResult? Function()?  flip,TResult? Function()?  flop,TResult? Function()?  autoOrient,TResult? Function()?  grayscale,TResult? Function( double sigma)?  blur,TResult? Function( double sigma)?  sharpen,TResult? Function()?  negate,TResult? Function( double threshold)?  trim,TResult? Function( int top,  int right,  int bottom,  int left)?  extend,TResult? Function( ColorDto background)?  flatten,TResult? Function( double brightness,  double saturation,  double hue)?  modulate,TResult? Function( OverlayDto overlay)?  composite,}) {final _that = this;
switch (_that) {
case SharpOpDto_Resize() when resize != null:
return resize(_that.width,_that.height);case SharpOpDto_Extract() when extract != null:
return extract(_that.left,_that.top,_that.width,_that.height);case SharpOpDto_Rotate() when rotate != null:
return rotate(_that.angle);case SharpOpDto_RotateAngle() when rotateAngle != null:
return rotateAngle(_that.degrees);case SharpOpDto_Flip() when flip != null:
return flip();case SharpOpDto_Flop() when flop != null:
return flop();case SharpOpDto_AutoOrient() when autoOrient != null:
return autoOrient();case SharpOpDto_Grayscale() when grayscale != null:
return grayscale();case SharpOpDto_Blur() when blur != null:
return blur(_that.sigma);case SharpOpDto_Sharpen() when sharpen != null:
return sharpen(_that.sigma);case SharpOpDto_Negate() when negate != null:
return negate();case SharpOpDto_Trim() when trim != null:
return trim(_that.threshold);case SharpOpDto_Extend() when extend != null:
return extend(_that.top,_that.right,_that.bottom,_that.left);case SharpOpDto_Flatten() when flatten != null:
return flatten(_that.background);case SharpOpDto_Modulate() when modulate != null:
return modulate(_that.brightness,_that.saturation,_that.hue);case SharpOpDto_Composite() when composite != null:
return composite(_that.overlay);case _:
  return null;

}
}

}

/// @nodoc


class SharpOpDto_Resize extends SharpOpDto {
  const SharpOpDto_Resize({this.width, this.height}): super._();
  

 final  int? width;
 final  int? height;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_ResizeCopyWith<SharpOpDto_Resize> get copyWith => _$SharpOpDto_ResizeCopyWithImpl<SharpOpDto_Resize>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Resize&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,width,height);

@override
String toString() {
  return 'SharpOpDto.resize(width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_ResizeCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_ResizeCopyWith(SharpOpDto_Resize value, $Res Function(SharpOpDto_Resize) _then) = _$SharpOpDto_ResizeCopyWithImpl;
@useResult
$Res call({
 int? width, int? height
});




}
/// @nodoc
class _$SharpOpDto_ResizeCopyWithImpl<$Res>
    implements $SharpOpDto_ResizeCopyWith<$Res> {
  _$SharpOpDto_ResizeCopyWithImpl(this._self, this._then);

  final SharpOpDto_Resize _self;
  final $Res Function(SharpOpDto_Resize) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? width = freezed,Object? height = freezed,}) {
  return _then(SharpOpDto_Resize(
width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class SharpOpDto_Extract extends SharpOpDto {
  const SharpOpDto_Extract({required this.left, required this.top, required this.width, required this.height}): super._();
  

 final  int left;
 final  int top;
 final  int width;
 final  int height;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_ExtractCopyWith<SharpOpDto_Extract> get copyWith => _$SharpOpDto_ExtractCopyWithImpl<SharpOpDto_Extract>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Extract&&(identical(other.left, left) || other.left == left)&&(identical(other.top, top) || other.top == top)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height));
}


@override
int get hashCode => Object.hash(runtimeType,left,top,width,height);

@override
String toString() {
  return 'SharpOpDto.extract(left: $left, top: $top, width: $width, height: $height)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_ExtractCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_ExtractCopyWith(SharpOpDto_Extract value, $Res Function(SharpOpDto_Extract) _then) = _$SharpOpDto_ExtractCopyWithImpl;
@useResult
$Res call({
 int left, int top, int width, int height
});




}
/// @nodoc
class _$SharpOpDto_ExtractCopyWithImpl<$Res>
    implements $SharpOpDto_ExtractCopyWith<$Res> {
  _$SharpOpDto_ExtractCopyWithImpl(this._self, this._then);

  final SharpOpDto_Extract _self;
  final $Res Function(SharpOpDto_Extract) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? left = null,Object? top = null,Object? width = null,Object? height = null,}) {
  return _then(SharpOpDto_Extract(
left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as int,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as int,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SharpOpDto_Rotate extends SharpOpDto {
  const SharpOpDto_Rotate({required this.angle}): super._();
  

 final  AngleDto angle;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_RotateCopyWith<SharpOpDto_Rotate> get copyWith => _$SharpOpDto_RotateCopyWithImpl<SharpOpDto_Rotate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Rotate&&(identical(other.angle, angle) || other.angle == angle));
}


@override
int get hashCode => Object.hash(runtimeType,angle);

@override
String toString() {
  return 'SharpOpDto.rotate(angle: $angle)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_RotateCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_RotateCopyWith(SharpOpDto_Rotate value, $Res Function(SharpOpDto_Rotate) _then) = _$SharpOpDto_RotateCopyWithImpl;
@useResult
$Res call({
 AngleDto angle
});




}
/// @nodoc
class _$SharpOpDto_RotateCopyWithImpl<$Res>
    implements $SharpOpDto_RotateCopyWith<$Res> {
  _$SharpOpDto_RotateCopyWithImpl(this._self, this._then);

  final SharpOpDto_Rotate _self;
  final $Res Function(SharpOpDto_Rotate) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? angle = null,}) {
  return _then(SharpOpDto_Rotate(
angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as AngleDto,
  ));
}


}

/// @nodoc


class SharpOpDto_RotateAngle extends SharpOpDto {
  const SharpOpDto_RotateAngle({required this.degrees}): super._();
  

 final  double degrees;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_RotateAngleCopyWith<SharpOpDto_RotateAngle> get copyWith => _$SharpOpDto_RotateAngleCopyWithImpl<SharpOpDto_RotateAngle>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_RotateAngle&&(identical(other.degrees, degrees) || other.degrees == degrees));
}


@override
int get hashCode => Object.hash(runtimeType,degrees);

@override
String toString() {
  return 'SharpOpDto.rotateAngle(degrees: $degrees)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_RotateAngleCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_RotateAngleCopyWith(SharpOpDto_RotateAngle value, $Res Function(SharpOpDto_RotateAngle) _then) = _$SharpOpDto_RotateAngleCopyWithImpl;
@useResult
$Res call({
 double degrees
});




}
/// @nodoc
class _$SharpOpDto_RotateAngleCopyWithImpl<$Res>
    implements $SharpOpDto_RotateAngleCopyWith<$Res> {
  _$SharpOpDto_RotateAngleCopyWithImpl(this._self, this._then);

  final SharpOpDto_RotateAngle _self;
  final $Res Function(SharpOpDto_RotateAngle) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? degrees = null,}) {
  return _then(SharpOpDto_RotateAngle(
degrees: null == degrees ? _self.degrees : degrees // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SharpOpDto_Flip extends SharpOpDto {
  const SharpOpDto_Flip(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Flip);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto.flip()';
}


}




/// @nodoc


class SharpOpDto_Flop extends SharpOpDto {
  const SharpOpDto_Flop(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Flop);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto.flop()';
}


}




/// @nodoc


class SharpOpDto_AutoOrient extends SharpOpDto {
  const SharpOpDto_AutoOrient(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_AutoOrient);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto.autoOrient()';
}


}




/// @nodoc


class SharpOpDto_Grayscale extends SharpOpDto {
  const SharpOpDto_Grayscale(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Grayscale);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto.grayscale()';
}


}




/// @nodoc


class SharpOpDto_Blur extends SharpOpDto {
  const SharpOpDto_Blur({required this.sigma}): super._();
  

 final  double sigma;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_BlurCopyWith<SharpOpDto_Blur> get copyWith => _$SharpOpDto_BlurCopyWithImpl<SharpOpDto_Blur>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Blur&&(identical(other.sigma, sigma) || other.sigma == sigma));
}


@override
int get hashCode => Object.hash(runtimeType,sigma);

@override
String toString() {
  return 'SharpOpDto.blur(sigma: $sigma)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_BlurCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_BlurCopyWith(SharpOpDto_Blur value, $Res Function(SharpOpDto_Blur) _then) = _$SharpOpDto_BlurCopyWithImpl;
@useResult
$Res call({
 double sigma
});




}
/// @nodoc
class _$SharpOpDto_BlurCopyWithImpl<$Res>
    implements $SharpOpDto_BlurCopyWith<$Res> {
  _$SharpOpDto_BlurCopyWithImpl(this._self, this._then);

  final SharpOpDto_Blur _self;
  final $Res Function(SharpOpDto_Blur) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sigma = null,}) {
  return _then(SharpOpDto_Blur(
sigma: null == sigma ? _self.sigma : sigma // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SharpOpDto_Sharpen extends SharpOpDto {
  const SharpOpDto_Sharpen({required this.sigma}): super._();
  

 final  double sigma;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_SharpenCopyWith<SharpOpDto_Sharpen> get copyWith => _$SharpOpDto_SharpenCopyWithImpl<SharpOpDto_Sharpen>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Sharpen&&(identical(other.sigma, sigma) || other.sigma == sigma));
}


@override
int get hashCode => Object.hash(runtimeType,sigma);

@override
String toString() {
  return 'SharpOpDto.sharpen(sigma: $sigma)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_SharpenCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_SharpenCopyWith(SharpOpDto_Sharpen value, $Res Function(SharpOpDto_Sharpen) _then) = _$SharpOpDto_SharpenCopyWithImpl;
@useResult
$Res call({
 double sigma
});




}
/// @nodoc
class _$SharpOpDto_SharpenCopyWithImpl<$Res>
    implements $SharpOpDto_SharpenCopyWith<$Res> {
  _$SharpOpDto_SharpenCopyWithImpl(this._self, this._then);

  final SharpOpDto_Sharpen _self;
  final $Res Function(SharpOpDto_Sharpen) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sigma = null,}) {
  return _then(SharpOpDto_Sharpen(
sigma: null == sigma ? _self.sigma : sigma // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SharpOpDto_Negate extends SharpOpDto {
  const SharpOpDto_Negate(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Negate);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SharpOpDto.negate()';
}


}




/// @nodoc


class SharpOpDto_Trim extends SharpOpDto {
  const SharpOpDto_Trim({required this.threshold}): super._();
  

 final  double threshold;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_TrimCopyWith<SharpOpDto_Trim> get copyWith => _$SharpOpDto_TrimCopyWithImpl<SharpOpDto_Trim>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Trim&&(identical(other.threshold, threshold) || other.threshold == threshold));
}


@override
int get hashCode => Object.hash(runtimeType,threshold);

@override
String toString() {
  return 'SharpOpDto.trim(threshold: $threshold)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_TrimCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_TrimCopyWith(SharpOpDto_Trim value, $Res Function(SharpOpDto_Trim) _then) = _$SharpOpDto_TrimCopyWithImpl;
@useResult
$Res call({
 double threshold
});




}
/// @nodoc
class _$SharpOpDto_TrimCopyWithImpl<$Res>
    implements $SharpOpDto_TrimCopyWith<$Res> {
  _$SharpOpDto_TrimCopyWithImpl(this._self, this._then);

  final SharpOpDto_Trim _self;
  final $Res Function(SharpOpDto_Trim) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? threshold = null,}) {
  return _then(SharpOpDto_Trim(
threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SharpOpDto_Extend extends SharpOpDto {
  const SharpOpDto_Extend({required this.top, required this.right, required this.bottom, required this.left}): super._();
  

 final  int top;
 final  int right;
 final  int bottom;
 final  int left;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_ExtendCopyWith<SharpOpDto_Extend> get copyWith => _$SharpOpDto_ExtendCopyWithImpl<SharpOpDto_Extend>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Extend&&(identical(other.top, top) || other.top == top)&&(identical(other.right, right) || other.right == right)&&(identical(other.bottom, bottom) || other.bottom == bottom)&&(identical(other.left, left) || other.left == left));
}


@override
int get hashCode => Object.hash(runtimeType,top,right,bottom,left);

@override
String toString() {
  return 'SharpOpDto.extend(top: $top, right: $right, bottom: $bottom, left: $left)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_ExtendCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_ExtendCopyWith(SharpOpDto_Extend value, $Res Function(SharpOpDto_Extend) _then) = _$SharpOpDto_ExtendCopyWithImpl;
@useResult
$Res call({
 int top, int right, int bottom, int left
});




}
/// @nodoc
class _$SharpOpDto_ExtendCopyWithImpl<$Res>
    implements $SharpOpDto_ExtendCopyWith<$Res> {
  _$SharpOpDto_ExtendCopyWithImpl(this._self, this._then);

  final SharpOpDto_Extend _self;
  final $Res Function(SharpOpDto_Extend) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? top = null,Object? right = null,Object? bottom = null,Object? left = null,}) {
  return _then(SharpOpDto_Extend(
top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as int,right: null == right ? _self.right : right // ignore: cast_nullable_to_non_nullable
as int,bottom: null == bottom ? _self.bottom : bottom // ignore: cast_nullable_to_non_nullable
as int,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class SharpOpDto_Flatten extends SharpOpDto {
  const SharpOpDto_Flatten({required this.background}): super._();
  

 final  ColorDto background;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_FlattenCopyWith<SharpOpDto_Flatten> get copyWith => _$SharpOpDto_FlattenCopyWithImpl<SharpOpDto_Flatten>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Flatten&&(identical(other.background, background) || other.background == background));
}


@override
int get hashCode => Object.hash(runtimeType,background);

@override
String toString() {
  return 'SharpOpDto.flatten(background: $background)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_FlattenCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_FlattenCopyWith(SharpOpDto_Flatten value, $Res Function(SharpOpDto_Flatten) _then) = _$SharpOpDto_FlattenCopyWithImpl;
@useResult
$Res call({
 ColorDto background
});




}
/// @nodoc
class _$SharpOpDto_FlattenCopyWithImpl<$Res>
    implements $SharpOpDto_FlattenCopyWith<$Res> {
  _$SharpOpDto_FlattenCopyWithImpl(this._self, this._then);

  final SharpOpDto_Flatten _self;
  final $Res Function(SharpOpDto_Flatten) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? background = null,}) {
  return _then(SharpOpDto_Flatten(
background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as ColorDto,
  ));
}


}

/// @nodoc


class SharpOpDto_Modulate extends SharpOpDto {
  const SharpOpDto_Modulate({required this.brightness, required this.saturation, required this.hue}): super._();
  

 final  double brightness;
 final  double saturation;
 final  double hue;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_ModulateCopyWith<SharpOpDto_Modulate> get copyWith => _$SharpOpDto_ModulateCopyWithImpl<SharpOpDto_Modulate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Modulate&&(identical(other.brightness, brightness) || other.brightness == brightness)&&(identical(other.saturation, saturation) || other.saturation == saturation)&&(identical(other.hue, hue) || other.hue == hue));
}


@override
int get hashCode => Object.hash(runtimeType,brightness,saturation,hue);

@override
String toString() {
  return 'SharpOpDto.modulate(brightness: $brightness, saturation: $saturation, hue: $hue)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_ModulateCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_ModulateCopyWith(SharpOpDto_Modulate value, $Res Function(SharpOpDto_Modulate) _then) = _$SharpOpDto_ModulateCopyWithImpl;
@useResult
$Res call({
 double brightness, double saturation, double hue
});




}
/// @nodoc
class _$SharpOpDto_ModulateCopyWithImpl<$Res>
    implements $SharpOpDto_ModulateCopyWith<$Res> {
  _$SharpOpDto_ModulateCopyWithImpl(this._self, this._then);

  final SharpOpDto_Modulate _self;
  final $Res Function(SharpOpDto_Modulate) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? brightness = null,Object? saturation = null,Object? hue = null,}) {
  return _then(SharpOpDto_Modulate(
brightness: null == brightness ? _self.brightness : brightness // ignore: cast_nullable_to_non_nullable
as double,saturation: null == saturation ? _self.saturation : saturation // ignore: cast_nullable_to_non_nullable
as double,hue: null == hue ? _self.hue : hue // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class SharpOpDto_Composite extends SharpOpDto {
  const SharpOpDto_Composite({required this.overlay}): super._();
  

 final  OverlayDto overlay;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpOpDto_CompositeCopyWith<SharpOpDto_Composite> get copyWith => _$SharpOpDto_CompositeCopyWithImpl<SharpOpDto_Composite>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpOpDto_Composite&&(identical(other.overlay, overlay) || other.overlay == overlay));
}


@override
int get hashCode => Object.hash(runtimeType,overlay);

@override
String toString() {
  return 'SharpOpDto.composite(overlay: $overlay)';
}


}

/// @nodoc
abstract mixin class $SharpOpDto_CompositeCopyWith<$Res> implements $SharpOpDtoCopyWith<$Res> {
  factory $SharpOpDto_CompositeCopyWith(SharpOpDto_Composite value, $Res Function(SharpOpDto_Composite) _then) = _$SharpOpDto_CompositeCopyWithImpl;
@useResult
$Res call({
 OverlayDto overlay
});




}
/// @nodoc
class _$SharpOpDto_CompositeCopyWithImpl<$Res>
    implements $SharpOpDto_CompositeCopyWith<$Res> {
  _$SharpOpDto_CompositeCopyWithImpl(this._self, this._then);

  final SharpOpDto_Composite _self;
  final $Res Function(SharpOpDto_Composite) _then;

/// Create a copy of SharpOpDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? overlay = null,}) {
  return _then(SharpOpDto_Composite(
overlay: null == overlay ? _self.overlay : overlay // ignore: cast_nullable_to_non_nullable
as OverlayDto,
  ));
}


}

/// @nodoc
mixin _$SharpStreamEventDto {

 Object get field0;



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpStreamEventDto&&const DeepCollectionEquality().equals(other.field0, field0));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(field0));

@override
String toString() {
  return 'SharpStreamEventDto(field0: $field0)';
}


}

/// @nodoc
class $SharpStreamEventDtoCopyWith<$Res>  {
$SharpStreamEventDtoCopyWith(SharpStreamEventDto _, $Res Function(SharpStreamEventDto) __);
}


/// Adds pattern-matching-related methods to [SharpStreamEventDto].
extension SharpStreamEventDtoPatterns on SharpStreamEventDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SharpStreamEventDto_Chunk value)?  chunk,TResult Function( SharpStreamEventDto_Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk() when chunk != null:
return chunk(_that);case SharpStreamEventDto_Error() when error != null:
return error(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SharpStreamEventDto_Chunk value)  chunk,required TResult Function( SharpStreamEventDto_Error value)  error,}){
final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk():
return chunk(_that);case SharpStreamEventDto_Error():
return error(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SharpStreamEventDto_Chunk value)?  chunk,TResult? Function( SharpStreamEventDto_Error value)?  error,}){
final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk() when chunk != null:
return chunk(_that);case SharpStreamEventDto_Error() when error != null:
return error(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Uint8List field0)?  chunk,TResult Function( SharpErrorDto field0)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk() when chunk != null:
return chunk(_that.field0);case SharpStreamEventDto_Error() when error != null:
return error(_that.field0);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Uint8List field0)  chunk,required TResult Function( SharpErrorDto field0)  error,}) {final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk():
return chunk(_that.field0);case SharpStreamEventDto_Error():
return error(_that.field0);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Uint8List field0)?  chunk,TResult? Function( SharpErrorDto field0)?  error,}) {final _that = this;
switch (_that) {
case SharpStreamEventDto_Chunk() when chunk != null:
return chunk(_that.field0);case SharpStreamEventDto_Error() when error != null:
return error(_that.field0);case _:
  return null;

}
}

}

/// @nodoc


class SharpStreamEventDto_Chunk extends SharpStreamEventDto {
  const SharpStreamEventDto_Chunk(this.field0): super._();
  

@override final  Uint8List field0;

/// Create a copy of SharpStreamEventDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpStreamEventDto_ChunkCopyWith<SharpStreamEventDto_Chunk> get copyWith => _$SharpStreamEventDto_ChunkCopyWithImpl<SharpStreamEventDto_Chunk>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpStreamEventDto_Chunk&&const DeepCollectionEquality().equals(other.field0, field0));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(field0));

@override
String toString() {
  return 'SharpStreamEventDto.chunk(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SharpStreamEventDto_ChunkCopyWith<$Res> implements $SharpStreamEventDtoCopyWith<$Res> {
  factory $SharpStreamEventDto_ChunkCopyWith(SharpStreamEventDto_Chunk value, $Res Function(SharpStreamEventDto_Chunk) _then) = _$SharpStreamEventDto_ChunkCopyWithImpl;
@useResult
$Res call({
 Uint8List field0
});




}
/// @nodoc
class _$SharpStreamEventDto_ChunkCopyWithImpl<$Res>
    implements $SharpStreamEventDto_ChunkCopyWith<$Res> {
  _$SharpStreamEventDto_ChunkCopyWithImpl(this._self, this._then);

  final SharpStreamEventDto_Chunk _self;
  final $Res Function(SharpStreamEventDto_Chunk) _then;

/// Create a copy of SharpStreamEventDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SharpStreamEventDto_Chunk(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class SharpStreamEventDto_Error extends SharpStreamEventDto {
  const SharpStreamEventDto_Error(this.field0): super._();
  

@override final  SharpErrorDto field0;

/// Create a copy of SharpStreamEventDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SharpStreamEventDto_ErrorCopyWith<SharpStreamEventDto_Error> get copyWith => _$SharpStreamEventDto_ErrorCopyWithImpl<SharpStreamEventDto_Error>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SharpStreamEventDto_Error&&(identical(other.field0, field0) || other.field0 == field0));
}


@override
int get hashCode => Object.hash(runtimeType,field0);

@override
String toString() {
  return 'SharpStreamEventDto.error(field0: $field0)';
}


}

/// @nodoc
abstract mixin class $SharpStreamEventDto_ErrorCopyWith<$Res> implements $SharpStreamEventDtoCopyWith<$Res> {
  factory $SharpStreamEventDto_ErrorCopyWith(SharpStreamEventDto_Error value, $Res Function(SharpStreamEventDto_Error) _then) = _$SharpStreamEventDto_ErrorCopyWithImpl;
@useResult
$Res call({
 SharpErrorDto field0
});


$SharpErrorDtoCopyWith<$Res> get field0;

}
/// @nodoc
class _$SharpStreamEventDto_ErrorCopyWithImpl<$Res>
    implements $SharpStreamEventDto_ErrorCopyWith<$Res> {
  _$SharpStreamEventDto_ErrorCopyWithImpl(this._self, this._then);

  final SharpStreamEventDto_Error _self;
  final $Res Function(SharpStreamEventDto_Error) _then;

/// Create a copy of SharpStreamEventDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? field0 = null,}) {
  return _then(SharpStreamEventDto_Error(
null == field0 ? _self.field0 : field0 // ignore: cast_nullable_to_non_nullable
as SharpErrorDto,
  ));
}

/// Create a copy of SharpStreamEventDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SharpErrorDtoCopyWith<$Res> get field0 {
  
  return $SharpErrorDtoCopyWith<$Res>(_self.field0, (value) {
    return _then(_self.copyWith(field0: value));
  });
}
}

// dart format on
