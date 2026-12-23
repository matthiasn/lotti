import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_duration.dart';
import 'package:lotti/features/goals/ui/goal_privacy_line.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Saves a written check-in spanning `started` plus `timeSpent`. Returns
/// whether it landed.
typedef GoalCheckInTextSaver = Future<bool> Function({
  required String text,
  required String goalEntryId,
  required DateTime started,
  required Duration timeSpent,
  String? categoryId,
});

/// A local checkpoint, never a journal entry, synced preference or agent input.
typedef _Draft = ({
  String text,
  DateTime started,
  Duration spent,
  bool paused,
  bool edited,
  bool hidden,
});

/// Keep one slot per goal across modal routes. Reopening while a write or
/// a journal save is pending must see its outcome before offering the draft.
final ProviderFamily<_DraftSlot, String> _drafts =
    Provider.family<_DraftSlot, String>(
      (ref, id) =>
          _DraftSlot(ref.watch(settingsDbProvider), 'goal.checkIn.draft.$id'),
    );

class _DraftSlot {
  new(this.db, this.key);

  final SettingsDb db;
  final String key;
  Future<void>? saving;
  Future<void>? _pendingWrite;

  void checkpoint(_Draft? draft) {
    _pendingWrite = put(draft);
  }

  _Draft? _draft;
  bool _loaded = false;

  Future<_Draft?> read() async {
    if (saving case final pending?) await pending;
    if (_pendingWrite case final write?) await write;
    if (_loaded) return _draft;
    final value = await db.itemByKey(key);
    final Object? data = value == null ? null : jsonDecode(value);
    if (data case {
      'text': final String text,
      'started': final String started,
      'micros': final int micros,
      'edited': final bool edited,
      'paused': final bool paused,
      'hidden': final bool hidden,
    }) {
      _draft = (
        text: text,
        started: DateTime.parse(started),
        spent: Duration(microseconds: micros),
        edited: edited,
        paused: paused,
        hidden: hidden,
      );
    }
    _loaded = true;
    return _draft;
  }

  /// Update memory synchronously. SettingsDb serializes disk writes in
  /// submission order, including a removal after a background checkpoint.
  Future<void> put(_Draft? draft) async {
    if (_loaded && draft == _draft) return;
    _loaded = true;
    _draft = draft;
    try {
      if (draft == null) {
        await db.removeSettingsItem(key);
      } else {
        await db.saveSettingsItem(
          key,
          jsonEncode({
            'text': draft.text,
            'started': draft.started.toIso8601String(),
            'micros': draft.spent.inMicroseconds,
            'edited': draft.edited,
            'paused': draft.paused,
            'hidden': draft.hidden,
          }),
        );
      }
    } on Exception {
      // Retain the in-memory copy if disk is unavailable. A failed
      // checkpoint must never turn a completed journal save into a retry.
    }
  }
}

/// The written check-in, in one sheet: the text field and the time the
/// check-in counts for, running from the moment the sheet opens.
///
/// Speaking needs no sheet: the goal's action bar records in place, as a
/// task's, an event's and a project's do, and the agent's question rides
/// that bar. This sheet is the bar's *Write a check-in*, and the answer to a
/// banner that asks the user to say something.
///
/// It saves to the goal row from [goalCaptureTargetProvider], never to the
/// derived id; a goal row that could not be read says so, with *Try again*.
class GoalCheckInComposer extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.goalTitle,
    this.categoryId,
    this.saveText = saveCheckInText,
    this.pickDuration = showGoalCheckInDurationPicker,
    super.key,
  });

  /// Seams for the side effects, defaulted to the real ones, so the save
  /// path is testable without standing up the journal stack.
  final GoalCheckInTextSaver saveText;
  final Future<Duration?> Function({
    required BuildContext context,
    required Duration initialDuration,
  })
  pickDuration;

  final String agentId;
  final String goalTitle;

  /// The goal's category, when the host already has it; otherwise the
  /// composer reads it from the goal row before it writes anything.
  final String? categoryId;

  /// Opens the composer as the app's action sheet — a sheet on a phone, a
  /// dialog on a wide window.
  static Future<void> show(
    BuildContext context, {
    required String agentId,
    required String goalTitle,
    String? categoryId,
  }) => DsActionModal.show<void>(
    context: context,
    // The goal's own name: no second line has to say what the sheet is for.
    title: goalTitle,
    builder: (_) => GoalCheckInComposer(
      agentId: agentId,
      goalTitle: goalTitle,
      categoryId: categoryId,
    ),
  );

  @override
  ConsumerState<GoalCheckInComposer> createState() =>
      _GoalCheckInComposerState();
}

