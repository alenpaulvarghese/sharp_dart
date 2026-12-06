import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

import 'rust/api.dart' as ffi;
import 'rust/frb_generated.dart';

const String _libStem = 'flutter_sharp_bridge';

String _platformLibraryName() {
  if (Platform.isMacOS || Platform.isIOS) {
    return 'lib$_libStem.dylib';
  }
  if (Platform.isWindows) {
    return '$_libStem.dll';
  }
  return 'lib$_libStem.so';
}

/// Resolves the native `flutter_sharp_bridge` shared library.
///
/// Search order:
/// 1. Explicit [libraryPath] passed to `Sharp.initialize(libraryPath: ...)`.
/// 2. `SHARP_LIB_PATH` environment variable.
/// 3. Standard OS/bundle loader (`ExternalLibrary.open(libName)`), which finds
///    libraries bundled in macOS `Frameworks/`, Linux `lib/`, or next to the
///    Windows `.exe`.
/// 4. Local Cargo build output (`rust/target/release` or `rust/target/debug`)
///    when running from a source checkout (e.g. `dart test`).
@internal
ExternalLibrary loadSharpExternalLibrary({String? libraryPath}) {
  final fileName = _platformLibraryName();

  if (libraryPath != null && libraryPath.isNotEmpty) {
    return ExternalLibrary.open(libraryPath);
  }

  final envPath = Platform.environment['SHARP_LIB_PATH'];
  if (envPath != null && envPath.isNotEmpty) {
    return ExternalLibrary.open(envPath);
  }

  // Try standard dynamic linker resolution first (works in bundled Flutter
  // apps where the dylib lives in Frameworks/ or lib/).
  try {
    return ExternalLibrary.open(fileName);
  } catch (_) {
    // Fall through to local workspace discovery for development & `dart test`.
  }

  // Check next to the running executable and inside macOS app bundle
  // Frameworks/ directories (including CocoaPods plugin frameworks).
  final exeDir = File(Platform.resolvedExecutable).parent;
  final sep = Platform.pathSeparator;
  final bundleCandidates = <String>[
    '${exeDir.path}$sep$fileName',
    if (Platform.isMacOS || Platform.isIOS) ...[
      '${exeDir.parent.path}${sep}Frameworks${sep}flutter_sharp.framework${sep}Frameworks$sep$fileName',
      '${exeDir.parent.path}${sep}Frameworks$sep$fileName',
    ],
    if (Platform.isIOS)
      '${exeDir.path}${sep}Frameworks${sep}flutter_sharp.framework${sep}Frameworks$sep$fileName',
    if (Platform.isLinux) '${exeDir.path}${sep}lib$sep$fileName',
  ];
  for (final candidatePath in bundleCandidates) {
    if (File(candidatePath).existsSync()) {
      return ExternalLibrary.open(candidatePath);
    }
  }

  // Walk up from current working directory looking for rust/target/{release,debug}.
  var dir = Directory.current.absolute;
  for (var depth = 0; depth < 6; depth++) {
    for (final profile in const ['release', 'debug']) {
      final candidate = File(
        '${dir.path}${Platform.pathSeparator}rust'
        '${Platform.pathSeparator}target'
        '${Platform.pathSeparator}$profile'
        '${Platform.pathSeparator}$fileName',
      );
      if (candidate.existsSync()) {
        return ExternalLibrary.open(candidate.path);
      }
    }
    // Check Dart Build Hooks (hook/build.dart) extracted prebuilt cache.
    final hookShared = Directory(
      '${dir.path}$sep.dart_tool${sep}hooks_runner${sep}shared'
      '${sep}sharp_dart${sep}build',
    );
    if (hookShared.existsSync()) {
      for (final entity in hookShared.listSync(recursive: true)) {
        if (entity is File && entity.uri.pathSegments.last == fileName) {
          return ExternalLibrary.open(entity.path);
        }
      }
    }

    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }

  // Fall back to default open so the OS reports the native linker error.
  return ExternalLibrary.open(fileName);
}

Future<void>? _initFuture;
bool _userConfiguredMaxPipelines = false;
bool _userConfiguredConcurrency = false;

/// Marks that the caller explicitly configured `maxPipelines`, preventing the
/// automatic mobile default from overriding it.
void markUserConfiguredMaxPipelines() {
  _userConfiguredMaxPipelines = true;
}

/// Marks that the caller explicitly configured `concurrency`, preventing the
/// automatic mobile default from overriding it.
void markUserConfiguredConcurrency() {
  _userConfiguredConcurrency = true;
}

/// Ensures the FRB runtime and native `flutter_sharp_bridge` library are
/// initialized. Idempotent and safe to call multiple times.
///
/// On Android and iOS, automatically sets conservative defaults of
/// `maxPipelines = 2` and `concurrency = 2` to prevent mobile OOM kills unless
/// overridden via `Sharp.configure`.
Future<void> ensureInitialized({String? libraryPath}) {
  if (RustLib.instance.initialized) {
    return Future<void>.value();
  }
  return _initFuture ??=
      RustLib.init(
            externalLibrary: loadSharpExternalLibrary(libraryPath: libraryPath),
          )
          .then((_) {
            if (Platform.isAndroid || Platform.isIOS) {
              if (!_userConfiguredMaxPipelines) {
                ffi.setMaxPipelines(maxPipelines: 2);
              }
              if (!_userConfiguredConcurrency) {
                ffi.setConcurrency(concurrency: 2);
              }
            }
          })
          .catchError((Object error, StackTrace stackTrace) {
            _initFuture = null;
            Error.throwWithStackTrace(error, stackTrace);
          });
}
