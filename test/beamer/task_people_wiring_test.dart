import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/beamer/task_people_wiring.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/features/tasks/state/task_people_ports.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../features/relationships/helpers/test_people.dart';
import '../mocks/mocks.dart';
import '../widget_test_utils.dart';

const _taskId = 'task-1';

void main() {
  final pip = makeTestPerson(id: 'pip', title: 'Pip Penguin');
  final rocko = makeTestPerson(id: 'rocko', title: 'Rocko');
  late MockPersonTimelineRepository timeline;

  setUp(() {
    timeline = MockPersonTimelineRepository();
    when(
      () => timeline.setPeopleOn(
        entryId: any(named: 'entryId'),
        currentIds: any(named: 'currentIds'),
        personIds: any(named: 'personIds'),
      ),
    ).thenAnswer((_) async => true);
  });

  List<Override> overrides({required bool enabled}) => [
    taskPeopleProvider.overrideWith(taskPeopleFromRelationships),
    taskPeopleEditorProvider.overrideWith(taskPeopleEditorFromRelationships),
    configFlagProvider(
      enableRelationshipsFlag,
    ).overrideWith((ref) => Stream.value(enabled)),
    peopleOnEntryProvider(_taskId).overrideWith((ref) => [pip]),
    personTimelineRepositoryProvider.overrideWithValue(timeline),
    relationshipsListControllerProvider.overrideWith(
      () => FixedPeopleList([
        (relationship: pip, lastMeeting: null, lastCheckIn: null),
        (relationship: rocko, lastMeeting: null, lastCheckIn: null),
      ]),
    ),
  ];

  group('with People on', () {
    test('a task is with the people whose timeline holds it', () async {
      final container = ProviderContainer(overrides: overrides(enabled: true));
      addTearDown(container.dispose);
      final sub = container.listen(taskPeopleProvider(_taskId), (_, _) {});
      addTearDown(sub.close);

      expect(await container.read(taskPeopleProvider(_taskId).future), [pip]);
    });

    Future<void> openEditor(WidgetTester tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Consumer(
            builder: (context, ref, _) {
              final edit = ref.watch(taskPeopleEditorProvider);
              return TextButton(
                onPressed: edit == null
                    ? null
                    : () => edit(
                        context,
                        taskId: _taskId,
                        currentIds: {'pip'},
                      ),
                child: const Text('edit'),
              );
            },
          ),
          overrides: overrides(enabled: true),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      expect(find.text('People on this task'), findsOneWidget);
    }

    Future<void> toggleAndApply(WidgetTester tester, String name) async {
      await tester.tap(find.text(name).last);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('person-picker-apply')));
      await tester.pumpAndSettle();
    }

    testWidgets('assigning a person writes only them onto the task', (
      tester,
    ) async {
      await openEditor(tester);
      await toggleAndApply(tester, 'Rocko');

      verify(
        () => timeline.setPeopleOn(
          entryId: _taskId,
          currentIds: {'pip'},
          personIds: {'pip', 'rocko'},
        ),
      ).called(1);
      expect(
        find.text('Could not update the people on this task.'),
        findsNothing,
      );
    });

    testWidgets('unassigning a person takes them off the task', (
      tester,
    ) async {
      await openEditor(tester);
      await toggleAndApply(tester, 'Pip Penguin');

      verify(
        () => timeline.setPeopleOn(
          entryId: _taskId,
          currentIds: {'pip'},
          personIds: <String>{},
        ),
      ).called(1);
    });

    testWidgets('a write that did not land says so', (tester) async {
      when(
        () => timeline.setPeopleOn(
          entryId: any(named: 'entryId'),
          currentIds: any(named: 'currentIds'),
          personIds: any(named: 'personIds'),
        ),
      ).thenAnswer((_) async => false);
      await openEditor(tester);
      await toggleAndApply(tester, 'Rocko');

      expect(
        find.text('Could not update the people on this task.'),
        findsOneWidget,
      );
    });
  });

  test('with People off a task shows nobody and offers no editor', () async {
    final container = ProviderContainer(overrides: overrides(enabled: false));
    addTearDown(container.dispose);
    final sub = container.listen(taskPeopleProvider(_taskId), (_, _) {});
    addTearDown(sub.close);
    final editor = container.listen(taskPeopleEditorProvider, (_, _) {});
    addTearDown(editor.close);
    await container.read(configFlagProvider(enableRelationshipsFlag).future);

    expect(await container.read(taskPeopleProvider(_taskId).future), isEmpty);
    expect(container.read(taskPeopleEditorProvider), isNull);
  });
}
