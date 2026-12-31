/// The parts every route uses: the page frame, the plan's rows with their
/// open choices, the habit sheet, the simulated microphone and the sheet that
/// says what was sent.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/steppers/design_system_stepper.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/features/habits/ui/widgets/editor/habit_signal_picker.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

import 'coach.dart';
import 'plan.dart';
import 'recipes.dart';
import 'session.dart';

/// The widest a page's column gets on a desktop window.
const _columnWidth = 600.0;

extension ProtoStyle on BuildContext {
  TextStyle get quiet => designTokens.typography.styles.body.bodySmall.copyWith(
    color: designTokens.colors.text.mediumEmphasis,
  );
  TextStyle get plain => designTokens.typography.styles.body.bodyMedium
      .copyWith(color: designTokens.colors.text.highEmphasis);
  TextStyle get strong => designTokens.typography.styles.subtitle.subtitle1
      .copyWith(color: designTokens.colors.text.highEmphasis);
}

class ProtoPage extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.session,
    this.bottom,
    this.controller,
    this.leave = LottiIcons.close,
    this.onLeave,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// Set to offer "Coach sees" in the header.
  final Session? session;
  final Widget? bottom;
  final ScrollController? controller;
  final IconData leave;

  /// Replaces leaving the page.
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    // With large text a fixed bar would hide what it is about.
    final fixedBar = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final gutter = EdgeInsets.symmetric(horizontal: tokens.spacing.step5);
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _columnWidth),
            child: Column(
              children: [
                Padding(
                  padding: gutter.copyWith(top: tokens.spacing.step3),
                  child: Row(
                    children: [
                      Expanded(child: Text(title, style: context.quiet)),
                      if (session case final session?)
                        DesignSystemButton(
                          label: 'Coach sees',
                          leadingIcon: LottiIcons.lock,
                          variant: DesignSystemButtonVariant.quiet,
                          onPressed: () => showSent(context, session),
                        ),
                      if (Navigator.of(context).canPop())
                        DesignSystemIconAction(
                          icon: leave,
                          tooltip: leave == LottiIcons.close ? 'Close' : 'Back',
                          onPressed:
                              onLeave ?? () => Navigator.of(context).pop(),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: gutter.copyWith(
                      top: tokens.spacing.step5,
                      bottom: tokens.spacing.step7,
                    ),
                    children: [
                      ...children,
                      if (!fixedBar) ...[const Gap(), ?bottom],
                    ],
                  ),
                ),
                if (bottom case final bottom? when fixedBar)
                  Padding(
                    padding: EdgeInsets.all(tokens.spacing.step4),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Gap extends StatelessWidget {
  const new([this.steps = 5, Key? key]) : super(key: key);

  final int steps;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    return SizedBox(
      height: switch (steps) {
        2 => spacing.step2,
        3 => spacing.step3,
        4 => spacing.step4,
        6 => spacing.step6,
        7 => spacing.step7,
        _ => spacing.step5,
      },
    );
  }
}

class Heading extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.designTokens.typography.styles.heading.heading3,
    ),
  );
}

/// One question with its answers, where it comes up. Nothing is chosen for
/// the user.
class Choice extends StatelessWidget {
  const new({required this.question, required this.answers, super.key});

  final String question;
  final Map<String, VoidCallback> answers;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: context.plain),
        const Gap(3),
        Wrap(
          spacing: spacing.step3,
          runSpacing: spacing.step3,
          children: [
            for (final answer in answers.entries)
              DesignSystemButton(
                label: answer.key,
                variant: DesignSystemButtonVariant.outlined,
                size: DesignSystemButtonSize.medium,
                onPressed: answer.value,
              ),
          ],
        ),
      ],
    );
  }
}

/// The choice only the user can make about [habit], or null when there is
/// none left. [then] runs after it, with the words of the answer.
({String question, Map<String, VoidCallback> answers})? choiceFor(
  Session session,
  PlanHabit habit, {
  void Function(String question, String answer)? then,
}) {
  final plan = session.plan;
  VoidCallback pick(String question, String answer, VoidCallback change) => () {
    session.edit((_) => change());
    then?.call(question, answer);
  };
  if (plan.asksWhichHabit(habit, session.phone)) {
    final match = plan.matches(habit, session.phone).first;
    final name = match.habit.name;
    final lately = match.doneLately == 0
        ? ''
        : ', done on ${match.doneLately} of the last 28 days';
    final question = 'You already have “$name”$lately. Is it the same habit?';
    final yes = 'Yes, use “$name”';
    const no = 'No, make a new one';
    return (
      question: question,
      answers: {
        yes: pick(question, yes, () => habit.habitId = match.habit.id),
        no: pick(question, no, () => habit.asNew = true),
      },
    );
  }
  return null;
}

