import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/service/task_document_dictation.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// Records one take on task [taskId], filed under [categoryId], and returns
/// the id of the audio entry it became, or null when it was discarded or
/// undone — the recording strip in production, a fake in tests.
typedef TaskDocumentAudioRecorder =
    Future<String?> Function(
      BuildContext context, {
      required String taskId,
      String? categoryId,
    });

/// The recording strip's take on the task, answered once it is committed.
/// The take is the task's like any voice note; its transcription is started
/// by [recordTaskDocument], not by the recorder's own automation.
Future<String?> _recordOnStrip(
  BuildContext context, {
  required String taskId,
  String? categoryId,
}) => ProviderScope.containerOf(context, listen: false)
    .read(recordingSessionProvider)
    .start(
      linkedId: taskId,
      categoryId: categoryId,
      transcriptionHandledByCaller: true,
    );

/// Records a document for task [taskId]: the user speaks it, and the
/// recording becomes a document ([TaskDocumentDictation]) — its transcript
/// first, written up by the task's agent when it has one.
///
/// [context] has to outlive the recording: the Add sheet's row passes its
/// navigator's, since the sheet closes as the take starts. A toast says the
/// recording is saved and on its way to a document, and another how it
/// went, with Open for the new document. Whatever fails is logged and said
/// as a document that could not be created: it is called unawaited, and
/// nothing above it would hear.
Future<void> recordTaskDocument(
  BuildContext context, {
  required String taskId,
  TaskDocumentAudioRecorder recordAudio = _recordOnStrip,
}) async {
  // The app-wide container, read before the first await: it outlives the
  // page the take was started on.
  final container = ProviderScope.containerOf(context, listen: false);
  final messages = context.messages;
  TaskDocumentDictationOutcome outcome;
  // Whether a recording was saved: a failure before then keeps nothing.
  String? audioId;
  try {
    final task = await container
        .read(journalDbProvider)
        .journalEntityById(taskId);
    if (task is! Task || !context.mounted) return;
    audioId = await recordAudio(
      context,
      taskId: taskId,
      categoryId: task.meta.categoryId,
    );
    if (audioId == null) return;
    if (context.mounted) {
      // Transcribing takes a while; say what is coming.
      context.showToast(
        tone: DesignSystemToastTone.success,
        title: messages.taskDocumentsDictating,
      );
    }
    outcome = await container
        .read(taskDocumentDictationProvider)
        .start(
          taskId: taskId,
          audioId: audioId,
          title: messages.taskDocumentsDictatedTitle,
        );
  } catch (error, stackTrace) {
    container
        .read(domainLoggerProvider)
        .error(
          LogDomain.general,
          error,
          stackTrace: stackTrace,
          subDomain: 'recordTaskDocument',
          message: 'Failed to record a document',
        );
    if (audioId == null) {
      if (context.mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: messages.taskDocumentsRecordFailed,
          replaceCurrent: true,
        );
      }
      return;
    }
    outcome = const TaskDocumentDictationFailed();
  }
  if (!context.mounted) return;
  switch (outcome) {
    case TaskDocumentDictated(:final documentId, :final agentWriting):
      context.showToast(
        tone: DesignSystemToastTone.success,
        title: agentWriting
            ? messages.taskDocumentsDictatedWriting
            : messages.taskDocumentsDictated,
        replaceCurrent: true,
        action: ToastAction(
          label: messages.taskDocumentsOpen,
          onPressed: () => openTaskDocument(
            context,
            taskId: taskId,
            documentId: documentId,
          ),
        ),
      );
    case TaskDocumentNotTranscribed():
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: messages.taskDocumentsDictationNoWords,
        replaceCurrent: true,
      );
    case TaskDocumentDictationFailed():
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: messages.taskDocumentsDictationFailed,
        replaceCurrent: true,
      );
  }
}

/// The "Add" sheet's row that records a new document on task [taskId]: it
/// closes the sheet and starts a take on the recording strip.
class RecordDocumentItem extends StatelessWidget {
  const RecordDocumentItem(this.taskId, {super.key});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.mic,
      title: context.messages.taskDocumentsRecordAction,
      subtitle: context.messages.taskDocumentsRecordActionHint,
      trailing: DsActionRowTrailing.chevron,
      onTap: () {
        // The navigator's context stays while the take runs and is written
        // up; the sheet's own goes with it.
        final host = (Navigator.of(context)..pop()).context;
        recordTaskDocument(host, taskId: taskId).ignore();
      },
    );
  }
}

/// The documents feature's create-entry action for recording a document
/// (wired into `JournalDetailSlots.taskCreateActions`), offered beside
/// "Write a document" while task documents are switched on.
Widget? recordDocumentAction(WidgetRef ref, String taskId) =>
    ref.watch(taskDocumentsEnabledProvider) ? RecordDocumentItem(taskId) : null;
