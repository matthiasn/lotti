import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list_corners.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_excerpt.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_byline.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class TaskDocumentsSectionKeys {
  static const add = Key('task-documents-add');
  static const empty = Key('task-documents-empty');
  static Key row(String documentId) => Key('task-document-row-$documentId');
  static Key summary(String documentId) =>
      Key('task-document-summary-$documentId');
}

/// The task's documents, in their own card below its linked tasks and pull
/// requests (ADR 0167): what its agent suggests to write first, then the
/// documents, oldest first.
///
/// It is there before the first document, since it is where one is started:
/// "New document" stands on the card's top border ([DsEdgeActionCard]).
class TaskDocumentsSection extends ConsumerStatefulWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  ConsumerState<TaskDocumentsSection> createState() =>
      _TaskDocumentsSectionState();
}

class _TaskDocumentsSectionState extends ConsumerState<TaskDocumentsSection> {
  /// The suggestions shown last, by effect key: one being written is no longer
  /// open, and keeps its card until it is done.
  Map<String, PendingSuggestion> _suggestions = const {};

  List<MapEntry<String, PendingSuggestion>> _watchSuggestions() {
    final open = ref.watch(unifiedSuggestionListProvider(widget.taskId)).value;
    final writing = ref.watch(proposedDocumentsWritingProvider);
    return (_suggestions = {
      for (final MapEntry(:key, :value) in _suggestions.entries)
        if (writing.contains(key)) key: value,
      for (final suggestion in open?.documents ?? const <PendingSuggestion>[])
        suggestion.item.effectKeyIn(
          suggestion.changeSet.id,
          suggestion.itemIndex,
        ): suggestion,
    }).entries.toList();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final taskId = widget.taskId;
    final documents = ref.watch(taskDocumentsProvider(taskId));
    final suggestions = _watchSuggestions();
    final corner = Radius.circular(tokens.radii.l);
    final inset = EdgeInsets.symmetric(
      horizontal: DesignSystemListItem.contentInset(
        tokens,
        DesignSystemListItemSize.medium,
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: DsEdgeActionCard(
        actionKey: TaskDocumentsSectionKeys.add,
        label: messages.taskDocumentsNew,
        onTap: () => startNewDocument(context, taskId: taskId),
        // The title stands beside the pill's lower half.
        childClearsPill: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: inset.copyWith(
                top: tokens.spacing.step4,
                bottom: tokens.spacing.step2,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  messages.taskDocumentsTitle,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
            ),
            if (documents.isEmpty && suggestions.isEmpty)
              Padding(
                padding: inset.copyWith(bottom: tokens.spacing.step5),
                child: Text(
                  messages.taskDocumentsEmpty,
                  key: TaskDocumentsSectionKeys.empty,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            for (final (index, MapEntry(:key, value: suggestion))
                in suggestions.indexed) ...[
              if (index > 0) const DesignSystemDivider(),
              Padding(
                key: ValueKey(key),
                padding: inset.copyWith(
                  top: index == 0 ? tokens.spacing.step3 : tokens.spacing.step5,
                  bottom: tokens.spacing.step5,
                ),
                child: DocumentProposalCard(suggestion: suggestion),
              ),
            ],
            // Edge to edge with a hairline between rows, as the linked-tasks
            // and pull-request cards lay theirs out: a row's hover fill runs
            // the card's full width, and the last one rounds its focus border
            // to the card's corners.
            for (final (index, document) in documents.indexed) ...[
              if (index > 0 || suggestions.isNotEmpty)
                const DesignSystemDivider(),
              DesignSystemGroupedListCorners(
                key: ValueKey(document.id),
                borderRadius: BorderRadius.vertical(
                  bottom: index == documents.length - 1 ? corner : Radius.zero,
                ),
                child: TaskDocumentRow(taskId: taskId, document: document),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One document of a task: its title, what its text is, and who it is from.
///
/// The line on what it is is a one-liner or summary somebody wrote, in the
/// agent's violet, else how the text begins ([documentExcerpt], read on the
/// device), else that there is no text. Under it [TaskDocumentByline] names the
/// model that wrote it, and whoever changed it since.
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
            if (current != null) ...[
              SizedBox(height: tokens.spacing.step2),
              TaskDocumentByline(documentKey: key, current: current),
            ],
          ],
        ),
      ),
    );
  }
}
