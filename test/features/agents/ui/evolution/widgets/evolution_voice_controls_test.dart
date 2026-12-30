import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/evolution/widgets/evolution_transcript_container.dart';
import 'package:lotti/features/agents/ui/evolution/widgets/evolution_voice_controls.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../test_utils/material_ui_finders.dart';
import '../../../../../widget_test_utils.dart';
import 'evolution_recorder_test_utils.dart';

void main() {
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  Widget buildSubject({
    required VoidCallback onCancel,
    required VoidCallback onStop,
    List<Override> overrides = const [],
  }) {
    return makeTestableWidgetWithScaffold(
      EvolutionVoiceControls(onCancel: onCancel, onStop: onStop),
      overrides: [
        chatRecorderControllerProvider.overrideWith(
          RecordingTestController.new,
        ),
        ...overrides,
      ],
    );
  }

  testWidgets('shows waveform, cancel, and stop buttons', (tester) async {
    await tester.pumpWidget(
      buildSubject(onCancel: () {}, onStop: () {}),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('evolution_waveform')), findsOneWidget);
    expect(find.byIcon(LottiIcons.close), findsOneWidget);
    expect(find.byIcon(LottiIcons.stop), findsOneWidget);
  });

  testWidgets('words followed live stand above the waveform', (tester) async {
    late RecordingCallbackController recorder;
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        EvolutionVoiceControls(onCancel: () {}, onStop: () {}),
        overrides: [
          chatRecorderControllerProvider.overrideWith(
            () => recorder = RecordingCallbackController(),
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.byType(EvolutionTranscriptWords), findsNothing);

    recorder.updateWords('Shorter answers');
    await tester.pump();
    expect(
      tester.getRect(find.text('Shorter answers')).bottom,
      lessThan(
        tester.getRect(find.byKey(const ValueKey('evolution_waveform'))).top,
      ),
    );
    expect(find.byIcon(LottiIcons.stop), findsOneWidget);
  });

  testWidgets('cancel button invokes onCancel', (tester) async {
    var cancelled = false;
    await tester.pumpWidget(
      buildSubject(
        onCancel: () => cancelled = true,
        onStop: () {},
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LottiIcons.close));
    await tester.pump();

    expect(cancelled, isTrue);
  });

  testWidgets('stop button invokes onStop', (tester) async {
    var stopped = false;
    await tester.pumpWidget(
      buildSubject(
        onCancel: () {},
        onStop: () => stopped = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LottiIcons.stop));
    await tester.pump();

    expect(stopped, isTrue);
  });

  testWidgets('has correct tooltips', (tester) async {
    await tester.pumpWidget(
      buildSubject(onCancel: () {}, onStop: () {}),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(EvolutionVoiceControls));
    expect(
      findMaterialTooltip(context.messages.chatInputCancelRecording),
      findsOneWidget,
    );
    expect(
      findMaterialTooltip(context.messages.chatInputStopTranscribe),
      findsOneWidget,
    );
  });
}
