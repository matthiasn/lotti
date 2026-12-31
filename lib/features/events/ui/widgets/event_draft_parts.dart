import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The name of an event that is still a draft, as its headline.
class EventDraftTitle extends StatelessWidget {
  const new({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;

  /// False while it is being saved, so nothing is typed that would be lost.
  final bool enabled;

  /// The name it gets without one of the user's.
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.heading.heading3;
    return TextField(
      controller: controller,
      enabled: enabled,
      textCapitalization: TextCapitalization.sentences,
      style: style.copyWith(color: tokens.colors.text.highEmphasis),
      cursorColor: tokens.colors.text.mediumEmphasis,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: tokens.colors.text.lowEmphasis),
        contentPadding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.colors.decorative.level02),
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.colors.decorative.level02),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.colors.interactive.enabled),
        ),
      ),
      onChanged: onChanged,
    );
  }
}

/// When the event was, and the category it is filed in, which a tap changes.
class EventDraftWhen extends ConsumerWidget {
  const new({
    required this.when,
    required this.categoryId,
    required this.onCategory,
    super.key,
  });

  final String when;
  final String? categoryId;
  final ValueChanged<String?> onCategory;

  Future<void> _pick(BuildContext context) async {
    final picked = await showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: categoryId,
    );
    if (!context.mounted) return;
    final id = switch (picked) {
      CategoryPicked(:final category) => category.id,
      _ when picked.isExplicitClear => null,
      _ => categoryId,
    };
    if (id != categoryId) onCategory(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final category = categoryId == null
        ? null
        : ref.watch(entitiesCacheServiceProvider)?.getCategoryById(categoryId);
    return Row(
      spacing: tokens.spacing.step3,
      children: [
        Expanded(
          child: Text(
            when,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: DesignSystemChip(
              label:
                  category?.name ??
                  context.messages.taskCategoryUnassignedLabel,
              leadingIcon: LottiIcons.category,
              mutedLabel: category == null,
              size: DesignSystemChipSize.pillTouch,
              onPressed: () => _pick(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// What went wrong, read out as soon as it is there.
class EventDraftError extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.alert.error.defaultColor,
        ),
      ),
    );
  }
}

/// Saves a draft from the lower edge of its sheet, and says how far that is.
class EventDraftSaveBar extends StatelessWidget {
  const new({
    required this.label,
    required this.isSaving,
    required this.onSave,
    this.error,
    super.key,
  });

  final String label;
  final String? error;
  final bool isSaving;

  /// Null while there is nothing to save.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return DesignSystemModalActionBar(
      glass: true,
      padding: EdgeInsets.all(tokens.spacing.step5),
      primary: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          if (error case final error?) EventDraftError(error),
          DesignSystemButton(
            label: label,
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            isLoading: isSaving,
            onPressed: isSaving ? null : onSave,
          ),
        ],
      ),
    );
  }
}
