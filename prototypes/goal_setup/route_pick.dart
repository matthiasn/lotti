/// Route 2, "Pick and fit": start from a ready-made habit or one the user
/// already has, set it with controls, then check it. No words, no model.
library;

import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/steppers/design_system_stepper.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:material_ui/material_ui.dart';

import 'coach.dart';
import 'common.dart';
import 'goal_page.dart';
import 'phone.dart';
import 'plan.dart';
import 'recipes.dart';
import 'session.dart';

class PickRoute extends StatelessWidget {
  const new(this.session, {super.key});

  final Session session;

  void _fit(BuildContext context, Plan plan) {
    // The controls show the count; it needs no label of its own.
    for (final habit in plan.habits) {
      habit.suggestedCount = false;
    }
    session
      ..plan = plan
      ..edit((_) {});
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _FitPage(session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProtoPage(
      title: 'New goal',
      session: session,
      children: [
        const Heading('What do you want this year?'),
        const Gap(3),
        Text(
          'Pick one and make it yours. All of this stays on this phone.',
          style: context.plain,
        ),
        const Gap(6),
        Shelf(phone: session.phone, onPick: (plan) => _fit(context, plan)),
      ],
    );
  }
}

/// Ways to begin without a word: what the user already does, then the
/// ready-made habits.
class Shelf extends StatefulWidget {
  const new({
    required this.phone,
    required this.onPick,
    this.short = false,
    super.key,
  });

  final Phone phone;
  final ValueChanged<Plan> onPick;

  /// Whether to begin with a few, each one small habit.
  final bool short;

  @override
  State<Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<Shelf> {
  late bool _short = widget.short;

  Phone get phone => widget.phone;
  ValueChanged<Plan> get onPick => widget.onPick;

  /// Whether [recipe] begins with a habit the user does already: "Walk" and
  /// "Walk more" side by side leave them guessing which one is theirs.
  bool _doesAlready(Recipe recipe, List<HabitDefinition> going) =>
      matchGoalHabits(
        title: recipe.habits.first.title,
        searchWords: recipe.habits.first.searchWords,
        habits: going,
      ).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final going = [
      for (final habit in phone.habits)
        if (phone.doneLately(habit.id) > 0) habit,
    ];
    Widget card(IconData icon, String title, String line, VoidCallback onTap) =>
        Padding(
          padding: EdgeInsets.only(bottom: context.designTokens.spacing.step3),
          child: DesignSystemSectionCard(
            padding: EdgeInsets.zero,
            child: DesignSystemSelectionRow(
              title: title,
              subtitle: line,
              leading: Icon(icon, size: IconSizes.l),
              type: DesignSystemSelectionRowType.navigation,
              onTap: onTap,
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (going.isNotEmpty) ...[
          if (!widget.short) ...[
            Text('You already do this', style: context.strong),
            const Gap(3),
          ],
          for (final habit in going)
            card(
              LottiIcons.checkboxChecked,
              habit.name,
              widget.short
                  ? 'You do this already. Keep it up'
                  : '${phone.doneLately(habit.id)} of the last 28 days',
              () => onPick(
                Plan(
                  title: 'Keep up: ${habit.name.toLowerCase()}',
                  habits: [
                    ownHabit(habit.name)
                      ..habitId = habit.id
                      ..perWeek = (phone.doneLately(habit.id) / 4).ceil().clamp(
                        1,
                        7,
                      ),
                  ],
                ),
              ),
            ),
          if (!widget.short) const Gap(),
        ],
        if (!widget.short) ...[
          Text('Ready-made', style: context.strong),
          const Gap(3),
        ],
        for (final recipe
            in _short
                ? recipes.where((own) => !_doesAlready(own, going)).take(4)
                : recipes)
          card(
            recipe.icon,
            recipe.goal,
            widget.short && recipe.habits.length > 1
                ? 'A morning walk, three times a week'
                : recipe.line,
            () => onPick(
              Plan(
                title: recipe.goal,
                habits: [
                  // One to begin with; the plan offers the others.
                  for (final habit in recipe.habits.take(
                    widget.short ? 1 : recipe.habits.length,
                  ))
                    habit.toHabit(),
                ],
              ),
            ),
          ),
        if (_short)
          Align(
            alignment: Alignment.centerLeft,
            child: DesignSystemButton(
              label: 'More ideas',
              leadingIcon: LottiIcons.expand,
              variant: DesignSystemButtonVariant.tertiary,
              onPressed: () => setState(() => _short = false),
            ),
          )
        else
          card(
            LottiIcons.edit,
            'Something else',
            'In your own words',
            () async {
              final title = await askWords(context, 'What will you do?', '');
              if (title != null && context.mounted) {
                onPick(Plan(title: title, habits: [ownHabit(title)]));
              }
            },
          ),
      ],
    );
  }
}

/// The picked habits with their controls laid open.
class _FitPage extends StatefulWidget {
  const new(this.session);

