/// Deterministic captures of a task document's whole way: suggested in the
/// task's Documents section, talked through in the task's chat and written from
/// there, then changed on its own page — at phone and desktop sizes, dark and
/// light.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; the PNGs are staging
/// inputs for a pull request and are never committed.
library;

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_writing_controls.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../daily_os_next/screenshot_harness.dart';
import 'document_flow_bench.dart';

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'document flow screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture these screens.',
    );
    return;
  }

  setUpAll(() async {
    registerAllFallbackValues();
    registerFallbackValue(
      taskDocumentEntry(clock: {'a': 1}, id: 'fallback', title: 'Fallback'),
    );
    await loadScreenshotFonts();
  });

  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      final suffix = '${device.isPhone ? 'phone' : 'desk'}_${brightness.name}';

      void scene(
        String name,
        DocumentFlowBench Function() bench,
        Future<void> Function(WidgetTester tester, DocumentFlowBench bench)
        shoot,
      ) => testWidgets('$name $suffix', (tester) async {
        await withClock(
          Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
          () async {
            applyScreenshotDevice(tester, device);
            final it = bench();
            await tester.pumpWidget(
              RepaintBoundary(
                key: screenshotBoundaryKey,
                child: it.build(
                  theme: brightness == Brightness.dark
                      ? DesignSystemTheme.dark()
                      : DesignSystemTheme.light(),
                  size: device.size,
                ),
              ),
            );
            await settleFrames(tester, 12);
            await shoot(tester, it);
          },
        );
      });

      Future<void> capture(WidgetTester tester, String name) =>
          captureScreenshot(tester, '${name}_$suffix', subdir: 'documents');

      scene(
        'section',
        () => DocumentFlowBench(showsSection: true, suggests: true),
        (tester, _) => capture(tester, '01_section'),
      );
      scene(
        'empty section',
        () => DocumentFlowBench(showsSection: true, hasDocuments: false),
        (tester, _) => capture(tester, '02_section_empty'),
      );
      scene(
        'chat',
        () => DocumentFlowBench(
          showsSection: true,
          isChatOpen: true,
          chat: const [
            QueryChatEventData.created(
              scope: DocumentFlowBench.scope,
              title: 'New document',
              discusses: QueryChatHistory.newDocument,
            ),
          ],
        ),
        (tester, _) => capture(tester, '03_chat_start'),
      );
      scene(
        'question',
        () => DocumentFlowBench(
          showsSection: true,
          isChatOpen: true,
          chat: DocumentFlowBench.asked,
        ),
        (tester, _) => capture(tester, '04_chat_question'),
      );
      scene(
        'proposal',
        () => DocumentFlowBench(
          showsSection: true,
          isChatOpen: true,
          chat: DocumentFlowBench.proposed,
          actionStatus: ChangeItemStatus.pending,
        ),
        (tester, _) async {
          await capture(tester, '05_chat_proposal');
          await tester.tap(find.byKey(DocumentWritingControlsKeys.row));
          await settleFrames(tester, 30);
          await capture(tester, '06_how_it_is_written');
          await tester.tap(find.byKey(DocumentWritingControlsKeys.modelField));
          await settleFrames(tester, 30);
          expect(find.byType(ModelChoiceList), findsOneWidget);
          await capture(tester, '07_who_writes_it');
        },
      );
      scene('page', DocumentFlowBench.new, (tester, _) async {
        await capture(tester, '08_page');
        await tester.tap(find.byKey(DocumentLinesKeys.line(1)));
        await settleFrames(tester, 12);
        await capture(tester, '09_line');
      });
      scene('changed', () => DocumentFlowBench(isChanged: true), (
        tester,
        bench,
      ) async {
        bench.showChange(tester);
        await settleFrames(tester, 30);
        await capture(tester, '10_changed');
        await tester.tap(find.byKey(TaskDocumentPageKeys.byline));
        await settleFrames(tester, 30);
        await capture(tester, '12_versions');
        await tester.tap(find.byKey(TaskDocumentHistoryKeys.row('letter-2')));
        await settleFrames(tester, 30);
        await capture(tester, '13_version');
      });
      scene('editing', DocumentFlowBench.new, (tester, _) async {
        await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
        await settleFrames(tester, 30);
        await capture(tester, '11_editing');
      });
      scene(
        'chat of a document',
        () => DocumentFlowBench(
          isChanged: true,
          isChatOpen: true,
          chat: DocumentFlowBench.changed,
          actionStatus: ChangeItemStatus.confirmed,
        ),
        (tester, _) => capture(tester, '14_chat_changed'),
      );
    }
  }
}
