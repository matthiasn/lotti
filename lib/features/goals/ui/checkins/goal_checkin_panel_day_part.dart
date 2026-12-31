part of 'goal_checkin_panel_card.dart';

/// What the panel shows for the chosen day.
extension _PanelDay on _GoalCheckInPanelCardState {
  List<Widget> _day(GoalCheckInPanel panel) => switch (panel.stage) {
    GoalCheckInStage.record => [
      _heading(panel),
      _recordButton(panel, panel.selected.day),
    ],
    GoalCheckInStage.recording => _recording(panel),
    GoalCheckInStage.review => _review(panel),
    GoalCheckInStage.read => _read(panel),
  };

  TextStyle get _quiet => context.designTokens.typography.styles.body.bodySmall
      .copyWith(color: context.designTokens.colors.text.mediumEmphasis);

  /// Whether the text is so large that words must make room for buttons.
  bool get _largeText =>
      MediaQuery.textScalerOf(context).scale(1) > TextScales.large;

  /// The way to file [checkIn] under another day.
  Widget _moveAction(GoalAudioCheckIn checkIn) => DesignSystemButton(
    key: ValueKey('goal-panel-move-${checkIn.id}'),
    label: context.messages.goalCheckInDayAction,
    leadingIcon: LottiIcons.calendarEdit,
    variant: DesignSystemButtonVariant.quiet,
    size: DesignSystemButtonSize.dense,
    // At large text it is on a line of its own.
    alignsLabelToLeadingEdge: _largeText,
    alignsLabelToTrailingEdge: !_largeText,
    tapTargetSize: MaterialTapTargetSize.padded,
    onPressed: _busyWith != null ? null : () => _changeDay(checkIn),
  );

  Widget _heading(GoalCheckInPanel panel) {
    final tokens = context.designTokens;
    return Semantics(
      header: true,
      child: Text(
        goalPanelDayTitle(context, panel.selected.day, panel.today.day),
        key: const ValueKey('goal-panel-day-title'),
        style: tokens.typography.styles.subtitle.subtitle1.copyWith(
          color: tokens.colors.text.highEmphasis,
        ),
      ),
    );
  }

  Widget _statusText(String text, {Key? key}) => Text(
    text,
    key: key,
    style: context.designTokens.typography.styles.subtitle.subtitle2.copyWith(
      color: context.designTokens.colors.text.highEmphasis,
    ),
  );

  Widget get _rule => Divider(
    height: BorderWidths.hairline,
    color: context.designTokens.colors.decorative.level01,
  );

  Widget _recordButton(
    GoalCheckInPanel panel,
    DateTime day, {
    bool demoted = false,
  }) => DesignSystemButton(
    key: const ValueKey('goal-panel-record'),
    label: context.messages.goalPanelRecordFor(
      goalPanelDayWord(day, panel.today.day),
      goalPanelWeekday(context, day, panel.today.day),
    ),
    leadingIcon: LottiIcons.mic,
    variant: demoted
        ? DesignSystemButtonVariant.constructiveOutlined
        : DesignSystemButtonVariant.primary,
    size: DesignSystemButtonSize.large,
    fullWidth: true,
    onPressed: () => _record(day),
  );

