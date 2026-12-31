import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/dictated_input.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../evolution/widgets/evolution_recorder_test_utils.dart';

void main() {
  late StartableTranscriptController recorder;
  late TextEditingController words;
  final dictation = SubjectDictation.unavailable();

  setUp(() {
    recorder = StartableTranscriptController();
    words = TextEditingController();
    addTearDown(words.dispose);
  });

  Future<void> show(
    WidgetTester tester, {
    VoidCallback? onSend,
    String? errorText,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        DictatedInput(
          controller: words,
          hintText: 'Ask for a change',
          dictation: () => dictation,
          onSend: onSend,
          errorText: errorText,
        ),
        overrides: [
          chatRecorderControllerProvider.overrideWith(() => recorder),
        ],
      ),
    );
    await tester.pump();
  }

  DesignSystemChatInput input(WidgetTester tester) =>
      tester.widget(find.byType(DesignSystemChatInput));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('what was said lands after what is there, to be read before it '
      'goes anywhere', (tester) async {
    var sent = 0;
    await show(tester, onSend: () => sent++);
    words.text = 'Make it ';

    input(tester).onStartRecording!();
    await tester.pump();
    expect(input(tester).phase, DesignSystemChatInputPhase.recording);
    expect(recorder.lastTranscriptionTargetResolver, dictation.resolveTarget);
    input(tester).onFinishRecording!();
    await tester.pump();
    expect(input(tester).phase, DesignSystemChatInputPhase.transcribing);
    recorder.emitTranscript(' shorter ');
    await settle(tester);

    expect(words.text, 'Make it shorter');
    expect(words.selection.baseOffset, words.text.length);
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    expect(recorder.clearResultCalls, 1);
    expect(sent, 0);
  });

  testWidgets('a take begun somewhere else does not land here, and none can '
      'be begun beside it', (tester) async {
    await show(tester);
    recorder.emitRecording();
    await tester.pump();
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    expect(input(tester).onStartRecording, isNull);
    recorder.emitTranscript('For the other field');
    await settle(tester);
    expect(words.text, isEmpty);
  });

  testWidgets('a failed take says so until something is sent, in place of '
      "the host's own error", (tester) async {
    await show(tester, onSend: () {}, errorText: 'From the page');
    expect(input(tester).errorText, 'From the page');
    input(tester).onStartRecording!();
    await tester.pump();
    recorder.emitError('no', kind: ChatRecorderErrorKind.permissionDenied);
    await settle(tester);

    expect(input(tester).errorText, isNot('From the page'));
    expect(input(tester).errorText, isNotEmpty);
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    input(tester).onSend!();
    await tester.pump();
    expect(input(tester).errorText, 'From the page');
  });

  testWidgets('a second tap while a take begins starts none, and a take that '
      'never began can be tried again', (tester) async {
    await show(tester);
    final tap = input(tester).onStartRecording!;
    recorder.startGate = Completer<void>();
    tap();
    await tester.pump();
    expect(input(tester).onStartRecording, isNull);
    expect(recorder.isForField, isTrue);

    recorder.startGate!.complete();
    await settle(tester);
    expect(input(tester).onStartRecording, isNotNull);
    expect(recorder.isForField, isFalse);
  });

  testWidgets('a take that is beginning goes on when someone else is told the '
      'recorder is busy', (tester) async {
    await show(tester);
    recorder.startGate = Completer<void>();
    input(tester).onStartRecording!();
    await tester.pump();
    recorder.emitError('busy', kind: ChatRecorderErrorKind.busy);
    await tester.pump();
    expect(recorder.isForField, isTrue);
    recorder.emitRecording();
    recorder.startGate!.complete();
    await tester.pump();
    recorder.emitTranscript('shorter');
    await settle(tester);
    expect(words.text, 'shorter');
  });

  testWidgets('a take refused because the recorder is busy says so', (
    tester,
  ) async {
    await show(tester);
    recorder.startGate = Completer<void>();
    input(tester).onStartRecording!();
    recorder.emitError('busy', kind: ChatRecorderErrorKind.busy);
    recorder.startGate!.complete();
    await settle(tester);
    expect(input(tester).errorText, isNotEmpty);
    expect(recorder.isForField, isFalse);
  });

  testWidgets('a cancelled take leaves the field as it was', (tester) async {
    await show(tester);
    input(tester).onStartRecording!();
    await tester.pump();
    input(tester).onCancelRecording!();
    await settle(tester);
    expect(words.text, isEmpty);
    expect(input(tester).phase, DesignSystemChatInputPhase.compose);
    expect(input(tester).onStartRecording, isNotNull);
  });

  testWidgets('going away drops the take that was begun here', (tester) async {
    await show(tester);
    input(tester).onStartRecording!();
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(recorder.cancelCalls, 1);
  });
}
