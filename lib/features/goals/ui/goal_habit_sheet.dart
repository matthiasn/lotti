import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/calendar_pickers/design_system_calendar_day_cell.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/steppers/design_system_stepper.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/logic/goal_habit_words.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/features/habits/state/habit_editor_providers.dart';
import 'package:lotti/features/habits/ui/widgets/editor/habit_signal_picker.dart';
import 'package:lotti/features/habits/ui/widgets/editor/habit_signal_presentation.dart';
import 'package:lotti/features/habits/ui/widgets/editor/medication_picker.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/utils/device_region.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the one sheet every proposed habit is checked and changed in: the
/// guided setup's, and those the coach proposes later. Nothing is written
/// here; [onSave] gets the habit as the user left it.
Future<void> showGoalHabitSheet(
  BuildContext context, {
  required GoalHabitProposal habit,
  required ValueChanged<GoalHabitProposal> onSave,
  VoidCallback? onRemove,
  String? saveLabel,
}) => DsActionModal.show<void>(
  context: context,
  title: context.messages.goalHabitTitle,
  builder: (_) => GoalHabitSheet(
    habit: habit,
    onSave: onSave,
    onRemove: onRemove,
    saveLabel: saveLabel,
  ),
);

/// A proposed habit to check: whether it is one the user has, what it is
/// called, how often a week, the days already done, and what checks it off.
class GoalHabitSheet extends ConsumerStatefulWidget {
  const new({
    required this.habit,
    required this.onSave,
    this.onRemove,
    this.saveLabel,
    super.key,
  });

  final GoalHabitProposal habit;
  final ValueChanged<GoalHabitProposal> onSave;

  /// Takes the habit out; null where there is none to take out.
  final VoidCallback? onRemove;

  /// What the button that ends the sheet does; *Save* when null.
  final String? saveLabel;

  @override
  ConsumerState<GoalHabitSheet> createState() => _GoalHabitSheetState();
}

class _GoalHabitSheetState extends ConsumerState<GoalHabitSheet> {
  /// Settled when the sheet opens, so a day marked before midnight stays.
  final DateTime _today = DateUtils.dateOnly(clock.now());
  late final _name = TextEditingController(text: widget.habit.title)
    ..addListener(() => setState(() {}));
  late int _perWeek = widget.habit.perWeek;
  late bool _isMedicine = widget.habit.isMedicine;
  late final Set<DateTime> _days = {...widget.habit.days};

  /// Whether the day grid is open: from the start when there are days to
  /// check, else once the user asks for it.
  late bool _showsDays = _days.isNotEmpty;

  /// What the user or the proposal chose to check it off; null leaves a habit
  /// the user has with what it has.
  late HabitSignalsForm? _chosen = _proposed;

  HabitSignalsForm? get _proposed => switch (widget.habit.checkedBy) {
    null => null,
    final rule => HabitFormMapping.fromRule(rule),
  };

  /// What a change starts from, so that adding one keeps the others.
  HabitSignalsForm get _signals =>
      _chosen ?? HabitFormMapping.fromRule(_linked?.habit.autoCompleteRule);

  /// The habit the user picked here, or null for a new one; it counts once
  /// [_picked].
  String? _pickedHabitId;
  var _picked = false;

  /// The last habits found, kept while a changed name is looked up.
  var _matches = const <GoalHabitMatch>[];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The habit this will be: the picked one, the one it came with, or one
  /// of exactly this name.
  GoalHabitMatch? get _linked {
    final id = _picked ? _pickedHabitId : widget.habit.habitId;
    return _matches
        .where(
          (match) =>
              id == null ? !_picked && match.sameName : match.habit.id == id,
        )
        .firstOrNull;
  }

  void _pick(String? habitId) => setState(() {
    // Built on the habit picked before, which is not the one meant now.
    if (_linked?.habit.id != habitId) _chosen = _proposed;
    _picked = true;
    _pickedHabitId = habitId;
  });

