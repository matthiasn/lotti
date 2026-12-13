import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/radio_buttons/design_system_radio_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:material_ui/material_ui.dart';

/// Mobile / Beamer wrapper for the Language setting.
class ManualLanguageSettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverBoxAdapterPage(
      title: context.messages.settingsManualLanguageTitle,
      showBackButton: true,
      child: const ManualLanguageSettingsBody(),
    );
  }
}

/// Lets the user choose whether manual links follow the system or use one of
/// the currently published manual translations.
class ManualLanguageSettingsBody extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final selectedOverride = ref.watch(manualLanguageControllerProvider).value;
    final controller = ref.read(manualLanguageControllerProvider.notifier);

    Future<void> select(ManualLanguage? language) async {
      final logger = ref.read(domainLoggerProvider);
      try {
        await controller.setOverride(language);
      } catch (error, stackTrace) {
        // The override is already active for this session.
        logger.error(
          LogDomain.settings,
          error,
          stackTrace: stackTrace,
          subDomain: 'manualLanguage',
        );
      }
    }

    String title(ManualLanguage language) => switch (language) {
      ManualLanguage.english => messages.settingsManualLanguageEnglishTitle,
      ManualLanguage.german => messages.settingsManualLanguageGermanTitle,
      ManualLanguage.french => messages.settingsManualLanguageFrenchTitle,
      ManualLanguage.italian => messages.settingsManualLanguageItalianTitle,
      ManualLanguage.spanish => messages.settingsManualLanguageSpanishTitle,
      ManualLanguage.czech => messages.settingsManualLanguageCzechTitle,
      ManualLanguage.dutch => messages.settingsManualLanguageDutchTitle,
      ManualLanguage.romanian => messages.settingsManualLanguageRomanianTitle,
      ManualLanguage.portuguese =>
        messages.settingsManualLanguagePortugueseTitle,
      ManualLanguage.danish => messages.settingsManualLanguageDanishTitle,
      ManualLanguage.swedish => messages.settingsManualLanguageSwedishTitle,
    };

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
      child: DesignSystemGroupedList(
        children: [
          _ManualLanguageOption(
            title: messages.settingsManualLanguageFollowSystemTitle,
            subtitle: messages.settingsManualLanguageFollowSystemSubtitle,
            selected: selectedOverride == null,
            onTap: () => select(null),
            showDivider: true,
          ),
          for (final language in ManualLanguage.values)
            _ManualLanguageOption(
              title: title(language),
              selected: selectedOverride == language,
              onTap: () => select(language),
              showDivider: language != ManualLanguage.values.last,
            ),
        ],
      ),
    );
  }
}

/// One full-width, token-styled manual-language choice.
///
/// The outer semantics node represents the whole tappable row. The visual row
/// composes existing design-system list and radio components without adding a
/// second, duplicate accessibility action for its trailing control.
class _ManualLanguageOption extends StatelessWidget {
  const new({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.showDivider = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      container: true,
      label: title,
      selected: selected,
      child: DesignSystemListItem(
        title: title,
        subtitle: subtitle,
        selected: selected,
        onTap: onTap,
        showDivider: showDivider,
        excludeFromSemantics: true,
        trailing: ExcludeSemantics(
          child: DesignSystemRadioButton(
            selected: selected,
            onPressed: onTap,
            semanticsLabel: title,
          ),
        ),
      ),
    );
  }
}
