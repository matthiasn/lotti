import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/tasks/state/task_link_groups_controller.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/link_created_feedback.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/relationship_type_selector.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_relationship_sections.dart';
import 'package:lotti/features/tasks/ui/linked_tasks/task_search_picker_body.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The relations offered as chips; the rest are behind "More…".
const _commonRelations = [
  DirectedRelation(EntryLinkType.basic),
  DirectedRelation(EntryLinkType.blocks, inverse: true),
  DirectedRelation(EntryLinkType.followsUp, inverse: true),
];

/// The one way to add a linked task: a field that names a new task or finds
/// one there is, and chips that say how it belongs to this one ("Related"
/// until something else is picked).
///
/// Creating or picking links the task, closes the sheet and leaves the user on
/// the task they came from. A task that is linked already stays in the list
/// and says so, but cannot be picked: its link is changed from the page's
/// "•••" menu.
class LinkTaskModal extends ConsumerStatefulWidget {
  const new({
    required this.currentTaskId,
    this.keyboardInset = 0,
    super.key,
  });

  /// The task that gets the link.
  final String currentTaskId;

  /// See [ModalUtils.maxModalHeight].
  final double keyboardInset;

  /// Shows the sheet and returns the task that was linked, or null if it was
  /// closed without one.
  static Future<Task?> show({
    required BuildContext context,
    required String currentTaskId,
  }) {
    return ModalUtils.showSinglePageModal<Task>(
      context: context,
      title: context.messages.linkedTasksAddTitle,
      padding: EdgeInsets.zero,
      builder: (sheetContext) => LinkTaskModal(
        currentTaskId: currentTaskId,
        keyboardInset: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
    );
  }

  @override
  ConsumerState<LinkTaskModal> createState() => _LinkTaskModalState();
}

class _LinkTaskModalState extends ConsumerState<LinkTaskModal> {
  DirectedRelation _relation = _commonRelations.first;

  /// A link has already been committed by this sheet.
  ///
  /// The sheet commits at most one: it pops on success, and the
  /// post-dismissal create path must not add a second edge (and a second
  /// confirmation) for a task the user has already moved on from. The picker
  /// makes creation exclusive so this cannot normally be reached; it is the
  /// backstop that keeps the invariant true regardless.
  bool _linkCommitted = false;

  /// The tasks this sheet created, as they were created, by id. More than one
  /// only when the link of an earlier one could not be written.
  final _createdTasks = <String, Task>{};

  Future<void> _selectTask(Task task) => _commitLink(
    task,
    _captureCommitDeps(),
    // Not [task], which a search may have read again since.
    createdTask: _createdTasks[task.id],
  );

  Future<void> _pickRelation() async {
    final choice = await showRelationshipSheet(
      context: context,
      selected: _relation,
    );
    if (choice is RelationChosen && mounted) {
      setState(() => _relation = choice.relation);
    }
  }

  /// Everything committing a link needs that lives on the widget tree.
  ///
  /// Captured before any await, because the sheet can be dismissed while the
  /// write is in flight — and a link the user asked for must still land, and
  /// still be undoable, when it does.
  _LinkCommitDeps _captureCommitDeps() => _LinkCommitDeps(
    relation: _relation,
    messenger: ScaffoldMessenger.of(context),
    repository: ref.read(journalRepositoryProvider),
    persistence: ref.read(persistenceLogicProvider),
    messages: context.messages,
  );

  /// Writes exactly one edge for [task] under [deps]' relation, confirms it,
  /// and pops if this sheet is still mounted.
  ///
  /// Every message goes through [deps] rather than `context`, so the whole
  /// path is valid after dismissal; `mounted` gates only the pop, which is
  /// the one step that genuinely needs a live route.
  Future<void> _commitLink(
    Task task,
    _LinkCommitDeps deps, {
    required Task? createdTask,
  }) async {
    final swap = deps.relation.inverse;
    final fromId = swap ? task.meta.id : widget.currentTaskId;
    final toId = swap ? widget.currentTaskId : task.meta.id;

    final created = await deps.persistence.createLink(
      fromId: fromId,
      toId: toId,
      linkType: deps.relation.type,
    );

    if (!created) {
      // Only a blocking link can fail the cycle guard. Reporting a cycle for
      // a "Related" or "Duplicate of" pick named a cause that cannot apply
      // and a remedy — choose a different task — that would not help.
      showLinkFailureMessage(
        messenger: deps.messenger,
        message: deps.relation.type == EntryLinkType.blocks
            ? deps.messages.linkBlocksCycleErrorMessage
            : deps.messages.linkCreateFailedMessage,
      );
      return;
    }

    _linkCommitted = true;
    await HapticFeedback.mediumImpact();

    showLinkCreatedFeedback(
      messages: deps.messages,
      title: createdTask != null
          ? deps.messages.linkedTasksCreated
          : deps.messages.linkedTasksLinked,
      messenger: deps.messenger,
      repository: deps.repository,
      relation: deps.relation,
      fromId: fromId,
      toId: toId,
      linkedTaskTitle: task.data.title,
      createdTask: createdTask,
    );
    if (!mounted) return;
    // "More…" may have been opened on top of this sheet meanwhile.
    final sheet = ModalRoute.of(context);
    Navigator.of(context)
      ..popUntil((route) => route == sheet)
      ..pop(task);
  }