class _GoalCheckInComposerState extends ConsumerState<GoalCheckInComposer>
    with WidgetsBindingObserver {
  late final _DraftSlot _slot;
  var _ready = false;
  var _restored = false;
  var _hidden = false;
  var _failed = false;
  var _finished = false;
  var _resumeOnReturn = false;
  final _text = TextEditingController();
  var _saving = false;

  /// The writing session: when it began, the time counted before the current
  /// run, and when the current run started (null while paused). A check-in is
  /// a measurable activity, so the time the user spends writing it is what
  /// the entry stores — not the moment the sheet happened to open.
  DateTime? _sessionStart;
  Duration _counted = Duration.zero;
  DateTime? _runningSince;

  /// A time the user set by hand. It replaces the counted time outright: the
  /// user knows better than the clock how long they were really reflecting.
  Duration? _override;

  /// Repaints the running clock. It drives nothing else.
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _slot = ref.read(_drafts(widget.agentId));
    _startWriting();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await _restore();
    });
  }

  Future<void> _restore() async {
    _Draft? draft;
    try {
      draft = await _slot.read();
    } on Exception {
      // An unreadable checkpoint must not lock the user out of writing.
    }
    if (!mounted) return;
    setState(() {
      _ready = true;
      if (draft case final d?) {
        _pause();
        _restored = true;
        _text.text = d.text;
        _sessionStart = d.started;
        _counted = d.spent;
        _override = d.edited ? d.spent : null;
        _hidden = d.hidden;
        if (!d.paused && !d.edited) _resume();
      }
    });
  }

  _Draft? get _checkpoint => _text.text.trim().isEmpty
      ? null
      : (
          text: _text.text,
          started: _sessionStart!,
          spent: _timeSpent,
          paused: !_running && !_resumeOnReturn,
          edited: _override != null,
          hidden: _hidden,
        );

  void _keepDraft() {
    if (_ready && !_finished && !_saving) _slot.checkpoint(_checkpoint);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_resumeOnReturn) {
        _resumeOnReturn = false;
        setState(_resume);
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      if (_running) {
        _resumeOnReturn = true;
        _pause();
      }
      _keepDraft();
    }
  }

  void _discard() {
    _slot.checkpoint(null);
    setState(() {
      _text.clear();
      _restored = false;
      _failed = false;
      _pause();
      _sessionStart = null;
      _override = null;
      _counted = Duration.zero;
      _startWriting();
    });
  }

  Duration get _timeSpent {
    if (_override case final override?) return override;
    final since = _runningSince;
    return since == null ? _counted : _counted + clock.now().difference(since);
  }

  bool get _running => _override == null && _runningSince != null;

  void _startWriting() {
    final now = clock.now();
    _sessionStart ??= now;
    if (_override == null && _runningSince == null) _resume(now);
  }

  void _resume([DateTime? at]) {
    _runningSince = at ?? clock.now();
    _ticker ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  void _pause() {
    final since = _runningSince;
    if (since != null) _counted += clock.now().difference(since);
    _runningSince = null;
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _editTime() async {
    final chosen = await widget.pickDuration(
      context: context,
      initialDuration: _timeSpent,
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _pause();
      _override = chosen;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keepDraft();
    _ticker?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _saveText(String goalEntryId, String? categoryId) async {
    final text = _text.text.trim();
    if (text.isEmpty ||
        _saving ||
        _finished ||
        !_ready ||
        _slot.saving != null) {
      return;
    }
    final pending = Completer<void>();
    _slot.saving = pending.future;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final save = widget.saveText;
    final draft = _checkpoint!;
    try {
      await _slot.put(draft);
      final created = await save(
        text: text,
        goalEntryId: goalEntryId,
        started: draft.started,
        timeSpent: draft.spent,
        categoryId: categoryId,
      );
      _finished = created;
      if (created) {
        await _slot.put(null);
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      }
    } on Exception {
      // The same recovery as a rejected write. Leave the words available.
    } finally {
      // Reset whatever happened: a throw used to leave the button spinning
      // forever with nothing telling the user the save had failed.
      _slot.saving = null;
      pending.complete();
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = !_finished;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // The capture target, not the derived id: linking to a row that does not
    // exist yet saves the check-in and silently drops the link.
    final target = ref.watch(goalCaptureTargetProvider(widget.agentId));
    final goalEntryId = target.value;
    // The category a check-in is filed in: the host's, or the goal row's. A
    // save waits for it, or the check-in would be filed uncategorized.
    final category = ref.watch(goalCategoryIdProvider(widget.agentId));
    final categoryId = widget.categoryId ?? category.value;
    // Settled either way: a lookup that failed files the check-in
    // uncategorized rather than holding the sheet for ever.
    final categoryReady =
        widget.categoryId != null || category.hasValue || category.hasError;
    // The error before the loading flag: a Riverpod retry is both at once.
    final targetFailed = target.hasError && !target.hasValue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (targetFailed) ...[
          DesignSystemInlineCallout(
            key: const ValueKey('goal-checkin-target-failed'),
            icon: LottiIcons.warning,
            tone: tokens.colors.alert.error.defaultColor,
            text: messages.goalPageLoadFailed,
            announce: true,
            actions: [
              DesignSystemButton(
                key: const ValueKey('goal-checkin-target-retry'),
                label: messages.goalTryAgain,
                leadingIcon: LottiIcons.refresh,
                variant: DesignSystemButtonVariant.secondary,
                size: DesignSystemButtonSize.medium,
                tapTargetSize: MaterialTapTargetSize.padded,
                onPressed: () => ref
                  ..invalidate(goalCaptureTargetProvider(widget.agentId))
                  ..invalidate(goalCategoryIdProvider(widget.agentId)),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.step5),
        ],
        if (!_hidden)
          _SessionRow(
            timeSpent: _timeSpent,
            running: _running,
            edited: _override != null,
            // A picker opened over a pending save would be what the save's pop
            // closes, leaving the saved text to be sent twice.
            enabled: _ready && !_saving,
            onPause: () => setState(_pause),
            onResume: () => setState(_resume),
            onEdit: _editTime,
          ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DesignSystemButton(
              label: _hidden
                  ? messages.goalCheckInShowTimer
                  : messages.goalCheckInHideTimer,
              size: DesignSystemButtonSize.dense,
              variant: DesignSystemButtonVariant.tertiary,
              onPressed: _saving
                  ? null
                  : () => setState(() => _hidden = !_hidden),
            ),
            if (_text.text.trim().isNotEmpty)
              DesignSystemButton(
                label: messages.goalCheckInDiscardDraft,
                size: DesignSystemButtonSize.dense,
                variant: DesignSystemButtonVariant.tertiary,
                onPressed: _saving ? null : _discard,
              ),
          ],
        ),
        SizedBox(height: tokens.spacing.step3),
        DesignSystemTextarea(
          enabled: _ready && !_saving && !_finished,
          onChanged: (_) => setState(() => _failed = false),
          errorText: _failed ? messages.saveFailedRetry : null,
          helperText: _restored
              ? messages.goalCheckInDraftRestored
              : messages.goalCheckInDraftLocal,
          controller: _text,
          label: messages.goalCheckInWritePlaceholder,
          growWithContent: true,
        ),
        SizedBox(height: tokens.spacing.step5),
        GoalPrivacyLine(
          profile: ref.watch(goalAgentProfileProvider(widget.agentId)).value,
        ),
        SizedBox(height: tokens.spacing.step3),
        Row(
          children: [
            Expanded(
              child: DesignSystemButton(
                label: messages.goalCheckInClose,
                variant: DesignSystemButtonVariant.tertiary,
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
            ),
            SizedBox(width: tokens.spacing.step3),
            Expanded(
              child: DesignSystemButton(
                key: const ValueKey('goal-checkin-save'),
                label: messages.goalCheckInSave,
                isLoading: _saving,
                // Never save without a capture target: with none resolved,
                // popping discarded what the user had just typed without a
                // word. Nor before the category has read: the note would be
                // filed uncategorized for good.
                onPressed: !_ready || goalEntryId == null || !categoryReady
                    ? null
                    : () => _saveText(goalEntryId, categoryId),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The writing session's read-out: the time this check-in will count for,
/// running or paused, with the controls to pause it or set it by hand.
class _SessionRow extends StatelessWidget {
  const new({
    required this.timeSpent,
    required this.running,
    required this.edited,
    required this.enabled,
    required this.onPause,
    required this.onResume,
    required this.onEdit,
  });

  final Duration timeSpent;
  final bool running;
  final bool edited;

  /// False while the check-in is being saved: its controls wait.
  final bool enabled;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final clockText = _clockText(timeSpent);
    final label = edited
        // A time set by hand is the user's answer, zero included — so it
        // reads "0 min", not an offer to add time.
        ? messages.goalCheckInTimeSpentValue(
            goalCheckInDurationLabel(context, timeSpent) ??
                messages.goalCheckInMinutes(0),
          )
        : running
        ? messages.goalCheckInSessionRunning(clockText)
        : messages.goalCheckInSessionPaused(clockText);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            key: const ValueKey('goal-checkin-session-label'),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (!edited)
          DesignSystemButton(
            key: const ValueKey('goal-checkin-session-toggle'),
            label: running
                ? messages.goalCheckInSessionPause
                : messages.goalCheckInSessionResume,
            leadingIcon: running ? LottiIcons.pause : LottiIcons.play,
            variant: DesignSystemButtonVariant.tertiary,
            size: DesignSystemButtonSize.dense,
            onPressed: !enabled
                ? null
                : running
                ? onPause
                : onResume,
          ),
        DesignSystemButton(
          key: const ValueKey('goal-checkin-session-edit'),
          label: messages.goalCheckInSessionEdit,
          leadingIcon: LottiIcons.timer,
          variant: DesignSystemButtonVariant.tertiary,
          size: DesignSystemButtonSize.dense,
          onPressed: enabled ? onEdit : null,
        ),
      ],
    );
  }

  /// `m:ss` — digits only, so it needs no translation.
  static String _clockText(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

/// The real saver. Exposed for test because it is the one place the static
/// `JournalRepository.createTextEntry` is called from — the seam exists so the
/// composer is testable, and this keeps the adapter itself honest too.
@visibleForTesting
Future<bool> saveCheckInText({
  required String text,
  required String goalEntryId,
  required DateTime started,
  required Duration timeSpent,
  String? categoryId,
}) async {
  final created = await JournalRepository.createTextEntry(
    EntryText(plainText: text),
    started: started,
    ended: started.add(timeSpent),
    linkedId: goalEntryId,
    categoryId: categoryId,
  );
  return created != null;
}
