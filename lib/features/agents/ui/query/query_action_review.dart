import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/time_entry_datetime.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/document_proposal_card.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/agents/ui/localized_change_summary.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/labels/state/labels_list_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:material_ui/material_ui.dart';

/// A chat-owned proposal stays inert until the user decides. With more than
/// one change, each row takes its own confirm/reject and the set-level
/// buttons resolve whatever is still pending. Completed items remain visible
/// and are never repeated when retrying a set.
///
/// A document version is the exception (ADR 0167): the chat writes it as
/// soon as the answer is saved, so its row normally arrives applied. While
/// that write runs ([applying]) the buttons wait; one that failed stays
/// pending and is applied from here like any other change.
///
/// A proposed document shows its review card instead of a row: only that
/// card's Generate writes it, never a set-level Accept (ADR 0190).
class QueryActionReview extends ConsumerStatefulWidget {
  const new({
    required this.chatKey,
    required this.chatId,
    required this.taskId,
    required this.answer,
    this.approved,
    this.access,
    this.canApply = true,
    this.applying = false,
    super.key,
  });

  final QueryChatKey chatKey;
  final String chatId;

  /// The task the chat is about, which a proposed document is written on.
  final String taskId;
  final QueryChatAnswer answer;
  final bool? approved;
  final QueryAccessSnapshot? access;
  final bool canApply;

  /// The chat is still writing this answer's document versions.
  final bool applying;

  /// What heads an answer holding [actions] in the chat, in place of the
  /// model's own text: "Proposed changes" — or "Documents" when every one
  /// is a document version, which is written, not proposed (ADR 0167).
  static String heading(AppLocalizations messages, List<ChangeItem> actions) =>
      actions.every(
        (item) => item.toolName == TaskAgentToolNames.writeDocumentVersion,
      )
      ? messages.taskDocumentsTitle
      : messages.queryActionsReview;

  @override
  ConsumerState<QueryActionReview> createState() => _QueryActionReviewState();
}

class _QueryActionReviewState extends ConsumerState<QueryActionReview> {
  bool _busy = false;
  bool _failed = false;
  bool? _decision;

  Future<void> _resolve(bool approved) => _run(() async {
    final results = await ref
        .read(queryChatActionServiceProvider)
        .resolve(
          agentId: widget.chatKey.agentId,
          chatId: widget.chatId,
          questionId: widget.answer.questionId,
          approved: approved,
        );
    if (mounted) _decision = approved;
    return results.any((r) => !r.success);
  });

  Future<void> _resolveItem(int index, {required bool approved}) =>
      _run(() async {
        final result = await ref
            .read(queryChatActionServiceProvider)
            .resolveItem(
              agentId: widget.chatKey.agentId,
              chatId: widget.chatId,
              questionId: widget.answer.questionId,
              itemIndex: index,
              approved: approved,
            );
        return result != null && !result.success;
      });

  /// The review card of the proposed document at [index], decided as its
  /// own item through the chat's confirmation, with what the user chose.
  Widget _proposalCard(ChangeItem item, int index) {
    final service = ref.read(queryChatActionServiceProvider);
    Future<ToolExecutionResult?> decide({
      required bool approved,
      Map<String, dynamic>? choices,
    }) async {
      final result = await service.resolveItem(
        agentId: widget.chatKey.agentId,
        chatId: widget.chatId,
        questionId: widget.answer.questionId,
        itemIndex: index,
        approved: approved,
        choices: choices,
      );
      if (mounted) {
        ref.invalidate(
          queryActionChangeSetProvider((
            agentId: widget.chatKey.agentId,
            questionId: widget.answer.questionId,
          )),
        );
      }
      return result;
    }

    return DocumentProposalCard.decidedBy(
      key: ValueKey('chat-proposal-${widget.answer.questionId}-$index'),
      item: item,
      taskId: widget.taskId,
      effectKey: item.effectKeyIn(
        QueryChatStore.actionSetId(widget.answer.questionId),
        index,
      ),
      onGenerate: (_, choices) async =>
          await decide(approved: true, choices: choices) ??
          const ToolExecutionResult(success: false, output: 'busy'),
      onDismiss: (_) async {
        await decide(approved: false);
        return true;
      },
    );
  }