  /// The recording that waits on another day, and what to do about it.
  Widget _waitingElsewhere(GoalCheckInPanel panel, GoalCheckInDay waiting) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final today = panel.today.day;
    final selected = panel.selected.day;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surface.enabled,
        borderRadius: BorderRadius.circular(tokens.radii.m),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step4,
          vertical: tokens.spacing.step2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            DsQuietInk(
              key: const ValueKey('goal-panel-waiting'),
              onTap: () => _panel.select(waiting.day),
              borderRadius: BorderRadius.circular(tokens.radii.s),
              focusRing: true,
              builder: (context, highlighted) => ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: TapTargets.minimum,
                ),
                child: Row(
                  spacing: tokens.spacing.step3,
                  children: [
                    const GoalCheckInMarkIcon(GoalCheckInMark.waiting),
                    Expanded(
                      child: _statusText(
                        messages.goalPanelRecordingWaiting(
                          goalPanelDayWord(waiting.day, today),
                          goalPanelWeekday(context, waiting.day, today),
                        ),
                      ),
                    ),
                    Icon(
                      LottiIcons.chevronRight,
                      size: IconSizes.s,
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ],
                ),
              ),
            ),
            // Only a day still empty is likely to be the one it was meant for.
            if (panel.stage == GoalCheckInStage.record) ...[
              DesignSystemButton(
                key: const ValueKey('goal-panel-move-here'),
                label: messages.goalPanelMoveTo(
                  goalPanelDayWord(selected, today),
                  goalPanelWeekday(context, selected, today),
                ),
                variant: DesignSystemButtonVariant.tertiary,
                fullWidth: true,
                onPressed: _busyWith != null
                    ? null
                    : () => _move(waiting.waiting.first, selected),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _recording(GoalCheckInPanel panel) {
    final goalId = ref.watch(goalEntryIdProvider(_agentId));
    final paused =
        ref.watch(goalCheckInTakeProvider(_agentId))?.paused ?? false;
    final messages = context.messages;
    final word = goalPanelDayWord(panel.selected.day, panel.today.day);
    final weekday = goalPanelWeekday(
      context,
      panel.selected.day,
      panel.today.day,
    );
    final answer = messages.goalPanelMoveAfterStop;
    return [
      _heading(panel),
      Row(
        spacing: context.designTokens.spacing.step3,
        children: [
          // Says that it records, or is paused, whatever the words answer.
          GoalCheckInMarkIcon(
            paused ? GoalCheckInMark.paused : GoalCheckInMark.recording,
          ),
          Expanded(
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                // Room for the longer of the two, so Stop stays where it is.
                Visibility(
                  visible: false,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: _statusText(answer),
                ),
                // The recorder's level line tells a reader that it records or
                // is paused; only the answer to a tap is news here.
                Semantics(
                  liveRegion: _askedForOtherDay,
                  child: _statusText(
                    _askedForOtherDay
                        ? answer
                        : paused
                        ? messages.goalPanelPausedFor(word, weekday)
                        : messages.goalPanelRecordingFor(word, weekday),
                    key: const ValueKey('goal-panel-take-day'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      if (goalId != null)
        InlineRecorder(
          key: const ValueKey('goal-panel-recorder'),
          linkedId: goalId,
          categoryId: ref.watch(goalCategoryIdProvider(_agentId)).value,
          checkInDay: panel.selected.day,
          // The app's own automation writes the words down, also for a take
          // stopped from the strip.
          transcriptionHandledByCaller: false,
          onRecorded: (entryId, _) {
            _guardConfirm();
            _panel.ended(entryId);
          },
          onDiscarded: _panel.ended,
          onFailed: _recordingFailed,
        ),
    ];
  }

  /// The words of [checkIn], in a few lines until opened, or what became of
  /// them. While they may still come they have their height already ([holds]),
  /// so nothing under them moves.
  Widget _words(GoalAudioCheckIn? checkIn, {bool holds = false}) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodyMedium.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final transcript = checkIn?.transcript;
    final scaler = MediaQuery.textScalerOf(context);
    // Confirm stays on the screen at large text.
    final lines = _largeText ? 2 : 3;
    final Widget child;
    if (checkIn == null) {
      child = const RecordingTranscript(
        id: 'goal-panel',
        status: TranscriptStatus.transcribing,
      );
    } else if (transcript != null) {
      child = FoldedWords(
        id: checkIn.id,
        words: transcript,
        style: style,
        lineLimit: lines,
      );
    } else {
      final inference = ref.watch(
        inferenceStatusControllerProvider((
          id: checkIn.id,
          aiResponseType: AiResponseType.audioTranscription,
        )),
      );
      final expiry = checkIn.at.add(kTranscriptGrace);
      final status = transcriptStatusOf(
        hasTranscript: false,
        running: inference == InferenceStatus.running,
        failed:
            inference == InferenceStatus.error ||
            (ref
                    .watch(goalAudioTranscriptionFailedProvider(checkIn.id))
                    .value ??
                false),
        graceExpiry: expiry,
        now: clock.now(),
      );
      armGraceRebuild(
        status == TranscriptStatus.transcribing && expiry.isAfter(clock.now())
            ? expiry
            : null,
      );
      child = RecordingTranscript(
        id: checkIn.id,
        status: status,
        onRetry: () => retryGoalTranscription(ref, checkIn.id),
      );
    }
    if (!holds && transcript != null) return child;
    final caption = tokens.typography.styles.others.caption;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight:
            scaler.scale(style.fontSize!) * style.height! * lines +
            scaler.scale(caption.fontSize!) * caption.height! +
            tokens.spacing.step1,
      ),
      child: child,
    );
  }

  /// Says that [checkIn], just confirmed, counts now, with the way back.
  Widget _countedRow(GoalCheckInPanel panel, GoalAudioCheckIn checkIn) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final today = panel.today.day;
    final undo = DesignSystemButton(
      key: const ValueKey('goal-panel-undo'),
      label: messages.goalPanelDontCount,
      variant: DesignSystemButtonVariant.quiet,
      alignsLabelToLeadingEdge: _largeText,
      alignsLabelToTrailingEdge: !_largeText,
      onPressed: _busyWith != null
          ? null
          : () => _undo(panel, checkIn, marked: panel.justConfirmed!.marked),
    );
    final counted = Row(
      spacing: tokens.spacing.step3,
      children: [
        const GoalCheckInMarkIcon(GoalCheckInMark.counted),
        Expanded(
          child: _statusText(
            messages.goalPanelCountedFor(
              goalPanelDayWord(panel.selected.day, today),
              goalPanelWeekday(context, panel.selected.day, today),
            ),
          ),
        ),
        if (!_largeText) undo,
      ],
    );
    return Semantics(
      liveRegion: true,
      child: _largeText
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [counted, undo],
            )
          : counted,
    );
  }

  List<Widget> _review(GoalCheckInPanel panel) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final checkIn = panel.underReview;
    final waiting = panel.selected.waiting.length;
    final counted = panel.selected.checkIns
        .where((it) => it.id == panel.justConfirmed?.id)
        .whereType<GoalAudioCheckIn>()
        .firstOrNull;
    final busy = _busyWith != null;
    return [
      _heading(panel),
      // Of several, one was just confirmed: say so before the next.
      if (counted != null) _countedRow(panel, counted),
      Semantics(
        liveRegion: true,
        child: Row(
          key: const ValueKey('goal-panel-not-counted'),
          spacing: tokens.spacing.step3,
          children: [
            const GoalCheckInMarkIcon(GoalCheckInMark.waiting),
            Expanded(
              child: _statusText(
                waiting > 1
                    ? messages.goalPanelSavedConfirmFirst(waiting)
                    : panel.selected.counted
                    ? messages.goalPanelSavedAdd
                    : messages.goalPanelSavedConfirm,
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: EdgeInsets.only(bottom: tokens.spacing.step3),
        child: _words(checkIn, holds: panel.justSaved),
      ),
      DesignSystemButton(
        key: const ValueKey('goal-panel-confirm'),
        label:
            (panel.selected.counted
            ? messages.goalPanelAddTo
            : messages.goalPanelConfirmFor)(
              goalPanelDayWord(panel.selected.day, panel.today.day),
              goalPanelWeekday(context, panel.selected.day, panel.today.day),
            ),
        leadingIcon: LottiIcons.confirm,
        size: DesignSystemButtonSize.large,
        fullWidth: true,
        isLoading: busy,
        onPressed: checkIn == null
            ? null
            // The second tap of a double tap on Stop lands here.
            : () => _confirmGuard?.isActive ?? false
                  ? null
                  : _confirm(panel, checkIn),
      ),
      if (checkIn != null)
        RecordingPlayback(
          checkIn.audio,
          label:
              '${messages.goalPanelListen} '
              '${formatElapsed(checkIn.audio.data.duration)}',
          // Apart from Listen: what changes or ends the recording.
          alignment: WrapAlignment.spaceBetween,
          trailing: Wrap(
            spacing: tokens.spacing.step4,
            children: [
              _moveAction(checkIn),
              DesignSystemButton(
                key: const ValueKey('goal-panel-discard'),
                label: messages.audioRecordingDiscardDialogConfirm,
                leadingIcon: LottiIcons.delete,
                variant: DesignSystemButtonVariant.quiet,
                size: DesignSystemButtonSize.dense,
                alignsLabelToTrailingEdge: true,
                tapTargetSize: MaterialTapTargetSize.padded,
                onPressed: busy ? null : () => _discard(checkIn),
              ),
            ],
          ),
        ),
      if (panel.selected.checkIns.isNotEmpty) ...[
        _rule,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              messages.goalPanelAlreadyCounted,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
            for (final it in panel.selected.checkIns)
              _open(it, atTime: true, words: true),
          ],
        ),
      ],
    ];
  }

  List<Widget> _read(GoalCheckInPanel panel) {
    final messages = context.messages;
    final day = panel.selected;
    final confirmed = panel.justConfirmed;
    final checkIn =
        day.checkIns
            .where((it) => it.id == (confirmed?.id ?? panel.saved))
            .firstOrNull ??
        day.checkIns.firstOrNull;
    final others = [
      for (final other in day.checkIns)
        if (other != checkIn) other,
    ];
    final today = panel.today;
    final todayOpen =
        day.day != today.day &&
        !today.counted &&
        today.checkIns.isEmpty &&
        panel.waiting.isEmpty;
    final justCounted =
        checkIn is GoalAudioCheckIn && checkIn.id == confirmed?.id;
    return [
      _heading(panel),
      if (justCounted) _countedRow(panel, checkIn),
      if (checkIn == null)
        Text(messages.goalPanelCountedWithout, style: _quiet)
      else ...[
        _CheckInRead(
          key: ValueKey('goal-panel-read-${checkIn.id}'),
          agentId: _agentId,
          checkIn: checkIn,
          summaryComing: _summaryComing(panel, checkIn),
          words: checkIn is GoalAudioCheckIn ? _words(checkIn) : null,
        ),
        for (final it in [checkIn, ...others])
          _open(it, atTime: others.isNotEmpty, movable: true),
      ],
      if (!day.counted && panel.journal.habitId != null)
        DesignSystemButton(
          key: const ValueKey('goal-panel-mark-done'),
          label: messages.goalHabitCheckOffAction,
          leadingIcon: LottiIcons.confirm,
          variant: DesignSystemButtonVariant.outlined,
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: () => _markDone(panel),
        ),
      if (checkIn == null)
        _recordButton(panel, day.day, demoted: true)
      else if (todayOpen) ...[
        _rule,
        _recordButton(panel, today.day, demoted: true),
      ],
    ];
  }

  /// The way to the whole of [checkIn]: the recording with everything said,
  /// or the note. Told apart from the day's others by [atTime], its hour, and
  /// [words], how it begins; a [movable] recording can change its day here.
  Widget _open(
    GoalCheckIn checkIn, {
    bool atTime = false,
    bool words = false,
    bool movable = false,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final (:whole, :said) = switch (checkIn) {
      GoalAudioCheckIn(:final audio, :final transcript) => (
        whole:
            '${atTime ? deviceClockLabel(context, checkIn.at) : messages.goalPanelFullRecording}'
            '${atTime ? ',' : ''} ${formatElapsed(audio.data.duration)}',
        said: transcript,
      ),
      GoalTextCheckIn(:final text) => (
        whole: messages.goalPanelOpenNote,
        said: text,
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spacing.step4,
          children: [
            DesignSystemButton(
              key: ValueKey('goal-panel-open-${checkIn.id}'),
              label: whole,
              trailingIcon: LottiIcons.chevronRight,
              variant: DesignSystemButtonVariant.quiet,
              alignsLabelToLeadingEdge: true,
              tapTargetSize: MaterialTapTargetSize.padded,
              onPressed: () =>
                  beamToNamed(goalCheckInPath(_agentId, checkIn.id)),
            ),
            if (movable && checkIn is GoalAudioCheckIn) _moveAction(checkIn),
          ],
        ),
        if (words && said != null)
          Text(
            said.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _quiet,
          ),
      ],
    );
  }
}

/// How a check-in went, in at most one paragraph: the coach's summary once
/// there is one, the user's own words until then and without it.
class _CheckInRead extends ConsumerWidget {
  const new({
    required this.agentId,
    required this.checkIn,
    required this.summaryComing,
    required this.words,
    super.key,
  });

  final String agentId;
  final GoalCheckIn checkIn;
  final bool summaryComing;

  /// The recording's words, or what became of them; null for a note.
  final Widget? words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final style = tokens.typography.styles.body.bodyMedium.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final summary = ref
        .watch(
          goalCheckInSummaryTextProvider((
            agentId: agentId,
            entryId: checkIn.id,
          )),
        )
        .value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.spacing.step2,
      children: [
        Text(
          summary != null
              ? messages.goalPanelSummary
              : summaryComing
              ? messages.goalPanelSummaryComing
              : messages.goalPanelOwnWords,
          key: const ValueKey('goal-panel-read-label'),
          style: caption,
        ),
        if (summary != null)
          Semantics(
            liveRegion: true,
            child: Text(
              summary,
              key: const ValueKey('goal-panel-summary'),
              style: style,
            ),
          )
        else
          words ??
              FoldedWords(
                id: checkIn.id,
                words: switch (checkIn) {
                  GoalTextCheckIn(:final text) => text.trim(),
                  _ => '',
                },
                style: style,
                lineLimit: 2,
              ),
      ],
    );
  }
}
