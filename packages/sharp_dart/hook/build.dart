import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:crypto/crypto.dart';
import 'package:hooks/hooks.dart';

const String _defaultReleaseTag = 'v0.2.1';
const String _repoSlug = 'alenpaulvarghese/sharp_dart';

/// Checksum-pinned prebuilt archives published on GitHub Releases (`v0.2.1`).
const Map<String, String> _pinnedChecksums = <String, String>{
  'flutter_sharp-android.tar.gz':
      '8578dc210d5bf719daa82de2212eecf3bd446bb73047c5c621b910e642c3f323',
  'flutter_sharp-linux-x64.tar.gz':
      '3dfbed5e779ad29fbf7147788e2802f23c8f8565641b92c226d5bfc9da42bd45',
  'flutter_sharp-macos-arm64.tar.gz':
      'fbdeae8bc0ae84ba3df3ec27d600dd5fb01e6e91b4193f5807b87186360608f9',
  'flutter_sharp-macos-x64.tar.gz':
      '2806e4eb65f6d69fbe94e7f91434161c4db0ac685695f2772ca6fd6ace0d6dab',
  'flutter_sharp-windows-x64.zip':
      '4d18722f83df4ade9ec2090cd0597ead70c9f3994174203fbe3cb9e2a93c7446',
};

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) {
      return;
    }

    final targetOS = input.config.code.targetOS;
    final targetArch = input.config.code.targetArchitecture;

    // 1. Check for local monorepo build output first (unless SHARP_USE_PREBUILT=1).
    final usePrebuilt = Platform.environment['SHARP_USE_PREBUILT'] == '1';
    if (!usePrebuilt && _isHostTarget(targetOS, targetArch)) {
      final localDir = _findLocalTargetDir(input.packageRoot, targetOS);
      if (localDir != null) {
        _emitDirectoryLibraries(
          dir: localDir,
          packageName: input.packageName,
          targetOS: targetOS,
          output: output,
        );
        return;
      }
    }

    // 2. Download & verify checksum-pinned prebuilt native archive from GitHub Releases.
    final archiveName = _archiveNameFor(targetOS, targetArch);
    if (archiveName == null) {
      // Unsupported target (e.g. iOS pending dynamic .xcframework prebuilt).
      return;
    }

    final tag =
        Platform.environment['SHARP_PREBUILT_TAG'] ?? _defaultReleaseTag;
    final sharedDir = Directory.fromUri(input.outputDirectoryShared);
    await sharedDir.create(recursive: true);

    final archiveFile = File.fromUri(
      sharedDir.uri.resolve('$tag-$archiveName'),
    );
    final extractDir = Directory.fromUri(
      sharedDir.uri.resolve(
        'extracted-$tag-${archiveName.replaceAll('.', '_')}/',
      ),
    );

    if (!extractDir.existsSync() || extractDir.listSync().isEmpty) {
      await _downloadAndVerify(
        tag: tag,
        archiveName: archiveName,
        destination: archiveFile,
      );
      await extractDir.create(recursive: true);
      await _extractArchive(archiveFile, extractDir);
    }

    final libDir = targetOS == OS.android
        ? Directory.fromUri(
            extractDir.uri.resolve('${_androidAbi(targetArch)}/'),
          )
        : extractDir;

    if (!libDir.existsSync()) {
      throw StateError(
        'Extracted prebuilt archive $archiveName did not contain expected '
        'library directory: ${libDir.path}',
      );
    }

    _emitDirectoryLibraries(
      dir: libDir,
      packageName: input.packageName,
      targetOS: targetOS,
      output: output,
    );
  });
}

bool _isHostTarget(OS targetOS, Architecture targetArch) =>
    targetOS == OS.current && targetArch == Architecture.current;

Directory? _findLocalTargetDir(Uri packageRoot, OS targetOS) {
  final bridgeName = _bridgeFileName(targetOS);
  final rustDir = Directory.fromUri(packageRoot.resolve('../../rust/'));
  if (!rustDir.existsSync()) return null;

  for (final profile in const ['release', 'debug']) {
    final dir = Directory.fromUri(rustDir.uri.resolve('target/$profile/'));
    final bridge = File.fromUri(dir.uri.resolve(bridgeName));
    if (!bridge.existsSync()) continue;
    final hasVips = dir.listSync().whereType<File>().any(
      (f) => _isVipsLibrary(f.uri.pathSegments.last, targetOS),
    );
    if (hasVips) return dir;
  }
  return null;
}

String _bridgeFileName(OS targetOS) {
  if (targetOS == OS.macOS || targetOS == OS.iOS) {
    return 'libflutter_sharp_bridge.dylib';
  }
  if (targetOS == OS.windows) {
    return 'flutter_sharp_bridge.dll';
  }
  return 'libflutter_sharp_bridge.so';
}

