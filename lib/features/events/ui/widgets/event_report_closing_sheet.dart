import 'package:lotti/classes/event_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_novelty_question.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// How the user rated the event in the step that closes its report. Null where
/// they left it open.
typedef EventReportRating = ({
  EventNovelty? novelty,
  EventIntensity? intensity,
});

/// Asks for the user's word that the report is final; their ratings, or null when
/// they did not close it. [reminders] name what is still open: sentences without
/// a source, recordings that are not in it.
Future<EventReportRating?> showEventReportClosing(
  BuildContext context, {
  required EventReportRating rating,
  List<String> reminders = const [],
}) => ModalUtils.showSinglePageModal<EventReportRating>(
  context: context,
  title: context.messages.eventReportClose,
  padding: EdgeInsets.all(context.designTokens.spacing.step5),
  builder: (context) => EventReportClosing(
    rating: rating,
    reminders: reminders,
    onClose: Navigator.of(context).pop,
  ),
);

/// The body of [showEventReportClosing]: what closing means, what is still open,
/// how new the event was and how strongly it was felt. The ratings are optional.
class EventReportClosing extends StatefulWidget {
  const new({
    required this.rating,
    required this.onClose,
    this.reminders = const [],
    super.key,
  });

  final EventReportRating rating;
  final List<String> reminders;
  final ValueChanged<EventReportRating> onClose;

  static const closeKey = Key('report-closing-confirm');

  @override
  State<EventReportClosing> createState() => _EventReportClosingState();
}

class _EventReportClosingState extends State<EventReportClosing> {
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
        Text(messages.eventReportCloseHint, style: quiet),
        for (final reminder in widget.reminders)
          Text(
            reminder,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.alert.warning.ink,
            ),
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
            key: EventReportClosing.closeKey,
            label: messages.eventReportConfirmClose,
            leadingIcon: LottiIcons.verified,
            size: DesignSystemButtonSize.medium,
            onPressed: () =>
                widget.onClose((novelty: _novelty, intensity: _intensity)),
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