/// The habit's details in the order they matter: how often, when, how much.
String habitLine(PlanHabit habit) => [
  if (habit.suggestedCount)
    '${oftenWords(habit)}, my suggestion'
  else
    oftenWords(habit),
  ?habit.moment,
  if (habit.amount case final amount?)
    if (habit.wholeAmount)
      'done at $amount ${habit.unit}'
    else
      'aim for $amount ${habit.unit}, every bit counts',
].join(' · ');

/// One habit of the plan, with its open choice in the row itself.
class HabitRow extends StatelessWidget {
  const new({required this.session, required this.habit, super.key});

  final Session session;
  final PlanHabit habit;

  /// A picked habit has no moment yet, and a named obstacle calls for a new
  /// one. One habit is asked about at a time, and it never blocks the start.
  bool get _asksWhen {
    final plan = session.plan;
    return (session.picked || plan.obstacle != null) &&
        !plan.askedWhen &&
        habit ==
            plan.habits
                .where((own) => own.moment == null && own.moments.isNotEmpty)
                .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final phone = session.phone;
    final kept = [
      for (final own in phone.habits)
        if (own.id == habit.habitId) own.name,
    ].firstOrNull;
    final number = [
      for (final own in phone.measurables)
        if (own.id == habit.numberId) own.displayName,
    ].firstOrNull;
    final choice = choiceFor(session, habit);
    final notes = [
      if (kept != null)
        'Goes on from “$kept”, with its ${phone.total(habit.habitId!)} times so far',
      if (habit.days.isNotEmpty) '${dayWords(habit.days)} already count',
      if (habit.amount != null && number != null) 'Number kept in “$number”',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.title, style: context.strong),
                  Text(habitLine(habit), style: context.plain),
                ],
              ),
            ),
            DesignSystemIconAction(
              icon: LottiIcons.edit,
              tooltip: 'Change ${habit.title}',
              onPressed: () => editHabit(context, session, habit),
            ),
          ],
        ),
        for (final note in notes) Text(note, style: context.quiet),
        if (choice != null) ...[
          const Gap(4),
          Choice(question: choice.question, answers: choice.answers),
        ] else if (_asksWhen) ...[
          const Gap(4),
          Choice(
            question: session.plan.obstacle == null
                ? 'When does it fit into your day?'
                : betterMoment(habit),
            answers: {
              for (final moment in habit.moments)
                moment: () => session.edit((_) => habit.moment = moment),
              'I’ll see': () => session.edit((plan) => plan.askedWhen = true),
            },
          ),
        ],
      ],
    );
  }
}

/// What follows from an obstacle: not a note, but another moment.
String betterMoment(PlanHabit habit) =>
    'Then let us find a better moment for “${habit.title}”.'
    ' When suits you?';

/// What helps a habit of doing without more than a time of day does.
({String question, Map<String, VoidCallback> answers}) cravingChoice(
  Session session, {
  void Function(String question, String answer)? then,
}) {
  const question = 'What will you do when the craving comes?';
  const unsure = 'I don’t know yet';
  return (
    question: question,
    answers: {
      for (final own in ['I eat an apple', 'I drink some tea', unsure])
        own: () {
          session.edit(
            (plan) => own == unsure
                ? plan.askedWhen = true
                : (plan
                    ..promiseWhen = 'When the craving comes'
                    ..promiseThen = own),
          );
          then?.call(question, own);
        },
    },
  );
}