bool _isSharedLibrary(String fileName, OS targetOS) {
  if (targetOS == OS.macOS || targetOS == OS.iOS) {
    return fileName.endsWith('.dylib');
  }
  if (targetOS == OS.windows) {
    return fileName.endsWith('.dll');
  }
  return fileName.endsWith('.so') || fileName.contains('.so.');
}

bool _isVipsLibrary(String fileName, OS targetOS) {
  if (!_isSharedLibrary(fileName, targetOS)) return false;
  return fileName.startsWith('libvips');
}

String? _archiveNameFor(OS targetOS, Architecture targetArch) {
  if (targetOS == OS.macOS) {
    return switch (targetArch) {
      Architecture.arm64 => 'flutter_sharp-macos-arm64.tar.gz',
      Architecture.x64 => 'flutter_sharp-macos-x64.tar.gz',
      _ => null,
    };
  }
  if (targetOS == OS.linux && targetArch == Architecture.x64) {
    return 'flutter_sharp-linux-x64.tar.gz';
  }
  if (targetOS == OS.windows && targetArch == Architecture.x64) {
    return 'flutter_sharp-windows-x64.zip';
  }
  if (targetOS == OS.android) {
    return switch (targetArch) {
      Architecture.arm64 ||
      Architecture.arm ||
      Architecture.x64 => 'flutter_sharp-android.tar.gz',
      _ => null,
    };
  }
  return null;
}

String _androidAbi(Architecture arch) => switch (arch) {
  Architecture.arm64 => 'arm64-v8a',
  Architecture.arm => 'armeabi-v7a',
  Architecture.x64 => 'x86_64',
  _ => throw UnsupportedError('Unsupported Android architecture: $arch'),
};

Future<void> _downloadAndVerify({
  required String tag,
  required String archiveName,
  required File destination,
}) async {
  final expectedSha = tag == _defaultReleaseTag
      ? _pinnedChecksums[archiveName]
      : null;

  if (destination.existsSync()) {
    if (expectedSha == null || _sha256File(destination) == expectedSha) {
      return;
    }
    await destination.delete();
  }

  final url = Uri.parse(
    'https://github.com/$_repoSlug/releases/download/$tag/$archiveName',
  );
  final client = HttpClient();
  try {
    final request = await client.getUrl(url);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'Failed to download prebuilt binary from $url '
        '(HTTP ${response.statusCode})',
        uri: url,
      );
    }
    final sink = destination.openWrite();
    await response.pipe(sink);
  } finally {
    client.close(force: true);
  }

  if (expectedSha != null) {
    final actualSha = _sha256File(destination);
    if (actualSha != expectedSha) {
      await destination.delete();
      throw StateError(
        'SHA-256 checksum mismatch for $archiveName:\n'
        '  expected: $expectedSha\n'
        '  actual:   $actualSha',
      );
    }
  }
}

String _sha256File(File file) =>
    sha256.convert(file.readAsBytesSync()).toString();

Future<void> _extractArchive(File archive, Directory dest) async {
  final isZip = archive.path.endsWith('.zip');
  final ProcessResult result;
  if (isZip && Platform.isWindows) {
    result = await Process.run('powershell', [
      '-NoProfile',
      '-Command',
      "Expand-Archive -Force -Path '${archive.path}' -DestinationPath '${dest.path}'",
    ]);
  } else if (isZip) {
    result = await Process.run('unzip', ['-oq', archive.path, '-d', dest.path]);
  } else {
    result = await Process.run('tar', ['-xzf', archive.path, '-C', dest.path]);
  }

  if (result.exitCode != 0) {
    throw ProcessException(
      isZip ? 'unzip' : 'tar',
      [archive.path],
      'Failed to extract archive: ${result.stderr}',
      result.exitCode,
    );
  }
}

void _emitDirectoryLibraries({
  required Directory dir,
  required String packageName,
  required OS targetOS,
  required BuildOutputBuilder output,
}) {
  final bridgeName = _bridgeFileName(targetOS);
  final files = dir.listSync().whereType<File>().where(
    (f) => _isSharedLibrary(f.uri.pathSegments.last, targetOS),
  );

  for (final file in files) {
    final fileName = file.uri.pathSegments.last;
    final assetName = fileName == bridgeName
        ? 'flutter_sharp_bridge'
        : 'native/$fileName';

    output.assets.code.add(
      CodeAsset(
        package: packageName,
        name: assetName,
        linkMode: DynamicLoadingBundled(),
        file: file.uri,
      ),
    );
  }
}
