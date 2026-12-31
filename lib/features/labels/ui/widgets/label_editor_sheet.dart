import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/labels/state/label_editor_controller.dart';
import 'package:lotti/features/labels/ui/widgets/category_selection_chip.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/label_color_presets.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

/// Form for creating or editing a label, shown as a page of a sheet whose
/// title names it, with [LabelEditorActionBar] as the page's action bar.
///
/// Backed by [LabelEditorController] (keyed on [args]): name, description, a
/// [ColorPicker] over [labelColorPresets], an applicable-categories
/// multi-picker, and a privacy switch. The text controllers are seeded from
/// the controller state and only re-synced from it on programmatic changes, so
/// user typing is never clobbered.
///
/// The category picker is the sheet's next page, which unmounts this form: the
/// opener keeps `labelEditorControllerProvider(args)` alive so the input is
/// still there when the form slides back. This is the inline/modal counterpart
/// to the full-page `LabelDetailsPage`.
class LabelEditorSheet extends ConsumerStatefulWidget {
  const new({
    required this.args,
    super.key,
  });

  final LabelEditorArgs args;

  @override
  ConsumerState<LabelEditorSheet> createState() => _LabelEditorSheetState();
}

class _LabelEditorSheetState extends ConsumerState<LabelEditorSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(labelEditorControllerProvider(widget.args));
    _nameController = TextEditingController(text: state.name);
    _descriptionController = TextEditingController(text: state.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controllerProvider = labelEditorControllerProvider(widget.args);
    final state = ref.watch(controllerProvider);
    ref.listen(
      controllerProvider,
      (previous, next) {
        if (previous?.name != next.name && next.name != _nameController.text) {
          _nameController.text = next.name;
        }
        if (previous?.description != next.description &&
            next.description != _descriptionController.text) {
          _descriptionController.text = next.description ?? '';
        }
      },
    );

    final controller = ref.read(controllerProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.messages.settingsLabelsNameLabel,
            hintText: context.messages.settingsLabelsNameHint,
          ),
          onChanged: controller.setName,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _descriptionController,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: context.messages.settingsLabelsDescriptionLabel,
            hintText: context.messages.settingsLabelsDescriptionHint,
          ),
          minLines: 2,
          maxLines: 4,
          onChanged: controller.setDescription,
        ),
        const SizedBox(height: 24),
        Text(
          context.messages.settingsLabelsColorHeading,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          padding: const EdgeInsets.all(12),
          child: ColorPicker(
            color: colorFromCssHex(
              state.colorHex,
              substitute: theme.colorScheme.primary,
            ),
            onColorChanged: controller.setColor,
            selectedPickerTypeColor: context.colorScheme.primary,
            pickersEnabled: const <ColorPickerType, bool>{
              ColorPickerType.custom: true,
              ColorPickerType.wheel: true,
              ColorPickerType.accent: false,
              ColorPickerType.primary: true,
              ColorPickerType.bw: false,
              ColorPickerType.both: false,
            },
            customColorSwatchesAndNames: {
              for (final preset in labelColorPresets)
                ColorTools.createPrimarySwatch(
                  colorFromCssHex(
                    preset.hex,
                    substitute: Colors.blue,
                  ),
                ): preset.name,
            },
            pickerTypeLabels: <ColorPickerType, String>{
              ColorPickerType.custom:
                  context.messages.settingsLabelsColorSubheading,
              ColorPickerType.wheel: context.messages.customColor,
            },
            colorNameTextStyle: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 24),
        // Applicable categories section (between color and privacy)
        Text(
          context.messages.settingsLabelsCategoriesHeading,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Builder(
          builder: (_) {
            final cache = getIt<EntitiesCacheService>();
            final chips =
                state.selectedCategoryIds
                    .map(cache.getCategoryById)
                    .whereType<CategoryDefinition>()
                    .toList()
                  ..sort(
                    (a, b) => a.name.toLowerCase().compareTo(
                      b.name.toLowerCase(),
                    ),
                  );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (chips.isEmpty)
                  Text(
                    context.messages.settingsLabelsCategoriesNone,
                    style: theme.textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in chips)
                        CategorySelectionChip(
                          name: category.name,
                          color: colorFromCssHex(
                            category.color,
                            substitute: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                          onRemove: () =>
                              controller.removeCategoryId(category.id),
                          removeTooltip: context
                              .messages
                              .settingsLabelsCategoriesRemoveTooltip,
                        ),
                    ],
                  ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DesignSystemButton(
                    label: context.messages.settingsLabelsCategoriesAdd,
                    leadingIcon: LottiIcons.add,
                    variant: DesignSystemButtonVariant.secondary,
                    onPressed: () async {
                      final result = await showCategoryMultiPicker(
                        context: context,
                        title: context.messages.settingsLabelsCategoriesAdd,
                        initialSelectedIds: state.selectedCategoryIds,
                      );
                      if (result == null) return;
                      // The picker is seeded with the current set and
                      // returns the full edited set, so replace it
                      // wholesale — applying additions and removals
                      // together.
                      controller.setCategoryIds(result.ids);
                    },
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        SettingsSwitchRow(
          title: context.messages.settingsLabelsPrivateTitle,
          subtitle: context.messages.settingsLabelsPrivateDescription,
          value: state.isPrivate,
          onChanged: (value) => controller.setPrivate(isPrivateValue: value),
        ),
        // Clears the glass action bar lying over the page's end.
        SizedBox(
          height: DesignSystemGlassActionFooter.reservedHeightFor(context),
        ),
      ],
    );
  }
}

/// The form's Cancel and Create buttons, for the page's sticky action bar.
/// Why a save failed is said right above them, where the user is looking.
class LabelEditorActionBar extends ConsumerWidget {
  const new({
    required this.args,
    required this.onSaved,
    required this.onCancel,
    super.key,
  });

  /// The [LabelEditorSheet.args] of the form above.
  final LabelEditorArgs args;

  /// Takes the saved label and closes the form.
  final ValueChanged<LabelDefinition> onSaved;

  /// Closes the form without saving.
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final provider = labelEditorControllerProvider(args);
    final state = ref.watch(provider);
    final error = state.errorMessage;
    final canSave = !state.isSaving && state.name.trim().isNotEmpty;

    return DesignSystemGlassActionFooter(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.step3),
              child: Text(
                error,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.alert.error.ink,
                ),
              ),
            ),
          DesignSystemModalActionBar(
            secondary: [
              DesignSystemButton(
                label: context.messages.cancelButton,
                variant: DesignSystemButtonVariant.secondary,
                size: DesignSystemButtonSize.large,
                onPressed: state.isSaving ? null : onCancel,
              ),
            ],
            primary: DesignSystemButton(
              label: args.label == null
                  ? context.messages.createButton
                  : context.messages.saveButton,
              size: DesignSystemButtonSize.large,
              fullWidth: true,
              // Disabled while saving in lieu of an in-button spinner.
              onPressed: canSave
                  ? () async {
                      final result = await ref.read(provider.notifier).save();
                      if (context.mounted && result != null) onSaved(result);
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
