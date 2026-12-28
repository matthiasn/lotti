import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/utils/platform.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/fallbacks.dart';
import 'inbound_backlog_corpus.dart';
import 'inbound_backlog_rig.dart';

/// Opt-in, because it seeds thousands of rows and takes a minute:
///
/// ```sh
/// fvm flutter test --dart-define=LOTTI_BENCHMARK=1 test/features/sync/benchmark/
/// ```
///
/// Environment variables vary the scenario: `BACKLOG_COUNT`, `BACKLOG_RUNS`,
/// `BACKLOG_SHAPE` (`singles`, `bundles`) and `BACKLOG_LATENCY_MS` (what each
/// attachment download waits). `BACKLOG_PROFILE=1` adds a run per database that
/// counts and times every SQL statement.
final Map<String, String> _env = Platform.environment;
const bool _enabled = bool.hasEnvironment('LOTTI_BENCHMARK');
final int _runs = int.parse(_env['BACKLOG_RUNS'] ?? '7');
final int _count = int.parse(_env['BACKLOG_COUNT'] ?? '700');
final int _latencyMs = int.parse(_env['BACKLOG_LATENCY_MS'] ?? '0');
final String? _shape = _env['BACKLOG_SHAPE'];
final bool _profile = _env.containsKey('BACKLOG_PROFILE');

/// Count, total and longest microseconds of every statement, by its text.
class _StatementProfile extends QueryInterceptor {
  final byStatement = <String, (int, int, int)>{};

  Future<T> _measure<T>(String sql, Future<T> Function() run) async {
    final watch = Stopwatch()..start();
    try {
      return await run();
    } finally {
      final elapsed = watch.elapsedMicroseconds;
      final (count, micros, longest) = byStatement[sql] ?? (0, 0, 0);
      byStatement[sql] = (
        count + 1,
        micros + elapsed,
        max(longest, elapsed),
      );
    }
  }

  @override
  Future<void> commitTransaction(TransactionExecutor inner) =>
      _measure('COMMIT', inner.send);

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _measure(statement, () => executor.runSelect(statement, args));

  @override
  Future<int> runInsert(QueryExecutor executor, String s, List<Object?> a) =>
      _measure(s, () => executor.runInsert(s, a));

  @override
  Future<int> runUpdate(QueryExecutor executor, String s, List<Object?> a) =>
      _measure(s, () => executor.runUpdate(s, a));

  @override
  Future<int> runDelete(QueryExecutor executor, String s, List<Object?> a) =>
      _measure(s, () => executor.runDelete(s, a));

  @override
  Future<void> runCustom(QueryExecutor executor, String s, List<Object?> a) =>
      _measure(s, () => executor.runCustom(s, a));
}

void main() {
  late Directory root;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('inbound_backlog');
    getIt.registerSingleton<Directory>(root);
  });

  tearDown(() async {
    await getIt.reset();
    await root.delete(recursive: true);
  });

  /// Seeds [corpus] once; each run drains its own copy of the files.
  Future<Future<InboundBacklogRig> Function()> prepared(
    InboundBacklogCorpus corpus,
  ) async {
    final template = await Directory(p.join(root.path, 'template')).create();
    final seedRig = InboundBacklogRig.open(template);
    await corpus.seed(
      syncDb: seedRig.syncDb,
      journalDb: seedRig.journalDb,
      agentDb: seedRig.agentDb,
    );
    await seedRig.close();
    var copies = 0;
    return () async {
      final copy = await Directory(p.join(root.path, 'run${copies++}'))
          .create();
      for (final file in template.listSync().whereType<File>()) {
        await file.copy(p.join(copy.path, p.basename(file.path)));
      }
      return InboundBacklogRig.open(copy);
    };
  }

  group('inbound backlog benchmark', skip: !_enabled, () {
    setUp(() {
      // Test mode flushes every log line to disk and slows the drain.
      isTestEnv = false;
      addTearDown(() => isTestEnv = true);
    });

    for (final shape in BacklogShape.values) {
      if (_shape != null && _shape != shape.name) continue;
      test(
        '$_count messages as ${shape.name}, ${_latencyMs}ms per download',
        timeout: const Timeout(Duration(minutes: 15)),
        () async {
          final corpus = InboundBacklogCorpus(
            shape: shape,
            messageCount: _count,
          );
          final openCopy = await prepared(corpus);
          final walls = <int>[];
          for (var i = 0; i < _runs; i++) {
            final rig = await openCopy();
            final run = await rig.drain(
              corpus,
              downloadLatency: Duration(milliseconds: _latencyMs),
            );
            final digest = await rig.stateDigest();
            await rig.close();
            // The first run compiles the code it runs; it is reported cold.
            if (i > 0) walls.add(run.wall.elapsedMilliseconds);
            debugPrint(
              'BACKLOG ${shape.name} n=$_count latency=$_latencyMs '
              '${i == 0 ? 'cold' : 'run$i'} ${run.toJson()} '
              'state=${digest.substring(0, 12)}',
            );
          }
          walls.sort();
          debugPrint(
            'BACKLOG ${shape.name} n=$_count latency=$_latencyMs '
            'median=${walls[walls.length ~/ 2]} min=${walls.first} '
            'max=${walls.last}',
          );
        },
      );

      test(
        'statements of ${shape.name}',
        skip: !_profile,
        timeout: const Timeout(Duration(minutes: 15)),
        () async {
          final corpus = InboundBacklogCorpus(
            shape: shape,
            messageCount: _count,
          );
          final openCopy = await prepared(corpus);
          for (final name in ['warmup', 'sync', 'journal', 'agent']) {
            final rig = await openCopy();
            final profile = _StatementProfile();
            await rig.drain(
              corpus,
              instrument: switch (name) {
                'journal' => rig.journalDb,
                'agent' => rig.agentDb,
                _ => rig.syncDb,
              },
              interceptor: profile,
            );
            await rig.close();
            if (name == 'warmup') continue;
            final rows = profile.byStatement.entries.toList()
              ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
            debugPrint(
              'SQL ${shape.name} $name statements='
              '${rows.fold(0, (sum, r) => sum + r.value.$1)} '
              'ms=${rows.fold(0, (sum, r) => sum + r.value.$2) ~/ 1000}',
            );
            for (final row in rows.take(22)) {
              debugPrint(
                '  ${row.value.$1}x ${row.value.$2 ~/ 1000}ms '
                'max=${row.value.$3 ~/ 1000}ms '
                '${row.key.replaceAll(RegExp(r'\s+'), ' ')}',
              );
            }
          }
        },
      );
    }
  });
}
