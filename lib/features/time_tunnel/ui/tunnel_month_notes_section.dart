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
/// spoken, and shown as it was. No model rewrites it.
class TunnelMonthNotesSection extends ConsumerStatefulWidget {
  const new({
    required this.month,
    required this.draft,
    required this.goTo,
    super.key,
  });

  final DateTime month;

  /// What is being typed. It outlives this.
  final TextEditingController draft;
  final TunnelGoTo goTo;

  @override
  ConsumerState<TunnelMonthNotesSection> createState() =>
      _TunnelMonthNotesSectionState();
}

class _TunnelMonthNotesSectionState
    extends ConsumerState<TunnelMonthNotesSection> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    final draft = widget.draft;
    final text = draft.text;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final saved = await addTunnelMonthNote(widget.month, text);
    // Only what was saved goes, and not what was typed since. Also when the
    // user is on another month by now: it must not be there to send again.
    if (saved && draft.text == text) draft.clear();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final monthId = tunnelMonthNotesId(widget.month);
    final notes =
        ref.watch(tunnelMonthNotesProvider(widget.month)).value ?? const [];
    final isRecording = ref.watch(subjectTakeLiveProvider(monthId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        TunnelMonthHeading(messages.timeTunnelMonthNotes),
        for (final note in notes)
          _Note(
            key: ValueKey(note.meta.id),
            note: note,
            goTo: widget.goTo,
          ),
        DesignSystemChatInput(
          controller: widget.draft,
          hintText: messages.timeTunnelMonthNoteHint(
            DateFormat(
              'LLLL',
              Localizations.localeOf(context).toString(),
            ).format(widget.month),
          ),
          errorText: _failed ? messages.timeTunnelMonthNoteFailed : null,
          onSend: _saving ? null : _save,
          // The recording strip has the take from here on.
          onStartRecording: isRecording
              ? null
              : () => ref
                    .read(recordingSessionProvider)
                    .start(linkedId: monthId)
                    .ignore(),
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
