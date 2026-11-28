import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/nudges/logic/nudge_private_copy.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/service/nudge_interactions.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_actions.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_style.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_widgets.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

enum _NudgeBannerSheetAction { open, snooze, rate }

/// Opens the larger view of [entry]: the shell strip shows one line of a
/// banner, this sheet shows all of it — whose it is, the whole headline and
/// tagline — and carries everything that can be done with it. The way forward
/// (the banner's own CTA words, or a plain Open) is the primary; Snooze sits
/// right under it at full width; Rate shows only while this activation still
/// awaits its one rating.
///
/// Each action closes this sheet first and then runs through the same entry
/// points every other banner surface uses ([openNudgeBanner],
/// [showNudgeBannerSnoozeSheet], [showNudgeBannerRatingSheet]), so a banner
/// behaves the same wherever it is acted on. Nothing runs if the calling
/// widget is gone by the time the sheet closes.
Future<void> showNudgeBannerSheet(
  BuildContext context,
  WidgetRef ref,
  NudgeBannerEntry entry,
) async {
  final tokens = context.designTokens;
  final messages = context.messages;
  final brief = nudgeDisplayBrief(
    entry.nudge,
    showPrivate: ref.read(configFlagProvider(privateFlag)).value ?? false,
  );
  final style = nudgeBannerStyle(
    tone: brief.tone,
    accent: brief.accent,
    colors: tokens.colors,
    brightness: Theme.of(context).brightness,
  );
  final action = await showModalBottomSheet<_NudgeBannerSheetAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.cardPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  NudgeBannerPersonaChip.forStyle(
                    monogram: NudgeBannerPersonaChip.monogramFor(
                      entry.subjectTitle,
                    ),
                    style: style,
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  Expanded(
                    child: Text(
                      entry.subjectTitle,
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacing.step3),
              Text(
                brief.headline,
                style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              if (brief.tagline != null) ...[
                SizedBox(height: tokens.spacing.step1),
                Text(
                  brief.tagline!,
                  style: tokens.typography.styles.body.bodyMedium.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ],
              SizedBox(height: tokens.spacing.step5),
              DesignSystemButton(
                label: brief.cta ?? messages.frontDoorOpen,
                fullWidth: true,
                size: DesignSystemButtonSize.medium,
                onPressed: () => Navigator.of(
                  sheetContext,
                ).pop(_NudgeBannerSheetAction.open),
              ),
              SizedBox(height: tokens.spacing.step2),
              DesignSystemButton(
                label: messages.nudgeBannerSnoozeLabel,
                leadingIcon: LottiIcons.snooze,
                variant: DesignSystemButtonVariant.secondary,
                fullWidth: true,
                size: DesignSystemButtonSize.medium,
                onPressed: () => Navigator.of(
                  sheetContext,
                ).pop(_NudgeBannerSheetAction.snooze),
              ),
              if (NudgeInteractions.ratingDue(entry.nudge)) ...[
                SizedBox(height: tokens.spacing.step2),
                DesignSystemButton(
                  label: messages.nudgeBannerRateLabel,
                  leadingIcon: LottiIcons.star,
                  variant: DesignSystemButtonVariant.quiet,
                  onPressed: () => Navigator.of(
                    sheetContext,
                  ).pop(_NudgeBannerSheetAction.rate),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _NudgeBannerSheetAction.open:
      await openNudgeBanner(context, ref, entry);
    case _NudgeBannerSheetAction.snooze:
      await showNudgeBannerSnoozeSheet(context, ref, entry);
    case _NudgeBannerSheetAction.rate:
      await showNudgeBannerRatingSheet(context, ref, entry);
  }
}
