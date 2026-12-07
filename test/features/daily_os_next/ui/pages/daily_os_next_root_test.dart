import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/capture_controller.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/day_activity_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/selected_date_provider.dart';
import 'package:lotti/features/daily_os_next/ui/pages/daily_os_next_root.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/agenda_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/plan_view_toggle.dart';
import 'package:lotti/features/design_system/components/calendar_pickers/design_system_date_picker_modal.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/device_region.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/screenshot_harness.dart';
import '../../../../widget_test_utils.dart';
import 'day_page_test_helpers.dart';

final StreamProvider<int> _dailyOsRootReloadTickProvider = StreamProvider<int>(
  (ref) => const Stream<int>.empty(),
);

Widget _wrap(
  Widget child, {
  List<TimeBlock> actualBlocks = const [],
  List<Override> overrides = const [],
  DailyOsSetupStatus Function()? setupStatus,
  MediaQueryData mediaQueryData = const MediaQueryData(size: Size(1280, 900)),
}) {
  return ProviderScope(
    overrides: withServiceOverrides([
      dailyOsActualTimeBlocksProvider.overrideWith(
        (ref, _) async => actualBlocks,
      ),
      dayActivityProvider.overrideWith((ref, _) async => const []),
      firstDayOfWeekIndexProvider.overrideWith((ref) async => 1),
      dailyOsSetupStatusProvider.overrideWith(
        (ref) async =>
            setupStatus?.call() ??
            const DailyOsSetupStatus(
              hasInferenceRoute: true,
              hasPreferredName: true,
            ),
      ),
      ...overrides,
    ]),
    child: makeTestableWidget2(child, mediaQueryData: mediaQueryData),
  );
}

const _category = DayAgentCategory(
  id: 'cat',
  name: 'Work',
  colorHex: '5ED4B7',
);

DraftPlan _draftPlan() {
  return DraftPlan(
    dayDate: DateTime(2026, 5, 26),
    blocks: const [],
    bands: const [],
    capacityMinutes: 240,
    scheduledMinutes: 60,
    agendaItems: const [
      AgendaItem(
        id: 'a',
        title: 'Deep work',
        category: _category,
        linkedBlockIds: ['blk_1'],
      ),
    ],
  );
}

/// The week strip's cell for [day].
Finder _weekDay(DateTime day) =>
    find.byKey(ValueKey('daily_os_week_strip_${day.toIso8601String()}'));

/// The day page's masthead — the date as the page title, a button that opens
/// the picker.
final Finder _masthead = find.byKey(const Key('daily_os_day_masthead'));

/// Three frames: the selection, the re-keyed page, its plan.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

/// Recorder stub whose denied permission keeps toggle() a no-op error path,
/// so root-page tests never touch the mic or transcription stack.
MockAudioRecorderRepository _permissionlessRecorder() {
  final recorder = MockAudioRecorderRepository();
  when(recorder.hasPermission).thenAnswer((_) async => false);
  when(recorder.stopRecording).thenAnswer((_) async {});
  return recorder;
}