  final Session session;

  @override
  State<_FitPage> createState() => _FitPageState();
}

class _FitPageState extends State<_FitPage> {
  /// Every habit of the recipe, the ones switched off included.
  late final List<PlanHabit> _all = [...widget.session.plan.habits];

  Session get session => widget.session;

  void _switch(PlanHabit habit, {required bool on}) => session.edit((plan) {
    plan.habits = [
      for (final own in _all)
        if (own == habit ? on : plan.habits.contains(own)) own,
    ];
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final spacing = context.designTokens.spacing;
      return ProtoPage(
        title: 'New goal',
        session: session,
        leave: LottiIcons.back,
        bottom: DesignSystemButton(
          label: 'Check it',
          size: DesignSystemButtonSize.large,
          fullWidth: true,
          onPressed: session.plan.habits.isEmpty
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => _CheckPage(session)),
                ),
        ),
        children: [
          Heading(session.plan.title),
          const Gap(3),
          Text('Make it fit. Small is fine.', style: context.plain),
          for (final habit in _all) ...[
            const Gap(),
            DesignSystemSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(habit.title, style: context.strong),
                      ),
                      if (_all.length > 1)
                        DesignSystemToggle(
                          value: session.plan.habits.contains(habit),
                          semanticsLabel: habit.title,
                          onChanged: (on) => _switch(habit, on: on),
                        ),
                    ],
                  ),
                  if (session.plan.habits.contains(habit)) ...[
                    const Gap(4),
                    if (habit.weekdays.isEmpty)
                      DesignSystemStepper(
                        label: oftenWords(habit),
                        decrementTooltip: 'Less often',
                        incrementTooltip: 'More often',
                        onDecrement: habit.perWeek > 1
                            ? () => session.edit((_) => habit.perWeek--)
                            : null,
                        onIncrement: habit.perWeek < 7
                            ? () => session.edit((_) => habit.perWeek++)
                            : null,
                      )
                    else
                      Text(oftenWords(habit), style: context.plain),
                    if (habit.amount case final amount?) ...[
                      const Gap(3),
                      DesignSystemStepper(
                        label: 'Aim for $amount ${habit.unit}',
                        decrementTooltip: 'Aim lower',
                        incrementTooltip: 'Aim higher',
                        onDecrement: amount > _step(amount)
                            ? () => session.edit(
                                (_) => habit.amount = amount - _step(amount),
                              )
                            : null,
                        onIncrement: () => session.edit(
                          (_) => habit.amount = amount + _step(amount),
                        ),
                      ),
                    ],
                    if (habit.moments.isNotEmpty) ...[
                      const Gap(4),
                      Wrap(
                        spacing: spacing.step3,
                        runSpacing: spacing.step3,
                        children: [
                          for (final moment in habit.moments)
                            DesignSystemChip(
                              label: moment,
                              size: DesignSystemChipSize.pillTouch,
                              selected: habit.moment == moment,
                              onPressed: () => session.edit(
                                (_) => habit.moment = habit.moment == moment
                                    ? null
                                    : moment,
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (choiceFor(session, habit) case final choice?) ...[
                      const Gap(),
                      Choice(
                        question: choice.question,
                        answers: choice.answers,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );

  int _step(num amount) => amount >= 500 ? 250 : 5;
}

class _CheckPage extends StatelessWidget {
  const new(this.session);

  final Session session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => ProtoPage(
      title: 'New goal',
      session: session,
      leave: LottiIcons.back,
      children: [
        const Heading('This is your plan'),
        const Gap(),
        PlanCard(session),
        const Gap(),
        StartBlock(
          session: session,
          onStart: () {
            session.start();
            openGoal(context, session);
          },
        ),
      ],
    ),
  );
}
