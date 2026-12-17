/// Deterministic design-review captures of "Go through today"
/// (`GoalTodaySessionPage`): the first goal's question, the second one with
/// the saved line and a due next step, and the last screen from each door —
/// at phone and desktop widths, dark and light, and the question in German.
///
/// PNGs are written to `LOTTI_SCREENSHOT_DIR`, or
/// `screenshots/goal_today_session` when only
/// `LOTTI_CAPTURE_SCREENSHOTS=true` is set. Run with:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-goal-today \
///   fvm flutter test \
///   test/features/goals/ui/pages/goal_today_session_page_screenshots_test.dart
/// ```
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_home_fixtures.dart';
import '../../helpers/goal_setup_fixtures.dart';
import '../../helpers/goal_task_fixtures.dart';

const _subdir = 'goal_today_session';

final DateTime _now = DateTime(2026, 8, 15, 9);
final DateTime _today = GoalWindow.dayUtc(_now);

final AgentIdentityEntity _dive = goalTestIdentity(
  'goal-dive',
  'Teach the chicks to dive',
);
final AgentIdentityEntity _nest = goalTestIdentity(
  'goal-nest',
  'A nest that lasts the winter',
);

final _rows = <String, GoalHomeRow>{
  _dive.agentId: goalTestOpenRow('Diving lesson', today: _today),
  _nest.agentId: GoalHomeRow(
    group: GoalHomeGroup.today,
    nextStep: goalTestTask(
      'task-pebbles',
      title: 'Carry twenty pebbles to the nest',
      due: _now,
    ),
    nextStepDue: true,
  ),
};

enum _Face { first, second, endGoals, endDay }

Future<void> _capture(
  WidgetTester tester, {
  required ScreenshotDevice device,
  required Brightness brightness,
  required _Face face,
  required String name,
  Locale? locale,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  applyScreenshotDevice(tester, device);
  final settings = MockSettingsDb();
  when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
  when(
    () => settings.saveSettingsItem(any(), any()),
  ).thenAnswer((_) async => 1);
  final goals = [_dive, _nest];
  final overrides = <Override>[
    ...goalHomeBlockOverrides(goals, _rows),
    habitsNowProvider.overrideWithValue(() => _now),
    settingsDbProvider.overrideWithValue(settings),
    for (final goal in goals)
      goalAgentResolvedSetupProvider(
        goal.agentId,
      ).overrideWith((ref) async => null),
    // The coach as the session shows her: her figure, the Sound switch and
    // the play control, with a voice that says nothing in a capture.
    configFlagProvider.overrideWith(
      (ref, flagName) => Stream.value(
        flagName == enableCompanionFlag || flagName == enableAiSummaryTtsFlag,
      ),
    ),
    ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    ttsPlaybackControllerProvider.overrideWith(SilentGoalSetupVoice.new),
    spokenTrackLoaderProvider.overrideWithValue(
      (clip, text) async => throw StateError('no voice in captures'),
    ),
    ...companionLookOverrides(),
  ];
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        GoalTodaySessionPage(
          door: face == _Face.endDay ? GoalTodayDoor.day : GoalTodayDoor.goals,
          asks: [
            for (final goal in goals)
              goalTestHomeEntry(goal, _rows[goal.agentId]!),
          ],
          dueTasks: Provider((ref) => 2),
        ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: device.size),
        locale: locale,
        overrides: overrides,
      ),
    ),
  );
  await settleFrames(tester, 30);
  final answers = switch (face) {
    _Face.first => 0,
    _Face.second => 1,
    _Face.endGoals || _Face.endDay => 2,
  };
  for (var i = 0; i < answers; i++) {
    await tester.tap(find.byKey(const ValueKey('goal-today-session-later')));
    await settleFrames(tester, 30);
  }
  // The capture is of the face that was asked for.
  final ended = answers == goals.length;
  expect(
    find.byKey(ValueKey('goal-today-session-goal-$answers')),
    ended ? findsNothing : findsOneWidget,
  );
  expect(
    find.byKey(const ValueKey('goal-today-session-saved')),
    answers == 1 ? findsOneWidget : findsNothing,
  );
  expect(
    find.byKey(const ValueKey('goal-today-session-summary')),
    ended ? findsOneWidget : findsNothing,
  );
  final messages = lookupAppLocalizations(locale ?? const Locale('en'));
  final line = tester
      .widget<Text>(find.byKey(const ValueKey('goal-today-session-line')))
      .data!;
  if (ended) {
    expect(line, startsWith(messages.goalTodaySessionEnd));
    // Only the day's door names the tasks that wait.
    expect(
      line.contains(messages.goalTodaySessionEndTasks(2)),
      face == _Face.endDay,
    );
  } else {
    expect(line, endsWith(messages.goalTodaySessionQuestion));
    expect(line, startsWith(goals[answers].displayName));
  }
  await captureScreenshot(tester, name, subdir: _subdir);
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'goal-today-session screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(() {
    registerAllFallbackValues();
    return loadScreenshotFonts();
  });

  for (final device in [proDevice, desktopDevice]) {
    final viewport = device.isPhone ? 'mobile' : 'desktop';
    for (final face in _Face.values) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        final theme = brightness == Brightness.dark ? 'dark' : 'light';
        testWidgets('$viewport ${face.name} — $theme', (tester) async {
          await _capture(
            tester,
            device: device,
            brightness: brightness,
            face: face,
            name: 'goal_today_session_${face.name}_${viewport}_$theme',
          );
        });
      }
    }
    testWidgets('$viewport first — dark, German', (tester) async {
      await _capture(
        tester,
        device: device,
        brightness: Brightness.dark,
        face: _Face.first,
        name: 'goal_today_session_first_${viewport}_dark_de',
        locale: const Locale('de'),
      );
    });
  }
}
