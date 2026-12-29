import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/widgets/markdown_link_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The song or episode the user listened to, above what they write about it.
class ListenHeading extends StatelessWidget {
  const new(this.listen, {super.key});

  final ListenEntry listen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final ListenEntry(:meta, :data) = listen;
    final link = data.webLink?.toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step2,
      children: [
        Text(
          data.title,
          style: styles.heading.heading3.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        if (data.byline case final byline?)
          Text(
            byline,
            style: styles.body.bodyMedium.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        Text(
          context.messages.listenPlayedFor(
            formatElapsed(meta.dateTo.difference(meta.dateFrom)),
          ),
          style: styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
        if (link != null)
          DesignSystemButton(
            label: context.messages.listenOpenInSpotify,
            leadingIcon: LottiIcons.openExternal,
            variant: DesignSystemButtonVariant.secondary,
            onPressed: () => handleMarkdownLinkTap(link, link),
          ),
      ],
    );
  }
}
