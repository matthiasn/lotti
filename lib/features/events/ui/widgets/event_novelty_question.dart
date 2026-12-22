import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Asks how new an event was, answered with one tap. Shown until it is
/// answered; the answer then stands beside the stars.
class EventNoveltyQuestion extends StatelessWidget {
  const new({required this.onAnswer, super.key});

  final ValueChanged<EventNovelty> onAnswer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Wrap(
      spacing: tokens.spacing.step3,
      runSpacing: tokens.spacing.step3,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          context.messages.eventsNoveltyQuestion,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
        // The answers stay together, on a line of their own if need be.
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: [
            for (final novelty in EventNovelty.values)
              DesignSystemChip(
                label: eventNoveltyLabel(context, novelty),
                onPressed: () => onAnswer(novelty),
              ),
          ],
        ),
      ],
    );
  }
}

/// [novelty] in the user's language.
String eventNoveltyLabel(BuildContext context, EventNovelty novelty) =>
    switch (novelty) {
      EventNovelty.routine => context.messages.eventsNoveltyRoutine,
      EventNovelty.different => context.messages.eventsNoveltyDifferent,
      EventNovelty.firstTime => context.messages.eventsNoveltyFirstTime,
    };
