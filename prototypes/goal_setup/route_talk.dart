/// Route 1, "Talk it through": the coach asks one thing at a time and the
/// plan comes at the end of the conversation.
library;

import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'coach.dart';
import 'common.dart';
import 'goal_page.dart';
import 'plan.dart';
import 'session.dart';

class TalkRoute extends StatefulWidget {
  const new(this.session, {super.key});

  final Session session;

  @override
  State<TalkRoute> createState() => _TalkRouteState();
}

class _TalkRouteState extends State<TalkRoute> {
  final _scroll = ScrollController();
  final List<({bool mine, String text})> _said = [];

  Session get session => widget.session;

  @override
  void initState() {
    super.initState();
    session.addListener(_follow);
  }

  int _heard = 0;

  void _follow() {
    if (session.statements.length > _heard) {
      _heard = session.statements.length;
      final reply = session.lastReply!;
      if (reply.wantsStart && session.plan.openChoices(session.phone) == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _start());
      } else if (reply.daysOfWhich.isEmpty) {
        _said.add((mine: false, text: _answer(reply)));
      }
    }
    // The newest line stays in sight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: MotionDurations.medium2,
          curve: MotionCurves.standard,
        );
      }
    });
  }

  String _answer(Reply reply) {
    final plan = session.plan;
    if (_heard == 1) {
      return [
        '${plan.title}. I hear:',
        for (final habit in plan.habits)
          '${habit.title}, ${oftenWords(habit).toLowerCase()}',
      ].join('\n');
    }
    return reply.changes.isEmpty
        ? 'I keep that with your goal.'
        : 'Noted. ${reply.changes.join('. ')}.';
  }

  void _say(String words) {
    if (session.failedWords == null) _said.add((mine: true, text: words));
    session.say(words);
  }

  void _start() {
    session.start();
    openGoal(context, session);
  }

  void _settled(String question, String answer) => setState(
    () => _said
      ..add((mine: false, text: question))
      ..add((mine: true, text: answer)),
  );

  /// The one thing to ask next, or null when the plan is ready.
  ({String question, Map<String, VoidCallback> answers})? _next() {
    final plan = session.plan;
    final reply = session.lastReply;
    if (reply != null && reply.daysOfWhich.isNotEmpty) {
      const question = 'Which one was that?';
      return (
        question: question,
        answers: {
          for (final habit in plan.habits)
            habit.title: () {
              final days = reply.daysOfWhich;
              reply.daysOfWhich = [];
              session.edit(
                (_) => habit
                  ..days = days
                  ..daysSaid = reply.daysSaid,
              );
              _settled(question, habit.title);
            },
        },
      );
    }
    for (final habit in plan.habits) {
      final choice = choiceFor(session, habit, then: _settled);
      if (choice != null) return choice;
    }
    if (plan.askedWhen || plan.promiseThen != null) return null;
    // One question about the plan itself, never one per habit.
    final habit = plan.habits
        .where((habit) => habit.moment == null && habit.moments.isNotEmpty)
        .firstOrNull;
    if (habit != null) return _when(plan, habit);
    if (plan.habits.any((habit) => habit.moments.isEmpty)) {
      const question = 'What will you do when the craving comes?';
      return (
        question: question,
        answers: {
          for (final then in ['I eat an apple', 'I drink some tea'])
            then: () {
              session.edit(
                (plan) => plan
                  ..promiseWhen = 'When the craving comes'
                  ..promiseThen = then,
              );
              _settled(question, then);
            },
          'I don’t know yet': () {
            session.edit((plan) => plan.askedWhen = true);
            _settled(question, 'I don’t know yet');
          },
        },
      );
    }
    return null;
  }

  ({String question, Map<String, VoidCallback> answers}) _when(
    Plan plan,
    PlanHabit habit,
  ) {
    final question = plan.obstacle == null
        ? 'When does “${habit.title}” fit best into your day?'
        : betterMoment(habit);
    return (
      question: question,
      answers: {
        for (final moment in habit.moments)
          moment: () {
            session.edit((plan) {
              plan.askedWhen = true;
              habit.moment = moment;
            });
            _settled(question, moment);
          },
        'I’ll see': () {
          session.edit((plan) => plan.askedWhen = true);
          _settled(question, 'I’ll see');
        },
      },
    );
  }

  @override
  void dispose() {
    session.removeListener(_follow);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final planned = session.plan.habits.isNotEmpty;
      final waiting = session.thinking || session.failedWords != null;
      final next = planned && !waiting ? _next() : null;
      return ProtoPage(
        title: 'New goal',
        session: session,
        controller: _scroll,
        bottom: VoiceBar(
          session: session,
          hint: planned ? 'Answer, or say what to change' : 'Your answer',
          onSay: _say,
        ),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: ControlSizes.companionCard,
              child: CompanionView(framing: CompanionFraming.bust),
            ),
          ),
          const Gap(),
          const Heading('What do you want this year?'),
          const Gap(3),
          Text(
            'Tell me the way you would tell a friend.',
            style: context.plain,
          ),
          if (!planned && !waiting) ShowNumbersButton(session),
          for (final line in _said) ...[const Gap(), _Line(line)],
          if (next != null) ...[
            const Gap(6),
            Choice(question: next.question, answers: next.answers),
          ] else if (planned && !waiting) ...[
            const Gap(6),
            Text('This is your plan. Shall we start?', style: context.strong),
            const Gap(4),
            PlanCard(session),
            const Gap(),
            StartBlock(session: session, onStart: _start),
          ],
        ],
      );
    },
  );
}

class _Line extends StatelessWidget {
  const new(this.line);

  final ({bool mine, String text}) line;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    if (!line.mine) return Text(line.text, style: context.plain);
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: EdgeInsets.only(left: tokens.spacing.step9),
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step5,
          vertical: tokens.spacing.step4,
        ),
        decoration: BoxDecoration(
          color: tokens.colors.background.level02,
          borderRadius: BorderRadius.circular(tokens.radii.l),
        ),
        child: Text(line.text, style: context.plain),
      ),
    );
  }
}
