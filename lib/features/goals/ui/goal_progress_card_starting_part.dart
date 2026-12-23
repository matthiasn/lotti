part of 'goal_progress_card.dart';

/// Whether anything was recorded for [habit] on the days shown, or could be
/// with one tap.
bool _hasRecord(GoalHabitProgressView habit) =>
    habit.suggestedFromDimensionName != null ||
    habit.days.any((day) => day.hasValue || day.habitCompletionType != null);

/// How often [habit] is meant to happen, in words.
String _cadence(BuildContext context, GoalHabitProgressView habit) {
  final messages = context.messages;
  return switch (habit.window) {
    GoalWindowDay() => messages.goalHabitEveryDay,
    GoalWindowCalendarWeek() || GoalWindowRollingDays(count: 7) =>
      goalHabitCadence(messages, habit.targetCount),
    final window =>
      '${habit.targetCount} · ${goalWindowLabel(context, window)}',
  };
}

typedef _StartingLine = ({String id, String title, String detail, Widget card});

/// What a new goal counts and has nothing recorded for yet: a line each,
/// with how often or how much. A line opens the dimension's own card, where
/// past days are marked.
class _StartingDimensions extends StatefulWidget {
  const new({required this.lines, super.key});

  final List<_StartingLine> lines;

  @override
  State<_StartingDimensions> createState() => _StartingDimensionsState();
}

class _StartingDimensionsState extends State<_StartingDimensions> {
  final _open = <String>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final folded = [
      for (final line in widget.lines)
        if (!_open.contains(line.id)) line,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        for (final line in widget.lines)
          if (_open.contains(line.id))
            KeyedSubtree(key: ValueKey(line.id), child: line.card),
        if (folded.isNotEmpty)
          DesignSystemSectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final line in folded)
                  DesignSystemListItem(
                    key: ValueKey('goal-starting-${line.id}'),
                    title: line.title,
                    titleMaxLines: 2,
                    subtitle: line.detail,
                    subtitleMaxLines: 2,
                    showDivider: line != folded.last,
                    trailing: Icon(
                      LottiIcons.chevronDown,
                      color: tokens.colors.text.lowEmphasis,
                    ),
                    onTap: () => setState(() => _open.add(line.id)),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
