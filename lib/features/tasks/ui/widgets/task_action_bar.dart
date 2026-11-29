import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_timer_pill.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/features/tasks/ui/widgets/task_action_bar_buttons.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/widgets/misc/timer_navigation.dart';
import 'package:material_ui/material_ui.dart';

/// Sticky action bar pinned to the bottom of the task details page.
///
/// Replaces the floating action button with an edge-to-edge glass strip
/// (top hairline + backdrop blur + soft top→bottom gradient) that
/// surfaces the most-frequent task actions:
///
/// * a primary "Track time" pill. Idle: tap starts a new timer. While a
///   timer is running on this task: tapping the pill body navigates to
///   the running timer entry (mirrors the sidebar timer card); only the
///   inset stop circle stops the timer.
/// * round affordances (add checklist, import image, record audio) and the
///   labeled "Add" trigger, which opens the create-entry sheet for the long
///   tail (linked task / event / paste image / capture screenshot — the
///   latter desktop-only inside that sheet)
/// * while a take for this task runs, its recording row
///   ([ActionBarRecording]): the live dot, the level, the running time,
///   pause, and a round Stop — the mic, moved out of the actions; beside
///   them when the bar has the room, under them when not
///
/// The capture actions use a [Wrap] with width-based priority drop: on
/// narrow viewports the lower-priority trailing icons (image, then
/// checklist) are hidden once the inner width falls below
/// [minWidthForImageButton] / [minWidthForChecklistButton] instead of
/// overflowing the right edge. Agent conversations are accessed from the
/// task header and agent summary card. Large accessibility text can wrap the
/// remaining lead actions onto another line without clipping their hit targets.
class TaskActionBar extends ConsumerStatefulWidget {
  const TaskActionBar({
    required this.task,
    this.topSlot,
    this.bottomSlot,
    super.key,
  });

  final Task task;

  /// Optional activity area above the action row — the AI running bars. It
  /// collapses to nothing while idle.
  final Widget? topSlot;

  /// Optional line under the action row — what the bars above stand for.
  /// It collapses to nothing while idle.
  final Widget? bottomSlot;

  /// Stable test key for the Track time pill body — the outer tap zone.
  /// Idle: tapping starts a timer. Tracking-this-task: tapping
  /// navigates to the running timer entry.
  @visibleForTesting
  static const Key trackTimeKey = ValueKey('task-action-bar-track-time');

  /// Key for the inset stop button that appears inside the pill while
  /// tracking. Tapping it stops the timer. Passed to the pill as its
  /// `stopKey`, and also used as a stable test key.
  static const Key trackTimeStopKey = ValueKey(
    'task-action-bar-track-time-stop',
  );

  /// Stable test key for the checklist icon button.
  @visibleForTesting
  static const Key checklistKey = ValueKey('task-action-bar-checklist');

  /// Stable test key for the import-image icon button.
  @visibleForTesting
  static const Key imageKey = ValueKey('task-action-bar-image');

  /// Stable test key for the audio icon button.
  @visibleForTesting
  static const Key audioKey = ValueKey('task-action-bar-audio');

  /// Stable test key for the "more actions" icon button.
  @visibleForTesting
  static const Key moreKey = ValueKey('task-action-bar-more');

  /// Stable test key for the optional activity area above the action row.
  @visibleForTesting
  static const Key topSlotKey = ValueKey('task-action-bar-top-slot');

  /// Round-button diameter and the Add pill's height. The design system has
  /// no dedicated icon-button-size token; this matches `tokens.spacing.step9`
  /// (48), the standard hit-target the Track time pill is drawn at too.
  static const double buttonSize = 48;

  /// Icon glyph size inside the Add pill and the round buttons, the same as
  /// `DesignSystemTimerPill.iconSize`.
  static const double iconSize = 20;

  /// Minimum [LayoutBuilder] inner width at which the checklist
  /// affordance is included. Checklist is dropped second (after image)
  /// when the row would otherwise overflow.
  ///
  /// Both thresholds price the Add trigger as its labeled pill (roughly a
  /// 40px premium over the old bare circle): the label is the trigger's
  /// honesty, so it is the round buttons that give way to width pressure,
  /// never the word. The narrowest real rows (a 390 phone) still hold the
  /// Track time pill, the mic and the labeled Add.
  @visibleForTesting
  static const double minWidthForChecklistButton = 468;

  /// Minimum [LayoutBuilder] inner width at which the image affordance
  /// is included. Image is dropped first (before checklist) when the
  /// row would otherwise overflow. Both stay reachable via the Add menu.
  @visibleForTesting
  static const double minWidthForImageButton = 528;

  /// Minimum [LayoutBuilder] inner width at which the Add trigger renders
  /// as its labeled pill; below it the bare "+" circle returns. Priced for
  /// the widest translated idle pill (Portuguese), like the other
  /// thresholds. The label would ideally never give way, but on a phone the
  /// row cannot hold Track time, the mic AND the labeled pill — and the mic
  /// is one of the bar's two lead actions, so it is the label that yields.
  @visibleForTesting
  static const double minWidthForLabeledAdd = 434;