  void _save() {
    final linked = _linked;
    widget.onSave(
      GoalHabitProposal(
        title: linked?.habit.name ?? _name.text.trim(),
        perWeek: _perWeek,
        habitId: linked?.habit.id,
        isMedicine: _isMedicine,
        days: _days.toList()..sort(),
        daysSaid: _days.isEmpty ? '' : widget.habit.daysSaid,
        searchWords: widget.habit.searchWords,
        checkedBy: switch (_chosen) {
          null => null,
          final chosen => HabitFormMapping.toRule(chosen),
        },
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _pickSignals() => ModalUtils.showSinglePageModal<void>(
    context: context,
    builder: (_) => Consumer(
      builder: (context, ref, _) => HabitSignalPicker(
        title: context.messages.goalHabitPickSignals,
        measurables: [
          ...?ref
              .watch(measurableDataTypesStreamProvider)
              .value
              ?.where((measurable) => measurable.deletedAt == null),
        ],
        workoutTypes: ref.watch(workoutTypesProvider).value ?? const [],
        selected: {
          for (final signal in _signals.signals) (signal.kind, signal.id),
        },
        onToggle: (kind, id, {required selected}) => setState(() {
          final changed = _signals.copyWith(
            signals: [
              for (final signal in _signals.signals)
                if (signal.kind != kind || signal.id != id) signal,
              if (selected)
                HabitSignalForm(
                  kind: kind,
                  id: id,
                  title: _signalName(kind, id),
                ),
            ],
          );
          // Next to medicines every signal is needed, not any of them.
          _chosen = changed.withMedications(changed.medications);
        }),
      ),
    ),
  );

  /// The name a rule carries, so that every device can say what checked the
  /// habit off.
  String? _signalName(HabitSignalKind kind, String id) => switch (kind) {
    HabitSignalKind.measurable =>
      ref
          .read(measurableDataTypesStreamProvider)
          .value
          ?.where((measurable) => measurable.id == id)
          .firstOrNull
          ?.displayName,
    HabitSignalKind.health => habitHealthTypeName(context.messages, id),
    HabitSignalKind.workout => id,
  };

  Future<void> _pickMedications() async {
    final picked = await showMedicationPicker(
      context,
      selected: _signals.medications,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _chosen = _signals.withMedications(picked);
      if (picked.isNotEmpty) _isMedicine = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final found = ref.watch(
      goalHabitMatchesProvider((
        title: _name.text.trim(),
        searchWords: widget.habit.searchWords.join('\n'),
        habitId: widget.habit.habitId,
      )),
    );
    _matches = found.value ?? _matches;
    final linked = _linked;
    final medications = ref.watch(medicationsSupportedProvider).value ?? false;
    // A habit the user has keeps what checks it off unless they choose here.
    final signals = _chosen?.isEmpty ?? true
        ? HabitFormMapping.fromRule(linked?.habit.autoCompleteRule)
        : _signals;
    Widget heading(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: tokens.typography.styles.subtitle.subtitle2.copyWith(
          color: tokens.colors.text.highEmphasis,
        ),
      ),
    );
    Text said(String text) => Text(
      text,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        if (_matches.isNotEmpty)
          Column(
            key: const ValueKey('goal-habit-matches'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading(messages.goalHabitMayExist),
              for (final match in _matches)
                DesignSystemSelectionRow(
                  key: ValueKey('goal-habit-match-${match.habit.id}'),
                  title: match.habit.name,
                  subtitle: messages.goalHabitMatchDone(match.doneLately),
                  type: DesignSystemSelectionRowType.singleSelect,
                  selected: linked?.habit.id == match.habit.id,
                  onTap: () => _pick(match.habit.id),
                ),
              DesignSystemSelectionRow(
                key: const ValueKey('goal-habit-new'),
                title: messages.goalHabitMakeNew,
                type: DesignSystemSelectionRowType.singleSelect,
                selected: linked == null,
                onTap: () => _pick(null),
              ),
            ],
          ),
        if (linked == null)
          DesignSystemTextarea(
            key: const ValueKey('goal-habit-name'),
            controller: _name,
            label: messages.goalHabitName,
            minLines: 1,
            growWithContent: true,
          ),
        // A proposal without a count leaves the goal's own as it is.
        if (_perWeek > 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemStepper(
              label: goalHabitCadence(messages, _perWeek),
              decrementTooltip: messages.goalSetupLessOften,
              incrementTooltip: messages.goalSetupMoreOften,
              decrementKey: const ValueKey('goal-habit-less'),
              incrementKey: const ValueKey('goal-habit-more'),
              onDecrement: _perWeek > 1
                  ? () => setState(() => _perWeek--)
                  : null,
              onIncrement: _perWeek < 7
                  ? () => setState(() => _perWeek++)
                  : null,
            ),
          ),
        if (_showsDays)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step2,
            children: [
              heading(messages.goalHabitDays),
              if (widget.habit.daysSaid.isNotEmpty)
                said(messages.goalHabitDaysSaid(widget.habit.daysSaid)),
              said(messages.goalHabitDaysHelp),
              _DayGrid(
                today: _today,
                days: _days,
                onToggle: (day) => setState(
                  () =>
                      _days.contains(day) ? _days.remove(day) : _days.add(day),
                ),
              ),
            ],
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              key: const ValueKey('goal-habit-days'),
              label: messages.goalHabitDays,
              leadingIcon: LottiIcons.add,
              variant: DesignSystemButtonVariant.tertiary,
              onPressed: () => setState(() => _showsDays = true),
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.spacing.step2,
          children: [
            heading(messages.goalHabitChecksOff),
            said(
              signals.isEmpty
                  ? messages.habitEditorManualRowTitle
                  : [
                      for (final signal in signals.signals)
                        [
                          signal.title ?? signal.id,
                          if (isMedicationDataType(signal.id) &&
                              signal.threshold != null)
                            NumberFormat.decimalPattern(
                              messages.localeName,
                            ).format(signal.threshold),
                        ].join(' '),
                    ].join(', '),
            ),
            Wrap(
              spacing: tokens.spacing.step3,
              runSpacing: tokens.spacing.step2,
              children: [
                DesignSystemButton(
                  key: const ValueKey('goal-habit-signals'),
                  label: messages.goalHabitPickSignals,
                  variant: DesignSystemButtonVariant.secondary,
                  onPressed: _pickSignals,
                ),
                if (medications)
                  DesignSystemButton(
                    key: const ValueKey('goal-habit-medications'),
                    label: messages.medicationTitle,
                    variant: DesignSystemButtonVariant.secondary,
                    onPressed: _pickMedications,
                  ),
              ],
            ),
          ],
        ),
        if (!(linked?.habit.isMedicine ?? false))
          SettingsSwitchRow(
            key: const ValueKey('goal-habit-medicine'),
            title: messages.habitMedicineLabel,
            subtitle: messages.habitMedicineDescription,
            value: _isMedicine,
            onChanged: (value) => setState(() => _isMedicine = value),
          ),
        DesignSystemModalActionBar(
          primary: DesignSystemButton(
            key: const ValueKey('goal-habit-save'),
            label: widget.saveLabel ?? messages.saveButtonLabel,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: linked == null && _name.text.trim().isEmpty
                ? null
                : _save,
          ),
          secondary: [
            if (widget.onRemove case final onRemove?)
              DesignSystemButton(
                key: const ValueKey('goal-habit-remove'),
                label: messages.deleteButton,
                variant: DesignSystemButtonVariant.danger,
                onPressed: () {
                  onRemove();
                  Navigator.of(context).pop();
                },
              ),
            DesignSystemButton(
              label: messages.cancelButton,
              variant: DesignSystemButtonVariant.quiet,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}

/// The last weeks up to today, a square a day, the [days] done filled in. It
/// opens on two weeks, or as far back as [days] reach.
class _DayGrid extends ConsumerStatefulWidget {
  const new({
    required this.today,
    required this.days,
    required this.onToggle,
  });

  final DateTime today;
  final Set<DateTime> days;
  final ValueChanged<DateTime> onToggle;

  @override
  ConsumerState<_DayGrid> createState() => _DayGridState();
}

class _DayGridState extends ConsumerState<_DayGrid> {
  late final DateTime _first = DateUtils.addDaysToDate(
    widget.today,
    1 - goalHabitBackfillDays,
  );
  late DateTime _from = [
    DateUtils.addDaysToDate(widget.today, -13),
    ...widget.days,
  ].reduce((a, b) => a.isBefore(b) ? a : b);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final narrow = DateFormat('EEEEE', locale);
    final spoken = DateFormat.MMMMEEEEd(locale);
    final range = DateFormat.MMMd(locale);
    final weekStart =
        ref.watch(firstDayOfWeekIndexProvider).value ??
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    // `weekday` is 1 to 7 from Monday; the index is 0 for Sunday.
    final start = DateUtils.addDaysToDate(
      _from,
      -((_from.weekday - weekStart) % DateTime.daysPerWeek),
    );
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final cells = [
      for (
        var day = start;
        !day.isAfter(widget.today);
        day = DateUtils.addDaysToDate(day, 1)
      )
        day,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step2,
      children: [
        Text(
          '${range.format(start)} – ${range.format(widget.today)}',
          style: caption,
        ),
        ExcludeSemantics(
          child: Row(
            spacing: tokens.spacing.step1,
            children: [
              for (final day in cells.take(DateTime.daysPerWeek))
                SizedBox(
                  width: tokens.spacing.step8,
                  child: Text(
                    narrow.format(day),
                    textAlign: TextAlign.center,
                    style: caption,
                  ),
                ),
            ],
          ),
        ),
        for (var week = 0; week < cells.length; week += DateTime.daysPerWeek)
          Row(
            spacing: tokens.spacing.step1,
            children: [
              for (final day in cells.skip(week).take(DateTime.daysPerWeek))
                CalendarDayCell(
                  key: ValueKey('goal-habit-day-${goalDayKey(day)}'),
                  data: DesignSystemCalendarDayCellData(
                    label: '${day.day}',
                    semanticsLabel: spoken.format(day),
                    type: widget.days.contains(day)
                        ? DesignSystemCalendarDayCellType.selected
                        : DesignSystemCalendarDayCellType.activeMonth,
                    selectionPosition:
                        DesignSystemCalendarDayCellSelectionPosition.standalone,
                    onPressed: day.isBefore(_first)
                        ? null
                        : () => widget.onToggle(day),
                  ),
                ),
            ],
          ),
        if (_from.isAfter(_first))
          DesignSystemButton(
            key: const ValueKey('goal-habit-days-earlier'),
            label: messages.goalHabitDaysEarlier,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: () => setState(() {
              final earlier = DateUtils.addDaysToDate(_from, -14);
              _from = earlier.isBefore(_first) ? _first : earlier;
            }),
          ),
      ],
    );
  }
}
