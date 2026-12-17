import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/ui/coach_session_voice.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../helpers/goal_setup_fixtures.dart';

/// A session page reduced to its voice: it says [line] while Sound is on.
class _Session extends ConsumerStatefulWidget {
  const new(this.line);

  final String line;

  @override
  ConsumerState<_Session> createState() => _SessionState();
}

class _SessionState extends ConsumerState<_Session>
    with CoachSessionVoice<_Session> {
  @override
  String get coachSpeechSourceId => 'test-session';

  @override
  void initState() {
    super.initState();
    loadSound();
  }

  @override
  Widget build(BuildContext context) {
    holdVoice();
    if (sound && soundLoaded) sayWhenNew(widget.line, null);
    return Column(
      children: [
        TextButton(onPressed: stopVoice, child: const Text('answer')),
        TextButton(
          onPressed: () => setState(() {}),
          child: const Text('rebuild'),
        ),
        TextButton(
          onPressed: () => setSound(on: !sound),
          child: Text(sound ? 'sound on' : 'sound off'),
        ),
      ],
    );
  }
}

void main() {
  late SilentGoalSetupVoice voice;
  late MockSettingsDb settings;

  setUp(() {
    voice = SilentGoalSetupVoice();
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
  });

  Future<void Function(String)> pumpSession(
    WidgetTester tester,
    String line,
  ) async {
    final shown = ValueNotifier(line);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder<String>(
          valueListenable: shown,
          builder: (_, line, _) => _Session(line),
        ),
        overrides: [
          settingsDbProvider.overrideWithValue(settings),
          ttsPlaybackControllerProvider.overrideWith(() => voice),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    return (String next) => shown.value = next;
  }

  testWidgets('says each new line once, in the app language, ending the '
      'line before', (tester) async {
    final show = await pumpSession(tester, 'First line');
    expect(voice.spoken, ['test-session:en:First line']);

    // A rebuild with the same line is not a new line.
    await tester.tap(find.text('rebuild'));
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, hasLength(1));

    final stops = voice.stops;
    show('Second line');
    await tester.pump();
    await tester.pump();
    expect(voice.spoken.last, 'test-session:en:Second line');
    expect(voice.stops, greaterThan(stops));
  });

  testWidgets('an answer ends her line', (tester) async {
    await pumpSession(tester, 'First line');
    final stops = voice.stops;

    await tester.tap(find.text('answer'));
    await tester.pump();

    expect(voice.stops, stops + 1);
    // Nothing new to say: she does not start over.
    expect(voice.spoken, hasLength(1));
  });

  testWidgets('Sound off silences her, is remembered for every session, and '
      'on again she says the line that is up', (tester) async {
    await pumpSession(tester, 'First line');
    final stops = voice.stops;

    await tester.tap(find.text('sound on'));
    await tester.pump();
    await tester.pump();
    expect(voice.stops, greaterThan(stops));
    verify(
      () => settings.saveSettingsItem(coachSessionSoundSettingsKey, 'false'),
    ).called(1);

    await tester.tap(find.text('sound off'));
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, hasLength(2));
    verify(
      () => settings.saveSettingsItem(coachSessionSoundSettingsKey, 'true'),
    ).called(1);
  });

  testWidgets('opens silent when Sound was left off', (tester) async {
    when(() => settings.itemByKey(any())).thenAnswer((_) async => 'false');
    await pumpSession(tester, 'First line');

    expect(find.text('sound off'), findsOneWidget);
    expect(voice.spoken, isEmpty);
  });

  testWidgets('a choice that cannot be read leaves Sound on', (tester) async {
    when(
      () => settings.itemByKey(any()),
    ).thenThrow(StateError('database closed'));
    await pumpSession(tester, 'First line');

    expect(voice.spoken, ['test-session:en:First line']);
  });

  testWidgets('leaving the page ends her line', (tester) async {
    await pumpSession(tester, 'First line');
    final stops = voice.stops;

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(voice.stops, greaterThan(stops));
  });
}
