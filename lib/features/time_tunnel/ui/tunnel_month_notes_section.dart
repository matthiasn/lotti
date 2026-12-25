import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_notes.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_view.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:material_ui/material_ui.dart';

/// What the user says about a month, whenever they look back on it: typed or
/// spoken, and shown as it was. A chapter can be made from it, beside it.
class TunnelMonthNotesSection extends ConsumerWidget {
  const new({required this.month, required this.goTo, super.key});

  final DateTime month;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final monthId = tunnelMonthNotesId(month);
    final notes = ref.watch(tunnelMonthNotesProvider(month)).value ?? const [];
    final isRecording = ref.watch(subjectTakeLiveProvider(monthId));
    final draft = ref.watch(tunnelMonthDraftProvider(month));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        TunnelMonthHeading(messages.timeTunnelMonthNotes),
        for (final note in notes)
          _Note(
            key: ValueKey(note.meta.id),
            note: note,
            goTo: goTo,
          ),
        ValueListenableBuilder(
          valueListenable: draft.save,
          builder: (context, save, _) => DesignSystemChatInput(
            controller: draft.text,
            hintText: messages.timeTunnelMonthNoteHint(
              DateFormat(
                'LLLL',
                Localizations.localeOf(context).toString(),
              ).format(month),
            ),
            errorText: save == TunnelNoteSave.failed
                ? messages.timeTunnelMonthNoteFailed
                : null,
            onSend: save == TunnelNoteSave.saving ? null : draft.send,
            // The recording strip has the take from here on.
            onStartRecording: isRecording
                ? null
                : () => ref
                      .read(recordingSessionProvider)
                      .start(linkedId: monthId)
                      .ignore(),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const new({required this.note, required this.goTo, super.key});

  final JournalEntity note;
  final TunnelGoTo goTo;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final text = note.entryText?.plainText.trim() ?? '';
    final audio = switch (note) {
      final JournalAudio audio => audio,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: goTo('/journal/${note.meta.id}'),
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.spacing.step2,
                  children: [
                    if (text.isNotEmpty)
                      Text(
                        text,
                        style: styles.body.bodyMedium.copyWith(
                          color: tokens.colors.text.highEmphasis,
                        ),
                      ),
                    Text(
                      [
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toString(),
                        ).format(note.meta.dateFrom),
                        if (audio != null) formatElapsed(audio.data.duration),
                      ].join(' · '),
                      style: styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (audio != null) RecordingPlayback(audio),
      ],
    );
  }
}
