import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/service/project_recommendation_service.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/ui/localized_change_summary.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_inline_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_card_band.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_step_row.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_steps_model.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_steps_summary.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_proposal_row.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// The action bands inside the project AI card: the newest run's
/// **recommended next steps** and the agent's **proposed changes**, each under
/// its own heading because they ask different questions — advice the user
/// may turn into a task, versus a mutation the user authorises.
///
/// Adding a task leaves the step's row in place with a tag, so the task it
/// created stays linked from where it was decided. **Dismissing takes the step
/// off the list at once** — dismissed is dismissed — and the step lives on only
/// in the band's history, which is where the dismissal can be undone. Nothing
/// on the page is invalidated by hand: the service notifies the agent's update
/// stream, the snapshot provider re-reads, and the rows follow. Once no step is
/// open the band collapses to a one-line summary over the same history.
class ProjectRecommendationsPanel extends ConsumerStatefulWidget {
  const ProjectRecommendationsPanel({
    required this.projectId,
    this.enabled = true,
    this.onOpenTask,
    this.onTaskCreated,
    this.currentStatus,
    super.key,
  });

  /// How long an added step keeps its Undo before the creation is final.
  static const Duration undoWindow = Duration(seconds: 8);

  /// Steps a phone shows before "Show N more".
  static const int phoneStepCap = 3;

  final String projectId;

  /// `false` disables every control while the page runs a mutation of its
  /// own; the bands stay mounted so no decision state is lost.
  final bool enabled;

  /// Called with the task id when the "Added → title" link is tapped; the
  /// page brings that task into view in the list below.
  final ValueChanged<String>? onOpenTask;

  /// Called with the task id right after a step created it, so the page can
  /// mark the new row in the list without moving the band.
  final ValueChanged<String>? onTaskCreated;

  /// The project's status as it stands, so a proposed status change reads
  /// as before → after.
  final ProjectStatus? currentStatus;

  @override
  ConsumerState<ProjectRecommendationsPanel> createState() =>
      _ProjectRecommendationsPanelState();
}

