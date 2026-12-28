import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_task_status_glyph.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/linked_task_row.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_helper.dart';

void main() {
  late MockNavService mockNavService;

  setUp(() {
    mockNavService = MockNavService();
    getIt.registerSingleton<NavService>(mockNavService);
  });

  tearDown(() async {
    await getIt.reset();
  });

  LinkedTaskRowData buildRowData({
    String? oneLiner,
    String title = 'Other Task',
    TaskStatus? status,
  }) => LinkedTaskRowData(
    task: TestTaskFactory.create(
      id: 'other-task',
      title: title,
      status: status,
    ),
    oneLiner: oneLiner,
  );

  group('LinkedTaskRow', () {
    testWidgets(
      'renders one template — status glyph and title — with no caption and no '
      'control of its own (the section header states the relationship)',
      (tester) async {
        await tester.pumpWidget(
          WidgetTestBench(
            child: LinkedTaskRow(
              data: buildRowData(),
            ),
          ),
        );

        expect(find.text('Other Task'), findsOneWidget);
        expect(find.byType(StatusGlyph), findsOneWidget);
        expect(find.byType(Icon), findsNothing);
        expect(find.byType(IconButton), findsNothing);
      },
    );

    testWidgets(
      'shows the whole title, and the AI one-liner in violet on up to three '
      'lines',
      (tester) async {
        const title =
            'Show AI one-liner summaries in linked task rows and task list cards';
        const oneLiner =
            'PR #3866 merged — AI task taglines now preserve all of the context '
            'needed to understand this linked task, and the ones after it, and '
            'the ones after those, and every other task that anyone could ever '
            'think of linking to it from a phone';
        await tester.pumpWidget(
          WidgetTestBench(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 390,
                child: LinkedTaskRow(
                  data: buildRowData(title: title, oneLiner: oneLiner),
                ),
              ),
            ),
          ),
        );

        final tokens = tester.element(find.byType(LinkedTaskRow)).designTokens;
        expect(tester.widget<Text>(find.text(title)).maxLines, isNull);
        final summary = tester.widget<Text>(find.text(oneLiner));
        final style = summary.style!;
        expect(
          tester.getSize(find.text(oneLiner)).height,
          moreOrLessEquals(3 * style.fontSize! * style.height!, epsilon: 1),
        );
        expect(summary.overflow, TextOverflow.ellipsis);
        expect(style.color, tokens.colors.aiCard.accent);
        // A screen reader hears all of it, and the status.
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape('$title, $oneLiner, Open')),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('tapping the row navigates to the other task', (
      tester,
    ) async {
      await tester.pumpWidget(
        WidgetTestBench(
          // Desktop sizing routes navigation through NavService instead of
          // pushing TaskDetailsPage onto the navigator.
          mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
          child: LinkedTaskRow(
            data: buildRowData(),
          ),
        ),
      );

      await tester.tap(find.text('Other Task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      verify(
        () => mockNavService.pushDesktopTaskDetail('other-task'),
      ).called(1);
    });

    testWidgets('is at least a 48pt target', (tester) async {
      await tester.pumpWidget(
        WidgetTestBench(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 900,
              child: LinkedTaskRow(data: buildRowData(oneLiner: 'Halfway')),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(LinkedTaskRow)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });

  group('LinkedTaskRow status affordance', () {
    testWidgets(
      'the status remains available from the icon tooltip without taking '
      'inline space at narrow or wide widths',
      (tester) async {
        for (final width in [390.0, 720.0]) {
          await tester.pumpWidget(
            WidgetTestBench(
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: LinkedTaskRow(
                    data: buildRowData(),
                  ),
                ),
              ),
            ),
          );

          expect(find.text('Open'), findsNothing, reason: 'width=$width');
          expect(
            find.byWidgetPredicate(
              (widget) => widget is Tooltip && widget.message == 'Open',
            ),
            findsOneWidget,
            reason: 'width=$width',
          );
        }
      },
    );
  });

  group('StatusGlyph', () {
    testWidgets("is the task list's own mark for the status", (tester) async {
      final status = TaskStatus.done(
        id: 's-done',
        createdAt: DateTime(2024),
        utcOffset: 0,
      );

      await tester.pumpWidget(
        WidgetTestBench(child: StatusGlyph(status: status)),
      );

      expect(
        tester
            .widget<DesignSystemTaskStatusGlyph>(
              find.byType(DesignSystemTaskStatusGlyph),
            )
            .status,
        status,
      );
    });
  });
}
