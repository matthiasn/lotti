/// Route 3, "Say it once": one sentence, then one page that shows which of
/// the user's words became what. Corrections go into the same page.
library;

import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/ui/companion_view.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'goal_page.dart';
import 'session.dart';

class SayRoute extends StatelessWidget {
  const new(this.session, {super.key});

  final Session session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final planned = session.plan.habits.isNotEmpty;
      final days = session.lastReply?.daysOfWhich ?? const [];
      return ProtoPage(
        title: 'New goal',
        session: session,
        bottom: VoiceBar(
          session: session,
          hint: planned ? 'Say what to change' : 'What do you want?',
        ),
        children: planned
            ? [
                const Heading('Is this what you mean?'),
                const Gap(),
                for (final statement in session.statements) ...[
                  _Quote(statement),
                  const Gap(3),
                ],
                const Gap(3),
                if (days.isNotEmpty) ...[
                  Choice(
                    question: 'Which one did you do?',
                    answers: {
                      for (final habit in session.plan.habits)
                        habit.title: () {
                          final reply = session.lastReply!;
                          final said = reply.daysOfWhich;
                          reply.daysOfWhich = [];
                          session.edit((_) => habit.days = said);
                        },
                    },
                  ),
                  const Gap(),
                ],
                PlanCard(session),
                const Gap(),
                StartBlock(
                  session: session,
                  onStart: () {
                    session.start();
                    openGoal(context, session);
                  },
                ),
              ]
            : [
                const SizedBox(
                  height: ControlSizes.companionCard,
                  child: CompanionView(framing: CompanionFraming.bust),
                ),
                const Gap(),
                const Heading('Say what you want, and how often'),
                const Gap(3),
                Text(
                  'One go is enough. I turn it into a plan, and you check it '
                  'before anything is made.',
                  style: context.plain,
                ),
                const Gap(),
                Text('For example', style: context.quiet),
                Text(
                  '“I want to go to the gym twice a week, after work.”',
                  style: context.plain,
                ),
                const Gap(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ShowNumbersButton(session),
                ),
              ],
      );
    },
  );
}

/// What the user said, the words that are in the plan standing out. The rest
/// is kept, and visibly not acted on.
class _Quote extends StatelessWidget {
  const new(this.statement);

  final Statement statement;

  @override
  Widget build(BuildContext context) {
    final colors = context.designTokens.colors;
    final text = statement.text;
    final used = List.filled(text.length, false);
    for (final part in statement.heard) {
      used.fillRange(part.start, part.end.clamp(0, text.length), true);
    }
    final spans = <TextSpan>[];
    for (var at = 0; at < text.length;) {
      var end = at;
      while (end < text.length && used[end] == used[at]) {
        end++;
      }
      spans.add(
        TextSpan(
          text: text.substring(at, end),
          style: used[at]
              ? TextStyle(
                  color: colors.interactive.enabled,
                  decoration: TextDecoration.underline,
                  decorationColor: colors.interactive.enabled,
                )
              : null,
        ),
      );
      at = end;
    }
    return Text.rich(TextSpan(children: spans), style: context.quiet);
  }
}
