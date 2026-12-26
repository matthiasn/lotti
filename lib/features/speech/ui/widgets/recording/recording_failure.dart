import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the user why a microphone press, or a Stop, left no recording.
///
/// A failure they can do something about asks: a refused microphone leads to
/// the system's settings, a take running elsewhere can be stopped and saved.
/// The others are a toast; trying again is the microphone itself.
Future<void> showRecordingFailure(
  BuildContext context,
  InlineRecordingFailure failure, {
  required Future<void> Function() onOpenSettings,
  required Future<void> Function() onStopRunning,
}) async {
  final messages = context.messages;
  switch (failure) {
    case InlineRecordingFailure.microphoneDenied:
      if (await showConfirmationModal(
        context: context,
        title: messages.checkInMicrophoneDeniedCalloutTitle,
        message: messages.chatInputRecordingNoMicPermission,
        confirmLabel: messages.checkInOpenSettingsButton,
        isDestructive: false,
      )) {
        await onOpenSettings();
      }
    case InlineRecordingFailure.recorderBusy:
      if (await showConfirmationModal(
        context: context,
        title: messages.checkInRecorderBusyTitle,
        message: messages.goalCheckInRecorderBusyBody,
        confirmLabel: messages.goalCheckInStopRunning,
        isDestructive: false,
      )) {
        await onStopRunning();
      }
    case InlineRecordingFailure.startFailed:
    case InlineRecordingFailure.notSaved:
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: failure == InlineRecordingFailure.startFailed
            ? messages.checkInRecordingFailedTitle
            : messages.checkInRecordingNotSavedTitle,
        description: messages.chatInputRecordingFailed,
      );
  }
}

/// Asks before a running take is thrown away, then does it with [discard] —
/// unless what asked is gone: the take ended meanwhile.
Future<void> confirmDiscardRecording(
  BuildContext context,
  Future<void> Function() discard,
) async {
  final messages = context.messages;
  final confirmed = await showConfirmationModal(
    context: context,
    title: messages.audioRecordingDiscardDialogTitle,
    message: messages.audioRecordingDiscardDialogBody,
    cancelLabel: messages.audioRecordingDiscardDialogCancel,
    confirmLabel: messages.audioRecordingDiscardDialogConfirm,
  );
  if (confirmed && context.mounted) await discard();
}