/// The whole plan with everything in it open to change.
class PlanCard extends StatelessWidget {
  const new(this.session, {super.key});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final plan = session.plan;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  plan.title.isEmpty ? 'Your goal' : plan.title,
                  style:
                      context.designTokens.typography.styles.heading.heading3,
                ),
              ),
              DesignSystemIconAction(
                icon: LottiIcons.edit,
                tooltip: 'Change the goal’s name',
                onPressed: () async {
                  final title = await askWords(
                    context,
                    'Your goal',
                    plan.title,
                  );
                  if (title != null) session.edit((p) => p.title = title);
                },
              ),
            ],
          ),
          for (final habit in plan.habits) ...[
            const _Line(),
            HabitRow(
              key: ValueKey(habit.title),
              session: session,
              habit: habit,
            ),
          ],
          if (plan.promiseThen case final then?) ...[
            const _Line(),
            Text('${plan.promiseWhen}:', style: context.quiet),
            Text(then, style: context.strong),
          ] else if (session.picked &&
              !plan.askedWhen &&
              plan.openChoices(session.phone) == 0 &&
              plan.habits.any((habit) => habit.avoids)) ...[
            const _Line(),
            Choice(
              question: cravingChoice(session).question,
              answers: cravingChoice(session).answers,
            ),
          ],
          const _Line(),
          Wrap(
            children: [
              DesignSystemButton(
                label: 'Add a habit',
                leadingIcon: LottiIcons.add,
                variant: DesignSystemButtonVariant.tertiary,
                onPressed: () => addHabit(context, session),
              ),
              if (session.canUndo)
                DesignSystemButton(
                  label: 'Undo last change',
                  leadingIcon: LottiIcons.undo,
                  variant: DesignSystemButtonVariant.tertiary,
                  onPressed: session.undo,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.designTokens.spacing.step4),
    child: Divider(
      height: BorderWidths.hairline,
      color: context.designTokens.colors.decorative.level01,
    ),
  );
}

/// What starting makes, said before it is made, and the button that does it.
class StartBlock extends StatelessWidget {
  const new({required this.session, required this.onStart, super.key});

  final Session session;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final plan = session.plan;
    final open = plan.openChoices(session.phone);
    final made = plan.habits.where((habit) => habit.habitId == null).length;
    final kept = plan.habits.length - made;
    final numbers = plan.habits
        .where((habit) => habit.amount != null && habit.numberId == null)
        .length;
    final phone = session.phone;
    // Only days that are not marked yet.
    final days = plan.habits.fold(
      0,
      (sum, habit) =>
          sum +
          habit.days
              .where((day) => !phone.doneOn(habit.habitId ?? '', day))
              .length,
    );
    String count(int n, String one) => '$n $one${n == 1 ? '' : 's'}';
    final makes = [
      if (made > 0) 'makes ${count(made, 'habit')}',
      if (numbers > 0) 'starts ${count(numbers, 'number')}',
      if (kept > 0) 'goes on with ${count(kept, 'habit')} you have',
      if (days > 0) 'marks ${count(days, 'day')} done',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          plan.habits.isEmpty
              ? 'Add a habit to start.'
              : open > 0
              ? 'Nothing is made before you start.'
              : 'This ${makes.join(', ')}. You can undo it.',
          style: context.quiet,
        ),
        const Gap(3),
        DesignSystemButton(
          key: const ValueKey('start'),
          label: open > 0 ? 'One question left above' : 'Start this goal',
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: open > 0 || plan.habits.isEmpty ? null : onStart,
        ),
      ],
    );
  }
}

/// The app's chat input on a simulated microphone, which hears the example's
/// next line. Typing works as in the app.
class VoiceBar extends StatefulWidget {
  const new({
    required this.session,
    required this.hint,
    this.onSay,
    super.key,
  });

  final Session session;
  final String hint;
  final ValueChanged<String>? onSay;

  @override
  State<VoiceBar> createState() => _VoiceBarState();
}

class _VoiceBarState extends State<VoiceBar> {
  final _words = TextEditingController();
  final List<double> _levels = [];
  Timer? _take;

  @override
  void dispose() {
    _take?.cancel();
    _words.dispose();
    super.dispose();
  }

  void _say(String words) {
    if (words.trim().isEmpty) return;
    _words.clear();
    (widget.onSay ?? widget.session.say)(words);
  }

  void _record() {
    _levels.clear();
    setState(() {
      _take = Timer.periodic(const Duration(milliseconds: 80), (timer) {
        setState(() {
          _levels.add(0.35 + 0.3 * math.sin(timer.tick * 0.9).abs());
        });
      });
    });
  }

  void _stop({required bool keep}) {
    _take?.cancel();
    setState(() => _take = null);
    if (keep) _say(widget.session.nextLine);
  }

