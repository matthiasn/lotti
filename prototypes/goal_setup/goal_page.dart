/// The started goal: what was done comes first and never starts again. A
/// habit is compared only with how often the user chose to do it.
library;

import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/celebration/completion_celebration.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_cell.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

import 'coach.dart';
import 'common.dart';
import 'phone.dart';
import 'plan.dart';
import 'session.dart';

/// Shows the goal after the setup; closing it closes the setup too, unless
/// the start was taken back.
Future<void> openGoal(BuildContext context, Session session) async {
  final navigator = Navigator.of(context);
  await navigator.push(
    MaterialPageRoute<void>(builder: (_) => GoalPage(session)),
  );
  if (session.phone.goal != null && navigator.mounted) {
    navigator.popUntil((route) => route.isFirst);
  }
}

class GoalPage extends StatefulWidget {
  const new(this.session, {super.key});

  final Session session;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  bool _justStarted = true;

  Session get session => widget.session;

  void _undo() {
    session.undoStart();
    Navigator.of(context).pop();
  }

  void _pass(int days, {bool keeping = false}) {
    _justStarted = false;
    session.changePhone((phone) => phone.pass(days, keeping: keeping));
  }

  /// Keeps going until the first habit stands one short of a milestone.
  void _upToMilestone() {
    _justStarted = false;
    session.changePhone((phone) {
      final id = phone.goal!.habits.first.id;
      final next = milestones.firstWhere(
        (total) => total >= 50 && total > phone.total(id) + 1,
        orElse: () => phone.total(id) + 50,
      );
      while (phone.total(id) < next - 1) {
        phone.pass(1, keeping: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final goal = session.phone.goal;
      if (goal == null) return const SizedBox.shrink();
      final spacing = context.designTokens.spacing;
      return ProtoPage(
        title: 'Goal',
        session: session,
        children: [
          Heading(goal.title),
          if (_justStarted) ...[
            const Gap(4),
            DesignSystemInlineCallout(
              icon: LottiIcons.confirm,
              tone: context.designTokens.colors.interactive.enabled,
              text: 'Started. Your plan is in place.',
              trailing: DesignSystemButton(
                label: 'Undo',
                variant: DesignSystemButtonVariant.tertiary,
                onPressed: _undo,
              ),
            ),
          ],
          for (final habit in goal.habits) ...[
            const Gap(),
            HabitProgress(
              key: ValueKey(habit.id),
              session: session,
              habit: habit,
            ),
          ],
          if (goal.promise case final promise?) ...[
            const Gap(),
            DesignSystemSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Your promise', style: context.quiet),
                  Text(promise, style: context.plain),
                ],
              ),
            ),
          ],
          const Gap(7),
          Text('Prototype: look ahead', style: context.quiet),
          const Gap(3),
          Wrap(
            spacing: spacing.step3,
            runSpacing: spacing.step3,
            children: [
              for (final (label, onPressed) in <(String, VoidCallback)>[
                ('Next day', () => _pass(1)),
                ('Two weeks later', () => _pass(14, keeping: true)),
                ('Just before a milestone', _upToMilestone),
                ('A month away', () => _pass(30)),
                ('What was made', () => _showMade(context, goal)),
              ])
                DesignSystemButton(
                  label: label,
                  variant: DesignSystemButtonVariant.secondary,
                  onPressed: onPressed,
                ),
            ],
          ),
        ],
      );
    },
  );
}

class HabitProgress extends StatelessWidget {
  const new({required this.session, required this.habit, super.key});

