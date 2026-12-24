import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens one sentence of a report: what it rests on, each entry a tap away,
/// and what can be done with it.
Future<void> showEventReportSentence(
  BuildContext context, {
  required String eventId,
  required DocumentPassage passage,
  required ValueChanged<String> onOpenEntry,
  required VoidCallback onOpenEvent,
  required VoidCallback onKeep,
  required ValueChanged<String> onChange,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.eventReportSentenceTitle,
  padding: EdgeInsets.all(context.designTokens.spacing.step5),
  builder: (context) {
    void close(VoidCallback then) {
      Navigator.of(context).pop();
      then();
    }

    return EventReportSentence(
      eventId: eventId,
      passage: passage,
      onOpenEntry: (id) => close(() => onOpenEntry(id)),
      onOpenEvent: () => close(onOpenEvent),
      onKeep: () => close(onKeep),
      onChange: (text) => close(() => onChange(text)),
    );
  },
);

/// The body of [showEventReportSentence].
class EventReportSentence extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    required this.passage,
    required this.onOpenEntry,
    required this.onOpenEvent,
    required this.onKeep,
    required this.onChange,
    super.key,
  });

  final String eventId;
  final DocumentPassage passage;
  final ValueChanged<String> onOpenEntry;
  final VoidCallback onOpenEvent;
  final VoidCallback onKeep;

  /// Receives the sentence as the user wants it, empty to take it out.
  final ValueChanged<String> onChange;

  static const fieldKey = Key('report-sentence-field');

  @override
  ConsumerState<EventReportSentence> createState() =>
      _EventReportSentenceState();
}

class _EventReportSentenceState extends ConsumerState<EventReportSentence> {
  late final _text = TextEditingController(text: widget.passage.text);
  bool _isEditing = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final passage = widget.passage;
    final quiet = tokens.typography.styles.body.bodyMedium.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isEditing)
          DesignSystemTextarea(
            fieldKey: EventReportSentence.fieldKey,
            controller: _text,
          )
        else
          Text(
            passage.text,
            style: tokens.typography.styles.body.bodyLarge.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        SizedBox(height: tokens.spacing.step4),
        if (passage.sourceIds.isEmpty)
          Text(
            passage.confirmed
                ? messages.eventReportConfirmedByYou
                : messages.eventReportNoSource,
            style: quiet,
          ),
        for (final id in passage.sourceIds) _source(context, id),
        SizedBox(height: tokens.spacing.step5),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: _isEditing
              ? [
                  DesignSystemButton(
                    label: messages.cancelButton,
                    variant: DesignSystemButtonVariant.quiet,
                    size: DesignSystemButtonSize.medium,
                    onPressed: () => setState(() {
                      _text.text = passage.text;
                      _isEditing = false;
                    }),
                  ),
                  DesignSystemButton(
                    label: messages.saveButton,
                    size: DesignSystemButtonSize.medium,
                    onPressed: () => widget.onChange(_text.text),
                  ),
                ]
              : [
                  DesignSystemButton(
                    label: messages.eventReportRemove,
                    variant: DesignSystemButtonVariant.quiet,
                    size: DesignSystemButtonSize.medium,
                    onPressed: () => widget.onChange(''),
                  ),
                  DesignSystemButton(
                    label: messages.eventReportChange,
                    variant: isUnsourced(passage)
                        ? DesignSystemButtonVariant.tertiary
                        : DesignSystemButtonVariant.secondary,
                    size: DesignSystemButtonSize.medium,
                    onPressed: () => setState(() => _isEditing = true),
                  ),
                  if (isUnsourced(passage))
                    DesignSystemButton(
                      label: messages.eventReportKeep,
                      size: DesignSystemButtonSize.medium,
                      onPressed: widget.onKeep,
                    ),
                ],
        ),
      ],
    );
  }

  Widget _source(BuildContext context, String id) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final isEvent = id == widget.eventId;
    // The entry itself: it is a source also once it is off the event.
    final source = ref.watch(entryControllerProvider(id));
    if (!isEvent && source.isLoading && !source.hasValue) {
      return const SizedBox.shrink();
    }
    final entry = source.value?.entry;
    final (icon, title, at) = switch (entry) {
      _ when isEvent => (
        LottiIcons.eventConfirmed,
        messages.eventReportFromEvent,
        null,
      ),
      JournalAudio(:final data) => (
        LottiIcons.mic,
        messages.eventsVoiceNote,
        data.dateFrom,
      ),
      JournalImage(:final data) => (
        LottiIcons.image,
        messages.eventsTimelinePhoto,
        data.capturedAt,
      ),
      final JournalEntity it => (
        LottiIcons.note,
        messages.eventsTimelineNote,
        it.meta.dateFrom,
      ),
      null => (LottiIcons.linkOff, messages.eventReportSourceGone, null),
    };
    final opens = isEvent || entry != null;
    return DesignSystemListItem(
      key: ValueKey('report-source-$id'),
      size: DesignSystemListItemSize.small,
      borderRadius: BorderRadius.circular(tokens.radii.m),
      leading: Icon(
        icon,
        size: IconSizes.m,
        color: tokens.colors.text.mediumEmphasis,
      ),
      title: title,
      subtitle: at == null ? null : deviceTimestampLabel(context, at),
      onTap: !opens
          ? null
          : isEvent
          ? widget.onOpenEvent
          : () => widget.onOpenEntry(id),
      trailingExtra: opens
          ? Icon(
              LottiIcons.chevronRight,
              size: IconSizes.m,
              color: tokens.colors.text.mediumEmphasis,
            )
          : null,
    );
  }
}
