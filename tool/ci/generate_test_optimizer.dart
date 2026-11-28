import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:path/path.dart' as path;

const _outputRelativePath = 'test/.test_optimizer.dart';
const testTargetsRelativePath = 'test/.test_targets.json';

/// Generates stable bundles containing only the selected shard’s test files.
///
/// The shard's bundled suites are split over [bundleCount] bundles, balanced
/// by source size like the shards, so `flutter test --concurrency` can run them
/// side by side. The first bundle keeps its old name; the returned file is it.
///
/// With [includedSuiteTags] (a run selecting tests by tag), a suite is left out
/// when neither it nor any file it reaches through relative imports, exports
/// and parts under `test/` mentions one of those tags: such a suite cannot
/// declare a test with the tag, so compiling it would only slow the run.
Future<File> generateTestOptimizer({
  required String packageRoot,
  Set<String> excludedSuiteTags = const {},
  Set<String> includedSuiteTags = const {},
  int totalShards = 1,
  int shardIndex = 0,
  int bundleCount = 1,
}) async {
  if (totalShards < 1 || shardIndex < 0 || shardIndex >= totalShards) {
    throw ArgumentError('Invalid shard $shardIndex of $totalShards');
  }
  if (bundleCount < 1) throw ArgumentError('Invalid bundle count $bundleCount');
  final testDirectory = Directory(path.join(packageRoot, 'test'));
  if (!testDirectory.existsSync()) {
    throw FileSystemException(
      'Test directory does not exist',
      testDirectory.path,
    );
  }

  final testPaths = <String>[];
  final standalonePaths = <String>[];
  final sizes = <String, int>{};
  final mentions = _TagMentions(testDirectory.path, includedSuiteTags);
  for (final entity in testDirectory.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('_test.dart')) continue;
    final contents = await entity.readAsString();
    // Library metadata belongs to a suite, not the imported main() function.
    // Keep annotated suites intact so the test runner interprets their tags,
    // timeouts, platform selectors, skips and retries without losing context.
    final libraries = parseString(
      content: contents,
    ).unit.directives.whereType<LibraryDirective>();
    if (libraries.any(
      (directive) => _isExcluded(directive, excludedSuiteTags),
    )) {
      continue;
    }
    if (includedSuiteTags.isNotEmpty && !mentions.reach(entity.path)) {
      continue;
    }
    final relative = path
        .relative(entity.path, from: packageRoot)
        .replaceAll(r'\', '/');
    sizes[relative] = contents.length;
    if (libraries.any((directive) => directive.metadata.isNotEmpty)) {
      standalonePaths.add(relative);
      continue;
    }
    testPaths.add(
      path
          .relative(entity.path, from: testDirectory.path)
          .replaceAll(r'\', '/'),
    );
  }
  // Greedily balance source size before compilation. Path tie-breaks keep the
  // assignment reproducible without a timing artifact or machine-local state.
  final candidates = sizes.keys.toList()
    ..sort((a, b) {
      final bySize = sizes[b]!.compareTo(sizes[a]!);
      return bySize == 0 ? a.compareTo(b) : bySize;
    });
  final loads = List<int>.filled(totalShards, 0);
  final selected = <String>{};
  for (final candidate in candidates) {
    var shard = 0;
    for (var index = 1; index < totalShards; index++) {
      if (loads[index] < loads[shard]) shard = index;
    }
    loads[shard] += sizes[candidate]!;
    if (shard == shardIndex) selected.add(candidate);
  }
  testPaths.removeWhere((file) => !selected.contains('test/$file'));
  standalonePaths
    ..removeWhere((file) => !selected.contains(file))
    ..sort();

  // The same greedy split again, over this shard's bundled suites.
  final bundled = testPaths.toSet();
  final bundles = List.generate(bundleCount, (_) => <String>[]);
  final bundleLoads = List<int>.filled(bundleCount, 0);
  for (final candidate in candidates) {
    final relative = candidate.substring('test/'.length);
    if (!bundled.contains(relative)) continue;
    var bundle = 0;
    for (var index = 1; index < bundleCount; index++) {
      if (bundleLoads[index] < bundleLoads[bundle]) bundle = index;
    }
    bundleLoads[bundle] += sizes[candidate]!;
    bundles[bundle].add(relative);
  }

  // Bundles a run with more of them left behind would be stale; remove them.
  for (final entity in testDirectory.listSync()) {
    if (entity is File &&
        RegExp(r'\.test_optimizer_\d+\.dart$').hasMatch(entity.path)) {
      entity.deleteSync();
    }
  }
  final bundlePaths = <String>[];
  for (var index = 0; index < bundleCount; index++) {
    if (index > 0 && bundles[index].isEmpty) continue;
    final relative = index == 0
        ? _outputRelativePath
        : 'test/.test_optimizer_$index.dart';
    await File(
      path.join(packageRoot, relative),
    ).writeAsString(_renderBundle(bundles[index]..sort()));
    bundlePaths.add(relative);
  }
  await File(path.join(packageRoot, testTargetsRelativePath)).writeAsString(
    jsonEncode([...bundlePaths, ...standalonePaths]),
  );
  return File(path.join(packageRoot, _outputRelativePath));
}

/// Which files under the test directory contain one of the tags as text, or
/// reach such a file through relative imports, exports and parts.
///
/// Text, not a parsed tag: a mention in a comment keeps a suite in, which costs
/// a compilation but never a test. Only files under the test directory are
/// read, so a package import, or a path out of it into `lib/` — which declares
/// no tests — leads nowhere. Every file is read once, and the answer is the
/// set of files that reach a mention, walked backwards from the mentions so a
/// cycle cannot hide one.
class _TagMentions {
  _TagMentions(String testRoot, Set<String> tags) {
    if (tags.isEmpty) return;
    final importers = <String, Set<String>>{};
    final pending = <String>[];
    for (final entity in Directory(testRoot).listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final file = path.normalize(entity.path);
      final contents = entity.readAsStringSync();
      if (tags.any(contents.contains)) pending.add(file);
      for (final match in _directive.allMatches(contents)) {
        final target = path.normalize(
          path.join(path.dirname(file), match.group(2)),
        );
        importers.putIfAbsent(target, () => <String>{}).add(file);
      }
    }
    while (pending.isNotEmpty) {
      final file = pending.removeLast();
      if (!_reaching.add(file)) continue;
      pending.addAll(importers[file] ?? const <String>{});
    }
  }

  static final _directive = RegExp(
    r'''^\s*(?:import|export|part)\s+(['"])(.+?)\1''',
    multiLine: true,
  );

  final _reaching = <String>{};

  bool reach(String file) => _reaching.contains(path.normalize(file));
}

// Only inherited literal tags can prove that every test is excluded. Unknown
// constants and per-test tags stay with Flutter's own discovery/filtering.
bool _isExcluded(LibraryDirective library, Set<String> excludedTags) {
  for (final annotation in library.metadata) {
    if (annotation.name.name.split('.').last != 'Tags') continue;
    final arguments = annotation.arguments?.arguments;
    if (arguments == null || arguments.length != 1) continue;
    final elements = switch (arguments.single) {
      ListLiteral(:final elements) => elements,
      SetOrMapLiteral(:final elements) => elements,
      _ => const <CollectionElement>[],
    };
    if (elements.whereType<StringLiteral>().any(
      (tag) => excludedTags.contains(tag.stringValue),
    )) {
      return true;
    }
  }
  return false;
}

String _renderBundle(List<String> testPaths) {
  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// Generated by tool/ci/generate_test_optimizer.dart.')
    ..writeln()
    ..writeln("import 'dart:io';")
    ..writeln("import 'dart:typed_data';")
    ..writeln()
    ..writeln("import 'package:flutter_test/flutter_test.dart';")
    ..writeln();

  for (var index = 0; index < testPaths.length; index++) {
    buffer.writeln("import '${testPaths[index]}' as _test$index;");
  }

  buffer
    ..writeln()
    ..writeln('void main() {')
    ..write(
      '  goldenFileComparator = _TestOptimizationAwareGoldenFileComparator(',
    )
    ..writeln('goldenFileComparator as LocalFileComparator);');
  for (var index = 0; index < testPaths.length; index++) {
    buffer.writeln(
      "  group('${testPaths[index]}', () { _test$index.main(); });",
    );
  }
  buffer
    ..writeln('}')
    ..writeln()
    ..writeln(
      'class _TestOptimizationAwareGoldenFileComparator '
      'extends GoldenFileComparator {',
    )
    ..write('  _TestOptimizationAwareGoldenFileComparator(')
    ..writeln(
      'this.previousGoldenFileComparator) : goldenFilePaths = '
      '_goldenFilePaths;',
    )
    ..writeln()
    ..writeln('  final List<String> goldenFilePaths;')
    ..writeln(
      '  final LocalFileComparator previousGoldenFileComparator;',
    )
    ..writeln()
    ..writeln(
      '  static List<String> get _goldenFilePaths => Directory.fromUri(',
    )
    ..writeln('    (goldenFileComparator as LocalFileComparator).basedir,')
    ..writeln('  )')
    ..writeln('      .listSync(recursive: true, followLinks: true)')
    ..writeln('      .whereType<File>()')
    ..writeln('      .map((file) => file.path)')
    ..writeln("      .where((filePath) => filePath.endsWith('.png'))")
    ..writeln('      .toList();')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  Future<bool> compare(Uint8List imageBytes, Uri golden) =>')
    ..writeln(
      '      previousGoldenFileComparator.compare(imageBytes, golden);',
    )
    ..writeln()
    ..writeln('  @override')
    ..writeln('  Uri getTestUri(Uri key, int? version) {')
    ..writeln('    final keyString = key.toFilePath();')
    ..writeln('    return Uri.parse(')
    ..writeln('      goldenFilePaths.singleWhere(')
    ..writeln('        (goldenPath) => goldenPath.endsWith(keyString),')
    ..writeln('      ),')
    ..writeln('    );')
    ..writeln('  }')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  Future<void> update(Uri golden, Uint8List imageBytes) =>')
    ..writeln(
      '      previousGoldenFileComparator.update(golden, imageBytes);',
    )
    ..writeln('}');
  return buffer.toString();
}

Future<void> main() async {
  await generateTestOptimizer(packageRoot: Directory.current.path);
}
