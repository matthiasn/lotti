import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_task.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../widget_test_utils.dart';

const _ops = DayAgentCategory(id: 'c', name: 'Ops', colorHex: '5ED4B7');
DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);
final DateTime _now = _at(12);

TimeBlock _block(
  int from,
  int to, {
  String id = 'b',
  TimeBlockType type = TimeBlockType.manual,
}) => TimeBlock(
  id: id,
  title: 'Fix the feeder',
  start: _at(from),
  end: _at(to),
  type: type,
  state: TimeBlockState.committed,
  category: _ops,
  taskId: 'feeder',
);

Task _task({DateTime? due, bool private = false}) {
  final task = TestTaskFactory.create(
    id: 'feeder',
    title: 'Fix the feeder',
    categoryId: 'c',
    status: TaskStatus.inProgress(id: 's', createdAt: _at(8), utcOffset: 0),
  );
  return task.copyWith(
    meta: task.meta.copyWith(private: private),
    data: task.data.copyWith(due: due),
  );
}

void main() {
  tearDown(() => beamToNamedOverride = null);

  late AppLocalizations messages;

  Future<void> pump(
    WidgetTester tester, {
    Task? task,
    List<TimeBlock> blocks = const [],
    bool done = false,
    int minutesToday = 0,
    String? line,
    bool showsPrivate = false,
    DateTime? day,
    double textScale = 1,
  }) => withClock(Clock.fixed(_now), () async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: DayBriefingTaskItem(
            entry: (taskId: 'feeder', done: done, blocks: blocks),
            date: day ?? DateTime(2026, 6, 8),
            minutesToday: minutesToday,
            line: line,
          ),
        ),
        overrides: [
          dayBriefingTaskProvider.overrideWith(
            (ref, id) async => task ?? _task(),
          ),
          configFlagProvider.overrideWith(
            (ref, name) => Stream.value(showsPrivate),
          ),
        ],
        mediaQueryData: MediaQueryData(
          size: const Size(900, 900),
          textScaler: TextScaler.linear(textScale),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    messages = tester.element(find.byType(Scaffold)).messages;
  });

  testWidgets("is one row with its time, today's work and the planner's "
      'words; a tap opens the task and unfolds nothing', (tester) async {
    final opened = <String>[];
    beamToNamedOverride = opened.add;
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      blocks: [_block(14, 15)],
      minutesToday: 35,
      line: 'One screw is missing.',
    );
    List<String?> words() => [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        text.data ?? text.textSpan?.toPlainText(),
    ];
    final before = words();
    expect(
      before,
      containsAll([
        'Fix the feeder',
        '2:00 PM',
        '35m today',
        'One screw is missing.',
      ]),
    );
    expect(find.byIcon(LottiIcons.chevronRight), findsOneWidget);
    // It leads somewhere, so it is not said to be collapsed.
    expect(
      tester.getSemantics(find.text('Fix the feeder')),
      isSemantics(isButton: true, hasExpandedState: false),
    );

    await tester.tap(find.text('Fix the feeder'));
    await tester.pump();
    expect(opened, ['/tasks/feeder']);
    expect(words(), before);
    semantics.dispose();
  });

  testWidgets("on another day the time is that day's", (tester) async {
    await pump(tester, day: DateTime(2026, 6, 5), minutesToday: 35);
    expect(find.text('35m that day'), findsOneWidget);
  });

  for (final (due, words) in [
    (DateTime(2026, 6, 5), 'Overdue by 3 days'),
    (DateTime(2026, 6, 7), 'Due yesterday'),
    (DateTime(2026, 6, 8), 'Due today'),
    (DateTime(2026, 6, 9), null),
  ]) {
    testWidgets('due on ${due.day} June it says ${words ?? 'nothing'}, apart '
        'from the line', (tester) async {
      await pump(
        tester,
        task: _task(due: due),
        line: 'One screw is missing.',
      );
      expect(find.text('One screw is missing.'), findsOneWidget);
      expect(
        find.textContaining(RegExp('^(Due|Overdue)')),
        words == null ? findsNothing : findsOneWidget,
      );
      if (words != null) expect(find.text(words), findsOneWidget);
      // Without a time its priority stands there.
      expect(find.byType(TaskShowcasePriorityGlyph), findsOneWidget);
    });
  }

  testWidgets('only the task running now is marked so', (tester) async {
    for (final (blocks, done, now) in [
      ([_block(11, 13)], false, true),
      ([_block(11, 13)], true, false),
      ([_block(9, 10), _block(14, 15, id: 'ahead')], false, false),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, blocks: blocks, done: done);
      expect(
        find.text(messages.dailyOsNextAgendaNow),
        now ? findsOneWidget : findsNothing,
      );
    }
  });

  for (final (priority, shown) in [
    (TaskPriority.p0Urgent, 1),
    (TaskPriority.p1High, 1),
    (TaskPriority.p2Medium, 0),
  ]) {
    testWidgets('a planned task of $priority '
        '${shown == 1 ? 'shows' : 'leaves out'} its priority', (tester) async {
      final task = _task();
      await pump(
        tester,
        task: task.copyWith(data: task.data.copyWith(priority: priority)),
        blocks: [_block(14, 15)],
      );
      expect(find.byType(TaskShowcasePriorityGlyph), findsNWidgets(shown));
    });
  }

  testWidgets('the name shares its line with no fact, and the words stay whole '
      'at a large text size', (tester) async {
    const line =
        'Ask the harbour first, then tighten the one screw that is '
        'still missing before the penguins come back from their swim.';
    final task = _task(due: _at(0));
    tester.view
      ..physicalSize = const Size(402, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    double nameWidth() => tester
        .renderObject<RenderBox>(find.text('Fix the feeder'))
        .constraints
        .maxWidth;

    await pump(tester, blocks: [_block(14, 15)], textScale: 2);
    final alone = nameWidth();
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(
      tester,
      task: task.copyWith(
        data: task.data.copyWith(priority: TaskPriority.p0Urgent),
      ),
      blocks: [_block(14, 15)],
      minutesToday: 35,
      line: line,
      textScale: 2,
    );
    expect(nameWidth(), alone);
    // The planner's words on lines of their own, every one of them.
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(line), matching: find.byType(RichText)),
    );
    expect(words.didExceedMaxLines, isFalse);
    expect(words.maxLines, isNull);
    expect(
      tester.getTopLeft(find.textContaining('35m today')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text(line)).dy),
    );
    expect(find.textContaining('35m today · Due today'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a done task is struck, not due any more, and opens too', (
    tester,
  ) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    await pump(tester, done: true, task: _task(due: _at(0)));

    expect(
      tester.widget<Text>(find.text('Fix the feeder')).style?.decoration,
      TextDecoration.lineThrough,
    );
    expect(find.text('Due today'), findsNothing);
    await tester.tap(find.text('Fix the feeder'));
    expect(opened, '/tasks/feeder');
  });

  testWidgets('a private task shows only while private entries do', (
    tester,
  ) async {
    await pump(tester, task: _task(private: true));
    expect(find.text('Fix the feeder'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, task: _task(private: true), showsPrivate: true);
    expect(find.text('Fix the feeder'), findsOneWidget);
  });
}
