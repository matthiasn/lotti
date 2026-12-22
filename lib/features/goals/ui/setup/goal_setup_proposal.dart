import 'package:intl/intl.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/steppers/design_system_stepper.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The routine count a row starts from when the proposal had none.
const _defaultPerWeek = 3;

/// [measurement] in words, its numbers in the messages' language: as written,
/// or as they are said aloud when [spoken].
String goalSetupMeasurementText(
  AppLocalizations messages,
  GoalSetupMeasurement measurement, {
  bool spoken = false,
}) {
  final numbers = NumberFormat.decimalPattern(messages.localeName);
  final measure = switch (measurement.measure) {
    GoalSetupMeasure.bloodPressure => messages.goalSetupWatchBloodPressure,
    GoalSetupMeasure.weight => messages.goalFormHealthWeight,
    GoalSetupMeasure.steps => messages.goalChartStepsPerDay,
  };
  final value = measurement.target;
  if (value == null) return messages.goalSetupNoTarget(measure);
  final upper = numbers.format(value);
  final lower = measurement.lowerTarget;
  final target = switch (measurement.measure) {
    GoalSetupMeasure.weight => '$upper kg',
    GoalSetupMeasure.bloodPressure when lower != null =>
      spoken
          ? messages.goalSetupUpperOverLower(upper, numbers.format(lower))
          : '$upper/${numbers.format(lower)}',
    _ => upper,
  };
  return switch (measurement.direction) {
    GoalDirection.atMost => messages.goalSetupAtMost(measure, target),
    GoalDirection.atLeast => messages.goalSetupAtLeast(measure, target),
  };
}

/// What the coach proposes, to accept as it stands or change part by part:
/// *Yes, start* above the goal, its next step, what is counted each week,
/// what is watched and the promise, then what was said and is not in it.
/// Every row says whether its words are the user's. Nothing is saved before
/// *Yes, start*.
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
    String? origin(GoalSetupPart part, {required bool set}) => !set
        ? null
        : proposal.suggested.contains(part)
        ? messages.goalSetupMySuggestion
        : messages.goalSetupYouSaid;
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
                label: messages.goalSetupPartGoal,
                text: proposal.title,
                origin: origin(GoalSetupPart.title, set: true),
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
              _Part(
                key: const ValueKey('goal-setup-part-step'),
                label: messages.goalNextStepTitle,
                text: nextStep,
                origin: origin(
                  GoalSetupPart.nextStep,
                  set: proposal.nextStep.isNotEmpty,
                ),
                onTap: locked
                    ? null
                    : () => _editText(
                        context,
                        label: messages.goalNextStepTitle,
                        initial: proposal.nextStep,
                        onSave: (text) =>
                            onChanged(proposal.copyWith(nextStep: text)),
                      ),
              ),
              _Part(
                key: const ValueKey('goal-setup-part-routine'),
                label: messages.goalSetupPartRoutine,
                text: proposal.hasRoutine
                    ? '${proposal.routine} · '
                          '${messages.goalSetupTimesPerWeek(proposal.routinePerWeek)}'
                    : '',
                origin: origin(GoalSetupPart.routine, set: proposal.hasRoutine),
                onTap: locked ? null : () => _editRoutine(context),
              ),
              for (final measurement in proposal.measurements)
                _Part(
                  key: ValueKey(
                    'goal-setup-part-watch-${measurement.measure.name}',
                  ),
                  label: messages.goalSetupPartWatch,
                  text: goalSetupMeasurementText(messages, measurement),
                  origin: messages.goalSetupYouSaid,
                  onTap: locked
                      ? null
                      : () => _editMeasurement(context, measurement),
                ),
              _Part(
                key: const ValueKey('goal-setup-part-promise'),
                label: messages.goalPromiseTitle,
                text: proposal.hasPromise
                    ? '${proposal.promiseWhen}: ${proposal.promiseThen}'
                    : '',
                origin: origin(GoalSetupPart.promise, set: proposal.hasPromise),
                last: true,
                onTap: locked ? null : () => _editPromise(context),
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
            key: const ValueKey('goal-setup-not-included'),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: tokens.spacing.step2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  messages.goalSetupNotIncluded,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
              for (final words in proposal.notIncluded)
                Text(
                  words,
                  style: tokens.typography.styles.body.bodyMedium.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              if (!proposal.changesMedicine)
                Text(
                  messages.goalSetupNotIncludedHelp,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
            ],
          ),
      ],
    );
  }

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

  void _editRoutine(BuildContext context) => DsActionModal.show<void>(
    context: context,
    title: context.messages.goalSetupPartRoutine,
    builder: (_) => _RoutineForm(
      name: proposal.routine,
      perWeek: proposal.hasRoutine ? proposal.routinePerWeek : _defaultPerWeek,
      canRemove: proposal.hasRoutine,
      onSave: (name, perWeek) => onChanged(
        proposal.copyWith(
          routine: name,
          routinePerWeek: name.isEmpty ? 0 : perWeek,
        ),
      ),
    ),
  );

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

