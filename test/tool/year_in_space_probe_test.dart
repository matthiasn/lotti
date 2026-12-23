import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/year_in_space_probe.dart';

void main() {
  late Directory folder;
  late File log;
  setUp(() {
    folder = Directory.systemTemp.createTempSync('year_in_space_probe');
    log = File('${folder.path}/probe.log');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  testWidgets('names the step that stopped, now and on the next launch', (
    tester,
  ) async {
    // A native crash leaves a step that started and says nothing more.
    log.writeAsStringSync('resources: ok\nunlit: start\n');
    await tester.pumpWidget(YearInSpaceProbe(log: log));
    expect(
      find.textContaining('last run ended at: unlit: start'),
      findsOneWidget,
    );

    // The test engine has no Flutter GPU, so the first step says so and the
    // rest are not tried.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    final lines = log.readAsLinesSync();
    expect(lines.first, 'context: start');
    expect(lines[1], startsWith('context: Dart error, no crash: '));
    expect(lines.join('\n'), isNot(contains('resources')));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(YearInSpaceProbe(key: UniqueKey(), log: log));
    expect(
      find.textContaining('last run ended at: context: Dart error'),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('a world that does not load is not a step that passed', (
    tester,
  ) async {
    // The last launch stopped before it wrote anything.
    log.writeAsStringSync('');
    await tester.pumpWidget(
      YearInSpaceProbe(
        log: log,
        holdYear: const Duration(seconds: 2),
        steps: const [ProbeStep.year, ProbeStep.done],
      ),
    );
    expect(find.textContaining('nothing written'), findsOneWidget);

    // The view shows its fallback and only reports the error.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    // Gives the error handlers back, or a failed expectation would hang.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    final lines = log.readAsLinesSync();
    expect(lines.first, 'year: start');
    expect(lines[1], contains('No GPU backend'));
    expect(lines.last, startsWith('year: Dart error, no crash: '));
    expect(lines.join('\n'), isNot(contains('ok')));
  });
}
