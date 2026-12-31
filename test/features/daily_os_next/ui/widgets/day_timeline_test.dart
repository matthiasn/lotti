import 'dart:async';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/category_color.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline_fold_surface.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/editable_title.dart';
import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../test_data/test_data.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';
import '../pages/day_page_test_helpers.dart';

const _work = DayAgentCategory(
  id: 'cat_work',
  name: 'Work',
  colorHex: '5ED4B7',
);

const _buffer = DayAgentCategory(
  id: 'cat_buffer',
  name: 'Buffer',
  colorHex: '8E8E8E',
);

DraftPlan _draft() {
  final day = DateTime(2026, 5, 25);
  DateTime at(int h, int m) => day.add(Duration(hours: h, minutes: m));
  return DraftPlan(
    dayDate: day,
    blocks: [
      TimeBlock(
        id: 'b_ai',
        title: 'Deep work',
        start: at(8, 30),
        end: at(10, 0),
        type: TimeBlockType.ai,
        state: TimeBlockState.drafted,
        category: _work,
        reason: 'Your highest-focus window.',
      ),
      TimeBlock(
        id: 'b_buffer',
        title: 'Buffer',
        start: at(10, 0),
        end: at(10, 30),
        type: TimeBlockType.buffer,
        state: TimeBlockState.drafted,
        category: _buffer,
      ),
      TimeBlock(
        id: 'b_cal',
        title: 'Team sync',
        start: at(13, 0),
        end: at(13, 30),
        type: TimeBlockType.cal,
        state: TimeBlockState.committed,
        category: _work,
      ),
    ],
    bands: [
      EnergyBand(
        start: at(7, 0),
        end: at(10, 30),
        level: EnergyLevel.high,
        label: 'HIGH ENERGY',
      ),
    ],
    actualBlocks: [
      TimeBlock(
        id: 'a_ai',
        title: 'Deep work actual',
        start: at(8, 45),
        end: at(9, 30),
        type: TimeBlockType.ai,
        state: TimeBlockState.completed,
        category: _work,
      ),
    ],
    capacityMinutes: 480,
    scheduledMinutes: 120,
  );
}

DraftPlan _draftWithBlocks({
  required List<TimeBlock> blocks,
  List<TimeBlock> actualBlocks = const [],
}) {
  return DraftPlan(
    dayDate: DateTime(2026, 5, 25),
    blocks: blocks,
    bands: const [],
    actualBlocks: actualBlocks,
    capacityMinutes: 480,
    scheduledMinutes: 120,
  );
}

TimeBlock _timeBlock({
  required String id,
  required String title,
  required int startHour,
  required int endHour,
  TimeBlockState state = TimeBlockState.drafted,
  TimeBlockType type = TimeBlockType.ai,
  String? taskId,
  String? relationshipId,
}) {
  final day = DateTime(2026, 5, 25);
  return TimeBlock(
    id: id,
    title: title,
    start: day.add(Duration(hours: startHour)),
    end: day.add(Duration(hours: endHour)),
    type: type,
    state: state,
    category: _work,
    reason: 'Window selected for focused work.',
    taskId: taskId,
    relationshipId: relationshipId,
  );
}

/// The lane the phone's Plan · Actual names mark as shown: 0 planned, 1
/// actual — the name flagged selected.
int _laneShown(WidgetTester tester) => [0, 1].singleWhere(
  (lane) =>
      tester
          .widget<Semantics>(find.byKey(Key('daily_os_timeline_lane_$lane')))
          .properties
          .selected ??
      false,
);

