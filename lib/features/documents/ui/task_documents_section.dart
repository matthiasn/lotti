import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list_corners.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_excerpt.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_sheet.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class TaskDocumentsSectionKeys {
  static const add = Key('task-documents-add');
  static Key row(String documentId) => Key('task-document-row-$documentId');
  static Key icon(String documentId) => Key('task-document-icon-$documentId');
  static Key summary(String documentId) =>
      Key('task-document-summary-$documentId');
  static Key created(String documentId) =>
      Key('task-document-created-$documentId');
}

/// The task's documents, in their own card below its linked tasks and pull
/// requests (ADR 0167).
///
/// `TaskForm` shows it only while the task holds a document: the "Add" sheet
/// is the way to the first one, so the section never stands empty.
///
/// Documents stand oldest first, by when they were created, which each one
/// says. The card has no title: "New document" on its top border names it
/// ([DsEdgeActionCard]).
class TaskDocumentsSection extends ConsumerWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final documents = ref.watch(taskDocumentsProvider(taskId));
    final corner = Radius.circular(tokens.radii.l);
    final topCorner = DsEdgeActionCard.isPillInside(context)
        ? Radius.zero
        : corner;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: DsEdgeActionCard(
        actionKey: TaskDocumentsSectionKeys.add,
        label: context.messages.taskDocumentsNew,
        onTap: () => showNewDocumentSheet(context, taskId: taskId),
        // A row's own padding is as tall as the pill's lower half.
        childClearsPill: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Edge to edge with a hairline between rows, as the linked-tasks
            // and pull-request cards lay theirs out: a row's hover fill runs
            // the card's full width. The first and last row also reach its top
            // and bottom, and round their focus border to its corners.
            for (var i = 0; i < documents.length; i++) ...[
              if (i > 0) const DesignSystemDivider(),
              DesignSystemGroupedListCorners(
                key: ValueKey(documents[i].id),
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? topCorner : Radius.zero,
                  bottom: i == documents.length - 1 ? corner : Radius.zero,
                ),
                child: TaskDocumentRow(
                  taskId: taskId,
                  document: documents[i],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One document of a task: its title, what its text is, when it was created,
/// and then, quieter, what happened to it since.
///
/// The summary is always there: a one-liner or summary somebody wrote, in the
/// agent's violet, else how the text begins ([documentExcerpt], read on the
/// device), else that there is no text. The creation date is always there
/// too; an edited document adds its version and how long ago that was
/// written, as "Edited", so neither is taken for the other.
///
/// A version the agent wrote wears the agent's spark for an icon and names
/// the model: the agent writes without asking (ADR 0167), and this row is
/// where the task shows that it did.
///
/// While its document is open beside the task, the row is marked as the open
/// one. Tapping the row opens the document page, and everything that can be done
/// with the document is there: the row has no controls of its own.
class TaskDocumentRow extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.document,
    super.key,
  });

  final String taskId;
  final TaskDocumentEntry document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final current = document.data.current;
    final key = (taskId: taskId, documentId: document.id);
    // Read with `.value`: what a row shows stays while the next version
    // loads.
    final loaded = ref.watch(taskDocumentCurrentVersionProvider(key));
    final shown = current == null ? null : loaded.value;
    final byAgent = shown?.data.author == TaskDocumentAuthor.agent;
    final written =
        watchTaskDocumentOneLiner(
          ref,
          key: key,
          document: document,
          version: shown,
        ) ??
        taskDocumentWrittenSummary(document, shown);
    final summary =
        written ??
        switch (shown) {
          final version? =>
            documentExcerpt(
                  version.data.markdown,
                  title: document.data.title,
                ) ??
                messages.taskDocumentsNoText,
          null when current == null => messages.taskDocumentsNoText,
          // The first read is under way: the line keeps its place.
          null when loaded.isLoading => '',
          null => messages.taskDocumentsTextUnavailable,
        };
    final since = [
      if (current != null && current.number > 1) ...[
        messages.taskDocumentsVersion(current.number),
        messages.taskDocumentsEdited(
          relativeAgeOrDateLabel(
            messages,
            at: current.createdAt,
            now: clock.now(),
          ),
        ),
      ],
      if (byAgent)
        taskDocumentAuthorship(
          messages,
          shown!,
          model: watchTaskDocumentModel(ref, shown),
        ),
    ].join(' · ');

    final meta = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );

    // On desktop the document can be open beside this very row.
    Widget marked(Widget Function({required bool isOpen}) row) =>
        isDesktopLayout(context)
        ? ValueListenableBuilder(
            valueListenable: ref.read(navServiceProvider).desktopTaskDocument,
            builder: (_, open, _) => row(isOpen: open == key),
          )
        : row(isOpen: false);

    return marked(
      ({required isOpen}) => DesignSystemListItem(
        key: TaskDocumentsSectionKeys.row(document.id),
        activated: isOpen,
        selected: isOpen,
        onTap: () => openTaskDocument(
          context,
          taskId: taskId,
          documentId: document.id,
        ),
        titleMaxLines: null,
        titleContent: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              document.data.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            SizedBox(height: tokens.spacing.step1),
            Text(
              summary,
              key: TaskDocumentsSectionKeys.summary(document.id),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              // What a model said of the text reads in the agent's violet, as
              // AI-written one-liners do everywhere else.
              style: written == null
                  ? meta
                  : meta.copyWith(color: tokens.colors.aiCard.accent),
            ),
            SizedBox(height: tokens.spacing.step2),
            // On one line where there is room, else under each other. None of
            // it is ever cut.
            Wrap(
              spacing: tokens.spacing.step4,
              children: [
                Text(
                  messages.taskDocumentsCreated(
                    deviceTimestampLabel(context, document.meta.createdAt),
                  ),
                  key: TaskDocumentsSectionKeys.created(document.id),
                  style: meta,
                ),
                if (since.isNotEmpty) Text(since, style: meta),
              ],
            ),
          ],
        ),
        // The spark marks a version the agent wrote; a page, one written by
        // hand.
        leading: Icon(
          key: TaskDocumentsSectionKeys.icon(document.id),
          byAgent ? LottiIcons.aiSpark : LottiIcons.description,
          size: IconSizes.m,
          color: byAgent
              ? tokens.colors.aiCard.accent
              : tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
