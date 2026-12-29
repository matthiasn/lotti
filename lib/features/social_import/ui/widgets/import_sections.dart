import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/download_size.dart';
import 'package:lotti/widgets/settings/settings_icon.dart';
import 'package:material_ui/material_ui.dart';

// What the pages that import an export are made of.

class ImportSections extends StatelessWidget {
  const new(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.designTokens.spacing.sectionGap,
    children: children,
  );
}

class ImportSection extends StatelessWidget {
  const new({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// How to get an export: a step per row, with what it means.
class ImportSteps extends StatelessWidget {
  const new({required this.title, required this.steps, super.key});

  final String title;
  final List<(String, String)> steps;

  @override
  Widget build(BuildContext context) => ImportSection(
    title: title,
    child: DesignSystemGroupedList(
      padding: EdgeInsets.zero,
      children: [
        for (final (index, (step, text)) in steps.indexed)
          DesignSystemListItem(
            title: step,
            titleMaxLines: 3,
            subtitle: text,
            subtitleMaxLines: 5,
            // Nothing to tap, which is not the same as switched off.
            forcedState: DesignSystemListItemVisualState.idle,
            showDivider: index < steps.length - 1,
          ),
      ],
    ),
  );
}

class ImportReading extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => DesignSystemSectionCard(
    child: Row(
      spacing: context.designTokens.spacing.step4,
      children: [
        const DesignSystemSpinner(),
        Expanded(child: ImportNote(context.messages.socialImportReading)),
      ],
    ),
  );
}

/// The count that matters now, with the years it spreads over.
class ImportSummary extends StatelessWidget {
  const new({
    required this.title,
    this.text,
    this.chart,
    this.facts = const [],
    super.key,
  });

  final String title;
  final String? text;
  final Widget? chart;
  final List<(IconData, String)> facts;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: tokens.typography.styles.heading.heading2.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              if (text case final text?) ImportNote(text),
            ],
          ),
          ?chart,
          for (final (icon, fact) in facts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: tokens.spacing.step3,
              children: [
                Padding(
                  // Level with the first line of the text beside it.
                  padding: EdgeInsets.only(top: tokens.spacing.step2),
                  child: Icon(
                    icon,
                    size: tokens.spacing.step5,
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
                Expanded(child: ImportNote(fact)),
              ],
            ),
        ],
      ),
    );
  }
}

class ImportFiles extends StatelessWidget {
  const new(this.files, {this.onAdd, super.key});

  final List<PickedZip> files;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    return ImportSection(
      title: messages.socialImportYourFiles,
      child: DesignSystemGroupedList(
        padding: EdgeInsets.zero,
        children: [
          for (final (index, file) in files.indexed)
            DesignSystemListItem(
              title: file.name,
              titleMaxLines: 2,
              subtitle: formatDownloadMegabytes(messages, file.bytes),
              leading: const SettingsIcon(icon: LottiIcons.archive),
              showDivider: onAdd != null || index < files.length - 1,
              forcedState: DesignSystemListItemVisualState.idle,
            ),
          if (onAdd != null)
            DesignSystemListItem(
              title: messages.socialImportAddFile,
              leading: const SettingsIcon(icon: LottiIcons.add),
              onTap: onAdd,
            ),
        ],
      ),
    );
  }
}

class ImportProblem extends StatelessWidget {
  const new({required this.title, required this.text, this.tone, super.key});

  final String title;
  final String text;

  /// The error colour when null.
  final Color? tone;

  @override
  Widget build(BuildContext context) => DesignSystemInlineCallout(
    icon: LottiIcons.warning,
    title: title,
    text: text,
    tone: tone ?? context.designTokens.colors.alert.error.defaultColor,
    announce: true,
  );
}

class ImportNote extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Text(
      text,
      style: tokens.typography.styles.body.bodyMedium.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );
  }
}

class ImportButton extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isPrimary = true,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) => DesignSystemButton(
    label: label,
    leadingIcon: icon,
    size: DesignSystemButtonSize.large,
    variant: isPrimary
        ? DesignSystemButtonVariant.primary
        : DesignSystemButtonVariant.secondary,
    fullWidth: true,
    onPressed: onPressed,
  );
}