  @override
  Widget build(BuildContext context) => DesignSystemChatInput(
    controller: _words,
    hintText: widget.hint,
    helperText: 'Goes to your AI coach',
    showKeyboardHint: false,
    phase: _take == null
        ? DesignSystemChatInputPhase.compose
        : DesignSystemChatInputPhase.recording,
    levels: _levels,
    elapsed: Duration(milliseconds: 80 * _levels.length),
    busyText: widget.session.thinking ? 'One moment' : null,
    errorText: widget.session.failedWords == null
        ? null
        : 'I could not reach your coach. Your words are kept on this phone.',
    onRetry: widget.session.failedWords == null
        ? null
        : () => _say(widget.session.failedWords!),
    onSend: () => _say(_words.text),
    onStartRecording: _record,
    onCancelRecording: () => _stop(keep: false),
    onFinishRecording: () => _stop(keep: true),
  );
}

/// Lets the user choose which measurables the coach sees; none is ticked for
/// them, and only the ticked ones are ever sent, by name and unit.
class ShowNumbersButton extends StatelessWidget {
  const new(this.session, {super.key});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final names = [
      for (final measurable in session.phone.measurables)
        if (session.shown.contains(measurable.id)) measurable.displayName,
    ];
    if (session.phone.measurables.isEmpty) return const SizedBox.shrink();
    return DesignSystemButton(
      label: names.isEmpty ? 'Share my numbers' : 'Shared: ${names.join(', ')}',
      leadingIcon: LottiIcons.measure,
      variant: DesignSystemButtonVariant.tertiary,
      onPressed: () => shareNumbers(context, session),
    );
  }
}

Future<void> shareNumbers(BuildContext context, Session session) =>
    ModalUtils.showSinglePageModal<void>(
      context: context,
      padding: EdgeInsets.zero,
      builder: (_) => HabitSignalPicker(
        measurables: session.phone.measurables,
        workoutTypes: const [],
        offersHealth: false,
        title: 'Share my numbers',
        help: 'Only the ones you pick are sent, by name and unit. What you recorded stays on this phone.',
        selected: {
          for (final id in session.shown) (HabitSignalKind.measurable, id),
        },
        onToggle: (_, id, {required selected}) =>
            session.show(id, shown: selected),
      ),
    );

/// What the real app would have sent, word for word, and the one place to
/// share more.
Future<void> showSent(BuildContext context, Session session) =>
    ModalUtils.showSinglePageModal<void>(
      context: context,
      title: 'What your coach sees',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.sent.isEmpty
                ? 'Nothing yet. Everything so far happened on this phone.'
                : 'This, and nothing else:',
            style: context.plain,
          ),
          for (final request in session.sent) ...[
            const Gap(4),
            Text('“${request.words}”', style: context.plain),
            if (request.measurables.isNotEmpty)
              Text(
                'Numbers you picked: ${request.measurables.join(', ')}',
                style: context.quiet,
              ),
          ],
          if (session.phone.measurables.isNotEmpty) ...[
            const Gap(4),
            DesignSystemButton(
              label: 'Share my numbers',
              leadingIcon: LottiIcons.measure,
              variant: DesignSystemButtonVariant.secondary,
              onPressed: () {
                Navigator.of(sheet).pop();
                unawaited(shareNumbers(context, session));
              },
            ),
          ],
          const Gap(6),
          Text('Never sent', style: context.strong),
          Text(
            'The habits you have, what you recorded, and the numbers you did not pick. They are compared with your plan on this phone.',
            style: context.quiet,
          ),
          const Gap(6),
          Text(
            'This prototype has no coach behind it and sends nothing at all.',
            style: context.quiet,
          ),
        ],
      ),
    );

/// Asks for a few words; null when the user leaves without any.
Future<String?> askWords(BuildContext context, String title, String initial) {
  var words = initial;
  final controller = TextEditingController(text: initial);
  void done(BuildContext context) => Navigator.of(
    context,
  ).pop(words.trim().isEmpty ? null : words.trim());
  return ModalUtils.showSinglePageModal<String>(
    context: context,
    title: title,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          key: const ValueKey('words'),
          controller: controller,
          autofocus: true,
          semanticsLabel: title,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (value) => words = value,
          onSubmitted: (_) => done(context),
        ),
        const Gap(),
        DesignSystemButton(
          label: 'Save',
          size: DesignSystemButtonSize.large,
          onPressed: () => done(context),
        ),
      ],
    ),
  );
}

