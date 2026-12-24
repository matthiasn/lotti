import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/widgets/event_report_labels.dart';
import 'package:lotti/features/events/ui/widgets/event_section_header.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The report on an event, on its page (ADR 0217): whether it is closed, its first
/// lines, and what was recorded that is not in it. Before there is one, it offers
/// to write it.
class EventReportSection extends ConsumerWidget {
  const new({required this.event, super.key});

  final JournalEvent event;

  static const writeKey = Key('event-report-write');
  static const writeByHandKey = Key('event-report-write-by-hand');

  String get _eventId => event.meta.id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final tokens = context.designTokens;
    final report = ref.watch(eventReportProvider(_eventId));
    final material = ref.watch(eventMaterialProvider(_eventId)).value;
    // Not before the event's entries are read: an offer that turns into
    // another one a frame later is noise. Nor while its report is on its way.
    if (report == null && (material == null || material.hasReport)) {
      return const SizedBox.shrink();
    }
    final untold = ref.watch(eventUntoldProvider(_eventId))?.length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report != null) ...[
          EventSectionHeader(title: messages.eventReportTitle),
          _EventReportCard(event: event, report: report, untold: untold),
        ] else
          _EventReportOffer(
            text: untold > 0
                ? messages.eventReportOffer
                : messages.eventReportNothingYet,
            withheld: material!.withheld,
            writing: ref.watch(eventReportWritingProvider(_eventId)),
            onWrite: untold > 0 ? () => _write(ref) : null,
            onWriteByHand: () => _writeByHand(context, ref),
          ),
        SizedBox(height: tokens.spacing.step4),
      ],
    );
  }

  Future<void> _write(WidgetRef ref) async {
    final navigation = ref.read(navServiceProvider);
    final route = navigation.currentPath;
    final id = await ref
        .read(eventReportWritingProvider(_eventId).notifier)
        .write();
    // Onto the draft, unless the user went somewhere else meanwhile.
    if (id != null && navigation.currentPath == route) {
      beamToNamed(eventReportRoute(_eventId, id));
    }
  }

  /// Opens an empty report in the editor. It is stored with its first text.
  Future<void> _writeByHand(BuildContext context, WidgetRef ref) async {
    final documents = ref.read(taskDocumentRepositoryProvider);
    final navigation = ref.read(navServiceProvider);
    final route = navigation.currentPath;
    String? id;
    await showTaskDocumentEditor(
      context,
      taskId: _eventId,
      document: null,
      title: context.messages.eventReportEdit,
      newTitle: event.data.title,
      create: () async {
        final document = await documents.createReport(
          eventId: _eventId,
          title: event.data.title,
        );
        id = document?.id;
        return document;
      },
    );
    if (id == null) return;
    if ((await documents.document(id!))?.data.current != null &&
        navigation.currentPath == route) {
      beamToNamed(eventReportRoute(_eventId, id!));
    }
  }
}

class _EventReportCard extends ConsumerWidget {
  const new({required this.event, required this.report, required this.untold});

  final JournalEvent event;
  final TaskDocumentEntry report;

  /// How many entries are not in it yet.
  final int untold;

  static const _previewLines = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final version = ref
        .watch(
          taskDocumentCurrentVersionProvider((
            taskId: event.meta.id,
            documentId: report.id,
          )),
        )
        .value;
    final closed = documentClosedLabel(messages, report.data);
    final toCheck = [
      for (final passage in version?.data.passages ?? const <DocumentPassage>[])
        if (isUnsourced(passage)) passage,
    ].length;
    final title = report.data.title.trim();
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return DesignSystemSectionCard(
      onTap: () => beamToNamed(eventReportRoute(event.meta.id, report.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          Row(
            spacing: tokens.spacing.step2,
            children: [
              Icon(
                report.data.isClosed ? LottiIcons.verified : LottiIcons.edit,
                size: IconSizes.s,
                color: report.data.isClosed
                    ? tokens.colors.interactive.enabled
                    : tokens.colors.text.mediumEmphasis,
              ),
              Expanded(
                child: Text(
                  [
                    closed ?? messages.eventReportDraft,
                    if (!report.data.isClosed && toCheck > 0)
                      messages.eventReportToCheck(toCheck),
                  ].join(' · '),
                  style: caption,
                ),
              ),
            ],
          ),
          // Only where it says something the page's own title does not.
          if (title.isNotEmpty && title != event.data.title.trim())
            Text(
              title,
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          if (version != null)
            Text(
              version.data.markdown.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim(),
              maxLines: _previewLines,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          if (untold > 0)
            Text(messages.eventReportPending(untold), style: caption),
        ],
      ),
    );
  }
}

class _EventReportOffer extends StatelessWidget {
  const new({
    required this.text,
    required this.withheld,
    required this.writing,
    required this.onWrite,
    required this.onWriteByHand,
  });

  final String text;
  final int withheld;
  final EventReportWriting writing;

  /// Null when nothing was recorded to write from.
  final VoidCallback? onWrite;
  final VoidCallback onWriteByHand;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final quiet = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final problem = eventReportProblemLabel(messages, writing);
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          Text(
            writing.isWriting ? messages.eventReportWriting : text,
            style: tokens.typography.styles.body.bodyMedium.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          if (withheld > 0)
            Text(messages.eventReportWithheld(withheld), style: quiet),
          if (problem != null)
            Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: quiet.copyWith(color: tokens.colors.alert.error.ink),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: tokens.spacing.step3,
            runSpacing: tokens.spacing.step3,
            children: [
              DesignSystemButton(
                key: EventReportSection.writeByHandKey,
                label: messages.eventReportWriteByHand,
                variant: onWrite == null
                    ? DesignSystemButtonVariant.secondary
                    : DesignSystemButtonVariant.quiet,
                onPressed: writing.isWriting ? null : onWriteByHand,
              ),
              if (onWrite != null)
                DesignSystemButton(
                  key: EventReportSection.writeKey,
                  label: messages.eventReportWrite,
                  leadingIcon: LottiIcons.aiSpark,
                  variant: DesignSystemButtonVariant.secondary,
                  isLoading: writing.isWriting,
                  onPressed: writing.isWriting ? null : onWrite,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
