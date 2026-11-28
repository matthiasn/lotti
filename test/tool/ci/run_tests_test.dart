import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

import '../../../tool/ci/run_tests.dart';

void main() {
  for (final arguments in [
    ['--total-shards=2'],
    ['--shard-index=0'],
    ['--total-shards'],
    ['--total-shards=abc', '--shard-index=0'],
    ['--total-shards=2', '--total-shards=2', '--shard-index=0'],
    ['--total-shards=2', '--shard-index=2'],
  ]) {
    test(
      'rejects invalid sharding $arguments before launching Flutter',
      () async {
        await expectLater(
          runTestSuites(
            arguments,
            packageRoot: '/missing',
            flutterExecutable: '/missing',
          ),
          throwsArgumentError,
        );
      },
    );
  }
  const both = ['test/mixed_test.dart', 'test/tagged_test.dart'];
  const mixed = ['test/mixed_test.dart'];
  for (final (arguments, standalone, status) in [
    (['--exclude-tags', 'glados || performance', '--no-pub'], mixed, 0),
    (['--exclude-tags= performance || eval-live '], mixed, 17),
    (['--exclude-tags', 'glados', '--exclude-tags=performance'], mixed, 0),
    // A selected tag compiles only suites that mention it.
    (['--tags', 'performance'], ['test/tagged_test.dart'], 0),
    (['--tags=glados'], mixed, 0),
    (['--tags', 'glados || performance'], both, 0),
    // Flutter requires every --tags given: a suite mentioning one may match.
    (['--tags', 'glados', '--tags', 'performance'], both, 0),
    // Only a disjunction of names is applied; the rest is left to Flutter.
    (['--tags', 'glados && performance'], both, 0),
    (['--total-shards=1', '--shard-index=0'], both, 0),
    (['--total-shards', '1', '--shard-index', '0'], both, 0),
    // The runner's own flag: consumed, never forwarded to Flutter.
    (['--bundles=2'], both, 0),
    (['--bundles', '2'], both, 0),
    (['--exclude-tags', 'performance && slow'], both, 0),
    (['--exclude-tags', '!slow'], both, 0),
    (['--exclude-tags', '(performance || slow)'], both, 0),
    (['--exclude-tags'], both, 17),
    (['--', '--exclude-tags=performance'], both, 17),
  ]) {
    test(
      'selects suites for $arguments and preserves exit status $status',
      () async {
        final root = await Directory.systemTemp.createTemp('test_runner_');
        addTearDown(() => root.delete(recursive: true));
        await Directory(path.join(root.path, 'test')).create();
        await File(
          path.join(root.path, 'test/plain_test.dart'),
        ).writeAsString('void main() {}');
        await File(path.join(root.path, 'test/tagged_test.dart')).writeAsString(
          "@Tags(['performance'])\nlibrary;\nvoid main() {}",
        );
        await File(path.join(root.path, 'test/mixed_test.dart')).writeAsString(
          '@Timeout(Duration(minutes: 2))\nlibrary;\n'
          "void main() { test('property', () {}, tags: 'glados'); }",
        );
        // A process double records argv and its working directory; no Flutter
        // suite is launched recursively from this test.
        final executable = File(path.join(root.path, 'flutter'));
        await executable.writeAsString('''
#!/bin/sh
printf '%s\\n' "\$@" > arguments.txt
pwd > working_directory.txt
exit $status
''');
        final permissions = await Process.run('chmod', ['+x', executable.path]);
        expect(permissions.exitCode, 0);
        final result = await runTestSuites(
          arguments,
          packageRoot: root.path,
          flutterExecutable: executable.path,
        );
        expect(result, status);
        expect(
          await File(path.join(root.path, 'arguments.txt')).readAsLines(),
          [
            'test',
            if (!arguments.first.startsWith('--total-shards') &&
                !arguments.first.startsWith('--bundles'))
              ...arguments,
            'test/.test_optimizer.dart',
            ...standalone,
          ],
        );
        expect(
          (await File(
            path.join(root.path, 'working_directory.txt'),
          ).readAsString()).trim(),
          root.resolveSymbolicLinksSync(),
        );
      },
      skip: Platform.isWindows ? 'Process double uses a POSIX shell' : false,
    );
  }
}