/// Adds a ready-made habit, or one in the user's own words.
Future<void> addHabit(BuildContext context, Session session) async {
  final picked = await ModalUtils.showSinglePageModal<PlanHabit>(
    context: context,
    title: 'Add a habit',
    builder: (sheet) => Column(
      children: [
        for (final recipe in recipes)
          for (final habit in recipe.habits)
            if (!session.plan.habits.any((own) => own.title == habit.title))
              DesignSystemSelectionRow(
                title: habit.title,
                subtitle: habitLine(habit.toHabit()),
                leading: Icon(recipe.icon, size: IconSizes.m),
                type: DesignSystemSelectionRowType.action,
                onTap: () => Navigator.of(sheet).pop(habit.toHabit()),
              ),
        DesignSystemSelectionRow(
          title: 'Something else',
          leading: const Icon(LottiIcons.edit, size: IconSizes.m),
          type: DesignSystemSelectionRowType.action,
          onTap: () async {
            final title = await askWords(sheet, 'What will you do?', '');
            if (title != null && sheet.mounted) {
              Navigator.of(sheet).pop(ownHabit(title));
            }
          },
        ),
      ],
    ),
  );
  if (picked != null) session.edit((plan) => plan.habits.add(picked));
}

PlanHabit ownHabit(String title) => PlanHabit(
  title: title,
  moments: const ['In the morning', 'After lunch', 'After dinner'],
  suggestedCount: true,
);

/// Everything about one habit. The name, how often and when come first; the
/// rest waits behind "More".
Future<void> editHabit(
  BuildContext context,
  Session session,
  PlanHabit habit,
) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: 'Habit',
  builder: (_) => _HabitForm(session: session, habit: habit),
);

class _HabitForm extends StatefulWidget {
  const new({required this.session, required this.habit});

  final Session session;
  final PlanHabit habit;