  /// Creates the task the field names, ready to be linked.
  ///
  /// No `linkedId`: that would write a plain link the caller would then have
  /// to unpick whenever a typed relation was chosen. The relation is already
  /// selected below the field, so the task is created bare and [_selectTask] writes exactly one edge.
  /// `inheritContextFrom` still carries the anchor's project *and privacy*
  /// across, which `linkedId` would otherwise have been doing; without it the
  /// new task is missing from that project's lists and rollups, and a task
  /// created from inside a private task's picker persists as public.
  ///
  /// The category is likewise inherited from the task being linked from: a
  /// task created from inside another task belongs with it, and
  /// leaving it uncategorized would drop it out of every category-scoped
  /// view the parent appears in.
  Future<Task?> _createTask(String title) async {
    final entryState = ref.read(entryControllerProvider(widget.currentTaskId));
    // Read before the await. Persistence can outlive the sheet — dismissing
    // it mid-write disposes this state — and a post-gap `ref` read throws,
    // which would strand a task that had already been written.
    final agentService = ref.read(taskAgentServiceProvider);
    final domainLogger = ref.read(domainLoggerProvider);
    final deps = _captureCommitDeps();

    final created = await ref
        .read(taskCreatorProvider)
        .createTask(
          title: title,
          categoryId: entryState.value?.entry?.meta.categoryId,
          inheritContextFrom: widget.currentTaskId,
        );
    if (created == null) return null;

    // A task created here gets its category's agent like any other. The `With`
    // variant takes the pre-captured service rather than a WidgetRef.
    unawaited(
      autoAssignCategoryAgentWith(
        agentService,
        created,
        domainLogger: domainLogger,
      ),
    );

    if (mounted) {
      _createdTasks[created.id] = created;
      return created;
    }

    // Dismissed while the write was in flight. The task exists and the user
    // asked for it to be linked; returning null here would leave it created,
    // unlinked and unannounced — visible only as a stray row in the task
    // list. Commit the link on the captured dependencies instead, so the
    // confirmation and its Undo still arrive.
    //
    // Unless this sheet already linked something: then the dismissal was the
    // pop that followed that link, not an abandonment, and a second edge here
    // would be one the user never asked for.
    if (_linkCommitted) return null;
    await _commitLink(created, deps, createdTask: created);
    return null;
  }

  /// Every task that is linked already, with what its row says instead of its
  /// category. Null while the links are not known.
  Map<String, String>? _linkedLabels(BuildContext context) {
    final groups = ref
        .watch(taskLinkGroupsControllerProvider(widget.currentTaskId))
        .value;
    if (groups == null) return null;
    return {
      for (final entry in [...groups.flat, ...groups.typed])
        entry.task.meta.id: context.messages.linkedTasksAlreadyLinked(
          directedRelationLabel(context, relationOfTaskLink(entry)),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final height = math
        .min(
          // The sheet's title bar is on top of this.
          ModalUtils.maxModalHeight(
                context,
                keyboardInset: widget.keyboardInset,
              ) -
              context.designTokens.spacing.step10,
          640,
        )
        .toDouble();

    return TaskSearchPickerBody(
      nameFirst: true,
      height: math.max(0, height),
      excludeIds: {widget.currentTaskId},
      linkedLabels: _linkedLabels(context),
      onTaskSelected: _selectTask,
      onCreateTask: _createTask,
      belowSearch: _RelationChips(
        selected: _relation,
        onSelected: (relation) => setState(() => _relation = relation),
        onMore: _pickRelation,
      ),
    );
  }
}

/// The common relations, and "More…" for the others — which reads as the one
/// picked there, once one is.
class _RelationChips extends StatelessWidget {
  const new({
    required this.selected,
    required this.onSelected,
    required this.onMore,
  });

  final DirectedRelation selected;
  final ValueChanged<DirectedRelation> onSelected;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final isOther = !_commonRelations.contains(selected);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.step5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.messages.linkedTasksRelationQuestion,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
          Wrap(
            spacing: spacing.step3,
            children: [
              for (final relation in _commonRelations)
                DesignSystemChip(
                  key: ValueKey('relation-chip-${relation.id}'),
                  label: directedRelationLabel(context, relation),
                  size: DesignSystemChipSize.pillTouch,
                  outlined: true,
                  selected: relation == selected,
                  onPressed: () => onSelected(relation),
                ),
              DesignSystemChip(
                key: const ValueKey('relation-chip-more'),
                label: isOther
                    ? directedRelationLabel(context, selected)
                    : context.messages.linkedTasksMoreRelations,
                size: DesignSystemChipSize.pillTouch,
                outlined: true,
                selected: isOther,
                onPressed: onMore,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The tree-bound dependencies of a link commit, captured before any await.
///
/// Exists so [_LinkTaskModalState._commitLink] can run to completion after the
/// sheet that started it is gone: a create can outlive its picker, and a link
/// the user asked for should not be lost to the dismissal that raced it.
class _LinkCommitDeps {
  const new({
    required this.relation,
    required this.messenger,
    required this.repository,
    required this.persistence,
    required this.messages,
  });

  final DirectedRelation relation;
  final ScaffoldMessengerState messenger;
  final JournalRepository repository;
  final PersistenceLogic persistence;
  final AppLocalizations messages;
}
