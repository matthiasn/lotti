import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/components/timeline/design_system_timeline_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/model/person_timeline.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The next meeting with a person, as a card on their page: the timeline's
/// tile, what it is over when.
class PersonNextMeetingCard extends StatelessWidget {
  const new({
    required this.meeting,
    required this.now,
    this.onOpen,
    super.key,
  });

  final TimelineMeeting meeting;
  final DateTime now;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final title = meeting.event.data.title.trim();
    final when = relationshipTimestampLabelOf(
      context,
      meeting.event.meta.dateFrom,
      now: now,
    );
    final quiet = tokens.colors.text.mediumEmphasis;
    return DesignSystemSectionCard(
      padding: EdgeInsets.all(tokens.spacing.cardPadding),
      child: DsQuietInk(
        key: const ValueKey('person-next-meeting'),
        onTap: onOpen,
        builder: (BuildContext context, bool highlighted) => Semantics(
          button: onOpen != null,
          label:
              '${messages.relationshipNextMeetingLabel}: '
              '${title.isEmpty ? when : '$title, $when'}',
          excludeSemantics: true,
          child: Row(
            children: [
              const DesignSystemTimelineTile(icon: LottiIcons.calendar),
              SizedBox(width: tokens.spacing.step3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isEmpty
                          ? messages.relationshipNextMeetingLabel
                          : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.body.bodySmall.copyWith(
                        color: highlighted
                            ? tokens.colors.interactive.enabled
                            : tokens.colors.text.highEmphasis,
                      ),
                    ),
                    Text(
                      when,
                      key: const ValueKey('person-next-meeting-when'),
                      style: relationshipTimestampStyle(tokens, color: quiet),
                    ),
                  ],
                ),
              ),
              if (onOpen != null)
                Icon(LottiIcons.chevronRight, size: IconSizes.s, color: quiet),
            ],
          ),
        ),
      ),
    );
  }
}