  @override
  State<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<_HabitForm> {
  late final PlanHabit _draft = widget.habit.copy();
  late final _title = TextEditingController(text: _draft.title);
  late final _small = TextEditingController(text: _draft.small);
  late final _amount = TextEditingController(text: '${_draft.amount ?? ''}');
  bool _more = false;

  @override
  void dispose() {
    _title.dispose();
    _small.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final small = _small.text.trim();
    final amount = num.tryParse(_amount.text.trim());
    _draft
      ..title = title.isEmpty ? _draft.title : title
      ..small = small.isEmpty ? null : small
      ..amount = amount != null && amount > 0 ? amount : null;
    if (_draft.unit.isEmpty) _draft.unit = 'times';
    if (_draft.perWeek != widget.habit.perWeek) _draft.suggestedCount = false;
    widget.session.edit((plan) {
      final at = plan.habits.indexOf(widget.habit);
      if (at >= 0) plan.habits[at] = _draft;
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final phone = widget.session.phone;
    Widget chips(Iterable<Widget> children) => Wrap(
      spacing: spacing.step3,
      runSpacing: spacing.step3,
      children: children.toList(),
    );
    Widget chip(String label, VoidCallback onTap, {required bool selected}) =>
        DesignSystemChip(
          label: label,
          selected: selected,
          size: DesignSystemChipSize.pillTouch,
          onPressed: () => setState(onTap),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          controller: _title,
          label: 'What you do',
          textCapitalization: TextCapitalization.sentences,
        ),
        const Gap(),
        Text('How often', style: context.strong),
        const Gap(3),
        if (_draft.weekdays.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: DesignSystemStepper(
              label: oftenWords(_draft),
              decrementTooltip: 'Less often',
              incrementTooltip: 'More often',
              onDecrement: _draft.perWeek > 1
                  ? () => setState(() => _draft.perWeek--)
                  : null,
              onIncrement: _draft.perWeek < 7
                  ? () => setState(() => _draft.perWeek++)
                  : null,
            ),
          )
        else
          chips([
            for (final (index, day) in _weekdayLetters.indexed)
              chip(
                day,
                () => _toggleWeekday(index + 1),
                selected: _draft.weekdays.contains(index + 1),
              ),
          ]),
        Align(
          alignment: Alignment.centerLeft,
          child: DesignSystemButton(
            label: _draft.weekdays.isEmpty
                ? 'Choose the weekdays'
                : 'Any days of the week',
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: () => setState(
              () => _draft.weekdays = _draft.weekdays.isEmpty
                  ? {for (var day = 1; day <= _draft.perWeek; day++) day}
                  : {},
            ),
          ),
        ),
        const Gap(4),
        Text('When', style: context.strong),
        const Gap(3),
        chips([
          for (final moment in {..._draft.moments, ?_draft.moment})
            chip(
              moment,
              () => _draft.moment = _draft.moment == moment ? null : moment,
              selected: _draft.moment == moment,
            ),
          chip('Another moment', () async {
            final moment = await askWords(context, 'When?', '');
            if (moment != null) setState(() => _draft.moment = moment);
          }, selected: false),
        ]),
        const Gap(),
        if (!_more)
          Align(
            alignment: Alignment.centerLeft,
            child: DesignSystemButton(
              label: 'More',
              leadingIcon: LottiIcons.expand,
              variant: DesignSystemButtonVariant.tertiary,
              onPressed: () => setState(() => _more = true),
            ),
          )
        else ...[
          DesignSystemTextInput(
            controller: _small,
            label: 'On a hard day this is enough',
            textCapitalization: TextCapitalization.sentences,
          ),
          const Gap(),
          DesignSystemTextInput(
            key: const ValueKey('amount'),
            controller: _amount,
            label:
                'A number to aim for (${_draft.unit.isEmpty ? 'times' : _draft.unit})',
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          if (_amount.text.trim().isNotEmpty) ...[
            const Gap(3),
            for (final (whole, title) in [
              (false, 'Any number counts as done'),
              (true, 'Done once I reach ${_amount.text.trim()}'),
            ])
              DesignSystemSelectionRow(
                title: title,
                type: DesignSystemSelectionRowType.singleSelect,
                selected: _draft.wholeAmount == whole,
                onTap: () => setState(() => _draft.wholeAmount = whole),
              ),
            const Gap(3),
            Text('Keep the number in', style: context.strong),
            for (final (id, title) in [
              (null, 'A new number'),
              for (final own in phone.measurables)
                (own.id, '${own.displayName} (${own.unitName})'),
            ])
              DesignSystemSelectionRow(
                title: title,
                type: DesignSystemSelectionRowType.singleSelect,
                selected:
                    _draft.numberId == id &&
                    (id != null || _draft.numberSettled),
                onTap: () => setState(
                  () => _draft
                    ..numberId = id
                    ..numberSettled = true,
                ),
              ),
          ],
          const Gap(),
          Text('Days already done', style: context.strong),
          if (_draft.daysSaid.isNotEmpty)
            Text('You said: “${_draft.daysSaid}”', style: context.quiet),
          const Gap(3),
          chips([
            for (var ago = 6; ago >= 0; ago--)
              if (phone.dayAgo(ago) case final day)
                chip(
                  '${_weekdayLetters[day.weekday - 1]} ${day.day}',
                  () => _draft.days = _draft.days.contains(day)
                      ? [
                          for (final other in _draft.days)
                            if (other != day) other,
                        ]
                      : ([..._draft.days, day]..sort()),
                  selected: _draft.days.contains(day),
                ),
          ]),
          if (_draft.habitId != null || _draft.asNew) ...[
            const Gap(),
            Text('The habit you have', style: context.strong),
            for (final own in phone.habits)
              if (own.id == _draft.habitId ||
                  widget.session.plan
                      .matches(widget.habit, phone)
                      .any((match) => match.habit.id == own.id))
                DesignSystemSelectionRow(
                  title: 'Go on with “${own.name}”',
                  type: DesignSystemSelectionRowType.singleSelect,
                  selected: _draft.habitId == own.id,
                  onTap: () => setState(
                    () => _draft
                      ..habitId = own.id
                      ..asNew = false,
                  ),
                ),
            DesignSystemSelectionRow(
              title: 'Make a new one',
              type: DesignSystemSelectionRowType.singleSelect,
              selected: _draft.habitId == null,
              onTap: () => setState(
                () => _draft
                  ..habitId = null
                  ..asNew = true,
              ),
            ),
          ],
        ],
        const Gap(6),
        DesignSystemButton(
          label: 'Save',
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: _save,
        ),
        const Gap(3),
        DesignSystemButton(
          label: 'Leave this habit out',
          variant: DesignSystemButtonVariant.quiet,
          fullWidth: true,
          onPressed: () {
            widget.session.edit((plan) => plan.habits.remove(widget.habit));
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  void _toggleWeekday(int day) {
    final days = {..._draft.weekdays};
    if (!days.remove(day)) days.add(day);
    if (days.isEmpty) return;
    _draft
      ..weekdays = days
      ..perWeek = days.length;
  }
}

const _weekdayLetters = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
