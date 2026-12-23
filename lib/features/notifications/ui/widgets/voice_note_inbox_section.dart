import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/notifications/state/voice_note_inbox.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:material_ui/material_ui.dart';

/// The bell's second list: voice notes that belong to no task, each with a
/// way to make it one and a way to leave it the note it is.
///
/// Draws nothing while there are none — the flag off, or every note filed —
/// so the bell is the alert list it was. Reads the notes through `.value`,
/// so a re-read after a change keeps the rows on screen.
class VoiceNoteInboxSection extends ConsumerWidget {
  const new({
    required this.onOpen,
    this.onMakeTask,
    this.divided = false,
    this.showHeader = true,
    super.key,
  });

  /// Opens the recording itself. The caller closes the popover first.
  final void Function(JournalAudio note) onOpen;

  /// Makes the note a task and goes there. The caller closes the popover.
  /// Null where no task can be made; the rows then carry no such button.
  final void Function(JournalAudio note)? onMakeTask;

  /// Whether alerts are listed above, so a rule sets the two lists apart.
  final bool divided;

  /// Whether the list names itself. Off where the popover's own title
  /// already does, so the name is not said twice.
  final bool showHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(voiceNoteInboxProvider).value ?? const [];
    if (notes.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divided)
          // A plain rule: the popover is laid out by intrinsic size, which
          // `DesignSystemDivider` (a LayoutBuilder) cannot answer.
          Divider(
            height: tokens.spacing.step3,
            color: tokens.colors.decorative.level02,
          ),
        if (showHeader)
          Padding(
            // More above than below: the label belongs to its rows.
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.step4,
              tokens.spacing.step4,
              tokens.spacing.step4,
              tokens.spacing.step1,
            ),
            child: Text(
              context.messages.voiceNoteInboxTitle,
              style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        for (final note in notes)
          _VoiceNoteRow(
            key: ValueKey(note.meta.id),
            note: note,
            onOpen: () => onOpen(note),
            onMakeTask: onMakeTask == null ? null : () => onMakeTask!(note),
            onKeepAsNote: () => _keepAsNote(context, ref, note.meta.id),
          ),
      ],
    );
  }
}

/// Takes [id] off the list and says what that did, with a way back: a row
/// vanishing under a close icon would otherwise look like a deletion.
Future<void> _keepAsNote(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final inbox = ref.read(voiceNoteInboxProvider.notifier);
  final messages = context.messages;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await inbox.dismiss(id);
  } on Object {
    // Nothing was taken off: the list has been read again and the row is
    // back, so there is nothing to confirm or to undo. The inbox logged it.
    return;
  }
  messenger?.showDesignSystemToast(
    tone: DesignSystemToastTone.success,
    title: messages.voiceNoteInboxKept,
    description: messages.voiceNoteInboxKeptDescription,
    // The strip shows how long the way back stays open.
    countdown: true,
    replaceCurrent: true,
    action: ToastAction(
      label: messages.designSystemUndoLabel,
      onPressed: () => inbox.restore(id).ignore(),
    ),
  );
}

/// What a voice note is called in the bell: what was said, on one line of
/// running text, or null when nothing has been transcribed yet.
///
/// The entry's own text first, as the user may have edited it; where that is
/// blank, the latest transcript that says anything.
String? voiceNoteInboxSnippet(JournalAudio note) {
  String? oneLine(String? text) {
    final line = text?.replaceAll(RegExp(r'\s+'), ' ').trim();
    return line == null || line.isEmpty ? null : line;
  }

  final own = oneLine(note.entryText?.plainText);
  if (own != null) return own;
  for (final transcript in (note.data.transcripts ?? const []).reversed) {
    final said = oneLine(transcript.transcript);
    if (said != null) return said;
  }
  return null;
}

class _VoiceNoteRow extends StatelessWidget {
  const new({
    required this.note,
    required this.onOpen,
    required this.onKeepAsNote,
    this.onMakeTask,
    super.key,
  });

  final JournalAudio note;
  final VoidCallback onOpen;
  final VoidCallback onKeepAsNote;
  final VoidCallback? onMakeTask;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final recorded = note.meta.dateFrom;
    final when =
        '${DateFormat.MMMd(locale).format(recorded)}, '
        '${DateFormat.jm(locale).format(recorded)}';
    final length = formatElapsed(note.data.duration);
    final snippet = voiceNoteInboxSnippet(note);
    final lowText = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.lowEmphasis,
    );
    // The alert row's own skeleton — accent glyph, semibold name, quiet
    // second line, close icon at the end — so the bell reads as one list.
    // What a voice note adds is a single borderless action under its text.
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step4,
          vertical: tokens.spacing.step3,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              LottiIcons.mic,
              size: IconSizes.m,
              color: tokens.colors.interactive.enabled,
            ),
            SizedBox(width: tokens.spacing.step3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // What was said names the note. Until there is a
                  // transcript, when it was recorded is what tells two
                  // notes apart.
                  Text(
                    snippet ?? when,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.body.bodyMedium.copyWith(
                      color: tokens.colors.text.highEmphasis,
                      fontWeight: tokens.typography.weight.semiBold,
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step1),
                  Text(
                    snippet == null
                        ? '${messages.voiceNoteInboxUntitled} · $length'
                        : '$when · $length',
                    style: lowText,
                  ),
                  if (onMakeTask != null) ...[
                    SizedBox(height: tokens.spacing.step1),
                    DesignSystemButton(
                      label: messages.voiceNoteInboxMakeTask,
                      variant: DesignSystemButtonVariant.tertiary,
                      size: DesignSystemButtonSize.dense,
                      leadingIcon: LottiIcons.addTask,
                      onPressed: onMakeTask,
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              // Same control, same place as on an alert. Here it deletes
              // nothing: the toast says so and offers the way back.
              visualDensity: VisualDensity.compact,
              tooltip: messages.voiceNoteInboxDismiss,
              icon: Icon(
                LottiIcons.close,
                size: IconSizes.m,
                color: tokens.colors.text.lowEmphasis,
              ),
              onPressed: onKeepAsNote,
            ),
          ],
        ),
      ),
    );
  }
}
