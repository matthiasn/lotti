import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

/// Compiles the vendored Rust crate into the dynamic library that
/// `lib/tinyasr.dart` binds to. The crate has no dependencies, so the build
/// needs a Rust toolchain and nothing from the network.
void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final crate = input.packageRoot.resolve('rust/');
    output.dependencies.addAll([
      crate.resolve('Cargo.toml'),
      crate.resolve('Cargo.lock'),
      for (final entity in Directory.fromUri(
        crate.resolve('src/'),
      ).listSync(recursive: true))
        if (entity is File) entity.uri,
    ]);

    final code = input.config.code;
    final cargo = _tool('cargo');
    if (cargo == null) {
      const message =
          'tinyasr needs a Rust toolchain (https://rustup.rs): '
          'cargo was not found.';
      // An app that ships must contain the engine. Debug builds, tests and
      // `dart run` work without it; only transcribing with tinyasr fails.
      if (input.config.linkingEnabled) throw StateError(message);
      stderr.writeln('$message Building without it.');
      return;
    }

    final target = _rustTarget(code);
    final rustup = _tool('rustup');
    if (rustup != null) {
      // Offline this fails for a target that is missing, and then cargo says
      // so better.
      await Process.run(rustup, ['target', 'add', target]);
    }

    final targetDirectory = input.outputDirectory.resolve('cargo/');
    await _run(
      cargo,
      [
        'rustc',
        '--release',
        '--locked',
        '--offline',
        '--lib',
        '--features=c-api',
        '--crate-type=cdylib',
        '--target=$target',
        '--target-dir=${targetDirectory.toFilePath()}',
      ],
      crate,
      environment: _environment(code, target),
    );

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'tinyasr.dart',
        linkMode: DynamicLoadingBundled(),
        file: targetDirectory.resolve(
          '$target/release/${code.targetOS.dylibFileName('tinyasr')}',
        ),
      ),
    );
  });
}

/// The toolchain's program [name]: on the PATH, else where rustup installs
/// it, since an IDE started from the desktop does not read the shell profile.
String? _tool(String name) {
  final file = Platform.isWindows ? '$name.exe' : name;
  final home =
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  final directories = [
    ...?Platform.environment['PATH']?.split(Platform.isWindows ? ';' : ':'),
    if (home != null) '$home/.cargo/bin',
  ];
  for (final directory in directories) {
    if (directory.isEmpty) continue;
    final candidate = File('$directory${Platform.pathSeparator}$file');
    if (candidate.existsSync()) return candidate.path;
  }
  return null;
}

String _rustTarget(CodeConfig code) {
  final os = code.targetOS;
  final architecture = code.targetArchitecture;
  final target = switch ((os, architecture)) {
    (OS.android, Architecture.arm) => 'armv7-linux-androideabi',
    (OS.android, Architecture.arm64) => 'aarch64-linux-android',
    (OS.android, Architecture.ia32) => 'i686-linux-android',
    (OS.android, Architecture.x64) => 'x86_64-linux-android',
    (OS.iOS, Architecture.arm64) =>
      code.iOS.targetSdk == IOSSdk.iPhoneSimulator
          ? 'aarch64-apple-ios-sim'
          : 'aarch64-apple-ios',
    (OS.iOS, Architecture.x64) => 'x86_64-apple-ios',
    (OS.linux, Architecture.arm64) => 'aarch64-unknown-linux-gnu',
    (OS.linux, Architecture.x64) => 'x86_64-unknown-linux-gnu',
    (OS.macOS, Architecture.arm64) => 'aarch64-apple-darwin',
    (OS.macOS, Architecture.x64) => 'x86_64-apple-darwin',
    (OS.windows, Architecture.arm64) => 'aarch64-pc-windows-msvc',
    (OS.windows, Architecture.x64) => 'x86_64-pc-windows-msvc',
    _ => null,
  };
  if (target == null) {
    throw UnsupportedError('tinyasr does not build for $os $architecture');
  }
  return target;
}

Map<String, String> _environment(CodeConfig code, String target) {
  final name = target.toUpperCase().replaceAll('-', '_');
  switch (code.targetOS) {
    case OS.android:
      final compiler = code.cCompiler;
      if (compiler == null) {
        throw StateError('tinyasr needs the Android NDK to link');
      }
      final api = code.android.targetNdkApi;
      final clang = target.replaceFirst('armv7-', 'armv7a-');
      return {
        'CARGO_TARGET_${name}_LINKER': compiler.compiler.toFilePath(),
        // Android 15 devices may use 16 KB memory pages; Google Play requires
        // libraries aligned for them.
        'CARGO_TARGET_${name}_RUSTFLAGS':
            '-Clink-arg=--target=$clang$api '
            '-Clink-arg=-Wl,-z,max-page-size=16384'
            // The kernels need NEON, which Rust leaves off for 32-bit Android
            // although the NDK takes it for granted.
            '${code.targetArchitecture == Architecture.arm ? ' -Ctarget-feature=+neon' : ''}',
      };
    case OS.iOS:
      return {
        'IPHONEOS_DEPLOYMENT_TARGET': '${code.iOS.targetVersion}.0',
        'CARGO_TARGET_${name}_RUSTFLAGS': _installNameRoom,
      };
    case OS.macOS:
      return {
        'MACOSX_DEPLOYMENT_TARGET': '${code.macOS.targetVersion}.0',
        'CARGO_TARGET_${name}_RUSTFLAGS': _installNameRoom,
      };
    default:
      return const {};
  }
}

/// Flutter rewrites the library's install name when it bundles it, which
/// needs spare room in the Mach-O header.
const _installNameRoom = '-Clink-arg=-Wl,-headerpad_max_install_names';

Future<void> _run(
  String program,
  List<String> arguments,
  Uri directory, {
  Map<String, String> environment = const {},
}) async {
  final result = await Process.run(
    program,
    arguments,
    workingDirectory: directory.toFilePath(),
    environment: environment,
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  if (result.exitCode != 0) {
    throw ProcessException(
      program,
      arguments,
      'tinyasr build failed',
      result.exitCode,
    );
  }
}