void main() {
  // Several tests here assert width-driven layout decisions — whether the year
  // survives, whether Today fits. Those depend on real text metrics, so pin the
  // production fonts instead of inheriting whatever the run happened to load:
  // font loading is process-wide and cannot be undone, so an ambient default is
  // not a stable baseline in a bundled run.
  setUpAll(loadAppFonts);

  tearDown(() => nav_service.beamToNamedOverride = null);

  group('DailyOsNextRoot', () {
    testWidgets('keeps day navigation on the no-plan path', (
      tester,
    ) async {
      final requestedDates = <DateTime>[];

      await withClock(Clock.fixed(DateTime(2026, 5, 26, 16, 15)), () async {
        await tester.pumpWidget(
          _wrap(
            const DailyOsNextRoot(),
            overrides: [
              captureControllerProvider.overrideWith(
                () => CaptureController(recorder: _permissionlessRecorder()),
              ),
              currentDraftPlanProvider.overrideWith((ref, date) async {
                requestedDates.add(date);
                return null;
              }),
              closedPlannerChat,
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Today · Tuesday'), findsOneWidget);

        await tester.tap(_weekDay(DateTime(2026, 5, 27)));
        await tester.pump();
        await tester.pump();
        // Third frame: the tracked-time projection resolves before the
        // root chooses between Capture and the empty Day surface.
        await tester.pump();

        expect(find.text('Tomorrow · Wednesday'), findsOneWidget);
        expect(find.text('May 27'), findsOneWidget);
        expect(requestedDates, contains(DateTime(2026, 5, 27)));
        // A day without a plan is still the Day page, with the way into
        // its planning chat.
        expect(find.byType(DayPage), findsOneWidget);
        expect(
          find.byKey(const Key('daily_os_day_open_planner_chat')),
          findsOneWidget,
        );
      });
    });

    testWidgets('AsyncLoading shows the loading shell', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DailyOsNextRoot(),
          overrides: [
            captureControllerProvider.overrideWith(
              () => CaptureController(recorder: _permissionlessRecorder()),
            ),
            currentDraftPlanProvider.overrideWith(
              (ref, date) => Completer<DraftPlan?>().future,
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(DayPage), findsNothing);
    });

    testWidgets(
      'when a plan exists for the date, DayPage renders with day navigation',
      (tester) async {
        final plan = _draftPlan();

        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                capturesForDateProvider.overrideWith(
                  (ref, _) async => const [],
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => plan),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(find.byType(DayPage), findsOneWidget);
          // The masthead names the day.
          expect(find.text('Today · Tuesday'), findsOneWidget);
        });
      },
    );

    testWidgets(
      'keeps rendered day content during provider dependency reloads',
      (tester) async {
        final plan = _draftPlan();
        final pendingReload = Completer<DraftPlan?>();
        final reloadTicks = StreamController<int>.broadcast();
        addTearDown(() {
          if (!pendingReload.isCompleted) pendingReload.complete(plan);
          return reloadTicks.close();
        });

        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                capturesForDateProvider.overrideWith(
                  (ref, _) async => const [],
                ),
                _dailyOsRootReloadTickProvider.overrideWith(
                  (ref) => reloadTicks.stream,
                ),
                currentDraftPlanProvider.overrideWith((ref, _) {
                  final tick =
                      ref.watch(_dailyOsRootReloadTickProvider).value ?? 0;
                  if (tick == 0) return plan;
                  return pendingReload.future;
                }),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(find.byType(DayPage), findsOneWidget);
          // The agenda row is the rendered content to keep; the page opens
          // on the Day timeline, so pick Agenda first.
          tester
              .widget<PlanViewToggle>(find.byType(PlanViewToggle))
              .onChanged(PlanView.agenda);
          await tester.pump();
          expect(find.text('Deep work'), findsOneWidget);

          reloadTicks.add(1);
          await tester.idle();
          await tester.pump();

          expect(find.byType(DayPage), findsOneWidget);
          expect(find.text('Deep work'), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
        });
      },
    );

    testWidgets(
      'keeps rendered day content during explicit provider refreshes',
      (tester) async {
        final plan = _draftPlan();
        final pendingRefresh = Completer<DraftPlan?>();
        var calls = 0;
        addTearDown(() {
          if (!pendingRefresh.isCompleted) pendingRefresh.complete(plan);
        });

        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                capturesForDateProvider.overrideWith(
                  (ref, _) async => const [],
                ),
                currentDraftPlanProvider.overrideWith((ref, _) {
                  calls += 1;
                  return calls == 1 ? plan : pendingRefresh.future;
                }),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(find.byType(DayPage), findsOneWidget);
          tester
              .widget<PlanViewToggle>(find.byType(PlanViewToggle))
              .onChanged(PlanView.agenda);
          await tester.pump();
          expect(find.text('Deep work'), findsOneWidget);

          ProviderScope.containerOf(
            tester.element(find.byType(DailyOsNextRoot)),
          ).invalidate(
            currentDraftPlanProvider(DateTime(2026, 5, 26)),
          );
          await tester.pump();

          expect(calls, 2);
          expect(find.byType(DayPage), findsOneWidget);
          expect(find.text('Deep work'), findsOneWidget);
          expect(find.byType(CircularProgressIndicator), findsNothing);
        });
      },
    );

    testWidgets(
      'a day tapped in the week strip becomes the selected day',
      (tester) async {
        final requestedDates = <DateTime>[];

        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, date) async {
                  requestedDates.add(date);
                  return null;
                }),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          await tester.tap(_weekDay(DateTime(2026, 5, 25)));
          await _settle(tester);

          expect(find.text('Yesterday · Monday'), findsOneWidget);
          expect(find.text('May 25'), findsOneWidget);
          expect(requestedDates, contains(DateTime(2026, 5, 25)));
        });
      },
    );

    testWidgets(
      'the masthead opens the design-system picker; dismissing keeps the '
      'selection',
      (tester) async {
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();
          await tester.tap(_masthead);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(CalendarDatePicker), findsOneWidget);

          Navigator.of(
            tester.element(find.byType(CalendarDatePicker)),
          ).pop();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.byType(CalendarDatePicker), findsNothing);
          expect(find.text('May 26'), findsOneWidget);
        });
      },
    );

    testWidgets(
      'a pick confirmed in the picker becomes the selected day',
      (tester) async {
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();
          await tester.tap(_masthead);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          tester
              .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
              .onDateChanged(DateTime(2026, 5, 20));
          await tester.pump();
          await tester.tap(find.text('Done'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump();

          // Six days back, same year: the overline is the weekday alone.
          expect(find.text('Wednesday'), findsOneWidget);
          expect(find.text('May 20'), findsOneWidget);
        });
      },
    );

    testWidgets(
      'a pick confirmed after the surface was disposed is dropped, not '
      'applied to a dead state',
      (tester) async {
        // The sheet lives on the app navigator, so the root can be torn
        // down (tab switch) while the sheet stays up. Swapping the root for
        // an empty box under a live MaterialApp reproduces exactly that.
        final showRoot = ValueNotifier<bool>(true);
        addTearDown(showRoot.dispose);
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              ValueListenableBuilder<bool>(
                valueListenable: showRoot,
                builder: (context, show, _) =>
                    show ? const DailyOsNextRoot() : const SizedBox.shrink(),
              ),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          await tester.tap(_masthead);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byType(CalendarDatePicker), findsOneWidget);

          showRoot.value = false;
          await tester.pump();
          expect(find.byType(DailyOsNextRoot), findsNothing);
          expect(find.byType(CalendarDatePicker), findsOneWidget);

          // Confirm a pick against the disposed root: the `mounted` guard in
          // `_pickDate` drops it instead of reading a provider through a
          // dead ref.
          tester
              .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
              .onDateChanged(DateTime(2026, 5, 20));
          await tester.pump();
          await tester.tap(find.text('Done'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(tester.takeException(), isNull);
          expect(find.byType(CalendarDatePicker), findsNothing);
        });
      },
    );

    testWidgets(
      'long-pressing the masthead returns the selection to today',
      (tester) async {
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();
          await tester.tap(_weekDay(DateTime(2026, 5, 29)));
          await _settle(tester);
          expect(find.text('May 29'), findsOneWidget);

          await tester.longPress(_masthead);
          await _settle(tester);

          expect(find.text('Today · Tuesday'), findsOneWidget);
          expect(find.text('May 26'), findsOneWidget);
          expect(find.text('May 29'), findsNothing);
        });
      },
    );

    testWidgets(
      "the picker's own Today action returns the selection to today",
      (tester) async {
        setTestSurfaceSize(tester, const Size(390, 844));
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              mediaQueryData: const MediaQueryData(size: Size(390, 844)),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          await tester.tap(_weekDay(DateTime(2026, 5, 27)));
          await _settle(tester);
          expect(find.text('May 27'), findsOneWidget);

          // A phone has no Today button: the picker's own Today quick action
          // is the way back besides the long press.
          await tester.tap(_masthead);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byType(CalendarDatePicker), findsOneWidget);

          await tester.tap(find.byKey(designSystemDatePickerTodayKey));
          await tester.pump();
          await tester.tap(find.text('Done'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump();

          expect(find.text('Today · Tuesday'), findsOneWidget);
          expect(find.text('May 27'), findsNothing);
        });
      },
    );

    testWidgets(
      "a selection far from today still gets the picker's Today action, and "
      'its masthead names the year',
      (tester) async {
        setTestSurfaceSize(tester, const Size(390, 844));
        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              mediaQueryData: const MediaQueryData(size: Size(390, 844)),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                currentDraftPlanProvider.overrideWith((ref, _) async => null),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          // More than a year out. Anchoring the picker window on the
          // selection alone would put today outside it, and the picker
          // disables its own Today action when today is out of range.
          ProviderScope.containerOf(
                tester.element(find.byType(DailyOsNextRoot)),
              )
              .read(dailyOsNextSelectedDateProvider.notifier)
              .select(DateTime(2028, 2, 10));
          await _settle(tester);
          expect(find.text('Thursday · 2028'), findsOneWidget);

          await tester.tap(_masthead);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byType(CalendarDatePicker), findsOneWidget);

          await tester.tap(find.byKey(designSystemDatePickerTodayKey));
          await tester.pump();
          await tester.tap(find.text('Done'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump();

          expect(find.text('Today · Tuesday'), findsOneWidget);
          expect(find.text('Feb 10'), findsNothing);
        });
      },
    );

    testWidgets(
      'the selected plan view survives day navigation and jump-to-today',
      (tester) async {
        final plan = _draftPlan();

        await withClock(Clock.fixed(DateTime(2026, 5, 26, 9)), () async {
          await tester.pumpWidget(
            _wrap(
              const DailyOsNextRoot(),
              overrides: [
                captureControllerProvider.overrideWith(
                  () => CaptureController(recorder: _permissionlessRecorder()),
                ),
                capturesForDateProvider.overrideWith(
                  (ref, _) async => const [],
                ),
                currentDraftPlanProvider.overrideWith(
                  (ref, date) async => plan.copyWith(dayDate: date),
                ),
              ],
            ),
          );
          await tester.pump();
          await tester.pump();

          // The default projection is the Day timeline, plan or not.
          expect(find.byType(DayTimeline), findsOneWidget);
          expect(find.byType(AgendaView), findsNothing);

          tester
              .widget<PlanViewToggle>(find.byType(PlanViewToggle))
              .onChanged(PlanView.agenda);
          await tester.pump();
          expect(find.byType(AgendaView), findsOneWidget);
          expect(find.byType(DayTimeline), findsNothing);

          // Day navigation re-keys the page; it must not bounce the user
          // back to the Day default.
          await tester.tap(_weekDay(DateTime(2026, 5, 27)));
          await _settle(tester);
          expect(find.text('May 27'), findsOneWidget);
          expect(find.byType(AgendaView), findsOneWidget);
          expect(find.byType(DayTimeline), findsNothing);
          expect(find.byType(DayActivityView), findsNothing);

          // Neither does the jump back to today.
          await tester.longPress(_masthead);
          await _settle(tester);
          expect(find.text('Today · Tuesday'), findsOneWidget);
          expect(find.byType(AgendaView), findsOneWidget);
          expect(find.byType(DayTimeline), findsNothing);
          expect(find.byType(DayActivityView), findsNothing);
        });
      },
    );

    testWidgets(
      'AsyncError shows the error shell with the error message',
      (tester) async {
        const errorMessage = 'day-agent unavailable';

        await tester.pumpWidget(
          _wrap(
            const DailyOsNextRoot(),
            overrides: [
              currentDraftPlanProvider.overrideWith(
                (ref, date) => Future<DraftPlan?>.error(
                  Exception(errorMessage),
                  StackTrace.empty,
                ),
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();

        // The error shell must be shown and must contain the error text.
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.byType(DayPage), findsNothing);
        expect(
          find.textContaining(errorMessage),
          findsOneWidget,
          reason: 'error text must be rendered by _ErrorShell',
        );
      },
    );
  });
}