  @override
  ConsumerState<TaskActionBar> createState() => _TaskActionBarState();
}

class _TaskActionBarState extends ConsumerState<TaskActionBar> {
  TimeService get _timeService => ref.read(timeServiceProvider);
  StreamSubscription<JournalEntity?>? _subscription;
  JournalEntity? _running;

  @override
  void initState() {
    super.initState();
    _running = _timeService.getCurrent();
    _subscription = _timeService.getStream().listen((event) {
      if (!mounted) return;
      setState(() => _running = event);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  /// True when the live timer is recording against *this* task. We compare
  /// against [TimeService.linkedFrom] (the parent the timer was started
  /// for) rather than the timer entry's own id.
  bool get _isTrackingThisTask {
    if (_running == null) return false;
    return _timeService.linkedFrom?.meta.id == widget.task.meta.id;
  }

  /// Idle-state handler: tapping the pill creates a new timer linked to
  /// the open task and starts it.
  Future<void> _onStartTimer() async {
    final service = ref.read(entryCreationServiceProvider);
    await service.createTimerEntry(linked: widget.task);
  }

  /// Tracking-state body handler: tapping the pill navigates to the
  /// running timer entry. Mirrors the desktop sidebar's timer card so
  /// users have a consistent way to jump to the timer.
  void _onNavigateToRunningEntry() {
    final running = _running;
    if (running == null) return;
    navigateToTimerTarget(
      ref: ref,
      current: running,
      linkedFrom: _timeService.linkedFrom,
    );
  }

  /// Tracking-state stop-button handler: persists the running timer's
  /// `dateTo` as the moment of the tap, then stops the live timer. Only
  /// fires when the inset stop circle is tapped, never when the
  /// surrounding pill body is tapped.
  ///
  /// Routing through `EntryController.save(stopRecording: true)` keeps
  /// the action-bar stop path in lockstep with the entry-editor stop
  /// button (`duration_widget.dart`): the controller writes
  /// `dateTo: DateTime.now()` and then calls `TimeService.stop()` after
  /// `stopRecordingDelay`. Calling `_timeService.stop()` here directly
  /// would clear in-memory state without persisting, leaving the DB row
  /// at whatever `dateTo` was last written and shaving the trailing
  /// minute or two off the recorded session.
  Future<void> _onStopTimer() async {
    final running = _running ?? _timeService.getCurrent();
    if (running == null) {
      await _timeService.stop();
      return;
    }
    await ref
        .read(entryControllerProvider(running.meta.id).notifier)
        .save(stopRecording: true);
  }

  Future<void> _onChecklistPressed() async {
    await ref
        .read(entryCreationServiceProvider)
        .createChecklist(task: widget.task);
  }

  Future<void> _onImagePressed() async {
    await ref
        .read(entryCreationServiceProvider)
        .importImage(
          context,
          linkedId: widget.task.meta.id,
          categoryId: widget.task.meta.categoryId,
          analysisTrigger: ref.read(automaticImageAnalysisTriggerProvider),
        );
  }

  Future<void> _onAudioPressed() => ref
      .read(entryCreationServiceProvider)
      .startRecording(
        linkedId: widget.task.meta.id,
        categoryId: widget.task.meta.categoryId,
      );

  Future<void> _onMorePressed() async {
    await ref
        .read(entryCreationServiceProvider)
        .showCreateEntryModal(
          context,
          linkedFromId: widget.task.meta.id,
          categoryId: widget.task.meta.categoryId,
        );
  }

  /// Pill-specific elapsed-time formatter.
  ///
  /// Under one hour we drop the leading hours field and render `mm:ss`
  /// (e.g. `01:30`) so the pill stays compact for the dominant short-
  /// session case. At one hour and beyond we fall back to the shared
  /// `hh:mm:ss` format used elsewhere (sidebar timer, journal entries).
  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final messages = context.messages;

    final isTracking = _isTrackingThisTask;
    final elapsedLabel = isTracking
        ? formatElapsed(
            _running!.meta.dateTo.difference(_running!.meta.dateFrom),
          )
        : messages.taskActionBarTrackTime;

    // Edge-to-edge glass strip (hairline + blur + gradient). The host
    // page must use `Scaffold.extendBody: true` so body content paints
    // behind this strip — that's what BackdropFilter samples and blurs.
    //
    // The bottom of the inner padding adds the system home-indicator
    // inset (e.g. iPhones with no home button). The glass surface still
    // extends edge-to-edge into that inset, while the touchable row sits
    // above it.
    final safeBottomInset = MediaQuery.paddingOf(context).bottom;

    return DesignSystemGlassStrip(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.step5,
          // The optional activity slot collapses to zero height when idle and
          // brings its own bottom gap when active, so keep the bar's standard
          // top padding in both cases rather than tightening it.
          spacing.step4,
          spacing.step5,
          spacing.step4 + safeBottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The mic is the bar's while nothing records for this task;
            // while a take does, it has become the Stop of the recording
            // row beside the actions, or under them on a narrow bar.
            ActionBarRecording(
              linkedId: widget.task.meta.id,
              route: '/tasks/${widget.task.meta.id}',
              mic: GlassRecordButton(
                key: TaskActionBar.audioKey,
                linkedId: widget.task.meta.id,
                onPressed: _onAudioPressed,
              ),
              // The bars a stopped take sets off wait for Stop to land.
              above: widget.topSlot == null
                  ? null
                  : KeyedSubtree(
                      key: TaskActionBar.topSlotKey,
                      child: widget.topSlot!,
                    ),
              between: widget.bottomSlot,
              actions: (context, mic) => LayoutBuilder(
                builder: (context, constraints) {
                  // Affordances are dropped in priority order so the row
                  // always fits on a single line. Image goes first, then
                  // checklist, then the Add trigger's label; everything
                  // dropped stays reachable via the Add sheet.
                  //
                  // Thresholds include the widest translated idle pill
                  // (Portuguese "Monitorar o tempo"), 48 px round buttons,
                  // step4 (12 px) gaps, and the Add trigger's labeled pill
                  // with its opens-caret. Each round button costs ≈60 px, the
                  // labeled trigger ≈64 px over the bare circle — hence 528
                  // for the five-control row and 468 for the four-control row.
                  final showImage =
                      constraints.maxWidth >=
                      TaskActionBar.minWidthForImageButton;
                  final showChecklist =
                      constraints.maxWidth >=
                      TaskActionBar.minWidthForChecklistButton;
                  final rowChildren = <Widget>[
                    // Idle it starts a timer; running, its body opens the
                    // running entry (as the sidebar timer card does) and its
                    // inset circle stops it.
                    DesignSystemTimerPill(
                      key: TaskActionBar.trackTimeKey,
                      running: isTracking,
                      label: elapsedLabel,
                      widthLabel: messages.taskActionBarTrackTime,
                      semanticLabel: isTracking
                          ? messages.taskActionBarOpenRunningTimer
                          : messages.taskActionBarTrackTime,
                      stopSemanticLabel: messages.taskActionBarStopTracking,
                      stopKey: TaskActionBar.trackTimeStopKey,
                      onTap: isTracking
                          ? _onNavigateToRunningEntry
                          : _onStartTimer,
                      onStop: _onStopTimer,
                    ),
                    // The shared lead-action mic: accent ring and glyph — a
                    // peer of Track time rather than one of the quiet
                    // utilities beside it, since tracked time and captured
                    // thoughts are equally load-bearing for a task. Gone while
                    // this task's take runs: it is the recording row's Stop.
                    ?mic,
                    if (showChecklist) ...[
                      DsGlassRoundButton(
                        key: TaskActionBar.checklistKey,
                        icon: LottiIcons.checkAll,
                        semanticLabel: messages.taskFirstRunAddChecklist,
                        onPressed: _onChecklistPressed,
                      ),
                    ],
                    if (showImage) ...[
                      DsGlassRoundButton(
                        key: TaskActionBar.imageKey,
                        icon: LottiIcons.image,
                        semanticLabel: messages.addActionImportImage,
                        onPressed: _onImagePressed,
                      ),
                    ],
                    // The sheet this opens titles itself "Add" and holds
                    // creation verbs — including the page's only route to a
                    // linked sub-task. An overflow glyph promised leftovers
                    // and delivered the page's creation hub; a bare "+"
                    // half-fixed that but still broke the page's own rule
                    // that "+" creates in place. Wherever the row has width,
                    // the trigger says the same word as its destination; only
                    // the narrowest rows — where the mic, the bar's other
                    // lead action, needs the space — fall back to the circle,
                    // whose semantics still carry the sheet's contents.
                    if (constraints.maxWidth >=
                        TaskActionBar.minWidthForLabeledAdd)
                      AddMenuPill(
                        key: TaskActionBar.moreKey,
                        // One word on every width and in every state: the
                        // sheet titles itself "Add", so the trigger does too.
                        // (An earlier mode-aware "Attach" variant read as
                        // file-attachment and confused more than it scented.)
                        label: messages.createEntryTitle,
                        tooltip: messages.createEntryTriggerHintFull,
                        onPressed: _onMorePressed,
                      )
                    else
                      DsGlassRoundButton(
                        key: TaskActionBar.moreKey,
                        icon: LottiIcons.add,
                        semanticLabel: messages.createEntryTriggerHintFull,
                        onPressed: _onMorePressed,
                      ),
                  ];
                  return Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: spacing.step4,
                    runSpacing: spacing.step4,
                    children: rowChildren,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