/// Sizes the physical test surface and registers the reset teardown —
/// shared by every test in this file.
void _setView(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _wrap(
  Widget child, {
  Size size = const Size(1280, 1200),
  ProviderContainer? container,
  bool use24Hour = true,
  List<Override> overrides = const [],
}) {
  // The timeline's blocks are ConsumerWidgets (they publish task-focus
  // intents on tap), so every render needs a ProviderScope. When a test
  // wants to read the published intent it passes its own [container].
  //
  // Defaults to a 24-hour device so the clock labels these tests assert on
  // are stable literals. The block chips and the now-chip follow the device
  // (see the 'device clock' group); only the hour rail is a fixed 24-hour
  // axis, because its `24:00` end-of-day marker has no 12-hour spelling.
  final app = makeTestableWidget2(
    child,
    mediaQueryData: MediaQueryData(
      size: size,
      alwaysUse24HourFormat: use24Hour,
    ),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(
    overrides: [...getItServiceOverrides(), ...overrides],
    child: app,
  );
}

void main() {
  tearDown(() => beamToNamedOverride = null);

  group('DayTimeline', () {
    testWidgets('short viewport prioritizes scrollable timeline over toolbar', (
      tester,
    ) async {
      const size = Size(320, 39);
      _setView(tester, size);

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: size.width,
            height: size.height,
            child: DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
          ),
          size: size,
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('daily_os_timeline_scroll')), findsOneWidget);
      expect(find.byIcon(LottiIcons.viewColumns), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders each block from the draft without band label text', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      // One title per block on the timeline.
      expect(find.text('Deep work'), findsOneWidget);
      expect(find.text('Buffer'), findsOneWidget);
      // A short block leads with its time, so its title sits in rich text.
      expect(
        find.textContaining('Team sync', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('HIGH ENERGY'), findsNothing);
    });

    testWidgets('planned blocks expose their own reason tooltip', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      expect(findMaterialTooltip('Your highest-focus window.'), findsOneWidget);
    });

    testWidgets('opens task-backed timeline blocks through app navigation', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                _timeBlock(
                  id: 'plan-task',
                  title: 'Openable plan block',
                  startHour: 8,
                  endHour: 9,
                  taskId: 'task-1',
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final block = find.byKey(const Key('daily_os_day_block_plan-task'));
      expect(
        find.descendant(of: block, matching: find.byType(Ink)),
        findsOneWidget,
      );

      await tester.tap(block);
      await tester.pump();

      expect(openedPath, '/tasks/task-1');
    });

    testWidgets('leaves timeline blocks without task ids inert', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                _timeBlock(
                  id: 'standalone',
                  title: 'Standalone block',
                  startHour: 8,
                  endHour: 9,
                  type: TimeBlockType.cal,
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final standaloneBlock = find.byKey(
        const Key('daily_os_day_block_standalone'),
      );
      final blockRect = tester.getRect(standaloneBlock);
      expect(blockRect.top, greaterThanOrEqualTo(0));
      expect(
        blockRect.bottom,
        lessThanOrEqualTo(tester.view.physicalSize.height),
      );

      await tester.tapAt(blockRect.center);
      await tester.pump();

      expect(openedPath, isNull);
    });

    // A tracked calendar block projects a Lotti event; the event page is its
    // one way in, so the block opens it — not a task, not the entry editor.
    testWidgets('a tracked calendar block opens its event page', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: const [],
              actualBlocks: [
                _timeBlock(
                  id: '${actualTimeBlockIdPrefix}evt-1',
                  title: 'Dinner with a friend',
                  startHour: 8,
                  endHour: 9,
                  type: TimeBlockType.cal,
                  state: TimeBlockState.completed,
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final block = find.byKey(
        const Key('daily_os_day_block_${actualTimeBlockIdPrefix}evt-1'),
      );
      expect(
        find.descendant(of: block, matching: find.byType(Ink)),
        findsOneWidget,
      );

      await tester.tap(block);
      await tester.pump();

      expect(openedPath, '/events/evt-1');
    });

    for (final (events, expected) in [(true, '/events/evt-2'), (false, null)]) {
      testWidgets('a planned block opens the event it holds time for — events '
          '${events ? 'on' : 'off'}', (tester) async {
        _setView(tester, const Size(1280, 1200));
        String? openedPath;
        beamToNamedOverride = (path) => openedPath = path;

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  _timeBlock(
                    id: 'blk-walk',
                    title: 'Ice walk',
                    startHour: 8,
                    endHour: 9,
                    type: TimeBlockType.manual,
                  ).copyWith(eventId: 'evt-2'),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            overrides: [
              configFlagProvider(
                enableEventsFlag,
              ).overrideWith((ref) => Stream.value(events)),
            ],
          ),
        );
        await tester.pump();

        await tester.tap(find.text('Ice walk'));
        await tester.pump();

        expect(openedPath, expected);
      });
    }

    testWidgets('a block does not name a private event while private entries '
        'are hidden', (tester) async {
      _setView(tester, const Size(1280, 1200));
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(() => mocks.journalDb.journalEntityById('evt-2')).thenAnswer(
        (_) async => testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(private: true),
        ),
      );
      TimeBlock? edited;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                _timeBlock(
                  id: 'blk-walk',
                  title: 'Ice walk',
                  startHour: 8,
                  endHour: 10,
                  type: TimeBlockType.manual,
                ).copyWith(eventId: 'evt-2', reason: 'Low tide'),
              ],
            ),
            onEditBlock: (block) => edited = block,
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          overrides: [
            configFlagProvider(
              privateFlag,
            ).overrideWith((ref) => Stream.value(false)),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Private entry'), findsOneWidget);
      expect(find.textContaining('Ice walk'), findsNothing);
      expect(find.textContaining('Low tide'), findsNothing);
      // The editor gets the block as it is shown.
      await tester.tap(find.byKey(const Key('daily_os_edit_block_blk-walk')));
      expect((edited?.title, edited?.reason), ('Private entry', ''));
    });

    // A tracked check-in has no task; like the journal list, the block opens
    // the check-in on its person's People page — while People is on. Off,
    // NavService would drop the route onto another tab, so it stays inert.
    for (final (peopleEnabled, expected) in [
      (true, '/people/person-1/check-ins/check-in-1'),
      (false, null),
    ]) {
      testWidgets(
        peopleEnabled
            ? 'a tracked check-in block opens its check-in page'
            : 'a tracked check-in block stays inert while People is off',
        (tester) async {
          _setView(tester, const Size(1280, 1200));

          String? openedPath;
          beamToNamedOverride = (path) => openedPath = path;

          await tester.pumpWidget(
            _wrap(
              DayTimeline(
                draft: _draftWithBlocks(
                  blocks: const [],
                  actualBlocks: [
                    _timeBlock(
                      id: '${actualTimeBlockIdPrefix}check-in-1',
                      title: 'Pemberton',
                      startHour: 8,
                      endHour: 9,
                      type: TimeBlockType.manual,
                      state: TimeBlockState.completed,
                      relationshipId: 'person-1',
                    ),
                  ],
                ),
                clock: () => DateTime(2026, 5, 25, 9, 15),
              ),
              overrides: [
                configFlagProvider(
                  enableRelationshipsFlag,
                ).overrideWith((ref) => Stream.value(peopleEnabled)),
              ],
            ),
          );
          await tester.pump();

          await tester.tap(
            find.byKey(
              const Key(
                'daily_os_day_block_${actualTimeBlockIdPrefix}check-in-1',
              ),
            ),
          );
          await tester.pump();

          expect(openedPath, expected);
        },
      );
    }

    testWidgets('a tracked recording with neither task nor event stays inert', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      String? openedPath;
      beamToNamedOverride = (path) => openedPath = path;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: const [],
              actualBlocks: [
                _timeBlock(
                  id: '${actualTimeBlockIdPrefix}entry-3',
                  title: 'Loose recording',
                  startHour: 8,
                  endHour: 9,
                  type: TimeBlockType.manual,
                  state: TimeBlockState.completed,
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final block = find.byKey(
        const Key('daily_os_day_block_${actualTimeBlockIdPrefix}entry-3'),
      );

      await tester.tap(block);
      await tester.pump();

      expect(openedPath, isNull);
    });

    testWidgets(
      'tracked blocks publish a scroll-to-entry focus intent before navigating',
      (tester) async {
        _setView(tester, const Size(1280, 1200));

        String? openedPath;
        beamToNamedOverride = (path) => openedPath = path;
        final container = ProviderContainer(overrides: getItServiceOverrides());
        addTearDown(container.dispose);

        await tester.pumpWidget(
          _wrap(
            container: container,
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: const [],
                actualBlocks: [
                  _timeBlock(
                    id: '${actualTimeBlockIdPrefix}entry-7',
                    title: 'Recorded session',
                    startHour: 8,
                    endHour: 9,
                    type: TimeBlockType.manual,
                    state: TimeBlockState.completed,
                    taskId: 'task-9',
                  ),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(
          find.byKey(
            const Key('daily_os_day_block_${actualTimeBlockIdPrefix}entry-7'),
          ),
        );
        await tester.pump();

        // Navigates to the backing task...
        expect(openedPath, '/tasks/task-9');

        // ...and first publishes the intent that makes the task page scroll
        // to (and highlight) the tapped recording, using the decoded entry id.
        final intent = container.read(
          taskFocusControllerProvider('task-9'),
        );
        expect(intent, isNotNull);
        expect(intent!.target, TaskFocusTarget.entry);
        expect(intent.entryId, 'entry-7');
        expect(intent.alignment, kDefaultScrollAlignment);
      },
    );

    testWidgets(
      'drafted task-linked blocks navigate without a focus intent',
      (tester) async {
        _setView(tester, const Size(1280, 1200));

        beamToNamedOverride = (_) {};
        final container = ProviderContainer(overrides: getItServiceOverrides());
        addTearDown(container.dispose);

        await tester.pumpWidget(
          _wrap(
            container: container,
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  _timeBlock(
                    id: 'plan-task',
                    title: 'Planned block',
                    startHour: 8,
                    endHour: 9,
                    taskId: 'task-1',
                  ),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.byKey(const Key('daily_os_day_block_plan-task')));
        await tester.pump();

        // No backing recording → no scroll target published.
        expect(
          container.read(taskFocusControllerProvider('task-1')),
          isNull,
        );
      },
    );

    testWidgets('planned timeline blocks render a quiet why affordance', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      // Placement reasons stay compact in the duration-sized timeline boxes.
      expect(find.byIcon(LottiIcons.aiSpark), findsOneWidget);
      expect(findMaterialTooltip('Your highest-focus window.'), findsOneWidget);
    });

    testWidgets('now-line renders inside the visible window', (tester) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      // Hour-rail label badge at 09:15.
      expect(find.text('09:15'), findsAtLeastNWidgets(1));
    });

    testWidgets('renders plan and actual pane labels', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final messages = tester.element(find.byType(DayTimeline)).messages;
      expect(find.text(messages.dailyOsNextTimelinePlanned), findsOneWidget);
      expect(find.text(messages.dailyOsNextTimelineActual), findsOneWidget);
    });

    testWidgets('wide layouts show plan and actual together by default', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      final messages = tester.element(find.byType(DayTimeline)).messages;
      expect(find.text(messages.dailyOsNextTimelinePlanned), findsOneWidget);
      expect(find.text(messages.dailyOsNextTimelineActual), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      // Side by side the switch to one lane says so in words.
      expect(find.text(messages.dailyOsNextTimelineOneLane), findsOneWidget);
    });

    testWidgets('compact layouts keep the swipeable plan-first view', (
      tester,
    ) async {
      _setView(tester, const Size(430, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(430, 900),
        ),
      );
      await tester.pump();

      final messages = tester.element(find.byType(DayTimeline)).messages;
      expect(find.byType(PageView), findsOneWidget);
      expect(
        find.text(messages.dailyOsNextTimelineBothLanes),
        findsOneWidget,
      );
    });

    testWidgets(
      'a lowered comparisonBreakpoint earns both lanes on a narrow pane',
      (tester) async {
        // 700 is paged under the default 960 breakpoint (see the compact
        // test above) — with the embed passing a 560 breakpoint the same
        // width renders both lanes side by side.
        const size = Size(700, 900);
        _setView(tester, size);

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              comparisonBreakpoint: 560,
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: size,
          ),
        );
        await tester.pump();

        expect(find.byType(PageView), findsNothing);
        expect(
          find.byKey(const Key('daily_os_timeline_plan_pane')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('daily_os_timeline_actual_pane')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'below a custom comparisonBreakpoint the swipeable view remains',
      (tester) async {
        const size = Size(430, 900);
        _setView(tester, size);

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              comparisonBreakpoint: 560,
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: size,
          ),
        );
        await tester.pump();

        expect(find.byType(PageView), findsOneWidget);
      },
    );

    testWidgets('folds a long gap caused by planned blocks', (tester) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                _timeBlock(
                  id: 'morning',
                  title: 'Morning plan',
                  startHour: 8,
                  endHour: 9,
                ),
                _timeBlock(
                  id: 'late',
                  title: 'Late plan',
                  startHour: 16,
                  endHour: 17,
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      final foldedGap = find.byKey(
        const Key('daily_os_timeline_fold_9_16'),
      );
      expect(foldedGap, findsOneWidget);
      expect(find.text('9–16'), findsOneWidget);
      expect(find.text('12'), findsNothing);

      await tester.tap(foldedGap.first);
      await tester.pump();

      expect(find.text('9–16'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('uses one sticky time rail for plan and actual', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            // Mid-hour so the now-chip doesn't (correctly) suppress the
            // adjacent hour labels this test asserts on.
            clock: () => DateTime(2026, 5, 25, 9, 35),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(find.text('9'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('Deep work'), findsOneWidget);
      expect(
        find.textContaining('Deep work actual', findRichText: true),
        findsOneWidget,
      );

      final tokens = tester.element(find.byType(DayTimeline)).designTokens;
      final hourLabel = tester.widget<Text>(find.text('9'));
      expect(
        hourLabel.style?.fontSize,
        tokens.typography.styles.others.caption.fontSize,
      );
      expect(
        hourLabel.style?.fontWeight,
        tokens.typography.styles.others.caption.fontWeight,
      );
    });

    group('device clock', () {
      Future<void> pumpAt12Hour(WidgetTester tester) async {
        _setView(tester, const Size(1280, 900));
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 35),
            ),
            size: const Size(1280, 900),
            use24Hour: false,
          ),
        );
        await tester.pump();
      }

      testWidgets('block chips follow a 12-hour device', (tester) async {
        await pumpAt12Hour(tester);

        // The bug: the chip built `HH:mm` by hand, so it read "08:30–10:00"
        // on every device — and disagreed with the diff row proposing it,
        // which was hard-wired the other way.
        expect(find.text('8:30–10:00 AM'), findsOneWidget);
        expect(find.text('08:30–10:00'), findsNothing);
      });

      testWidgets('the hour rail follows a 12-hour device too', (tester) async {
        await pumpAt12Hour(tester);

        // One clock on the page: the rail reads the device's clock,
        // compacted to the hour.
        expect(find.text('9 AM'), findsOneWidget);
        expect(find.text('10 AM'), findsOneWidget);
        expect(find.text('09:00'), findsNothing);
      });

      testWidgets('the now-marker reads the device clock', (tester) async {
        await pumpAt12Hour(tester);

        // The rail is wide enough for the 12-hour reading.
        expect(find.text('9:35 AM'), findsAtLeastNWidgets(1));
        expect(find.text('09:35'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('now-chip suppresses the hour label it would occlude', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            // :55 — the chip's rect overlaps the 10:00 gutter label.
            clock: () => DateTime(2026, 5, 25, 9, 55),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(find.text('09:55'), findsAtLeastNWidgets(1));
      expect(find.text('10'), findsNothing);
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('folded timelines still span midnight to midnight', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                _timeBlock(
                  id: 'morning',
                  title: 'Morning plan',
                  startHour: 8,
                  endHour: 9,
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('daily_os_timeline_fold_0_8')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily_os_timeline_fold_9_24')),
        findsOneWidget,
      );
      expect(find.text('0–8'), findsOneWidget);
      expect(find.text('9–24'), findsOneWidget);
    });

    testWidgets('folds a long gap caused by actual blocks', (tester) async {
      _setView(tester, const Size(1280, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(blocks: const []),
            actualBlocks: [
              _timeBlock(
                id: 'actual-morning',
                title: 'Actual morning',
                startHour: 8,
                endHour: 9,
                state: TimeBlockState.completed,
              ),
              _timeBlock(
                id: 'actual-late',
                title: 'Actual late',
                startHour: 16,
                endHour: 17,
                state: TimeBlockState.completed,
              ),
            ],
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('daily_os_timeline_fold_9_16')),
        findsOneWidget,
      );
      expect(find.text('9–16'), findsOneWidget);
      expect(find.text('Actual morning'), findsOneWidget);
      expect(find.text('Actual late'), findsOneWidget);
    });

    testWidgets('two-finger vertical pinch zooms into the timeline', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final tenAm = find.text('10').first;
      final before = tester.getTopLeft(tenAm).dy;
      final center = tester.getCenter(find.byType(DayTimeline));
      final firstFinger = await tester.createGesture(pointer: 101);
      final secondFinger = await tester.createGesture(pointer: 102);

      await firstFinger.down(center.translate(0, -40));
      await secondFinger.down(center.translate(0, 40));
      await tester.pump();

      await firstFinger.moveTo(center.translate(0, -120));
      await secondFinger.moveTo(center.translate(0, 120));
      await tester.pump();

      await firstFinger.up();
      await secondFinger.up();
      await tester.pump();

      expect(tester.getTopLeft(tenAm).dy, greaterThan(before));
    });

    testWidgets('trackpad pinch zooms into the timeline', (tester) async {
      _setView(tester, const Size(1280, 1200));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
        ),
      );
      await tester.pump();

      final tenAm = find.text('10').first;
      final before = tester.getTopLeft(tenAm).dy;
      final center = tester.getCenter(find.byType(DayTimeline));

      tester.binding.handlePointerEvent(
        PointerPanZoomStartEvent(position: center),
      );
      tester.binding.handlePointerEvent(
        PointerPanZoomUpdateEvent(position: center, scale: 1.6),
      );
      tester.binding.handlePointerEvent(
        PointerPanZoomEndEvent(position: center),
      );
      await tester.pump();

      expect(tester.getTopLeft(tenAm).dy, greaterThan(before));
    });

    testWidgets('plan and actual share one vertical scroll view', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 720));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 720),
        ),
      );
      await tester.pump();

      final timelineScroll = find.byKey(const Key('daily_os_timeline_scroll'));
      final planPane = find.byKey(const Key('daily_os_timeline_plan_pane'));
      final actualPane = find.byKey(const Key('daily_os_timeline_actual_pane'));
      final singleChildScrollViews = tester.widgetList<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );

      expect(timelineScroll, findsOneWidget);
      expect(planPane, findsOneWidget);
      expect(actualPane, findsOneWidget);
      expect(singleChildScrollViews, hasLength(1));

      final controller = tester
          .widget<SingleChildScrollView>(timelineScroll)
          .controller!;
      final planBefore = tester.getTopLeft(find.text('Deep work')).dy;
      final actualBefore = tester
          .getTopLeft(
            find.textContaining('Deep work actual', findRichText: true),
          )
          .dy;

      controller.jumpTo(120);
      await tester.pump();

      expect(controller.position.pixels, 120);
      expect(
        tester.getTopLeft(find.text('Deep work')).dy,
        lessThan(planBefore),
      );
      expect(
        tester
            .getTopLeft(
              find.textContaining('Deep work actual', findRichText: true),
            )
            .dy,
        lessThan(actualBefore),
      );
    });

    testWidgets('pinch zoom scales the shared scroll offset', (tester) async {
      _setView(tester, const Size(1280, 420));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 420),
        ),
      );
      await tester.pump();

      final scrollable = find.byKey(const Key('daily_os_timeline_scroll'));
      final controller = tester
          .widget<SingleChildScrollView>(scrollable)
          .controller!;
      final beforeOffset = controller.position.maxScrollExtent / 2;
      controller.jumpTo(beforeOffset);
      await tester.pump();

      final center = tester.getCenter(find.byType(DayTimeline));
      tester.binding.handlePointerEvent(
        PointerPanZoomStartEvent(position: center),
      );
      tester.binding.handlePointerEvent(
        PointerPanZoomUpdateEvent(position: center, scale: 1.6),
      );
      tester.binding.handlePointerEvent(
        PointerPanZoomEndEvent(position: center),
      );
      await tester.pump();

      expect(controller.position.pixels, greaterThan(beforeOffset));
    });

    testWidgets(
      'the Plan | Actual switch turns the pager to the lane it names',
      (tester) async {
        _setView(tester, const Size(430, 900));
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(430, 900),
          ),
        );
        await tester.pump();
        final messages = tester.element(find.byType(DayTimeline)).messages;
        final pager = tester.widget<PageView>(find.byType(PageView));
        expect(_laneShown(tester), 0);

        await tester.tap(
          find
              .descendant(
                of: find.byKey(const Key('daily_os_timeline_lane_toggle')),
                // The segment sets its label twice, one copy only to hold
                // its width; both sit on the same spot.
                matching: find.text(messages.dailyOsNextTimelineActual),
              )
              .first,
        );
        await tester.pumpAndSettle();

        expect(pager.controller!.page, greaterThan(0.5));
        expect(_laneShown(tester), 1);

        await tester.tap(
          find
              .descendant(
                of: find.byKey(const Key('daily_os_timeline_lane_toggle')),
                // The segment sets its label twice, one copy only to hold
                // its width; both sit on the same spot.
                matching: find.text(messages.dailyOsNextTimelinePlanned),
              )
              .first,
        );
        await tester.pumpAndSettle();

        expect(pager.controller!.page, lessThan(0.5));
        expect(_laneShown(tester), 0);
      },
    );

    testWidgets(
      'toolbarLeading takes the hint slot before the mode toggle and '
      'toolbarTrailing follows it; both are absent by default',
      (tester) async {
        _setView(tester, const Size(430, 900));

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(430, 900),
          ),
        );
        await tester.pump();
        final messages = tester.element(find.byType(DayTimeline)).messages;
        expect(find.byKey(const Key('leading_probe')), findsNothing);
        expect(find.byKey(const Key('trailing_probe')), findsNothing);
        expect(_laneShown(tester), 0);

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
              toolbarLeading: const SizedBox(
                key: Key('leading_probe'),
                width: 40,
                height: 40,
              ),
              toolbarTrailing: const SizedBox(
                key: Key('trailing_probe'),
                width: 40,
                height: 40,
              ),
            ),
            size: const Size(430, 900),
          ),
        );
        await tester.pump();

        final leading = tester.getRect(find.byKey(const Key('leading_probe')));
        final trailing = tester.getRect(
          find.byKey(const Key('trailing_probe')),
        );
        final toggle = tester.getRect(
          find.text(messages.dailyOsNextTimelineBothLanes),
        );
        // Same row (vertical overlap): leading, then the toggle, then
        // trailing.
        expect(leading.right, lessThan(toggle.left));
        expect(toggle.right, lessThanOrEqualTo(trailing.left));
        expect(leading.top, lessThan(toggle.bottom));
        expect(leading.bottom, greaterThan(toggle.top));
        expect(trailing.top, lessThan(toggle.bottom));
        expect(trailing.bottom, greaterThan(toggle.top));
        // The leading slot sits at the row's start, where the lane switch
        // was, and the switch yields to it.
        expect(leading.left, lessThan(toggle.left - leading.width));
        expect(
          find.byKey(const Key('daily_os_timeline_lane_toggle')),
          findsNothing,
        );
        // The timeline itself starts below the toolbar.
        expect(
          tester.getRect(find.byType(PageView)).top,
          greaterThanOrEqualTo(leading.bottom),
        );
      },
    );

    // The Day view is the default projection now, so with nothing planned a
    // phone would otherwise land on a blank planned lane with the tracked
    // time and events one swipe away — and the pager used to count its own
    // starting position as the swipe being learned.
    testWidgets(
      'with nothing planned the pager opens on the recorded lane, coaches the '
      'swipe to the plan, and learns the swipe only when it happens',
      (tester) async {
        _setView(tester, const Size(430, 900));
        var learned = 0;

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: const [],
                actualBlocks: [
                  _timeBlock(
                    id: '${actualTimeBlockIdPrefix}evt-1',
                    title: 'Dinner with a friend',
                    startHour: 18,
                    endHour: 20,
                    type: TimeBlockType.cal,
                    state: TimeBlockState.committed,
                  ),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
              onGesturesLearned: () => learned++,
            ),
            size: const Size(430, 900),
          ),
        );
        await tester.pump();
        await tester.pump();

        final pageView = tester.widget<PageView>(find.byType(PageView));
        expect(pageView.controller!.initialPage, 1);
        // The peeking page fraction settles the last page short of 1.0; what
        // matters is that the recorded lane is the one in view.
        expect(pageView.controller!.page, greaterThan(0.5));
        final actualPane = tester.getRect(
          find.byKey(const Key('daily_os_timeline_actual_pane')),
        );
        expect(actualPane.left, greaterThanOrEqualTo(0));
        expect(actualPane.right, lessThanOrEqualTo(430));
        expect(_laneShown(tester), 1);
        expect(learned, 0, reason: 'opening on a lane is not a swipe');

        // Swiping back to the planned lane is the demonstration.
        await tester.drag(find.byType(PageView), const Offset(300, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(pageView.controller!.page, lessThan(0.5));
        expect(learned, 1);
      },
    );

    // The docked day-view column hands the timeline an empty plan while the
    // provider is still loading; the real plan arrives into the same State.
    testWidgets(
      'a plan arriving after an empty first frame moves the pager to the '
      'planned lane, the lane switch follows, and it is not a swipe',
      (tester) async {
        _setView(tester, const Size(430, 900));
        var learned = 0;
        Widget timeline(DraftPlan draft) => _wrap(
          DayTimeline(
            draft: draft,
            clock: () => DateTime(2026, 5, 25, 9, 15),
            onGesturesLearned: () => learned++,
          ),
          size: const Size(430, 900),
        );

        await tester.pumpWidget(
          timeline(_draftWithBlocks(blocks: const [])),
        );
        await tester.pump();
        final pageView = tester.widget<PageView>(find.byType(PageView));
        expect(pageView.controller!.page, greaterThan(0.5));
        expect(_laneShown(tester), 1);

        await tester.pumpWidget(timeline(_draft()));
        await tester.pump();

        expect(pageView.controller!.page, 0);
        expect(_laneShown(tester), 0);
        expect(learned, 0, reason: 'a programmatic jump is not a swipe');
      },
    );

    testWidgets(
      'a plan emptied under a live timeline moves the pager to the recorded '
      'lane',
      (tester) async {
        _setView(tester, const Size(430, 900));
        Widget timeline(DraftPlan draft) => _wrap(
          DayTimeline(
            draft: draft,
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(430, 900),
        );

        await tester.pumpWidget(timeline(_draft()));
        await tester.pump();
        final pageView = tester.widget<PageView>(find.byType(PageView));
        expect(pageView.controller!.page, 0);

        await tester.pumpWidget(
          timeline(_draftWithBlocks(blocks: const [])),
        );
        await tester.pump();

        expect(pageView.controller!.page, greaterThan(0.5));
        expect(_laneShown(tester), 1);
      },
    );

    testWidgets('with a plan the pager opens on the planned lane as before', (
      tester,
    ) async {
      _setView(tester, const Size(430, 900));
      var learned = 0;

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
            onGesturesLearned: () => learned++,
          ),
          size: const Size(430, 900),
        ),
      );
      await tester.pump();

      expect(
        tester.widget<PageView>(find.byType(PageView)).controller!.initialPage,
        0,
      );
      expect(_laneShown(tester), 0);
      expect(learned, 0);
    });

    // The scroll content used to be `totalHeight + step9`, which held the
    // pane — label (overline + step2), grid, step5 inset — only because
    // 16 + 4 + 16 happens to leave 12 px under 48 at the default tokens. A
    // larger step2 overflowed the pane by the difference, which the Day page
    // header test caught on CI once Day became the default view.
    testWidgets('the scroll content fits the pane when a spacing token grows', (
      tester,
    ) async {
      _setView(tester, const Size(430, 900));

      await tester.pumpWidget(
        _wrap(
          Theme(
            data: themeWithHeaderSpacing(32),
            child: DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
          ),
          size: const Size(430, 900),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      final pane = tester.getRect(
        find.byKey(const Key('daily_os_timeline_plan_pane')),
      );
      final content = tester.getRect(
        find
            .descendant(
              of: find.byKey(const Key('daily_os_timeline_scroll')),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(pane.bottom, lessThanOrEqualTo(content.bottom));
    });

    testWidgets('toolbar toggle button switches comparison mode paged→both', (
      tester,
    ) async {
      _setView(tester, const Size(430, 900));

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(430, 900),
        ),
      );
      await tester.pump();

      final messages = tester.element(find.byType(DayTimeline)).messages;

      // Compact screen starts in paged mode → button tooltip says "show both".
      expect(
        find.text(messages.dailyOsNextTimelineBothLanes),
        findsOneWidget,
      );
      expect(find.byType(PageView), findsOneWidget);

      // Tap toggles to "both" side-by-side mode.
      await tester.tap(
        find.text(messages.dailyOsNextTimelineBothLanes),
      );
      await tester.pump();

      expect(find.byType(PageView), findsNothing);
      // Both lanes on a phone leave each lane too narrow for a worded
      // button: the glyph, with its words as the tooltip.
      expect(find.text(messages.dailyOsNextTimelineOneLane), findsNothing);
      expect(
        findMaterialTooltip(messages.dailyOsNextTimelineOneLane),
        findsOneWidget,
      );

      // Tap again goes back to paged.
      await tester.tap(
        findMaterialTooltip(messages.dailyOsNextTimelineOneLane),
      );
      await tester.pump();

      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets(
      'horizontal pinch gesture on compact layout switches comparison mode',
      (tester) async {
        _setView(tester, const Size(430, 900));

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(430, 900),
          ),
        );
        await tester.pump();

        // Start in paged mode.
        expect(find.byType(PageView), findsOneWidget);

        final center = tester.getCenter(find.byType(DayTimeline));
        // Spread fingers horizontally (pinch-out) → should switch to paged
        // (i.e. the horizontal pinch-in to < 0.82 switches to "both").
        final firstFinger = await tester.createGesture(pointer: 201);
        final secondFinger = await tester.createGesture(pointer: 202);

        // Start with fingers close together.
        await firstFinger.down(center.translate(-20, 0));
        await secondFinger.down(center.translate(20, 0));
        await tester.pump();

        // Move far apart horizontally (scale > 1.08 → paged stays or changes).
        // Move inward so scale < 0.82 → switches to "both".
        await firstFinger.moveTo(center.translate(-8, 0));
        await secondFinger.moveTo(center.translate(8, 0));
        await tester.pump();

        await firstFinger.up();
        await secondFinger.up();
        await tester.pump();

        // After inward horizontal pinch (scale < 0.82) → comparison mode = both.
        expect(find.byType(PageView), findsNothing);
      },
    );

    testWidgets('didUpdateWidget propagates new pxPerMinute to state', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));

      // Start with default pxPerMinute = 1.0.
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      final tenAmBefore = tester.getTopLeft(find.text('10').first).dy;

      // Rebuild with a larger pxPerMinute → blocks spread further apart.
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            pxPerMinute: 2,
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      final tenAmAfter = tester.getTopLeft(find.text('10').first).dy;
      expect(tenAmAfter, greaterThan(tenAmBefore));
    });

    testWidgets(
      'tracked blocks are the alive treatment: full category stripe and '
      'fill, green check when done, caption time range, no why affordance',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        final day = DateTime(2026, 5, 25);
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(blocks: const []),
              actualBlocks: [
                TimeBlock(
                  id: 'tracked-1',
                  title: 'Recorded session',
                  start: day.add(const Duration(hours: 9)),
                  end: day.add(const Duration(hours: 10, minutes: 30)),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.completed,
                  category: _work,
                  reason: 'should never surface a why affordance',
                ),
              ],
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        // Recorded sessions carry the color: an 18% category tint
        // composited opaquely over the canvas (paint-by-numbers — doing
        // fills the block in; gridlines never bleed through).
        final ink = tester.widget<Ink>(
          find.descendant(
            of: find.byKey(const Key('daily_os_day_block_tracked-1')),
            matching: find.byType(Ink),
          ),
        );
        final fill = (ink.decoration! as BoxDecoration).color!;
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final isLight =
            Theme.of(tester.element(find.byType(DayTimeline))).brightness ==
            Brightness.light;
        final expected = Color.alphaBlend(
          categoryColorFromHex(
            _work.colorHex,
          ).withValues(alpha: isLight ? 0.30 : 0.18),
          tokens.colors.background.level01,
        );
        expect(fill, expected);
        expect(fill.a, 1.0);
        // Done sessions get the green check.
        expect(find.byIcon(LottiIcons.confirm), findsOneWidget);
        // Tracked blocks never surface agent reasoning.
        expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
        // The time range reads as a task card's timeline time: the quiet
        // caption with badge figures (no suffix — the lane header already
        // says Actual).
        final subtitle = tester.widget<Text>(find.text('09:00\u201310:30'));
        expect(
          subtitle.style?.fontSize,
          tokens.typography.styles.others.caption.fontSize,
        );
        expect(subtitle.style?.color, tokens.colors.text.lowEmphasis);
        expect(subtitle.style?.fontFeatures, numericBadgeFontFeatures);
      },
    );

    testWidgets('a header scrolls with the day, the toolbar under it; '
        'without one the toolbar stays above the scroll', (tester) async {
      _setView(tester, const Size(390, 844));
      final scroll = find.byKey(const Key('daily_os_timeline_scroll'));
      final arrange = find.text('Arrange');

      Future<void> pumpWith({Widget? header}) async {
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  _timeBlock(
                    id: 'b',
                    title: 'Block',
                    startHour: 8,
                    endHour: 9,
                  ),
                ],
              ),
              header: header,
              onRescheduleBlock: (_, _, _) async => true,
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(390, 844),
          ),
        );
        await tester.pump();
      }

      await pumpWith(header: const Text('The day in a sentence'));
      expect(
        find.descendant(
          of: scroll,
          matching: find.text('The day in a sentence'),
        ),
        findsOneWidget,
      );
      expect(find.descendant(of: scroll, matching: arrange), findsOneWidget);
      // The header is above the toolbar.
      expect(
        tester.getRect(find.text('The day in a sentence')).bottom,
        lessThanOrEqualTo(tester.getRect(arrange).top),
      );

      await pumpWith();
      expect(arrange, findsOneWidget);
      expect(find.descendant(of: scroll, matching: arrange), findsNothing);
    });

    testWidgets(
      'every planned block reads provisional via a dashed outline, a block '
      'committed before sign-off was removed too; a completed block is solid',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  _timeBlock(
                    id: 'drafted',
                    title: 'Drafted block',
                    startHour: 8,
                    endHour: 9,
                  ),
                  TimeBlock(
                    id: 'committed',
                    title: 'Committed block',
                    start: DateTime(2026, 5, 25, 10),
                    end: DateTime(2026, 5, 25, 11),
                    type: TimeBlockType.ai,
                    state: TimeBlockState.committed,
                    category: _work,
                    reason: 'Window selected for focused work.',
                  ),
                  TimeBlock(
                    id: 'completed',
                    title: 'Completed block',
                    start: DateTime(2026, 5, 25, 6),
                    end: DateTime(2026, 5, 25, 7),
                    type: TimeBlockType.ai,
                    state: TimeBlockState.completed,
                    category: _work,
                  ),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        Finder dashed(String title) => find.ancestor(
          of: find.text(title),
          matching: find.byType(DsDashedBorder),
        );
        // Dashed means planned and not yet done, whatever the plan's status.
        expect(dashed('Drafted block'), findsOneWidget);
        expect(dashed('Committed block'), findsOneWidget);
        expect(dashed('Completed block'), findsNothing);
      },
    );

    testWidgets('a proposed block nobody saved is an outline alone, says so to '
        'a screen reader, and cannot be edited, renamed or moved', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final semantics = tester.ensureSemantics();
      TimeBlock block(String id, int hour, {required bool unsaved}) =>
          TimeBlock(
            id: id,
            title: id,
            start: DateTime(2026, 5, 25, hour),
            end: DateTime(2026, 5, 25, hour + 1),
            type: TimeBlockType.manual,
            state: TimeBlockState.drafted,
            category: _work,
            unsaved: unsaved,
          );
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                block('Saved', 8, unsaved: false),
                block('Proposed', 10, unsaved: true),
              ],
            ),
            onRenameBlock: (_, _) {},
            onEditBlock: (_) {},
            clock: () => DateTime(2026, 5, 25, 7, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      DayBlock widgetOf(String title) => tester.widget<DayBlock>(
        find.ancestor(of: find.text(title), matching: find.byType(DayBlock)),
      );
      Finder inBlock(String title, Finder matching) => find.descendant(
        of: find.byWidget(widgetOf(title)),
        matching: matching,
      );
      Color? fill(String title) => tester
          .widgetList<Ink>(inBlock(title, find.byType(Ink)))
          .map((ink) => (ink.decoration as BoxDecoration?)?.color)
          .first;
      expect(fill('Saved')!.a, 1);
      expect(fill('Proposed'), Colors.transparent);
      expect(inBlock('Proposed', find.byType(DsDashedBorder)), findsOneWidget);

      expect(inBlock('Saved', find.byIcon(LottiIcons.edit)), findsWidgets);
      expect(inBlock('Proposed', find.byIcon(LottiIcons.edit)), findsNothing);

      final messages = tester.element(find.byType(DayTimeline)).messages;
      expect(
        find.bySemanticsLabel(
          RegExp('Proposed.*${messages.dailyOsPlanCardNotSaved}'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp('Saved, .*${messages.dailyOsPlanCardNotSaved}'),
        ),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets(
      'editable plan blocks expose edit icons while standalone titles keep '
      'their inline rename shortcut',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        final renames = <(String, String)>[];
        final edits = <String>[];
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  TimeBlock(
                    id: 'linked',
                    title: 'Linked block',
                    start: DateTime(2026, 5, 25, 8),
                    end: DateTime(2026, 5, 25, 9, 30),
                    type: TimeBlockType.ai,
                    state: TimeBlockState.drafted,
                    category: _work,
                    taskId: 'task-1',
                    reason: 'Backed by a task.',
                  ),
                  TimeBlock(
                    id: 'standalone',
                    title: 'Standalone block',
                    start: DateTime(2026, 5, 25, 10),
                    end: DateTime(2026, 5, 25, 11, 30),
                    type: TimeBlockType.manual,
                    state: TimeBlockState.drafted,
                    category: _work,
                  ),
                ],
              ),
              onRenameBlock: (block, title) => renames.add((block.id, title)),
              onEditBlock: (block) => edits.add(block.id),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        // A task-linked block carries no link glyph: standalone is the
        // unmarked default and linked blocks are not badged either.
        expect(find.byIcon(LottiIcons.link), findsNothing);
        // Three pencils, not two: the two plan blocks plus the standalone
        // title's inline rename. Material drew them `edit_rounded` and
        // `edit_outlined`, so counting blocks alone used to work; Lucide has
        // one pencil, so the two kinds are told apart by where they sit.
        expect(find.byIcon(LottiIcons.edit), findsNWidgets(3));
        expect(
          find.descendant(
            of: find.byType(EditableTitle),
            matching: find.byIcon(LottiIcons.edit),
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key('daily_os_edit_block_linked')),
        );
        await tester.pump();
        expect(edits, ['linked']);

        // The standalone title is click-to-edit: tap, type, submit.
        expect(find.byType(EditableTitle), findsOneWidget);
        await tester.tap(find.text('Standalone block'));
        await tester.pump();
        await tester.enterText(
          find.byKey(const Key('daily_os_editable_title_field')),
          'Renamed block',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        expect(renames, [('standalone', 'Renamed block')]);
      },
    );

    testWidgets('compact editable blocks retain a visible edit affordance', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final edits = <String>[];
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'compact-editable',
                  title: 'Emergency fish census',
                  start: DateTime(2026, 5, 25, 9),
                  end: DateTime(2026, 5, 25, 9, 30),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.drafted,
                  category: _work,
                ),
              ],
            ),
            onEditBlock: (block) => edits.add(block.id),
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      final edit = find.byKey(
        const Key('daily_os_edit_block_compact-editable'),
      );
      expect(edit, findsOneWidget);
      await tester.tap(edit);
      await tester.pump();
      expect(edits, ['compact-editable']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('arrange mode moves and resizes only editable plan blocks', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final changes = <({String id, DateTime start, DateTime end})>[];
      final editable = TimeBlock(
        id: 'arrange-me',
        title: 'Coordinate lunar cheese delivery',
        start: DateTime(2026, 5, 25, 9),
        end: DateTime(2026, 5, 25, 11),
        type: TimeBlockType.manual,
        state: TimeBlockState.drafted,
        category: _work,
      );
      final calendarOwned = TimeBlock(
        id: 'calendar-owned',
        title: 'Moon customs inspection',
        start: DateTime(2026, 5, 25, 12),
        end: DateTime(2026, 5, 25, 13),
        type: TimeBlockType.cal,
        state: TimeBlockState.committed,
        category: _work,
      );

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(blocks: [editable, calendarOwned]),
            onRescheduleBlock: (block, start, end) async {
              changes.add((id: block.id, start: start, end: end));
              return true;
            },
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('daily_os_move_block_arrange-me')),
        findsNothing,
      );
      await tester.tap(
        find.byKey(const Key('daily_os_timeline_arrange_toggle')),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('daily_os_move_block_arrange-me')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily_os_resize_start_arrange-me')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily_os_resize_end_arrange-me')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('daily_os_move_block_calendar-owned')),
        findsNothing,
      );

      await tester.drag(
        find.byKey(const Key('daily_os_move_block_arrange-me')),
        const Offset(0, 45),
      );
      await tester.pump();

      expect(changes, hasLength(1));
      expect(changes.last.start, DateTime(2026, 5, 25, 9, 30));
      expect(changes.last.end, DateTime(2026, 5, 25, 11, 30));

      await tester.drag(
        find.byKey(const Key('daily_os_resize_end_arrange-me')),
        const Offset(0, 30),
      );
      await tester.pump();

      expect(changes, hasLength(2));
      expect(changes.last.start, DateTime(2026, 5, 25, 9, 30));
      expect(changes.last.end, DateTime(2026, 5, 25, 11, 45));
    });

    testWidgets('arrange mode returns a compact timeline to the planned lane', (
      tester,
    ) async {
      _setView(tester, const Size(430, 900));
      final editable = TimeBlock(
        id: 'compact-arrange',
        title: 'Re-route the diplomatic herring convoy',
        start: DateTime(2026, 5, 25, 9),
        end: DateTime(2026, 5, 25, 10),
        type: TimeBlockType.manual,
        state: TimeBlockState.drafted,
        category: _work,
      );
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [editable],
              actualBlocks: [
                editable.copyWith(
                  id: 'compact-actual',
                  title: 'Counted the herring twice',
                  state: TimeBlockState.completed,
                ),
              ],
            ),
            onRescheduleBlock: (_, _, _) async => true,
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(430, 900),
        ),
      );
      await tester.pump();

      final controller =
          tester.widget<PageView>(find.byType(PageView)).controller!
            ..jumpToPage(1);
      await tester.pump();
      expect(controller.page, greaterThan(0.8));

      await tester.tap(
        find.byKey(const Key('daily_os_timeline_arrange_toggle')),
      );
      await tester.pump();

      expect(controller.page, 0);
      expect(
        find
            .byKey(const Key('daily_os_move_block_compact-arrange'))
            .hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets(
      'an in-flight reschedule blocks overlap and ignores stale rollback',
      (tester) async {
        _setView(tester, const Size(1280, 900));
        final gate = Completer<bool>();
        final attempts = <({DateTime start, DateTime end})>[];
        var editable = TimeBlock(
          id: 'serialized',
          title: 'Synchronize the penguin launch clocks',
          start: DateTime(2026, 5, 25, 9),
          end: DateTime(2026, 5, 25, 11),
          type: TimeBlockType.manual,
          state: TimeBlockState.drafted,
          category: _work,
        );

        DayTimeline timeline() => DayTimeline(
          draft: _draftWithBlocks(blocks: [editable]),
          onRescheduleBlock: (_, start, end) {
            attempts.add((start: start, end: end));
            return gate.future;
          },
          clock: () => DateTime(2026, 5, 25, 8),
        );

        await tester.pumpWidget(
          _wrap(timeline(), size: const Size(1280, 900)),
        );
        await tester.pump();
        await tester.tap(
          find.byKey(const Key('daily_os_timeline_arrange_toggle')),
        );
        await tester.pump();

        final move = tester.widget<GestureDetector>(
          find.byKey(const Key('daily_os_move_block_serialized')),
        );
        move.onVerticalDragStart!(DragStartDetails());
        move.onVerticalDragUpdate!(
          DragUpdateDetails(
            globalPosition: const Offset(0, 45),
            delta: const Offset(0, 45),
            primaryDelta: 45,
          ),
        );
        move.onVerticalDragEnd!(DragEndDetails());
        await tester.pump();

        expect(attempts, hasLength(1));
        expect(
          find.byKey(const Key('daily_os_move_block_serialized')),
          findsNothing,
        );

        move.onVerticalDragStart!(DragStartDetails());
        move.onVerticalDragUpdate!(
          DragUpdateDetails(
            globalPosition: const Offset(0, 90),
            delta: const Offset(0, 90),
            primaryDelta: 90,
          ),
        );
        move.onVerticalDragCancel!();
        move.onVerticalDragEnd!(DragEndDetails());
        await tester.pump();
        expect(attempts, hasLength(1));

        editable = editable.copyWith(
          start: DateTime(2026, 5, 25, 12),
          end: DateTime(2026, 5, 25, 14),
        );
        await tester.pumpWidget(
          _wrap(timeline(), size: const Size(1280, 900)),
        );
        await tester.pump();

        gate.complete(false);
        await tester.pump();
        await tester.pump();

        final rendered = tester.widget<DayBlock>(
          find.byKey(const Key('daily_os_day_block_serialized')),
        );
        expect(rendered.block.start, DateTime(2026, 5, 25, 12));
        expect(rendered.block.end, DateTime(2026, 5, 25, 14));
        expect(
          find.byKey(const Key('daily_os_move_block_serialized')),
          findsOneWidget,
        );
      },
    );

    testWidgets('cancelled and rejected drags restore the prior block bounds', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final attempts = <({DateTime start, DateTime end})>[];
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'rollback',
                  title: 'Keep the moon cheese refrigerated',
                  start: DateTime(2026, 5, 25, 9),
                  end: DateTime(2026, 5, 25, 11),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.drafted,
                  category: _work,
                ),
              ],
            ),
            onRescheduleBlock: (block, start, end) async {
              attempts.add((start: start, end: end));
              return false;
            },
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('daily_os_timeline_arrange_toggle')),
      );
      await tester.pump();

      final blockFinder = find.byKey(
        const Key('daily_os_day_block_rollback'),
      );
      final moveFinder = find.byKey(
        const Key('daily_os_move_block_rollback'),
      );
      final originalTop = tester.getTopLeft(blockFinder).dy;
      final moveGesture = tester.widget<GestureDetector>(moveFinder);
      moveGesture.onVerticalDragStart!(
        DragStartDetails(
          localPosition: Offset.zero,
        ),
      );
      moveGesture.onVerticalDragUpdate!(
        DragUpdateDetails(
          globalPosition: const Offset(0, 45),
          delta: const Offset(0, 45),
          primaryDelta: 45,
          localPosition: const Offset(0, 45),
        ),
      );
      await tester.pump();
      expect(tester.getTopLeft(blockFinder).dy, greaterThan(originalTop));
      moveGesture.onVerticalDragCancel!();
      await tester.pump();

      expect(tester.getTopLeft(blockFinder).dy, originalTop);
      expect(attempts, isEmpty);

      await tester.drag(moveFinder, const Offset(0, 45));
      await tester.pump();

      expect(attempts, hasLength(1));
      expect(attempts.single.start, DateTime(2026, 5, 25, 9, 30));
      expect(attempts.single.end, DateTime(2026, 5, 25, 11, 30));
      expect(tester.getTopLeft(blockFinder).dy, originalTop);
    });

    testWidgets('arrange handles snap, clamp, and ignore no-op gestures', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final attempts = <({DateTime start, DateTime end})>[];
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'clamped',
                  title: 'Protect the intergalactic fish reserve',
                  start: DateTime(2026, 5, 25, 9),
                  end: DateTime(2026, 5, 25, 11),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.drafted,
                  category: _work,
                ),
              ],
            ),
            onRescheduleBlock: (block, start, end) async {
              attempts.add((start: start, end: end));
              return false;
            },
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('daily_os_timeline_arrange_toggle')),
      );
      await tester.pump();

      GestureDetector detector(String key) => tester.widget<GestureDetector>(
        find.byKey(Key(key)),
      );

      Future<void> dragDetector(
        String key,
        double delta, {
        bool supplyPrimaryDelta = true,
      }) async {
        final gesture = detector(key);
        gesture.onVerticalDragStart!(DragStartDetails());
        gesture.onVerticalDragUpdate!(
          DragUpdateDetails(
            globalPosition: Offset(0, delta),
            delta: Offset(0, delta),
            primaryDelta: supplyPrimaryDelta ? delta : null,
          ),
        );
        gesture.onVerticalDragEnd!(DragEndDetails());
        await tester.pump();
      }

      await dragDetector('daily_os_resize_start_clamped', -2000);
      expect(attempts.last.start, DateTime(2026, 5, 25));
      expect(attempts.last.end, DateTime(2026, 5, 25, 11));

      await dragDetector('daily_os_resize_start_clamped', 2000);
      expect(attempts.last.start, DateTime(2026, 5, 25, 10, 45));
      expect(attempts.last.end, DateTime(2026, 5, 25, 11));

      await dragDetector('daily_os_resize_end_clamped', -2000);
      expect(attempts.last.start, DateTime(2026, 5, 25, 9));
      expect(attempts.last.end, DateTime(2026, 5, 25, 9, 15));

      await dragDetector('daily_os_resize_end_clamped', 2000);
      expect(attempts.last.start, DateTime(2026, 5, 25, 9));
      expect(attempts.last.end, DateTime(2026, 5, 26));

      await dragDetector('daily_os_move_block_clamped', -2000);
      expect(attempts.last.start, DateTime(2026, 5, 25));
      expect(attempts.last.end, DateTime(2026, 5, 25, 2));

      await dragDetector('daily_os_move_block_clamped', 2000);
      expect(attempts.last.start, DateTime(2026, 5, 25, 22));
      expect(attempts.last.end, DateTime(2026, 5, 26));

      final attemptCount = attempts.length;
      await dragDetector(
        'daily_os_move_block_clamped',
        0,
        supplyPrimaryDelta: false,
      );
      expect(attempts, hasLength(attemptCount));

      final unstartedMove = detector('daily_os_move_block_clamped');
      unstartedMove.onVerticalDragUpdate!(
        DragUpdateDetails(
          globalPosition: const Offset(0, 30),
          delta: const Offset(0, 30),
          primaryDelta: 30,
        ),
      );
      await tester.pump();
      expect(attempts, hasLength(attemptCount));

      await tester.tap(
        find.byKey(const Key('daily_os_timeline_arrange_toggle')),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('daily_os_move_block_clamped')),
        findsNothing,
      );
    });

    testWidgets('block body opens the editor with accessible alternatives', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final edited = <String>[];
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'standalone-editor',
                  title: 'Teach penguins spreadsheet etiquette',
                  start: DateTime(2026, 5, 25, 9),
                  end: DateTime(2026, 5, 25, 11),
                  type: TimeBlockType.manual,
                  state: TimeBlockState.drafted,
                  category: _work,
                ),
              ],
            ),
            onEditBlock: (block) => edited.add(block.id),
            clock: () => DateTime(2026, 5, 25, 8),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      await tester.tap(
        find.byKey(const Key('daily_os_day_block_standalone-editor')),
      );
      await tester.pump();
      expect(edited, ['standalone-editor']);

      final semantics = tester.getSemantics(
        find.byKey(const Key('daily_os_day_block_standalone-editor')),
      );
      expect(
        semantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      expect(
        semantics.getSemanticsData().customSemanticsActionIds,
        isNotEmpty,
      );
    });

    testWidgets('task-linked plan blocks render live task title updates', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);

      var task = TestTaskFactory.create(id: 'task-1', title: 'Live task name');
      when(() => mocks.journalDb.journalEntityById('task-1')).thenAnswer(
        (_) async => task,
      );

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'linked',
                  title: 'Stale planned title',
                  start: DateTime(2026, 5, 25, 8),
                  end: DateTime(2026, 5, 25, 9, 30),
                  type: TimeBlockType.ai,
                  state: TimeBlockState.drafted,
                  category: _work,
                  taskId: 'task-1',
                  reason: 'Backed by a task.',
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      expect(find.text('Live task name'), findsOneWidget);
      expect(find.text('Stale planned title'), findsNothing);

      task = TestTaskFactory.create(id: 'task-1', title: 'Renamed task');
      updates.add({'task-1'});
      await tester.idle();
      await tester.pump();
      await tester.idle();
      await tester.pump();

      expect(find.text('Renamed task'), findsOneWidget);
      expect(find.text('Live task name'), findsNothing);
    });

    testWidgets('task-linked plan blocks render live category edits', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      final updates = StreamController<Set<String>>.broadcast();
      addTearDown(updates.close);
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => updates.stream);

      final task = TestTaskFactory.create(
        id: 'task-1',
        title: 'Feed the penguins',
        categoryId: 'cat-work',
      );
      var category = CategoryTestUtils.createTestCategory(
        id: 'cat-work',
        name: 'Work',
        color: '#4F9DDE',
      );
      when(() => mocks.journalDb.journalEntityById('task-1')).thenAnswer(
        (_) async => task,
      );
      when(() => mocks.journalDb.getCategoryById('cat-work')).thenAnswer(
        (_) async => category,
      );

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'linked',
                  title: 'Stale planned title',
                  start: DateTime(2026, 5, 25, 8),
                  end: DateTime(2026, 5, 25, 9, 30),
                  type: TimeBlockType.ai,
                  state: TimeBlockState.drafted,
                  category: _work,
                  taskId: 'task-1',
                  reason: 'Backed by a task.',
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      Color dashedColor() =>
          tester.widget<DsDashedBorder>(find.byType(DsDashedBorder)).color;
      final workColor = dashedColor();

      category = category.copyWith(
        name: 'Penguin Logistics',
        color: '#A855F7',
      );
      updates.add({categoriesNotification});
      await tester.idle();
      await tester.pump();
      await tester.idle();
      await tester.pump();

      expect(dashedColor(), isNot(workColor));
      expect(
        dashedColor(),
        categoryColorFromHex('A855F7').withValues(
          alpha: timelinePlannedOutlineAlpha(
            isLight:
                Theme.of(tester.element(find.byType(DayTimeline))).brightness ==
                Brightness.light,
          ),
        ),
      );
    });

    testWidgets('task-linked plan blocks show fallback when task is missing', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 900));
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(
              blocks: [
                TimeBlock(
                  id: 'linked-missing',
                  title: 'Stale planned title',
                  start: DateTime(2026, 5, 25, 8),
                  end: DateTime(2026, 5, 25, 9, 30),
                  type: TimeBlockType.ai,
                  state: TimeBlockState.drafted,
                  category: _work,
                  taskId: 'missing-task',
                  reason: 'Backed by a task.',
                ),
              ],
            ),
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();
      await tester.pump();

      final messages = tester.element(find.byType(DayTimeline)).messages;
      expect(
        find.text(messages.conflictDetailEntryNotFoundTitle),
        findsOneWidget,
      );
      expect(find.text('Stale planned title'), findsNothing);
    });

    testWidgets('EnergyBand low and secondWind levels render', (tester) async {
      _setView(tester, const Size(1280, 900));

      final day = DateTime(2026, 5, 25);
      DateTime at(int h, int m) => day.add(Duration(hours: h, minutes: m));

      final draft = DraftPlan(
        dayDate: day,
        blocks: [
          _timeBlock(
            id: 'b1',
            title: 'Anchor block',
            startHour: 8,
            endHour: 9,
          ),
        ],
        bands: [
          EnergyBand(
            start: at(6, 0),
            end: at(8, 0),
            level: EnergyLevel.low,
            label: 'LOW ENERGY',
          ),
          EnergyBand(
            start: at(14, 0),
            end: at(16, 0),
            level: EnergyLevel.secondWind,
            label: 'SECOND WIND',
          ),
        ],
        capacityMinutes: 480,
        scheduledMinutes: 60,
      );

      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: draft,
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: const Size(1280, 900),
        ),
      );
      await tester.pump();

      // Both bands are rendered as Semantics labels (IgnorePointer with Semantics).
      expect(find.bySemanticsLabel('LOW ENERGY'), findsOneWidget);
      expect(find.bySemanticsLabel('SECOND WIND'), findsOneWidget);
    });

    testWidgets(
      'block subtitle shows session index and location when present',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        final day = DateTime(2026, 5, 25);
        final block = TimeBlock(
          id: 'session-block',
          title: 'Session work',
          start: day.add(const Duration(hours: 9)),
          end: day.add(const Duration(hours: 10, minutes: 30)),
          type: TimeBlockType.ai,
          state: TimeBlockState.drafted,
          category: _work,
          sessionIndex: 2,
          sessionTotal: 3,
          location: 'Office',
        );

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(blocks: [block]),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        final messages = tester.element(find.byType(DayTimeline)).messages;
        final sessionLabel = messages.dailyOsNextTimelineSessionOf(2, 3);
        // The subtitle combines time range, session label and location.
        expect(
          find.textContaining(sessionLabel),
          findsOneWidget,
        );
        expect(find.textContaining('Office'), findsOneWidget);
      },
    );

    testWidgets(
      'block subtitle covers the bare-range and session-only branches',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        final day = DateTime(2026, 5, 25);
        final bare = TimeBlock(
          id: 'bare-block',
          title: 'Bare work',
          start: day.add(const Duration(hours: 9)),
          end: day.add(const Duration(hours: 10, minutes: 30)),
          type: TimeBlockType.ai,
          state: TimeBlockState.drafted,
          category: _work,
        );
        final sessionOnly = TimeBlock(
          id: 'session-only-block',
          title: 'Session-only work',
          start: day.add(const Duration(hours: 12)),
          end: day.add(const Duration(hours: 13)),
          type: TimeBlockType.ai,
          state: TimeBlockState.drafted,
          category: _work,
          sessionIndex: 1,
          sessionTotal: 2,
        );

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(blocks: [bare, sessionOnly]),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        final messages = tester.element(find.byType(DayTimeline)).messages;
        final sessionLabel = messages.dailyOsNextTimelineSessionOf(1, 2);

        // No session, no location: the subtitle is exactly the time range.
        expect(find.text('09:00\u201310:30'), findsOneWidget);
        // Session but no location: range + session label, nothing more.
        expect(
          find.text('12:00\u201313:00 \u00b7 $sessionLabel'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'clusters near the start/end of the day are merged into visible regions '
      'to avoid tiny gaps',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        // A block starting at hour 1 (< gapThreshold=4 from hour 0) means the
        // leading cluster should be extended back to hour 0.
        // Similarly a block ending at hour 22 (< 4 from hour 24) merges end.
        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draftWithBlocks(
                blocks: [
                  _timeBlock(
                    id: 'early',
                    title: 'Early block',
                    startHour: 1,
                    endHour: 2,
                  ),
                  _timeBlock(
                    id: 'late',
                    title: 'Late block',
                    startHour: 22,
                    endHour: 23,
                  ),
                ],
              ),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        // When the gap between start(0) and cluster.startHour(1) is < 4,
        // the cluster is extended back to 0, so the "0" label should show.
        expect(find.text('0'), findsOneWidget);
        // When the gap between cluster.endHour(23) and end(24) is < 4,
        // the cluster is extended to 24, so the "24" end label should show.
        expect(find.text('24'), findsOneWidget);
      },
    );

    testWidgets(
      'without an injected clock the now-line tracks the real clock and the '
      'per-minute timer keeps it mounted across a tick',
      (tester) async {
        _setView(tester, const Size(1280, 1200));

        // Deliberate exception to the deterministic-dates rule: this test
        // covers the no-injected-clock FALLBACK branch, so touching the real
        // clock is the point. The widget's fallback reads the raw wall clock
        // (`DateTime.now`), so we use `clock.now()` here — which is the same
        // wall clock outside a `withClock` zone — to satisfy the no-bare-
        // `DateTime.now()` test rule while still placing the draft on the real
        // calendar day so the now-line falls inside the window. Assertions read
        // the rendered badge back from the tree so a minute rollover mid-test
        // cannot flake.
        final wallNow = clock.now();
        final today = DateTime(wallNow.year, wallNow.month, wallNow.day);
        final draft = DraftPlan(
          dayDate: today,
          blocks: [
            TimeBlock(
              id: 'anchor',
              title: 'Anchor block',
              start: today.add(const Duration(hours: 8)),
              end: today.add(const Duration(hours: 9)),
              type: TimeBlockType.ai,
              state: TimeBlockState.drafted,
              category: _work,
              reason: 'Window selected for focused work.',
            ),
          ],
          bands: const [],
          capacityMinutes: 480,
          scheduledMinutes: 60,
        );

        await tester.pumpWidget(_wrap(DayTimeline(draft: draft)));
        await tester.pump();

        // The teal now-badge (semibold, on-interactive ink) carries the live
        // HH:mm. Read it back from the tree instead of recomputing, so a
        // minute rollover mid-test cannot make the assertion flaky.
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final badgeInk = tokens.colors.text.onInteractiveAlert;
        Finder nowBadge() => find.byWidgetPredicate(
          (w) =>
              w is Text &&
              w.style?.color == badgeInk &&
              w.style?.fontWeight == tokens.typography.weight.semiBold,
        );

        expect(nowBadge(), findsOneWidget);
        final labelBefore = tester.widget<Text>(nowBadge()).data;
        expect(labelBefore, isNotNull);
        // Looks like a clock value, e.g. 14:07.
        expect(RegExp(r'^\d{2}:\d{2}$').hasMatch(labelBefore!), isTrue);

        // Advance fake time past a full minute so the scheduled Timer fires.
        // The callback re-reads DateTime.now(), calls setState, and reschedules
        // (lines covering the timer body). The widget must stay mounted and the
        // now-line must survive the rebuild.
        await tester.pump(const Duration(minutes: 1));

        expect(find.text('Anchor block'), findsOneWidget);
        // The timer callback reads the *real* clock, not the test binding's,
        // so a run that straddles local midnight legitimately moves "now"
        // outside this draft's day and retires the badge. Assert the badge
        // only while the wall clock is still on the day the draft was built
        // for; the survives-a-tick property is carried by the block above and
        // the mounted check below either way.
        final wallAfter = clock.now();
        final sameDay =
            DateTime(wallAfter.year, wallAfter.month, wallAfter.day) == today;
        expect(nowBadge(), sameDay ? findsOneWidget : findsNothing);
        expect(find.byType(DayTimeline), findsOneWidget);

        // Dispose cancels the live (rescheduled) timer; a leaked timer would
        // fail the test, proving the reschedule produced a cancellable timer.
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'wide layout horizontal pinch-out switches both → paged comparison mode',
      (tester) async {
        _setView(tester, const Size(1280, 900));

        await tester.pumpWidget(
          _wrap(
            DayTimeline(
              draft: _draft(),
              clock: () => DateTime(2026, 5, 25, 9, 15),
            ),
            size: const Size(1280, 900),
          ),
        );
        await tester.pump();

        // Wide screen (>= desktop breakpoint) defaults to side-by-side "both".
        expect(find.byType(PageView), findsNothing);

        final center = tester.getCenter(find.byType(DayTimeline));
        final firstFinger = await tester.createGesture(pointer: 301);
        final secondFinger = await tester.createGesture(pointer: 302);

        // Fingers start close, then spread far apart horizontally so
        // horizontalScale > 1.08 (pinch-out) and the horizontal axis dominates.
        await firstFinger.down(center.translate(-10, 0));
        await secondFinger.down(center.translate(10, 0));
        await tester.pump();

        await firstFinger.moveTo(center.translate(-200, 0));
        await secondFinger.moveTo(center.translate(200, 0));
        await tester.pump();

        await firstFinger.up();
        await secondFinger.up();
        await tester.pump();

        // Pinch-out collapses the side-by-side view back to the paged carousel.
        expect(find.byType(PageView), findsOneWidget);
        final messages = tester.element(find.byType(DayTimeline)).messages;
        expect(
          find.text(messages.dailyOsNextTimelineBothLanes),
          findsOneWidget,
        );
      },
    );
  });

  group('DayTimeline paint', () {
    Future<DsTokens> pumpAt(WidgetTester tester, DateTime now) async {
      _setView(tester, const Size(1280, 1200));
      await tester.pumpWidget(
        _wrap(DayTimeline(draft: _draft(), clock: () => now)),
      );
      await tester.pump();
      return tester.element(find.byType(DayTimeline)).designTokens;
    }

    testWidgets('the now-line is teal, not an alarm', (tester) async {
      final tokens = await pumpAt(tester, DateTime(2026, 5, 25, 11, 7));

      final lines = tester.widgetList<ColoredBox>(
        find.descendant(
          of: find.byType(NowLine),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(lines, isNotEmpty);
      for (final line in lines) {
        expect(line.color, tokens.colors.interactive.enabled);
      }
    });

    testWidgets('the now time sits in a teal pill in on-interactive ink', (
      tester,
    ) async {
      final tokens = await pumpAt(tester, DateTime(2026, 5, 25, 11, 7));

      final label = find.text('11:07');
      expect(label, findsOneWidget);
      expect(
        tester.widget<Text>(label).style?.color,
        tokens.colors.text.onInteractiveAlert,
      );
      final pill = tester.widget<Container>(
        find.ancestor(of: label, matching: find.byType(Container)).first,
      );
      final decoration = pill.decoration! as BoxDecoration;
      expect(decoration.color, tokens.colors.interactive.enabled);
      expect(
        decoration.borderRadius,
        BorderRadius.circular(tokens.radii.badgesPills),
      );
    });

    testWidgets('hour lines are decorative hairlines', (tester) async {
      final tokens = await pumpAt(tester, DateTime(2026, 5, 25, 11, 7));

      final hairlines = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) => c.color == tokens.colors.decorative.level01);
      expect(hairlines, isNotEmpty);
      expect(
        tester
            .widgetList<Container>(find.byType(Container))
            .where(
              (c) =>
                  c.color ==
                  tokens.colors.text.lowEmphasis.withValues(alpha: 0.10),
            ),
        isEmpty,
      );
    });
  });

  group('formatTimelineHourLabel', () {
    Future<BuildContext> contextFor(
      WidgetTester tester, {
      required bool use24Hour,
    }) async {
      late BuildContext captured;
      await tester.pumpWidget(
        makeTestableWidget2(
          Builder(
            builder: (context) {
              captured = context;
              return const SizedBox.shrink();
            },
          ),
          mediaQueryData: MediaQueryData(alwaysUse24HourFormat: use24Hour),
        ),
      );
      return captured;
    }

    testWidgets('a 24-hour device reads the bare hour, 24 for the end', (
      tester,
    ) async {
      final context = await contextFor(tester, use24Hour: true);

      expect(formatTimelineHourLabel(context, 0), '0');
      expect(formatTimelineHourLabel(context, 9), '9');
      expect(formatTimelineHourLabel(context, 13), '13');
      expect(formatTimelineHourLabel(context, 24), '24');
    });

    testWidgets('a 12-hour device reads the hour and its half of the day', (
      tester,
    ) async {
      final context = await contextFor(tester, use24Hour: false);

      expect(formatTimelineHourLabel(context, 0), '12 AM');
      expect(formatTimelineHourLabel(context, 9), '9 AM');
      expect(formatTimelineHourLabel(context, 12), '12 PM');
      expect(formatTimelineHourLabel(context, 13), '1 PM');
      // The end of the day: its place at the bottom of the rail tells it
      // from the midnight at the top.
      expect(formatTimelineHourLabel(context, 24), '12 AM');
    });

    testWidgets('every hour of the day has one well-formed label per clock', (
      tester,
    ) async {
      final h24 = await contextFor(tester, use24Hour: true);
      final labels24 = [
        for (var hour = 0; hour <= 24; hour++)
          formatTimelineHourLabel(h24, hour),
      ];
      expect(labels24, [for (var hour = 0; hour <= 24; hour++) '$hour']);

      final h12 = await contextFor(tester, use24Hour: false);
      for (var hour = 0; hour <= 24; hour++) {
        expect(
          formatTimelineHourLabel(h12, hour),
          matches(RegExp(r'^(1[0-2]|[1-9]) (AM|PM)$')),
        );
      }
    });

    testWidgets('a wrap-around hour is read modulo 24', (tester) async {
      final context = await contextFor(tester, use24Hour: true);

      expect(formatTimelineHourLabel(context, 25), '1');
    });
  });

  group('DayBlock height tiers', () {
    TimeBlock incident({int minutes = 22}) => TimeBlock(
      id: 'tier-probe',
      title: 'Production incident triage',
      start: DateTime(2026, 5, 25, 10, 40),
      end: DateTime(2026, 5, 25, 10, 40 + minutes),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: _work,
    );

    Widget tierHarness({
      required double height,
      double textScale = 1.0,
      bool tracked = true,
    }) => _wrap(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(1280, 1200),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Center(
          child: SizedBox(
            height: height,
            width: 240,
            child: DayBlock(block: incident(), tracked: tracked),
          ),
        ),
      ),
    );

    testWidgets(
      'a 22px block at default text scale keeps a FITTED title — the '
      'canonical short incident stays information, not just color',
      (tester) async {
        _setView(tester, const Size(1280, 1200));
        await tester.pumpWidget(tierHarness(height: 22));
        await tester.pump();

        final title = find.text('Production incident triage');
        expect(title, findsOneWidget);
        // Content area = 22 − 2×step2 vertical padding = 14px; the fitted
        // scaler shrinks the caption line to fit — never shears it.
        expect(tester.getSize(title).height, lessThanOrEqualTo(14.01));
      },
    );

    testWidgets(
      'the sliver line reads at full strength when recorded and recedes a '
      'step when only planned',
      (tester) async {
        _setView(tester, const Size(1280, 1200));
        Color? titleColor() => tester
            .widget<Text>(find.text('Production incident triage'))
            .style
            ?.color;

        await tester.pumpWidget(tierHarness(height: 22));
        await tester.pump();
        final tokens = tester.element(find.byType(DayBlock)).designTokens;
        expect(titleColor(), tokens.colors.text.highEmphasis);

        await tester.pumpWidget(tierHarness(height: 22, tracked: false));
        await tester.pump();
        expect(titleColor(), tokens.colors.text.mediumEmphasis);
      },
    );

    testWidgets('a micro block renders fill + stripe only (no text)', (
      tester,
    ) async {
      _setView(tester, const Size(1280, 1200));
      await tester.pumpWidget(tierHarness(height: 16));
      await tester.pump();

      // 16 − 8 padding = 8px content < 3/4 caption line → no glyphs; the
      // DayBlock Semantics label still carries the title.
      expect(find.text('Production incident triage'), findsNothing);
    });

    testWidgets(
      'at 2.0x text the sliver line still fits its box (no shearing)',
      (tester) async {
        _setView(tester, const Size(1280, 1200));
        await tester.pumpWidget(tierHarness(height: 36, textScale: 2));
        await tester.pump();

        final title = find.text('Production incident triage');
        expect(title, findsOneWidget);
        // Content area = 36 − 8 = 28px; the fitted line must not exceed it.
        expect(tester.getSize(title).height, lessThanOrEqualTo(28.01));
      },
    );
  });

  group('DayTimeline isRedacted', () {
    testWidgets('a redacted block keeps its slot but shows no text, no '
        'category colour and no interaction', (tester) async {
      _setView(tester, const Size(1280, 1200));
      final navigated = <String>[];
      beamToNamedOverride = navigated.add;
      final secret = _timeBlock(
        id: 'secret',
        title: 'Secret meeting',
        startHour: 9,
        endHour: 10,
        taskId: 'task-secret',
      );
      final open = _timeBlock(
        id: 'open',
        title: 'Open work',
        startHour: 11,
        endHour: 12,
      );
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(blocks: [secret, open]),
            isRedacted: (block) => block.id == 'secret',
          ),
        ),
      );
      await tester.pump();

      // Same slot, nothing inside.
      final secretFinder = find.byKey(const Key('daily_os_day_block_secret'));
      expect(secretFinder, findsOneWidget);
      expect(find.text('Secret meeting'), findsNothing);
      expect(
        find.descendant(of: secretFinder, matching: find.byType(Text)),
        findsNothing,
      );
      expect(
        find.descendant(of: secretFinder, matching: find.byType(InkWell)),
        findsNothing,
      );
      final slab = tester.widget<DecoratedBox>(
        find
            .descendant(of: secretFinder, matching: find.byType(DecoratedBox))
            .first,
      );
      final tokens = tester.element(secretFinder).designTokens;
      expect(
        (slab.decoration as BoxDecoration).color,
        tokens.colors.background.level03,
      );
      // A tap goes nowhere — no task navigation for a hidden block.
      await tester.tap(secretFinder);
      await tester.pump();
      expect(navigated, isEmpty);
      // The accessible name never carries the title either.
      expect(
        tester.getSemantics(secretFinder).label,
        isNot(contains('Secret meeting')),
      );

      // The sibling is untouched.
      expect(find.text('Open work'), findsOneWidget);
    });
  });

  group('DayTimeline overlapping blocks', () {
    TimeBlock tracked(
      String id, {
      required (int, int) from,
      required (int, int) to,
      String? taskId,
    }) => TimeBlock(
      id: 'actual:$id',
      title: id,
      start: DateTime(2026, 5, 25, from.$1, from.$2),
      end: DateTime(2026, 5, 25, to.$1, to.$2),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: _work,
      taskId: taskId,
    );

    Future<void> pumpTimeline(
      WidgetTester tester, {
      List<TimeBlock> planned = const [],
      List<TimeBlock> actual = const [],
      double pxPerMinute = 1.0,
      double textScale = 1.0,
      bool Function(TimeBlock block)? isRedacted,
    }) async {
      _setView(tester, const Size(1280, 1200));
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: DayTimeline(
                draft: _draftWithBlocks(blocks: planned),
                actualBlocks: actual,
                pxPerMinute: pxPerMinute,
                isRedacted: isRedacted,
                clock: () => DateTime(2026, 5, 25, 9, 15),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder block(String id) => find.byKey(Key('daily_os_day_block_$id'));

    Border? seamOf(WidgetTester tester, String id) {
      final ink = tester.widget<Ink>(
        find.descendant(of: block(id), matching: find.byType(Ink)),
      );
      return (ink.decoration! as BoxDecoration).border as Border?;
    }

    testWidgets(
      'an interruption sits inset on top of the session it falls in, and '
      'each keeps its own tap',
      (tester) async {
        final navigated = <String>[];
        beamToNamedOverride = navigated.add;
        await pumpTimeline(
          tester,
          actual: [
            tracked('session', from: (15, 0), to: (18, 0), taskId: 'billing'),
            tracked('call', from: (16, 0), to: (16, 30), taskId: 'friend'),
          ],
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final session = tester.getRect(block('actual:session'));
        final call = tester.getRect(block('actual:call'));

        // Inset by one step on the left, flush with the session on the right,
        // and below the session's title row — the readable height the peer
        // window is derived from.
        expect(call.left, closeTo(session.left + tokens.spacing.step5, 0.01));
        expect(call.right, closeTo(session.right, 0.01));
        expect(
          call.top,
          greaterThanOrEqualTo(
            session.top +
                minimumReadableBlockHeight(
                  tokens,
                  textScaler: TextScaler.noScaling,
                ),
          ),
        );

        // The call is painted above the session, so its body is its own …
        await tester.tapAt(call.center);
        await tester.pump();
        expect(navigated, ['/tasks/friend']);
        // … while the session's gutter beside it, and its title above it,
        // still open the session.
        await tester.tapAt(Offset(session.left + 4, call.center.dy));
        await tester.pump();
        await tester.tapAt(Offset(session.center.dx, session.top + 8));
        await tester.pump();
        expect(navigated, [
          '/tasks/friend',
          '/tasks/billing',
          '/tasks/billing',
        ]);
      },
    );

    testWidgets(
      'sessions started the same minute share the lane side by side',
      (
        tester,
      ) async {
        await pumpTimeline(
          tester,
          actual: [
            tracked('standup', from: (9, 0), to: (10, 0)),
            tracked('coffee', from: (9, 0), to: (9, 30)),
          ],
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final lane = tester.getRect(
          find.byKey(const Key('daily_os_timeline_actual_pane')),
        );
        final standup = tester.getRect(block('actual:standup'));
        final coffee = tester.getRect(block('actual:coffee'));

        // Longest first, from the left gutter; the shorter one ends at the
        // right gutter; one gap between them; equal widths.
        expect(standup.left, closeTo(lane.left + tokens.spacing.step3, 0.01));
        expect(coffee.right, closeTo(lane.right - tokens.spacing.step3, 0.01));
        expect(
          coffee.left - standup.right,
          closeTo(tokens.spacing.step2, 0.01),
        );
        expect(coffee.width, closeTo(standup.width, 0.01));
        // Neither sits on the other, so neither draws a seam.
        expect(seamOf(tester, 'actual:standup'), isNull);
        expect(seamOf(tester, 'actual:coffee'), isNull);
      },
    );

    testWidgets(
      'a raised block draws a seam in the canvas colour; the floor block '
      'draws none',
      (tester) async {
        await pumpTimeline(
          tester,
          actual: [
            tracked('session', from: (15, 0), to: (18, 0)),
            tracked('call', from: (16, 0), to: (16, 30)),
          ],
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;

        expect(seamOf(tester, 'actual:session'), isNull);
        final seam = seamOf(tester, 'actual:call');
        expect(seam, isNotNull);
        expect(seam!.top.color, tokens.colors.background.level01);
        expect(seam.top.width, tokens.spacing.step1 / 2);
      },
    );

    testWidgets(
      'zooming out widens the peer window and turns a cascade into columns',
      (tester) async {
        final actual = [
          tracked('session', from: (15, 0), to: (18, 0)),
          tracked('call', from: (15, 30), to: (16, 0)),
        ];

        // 28 px readable height at 1 px/min → a 28-minute window: 30 minutes
        // in, the call is raised and inset.
        await pumpTimeline(tester, actual: actual);
        var session = tester.getRect(block('actual:session'));
        var call = tester.getRect(block('actual:call'));
        expect(call.left, greaterThan(session.left));
        expect(call.right, closeTo(session.right, 0.01));

        // At 0.55 px/min the same 28 px take 51 minutes, so 30 minutes in
        // the session's title has no room yet: the two become columns.
        await pumpTimeline(tester, actual: actual, pxPerMinute: 0.55);
        session = tester.getRect(block('actual:session'));
        call = tester.getRect(block('actual:call'));
        expect(call.left, greaterThanOrEqualTo(session.right));
        expect(seamOf(tester, 'actual:call'), isNull);
      },
    );

    testWidgets(
      'a block raised above the right-hand peer is measured from that peer, '
      'so its stripe stays and the left-hand peer is untouched',
      (tester) async {
        await pumpTimeline(
          tester,
          actual: [
            tracked('short', from: (9, 0), to: (9, 30)),
            tracked('long', from: (9, 10), to: (12, 0)),
            tracked('call', from: (10, 0), to: (10, 30)),
          ],
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final lane = tester.getRect(
          find.byKey(const Key('daily_os_timeline_actual_pane')),
        );
        final short = tester.getRect(block('actual:short'));
        final long = tester.getRect(block('actual:long'));
        final call = tester.getRect(block('actual:call'));

        // `short` and `long` are peers: left and right column. Only `long`
        // still runs at 10:00, so the call rises above it alone — indented
        // from the right column's edge, not the lane's — and runs to the
        // lane's right gutter.
        expect(long.left, greaterThan(short.right));
        expect(call.left, closeTo(long.left + tokens.spacing.step5, 0.01));
        expect(call.right, closeTo(lane.right - tokens.spacing.step3, 0.01));
        expect(call.left, greaterThan(short.right));
      },
    );

    testWidgets(
      'larger text widens the peer window, so a block that would be raised '
      'at default scale becomes a column at 2x',
      (tester) async {
        final actual = [
          tracked('session', from: (15, 0), to: (18, 0)),
          tracked('call', from: (15, 30), to: (16, 0)),
        ];

        // 20 px line + 8 px padding = 28 minutes at 1 px/min: raised.
        await pumpTimeline(tester, actual: actual);
        var session = tester.getRect(block('actual:session'));
        var call = tester.getRect(block('actual:call'));
        expect(call.left, greaterThan(session.left));
        expect(call.right, closeTo(session.right, 0.01));

        // At 2x the title line is 40 px, the window 48 minutes: 30 minutes
        // in, the session's title still needs the room, so they are columns.
        await pumpTimeline(tester, actual: actual, textScale: 2);
        session = tester.getRect(block('actual:session'));
        call = tester.getRect(block('actual:call'));
        expect(call.left, greaterThanOrEqualTo(session.right));
        expect(seamOf(tester, 'actual:call'), isNull);
      },
    );

    testWidgets('the planned lane resolves overlaps the same way', (
      tester,
    ) async {
      await pumpTimeline(
        tester,
        planned: [
          _timeBlock(id: 'focus', title: 'Focus', startHour: 9, endHour: 11),
          _timeBlock(id: 'sync', title: 'Sync', startHour: 10, endHour: 11),
        ],
      );
      final tokens = tester.element(find.byType(DayTimeline)).designTokens;
      final focus = tester.getRect(block('focus'));
      final sync = tester.getRect(block('sync'));

      expect(sync.left, closeTo(focus.left + tokens.spacing.step5, 0.01));
      expect(sync.right, closeTo(focus.right, 0.01));
      expect(seamOf(tester, 'sync'), isNotNull);
      expect(seamOf(tester, 'focus'), isNull);
    });

    test('a non-positive zoom is refused, because the peer window divides '
        'by it', () {
      expect(
        () => DayTimeline(draft: _draft(), pxPerMinute: 0),
        throwsAssertionError,
      );
    });

    testWidgets(
      'a redacted raised block keeps its seam so the layering survives '
      'lockdown',
      (tester) async {
        await pumpTimeline(
          tester,
          actual: [
            tracked('session', from: (15, 0), to: (18, 0)),
            tracked('secret', from: (16, 0), to: (16, 30)),
          ],
          isRedacted: (block) => block.id == 'actual:secret',
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final session = tester.getRect(block('actual:session'));
        final secret = tester.getRect(block('actual:secret'));

        expect(secret.left, closeTo(session.left + tokens.spacing.step5, 0.01));
        final slab = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: block('actual:secret'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final decoration = slab.decoration as BoxDecoration;
        expect(decoration.color, tokens.colors.background.level03);
        expect(
          (decoration.border! as Border).top.color,
          tokens.colors.background.level01,
        );
        expect(find.text('secret'), findsNothing);
      },
    );
  });

  group('DayBlock category stripe', () {
    const blockSize = Size(240, 60);
    const rasterKey = Key('stripe-raster-boundary');

    TimeBlock recorded() => TimeBlock(
      id: 'stripe-probe',
      title: 'Recorded session',
      start: DateTime(2026, 5, 25, 9),
      end: DateTime(2026, 5, 25, 10),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: _work,
    );

    Finder stripe() =>
        find.byKey(const Key('daily_os_block_stripe_stripe-probe'));

    /// Renders one block alone over the canvas colour. The boundary is what
    /// [rasterise] reads back, so a test can say what a pixel at the card's
    /// edge actually is rather than what widget sits there.
    Future<void> pumpBlock(
      WidgetTester tester, {
      bool raised = false,
      bool redacted = false,
    }) async {
      _setView(tester, const Size(400, 200));
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Center(
              child: RepaintBoundary(
                key: rasterKey,
                child: ColoredBox(
                  color: context.designTokens.colors.background.level01,
                  child: SizedBox.fromSize(
                    size: blockSize,
                    child: DayBlock(
                      block: recorded(),
                      tracked: true,
                      raised: raised,
                      redacted: redacted,
                    ),
                  ),
                ),
              ),
            ),
          ),
          size: const Size(400, 200),
        ),
      );
      await tester.pump();
    }

    Future<({Uint8List bytes, int width})> rasterise(
      WidgetTester tester,
    ) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(rasterKey),
      );
      late final Uint8List bytes;
      late final int width;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        width = image.width;
        // Raw RGBA is the default byte layout: four bytes per pixel, rows
        // top to bottom.
        final data = await image.toByteData();
        bytes = data!.buffer.asUint8List();
        image.dispose();
      });
      return (bytes: bytes, width: width);
    }

    Color pixel(({Uint8List bytes, int width}) raster, int x, int y) {
      final i = (y * raster.width + x) * 4;
      return Color.fromARGB(
        raster.bytes[i + 3],
        raster.bytes[i],
        raster.bytes[i + 1],
        raster.bytes[i + 2],
      );
    }

    testWidgets(
      "the stripe is one spacing step wide, sits under the card's rounded "
      'clip and carries the full category colour on a tracked block',
      (tester) async {
        await pumpBlock(tester);
        final tokens = tester.element(stripe()).designTokens;

        expect(tester.getSize(stripe()).width, tokens.spacing.step1);
        expect(
          tester.widget<ColoredBox>(stripe()).color,
          categoryColorFromHex(_work.colorHex),
        );
        final clip = tester.widget<ClipRRect>(
          find.ancestor(of: stripe(), matching: find.byType(ClipRRect)).first,
        );
        expect(clip.borderRadius, BorderRadius.circular(tokens.radii.m));
      },
    );

    testWidgets(
      'the stripe follows the corner arc: outside the arc the pixel is '
      'canvas, along the straight edge it is the category colour',
      (tester) async {
        await pumpBlock(tester);
        final tokens = tester.element(stripe()).designTokens;
        final canvas = tokens.colors.background.level01;
        final category = categoryColorFromHex(_work.colorHex);
        final raster = await rasterise(tester);

        // Column 1 is inside the 12 px corner arc's cut-out at row 4 and
        // row 55 — the old bar painted its colour there — and inside the
        // stripe half-way down.
        expect(pixel(raster, 1, 4), canvas);
        expect(pixel(raster, 1, 55), canvas);
        expect(pixel(raster, 1, 30), category);
        expect(pixel(raster, 0, 30), category);
      },
    );

    testWidgets(
      "a raised block's stripe starts right inside its seam, with no sliver "
      'of fill between them',
      (tester) async {
        await pumpBlock(tester, raised: true);
        final tokens = tester.element(stripe()).designTokens;
        final canvas = tokens.colors.background.level01;
        final category = categoryColorFromHex(_work.colorHex);
        final raster = await rasterise(tester);

        // The hairline takes column 0; the stripe takes columns 1 and 2.
        // `Ink` insets its child by the border on its own — a padding on
        // top of that pushed the stripe to column 2 and left column 1 as
        // fill.
        expect(pixel(raster, 0, 30), canvas);
        expect(pixel(raster, 1, 30), category);
        expect(pixel(raster, 2, 30), category);
        expect(pixel(raster, 1, 4), canvas);
      },
    );

    for (final redacted in [false, true]) {
      testWidgets(
        "a raised ${redacted ? 'redacted slab' : 'block'} clips its content "
        "at the seam's inner edge, concentric with the hairline",
        (tester) async {
          await pumpBlock(tester, raised: true, redacted: redacted);
          final tokens = tester.element(stripe()).designTokens;

          // The content box is inset by the 1 px seam, so its clip radius is
          // the card's radius less that width — the inner edge of a uniform
          // border — not the card's full radius on the smaller box.
          final seamWidth = tokens.spacing.step1 / 2;
          final clip = find
              .ancestor(of: stripe(), matching: find.byType(ClipRRect))
              .first;
          expect(
            tester.widget<ClipRRect>(clip).borderRadius,
            BorderRadius.circular(tokens.radii.m - seamWidth),
          );
          expect(
            tester.getRect(clip),
            tester.getRect(find.byType(DayBlock)).deflate(seamWidth),
          );
        },
      );
    }

    testWidgets("a raised redacted slab's stripe starts inside its seam too", (
      tester,
    ) async {
      await pumpBlock(tester, raised: true, redacted: true);
      final tokens = tester.element(stripe()).designTokens;
      final canvas = tokens.colors.background.level01;
      final slab = tokens.colors.background.level03;
      final raster = await rasterise(tester);

      // `DecoratedBox` does not inset by its border, so the slab pads by
      // hand: seam in column 0, the neutral wash from column 1.
      expect(pixel(raster, 0, 30), canvas);
      expect(pixel(raster, 1, 30), isNot(canvas));
      expect(pixel(raster, 1, 30), isNot(slab));
      expect(pixel(raster, 3, 30), slab);
    });

    testWidgets('the redacted slab clips its neutral stripe the same way', (
      tester,
    ) async {
      await pumpBlock(tester, redacted: true);
      final tokens = tester.element(stripe()).designTokens;
      final canvas = tokens.colors.background.level01;
      final raster = await rasterise(tester);

      expect(tester.getSize(stripe()).width, tokens.spacing.step1);
      final clip = tester.widget<ClipRRect>(
        find.ancestor(of: stripe(), matching: find.byType(ClipRRect)).first,
      );
      expect(clip.borderRadius, BorderRadius.circular(tokens.radii.m));
      // No category colour on a redacted block: a neutral wash over the
      // slab, still cut to the corner.
      expect(pixel(raster, 1, 4), canvas);
      expect(pixel(raster, 1, 30), isNot(canvas));
      expect(pixel(raster, 1, 30), isNot(categoryColorFromHex(_work.colorHex)));
    });
  });

  group('DayTimeline block cues', () {
    final day = DateTime(2026, 5, 25);
    TimeBlock block(
      String id,
      int startHour,
      int startMinute,
      int minutes, {
      TimeBlockState state = TimeBlockState.drafted,
      TimeBlockType type = TimeBlockType.manual,
      String? reason,
    }) {
      final start = day.add(Duration(hours: startHour, minutes: startMinute));
      return TimeBlock(
        id: id,
        title: 'Block $id',
        start: start,
        end: start.add(Duration(minutes: minutes)),
        type: type,
        state: state,
        category: _work,
        reason: reason,
      );
    }

    Future<List<String>> pumpDay(
      WidgetTester tester, {
      required DateTime now,
      List<TimeBlock> planned = const [],
      List<TimeBlock> recorded = const [],
    }) async {
      final edited = <String>[];
      _setView(tester, const Size(1280, 1200));
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draftWithBlocks(blocks: planned, actualBlocks: recorded),
            onEditBlock: (b) => edited.add(b.id),
            clock: () => now,
          ),
        ),
      );
      await tester.pump();
      return edited;
    }

    Finder inBlock(String id, Finder matching) => find.descendant(
      of: find.byKey(Key('daily_os_day_block_$id')),
      matching: matching,
    );

    testWidgets("a recording still running leads with the rows' Now", (
      tester,
    ) async {
      await pumpDay(
        tester,
        recorded: [
          block('live', 9, 0, 40, state: TimeBlockState.inProgress),
          block('done', 7, 0, 60, state: TimeBlockState.completed),
        ],
        now: day.add(const Duration(hours: 9, minutes: 30)),
      );
      final messages = tester.element(find.byType(DayTimeline)).messages;
      final now = find.textContaining(
        messages.dailyOsNextAgendaNow,
        findRichText: true,
      );

      expect(inBlock('live', now), findsOneWidget);
      expect(inBlock('done', now), findsNothing);
    });

    testWidgets(
      'a block too short for its time on its own line leads with it',
      (tester) async {
        await pumpDay(
          tester,
          planned: [block('short', 9, 0, 30), block('tall', 11, 0, 120)],
          now: day.add(const Duration(hours: 8)),
        );

        expect(
          inBlock('short', find.textContaining('09:00', findRichText: true)),
          findsOneWidget,
        );
        // A tall block keeps the plain title and its range beneath.
        expect(inBlock('tall', find.text('Block tall')), findsOneWidget);
        expect(inBlock('tall', find.text('11:00–13:00')), findsOneWidget);
      },
    );

    testWidgets(
      'planned blocks still to come read at full strength; past ones recede',
      (tester) async {
        await pumpDay(
          tester,
          planned: [block('past', 8, 0, 60), block('next', 14, 0, 60)],
          now: day.add(const Duration(hours: 12)),
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        Color? ink(String id) => tester
            .widget<Text>(inBlock(id, find.text('Block $id')))
            .style
            ?.color;

        expect(ink('next'), tokens.colors.text.highEmphasis);
        expect(ink('past'), tokens.colors.text.mediumEmphasis);
      },
    );

    testWidgets(
      "the pencil's target is the block's top-end corner, a tap target "
      'tall, and opens the editor',
      (tester) async {
        final edited = await pumpDay(
          tester,
          planned: [block('edit', 9, 0, 120, type: TimeBlockType.ai)],
          now: day.add(const Duration(hours: 8)),
        );
        final tokens = tester.element(find.byType(DayTimeline)).designTokens;
        final target = find.byKey(const Key('daily_os_edit_block_edit'));
        final card = tester.getRect(
          find.byKey(const Key('daily_os_day_block_edit')),
        );
        final rect = tester.getRect(target);

        expect(rect.topRight, card.topRight);
        expect(rect.height, TapTargets.minimum);
        expect(
          rect.width,
          tokens.spacing.step3 +
              tokens.typography.size.bodySmall +
              tokens.spacing.step1,
        );
        await tester.tap(target);
        expect(edited, ['edit']);
      },
    );

    testWidgets(
      'a block too small to draw its pencil keeps no edit target over it',
      (tester) async {
        final edited = await pumpDay(
          tester,
          planned: [
            // A sliver: one fitted caption line, no title row, no pencil.
            block('sliver', 9, 0, 12, type: TimeBlockType.ai),
            block('roomy', 11, 0, 120, type: TimeBlockType.ai),
          ],
          now: day.add(const Duration(hours: 8)),
        );

        expect(
          find.byKey(const Key('daily_os_edit_block_sliver')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('daily_os_edit_block_roomy')),
          findsOneWidget,
        );
        // The sliver's whole area does what the block does: here, open the
        // editor, as a standalone planned block's tap does — not by way of a
        // hidden corner.
        await tester.tap(find.byKey(const Key('daily_os_day_block_sliver')));
        expect(edited, ['sliver']);
      },
    );

    testWidgets(
      'a raised block, drawn over the one it overlaps, keeps its own edit '
      'target in its corner',
      (tester) async {
        final edited = await pumpDay(
          tester,
          planned: [
            block('under', 9, 0, 180, type: TimeBlockType.ai),
            block('over', 10, 0, 90, type: TimeBlockType.ai),
          ],
          now: day.add(const Duration(hours: 8)),
        );
        final card = tester.getRect(
          find.byKey(const Key('daily_os_day_block_over')),
        );
        final target = find.byKey(const Key('daily_os_edit_block_over'));

        expect(tester.getRect(target).topRight, card.topRight);
        await tester.tap(target);
        expect(edited, ['over']);
      },
    );

    testWidgets("the agent's spark shows its reason on a tap", (
      tester,
    ) async {
      await pumpDay(
        tester,
        planned: [
          block('why', 9, 0, 120, type: TimeBlockType.ai, reason: 'Quiet'),
        ],
        now: day.add(const Duration(hours: 8)),
      );

      final tooltip = tester.widget<Tooltip>(
        find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Quiet'),
      );
      expect(tooltip.triggerMode, TooltipTriggerMode.tap);
    });
  });

  group('DayTimeline phone toolbar', () {
    testWidgets(
      'both lanes on a 320 pt phone at large text fit the toolbar, Done '
      'keeping its word',
      (tester) async {
        _setView(tester, const Size(320, 900));
        await tester.pumpWidget(
          _wrap(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(320, 900),
                textScaler: TextScaler.linear(1.3),
              ),
              child: DayTimeline(
                draft: _draft(),
                onRescheduleBlock: (block, start, end) async => true,
                clock: () => DateTime(2026, 5, 25, 9, 15),
              ),
            ),
            size: const Size(320, 900),
          ),
        );
        await tester.pump();
        final messages = tester.element(find.byType(DayTimeline)).messages;

        await tester.tap(
          find.byKey(const Key('daily_os_timeline_arrange_toggle')),
        );
        await tester.pump();
        await tester.tap(
          find.byKey(const Key('daily_os_timeline_mode_toggle')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PageView), findsNothing);
        expect(find.text(messages.doneButton), findsOneWidget);
        expect(
          findMaterialTooltip(messages.dailyOsNextTimelineOneLane),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    Future<void> pumpPhone(WidgetTester tester, double width) async {
      _setView(tester, Size(width, 900));
      await tester.pumpWidget(
        _wrap(
          DayTimeline(
            draft: _draft(),
            onRescheduleBlock: (block, start, end) async => true,
            clock: () => DateTime(2026, 5, 25, 9, 15),
          ),
          size: Size(width, 900),
        ),
      );
      await tester.pump();
    }

    testWidgets('a phone wide enough names both buttons in words', (
      tester,
    ) async {
      await pumpPhone(tester, 430);
      final messages = tester.element(find.byType(DayTimeline)).messages;

      expect(find.text(messages.dailyOsNextTimelineBothLanes), findsOneWidget);
      expect(
        find.text(messages.dailyOsNextTimelineArrangeShort),
        findsOneWidget,
      );
    });

    testWidgets(
      'a narrow phone shows the glyphs with their words as tooltips, and '
      'Done keeps its word',
      (tester) async {
        await pumpPhone(tester, 320);
        final messages = tester.element(find.byType(DayTimeline)).messages;

        expect(find.text(messages.dailyOsNextTimelineBothLanes), findsNothing);
        expect(
          findMaterialTooltip(messages.dailyOsNextTimelineBothLanes),
          findsOneWidget,
        );
        expect(
          findMaterialTooltip(messages.dailyOsNextTimelineArrangeShort),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(
          find.byKey(const Key('daily_os_timeline_arrange_toggle')),
        );
        await tester.pump();
        expect(find.text(messages.doneButton), findsOneWidget);
      },
    );

    testWidgets("the lane names start on the rows' text edge", (
      tester,
    ) async {
      await pumpPhone(tester, 430);
      final context = tester.element(find.byType(DayTimeline));
      final tokens = context.designTokens;
      final messages = context.messages;

      // The toolbar's own start inset plus the name's tap padding is the
      // rows' inset: the name's text sits where a row's time starts.
      expect(
        tester.getTopLeft(find.text(messages.dailyOsNextTimelinePlanned)).dx,
        closeTo(DayRowScaffold.inset(context), tokens.spacing.step1),
      );
    });
  });
}