class _ProjectRecommendationsPanelState
    extends ConsumerState<ProjectRecommendationsPanel> {
  /// Read once in [initState]: the failures it reports land after an await,
  /// when this state may already be unmounted.
  late final DomainLogger _logger;

  final _busySteps = <String>{};

  /// Steps whose last attempt failed: whether a retry can help, and the
  /// message to show when it cannot (the step was consumed and a task may
  /// need cleaning up).
  final _failures = <String, ({bool retryable, String? message})>{};

  /// Outcomes the user just produced, applied until the snapshot catches up
  /// so a decided step never flickers back through "pending".
  final _optimistic = <String, ProjectNextStepOutcome>{};
  final _undoDeadlines = <String, DateTime>{};
  final _undoTimers = <String, Timer>{};

  /// Task ids created this session, so "Open task" works before the snapshot
  /// carries the id.
  final _createdTasks = <String, String>{};

  /// Whether the history of already-decided steps is disclosed under the open
  /// rows. Independent of [_historyOpen], which belongs to the collapsed
  /// summary.
  bool _openHistoryDisclosed = false;

  final _busyProposals = <String>{};

  /// Proposals decided this session, kept visible with their tag after the
  /// pending read stops returning their change set.
  final _decidedProposals = <String, (ChangeSetEntity, int)>{};

  /// The project's status as it stood when each of [_decidedProposals] was
  /// decided. Applying a status change rebuilds the page with the new
  /// status, so a decided row reads its "before" from here — otherwise
  /// "Active → Monitoring" would read "Monitoring → Monitoring" while its
  /// Undo is still on offer.
  final _decidedFromStatus = <String, ProjectStatus?>{};

  bool _showAllSteps = false;

  /// The order each proposal was first seen in, which breaks priority ties.
  /// It outlives a proposal's set leaving the pending read, so a decided row
  /// keeps its slot (and its Undo in view) rather than dropping to the end.
  final _proposalSeen = <String, int>{};

  /// Whether Needs your OK leads; see the band order in [build].
  bool? _okFirst;
  bool _bulkBusy = false;
  bool _historyOpen = false;

  /// The run the collapse decision below was made for, and the decision.
  bool _collapseDecided = false;
  DateTime? _collapseRun;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _logger = ref.read(domainLoggerProvider);
  }

  @override
  void dispose() {
    for (final timer in _undoTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  DateTime get _now => ref.read(projectDetailNowProvider)();

  // ---------------------------------------------------------------- steps --

  /// The step's durable outcome, with the decision the user just made laid
  /// over it until the snapshot carries that decision itself.
  ProjectNextStepOutcome _outcome(ProjectRecommendationEntity step) {
    final durable = projectNextStepOutcome(step);
    final optimistic = _optimistic[step.id];
    if (optimistic == null) return durable;
    if (optimistic == durable) {
      // The snapshot caught up; the overlay has done its job.
      _optimistic.remove(step.id);
      return durable;
    }
    return optimistic;
  }

  /// A dismissed step is off the list the moment it is dismissed; it is
  /// reachable — and undoable — only through the history.
  bool _isDismissed(ProjectRecommendationEntity step) =>
      _outcome(step) == ProjectNextStepOutcome.dismissed;

  ProjectNextStepRowState _rowState(ProjectRecommendationEntity step) {
    if (_busySteps.contains(step.id)) return ProjectNextStepRowState.busy;
    if (_failures.containsKey(step.id)) return ProjectNextStepRowState.failed;
    return switch (_outcome(step)) {
      ProjectNextStepOutcome.pending => ProjectNextStepRowState.pending,
      ProjectNextStepOutcome.added => ProjectNextStepRowState.added,
      // A dismissed step never reaches a row, and a superseded one reads as
      // decided, like the model says.
      ProjectNextStepOutcome.done ||
      ProjectNextStepOutcome.dismissed => ProjectNextStepRowState.done,
    };
  }

  bool _canUndo(ProjectRecommendationEntity step, ProjectNextStepRowState s) {
    if (!widget.enabled) return false;
    return switch (s) {
      ProjectNextStepRowState.done => true,
      ProjectNextStepRowState.added =>
        _undoDeadlines[step.id]?.isAfter(_now) ?? false,
      ProjectNextStepRowState.pending ||
      ProjectNextStepRowState.busy ||
      ProjectNextStepRowState.failed => false,
    };
  }

  /// Undo windows opened while a bulk action held every control inert;
  /// each starts over when the sweep ends, so a slow sweep never spends a
  /// row's whole window while its Undo could not be pressed.
  final _armedDuringBulk = <String>{};

  void _armUndo(String stepId) {
    if (_bulkBusy) _armedDuringBulk.add(stepId);
    _undoTimers.remove(stepId)?.cancel();
    _undoDeadlines[stepId] = _now.add(ProjectRecommendationsPanel.undoWindow);
    _undoTimers[stepId] = Timer(ProjectRecommendationsPanel.undoWindow, () {
      _undoTimers.remove(stepId);
      if (!mounted) return;
      setState(() => _undoDeadlines.remove(stepId));
    });
  }

  Future<void> _addTask(ProjectRecommendationEntity step) async {
    if (_busySteps.contains(step.id)) return;
    setState(() {
      _busySteps.add(step.id);
      _failures.remove(step.id);
    });
    try {
      final result = await ref
          .read(projectRecommendationServiceProvider)
          .createTask(step.id);
      if (!mounted) return;
      if (result.success) {
        final taskId = result.mutatedEntityId;
        _optimistic[step.id] = taskId == null
            ? ProjectNextStepOutcome.done
            : ProjectNextStepOutcome.added;
        if (taskId != null) {
          _createdTasks[step.id] = taskId;
          widget.onTaskCreated?.call(taskId);
        }
        _armUndo(step.id);
        if (result.errorMessage case final warning?) {
          context.showToast(
            tone: DesignSystemToastTone.warning,
            title: context.messages.changeSetItemConfirmedWithWarning(warning),
          );
        }
      } else {
        // A consumed claim (task created, link and rollback both failed)
        // cannot be retried: every retry would report "no longer active".
        _failures[step.id] = (
          retryable: !result.nonRetryable,
          message: result.nonRetryable ? result.errorMessage : null,
        );
      }
    } catch (error, stackTrace) {
      _log(
        'Failed to create a task from a project suggestion',
        error,
        stackTrace,
      );
      if (!mounted) return;
      _failures[step.id] = (retryable: true, message: null);
    } finally {
      if (mounted) setState(() => _busySteps.remove(step.id));
    }
  }

  Future<void> _dismiss(ProjectRecommendationEntity step) async {
    await _transition(
      step,
      () => ref
          .read(projectRecommendationServiceProvider)
          .dismissRecommendation(step.id),
      settled: ProjectNextStepOutcome.dismissed,
    );
  }

  Future<void> _undo(ProjectRecommendationEntity step) async {
    await _transition(
      step,
      () => ref
          .read(projectRecommendationServiceProvider)
          .restoreRecommendation(step.id),
      settled: ProjectNextStepOutcome.pending,
      // Only a successful restore forfeits the undo window and the task
      // link; a refused undo leaves the row exactly as it was.
      onSuccess: () {
        _undoTimers.remove(step.id)?.cancel();
        _undoDeadlines.remove(step.id);
        _createdTasks.remove(step.id);
      },
    );
  }

  Future<void> _transition(
    ProjectRecommendationEntity step,
    Future<bool> Function() run, {
    required ProjectNextStepOutcome settled,
    VoidCallback? onSuccess,
  }) async {
    if (_busySteps.contains(step.id)) return;
    setState(() {
      _busySteps.add(step.id);
      _failures.remove(step.id);
    });
    var succeeded = false;
    try {
      succeeded = await run();
    } catch (error, stackTrace) {
      _log('Failed to update a project suggestion', error, stackTrace);
    }
    if (!mounted) return;
    setState(() {
      _busySteps.remove(step.id);
      if (succeeded) {
        _optimistic[step.id] = settled;
        onSuccess?.call();
      }
    });
    if (!succeeded) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.projectRecommendationUpdateError,
      );
    }
  }

  /// Runs [actions] one after another, with every other control held
  /// inert until the last has settled.
  Future<void> _runBulk(List<Future<void> Function()> actions) async {
    if (_bulkBusy) return;
    setState(() => _bulkBusy = true);
    try {
      for (final action in actions) {
        if (!mounted) return;
        await action();
      }
    } finally {
      if (mounted) {
        setState(() => _bulkBusy = false);
        _armedDuringBulk.forEach(_armUndo);
      }
      _armedDuringBulk.clear();
    }
  }

  // ------------------------------------------------------------ proposals --

  String _proposalKey(ChangeSetEntity set, int index) => '${set.id}:$index';

  Future<void> _decideProposal(
    ChangeSetEntity set,
    int index, {
    required bool confirm,
  }) async {
    final key = _proposalKey(set, index);
    if (_busyProposals.contains(key)) return;
    // Read before the decision lands, while it is still the "before".
    final fromStatus = widget.currentStatus;
    setState(() => _busyProposals.add(key));
    var succeeded = false;
    // Whether the decision changed the project. A confirmed status change
    // that found the project already moved on writes nothing and reports no
    // entity, and must not read as "before → after" afterwards.
    var wrote = true;
    try {
      final service = ref.read(projectProposalServiceProvider);
      if (confirm) {
        final result = await service.confirm(set, index);
        succeeded = result.success;
        wrote = result.mutatedEntityId != null;
      } else {
        succeeded = await service.reject(set, index);
      }
    } catch (error, stackTrace) {
      _log('Failed to apply a project proposal', error, stackTrace);
    }
    if (!mounted) return;
    setState(() {
      _busyProposals.remove(key);
      if (succeeded) {
        final items = [...set.items];
        items[index] = items[index].copyWith(
          status: confirm
              ? ChangeItemStatus.confirmed
              : ChangeItemStatus.rejected,
        );
        _decidedProposals[key] = (set.copyWith(items: items), index);
        // Without a write there is no "before" to show: the row reads its
        // sentence instead of a transition the project never made.
        _decidedFromStatus[key] = wrote ? fromStatus : null;
        _armUndo(key);
      }
    });
    // Only the proposal read moves; the agent's update stream is left alone
    // so the report, health and footer never reload for a row decision.
    ref.invalidate(projectPendingChangeSetsProvider(widget.projectId));
    if (!succeeded) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.projectRecommendationUpdateError,
      );
    }
  }

  /// A decided proposal offers Undo for the same window as an added step,
  /// and only while the service can still put its effect back.
  bool _canUndoProposal(ChangeSetEntity set, int index) {
    if (!widget.enabled) return false;
    final key = _proposalKey(set, index);
    if (!(_undoDeadlines[key]?.isAfter(_now) ?? false)) return false;
    return ref.read(projectProposalServiceProvider).canUndo(set, index);
  }

  Future<void> _undoProposal(ChangeSetEntity set, int index) async {
    final key = _proposalKey(set, index);
    if (_busyProposals.contains(key)) return;
    setState(() => _busyProposals.add(key));
    var succeeded = false;
    try {
      succeeded = await ref
          .read(projectProposalServiceProvider)
          .undo(set, index);
    } catch (error, stackTrace) {
      _log('Failed to undo a project proposal', error, stackTrace);
    }
    if (!mounted) return;
    setState(() {
      _busyProposals.remove(key);
      if (succeeded) {
        _decidedProposals.remove(key);
        _decidedFromStatus.remove(key);
        _undoTimers.remove(key)?.cancel();
        _undoDeadlines.remove(key);
      }
    });
    ref.invalidate(projectPendingChangeSetsProvider(widget.projectId));
    if (!succeeded) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.projectRecommendationUpdateError,
      );
    }
  }

  void _log(String message, Object error, StackTrace stackTrace) {
    _logger.error(
      LogDomain.tasks,
      error,
      stackTrace: stackTrace,
      subDomain: 'ProjectRecommendationsPanel',
      message: message,
    );
  }

  // ----------------------------------------------------------------- build --

  @override
  Widget build(BuildContext context) {
    final snapshot = ref
        .watch(projectNextStepsProvider(widget.projectId))
        .value;
    final sets =
        ref.watch(projectPendingChangeSetsProvider(widget.projectId)).value ??
        const <AgentDomainEntity>[];
    final proposals = _proposalRows(sets);
    if (snapshot == null && proposals.isEmpty) return const SizedBox.shrink();
    // A task the agent wants to create is one more thing to do next, so it
    // joins the steps; only a change to the project itself asks for an OK.
    final taskProposals = proposals
        .where((row) => ProjectProposalRow.proposesTask(row.$1.items[row.$2]))
        .toList();
    final changeProposals = proposals
        .where((row) => !ProjectProposalRow.proposesTask(row.$1.items[row.$2]))
        .toList();
    // Open means still to decide: one already being decided is out of the
    // count and out of a bulk sweep, as a busy step is.
    final openTaskProposals = taskProposals
        .where(
          (row) =>
              row.$1.items[row.$2].status == ChangeItemStatus.pending &&
              !_busyProposals.contains(_proposalKey(row.$1, row.$2)),
        )
        .toList();

    final messages = context.messages;
    final now = ref.watch(projectDetailNowProvider)();
    // Counted from the rows' effective state, so a step added or dismissed a
    // moment ago leaves the count and the bulk rail before the snapshot
    // catches up.
    final openSteps = snapshot == null
        ? const <ProjectRecommendationEntity>[]
        : snapshot.steps
              .where(
                (step) =>
                    !_isDismissed(step) &&
                    _rowState(step) == ProjectNextStepRowState.pending,
              )
              .toList();

    // Compact or wide is the band's own width, not the window's: a narrow
    // pane on a desktop lays out like a phone.
    return LayoutBuilder(
      builder: (context, constraints) {
        // The rows' own width: the band's content, capped at the measure.
        final content = math.min(
          constraints.maxWidth - 2 * context.designTokens.spacing.cardPadding,
          kProseMeasureWidth,
        );
        final phone = content < ProjectNextStepRow.wideBreakpoint;
        final bulk = openSteps.length + openTaskProposals.length > 1
            ? _bulkActions(openSteps, _rankProposals(openTaskProposals))
            : null;
        // Beside the count they act on on a wide card; on a phone, where the
        // header has no room for them, under the list beside "Show N more", so
        // they never sit between the heading and its first row.
        final footer = phone ? bulk : null;
        final upNext = snapshot != null || taskProposals.isNotEmpty
            ? ProjectCardBand(
                // Keyed, like its sibling: when Needs your OK appears above
                // it, this band keeps its element and its rows their focus.
                key: const ValueKey('project-band-up-next'),
                icon: LottiIcons.tip,
                title: messages.projectRecommendationsTitle,
                count: openSteps.length + openTaskProposals.length,
                actions: phone ? null : bulk,
                child: snapshot == null
                    // A column like the one an empty or decided run builds
                    // around the same keyed list, so a run arriving leaves
                    // the proposal rows mounted.
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _cappedList(
                            _rankedTaskRows(taskProposals),
                            compact: phone,
                            footer: footer,
                          ),
                        ],
                      )
                    : _stepsBody(
                        context,
                        snapshot,
                        now,
                        extraRows: _rankedTaskRows(taskProposals),
                        footer: footer,
                        compact: phone,
                      ),
              )
            : null;
        final pendingChanges = changeProposals
            .where(
              (row) => row.$1.items[row.$2].status == ChangeItemStatus.pending,
            )
            .length;
        final needsOk = changeProposals.isNotEmpty
            ? ProjectCardBand(
                key: const ValueKey('project-band-needs-ok'),
                icon: LottiIcons.factCheck,
                title: messages.projectNeedsYourOkTitle,
                count: pendingChanges,
                child: ProjectCardRowList(
                  children: _proposalRowWidgets(changeProposals),
                ),
              )
            : null;

        // The order is settled when a change first appears and kept while it is
        // on screen, so deciding it never moves the row out from under the tap.
        if (changeProposals.isEmpty) {
          _okFirst = null;
        } else {
          _okFirst ??= pendingChanges > 0;
        }

        // The bands span the card so their hairlines meet its edges; each band
        // caps only its own content at the reading measure. A change waiting for
        // an OK holds the agent up, so it comes first while it waits; advice can
        // wait below it.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: (_okFirst ?? false)
              ? [?needsOk, ?upNext]
              : [?upNext, ?needsOk],
        );
      },
    );
  }

  /// On a phone the swipe is the quick way to decide, and nothing else on
  /// screen says it is there: said before the rows it applies to.
  List<Widget> _swipeHintLines() {
    final tokens = context.designTokens;
    return [
      Text(
        context.messages.projectNextStepsSwipeHint,
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.aiCard.metaText,
        ),
      ),
      SizedBox(height: tokens.spacing.step2),
    ];
  }

  /// "Show N more", directly under the list it extends.
  Widget _showMore(int hidden) {
    final messages = context.messages;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DesignSystemInlineAction(
        // Inert with the rest of the panel while the page mutates.
        onTap: widget.enabled && !_bulkBusy
            ? () => setState(() => _showAllSteps = true)
            : null,
        semanticsLabel: messages.projectNextStepsShowMore(hidden),
        label: messages.projectNextStepsShowMore(hidden),
        ink: context.designTokens.colors.aiCard.metaText,
        leadingIcon: LottiIcons.chevronDown,
      ),
    );
  }

  /// Up next's rows under the compact cap, Show more, swipe hint and the
  /// phone's bulk line — the same list whether it holds steps, proposed tasks
  /// or both.
  Widget _cappedList(
    List<_RankedRow> rows, {
    required bool compact,
    Widget? footer,
  }) {
    final visible = visibleProjectNextSteps(
      rows,
      cap: compact ? ProjectRecommendationsPanel.phoneStepCap : rows.length,
      showAll: _showAllSteps,
    );
    final hidden = rows.length - visible.length;
    return Column(
      // Keyed, so its parent column matches it whichever siblings come and go.
      key: const ValueKey('project-up-next-list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_showsSwipeHint(compact, visible.map((r) => r.open)))
          ..._swipeHintLines(),
        // Keyed: the hint before it and the lines after it come and go.
        ProjectCardRowList(
          key: const ValueKey('project-up-next-rows'),
          children: [for (final r in visible) r.row],
        ),
        if (hidden > 0) _showMore(hidden),
        // A phone's bulk actions on a line of their own.
        if (footer != null)
          Align(alignment: AlignmentDirectional.centerStart, child: footer),
      ],
    );
  }

  /// Whether a compact list says it swipes: only while a row it shows can
  /// still be swiped, so a hidden open row never earns the hint for decided
  /// ones above it.
  /// While a bulk action runs every row is inert, so it does not say so then.
  bool _showsSwipeHint(bool compact, Iterable<bool> visibleOpen) =>
      compact &&
      widget.enabled &&
      !_bulkBusy &&
      visibleOpen.any((open) => open);

  TaskPriority _proposalPriority((ChangeSetEntity, int) row) =>
      parseTaskPriority(row.$1.items[row.$2].args['priority']) ??
      TaskPriority.p2Medium;

  /// [rows] most urgent first, ties in the order they were first seen — the
  /// order Up next shows them in, and the order a bulk action takes them.
  List<(ChangeSetEntity, int)> _rankProposals(
    List<(ChangeSetEntity, int)> rows,
  ) {
    int seen((ChangeSetEntity, int) row) =>
        _proposalSeen[_proposalKey(row.$1, row.$2)] ?? 0;
    return [...rows]..sort((a, b) {
      final byPriority =
          _proposalPriority(a).index - _proposalPriority(b).index;
      return byPriority != 0 ? byPriority : seen(a) - seen(b);
    });
  }

  /// The proposed tasks as Up next rows, in their ranked order. A row is
  /// open — and swipes — while it is pending and not being decided.
  List<_RankedRow> _rankedTaskRows(List<(ChangeSetEntity, int)> rows) {
    final ranked = _rankProposals(rows);
    final widgets = _proposalRowWidgets(ranked);
    return [
      for (final (i, (set, index)) in ranked.indexed)
        (
          priority: _proposalPriority((set, index)),
          row: widgets[i],
          open:
              set.items[index].status == ChangeItemStatus.pending &&
              !_busyProposals.contains(_proposalKey(set, index)),
        ),
    ];
  }

  List<Widget> _proposalRowWidgets(List<(ChangeSetEntity, int)> rows) {
    String? labelOf(ProjectStatus? status) => status == null
        ? null
        : localizedProjectStatus(
            context.messages,
            canonicalProjectStatusOf(status),
          );
    final currentLabel = labelOf(widget.currentStatus);
    return [
      for (final (set, index) in rows)
        ProjectProposalRow(
          key: ValueKey('proposal-${_proposalKey(set, index)}'),
          changeSet: set,
          itemIndex: index,
          busy: _busyProposals.contains(_proposalKey(set, index)),
          enabled: widget.enabled && !_bulkBusy,
          onConfirm: () => _decideProposal(set, index, confirm: true),
          onReject: () => _decideProposal(set, index, confirm: false),
          canUndo: _canUndoProposal(set, index),
          onUndo: () => _undoProposal(set, index),
          // A decided row keeps the status it was decided against.
          currentStatusLabel:
              _decidedFromStatus.containsKey(_proposalKey(set, index))
              ? labelOf(_decidedFromStatus[_proposalKey(set, index)])
              : currentLabel,
        ),
    ];
  }

  /// Dismiss all and Add all as tasks, for the band's header: every open
  /// step, then every task the agent proposed, in the order they are listed.
  ///
  /// The tap authorizes the rows as they were shown when it was made: each
  /// is decided in turn even if, meanwhile, another device decided and undid
  /// the same proposal. A row the user wants to keep out is one they dismiss
  /// first, not one they race.
  Widget _bulkActions(
    List<ProjectRecommendationEntity> pending,
    List<(ChangeSetEntity, int)> proposedTasks,
  ) {
    List<Future<void> Function()> all({required bool add}) => [
      for (final step in pending) () => add ? _addTask(step) : _dismiss(step),
      for (final (set, index) in proposedTasks)
        () => _decideProposal(set, index, confirm: add),
    ];
    final messages = context.messages;
    final tokens = context.designTokens;
    final active = widget.enabled && !_bulkBusy;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step2,
      children: [
        // Affirmative first, as on every row.
        // Quiet, like its sibling: a sweep over advice must not out-shout
        // the one decision that changes the project.
        IntrinsicWidth(
          child: DesignSystemInlineAction(
            onTap: active ? () => unawaited(_runBulk(all(add: true))) : null,
            semanticsLabel: messages.projectNextStepsAddAll,
            label: messages.projectNextStepsAddAll,
            ink: tokens.colors.aiCard.bodyText,
            leadingIcon: LottiIcons.add,
          ),
        ),
        IntrinsicWidth(
          child: DesignSystemInlineAction(
            onTap: active ? () => unawaited(_runBulk(all(add: false))) : null,
            semanticsLabel: messages.projectNextStepsDismissAll,
            label: messages.projectNextStepsDismissAll,
            ink: tokens.colors.aiCard.metaText,
            leadingIcon: LottiIcons.close,
          ),
        ),
      ],
    );
  }

  /// Every proposal row to show: the live sets' open items in order, plus
  /// rows decided this session — whether their set still comes back from the
  /// pending read or not. Items decided in an earlier session stay out.
  List<(ChangeSetEntity, int)> _proposalRows(List<AgentDomainEntity> sets) {
    final rows = <(ChangeSetEntity, int)>[];
    final seen = <String>{};
    for (final set in sets.whereType<ChangeSetEntity>()) {
      for (final (index, item) in set.items.indexed) {
        if (item.toolName == ProjectAgentToolNames.recommendNextSteps) continue;
        final key = _proposalKey(set, index);
        final decided = _decidedProposals[key];
        if (decided != null) {
          seen.add(key);
          rows.add(decided);
          continue;
        }
        // A sibling decided in an earlier session is history, not a row.
        if (item.status != ChangeItemStatus.pending) continue;
        seen.add(key);
        _proposalSeen.putIfAbsent(key, () => _proposalSeen.length);
        rows.add((set, index));
      }
    }
    for (final entry in _decidedProposals.entries) {
      if (!seen.contains(entry.key)) rows.add(entry.value);
    }
    return rows;
  }

  Widget _stepsBody(
    BuildContext context,
    ProjectNextStepsSnapshot snapshot,
    DateTime now, {
    List<_RankedRow> extraRows = const [],
    Widget? footer,
    bool compact = false,
  }) {
    // Proposed tasks close the list; under a run summary they keep a list of
    // their own, capped and hinted like the steps'. Without them nothing here
    // is open, so there is no bulk line to carry either.
    Widget withExtraRows(Widget head) => extraRows.isEmpty
        ? head
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              head,
              SizedBox(height: context.designTokens.spacing.step3),
              _cappedList(extraRows, compact: compact, footer: footer),
            ],
          );

    final tokens = context.designTokens;
    final messages = context.messages;
    final steps = snapshot.steps;
    final tally = ProjectNextStepsTally.of(steps, outcomeOf: _outcome);

    if (!_collapseDecided || _collapseRun != snapshot.runCreatedAt) {
      // A new run starts folded; the first one to arrive keeps whatever the
      // reader already opened over the proposals shown before it.
      if (_collapseDecided) {
        _showAllSteps = false;
        _historyOpen = false;
        _openHistoryDisclosed = false;
      }
      _collapseDecided = true;
      _collapseRun = snapshot.runCreatedAt;
      _collapsed = tally.allDecided;
    }
    // Restoring a step from the history reopens the run. The latch above is
    // only re-evaluated when the run changes, so without this an Undo on a
    // run that was already decided when the page opened would leave the
    // summary standing and the restored step reading as passive history with
    // no Add task or Dismiss until the user left and came back.
    if (_collapsed && tally.pending > 0) _collapsed = false;

    if (steps.isEmpty) {
      return withExtraRows(
        ProjectNextStepsEmpty(runCreatedAt: snapshot.runCreatedAt, now: now),
      );
    }

    // A dismissal removes its step from the band at once, so the list the user
    // reads is the run minus everything they threw away.
    final listed = steps.where((step) => !_isDismissed(step)).toList();
    final decided = steps
        .where((step) => _outcome(step) != ProjectNextStepOutcome.pending)
        .toList();

    if (_collapsed || listed.isEmpty) {
      return withExtraRows(
        ProjectNextStepsSummary(
          steps: steps,
          runCreatedAt: snapshot.runCreatedAt,
          now: now,
          historyOpen: _historyOpen,
          // Inert with every other control while the page or a sweep runs.
          onToggleHistory: widget.enabled && !_bulkBusy
              ? () => setState(() => _historyOpen = !_historyOpen)
              : null,
          onUndo: widget.enabled && !_bulkBusy
              ? (step) => unawaited(_undo(step))
              : null,
          busyStepIds: _busySteps,
          outcomeOf: _outcome,
        ),
      );
    }

    // One cap over the whole list, proposed tasks included, so "Show N
    // more" only ever appends to what the reader has already seen.
    // A proposed task stands among the steps by its priority — ahead of the
    // first step it outranks — so an urgent proposal is never the one a phone
    // hides behind "Show N more". The steps themselves keep the agent's order:
    // the agent ranks them, by more than priority, when it writes the run.
    final rows = <_RankedRow>[];
    final extras = [...extraRows];
    for (final step in listed) {
      final priority =
          parseTaskPriority(step.priority) ?? TaskPriority.p2Medium;
      while (extras.isNotEmpty &&
          extras.first.priority.index < priority.index) {
        rows.add(extras.removeAt(0));
      }
      rows.add((
        priority: priority,
        open: _rowState(step) == ProjectNextStepRowState.pending,
        row: Builder(
          key: ValueKey('step-${step.id}'),
          builder: (context) {
            final state = _rowState(step);
            final taskId = step.createdTaskId ?? _createdTasks[step.id];
            final openTask = widget.onOpenTask;
            final failure = _failures[step.id];
            return ProjectNextStepRow(
              step: step,
              state: state,
              enabled: widget.enabled && !_bulkBusy,
              canUndo: _canUndo(step, state),
              failureMessage: failure?.message,
              onAddTask: failure?.retryable == false
                  ? null
                  : () => unawaited(_addTask(step)),
              onDismiss: () => unawaited(_dismiss(step)),
              onUndo: () => unawaited(_undo(step)),
              onOpenTask: taskId == null || openTask == null
                  ? null
                  : () => openTask(taskId),
            );
          },
        ),
      ));
    }
    rows.addAll(extras);

    // The one keyed list every path builds, so steps and proposed tasks keep
    // their rows as a run arrives, empties or fills.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _cappedList(rows, compact: compact, footer: footer),
        // With steps still open the band has no summary line to hang the
        // history off, so it carries its own disclosure — the only route back
        // to a dismissal.
        if (decided.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: DesignSystemInlineAction(
                // Inert with every other control while the page or a sweep
                // runs.
                onTap: widget.enabled && !_bulkBusy
                    ? () => setState(
                        () => _openHistoryDisclosed = !_openHistoryDisclosed,
                      )
                    : null,
                semanticsLabel: _openHistoryDisclosed
                    ? messages.projectNextStepsHideHistory
                    : messages.projectNextStepsShowHistory,
                label: _openHistoryDisclosed
                    ? messages.projectNextStepsHideHistory
                    : messages.projectNextStepsShowHistory,
                ink: tokens.colors.aiCard.metaText,
                leadingIcon: _openHistoryDisclosed
                    ? LottiIcons.chevronUp
                    : LottiIcons.chevronDown,
              ),
            ),
          ),
          if (_openHistoryDisclosed)
            ProjectNextStepsHistory(
              steps: decided,
              onUndo: widget.enabled && !_bulkBusy
                  ? (step) => unawaited(_undo(step))
                  : null,
              busyStepIds: _busySteps,
              outcomeOf: _outcome,
            ),
        ],
      ],
    );
  }
}

/// A row in Up next — a step or a proposed task: its priority, the row, and
/// whether it is still open (and so can be swiped).
typedef _RankedRow = ({TaskPriority priority, Widget row, bool open});
