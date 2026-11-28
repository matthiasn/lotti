import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

import 'generate_test_optimizer.dart';

/// Executes selected suites once and propagates the test process status.
Future<int> runTestSuites(
  List<String> arguments, {
  required String packageRoot,
  required String flutterExecutable,
}) async {
  final selection = _shardArguments(arguments);
  stdout.writeln('Preparing test targets...');
  final preparation = Stopwatch()..start();
  await generateTestOptimizer(
    packageRoot: packageRoot,
    excludedSuiteTags: _suiteTags(arguments, '--exclude-tags'),
    includedSuiteTags: _suiteTags(arguments, '--tags'),
    totalShards: selection.total,
    shardIndex: selection.index,
    bundleCount: selection.bundles,
  );
  final targets =
      (jsonDecode(
                await File(
                  path.join(packageRoot, testTargetsRelativePath),
                ).readAsString(),
              )
              as List<dynamic>)
          .cast<String>();
  preparation.stop();
  stdout.writeln(
    'Prepared ${targets.length} test targets in '
    '${preparation.elapsedMilliseconds} ms; starting Flutter.',
  );
  final process = await Process.start(
    flutterExecutable,
    ['test', ...selection.remaining, ...targets],
    workingDirectory: packageRoot,
    mode: ProcessStartMode.inheritStdio,
  );
  return process.exitCode;
}

// Consume the shard flags here: forwarding them would shard the already
// partitioned files a second time and silently omit tests. `--bundles` is the
// runner's own: Flutter does not know it.
({int total, int index, int bundles, List<String> remaining}) _shardArguments(
  List<String> arguments,
) {
  final remaining = <String>[];
  final values = <String, int>{};
  for (var i = 0; i < arguments.length; i++) {
    final argument = arguments[i];
    if (argument == '--') {
      remaining.addAll(arguments.skip(i));
      break;
    }
    final name = argument.split('=').first;
    if (name != '--total-shards' &&
        name != '--shard-index' &&
        name != '--bundles') {
      remaining.add(argument);
      continue;
    }
    final raw = argument.contains('=')
        ? argument.substring(name.length + 1)
        : i + 1 < arguments.length
        ? arguments[++i]
        : '';
    final value = int.tryParse(raw);
    if (value == null || values.containsKey(name)) {
      throw ArgumentError('Invalid or repeated $name: $raw');
    }
    values[name] = value;
  }
  if (values.containsKey('--total-shards') !=
      values.containsKey('--shard-index')) {
    throw ArgumentError('Specify both --total-shards and --shard-index');
  }
  return (
    total: values['--total-shards'] ?? 1,
    index: values['--shard-index'] ?? 0,
    bundles: values['--bundles'] ?? 1,
    remaining: remaining,
  );
}

// Positive disjunctions are safe to apply before discovering child-test tags.
// Excluded: adding tags cannot make them false. Included: a suite with no
// mention of any of them cannot hold a matching test — and when --tags is
// given twice Flutter requires both, which a suite mentioning neither cannot
// meet either. Leave every other expression to Flutter.
Set<String> _suiteTags(List<String> arguments, String flag) {
  final expressions = <String>[];
  for (var index = 0; index < arguments.length; index++) {
    final argument = arguments[index];
    if (argument == '--') break;
    if (argument.startsWith('$flag=')) {
      expressions.add(argument.substring(flag.length + 1));
    } else if (argument == flag && index + 1 < arguments.length) {
      expressions.add(arguments[++index]);
    }
  }
  final disjunction = RegExp(
    r'^[a-zA-Z_][a-zA-Z0-9_-]*(\s*\|\|\s*[a-zA-Z_][a-zA-Z0-9_-]*)*$',
  );
  return {
    for (final expression in expressions)
      if (disjunction.hasMatch(expression.trim()))
        ...expression.split('||').map((tag) => tag.trim()),
  };
}

/// Runs with the Flutter SDK containing the Dart executable that launched us.
Future<void> main(List<String> arguments) async {
  final flutterBin = File(
    Platform.resolvedExecutable,
  ).parent.parent.parent.parent;
  exitCode = await runTestSuites(
    arguments,
    packageRoot: Directory.current.path,
    flutterExecutable: path.join(
      flutterBin.path,
      Platform.isWindows ? 'flutter.bat' : 'flutter',
    ),
  );
}
