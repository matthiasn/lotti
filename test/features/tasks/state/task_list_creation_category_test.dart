import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';
import 'package:lotti/features/tasks/state/task_list_creation_category.dart';

import '../../../test_utils/fake_journal_page_controller.dart';

void main() {
  group('singleRealSelection', () {
    test('is the one selected id', () {
      expect(singleRealSelection({'work'}), 'work');
    });

    test('is null for none, several, or only "Unassigned"', () {
      expect(singleRealSelection({}), isNull);
      expect(singleRealSelection({'work', 'home'}), isNull);
      // The empty id is the filter's "Unassigned" row, never a category.
      expect(singleRealSelection({''}), isNull);
    });
  });

  group('taskListCreationCategoryProvider', () {
    ProviderContainer containerFor(FakeJournalPageController tasks) {
      final container = ProviderContainer(
        overrides: [
          journalPageControllerProvider(true).overrideWith(() => tasks),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('is the category the task list is narrowed to', () async {
      final container = containerFor(
        FakeJournalPageController(
          const JournalPageState(selectedCategoryIds: {'work'}),
        ),
      );

      expect(await container.read(taskListCreationCategoryProvider)(), 'work');
    });

    test('is null when the list shows several categories', () async {
      final container = containerFor(
        FakeJournalPageController(
          const JournalPageState(selectedCategoryIds: {'work', 'home'}),
        ),
      );

      expect(await container.read(taskListCreationCategoryProvider)(), isNull);
    });

    test('waits for the saved filter before reading it', () async {
      final loaded = Completer<void>();
      final tasks = FakeJournalPageController(const JournalPageState())
        ..filtersLoaded = loaded.future;
      final container = containerFor(tasks);

      String? answer;
      var answered = false;
      unawaited(
        container.read(taskListCreationCategoryProvider)().then((value) {
          answer = value;
          answered = true;
        }),
      );
      await pumpEventQueue();
      // A cold start: the defaults are in the state, and they are not read.
      expect(answered, isFalse);

      tasks.updateState(const JournalPageState(selectedCategoryIds: {'work'}));
      loaded.complete();
      await pumpEventQueue();

      expect(answered, isTrue);
      expect(answer, 'work');
    });

    test('answers null when the profile went away while waiting', () async {
      final loaded = Completer<void>();
      final tasks = FakeJournalPageController(
        const JournalPageState(selectedCategoryIds: {'work'}),
      )..filtersLoaded = loaded.future;
      final container = ProviderContainer(
        overrides: [
          journalPageControllerProvider(true).overrideWith(() => tasks),
        ],
      );

      final answer = container.read(taskListCreationCategoryProvider)();
      await pumpEventQueue();
      container.dispose();
      loaded.complete();

      expect(await answer, isNull);
    });
  });
}
