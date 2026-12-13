import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_skill_document_sheet.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class TaskDocumentsSectionKeys {
  static const title = Key('task-documents-title');
  static const add = Key('task-documents-add');
  static const addWithSkill = Key('task-documents-add-with-skill');
  static Key row(String documentId) => Key('task-document-row-$documentId');
  static Key copy(String documentId) => Key('task-document-copy-$documentId');
  static Key icon(String documentId) => Key('task-document-icon-$documentId');
}

/// The task's documents, in their own card below its linked tasks and pull
/// requests (ADR 0167).
///
/// `TaskForm` shows it only while the task holds a document: the "Add" sheet
/// is the way to the first one, so the section never stands empty. Each
/// document is a row with its version and age; tapping it opens the
/// document page, and its Copy action puts the current version's markdown
/// on the clipboard.
class TaskDocumentsSection extends ConsumerWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(taskDocumentsProvider(taskId));
    final tokens = context.designTokens;
    final messages = context.messages;
    final inset = DesignSystemListItem.contentInset(
      tokens,
      DesignSystemListItemSize.small,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: DesignSystemSectionCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              // On the rows' content edges, so the title starts over the row
              // text and the + centres over the rows' trailing controls; the
              // title row's height keeps the heading at the other cards' depth.
              padding: EdgeInsets.symmetric(horizontal: inset),
              height: DesignSystemSectionCard.titleRowHeight(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      messages.taskDocumentsTitle,
                      key: TaskDocumentsSectionKeys.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.subtitle.subtitle2
                          .copyWith(color: tokens.colors.text.highEmphasis),
                    ),
                  ),
                  DesignSystemIconAction(
                    key: TaskDocumentsSectionKeys.addWithSkill,
                    icon: LottiIcons.aiSpark,
                    tooltip: messages.taskDocumentsSkillAction,
                    tone: tokens.colors.interactive.enabled,
                    onPressed: () async =>
                        showNewSkillDocumentSheet(context, taskId: taskId),
                  ),
                  DesignSystemIconAction(
                    key: TaskDocumentsSectionKeys.add,
                    icon: LottiIcons.add,
                    tooltip: messages.taskDocumentsNew,
                    tone: tokens.colors.interactive.enabled,
                    onPressed: () async =>
                        showTaskDocumentEditor(context, taskId: taskId),
                  ),
                ],
              ),
            ),
            // Edge to edge with a hairline between rows, as the linked-tasks
            // and pull-request cards lay theirs out: a row's hover fill runs
            // the card's full width, square.
            for (var i = 0; i < documents.length; i++) ...[
              if (i > 0) const DesignSystemDivider(),
              TaskDocumentRow(
                key: ValueKey(documents[i].id),
                taskId: taskId,
                document: documents[i],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One document of a task: its title, then what its text is — a writing
/// skill's one-liner, in the agent's violet — or else its version and how
/// long ago it was written, or that it has no text yet. A version the agent
/// wrote wears the agent's spark for an icon and says so ("v3 · Written by
/// the agent · 2 h ago"): the agent writes without asking (ADR 0167), and
/// this row is where the task shows that it did.
/// Tapping the row opens the document page; the Copy action copies the
/// current version's markdown, and is offered only once there is one.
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
    // Read with `.value`: the line a row shows stays while the next version
    // loads.
    final version = ref
        .watch(
          taskDocumentCurrentVersionProvider((
            taskId: taskId,
            documentId: document.id,
          )),
        )
        .value;
    // The version read last stays shown while the next one loads.
    final shown = current == null ? null : version;
    final byAgent = shown?.data.author == TaskDocumentAuthor.agent;
    // What a skill said its text is, in a sentence: it describes the text
    // better than when it was written.
    final oneLiner = shown?.data.oneLiner;

    Future<void> copy() async {
      final version = await ref
          .read(taskDocumentRepositoryProvider)
          .currentVersion(document);
      if (version == null || !context.mounted) return;
      await copyTaskDocumentMarkdown(context, version.data.markdown);
    }

    return DesignSystemListItem(
      key: TaskDocumentsSectionKeys.row(document.id),
      onTap: () => openTaskDocument(
        context,
        taskId: taskId,
        documentId: document.id,
      ),
      title: document.data.title,
      titleMaxLines: 2,
      subtitle: current == null
          ? messages.taskDocumentsNoText
          : oneLiner ??
                (byAgent
                    ? taskDocumentVersionLine(
                        messages,
                        shown!,
                        now: clock.now(),
                      )
                    : '${messages.taskDocumentsVersion(current.number)} · '
                          '${relativeAgeOrDateLabel(messages, at: current.createdAt, now: clock.now())}'),
      // A skill's one-liner reads in the agent's violet, as AI-written
      // one-liners do everywhere else.
      subtitleEmphasis: oneLiner != null
          ? tokens.colors.aiCard.accent
          : tokens.colors.text.mediumEmphasis,
      size: DesignSystemListItemSize.small,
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
      // Copy is a quiet shortcut beside the row; the chevron, last on every
      // row so they line up, says the row itself opens the document.
      trailing: current == null
          ? null
          : DesignSystemIconAction(
              key: TaskDocumentsSectionKeys.copy(document.id),
              icon: LottiIcons.copy,
              tooltip: messages.taskDocumentsCopy,
              onPressed: copy,
            ),
      trailingExtra: Icon(
        LottiIcons.chevronRight,
        size: IconSizes.m,
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}
