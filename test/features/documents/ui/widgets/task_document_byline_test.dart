import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_byline.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../widget_test_utils.dart';

void main() {
  const key = (taskId: 'task-1', documentId: 'letter');
  final version = taskDocumentVersionEntry(id: 'v1', documentId: 'letter');

  Future<void> show(
    WidgetTester tester, {
    bool? runsOnThisDevice = true,
    VoidCallback? onTap,
    TaskDocumentModel? changer,
    bool? stayed = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        withClock(
          Clock.fixed(version.ref.createdAt.add(const Duration(hours: 2))),
          () => TaskDocumentByline(
            documentKey: key,
            current: version.ref,
            onTap: onTap,
          ),
        ),
        overrides: [
          taskDocumentAuthorsProvider(key).overrideWith(
            (ref) async => (
              isWrittenByUser: false,
              writer: (name: 'GLM 5', runsOnThisDevice: runsOnThisDevice),
              isChangedByModel: changer != null,
              changer: changer,
              isEditedByUser: true,
              stayedOnThisDevice: stayed,
            ),
          ),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets('names the model, where it runs and what the user did since', (
    tester,
  ) async {
    await show(tester);
    expect(
      find.textContaining('Written by GLM 5, edited by you'),
      findsOneWidget,
    );
    expect(find.byIcon(LottiIcons.phone), findsOneWidget);

    await show(tester, stayed: null);
    await tester.pump();
    expect(find.byIcon(LottiIcons.cloud), findsNothing);
  });

  testWidgets('says no place while one of them is not known', (tester) async {
    await show(tester, stayed: null);
    expect(find.byIcon(LottiIcons.phone), findsNothing);
    expect(find.byIcon(LottiIcons.cloud), findsNothing);
  });

  testWidgets('has the cloud wherever any of it was written there', (
    tester,
  ) async {
    await show(
      tester,
      changer: (name: 'Fern 2', runsOnThisDevice: false),
      stayed: false,
    );
    expect(find.textContaining('changed by Fern 2'), findsOneWidget);
    expect(find.byIcon(LottiIcons.phone), findsNothing);
    expect(find.byIcon(LottiIcons.cloud), findsOneWidget);
  });

  testWidgets('opens what it sums up, where there is something to open', (
    tester,
  ) async {
    var taps = 0;
    await show(tester, onTap: () => taps++);
    expect(find.byIcon(LottiIcons.chevronRight), findsOneWidget);
    await tester.tap(find.byType(TaskDocumentByline));
    expect(taps, 1);
  });

  testWidgets('without that it is only text', (tester) async {
    await show(tester);
    expect(find.byIcon(LottiIcons.chevronRight), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });
}
