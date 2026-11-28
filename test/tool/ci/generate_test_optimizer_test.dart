import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

import '../../../tool/ci/generate_test_optimizer.dart';

void main() {
  test(
    'routes annotated suites intact and bundles other tests in stable order',
    () async {
      final root = Directory.systemTemp.createTempSync('test_optimizer_');
      addTearDown(() => root.deleteSync(recursive: true));
      final testDirectory = Directory(path.join(root.path, 'test'))
        ..createSync();
      final nestedDirectory = Directory(path.join(testDirectory.path, 'nested'))
        ..createSync();

      File(path.join(testDirectory.path, 'zeta_test.dart')).writeAsStringSync(
        'void main() {}',
      );
      File(
        path.join(nestedDirectory.path, 'alpha_test.dart'),
      ).writeAsStringSync(
        'void main() {}',
      );
      File(
        path.join(testDirectory.path, 'skipped_test.dart'),
      ).writeAsStringSync(
        "@Tags(['skip_very_good_optimization'])\nlibrary;\nvoid main() {}",
      );
      File(
        path.join(testDirectory.path, 'tag_fixture_test.dart'),
      ).writeAsStringSync(
        'void main() {\n'
        '  const fixture = "@Tags([\'skip_very_good_optimization\'])";\n'
        '}',
      );
      File(path.join(testDirectory.path, 'helper.dart')).writeAsStringSync(
        'void helper() {}',
      );

      for (final annotation in [
        'Timeout(Duration(seconds: 7))',
        "Tags(['performance'])",
        "TestOn('linux')",
        "Skip('manual')",
        'Retry(2)',
        "OnPlatform({'windows': Skip('unsupported')})",
      ]) {
        final name = annotation.split('(').first.toLowerCase();
        File(
          path.join(testDirectory.path, '${name}_test.dart'),
        ).writeAsStringSync(
          '@$annotation\nlibrary;\nvoid main() {}',
        );
      }

      final output = await generateTestOptimizer(packageRoot: root.path);
      final firstContents = await output.readAsString();
      await generateTestOptimizer(packageRoot: root.path);
      final secondContents = await output.readAsString();

      expect(secondContents, firstContents);
      final targets =
          jsonDecode(
                await File(
                  path.join(root.path, testTargetsRelativePath),
                ).readAsString(),
              )
              as List<dynamic>;
      expect(targets, [
        'test/.test_optimizer.dart',
        'test/onplatform_test.dart',
        'test/retry_test.dart',
        'test/skip_test.dart',
        'test/skipped_test.dart',
        'test/tags_test.dart',
        'test/teston_test.dart',
        'test/timeout_test.dart',
      ]);
      for (final target in targets.skip(1)) {
        expect(firstContents, isNot(contains(path.basename(target as String))));
      }
      expect(firstContents, isNot(contains('skipped_test.dart')));
      expect(firstContents, contains('tag_fixture_test.dart'));
      expect(firstContents, isNot(contains('helper.dart')));
      expect(
        firstContents.indexOf("import 'nested/alpha_test.dart'"),
        lessThan(firstContents.indexOf("import 'tag_fixture_test.dart'")),
      );
      expect(
        firstContents.indexOf("import 'tag_fixture_test.dart'"),
        lessThan(firstContents.indexOf("import 'zeta_test.dart'")),
      );
      expect(
        firstContents,
        contains(
          "group('nested/alpha_test.dart', () { _test0.main(); });",
        ),
      );
      expect(
        firstContents,
        contains('class _TestOptimizationAwareGoldenFileComparator'),
      );
    },
  );

  test('excludes only suites with inherited matching literal tags', () async {
    final root = Directory.systemTemp.createTempSync('test_optimizer_');
    addTearDown(() => root.deleteSync(recursive: true));
    final directory = Directory(path.join(root.path, 'test'))..createSync();
    final fixtures = {
      'excluded': "@test.Tags(['eval-live'])\nlibrary;",
      'excluded_set': "@Tags({'eval-live'})\nlibrary;",
      'unknown': '@Tags(suiteTags)\nlibrary;',
      'conditional': "@Tags([if (enabled) 'eval-live'])\nlibrary;",
      'other': "@Tags(['other'])\nlibrary;",
      'mixed': '@Timeout(Duration(minutes: 2))\nlibrary;',
      'bare': 'library;',
      'fixture': "const fixture = \"@Tags(['eval-live']) library;\";",
      'plain': '',
    };
    for (final entry in fixtures.entries) {
      File(
        path.join(directory.path, '${entry.key}_test.dart'),
      ).writeAsStringSync('${entry.value}\nvoid main() {}');
    }
    final output = await generateTestOptimizer(
      packageRoot: root.path,
      excludedSuiteTags: {'eval-live'},
    );
    final contents = await output.readAsString();
    expect(contents, isNot(contains('excluded_test.dart')));
    expect(contents, isNot(contains('excluded_set_test.dart')));
    for (final name in ['bare', 'fixture', 'plain']) {
      expect(contents, contains("import '${name}_test.dart'"));
    }
    expect(
      jsonDecode(
        File(path.join(root.path, testTargetsRelativePath)).readAsStringSync(),
      ),
      [
        'test/.test_optimizer.dart',
        'test/conditional_test.dart',
        'test/mixed_test.dart',
        'test/other_test.dart',
        'test/unknown_test.dart',
      ],
    );
  });

  test(
    'a tag selection compiles only suites that can declare a test with the '
    'tag, following relative imports, exports and parts under test/',
    () async {
      final root = Directory.systemTemp.createTempSync('test_optimizer_');
      addTearDown(() => root.deleteSync(recursive: true));
      final test = Directory(path.join(root.path, 'test'))..createSync();
      final lib = Directory(path.join(root.path, 'lib'))..createSync();
      void write(Directory directory, String name, String contents) {
        final file = File(path.join(directory.path, name));
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(contents);
      }

      const property = "test('p', () {}, tags: 'glados');";
      write(test, 'direct_test.dart', 'void main() { $property }');
      write(test, 'support/bench.dart', 'void bench() { $property }');
      write(
        test,
        'imports_test.dart',
        "import 'support/bench.dart';\nvoid main() {}",
      );
      write(test, 'helper.dart', "export 'support/bench.dart';");
      write(
        test,
        'transitive_test.dart',
        'import "helper.dart";\nvoid main() {}',
      );
      write(
        test,
        'parts_test.dart',
        "part 'parts_cases.dart';\nvoid main() {}",
      );
      write(
        test,
        'parts_cases.dart',
        "part of 'parts_test.dart';\nvoid c() { $property }",
      );
      // A cycle with a mention behind it: neither side may hide the other.
      write(test, 'cycle_a.dart', "import 'cycle_b.dart';");
      write(
        test,
        'cycle_b.dart',
        "import 'cycle_a.dart';\nimport 'support/bench.dart';",
      );
      write(test, 'cycle_test.dart', "import 'cycle_a.dart';\nvoid main() {}");
      write(
        test,
        'standalone_test.dart',
        '@Timeout(Duration(minutes: 2))\nlibrary;\nvoid main() { $property }',
      );
      // Not followed: a package import, and a relative path out of test/.
      write(lib, 'stub.dart', 'const glados = 1;');
      write(
        test,
        'outside_test.dart',
        "import '../lib/stub.dart';\nvoid main() {}",
      );
      write(test, 'plain_test.dart', "void main() { test('t', () {}); }");

      final output = await generateTestOptimizer(
        packageRoot: root.path,
        includedSuiteTags: {'glados'},
      );

      final bundled = RegExp("^import '(.+)' as", multiLine: true)
          .allMatches(output.readAsStringSync())
          .map((match) => match.group(1))
          .toList();
      expect(bundled, [
        'cycle_test.dart',
        'direct_test.dart',
        'imports_test.dart',
        'parts_test.dart',
        'transitive_test.dart',
      ]);
      expect(
        jsonDecode(
          File(
            path.join(root.path, testTargetsRelativePath),
          ).readAsStringSync(),
        ),
        ['test/.test_optimizer.dart', 'test/standalone_test.dart'],
      );

      // Without a tag selection every suite is compiled, as before.
      final all = await generateTestOptimizer(packageRoot: root.path);
      expect(all.readAsStringSync(), contains("import 'plain_test.dart'"));
      expect(all.readAsStringSync(), contains("import 'outside_test.dart'"));
    },
  );

  test(
    'partitions every suite exactly once before rendering imports',
    () async {
      final root = Directory.systemTemp.createTempSync('test_shards_');
      addTearDown(() => root.deleteSync(recursive: true));
      final directory = Directory(path.join(root.path, 'test'))..createSync();
      final names = <String>[];
      for (var i = 0; i < 12; i++) {
        final name = 'suite_${i}_test.dart';
        names.add(name);
        File(path.join(directory.path, name)).writeAsStringSync(
          '${i.isEven ? "@Timeout(Duration(minutes: 2))\nlibrary;" : ""}\n'
          '// ${'x' * (100 + i * 30)}\nvoid main() {}',
        );
      }
      final seen = <String>[];
      final rendered = <String>[];
      for (var shard = 0; shard < 3; shard++) {
        final output = await generateTestOptimizer(
          packageRoot: root.path,
          totalShards: 3,
          shardIndex: shard,
        );
        final bundle = output.readAsStringSync();
        final targets =
            (jsonDecode(
                      File(
                        path.join(root.path, testTargetsRelativePath),
                      ).readAsStringSync(),
                    )
                    as List<dynamic>)
                .cast<String>();
        final assigned = names
            .where(
              (name) =>
                  bundle.contains("import '$name'") ||
                  targets.contains('test/$name'),
            )
            .toList();
        expect(assigned, isNotEmpty);
        expect(assigned.length, lessThan(names.length));
        for (final name in assigned) {
          final annotated = int.parse(name.split('_')[1]).isEven;
          expect(targets.contains('test/$name'), annotated);
          expect(bundle.contains("import '$name'"), !annotated);
        }
        seen.addAll(assigned);
        rendered.add(bundle);
      }
      expect(seen, unorderedEquals(names));
      final again = await generateTestOptimizer(
        packageRoot: root.path,
        totalShards: 3,
        shardIndex: 1,
      );
      expect(again.readAsStringSync(), rendered[1]);
    },
  );

  test(
    "splits a shard's bundled suites over bundles, each suite exactly once, "
    'and removes bundles a larger split left behind',
    () async {
      final root = Directory.systemTemp.createTempSync('test_bundles_');
      addTearDown(() => root.deleteSync(recursive: true));
      final directory = Directory(path.join(root.path, 'test'))..createSync();
      final names = [
        for (var i = 0; i < 7; i++) 'suite_${i}_test.dart',
      ];
      for (final (i, name) in names.indexed) {
        File(path.join(directory.path, name)).writeAsStringSync(
          '// ${'x' * (50 + i * 40)}\nvoid main() {}',
        );
      }
      File(path.join(directory.path, 'annotated_test.dart')).writeAsStringSync(
        '@Timeout(Duration(minutes: 2))\nlibrary;\nvoid main() {}',
      );

      List<String> targets() =>
          (jsonDecode(
                    File(
                      path.join(root.path, testTargetsRelativePath),
                    ).readAsStringSync(),
                  )
                  as List<dynamic>)
              .cast<String>();
      List<String> imports(String target) =>
          RegExp("^import '(.+)' as", multiLine: true)
              .allMatches(
                File(path.join(root.path, target)).readAsStringSync(),
              )
              .map((match) => match.group(1)!)
              .toList();

      await generateTestOptimizer(packageRoot: root.path, bundleCount: 3);
      expect(targets(), [
        'test/.test_optimizer.dart',
        'test/.test_optimizer_1.dart',
        'test/.test_optimizer_2.dart',
        'test/annotated_test.dart',
      ]);
      final split = [for (final t in targets().take(3)) imports(t)];
      expect(split.expand((bundle) => bundle), unorderedEquals(names));
      for (final bundle in split) {
        expect(bundle, isNotEmpty);
        expect(bundle, orderedEquals([...bundle]..sort()));
      }

      await generateTestOptimizer(packageRoot: root.path);
      expect(targets(), [
        'test/.test_optimizer.dart',
        'test/annotated_test.dart',
      ]);
      expect(imports('test/.test_optimizer.dart'), unorderedEquals(names));
      expect(
        File(path.join(directory.path, '.test_optimizer_1.dart')).existsSync(),
        isFalse,
      );
    },
  );

  test('a bundle with nothing to hold is not written', () async {
    final root = Directory.systemTemp.createTempSync('test_bundles_');
    addTearDown(() => root.deleteSync(recursive: true));
    final directory = Directory(path.join(root.path, 'test'))..createSync();
    File(path.join(directory.path, 'only_test.dart')).writeAsStringSync(
      'void main() {}',
    );

    await generateTestOptimizer(packageRoot: root.path, bundleCount: 4);

    expect(
      jsonDecode(
        File(path.join(root.path, testTargetsRelativePath)).readAsStringSync(),
      ),
      ['test/.test_optimizer.dart'],
    );
  });

  test('rejects a bundle count below one', () async {
    await expectLater(
      generateTestOptimizer(packageRoot: '.', bundleCount: 0),
      throwsArgumentError,
    );
  });

  for (final (total, index) in [(0, 0), (2, -1), (2, 2)]) {
    test('rejects invalid shard $index of $total', () async {
      await expectLater(
        generateTestOptimizer(
          packageRoot: '.',
          totalShards: total,
          shardIndex: index,
        ),
        throwsArgumentError,
      );
    });
  }

  test('fails clearly when the package has no test directory', () async {
    final root = Directory.systemTemp.createTempSync('test_optimizer_');
    addTearDown(() => root.deleteSync(recursive: true));

    await expectLater(
      generateTestOptimizer(packageRoot: root.path),
      throwsA(
        isA<FileSystemException>().having(
          (error) => error.message,
          'message',
          'Test directory does not exist',
        ),
      ),
    );
  });
}
