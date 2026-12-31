import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../widget_test_utils.dart';

void main() {
  /// Pumps the line for [version] two hours after the fixtures' epoch, in a
  /// box [width] wide.
  Future<void> pump(
    WidgetTester tester,
    TaskDocumentVersionEntry version, {
    double width = 400,
    bool current = false,
    List<Override> overrides = const [],
  }) => withClock(
    Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
    () => tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        SizedBox(
          width: width,
          child: TaskDocumentVersionLine(version: version, current: current),
        ),
        overrides: overrides,
      ),
    ),
  );

  DsPill tag(WidgetTester tester) =>
      tester.widget<DsPill>(find.byKey(TaskDocumentVersionLineKeys.tag));

  Text author(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(TaskDocumentVersionLineKeys.author));

  testWidgets("shows the version's number as an outlined tag", (tester) async {
    await pump(tester, taskDocumentVersionEntry(number: 7));

    expect(tag(tester).label, 'v7');
    expect(tag(tester).variant, DsPillVariant.outline);
    expect(tag(tester).shape, DsPillShape.tag);
  });

  for (final (name, version, line) in [
    ('the user', taskDocumentVersionEntry(), 'Written by you · 2 h ago'),
    (
      'the agent',
      taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
      'Written by a model that was not recorded · 2 h ago',
    ),
  ]) {
    testWidgets('says $name wrote it, and how long ago, without repeating '
        'the number', (tester) async {
      await pump(tester, version);

      expect(author(tester).data, line);
    });
  }

  testWidgets('names the model that wrote it, by the one the version carries', (
    tester,
  ) async {
    final version = taskDocumentVersionEntry(author: TaskDocumentAuthor.agent);
    await pump(
      tester,
      version.copyWith(data: version.data.copyWith(modelId: 'glm-5')),
      overrides: [
        taskDocumentModelProvider((
          versionId: version.id,
          modelId: 'glm-5',
        )).overrideWith((ref) async => (name: 'GLM 5', runsOnThisDevice: null)),
      ],
    );
    // The name is looked up after the first frame.
    await withClock(
      Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
      tester.pump,
    );

    expect(author(tester).data, 'Written by GLM 5 · 2 h ago');
  });

  testWidgets('a restore says the user restored it', (tester) async {
    final version = taskDocumentVersionEntry(number: 3);
    await pump(
      tester,
      version.copyWith(
        data: version.data.copyWith(restoredFromVersionId: 'version-1'),
      ),
    );

    expect(author(tester).data, 'Restored by you · 2 h ago');
  });

  testWidgets('the age follows when the version was written', (tester) async {
    await pump(tester, taskDocumentVersionEntry(writtenSecond: 90 * 60));

    expect(author(tester).data, 'Written by you · 30 min ago');
  });

  testWidgets("stays neutral for the agent's version too: the tag and the "
      'words share the medium ink, and nothing is violet', (tester) async {
    await pump(
      tester,
      taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
    );

    final tokens = tester
        .element(find.byType(TaskDocumentVersionLine))
        .designTokens;
    expect(tag(tester).color, tokens.colors.text.mediumEmphasis);
    expect(author(tester).style?.color, tokens.colors.text.mediumEmphasis);
    expect(
      author(tester).style?.fontSize,
      tokens.typography.styles.others.caption.fontSize,
    );
    expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
  });

  testWidgets('the tag leads and the words follow on one line', (tester) async {
    await pump(tester, taskDocumentVersionEntry());

    final pill = tester.getRect(find.byKey(TaskDocumentVersionLineKeys.tag));
    final words = tester.getRect(
      find.byKey(TaskDocumentVersionLineKeys.author),
    );
    expect(words.left, greaterThan(pill.right));
    expect(words.center.dy, moreOrLessEquals(pill.center.dy, epsilon: 2));
  });

  testWidgets('in a box too narrow for one line the words wrap instead of '
      'overflowing', (tester) async {
    await pump(
      tester,
      taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
      width: 120,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(TaskDocumentVersionLineKeys.author)).height,
      greaterThan(
        tester.getSize(find.byKey(TaskDocumentVersionLineKeys.tag)).height,
      ),
    );
  });

  testWidgets('says nothing about being current unless asked to', (
    tester,
  ) async {
    await pump(tester, taskDocumentVersionEntry());

    expect(find.byKey(TaskDocumentVersionLineKeys.current), findsNothing);
    expect(find.text('Current'), findsNothing);
  });

  testWidgets("asked to, it closes with History's own Current tag, after "
      'the words', (tester) async {
    await pump(tester, taskDocumentVersionEntry(), current: true);

    final current = tester.widget<DsPill>(
      find.byKey(TaskDocumentVersionLineKeys.current),
    );
    expect(current.label, 'Current');
    expect(current.variant, DsPillVariant.outline);
    expect(
      tester.getRect(find.byKey(TaskDocumentVersionLineKeys.current)).left,
      greaterThan(
        tester.getRect(find.byKey(TaskDocumentVersionLineKeys.author)).right,
      ),
    );
  });

  testWidgets('the Current tag is neutral, like the version tag', (
    tester,
  ) async {
    await pump(
      tester,
      taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
      current: true,
    );

    expect(
      tester
          .widget<DsPill>(find.byKey(TaskDocumentVersionLineKeys.current))
          .color,
      tag(tester).color,
    );
  });

  testWidgets('with the Current tag in a narrow box the words wrap and '
      'nothing overflows', (tester) async {
    await pump(
      tester,
      taskDocumentVersionEntry(author: TaskDocumentAuthor.agent),
      width: 220,
      current: true,
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(TaskDocumentVersionLineKeys.current), findsOneWidget);
  });
}
