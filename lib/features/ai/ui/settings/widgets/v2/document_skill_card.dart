import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_card_action_menu.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One writing skill on the Writing skills tab: its name, when the agent
/// uses it, and — only when it says something — its model: the skill's own
/// model, or a warning when that model is gone. A skill on the profile's
/// model shows none, as most do. A default the user changed says so.
class DocumentSkillCard extends StatelessWidget {
  const new({
    required this.skill,
    required this.modelName,
    required this.onTap,
    this.menuActions = const [],
    super.key,
  });

  final DocumentSkill skill;

  /// The name of the skill's own model; null when it names none, or when
  /// the model it names is gone — then the skill cannot write, and the card
  /// says so instead of naming the profile's model (ADR 0186).
  final String? modelName;

  final VoidCallback onTap;
  final List<AiCardMenuAction> menuActions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final labels = documentSkillLabels(messages, skill);
    final radius = BorderRadius.circular(tokens.radii.l);
    // Facts stay hueless; only a model that is gone takes a colour.
    final badges = [
      if (skill.skill.preferredModelId != null)
        if (modelName case final name?)
          DesignSystemBadge.filled(
            label: name,
            tone: DesignSystemBadgeTone.neutral,
          )
        else
          DesignSystemBadge.filled(
            label: messages.documentSkillModelUnavailableBadge,
            tone: DesignSystemBadgeTone.warning,
          ),
      if (skill.isCustomized)
        DesignSystemBadge.filled(
          label: messages.documentSkillCustomizedBadge,
          tone: DesignSystemBadgeTone.neutral,
        ),
    ];

    return Material(
      color: tokens.colors.background.level02,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        hoverColor: tokens.colors.surface.hover,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.step4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels.name,
                      style: tokens.typography.styles.subtitle.subtitle2
                          .copyWith(
                            color: tokens.colors.text.highEmphasis,
                            fontWeight: tokens.typography.weight.semiBold,
                          ),
                    ),
                    if (labels.when.isNotEmpty) ...[
                      SizedBox(height: tokens.spacing.step1),
                      Text(
                        labels.when,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.typography.styles.body.bodySmall.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ],
                    if (badges.isNotEmpty) ...[
                      SizedBox(height: tokens.spacing.step2),
                      Wrap(
                        spacing: tokens.spacing.step2,
                        runSpacing: tokens.spacing.step2,
                        children: badges,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: tokens.spacing.step3),
              AiCardActionMenuButton(actions: menuActions),
            ],
          ),
        ),
      ),
    );
  }
}
