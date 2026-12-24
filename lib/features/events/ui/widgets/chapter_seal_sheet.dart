import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/checkboxes/design_system_checkbox.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_novelty_question.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// How the user rated the event in the step that seals its chapter. Null where
/// they left it open.
typedef ChapterRating = ({EventNovelty? novelty, EventIntensity? intensity});

/// Asks for the user's word on a chapter; their ratings, or null when they did
/// not seal it. [reminders] name what is still open: sentences without a
/// source, recordings that are not in it.
Future<ChapterRating?> showChapterSeal(
  BuildContext context, {
  required ChapterRating rating,
  List<String> reminders = const [],
}) => ModalUtils.showSinglePageModal<ChapterRating>(
  context: context,
  title: context.messages.eventChaptersSeal,
  padding: EdgeInsets.all(context.designTokens.spacing.step5),
  builder: (context) => ChapterSeal(
    rating: rating,
    reminders: reminders,
    onSeal: Navigator.of(context).pop,
  ),
);

/// The body of [showChapterSeal]: two things to confirm, how new the event was
/// and how strongly it was felt. Sealing waits for both confirmations; the
/// ratings are optional.
class ChapterSeal extends StatefulWidget {
  const new({
    required this.rating,
    required this.onSeal,
    this.reminders = const [],
    super.key,
  });

  final ChapterRating rating;
  final List<String> reminders;
  final ValueChanged<ChapterRating> onSeal;

  static const sealKey = Key('chapter-seal-confirm');

  @override
  State<ChapterSeal> createState() => _ChapterSealState();
}

class _ChapterSealState extends State<ChapterSeal> {
  bool _isRight = false;
  bool _isComplete = false;
  late EventNovelty? _novelty = widget.rating.novelty;
  late EventIntensity? _intensity = widget.rating.intensity;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final quiet = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: tokens.spacing.step4,
      children: [
        Text(messages.eventChaptersSealHint, style: quiet),
        for (final reminder in widget.reminders)
          Text(
            reminder,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.alert.warning.ink,
            ),
          ),
        DesignSystemCheckbox(
          value: _isRight,
          label: messages.eventChaptersSealRight,
          labelMaxLines: 2,
          onChanged: (value) => setState(() => _isRight = value ?? false),
        ),
        DesignSystemCheckbox(
          value: _isComplete,
          label: messages.eventChaptersSealComplete,
          labelMaxLines: 2,
          onChanged: (value) => setState(() => _isComplete = value ?? false),
        ),
        _question(context, messages.eventsNoveltyQuestion, [
          for (final it in EventNovelty.values)
            DesignSystemChip(
              label: eventNoveltyLabel(context, it),
              selected: it == _novelty,
              onPressed: () => setState(
                () => _novelty = it == _novelty ? null : it,
              ),
            ),
        ]),
        _question(context, messages.eventsIntensityQuestion, [
          for (final it in EventIntensity.values)
            DesignSystemChip(
              label: eventIntensityLabel(context, it),
              selected: it == _intensity,
              onPressed: () => setState(
                () => _intensity = it == _intensity ? null : it,
              ),
            ),
        ]),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: DesignSystemButton(
            key: ChapterSeal.sealKey,
            label: messages.eventChaptersSealAction,
            leadingIcon: LottiIcons.verified,
            size: DesignSystemButtonSize.medium,
            onPressed: _isRight && _isComplete
                ? () =>
                      widget.onSeal((novelty: _novelty, intensity: _intensity))
                : null,
          ),
        ),
      ],
    );
  }

  Widget _question(BuildContext context, String question, List<Widget> chips) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          question,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step3,
          children: chips,
        ),
      ],
    );
  }
}

/// [intensity] in the user's language.
String eventIntensityLabel(BuildContext context, EventIntensity intensity) =>
    switch (intensity) {
      EventIntensity.light => context.messages.eventsIntensityLight,
      EventIntensity.clear => context.messages.eventsIntensityClear,
      EventIntensity.deep => context.messages.eventsIntensityDeep,
    };