  final Session session;
  final StartedHabit habit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final phone = session.phone;
    final total = phone.total(habit.id);
    final doneToday = phone.doneOn(habit.id, phone.today);
    final week = phone.doneWithin(habit.id, 7);
    final plan = habit.plan;
    final aim = plan.perWeek;
    final milestone = doneToday && milestones.contains(total) ? total : null;
    final full = phone.fullWeeks(habit.id, aim);
    return CompletionCelebration(
      completed: milestone != null,
      child: DesignSystemSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(habit.plan.title, style: context.strong),
            if (total > 0)
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: tokens.spacing.step3,
                children: [
                  Text(
                    '$total',
                    style: tokens.typography.styles.display.display2.copyWith(
                      color: tokens.colors.interactive.enabled,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      total == 1 ? 'time so far' : 'times so far',
                      style: context.plain,
                    ),
                  ),
                ],
              ),
            Text(
              _words(total, week, doneToday),
              style: total > 0
                  ? context.plain
                  : tokens.typography.styles.heading.heading3,
            ),
            const Gap(4),
            Wrap(
              spacing: tokens.spacing.step2,
              runSpacing: tokens.spacing.step2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var ago = 6; ago >= 0; ago--)
                  DayMarkCell(
                    mark: DayMark(
                      state: phone.doneOn(habit.id, phone.dayAgo(ago))
                          ? DayMarkState.full
                          : DayMarkState.none,
                      day: DateTime.utc(
                        phone.dayAgo(ago).year,
                        phone.dayAgo(ago).month,
                        phone.dayAgo(ago).day,
                      ),
                      isToday: ago == 0,
                    ),
                  ),
                if (week > 0)
                  Text('$week of $aim in 7 days', style: context.quiet)
                else
                  Text('Aim: ${_lowerOften(plan)}', style: context.quiet),
              ],
            ),
            if (full > 1) ...[
              const Gap(3),
              Text(
                '$full weeks as often as you wanted',
                style: context.quiet,
              ),
            ],
            if (habit.numberId case final id?) ...[
              const Gap(),
              _Number(session: session, habit: habit, numberId: id),
            ],
            const Gap(),
            if ((phone.daysSince(habit.id) ?? 0) >= 28)
              _afterAWhile(context)
            else if (doneToday)
              DesignSystemButton(
                label: 'Done today',
                leadingIcon: LottiIcons.confirm,
                variant: DesignSystemButtonVariant.secondary,
                size: DesignSystemButtonSize.large,
                fullWidth: true,
                semanticsLabel: 'Done today, tap to take back',
                onPressed: () => _mark(isDone: false),
              )
            else if (habit.numberId == null)
              DesignSystemButton(
                label: 'Mark done',
                leadingIcon: LottiIcons.confirm,
                size: DesignSystemButtonSize.large,
                fullWidth: true,
                onPressed: () => _mark(isDone: true),
              ),
          ],
        ),
      ),
    );
  }

  void _mark({required bool isDone}) => session.changePhone(
    (phone) => phone.mark(habit, phone.today, isDone: isDone),
  );

  /// What stands beside the number. A day or a week without is not remarked
  /// on beyond what still counts.
  String _words(int total, int week, bool doneToday) {
    final plan = habit.plan;
    if (doneToday && milestones.contains(total)) {
      return total == 1 ? 'First one done.' : '$total times. All yours.';
    }
    final since = session.phone.daysSince(habit.id);
    if (since == null) {
      return plan.moment == null
          ? 'The first one can be today.'
          : 'The first one: ${plan.moment!.toLowerCase()}.';
    }
    if (since >= 28) return 'All of them still count. What suits you now?';
    if (since >= 7) {
      return plan.small == null
          ? 'One today makes ${total + 1}.'
          : 'One today makes ${total + 1}. '
                'This is enough: ${plan.small!.toLowerCase()}.';
    }
    if (week >= plan.perWeek) return 'As often as you wanted this week.';
    return doneToday
        ? '$week in the last 7 days.'
        : '$week in the last 7 days. Today can be number ${week + 1}.';
  }

  Widget _afterAWhile(BuildContext context) => Wrap(
    spacing: context.designTokens.spacing.step3,
    runSpacing: context.designTokens.spacing.step3,
    children: [
      DesignSystemButton(
        label: 'Go on as before',
        size: DesignSystemButtonSize.medium,
        onPressed: () => _mark(isDone: true),
      ),
      if (habit.plan.perWeek > 1)
        DesignSystemButton(
          label: 'Make it ${(habit.plan.perWeek / 2).ceil()} a week',
          variant: DesignSystemButtonVariant.secondary,
          size: DesignSystemButtonSize.medium,
          onPressed: () => session.changePhone((phone) {
            habit.plan
              ..weekdays = {}
              ..perWeek = (habit.plan.perWeek / 2).ceil();
            phone.mark(habit, phone.today, isDone: true);
          }),
        ),
    ],
  );
}

String _lowerOften(PlanHabit plan) {
  final words = oftenWords(plan);
  return plan.weekdays.isEmpty ? words.toLowerCase() : words;
}

/// The number that should go up: today, the total and the last two weeks.
class _Number extends StatelessWidget {
  const new({
    required this.session,
    required this.habit,
    required this.numberId,
  });

  final Session session;
  final StartedHabit habit;
  final String numberId;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final phone = session.phone;
    final values = phone.numbers[numberId] ?? const <DateTime, num>{};
    final unit = habit.plan.unit;
    final aim = habit.plan.amount!;
    final today = values[phone.today] ?? 0;
    final days = [for (var ago = 13; ago >= 0; ago--) phone.dayAgo(ago)];
    final top = [
      aim,
      for (final day in days) values[day] ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$today $unit today · ${phone.sum(numberId)} in all · aim $aim',
          style: context.plain,
        ),
        const Gap(3),
        Semantics(
          label: 'The last 14 days of ${habit.plan.title}',
          child: SizedBox(
            height: tokens.spacing.step10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: tokens.spacing.step2,
              children: [
                for (final day in days)
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: ((values[day] ?? 0) / top).clamp(0.04, 1),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: values[day] == null
                              ? tokens.colors.surface.enabled
                              : tokens.colors.interactive.enabled,
                          borderRadius: BorderRadius.circular(tokens.radii.xs),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Gap(4),
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: [
            for (final value in {(aim / 6).ceil(), (aim / 3).ceil(), aim})
              DesignSystemButton(
                label: '$value $unit',
                leadingIcon: LottiIcons.add,
                size: DesignSystemButtonSize.medium,
                variant: DesignSystemButtonVariant.outlined,
                onPressed: () => _log(value),
              ),
            DesignSystemButton(
              label: 'Other',
              size: DesignSystemButtonSize.medium,
              variant: DesignSystemButtonVariant.outlined,
              onPressed: () async {
                final words = await askWords(context, 'How many?', '');
                final value = num.tryParse(words ?? '');
                if (value != null && value > 0) _log(value);
              },
            ),
          ],
        ),
      ],
    );
  }

  void _log(num value) =>
      session.changePhone((phone) => phone.log(habit, value));
}

/// The proposals the start handed over, in the app's own shape, and what
/// that shape has no place for yet.
Future<void> _showMade(
  BuildContext context,
  StartedGoal goal,
) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: 'What was made',
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, asked) in goal.asked.indexed) ...[
        Text(asked.title, style: context.strong),
        for (final entry in asked.toArgs().entries)
          if (entry.key != 'title')
            Text('${entry.key}: ${entry.value}', style: context.quiet),
        for (final missing in goal.habits[index].plan.notInProposal)
          Text(
            'Not in the app yet: $missing',
            style: context.quiet.copyWith(
              color: context.designTokens.colors.text.highEmphasis,
            ),
          ),
        const Gap(),
      ],
      Text(
        'How often: ${goal.habits.map((h) => oftenWords(h.plan)).join('; ')}',
        style: context.quiet,
      ),
    ],
  ),
);