/// One part of the proposal: its name and [origin] over its words, and a
/// pencil. An empty part reads *Not set*.
class _Part extends StatelessWidget {
  const new({
    required this.label,
    required this.text,
    required this.onTap,
    this.origin,
    this.last = false,
    super.key,
  });

  final String label;
  final String text;

  /// Whose words [text] is; null while there is none.
  final String? origin;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final shown = text.isEmpty ? messages.goalSetupNotSet : text;
    final caption = [label, ?origin].join(' · ');
    return Semantics(
      button: true,
      enabled: onTap != null,
      excludeSemantics: true,
      label: messages.goalSetupChangePart(caption, shown),
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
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
                      Text(
                        caption,
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                      Text(
                        shown,
                        style: tokens.typography.styles.body.bodyMedium
                            .copyWith(
                              color: text.isEmpty
                                  ? tokens.colors.text.mediumEmphasis
                                  : tokens.colors.text.highEmphasis,
                            ),
                      ),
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

/// What is counted each week: what the user does, and how often.
class _RoutineForm extends StatefulWidget {
  const new({
    required this.name,
    required this.perWeek,
    required this.canRemove,
    required this.onSave,
  });

  final String name;
  final int perWeek;
  final bool canRemove;

  /// An empty name takes the routine away.
  final void Function(String name, int perWeek) onSave;

  @override
  State<_RoutineForm> createState() => _RoutineFormState();
}

class _RoutineFormState extends State<_RoutineForm> {
  late final _name = TextEditingController(text: widget.name)
    ..addListener(() => setState(() {}));
  late int _perWeek = widget.perWeek;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close(String name) {
    widget.onSave(name, _perWeek);
    Navigator.of(context).pop();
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
          key: const ValueKey('goal-setup-routine-name'),
          controller: _name,
          label: messages.goalSetupRoutineName,
          minLines: 1,
          growWithContent: true,
        ),
        SizedBox(height: tokens.spacing.step4),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DesignSystemStepper(
            label: messages.goalSetupTimesPerWeek(_perWeek),
            decrementTooltip: messages.goalSetupLessOften,
            incrementTooltip: messages.goalSetupMoreOften,
            decrementKey: const ValueKey('goal-setup-routine-less'),
            incrementKey: const ValueKey('goal-setup-routine-more'),
            onDecrement: _perWeek > 1 ? () => setState(() => _perWeek--) : null,
            onIncrement: _perWeek < 7 ? () => setState(() => _perWeek++) : null,
          ),
        ),
        SizedBox(height: tokens.spacing.step5),
        DesignSystemModalActionBar(
          primary: DesignSystemButton(
            key: const ValueKey('goal-setup-routine-save'),
            label: messages.saveButtonLabel,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: _name.text.trim().isEmpty
                ? null
                : () => _close(_name.text.trim()),
          ),
          secondary: [
            if (widget.canRemove)
              DesignSystemButton(
                key: const ValueKey('goal-setup-routine-remove'),
                label: messages.deleteButton,
                variant: DesignSystemButtonVariant.danger,
                onPressed: () => _close(''),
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
    return value != null && value > 0 ? value : null;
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
