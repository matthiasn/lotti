import 'package:flutter/widgets.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_state.dart';
import 'package:lotti/l10n/app_localizations_context.dart';

/// The localized reason to show the user when a voice capture failed.
///
/// Every AI-assisted input surface shares one recorder, so they share this
/// mapping too: a denied microphone, a missing transcription model and a
/// failed request are three different problems with three different fixes,
/// and a single "Recording failed" toast for all of them tells the user
/// nothing they can act on. The diagnostic English in
/// [ChatRecorderState.error] stays in the log; this is what reaches the UI.
///
/// [keptInJournal] is the recorder's word that the take behind a failed
/// transcription was saved as a recording; the message then says where it
/// is, instead of asking the user to say it all again.
String chatRecorderErrorMessage(
  BuildContext context,
  ChatRecorderErrorKind? kind, {
  bool keptInJournal = false,
}) {
  final messages = context.messages;
  String withKept(String reason) => keptInJournal
      ? '${messages.chatInputTranscriptionFailedKept} $reason'
      : reason;
  return switch (kind) {
    ChatRecorderErrorKind.permissionDenied =>
      messages.chatInputRecordingNoMicPermission,
    ChatRecorderErrorKind.noAudioModel =>
      keptInJournal
          ? messages.chatInputRecordingNoAudioModelKept
          : messages.chatInputRecordingNoAudioModel,
    ChatRecorderErrorKind.transcriptionFailed =>
      keptInJournal
          ? messages.chatInputTranscriptionFailedKept
          : messages.chatInputTranscriptionFailed,
    ChatRecorderErrorKind.accountLimitReached => withKept(
      messages.lottiAiLimitReached,
    ),
    ChatRecorderErrorKind.accountSignedOut => withKept(
      messages.lottiAiSignedOut,
    ),
    ChatRecorderErrorKind.noAudioFile => messages.chatInputNoAudioRecorded,
    // Busy and start failures are transient: the generic retry line is the
    // honest thing to say about them.
    ChatRecorderErrorKind.busy ||
    ChatRecorderErrorKind.startFailed ||
    null => messages.chatInputRecordingFailed,
  };
}
