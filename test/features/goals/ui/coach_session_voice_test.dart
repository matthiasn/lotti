import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/ui/coach_session_voice.dart';
import 'package:lotti/features/tts/state/coach_sound_controller.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../helpers/goal_setup_fixtures.dart';

/// A session page reduced to its voice: it says [line] while Sound is on.
class _Session extends ConsumerStatefulWidget {
  const new(this.line, {this.about});

  final String line;
  final Object? about;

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
    if (sound && soundLoaded) {
      sayWhenNew(widget.line, null, about: widget.about);
    }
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

  testWidgets('the same words for another question are said again, and a '
      'rebuild of one question is not', (tester) async {
    final about = ValueNotifier(0);
    addTearDown(about.dispose);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder<int>(
          valueListenable: about,
          builder: (_, question, _) => _Session('Same words', about: question),
        ),
        overrides: [
          settingsDbProvider.overrideWithValue(settings),
          ttsPlaybackControllerProvider.overrideWith(() => voice),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('rebuild'));
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, ['test-session:en:Same words']);

    about.value = 1;
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, [
      'test-session:en:Same words',
      'test-session:en:Same words',
    ]);
  });

  testWidgets('a new line takes the voice from whatever is playing, while '
      'an answer only ends her own line', (tester) async {
    await pumpSession(tester, 'First line');
    // `speak` does nothing while another page is still reading aloud.
    expect(voice.stopSources, [null]);

    await tester.tap(find.text('answer'));
    await tester.pump();
    expect(voice.stopSources.last, 'test-session');
  });

  testWidgets('a Sound choice that cannot be saved still holds for the '
      'session', (tester) async {
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenThrow(StateError('database closed'));
    await pumpSession(tester, 'First line');

    await tester.tap(find.text('sound on'));
    await tester.pump();
    await tester.pump();

    expect(find.text('sound off'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

  testWidgets("Sound switched in a session is the speech settings' choice "
      'too', (tester) async {
    await pumpSession(tester, 'First line');
    final container = ProviderScope.containerOf(
      tester.element(find.text('sound on')),
    );
    expect(container.read(coachSoundProvider).value, isTrue);

    await tester.tap(find.text('sound on'));
    await tester.pump();
    await tester.pump();

    expect(container.read(coachSoundProvider).value, isFalse);
  });

  testWidgets('a switch made in the speech settings reaches a session left '
      'open: off ends her line, on starts her with the next one', (
    tester,
  ) async {
    final show = await pumpSession(tester, 'First line');
    final sound = ProviderScope.containerOf(
      tester.element(find.text('sound on')),
    ).read(coachSoundProvider.notifier);
    final stops = voice.stops;

    await sound.set(on: false);
    await tester.pump();
    await tester.pump();
    expect(find.text('sound off'), findsOneWidget);
    expect(voice.stops, greaterThan(stops));

    show('Second line');
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, hasLength(1));

    // The page may be behind another tab: the line that is up stays unsaid.
    await sound.set(on: true);
    await tester.pump();
    await tester.pump();
    expect(find.text('sound on'), findsOneWidget);
    expect(voice.spoken, hasLength(1));

    show('Third line');
    await tester.pump();
    await tester.pump();
    expect(voice.spoken.last, 'test-session:en:Third line');
  });

  testWidgets('switched off and on in the speech settings over a line '
      'already said, she still says the next one', (tester) async {
    final show = await pumpSession(tester, 'First line');
    final sound = ProviderScope.containerOf(
      tester.element(find.text('sound on')),
    ).read(coachSoundProvider.notifier);

    await sound.set(on: false);
    await tester.pump();
    await tester.pump();
    await sound.set(on: true);
    await tester.pump();
    await tester.pump();
    // Not said again.
    expect(voice.spoken, ['test-session:en:First line']);

    show('Second line');
    await tester.pump();
    await tester.pump();
    expect(voice.spoken.last, 'test-session:en:Second line');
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
