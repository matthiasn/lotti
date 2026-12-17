import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/tts/model/tts_settings.dart';
import 'package:lotti/features/tts/state/coach_sound_controller.dart';
import 'package:lotti/features/tts/ui/speech_settings_body.dart';
import 'package:lotti/features/tts/ui/widgets/tts_cloud_voices_section.dart';
import 'package:lotti/features/tts/ui/widgets/tts_model_selector.dart';
import 'package:lotti/features/tts/ui/widgets/tts_speed_selector.dart';
import 'package:lotti/features/tts/ui/widgets/tts_voice_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../widget_test_utils.dart';

void main() {
  late TestGetItMocks mocks;

  setUp(() async {
    mocks = await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  testWidgets('renders Voice, Model and Reading-speed sections + selectors', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(const Material(child: SpeechSettingsBody())),
    );
    await tester.pumpAndSettle();

    // Section titles (entity-definition SettingsFormSection headers).
    expect(find.text('On-device voice'), findsOneWidget);
    expect(find.text('Model'), findsOneWidget);
    expect(find.text('Reading speed'), findsOneWidget);
    // Cloud voices sit above the on-device voice; with no profile naming one
    // the section says where a cloud voice comes from.
    expect(find.byType(TtsCloudVoicesSection), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Cloud voices')).dy,
      lessThan(tester.getTopLeft(find.text('On-device voice')).dy),
    );

    expect(find.byType(TtsVoiceSelector), findsOneWidget);
    expect(find.byType(TtsModelSelector), findsOneWidget);
    expect(find.byType(TtsSpeedSelector), findsOneWidget);
  });

  testWidgets('leads with the coach sessions switch, which stores the choice '
      'a session opens with', (tester) async {
    await tester.pumpWidget(
      makeTestableWidget(const Material(child: SpeechSettingsBody())),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Coach sessions')).dy,
      lessThan(tester.getTopLeft(find.text('Chat audio')).dy),
    );
    await tester.tap(find.byKey(const ValueKey('tts-coach-sound')));
    await tester.pump();

    verify(
      () => mocks.settingsDb.saveSettingsItem(coachSoundSettingsKey, 'false'),
    ).called(1);
  });

  testWidgets('chat audio checkbox persists its choice without playback', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(const Material(child: SpeechSettingsBody())),
    );
    await tester.pumpAndSettle();
    final row = find.byType(DesignSystemSelectionRow);
    expect(tester.widget<DesignSystemSelectionRow>(row).selected, isFalse);
    await tester.tap(find.text('Prepare chat audio automatically'));
    await tester.pump();
    expect(tester.widget<DesignSystemSelectionRow>(row).selected, isTrue);
    verify(
      () =>
          mocks.settingsDb.saveSettingsItem(ttsAutoPrepareChatAudioKey, 'true'),
    ).called(1);
    await tester.tap(row);
    await tester.pump();
    expect(tester.widget<DesignSystemSelectionRow>(row).selected, isFalse);
    verify(
      () => mocks.settingsDb.saveSettingsItem(
        ttsAutoPrepareChatAudioKey,
        'false',
      ),
    ).called(1);
  });

  testWidgets('selecting a voice persists it through the controller', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(const Material(child: SpeechSettingsBody())),
    );
    await tester.pumpAndSettle();

    // Below the fold now that the coach sessions section leads the page.
    await tester.ensureVisible(find.text('Female 2'));
    await tester.pump();
    await tester.tap(find.text('Female 2'));
    await tester.pump();

    verify(
      () => mocks.settingsDb.saveSettingsItems({
        ttsVoiceIdKey: 'F2',
        ttsVoicePickedKey: 'true',
      }),
    ).called(1);
  });
}