  /// Runs one decision, reporting whether anything failed to apply, then
  /// refreshes the persisted set.
  Future<void> _run(Future<bool> Function() decide) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final failed = await decide();
      if (!mounted) return;
      setState(() => _failed = failed);
      ref.invalidate(
        queryActionChangeSetProvider((
          agentId: widget.chatKey.agentId,
          questionId: widget.answer.questionId,
        )),
      );
    } catch (_) {
      // Provider/handler errors may contain source text: show only app copy.
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Rebuild from executable values and live target names, never a model's
  /// description of an ID-only change. Dates are explicit, including overnight
  /// sessions; follow-up task options and simultaneous checklist edits stay visible.
  List<String> _descriptions(BuildContext context, ChangeItem item) {
    final messages = context.messages;
    final args = item.args;
    final target = widget.access?.entries[args['targetTaskId']];
    final checklist = widget.access?.entries[args['id']];
    final labelName = item.toolName == TaskAgentToolNames.assignTaskLabel
        ? ref
              .watch(labelsStreamProvider)
              .value
              ?.where(
                (label) =>
                    label.id == args['id'] &&
                    label.deletedAt == null &&
                    (label.private != true ||
                        widget.access?.showPrivate == true),
              )
              .firstOrNull
              ?.name
        : null;
    final display = <String, dynamic>{
      ...args,
      if (item.toolName == TaskAgentToolNames.assignTaskLabel)
        'labelName': labelName ?? args['id'],
      if (target is Task) 'targetTitle': target.data.title,
      if (checklist is ChecklistItem && !args.containsKey('title'))
        'title': checklist.data.title,
    };
    final lines = <String>[
      localizedChangeSummary(messages, item.toolName, display) ??
          item.humanSummary,
      // A document version carries the agent's line on what it changes.
      if (item.toolName == TaskAgentToolNames.writeDocumentVersion)
        if (args['changeSummary'] case final String summary
            when summary.trim().isNotEmpty)
          summary.trim(),
    ];
    if (item.toolName == TaskAgentToolNames.updateChecklistItem) {
      final title = display['title'];
      if (title is String) {
        lines.clear();
        if (args.containsKey('title')) {
          lines.add(messages.agentSummaryUpdateItem(title));
        }
        if (args['isChecked'] case final bool checked) {
          lines.add(
            checked
                ? messages.agentSummaryCheckItem(title)
                : messages.agentSummaryUncheckItem(title),
          );
        }
        if (args['isArchived'] case final bool archived) {
          lines.add(
            archived
                ? messages.agentSummaryArchiveItem(title)
                : messages.agentSummaryRestoreItem(title),
          );
        }
      }
    }
    final timeTarget = widget.access?.entries[args['entryId']];
    if (item.toolName == TaskAgentToolNames.updateTimeEntry &&
        timeTarget is JournalEntry) {
      String format(DateTime at) => deviceTimestampLabel(context, at);
      lines.insert(
        0,
        messages.queryActionsTarget(
          messages.agentSummaryTimeRangeBetween(
            format(timeTarget.meta.dateFrom),
            format(timeTarget.meta.dateTo),
          ),
        ),
      );
    }
    final dates = <String>[];
    for (final key in ['startTime', 'endTime']) {
      if (args[key] case final String raw) {
        final date = parseTimeEntryLocalDateTime(raw);
        if (date != null) {
          dates.add(DateFormat.yMMMd(messages.localeName).format(date));
        }
      }
    }
    if (dates.isNotEmpty) lines.add(dates.toSet().join(' – '));
    if (item.toolName == TaskAgentToolNames.createFollowUpTask) {
      if (args['description'] case final String description) {
        lines.add(description);
      }
      for (final (key, tool) in [
        ('dueDate', TaskAgentToolNames.updateTaskDueDate),
        ('priority', TaskAgentToolNames.updateTaskPriority),
      ]) {
        if (args.containsKey(key)) {
          lines.add(localizedChangeSummary(messages, tool, args)!);
        }
      }
    }
    if (item.toolName == TaskAgentToolNames.migrateChecklistItem &&
        target is Task) {
      lines.add(messages.queryActionsTarget(target.data.title));
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final decision = widget.approved ?? _decision;
    // Watched before any verdict too: a per-item decision opens the set.
    final saved = ref.watch(
      queryActionChangeSetProvider((
        agentId: widget.chatKey.agentId,
        questionId: widget.answer.questionId,
      )),
    );
    final items = saved.value?.items ?? widget.answer.proposedActions;
    final completed =
        saved.value != null &&
        items.every((item) => item.status != ChangeItemStatus.pending);
    final loading = decision == true && saved.value == null && !saved.hasError;
    final perItem = items.length > 1 && decision != false && widget.canApply;
    bool proposal(ChangeItem item) =>
        item.toolName == TaskAgentToolNames.proposeDocument;
    // Set-level buttons only while they can act: once the only pending
    // changes are status changes or proposed documents, each row's own
    // buttons, or its card, decide them.
    final setLevel =
        (items.length == 1 && !proposal(items.single)) ||
        items.any(
          (item) =>
              item.status == ChangeItemStatus.pending &&
              !AgentToolRegistry.individualConfirmTools.contains(
                item.toolName,
              ),
        );
    final busy = _busy || widget.applying;
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, item) in items.indexed)
            if (proposal(item) &&
                item.status == ChangeItemStatus.pending &&
                decision != false &&
                widget.canApply)
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.step3),
                child: _proposalCard(item, index),
              )
            else
              Padding(
                padding: EdgeInsets.only(top: tokens.spacing.step3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            _descriptions(context, item).join('\n'),
                            style: tokens.typography.styles.body.bodySmall,
                          ),
                          if (!_busy && item.status != ChangeItemStatus.pending)
                            Text(
                              item.status == ChangeItemStatus.confirmed
                                  ? messages.changeSetItemConfirmed
                                  : messages.changeSetItemRejected,
                              style: tokens.typography.styles.others.caption,
                            ),
                        ],
                      ),
                    ),
                    if (perItem &&
                        item.status == ChangeItemStatus.pending &&
                        !proposal(item))
                      RowActions(
                        busy: false,
                        enabled: !busy,
                        onReject: () => _resolveItem(index, approved: false),
                        onConfirm: () => _resolveItem(index, approved: true),
                      ),
                  ],
                ),
              ),
          SizedBox(height: tokens.spacing.step3),
          if (decision == false)
            Text(
              messages.aiCardProposalDismissed,
              style: tokens.typography.styles.others.caption,
            )
          else if (!completed) ...[
            // Shown even without the set-level buttons: a failed confirm on a
            // status change's own row must still say why it is still open.
            if (_failed || saved.hasError)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spacing.step2),
                child: Text(
                  messages.queryActionsIncomplete,
                  style: tokens.typography.styles.others.caption,
                ),
              ),
            if (setLevel)
              Wrap(
                spacing: tokens.spacing.step2,
                runSpacing: tokens.spacing.step2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Quiet Dismiss first, the way forward last: the order of
                  // the card's ✕/✓.
                  if (decision == null)
                    DesignSystemButton(
                      label: items.length > 1
                          ? messages.queryActionsDismissAll
                          : messages.queryActionsDismiss,
                      // Neutral: teal marks only the way forward.
                      variant: DesignSystemButtonVariant.quiet,
                      onPressed: busy || !widget.canApply
                          ? null
                          : () => _resolve(false),
                    ),
                  DesignSystemButton(
                    label: decision == true
                        ? messages.projectNextStepRetry
                        : items.length > 1
                        ? messages.queryActionsAcceptAll
                        : messages.queryActionsAccept,
                    isLoading: busy || loading,
                    onPressed: widget.canApply ? () => _resolve(true) : null,
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
