import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';

void main() {
  final now = DateTime(2026, 8, 18, 14, 20);

  late List<
    ({String text, String goalEntryId, DateTime started, Duration timeSpent})
  >
  saved;

  /// The category every written save was filed under.
  late List<String?> filedUnder;
  var saveSucceeds = true;
  var failStorage = false;
  var throwOnSave = false;

  /// When set, a save waits for it before it answers.
  Completer<void>? saveGate;

  final drafts = <String, String>{};
  tearDown(tearDownTestGetIt);
  setUp(() async {
    final db = (await setUpTestGetIt()).settingsDb;
    drafts.clear();
    failStorage = false;
    throwOnSave = false;
    when(() => db.itemByKey(any()))
        .thenAnswer((call) async => drafts[call.positionalArguments.first]);
    when(() => db.saveSettingsItem(any(), any())).thenAnswer((call) async {
      if (failStorage) throw Exception('disk unavailable');
      drafts[call.positionalArguments.first as String] =
          call.positionalArguments.last as String;
      return 1;
    });
    when(() => db.removeSettingsItem(any())).thenAnswer((call) async {
      drafts.remove(call.positionalArguments.first);
    });
    saved = [];
    filedUnder = [];
    saveSucceeds = true;
    saveGate = null;
  });

  Future<void> pump(
    WidgetTester tester, {
    String agentId = 'agent-1',
    String? captureTarget = 'goal-1',
    Clock? clockOverride,
    Duration? pickedDuration,
    String? hostCategory = 'cat-1',
    String? goalRowCategory,
    Future<String?> Function()? captureTargetRead,
    Future<String?> Function()? goalRowCategoryRead,
    ResolvedProfile? coach,
  }) => withClock(
    clockOverride ?? Clock.fixed(now),
    () => tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalCheckInComposer(
          agentId: agentId,
          goalTitle: 'Fitness',
          categoryId: hostCategory,
          saveText:
              ({
                required text,
                required goalEntryId,
                required started,
                required timeSpent,
                categoryId,
              }) async {
                filedUnder.add(categoryId);
                saved.add((
                  text: text,
                  goalEntryId: goalEntryId,
                  started: started,
                  timeSpent: timeSpent,
                ));
                if (throwOnSave) throw Exception('journal unavailable');
                await saveGate?.future;
                return saveSucceeds;
              },
          pickDuration: ({required context, required initialDuration}) async =>
              pickedDuration,
        ),
        overrides: [
          goalAgentProfileProvider(
            agentId,
          ).overrideWith((ref) async => coach),
          goalCaptureTargetProvider(agentId).overrideWith(
            (ref) => captureTargetRead != null
                ? captureTargetRead()
                : Future.syncValue(captureTarget),
          ),
          goalCategoryIdProvider(
            agentId,
          ).overrideWith(
            (ref) => goalRowCategoryRead != null
                ? goalRowCategoryRead()
                : Future.syncValue(goalRowCategory),
          ),
        ],
      ),
    ),
  );

  /// Lets the capture target and the category resolve, frame by frame.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder key(String name) => find.byKey(ValueKey(name));

  testWidgets('says above Save who reads the check-in', (tester) async {
    await pump(
      tester,
      coach: ResolvedProfile(
        thinkingModelId: 'm',
        thinkingProvider: testInferenceProvider(name: 'Melious'),
        transcriptionProvider: testInferenceProvider(id: 'p2', name: 'Other'),
      ),
    );
    await settle(tester);

    // Text only: the provider that would hear a recording is not named.
    expect(find.text('Sent to Melious'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Sent to Melious')).dy,
      lessThan(tester.getTopLeft(key('goal-checkin-save')).dy),
    );
  });

  /// Opens the composer on a route of its own, as the app does, so a test
  /// can tell that it closed. Returns how many times it has closed.
  Future<int Function()> pumpOnRoute(WidgetTester tester) async {
    var closed = 0;
    await withClock(
      Clock.fixed(now),
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                await showDialog<void>(
                  context: context,
                  builder: (_) => const Dialog(
                    child: GoalCheckInComposer(
                      agentId: 'agent-1',
                      goalTitle: 'Fitness',
                      categoryId: 'cat-1',
                    ),
                  ),
                );
                closed++;
              },
              child: const Text('open'),
            ),
          ),
          overrides: [
            goalCaptureTargetProvider(
              'agent-1',
            ).overrideWith((ref) async => 'goal-1'),
            goalCategoryIdProvider('agent-1').overrideWith((ref) async => null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    return () => closed;
  }

  group('the real adapters behind the seams', () {
    test('saveCheckInText reports failure rather than throwing', () async {
      // No journal stack registered: the static path logs and returns null,
      // and the adapter must translate that into "not saved" rather than
      // letting the composer think it succeeded.

      expect(
        await saveCheckInText(
          text: 'Walked.',
          goalEntryId: 'goal-1',
          started: now,
          timeSpent: const Duration(minutes: 3),
        ),
        isFalse,
      );
    });
  });

  testWidgets('a goal row that could not be read says so with Try again, '
      'never an endless spinner, and Save waits for it', (tester) async {
    var fail = true;
    var reads = 0;
    await pump(
      tester,
      captureTargetRead: () async {
        reads++;
        if (fail) throw StateError('journal gone');
        return 'goal-1';
      },
    );
    await settle(tester);

    DesignSystemButton save() =>
        tester.widget<DesignSystemButton>(key('goal-checkin-save'));
    expect(key('goal-checkin-target-failed'), findsOneWidget);
    expect(find.byType(DesignSystemSpinner), findsNothing);
    expect(save().onPressed, isNull);

    fail = false;
    final before = reads;
    await tester.tap(key('goal-checkin-target-retry'));
    await settle(tester);

    expect(reads, greaterThan(before));
    expect(key('goal-checkin-target-failed'), findsNothing);
    expect(save().onPressed, isNotNull);
  });

  testWidgets("opened before the host knew the goal's category, a note is "
      'filed under the goal row category', (tester) async {
    await pump(tester, hostCategory: null, goalRowCategory: 'colony-fitness');
    await tester.pump();
    await tester.enterText(find.byType(DesignSystemTextarea), 'Waddled.');
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    expect(filedUnder, ['colony-fitness']);
  });

  testWidgets("a note cannot be saved before the goal's category has "
      'read — it would be filed uncategorized for good', (tester) async {
    final category = Completer<String?>();
    await pump(
      tester,
      hostCategory: null,
      goalRowCategoryRead: () => category.future,
    );
    await tester.pump();
    await tester.enterText(find.byType(DesignSystemTextarea), 'Waddled.');
    await tester.pump();

    DesignSystemButton save() =>
        tester.widget<DesignSystemButton>(key('goal-checkin-save'));
    expect(save().onPressed, isNull);

    category.complete('colony-fitness');
    await tester.pump();
    await tester.pump();
    expect(save().onPressed, isNotNull);
    await tester.tap(find.text('Save check-in'));
    await tester.pump();
    expect(filedUnder, ['colony-fitness']);
  });

  testWidgets('a category lookup that failed does not hold the sheet: the '
      'note saves, uncategorized', (tester) async {
    await pump(
      tester,
      hostCategory: null,
      goalRowCategoryRead: () async => throw StateError('journal gone'),
    );
    await tester.pump();
    await tester.pump();
    await tester.enterText(find.byType(DesignSystemTextarea), 'Waddled.');
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    expect(filedUnder, [null]);
  });

  testWidgets("the host's category, when it has one, is the one used", (
    tester,
  ) async {
    await pump(tester, goalRowCategory: 'colony-fitness');
    await tester.pump();
    await tester.enterText(find.byType(DesignSystemTextarea), 'Waddled.');
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    expect(filedUnder, ['cat-1']);
  });

  testWidgets('a written check-in saves its text against the goal', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump();

    await tester.enterText(
      find.byType(DesignSystemTextarea),
      '  Gym bag is packed.  ',
    );
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    expect(saved, hasLength(1));
    // Trimmed: the surrounding whitespace is an artifact of typing, not part
    // of what the user said.
    expect(saved.single.text, 'Gym bag is packed.');
    expect(saved.single.goalEntryId, 'goal-1');
  });

  testWidgets('an empty written check-in saves nothing', (tester) async {
    await pump(tester);
    await tester.pump();

    await tester.enterText(find.byType(DesignSystemTextarea), '   ');
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    expect(saved, isEmpty);
  });

  testWidgets('while a save is pending its time controls wait: no time '
      'picker over it', (tester) async {
    final gate = Completer<void>();
    saveGate = gate;
    await pump(tester);
    await tester.pump();
    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
    await tester.tap(find.text('Save check-in'));
    await tester.pump();

    DesignSystemButton button(String name) =>
        tester.widget<DesignSystemButton>(key(name));
    expect(button('goal-checkin-session-edit').onPressed, isNull);
    expect(button('goal-checkin-session-toggle').onPressed, isNull);

    // A failed save hands them back, the draft intact.
    saveSucceeds = false;
    gate.complete();
    await tester.pump();
    await tester.pump();
    expect(button('goal-checkin-session-edit').onPressed, isNotNull);
    expect(find.text('Walked.'), findsOneWidget);
  });

  testWidgets('a failed save keeps the composer open with the text intact', (
    tester,
  ) async {
    saveSucceeds = false;
    await pump(tester);
    await tester.pump();

    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();

    // Closing on failure would discard what the user just wrote.
    expect(find.byType(GoalCheckInComposer), findsOneWidget);
    expect(find.text('Walked.'), findsOneWidget);
  });

  testWidgets('a damaged draft can be replaced by a new note', (tester) async {
    drafts['goal.checkIn.draft.agent-1'] = '{';
    await pumpOnRoute(tester);
    await tester.enterText(find.byType(DesignSystemTextarea), 'New note');
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(drafts.values.single, contains('New note'));
    expect(saved, isEmpty);
  });

  testWidgets('a failed disk checkpoint still recovers words in this session', (
    tester,
  ) async {
    failStorage = true;
    await pumpOnRoute(tester);
    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
    await tester.tap(find.text('Close'));
    await settle(tester);
    expect(drafts, isEmpty);
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.text('Walked.'), findsOneWidget);
    expect(find.text('Draft restored'), findsOneWidget);
  });

  testWidgets('a thrown save leaves the words editable for a retry', (
    tester,
  ) async {
    throwOnSave = true;
    await pump(tester);
    await settle(tester);
    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
    await tester.tap(find.text('Save check-in'));
    await settle(tester);
    expect(find.textContaining('try again'), findsOneWidget);
    expect(drafts.values.single, contains('Walked.'));
    throwOnSave = false;
    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked again.');
    await tester.tap(find.text('Save check-in'));
    await settle(tester);
    expect(saved.last.text, 'Walked again.');
    expect(drafts, isEmpty);
  });

  testWidgets('Close is a plain way out, never a save', (tester) async {
    final closed = await pumpOnRoute(tester);

    await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(closed(), 1);
    expect(saved, isEmpty);
    expect(find.byType(GoalCheckInComposer), findsNothing);
  });

  testWidgets('opened as a sheet it is titled with the goal and ready to '
      'write at once', (tester) async {
    await withClock(
      Clock.fixed(now),
      () => tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => GoalCheckInComposer.show(
                context,
                agentId: 'agent-1',
                goalTitle: 'Fitness',
                categoryId: 'cat-1',
              ),
              child: const Text('open'),
            ),
          ),
          overrides: [
            goalCaptureTargetProvider(
              'agent-1',
            ).overrideWith((ref) async => 'goal-1'),
            goalCategoryIdProvider('agent-1').overrideWith((ref) async => null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);

    expect(find.text('Fitness'), findsOneWidget);
    expect(find.byType(DesignSystemTextarea), findsOneWidget);
    expect(
      tester.widget<DesignSystemButton>(key('goal-checkin-save')).onPressed,
      isNotNull,
    );
  });

  group('the writing session', () {
    // A clock the test moves by hand. The composer reads it on every tap and
    // on every tick, so each step below runs inside it.
    late DateTime current;
    late Clock movable;

    setUp(() {
      current = now;
      movable = Clock(() => current);
    });

    Future<void> elapse(WidgetTester tester, Duration by) async {
      current = current.add(by);
      // The ticker only repaints; one tick is enough to read the new time.
      await tester.pump(const Duration(seconds: 1));
    }

    String sessionLabel(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('goal-checkin-session-label')))
        .data!;

    Future<void> startWriting(WidgetTester tester) => tester.pump();

    Future<void> saveText(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(DesignSystemTextarea), text);
      await tester.tap(find.text('Save check-in'));
      await tester.pump();
    }

    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    testWidgets(
      'only this goal resumes the draft, excluding time away, and saves once',
      (tester) async {
        await withClock(movable, () async {
          await pump(tester, clockOverride: movable);
          await settle(tester);
          await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
          await elapse(tester, const Duration(minutes: 2));
          await leave(tester);
          expect(saved, isEmpty);
          await pump(tester, agentId: 'other', clockOverride: movable);
          await settle(tester);
          expect(find.text('Walked.'), findsNothing);
          await leave(tester);
          current = current.add(const Duration(hours: 4));
          await pump(tester, clockOverride: movable);
          await settle(tester);
          expect(find.text('Walked.'), findsOneWidget);
          expect(sessionLabel(tester), 'Reflecting · 2:00');
          await elapse(tester, const Duration(minutes: 1));
          saveGate = Completer<void>();
          await tester.tap(find.text('Save check-in'));
          await tester.tap(find.text('Save check-in'));
          await tester.pump();
          expect(drafts, isNotEmpty);
          expect(
            tester
                .widget<DesignSystemTextarea>(find.byType(DesignSystemTextarea))
                .enabled,
            isFalse,
          );
          saveGate!.complete();
          await settle(tester);
          await leave(tester);
          expect(saved.single.timeSpent, const Duration(minutes: 3));
          expect(saved.single.started, now);
          expect(drafts, isEmpty);
        });
      },
    );

    testWidgets('Close keeps words, discard removes them on the next open', (
      tester,
    ) async {
      await pumpOnRoute(tester);
      await tester.enterText(find.byType(DesignSystemTextarea), 'Walked.');
      await tester.tap(find.text('Close'));
      await settle(tester);
      await tester.tap(find.text('open'));
      await settle(tester);
      expect(find.text('Walked.'), findsOneWidget);
      await tester.tap(find.text('Discard draft'));
      await settle(tester);
      expect(find.text('Walked.'), findsNothing);
      await leave(tester);
      expect(drafts, isEmpty);
      expect(saved, isEmpty);
    });

    testWidgets(
      'hidden clock keeps counting foreground time and can be reviewed',
      (tester) async {
        await withClock(movable, () async {
          await pump(tester, clockOverride: movable);
          await settle(tester);
          await tester.tap(find.text('Hide timer'));
          await elapse(tester, const Duration(minutes: 2));
          expect(key('goal-checkin-session-label'), findsNothing);
          final transition = tester.binding.handleAppLifecycleStateChanged;
          transition(AppLifecycleState.inactive);
          transition(AppLifecycleState.hidden);
          transition(AppLifecycleState.paused);
          await elapse(tester, const Duration(hours: 1));
          transition(AppLifecycleState.hidden);
          transition(AppLifecycleState.inactive);
          transition(AppLifecycleState.resumed);
          await elapse(tester, const Duration(minutes: 1));
          await tester.tap(find.text('Show timer'));
          await tester.pump();
          expect(sessionLabel(tester), 'Reflecting · 3:00');
        });
      },
    );

    testWidgets(
      'failed save preserves the corrected duration across reopening',
      (tester) async {
        saveSucceeds = false;
        await pump(tester, pickedDuration: const Duration(minutes: 9));
        await settle(tester);
        await tester.tap(key('goal-checkin-session-edit'));
        await tester.pump();
        await saveText(tester, 'Walked.');
        await settle(tester);
        expect(find.textContaining('try again'), findsOneWidget);
        await leave(tester);
        await pump(tester);
        await settle(tester);
        expect(find.text('Walked.'), findsOneWidget);
        expect(sessionLabel(tester), contains('9 min'));
      },
    );

    testWidgets('stores the time spent writing, from when the sheet opened', (
      tester,
    ) async {
      await withClock(movable, () async {
        await pump(tester, clockOverride: movable);
        await startWriting(tester);

        await elapse(tester, const Duration(minutes: 2, seconds: 30));
        expect(sessionLabel(tester), 'Reflecting · 2:30');

        await saveText(tester, 'Gym bag is packed.');
      });

      expect(saved.single.started, now);
      expect(saved.single.timeSpent, const Duration(minutes: 2, seconds: 30));
    });

    testWidgets('a paused session stops counting until resumed', (
      tester,
    ) async {
      await withClock(movable, () async {
        await pump(tester, clockOverride: movable);
        await startWriting(tester);
        await elapse(tester, const Duration(minutes: 1));

        await tester.tap(find.text('Pause'));
        await tester.pump();
        await elapse(tester, const Duration(minutes: 5));
        expect(sessionLabel(tester), 'Paused · 1:00');

        await tester.tap(find.text('Resume'));
        await tester.pump();
        await elapse(tester, const Duration(seconds: 30));
        expect(sessionLabel(tester), 'Reflecting · 1:30');

        await saveText(tester, 'Walked.');
      });

      expect(saved.single.timeSpent, const Duration(minutes: 1, seconds: 30));
    });

    testWidgets('a time set by hand replaces the counted time', (
      tester,
    ) async {
      await withClock(movable, () async {
        await pump(
          tester,
          clockOverride: movable,
          pickedDuration: const Duration(minutes: 5),
        );
        await startWriting(tester);
        await elapse(tester, const Duration(seconds: 40));

        await tester.tap(find.text('Edit time'));
        await tester.pump();
        expect(sessionLabel(tester), 'Time spent · 5 min');
        // The user's number is final: no clock left to pause.
        expect(find.text('Pause'), findsNothing);

        await elapse(tester, const Duration(minutes: 3));
        await saveText(tester, 'Walked.');
      });

      expect(saved.single.timeSpent, const Duration(minutes: 5));
    });

    testWidgets('a time set to zero by hand reads as zero minutes', (
      tester,
    ) async {
      await withClock(movable, () async {
        await pump(
          tester,
          clockOverride: movable,
          pickedDuration: Duration.zero,
        );
        await startWriting(tester);
        await tester.tap(find.text('Edit time'));
        await tester.pump();
        expect(sessionLabel(tester), 'Time spent · 0 min');
        await saveText(tester, 'Walked.');
      });

      expect(saved.single.timeSpent, Duration.zero);
    });

    testWidgets('backing out of the picker keeps the clock running', (
      tester,
    ) async {
      await withClock(movable, () async {
        await pump(tester, clockOverride: movable);
        await startWriting(tester);
        await elapse(tester, const Duration(minutes: 1));

        await tester.tap(find.text('Edit time'));
        await tester.pump();
        await elapse(tester, const Duration(minutes: 1));
        expect(sessionLabel(tester), 'Reflecting · 2:00');
      });
    });
  });
}
