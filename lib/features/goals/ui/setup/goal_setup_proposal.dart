import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_words.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/ui/goal_habit_sheet.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The weekly count a habit the user adds starts from.
const _defaultPerWeek = 3;

/// What the coach proposes, to accept as it stands or change part by part:
/// *Yes, start* above the goal, the habits it counts with how often and the
/// days already done, its next step, what is watched and the promise, then
/// what is only remembered. A part that is the coach's idea says so; what is
/// not there is offered, not shown empty. Nothing is saved before *Yes,
/// start*.
class GoalSetupProposalView extends StatelessWidget {
  const new({
    required this.proposal,
    required this.saving,
    required this.saveFailed,
    required this.onAccept,
    required this.onChanged,
    super.key,
  });

  final GoalSetupProposal proposal;
  final bool saving;

  /// The last *Yes, start* did not land; the button tries again. The parts
  /// are fixed from then on, since some of them may already be written.
  final bool saveFailed;
  final VoidCallback onAccept;
  final ValueChanged<GoalSetupProposal> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final locked = saving || saveFailed;
    final due = proposal.nextStepDue;
    final nextStep = [
      proposal.nextStep,
      if (due != null)
        DateFormat.MMMEd(
          Localizations.localeOf(context).toLanguageTag(),
        ).format(due),
    ].join(' · ');
    String label(String name, GoalSetupPart part) => [
      name,
      if (proposal.suggested.contains(part)) messages.goalSetupMySuggestion,
    ].join(' · ');
    void editNextStep() => _editText(
      context,
      label: messages.goalNextStepTitle,
      initial: proposal.nextStep,
      onSave: (text) => onChanged(proposal.copyWith(nextStep: text)),
    );
    Widget add(String key, String label, VoidCallback onPressed) =>
        DesignSystemButton(
          key: ValueKey(key),
          label: label,
          leadingIcon: LottiIcons.add,
          variant: DesignSystemButtonVariant.tertiary,
          onPressed: locked ? null : onPressed,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step4,
      children: [
        // Before the button: what it leaves out has to be read first.
        if (proposal.changesMedicine)
          DesignSystemInlineCallout(
            key: const ValueKey('goal-setup-medicine'),
            icon: LottiIcons.warning,
            tone: tokens.colors.alert.warning.defaultColor,
            text: messages.goalSetupMedicineCaution,
            announce: true,
          ),
        DesignSystemButton(
          key: const ValueKey('goal-setup-start'),
          label: saveFailed
              ? messages.goalSetupTryAgain
              : messages.goalSetupStart,
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          isLoading: saving,
          onPressed: saving ? null : onAccept,
        ),
        if (saveFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              messages.goalSetupSaveFailed,
              key: const ValueKey('goal-setup-save-failed'),
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.alert.error.defaultColor,
              ),
            ),
          ),
        DesignSystemSectionCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Part(
                key: const ValueKey('goal-setup-part-goal'),
                label: label(messages.goalSetupPartGoal, GoalSetupPart.title),
                text: proposal.title,
                onTap: locked
                    ? null
                    : () => _editText(
                        context,
                        label: messages.goalSetupPartGoal,
                        initial: proposal.title,
                        required: true,
                        onSave: (text) =>
                            onChanged(proposal.copyWith(title: text)),
                      ),
              ),
              for (final (index, habit) in proposal.habits.indexed)
                _Part(
                  key: ValueKey('goal-setup-part-habit-$index'),
                  // One heading for all of them.
                  label: index == 0 ? messages.goalSetupHabits : null,
                  text: habit.title,
                  details: goalHabitDetails(messages, habit),
                  onTap: locked ? null : () => _editHabit(context, index),
                ),
              if (proposal.nextStep.isNotEmpty)
                _Part(
                  key: const ValueKey('goal-setup-part-step'),
                  label: label(
                    messages.goalNextStepTitle,
                    GoalSetupPart.nextStep,
                  ),
                  text: nextStep,
                  onTap: locked ? null : editNextStep,
                ),
              for (final measurement in proposal.measurements)
                _Part(
                  key: ValueKey(
                    'goal-setup-part-watch-${measurement.measure.name}',
                  ),
                  label: messages.goalSetupPartWatch,
                  text: goalSetupMeasurementText(messages, measurement),
                  onTap: locked
                      ? null
                      : () => _editMeasurement(context, measurement),
                ),
              if (proposal.hasPromise)
                _Part(
                  key: const ValueKey('goal-setup-part-promise'),
                  label: label(
                    messages.goalPromiseTitle,
                    GoalSetupPart.promise,
                  ),
                  text: '${proposal.promiseWhen}: ${proposal.promiseThen}',
                  onTap: locked ? null : () => _editPromise(context),
                ),
              Padding(
                padding: EdgeInsets.all(tokens.spacing.step3),
                child: Wrap(
                  spacing: tokens.spacing.step2,
                  runSpacing: tokens.spacing.step2,
                  children: [
                    add(
                      'goal-setup-add-habit',
                      messages.goalHabitAdd,
                      () => _addHabit(context),
                    ),
                    if (proposal.nextStep.isEmpty)
                      add(
                        'goal-setup-add-step',
                        messages.goalNextStepAdd,
                        editNextStep,
                      ),
                    if (!proposal.hasPromise)
                      add(
                        'goal-setup-add-promise',
                        messages.goalPromiseAdd,
                        () => _editPromise(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!saveFailed)
          Text(
            messages.goalSetupPartsHint,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        if (proposal.notIncluded.isNotEmpty)
          Column(
            key: const ValueKey('goal-setup-remembered'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  messages.goalSetupAlsoRemember,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
              for (final words in proposal.notIncluded)
                Row(
                  spacing: tokens.spacing.step3,
                  children: [
                    Expanded(
                      child: Text(
                        proposal.reworded.contains(words)
                            ? '$words · ${messages.goalSetupMySuggestion}'
                            : words,
                        style: tokens.typography.styles.body.bodyMedium
                            .copyWith(
                              color: tokens.colors.text.mediumEmphasis,
                            ),
                      ),
                    ),
                    // What was said about changing medicine is never turned
                    // into something to do.
                    if (!proposal.changesMedicine)
                      DesignSystemButton(
                        label: messages.goalSetupMakeHabit,
                        semanticsLabel:
                            '${messages.goalSetupMakeHabit}: $words',
                        variant: DesignSystemButtonVariant.tertiary,
                        size: DesignSystemButtonSize.dense,
                        onPressed: locked
                            ? null
                            : () => _addHabit(context, from: words),
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  void _editHabit(BuildContext context, int index) => showGoalHabitSheet(
    context,
    habit: proposal.habits[index],
    onSave: (habit) => onChanged(
      proposal.copyWith(habits: [...proposal.habits]..[index] = habit),
    ),
    onRemove: () => onChanged(
      proposal.copyWith(habits: [...proposal.habits]..removeAt(index)),
    ),
  );

  /// Adds a habit, starting [from] something the user said that was only
  /// going to be remembered.
  void _addHabit(BuildContext context, {String from = ''}) =>
      showGoalHabitSheet(
        context,
        habit: GoalHabitProposal(title: from, perWeek: _defaultPerWeek),
        onSave: (habit) => onChanged(
          proposal.copyWith(
            habits: [...proposal.habits, habit],
            notIncluded: [
              for (final words in proposal.notIncluded)
                if (words != from) words,
            ],
          ),
        ),
      );

  void _editMeasurement(
    BuildContext context,
    GoalSetupMeasurement measurement,
  ) {
    void replaceWith(GoalSetupMeasurement? changed) => onChanged(
      proposal.copyWith(
        measurements: [
          for (final other in proposal.measurements)
            if (other.measure != measurement.measure) other else ?changed,
        ],
      ),
    );
    DsActionModal.show<void>(
      context: context,
      title: context.messages.goalSetupPartWatch,
      builder: (_) => _MeasurementForm(
        measurement: measurement,
        onSave: replaceWith,
        onRemove: () => replaceWith(null),
      ),
    );
  }

  void _editPromise(BuildContext context) => DsActionModal.show<void>(
    context: context,
    title: context.messages.goalPromiseTitle,
    builder: (_) => GoalPromiseForm(
      initialWhen: proposal.promiseWhen,
      initialThen: proposal.promiseThen,
      onSave: (when, then) async {
        onChanged(
          proposal.copyWith(
            promiseWhen: when.trim(),
            promiseThen: then.trim(),
          ),
        );
        return true;
      },
      onRemove: proposal.hasPromise
          ? () async {
              onChanged(proposal.copyWith(promiseWhen: '', promiseThen: ''));
              return true;
            }
          : null,
    ),
  );
}

void _editText(
  BuildContext context, {
  required String label,
  required String initial,
  required ValueChanged<String> onSave,
  bool required = false,
}) => DsActionModal.show<void>(
  context: context,
  title: label,
  builder: (_) => _TextForm(
    label: label,
    initial: initial,
    required: required,
    onSave: onSave,
  ),
);

/// One part of the proposal: its [label], its words, and [details] under
/// them, with a pencil.
class _Part extends StatelessWidget {
  const new({
    required this.text,
    required this.onTap,
    this.label,
    this.details,
    super.key,
  });

  final String? label;
  final String text;
  final String? details;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      excludeSemantics: true,
      label: messages.goalSetupChangePart(
        label ?? messages.goalHabitTitle,
        [text, ?details].join(' · '),
      ),
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: tokens.colors.decorative.level01),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.cardPadding),
            child: Row(
              spacing: tokens.spacing.step4,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: tokens.spacing.step1,
                    children: [
                      if (label case final label?) Text(label, style: caption),
                      Text(
                        text,
                        style: tokens.typography.styles.body.bodyMedium
                            .copyWith(color: tokens.colors.text.highEmphasis),
                      ),
                      if (details case final details? when details.isNotEmpty)
                        Text(details, style: caption),
                    ],
                  ),
                ),
                Icon(
                  LottiIcons.edit,
                  size: tokens.spacing.step5,
                  color: tokens.colors.interactive.enabled,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A sheet's one field with Save and Cancel; [required] keeps Save off
/// while the field is empty.
class _TextForm extends StatefulWidget {
  const new({
    required this.label,
    required this.initial,
    required this.required,
    required this.onSave,
  });

  final String label;
  final String initial;
  final bool required;
  final ValueChanged<String> onSave;

  @override
  State<_TextForm> createState() => _TextFormState();
}

class _TextFormState extends State<_TextForm> {
  late final _text = TextEditingController(text: widget.initial)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextarea(
          key: const ValueKey('goal-setup-part-text'),
          controller: _text,
          minLines: 2,
          growWithContent: true,
          semanticsLabel: widget.label,
        ),
        SizedBox(height: tokens.spacing.step5),
        DesignSystemModalActionBar(
          primary: DesignSystemButton(
            key: const ValueKey('goal-setup-part-save'),
            label: messages.saveButtonLabel,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: widget.required && _text.text.trim().isEmpty
                ? null
                : () {
                    widget.onSave(_text.text.trim());
                    Navigator.of(context).pop();
                  },
          ),
          secondary: [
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

/// The target of one [measurement]: a number, two for blood pressure. Save
/// waits until they make sense.
class _MeasurementForm extends StatefulWidget {
  const new({
    required this.measurement,
    required this.onSave,
    required this.onRemove,
  });

  final GoalSetupMeasurement measurement;
  final ValueChanged<GoalSetupMeasurement> onSave;
  final VoidCallback onRemove;

  @override
  State<_MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<_MeasurementForm> {
  final _target = TextEditingController();
  final _lower = TextEditingController();
  var _filled = false;

  NumberFormat get _numbers =>
      NumberFormat.decimalPattern(context.messages.localeName);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    for (final (field, value) in [
      (_target, widget.measurement.target),
      (_lower, widget.measurement.lowerTarget),
    ]) {
      field
        ..text = value == null ? '' : _numbers.format(value)
        ..addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _target.dispose();
    _lower.dispose();
    super.dispose();
  }

  num? _value(TextEditingController field) {
    final value = _numbers.tryParse(field.text.trim());
    // "∞" parses, and no goal can hold it.
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final measurement = widget.measurement;
    final isPressure = measurement.measure == GoalSetupMeasure.bloodPressure;
    final target = _value(_target);
    final lower = _value(_lower);
    final valid =
        target != null &&
        (!isPressure ||
            _lower.text.trim().isEmpty ||
            (lower != null && lower < target));
    void close(VoidCallback act) {
      act();
      Navigator.of(context).pop();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          key: const ValueKey('goal-setup-target'),
          controller: _target,
          label: switch (measurement.measure) {
            GoalSetupMeasure.bloodPressure => messages.goalSetupTargetUpper,
            GoalSetupMeasure.weight => messages.goalSetupTargetKilograms,
            GoalSetupMeasure.steps => messages.goalChartStepsPerDay,
          },
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        if (isPressure) ...[
          SizedBox(height: tokens.spacing.step4),
          DesignSystemTextInput(
            key: const ValueKey('goal-setup-target-lower'),
            controller: _lower,
            label: messages.goalSetupTargetLower,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
        SizedBox(height: tokens.spacing.step5),
        DesignSystemModalActionBar(
          primary: DesignSystemButton(
            key: const ValueKey('goal-setup-target-save'),
            label: messages.saveButtonLabel,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: !valid
                ? null
                : () => close(
                    () => widget.onSave(
                      GoalSetupMeasurement(
                        measure: measurement.measure,
                        target: target,
                        lowerTarget: isPressure ? lower : null,
                        direction: measurement.direction,
                      ),
                    ),
                  ),
          ),
          secondary: [
            DesignSystemButton(
              key: const ValueKey('goal-setup-target-remove'),
              label: messages.deleteButton,
              variant: DesignSystemButtonVariant.danger,
              onPressed: () => close(widget.onRemove),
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
